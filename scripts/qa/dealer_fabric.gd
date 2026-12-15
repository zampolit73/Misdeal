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
uniform vec2 repeat_scale;
uniform sampler2D damask : source_color, filter_linear_mipmap;
uniform sampler2D brocade : source_color, filter_linear_mipmap, repeat_enable;
uniform float border;
uniform float sleeve;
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
	// Each trim panel occupies its own full-width strip. Body cloth UVs retain
	// their repeat counts from the GLB. Restore a 0..1 range for sleeve gathers.
	vec2 p=UV/repeat_scale;
	float nap=mix(field(p*vec2(103.0,38.0)),0.5,
		smoothstep(0.32,1.32,length(fwidth(p)*vec2(103.0,38.0))));
	float mottling=field(p*vec2(18.0,10.0));
	float facing=clamp(abs(dot(NORMAL,VIEW)),0.0,1.0);
	float pile=pow(1.0-facing,2.65);
	float grain_fade=1.0-smoothstep(0.23,1.0,max(fwidth(p.x),fwidth(p.y))*66.0);
	float thread=(field(p*vec2(117,73))-0.5)*grain_fade;
	vec3 weave=texture(brocade,UV,0.12-0.66*border).rgb;
	float phase=54.0*p.y+2.3*sin(p.x*12.566+p.y*3.7)+0.84*mottling;
	float pleat=0.5+0.5*cos(phase);
	float tuft=0.52+0.56*nap+0.22*thread;
	vec2 fold_uv=vec2(0.5+0.46*cos(6.283185*p.x),0.5+0.48*cos(9.42*p.y));
	vec3 braid=texture(damask,fold_uv).rgb;
	vec3 cloth=(dye.rgb*0.57+weave*0.61+braid*0.25*sleeve)*tuft;
	cloth*=mix(1.0,0.69+0.59*pleat,sleeve);
	cloth*=0.87+0.34*mottling+0.48*pile;
	vec3 world_n=normalize(mat3(INV_VIEW_MATRIX)*NORMAL);
	float wax=pow(max(0.0,dot(world_n,normalize(vec3(-0.89,0.44,-0.11)))),3.0);
	float moon=pow(max(0.0,dot(world_n,normalize(vec3(0.83,0.54,-0.33)))),3.0);
	// Separate self-occlusion in the gathers from the moving velvet lobe.
	float hollow=0.49+0.51*COLOR.r;
	wax*=0.46+0.54*COLOR.g;
	moon*=0.44+0.56*COLOR.b;
	float grazing=pow(1.0-facing,1.55);
	vec3 velvet=vec3(0.49,0.205,0.081)*wax+vec3(0.215,0.346,0.55)*moon;
	float crest=pow(pleat,10.0)*sleeve;
	vec3 rim=velvet*tuft*(0.26+0.84*grazing)+vec3(0.032,0.015,0.012)*crest;
	// In the distance gold stitches share pixels with the red silk ground.
	// Retain a dark silhouette and reserve highlights for the raised thread.
	float gilt=smoothstep(0.063,0.31,weave.g)*border;
	// Conserve a narrow thread's coverage as the panel recedes. The gold
	// rails align with the two edges of the jacquard source repeat.
	float footprint=clamp(fwidth(UV.y),0.008,0.54);
	float rail=abs(abs(UV.y-0.5)-0.428);
	float bound=(1.0-smoothstep(0.012,0.026+footprint*0.62,rail))
		*min(1.0,0.061/footprint)*border;
	float gleam=(0.47+0.46*wax+0.22*moon)*(0.83+0.29*nap);
	float curve=1.0-smoothstep(0.41,0.5,abs(UV.y-0.5));
	// The facing is a separate strip. Lift the gold relief from the sampled
	// thread height, attenuating subpixel slopes on the gameplay camera.
	float height=dot(weave,vec3(0.27,0.63,0.10));
	float yarn=1.0-smoothstep(0.012,0.085,length(fwidth(UV)));
	vec2 slope=vec2(dFdx(height),dFdy(height));
	vec3 raised=normalize(NORMAL+vec3(-slope.x,slope.y,0.0)*2.3*yarn);
	NORMAL=normalize(mix(NORMAL,raised,border));
	float lift=clamp(1.0+dot(slope,vec2(-1.6,1.2))*yarn,0.65,1.37);
	// Fine gold coils are visible only where the projected stitches
	// are broad enough to carry them. Else use the filtered thread colour.
	float twist=sin(UV.x*432.0+UV.y*68.0+2.7*sin(37.0*UV.y));
	float fine=1.0-smoothstep(0.002,0.010,fwidth(UV.x));
	float braid_light=1.0+0.23*twist*fine*gilt;
	vec3 satin=weave*vec3(0.51,0.64,0.59)*(0.82+0.18*curve)*lift*braid_light;
	vec3 ground=cloth*vec3(0.78,0.88,1.02)*(1.0-0.13*hood);
	ALBEDO=(mix(ground,satin*vec3(1.06,0.82,0.82),border)+vec3(0.19,0.080,0.029)*bound)*hollow;
	SPECULAR=0.11+0.14*pile+0.12*gilt;
	METALLIC=0.15*gilt;
	ROUGHNESS=0.94-0.13*nap-0.27*gilt;
	float lamp=max(0.0,dot(world_n,normalize(vec3(-0.76,0.51,0.81))))*COLOR.g;
	float silk=(0.68*gilt+0.85*bound)*gleam*(0.66+0.52*lamp+0.22*COLOR.a);
	EMISSION=ALBEDO*(0.085+0.16*border+0.12*COLOR.a)+rim*(1.0-0.52*border)*hollow
		+silk*vec3(0.43,0.26,0.117)*lift*braid_light+vec3(0.056,0.017,0.012)*lamp*tuft;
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
				var border := base.resource_name in ["Madder", "Oxblood"]
				mat.set_shader_parameter("border",1.0 if border else 0.0)
				mat.set_shader_parameter("hood",1.0 if part.name == &"Cowl" else 0.0)
				mat.set_shader_parameter("sleeve",1.0 if arm else 0.0)
				mat.set_shader_parameter("dye", TONES[base.resource_name])
				var repeats := Vector2(2,2) if arm else Vector2(3,2)
				if wide:
					repeats = Vector2(4,1) if part.name == &"Mantlet" else Vector2(4,2)
				mat.set_shader_parameter("repeat_scale", Vector2.ONE if border else repeats)
				cache[key] = mat
			part.set_surface_override_material(i, cache[key])
			part.layers |= COSTUME_LAYER
			count += 1
	var edge := OmniLight3D.new()
	edge.name = "CostumeEdge"
	edge.light_cull_mask = COSTUME_LAYER
	edge.light_color = Color("85b4ed")
	edge.light_energy = 3.08
	edge.omni_range = 5.2
	edge.position = Vector3(2.75, 3.52, -3.32)
	stage.add_child(edge)
	return count
