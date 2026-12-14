extends RefCounted
## Shared UV-space nap for the Blender costume. The material follows skin
## deformation. The key uses its own visual layer so it cannot relight cards.
const COSTUME_LAYER := 1 << 12
const TONES := {
	"Midnight": Color("15121a"),
	"Aubergine": Color("15141c"),
	"Oxblood": Color("390810"),
	"Madder": Color("380914"),
}

static func apply(rig: Skeleton3D, stage: Node3D) -> int:
	var fabric := Shader.new()
	fabric.code = """
shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
uniform vec4 dye : source_color;
uniform float wrap;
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
	ALBEDO=dye.rgb*tone*(0.87+0.79*pile);
	ROUGHNESS=clamp(0.93-0.10*nap-0.08*thread,0.74,1.0);
	SPECULAR=0.19+0.12*pile;
}
"""
	var cache := {}
	var count := 0
	for child in rig.get_children():
		var part := child as MeshInstance3D
		if part == null:
			continue
		for i: int in range(part.mesh.get_surface_count()):
			var base := part.mesh.surface_get_material(i)
			if base == null or not TONES.has(base.resource_name):
				continue
			var wide := part.name in [&"Mantle", &"Mantlet"]
			var key := base.resource_name + ("_wide" if wide else "")
			if not cache.has(key):
				var mat := ShaderMaterial.new()
				mat.shader = fabric
				mat.set_shader_parameter("dye", TONES[base.resource_name])
				mat.set_shader_parameter("wrap", 3.0 if wide else 1.35)
				cache[key] = mat
			part.set_surface_override_material(i, cache[key])
			part.layers |= COSTUME_LAYER
			count += 1
	var edge := OmniLight3D.new()
	edge.name = "CostumeEdge"
	edge.light_cull_mask = COSTUME_LAYER
	edge.light_color = Color("b2c5fa")
	edge.light_energy = 1.41
	edge.omni_range = 5.2
	edge.position = Vector3(2.75, 4.64, -2.74)
	stage.add_child(edge)
	return count
