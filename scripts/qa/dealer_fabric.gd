extends RefCounted
## Shared UV-space nap for the Blender costume. The material follows skin
## deformation. The key uses its own visual layer so it cannot relight cards.
const COSTUME_LAYER := 1 << 12
const TONES := {
	"Midnight": Color("15121a"),
	"Aubergine": Color("211d25"),
	"Oxblood": Color("390810"),
	"Madder": Color("2d0910"),
}

static func apply(rig: Skeleton3D, stage: Node3D) -> int:
	var fabric := Shader.new()
	fabric.code = """
shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
uniform vec4 dye : source_color;
uniform float wrap;
uniform sampler2D damask : source_color, filter_linear_mipmap;
uniform sampler2D brocade : source_color, filter_linear_mipmap, repeat_enable;
uniform float embroidered;
uniform float sleeve;
uniform float cape;
uniform float hood;
float grain(vec2 cell) {
	vec3 p = fract(cell.xyx * vec3(0.1031,0.1030,0.0973));
	p += dot(p, p.yzx+33.33);
	return fract((p.x+p.y)*p.z);
}
float field(vec2 p){
	vec2 q=floor(p);
	vec2 f=fract(p);
	f=f*f*(3.0-2.0*f);
	return mix(mix(grain(q),grain(q+vec2(1,0)),f.x),
		mix(grain(q+vec2(0,1)),grain(q+vec2(1)),f.x),f.y);
}
void fragment(){
	vec2 p = UV * vec2(wrap,1.0);
	float patchiness=field(p*vec2(12.0,7.0));
	float nap=field(p*vec2(53.0,24.0));
	float grain_fade=1.0-smoothstep(0.35,1.0,max(fwidth(p.x),fwidth(p.y))*85.0);
	float thread=(field(p*vec2(117,73))-0.5)*grain_fade;
	float facing=clamp(abs(dot(NORMAL,VIEW)),0.0,1.0);
	float pile=pow(1.0-facing,3.0);
	float tone=0.49+0.54*patchiness+0.35*nap+0.46*thread;
	float rib=0.5+0.5*cos(54.0*p.y+1.8*patchiness);
	float hem=smoothstep(0.55,0.61,p.y)*(1.0-smoothstep(0.72,0.75,p.y));
	float stitch=pow(abs(cos(76.0*p.x+sin(46.0*p.y)*2.1)),12.0);
	ALBEDO=dye.rgb*tone*(0.69+0.64*rib+0.79*pile);
	vec3 threadwork=texture(brocade,UV*vec2(2.0,1.0),0.38).rgb;
	ALBEDO=mix(ALBEDO,ALBEDO*0.60+threadwork*0.75,embroidered*0.80);
	ALBEDO+=vec3(0.069,0.002,0.003)*stitch*hem;
	// A hand-painted strip of D416 cloth follows the arm's existing UV seams.
	vec2 weave=vec2(0.5+0.46*cos(6.283185*UV.x),0.5+0.48*cos(9.42*UV.y));
	vec3 braid=texture(damask,weave).rgb;
	float edge=1.0-smoothstep(0.18,0.28,UV.y);
	float amount=sleeve*(0.49+0.20*edge);
	ALBEDO=mix(ALBEDO,ALBEDO*0.55+braid*0.95,amount);
	// Bias-cut folds with a narrow worn seam at each raised edge.
	float phase=51.0*UV.y+2.0*sin(UV.x*12.566+UV.y*3.5)+0.68*patchiness;
	float crease=0.5+0.5*cos(phase);
	float piping=pow(crease,23.0)*smoothstep(0.23,0.61,nap);
	float fall=mix(1.0,0.62+0.53*pow(crease,0.68),sleeve);
	ALBEDO*=fall;
	vec3 trim=vec3(0.082,0.009,0.006)*sleeve*piping;
	// Paired embroidered borders and interlocking lozenges at the turned cuff.
	float band=abs(UV.y-0.197);
	float aa=clamp(fwidth(UV.y),0.002,0.035);
	float border=1.0-smoothstep(0.006,0.006+aa,abs(band-0.066));
	float motif=abs(fract(UV.x*12.0)-0.5)*0.084;
	float pattern=1.0-smoothstep(0.004,0.004+aa,abs(band+motif-0.042));
	trim+=sleeve*(border+pattern*0.69)*(0.48+nap)*vec3(0.215,0.025,0.015);
	// Limit the red velvet to the embroidered facing. Keep the raised folds dark.
	float facing_band=1.0-smoothstep(0.067,0.082,band);
	float wave=0.5+0.5*cos(100.530965*UV.x);
	float vine=1.0-smoothstep(0.005,0.005+aa,abs(band-0.041*wave));
	float glint=pow(1.0-facing,2.2)*sleeve;
	ALBEDO*=mix(1.0,0.60+0.31*nap,sleeve);
	trim+=sleeve*vec3(0.19,0.016,0.012)*vine*facing_band;
	// Two stitched borders flank a dark inset, following the collar UV loops.
	float lapel=abs(UV.y-0.151);
	float diamond=abs(fract(UV.x*40.0)-0.5)*0.20;
	float cord=1.0-smoothstep(0.007,0.009+aa,abs(lapel-0.103));
	float knot=1.0-smoothstep(0.004,0.007+aa,abs(lapel+diamond-0.081));
	float braid_mask=1.0-smoothstep(0.09,0.12,lapel);
	ALBEDO*=1.0-cape*braid_mask*0.59;
	trim+=cape*vec3(0.15,0.017,0.011)*(cord+0.84*knot)*(0.46+nap);
	float hood_edge=abs(UV.y-0.596);
	float piping_line=1.0-smoothstep(0.005,0.009+aa,abs(hood_edge-0.045));
	float crosses=abs(fract(UV.x*52.0)-0.5)*0.070;
	float hood_stitch=1.0-smoothstep(0.004,0.006+aa,abs(hood_edge+crosses-0.032));
	trim+=hood*vec3(0.105,0.016,0.009)*(piping_line+0.79*hood_stitch)*(0.48+nap);
	ALBEDO+=trim+glint*vec3(0.078,0.059,0.068)*nap;
	// The fiber sheen follows the turning cloth and the moving camera.
	vec3 world_n=normalize(mat3(INV_VIEW_MATRIX)*NORMAL);
	float wax=pow(max(0.0,dot(world_n,normalize(vec3(-0.89,0.44,-0.11)))),3.0);
	float moon=pow(max(0.0,dot(world_n,normalize(vec3(0.83,0.54,-0.33)))),3.0);
	float grazing=pow(1.0-facing,1.55);
	float tuft=0.36+0.72*nap+0.22*thread;
	vec3 velvet=vec3(0.39,0.145,0.049)*wax+vec3(0.105,0.178,0.29)*moon;
	// Catch the crest of each bias fold, leaving the trough in shadow.
	float across=abs(dot(NORMAL,normalize(vec3(-0.53,0.79,0.28))));
	float strand=smoothstep(0.64,0.91,across)*smoothstep(0.25,0.77,nap);
	trim+=sleeve*vec3(0.084,0.034,0.023)*strand;
	ALBEDO*=1.0-0.18*hood-0.09*sleeve;
	EMISSION=ALBEDO*0.10+braid*amount*0.19+trim*0.16+velvet*tuft*(0.19+0.92*grazing);
	SPECULAR=0.10+0.16*pile+0.09*sleeve;
	ROUGHNESS=clamp(0.93-0.10*nap-0.08*thread,0.74,1.0);
}
"""
	var weave := Image.new()
	if stage.approved_art != null:
		weave = stage.approved_art.get_region(Rect2i(496,173,57,46))
	else:
		weave = Image.create(4,4,false,Image.FORMAT_RGB8)
		weave.fill(Color("131118"))
	weave.generate_mipmaps()
	var cloth_map := ImageTexture.create_from_image(weave)
	var cache := {}
	var count := 0
	for child in rig.get_children():
		var part := child as MeshInstance3D
		if part == null:
			continue
		for i: int in range(part.mesh.get_surface_count()):
			var base := part.mesh.surface_get_material(i) as StandardMaterial3D
			if base == null or not TONES.has(base.resource_name):
				continue
			var wide := part.name in [&"Mantle", &"Mantlet"]
			var arm := String(part.name).begins_with("Sleeve")
			var key := base.resource_name + ("_arm" if arm else String(part.name))
			if not cache.has(key):
				var mat := ShaderMaterial.new()
				mat.shader = fabric
				mat.set_shader_parameter("damask",cloth_map)
				mat.set_shader_parameter("brocade",base.albedo_texture if base.albedo_texture != null else cloth_map)
				mat.set_shader_parameter("embroidered",1.0 if base.albedo_texture != null else 0.0)
				mat.set_shader_parameter("cape",1.0 if part.name == &"Mantlet" else 0.0)
				mat.set_shader_parameter("hood",1.0 if part.name == &"Cowl" else 0.0)
				mat.set_shader_parameter("sleeve",1.0 if arm else 0.0)
				mat.set_shader_parameter("dye", TONES[base.resource_name])
				mat.set_shader_parameter("wrap", 3.0 if wide else 1.35)
				cache[key] = mat
			part.set_surface_override_material(i, cache[key])
			part.layers |= COSTUME_LAYER
			count += 1
	var edge := OmniLight3D.new()
	edge.name = "CostumeEdge"
	edge.light_cull_mask = COSTUME_LAYER
	edge.light_color = Color("85b4ed")
	edge.light_energy = 2.45
	edge.omni_range = 5.2
	edge.position = Vector3(2.75, 3.52, -3.32)
	stage.add_child(edge)
	return count
