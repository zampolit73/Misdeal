extends Node3D
## Editor/CI study only. GLB is outside the player import graph.
var rig: Skeleton3D
var elbows: Array[int] = []
var wrists: Array[int] = []
var chest: int
var head: int
var beard: int
var eyes: Array[int] = []
var lids: Array[int] = []
var irises: Array[int] = []
var brows: Array[int] = []
var glance := 0.0
var digits: Array[int] = []
var portrait: MeshInstance3D

func mount() -> bool:
	var doc := GLTFDocument.new()
	var state := GLTFState.new()
	if doc.append_from_file("res://tools/table_3d/body.glb", state) != OK:
		return false
	var model := doc.generate_scene(state)
	if model == null:
		return false
	add_child(model)
	rig = model.find_child("Skeleton3D", true, false) as Skeleton3D
	if rig == null:
		return false
	beard = rig.find_bone("Beard")
	chest = rig.find_bone("Chest")
	head = rig.find_bone("Head")
	portrait = model.find_child("Visage", true, false) as MeshInstance3D
	if head < 0 or portrait == null:
		return false
	for suffix: String in ["L", "R"]:
		lids.append(rig.find_bone("Lid"+suffix))
		irises.append(rig.find_bone("Iris"+suffix))
		brows.append(rig.find_bone("Brow"+suffix))
		eyes.append(rig.find_bone("Blink"+suffix))
		for finger: int in range(4):
			digits.append(rig.find_bone("Digit"+suffix+str(finger)))
		elbows.append(rig.find_bone("Elbow"+suffix))
		wrists.append(rig.find_bone("Wrist"+suffix))
	if lids.has(-1) or irises.has(-1) or brows.has(-1) or beard < 0 or eyes.has(-1) or digits.has(-1) or chest < 0 or elbows.has(-1) or wrists.has(-1):
		return false
	var meshes := model.find_children("*", "MeshInstance3D", true, false)
	var skin := ShaderMaterial.new()
	skin.shader = Shader.new()
	skin.shader.code = """
shader_type spatial;
render_mode diffuse_burley;
uniform vec4 complexion : source_color;
void fragment() {
	// Rest-space staining follows the digits as the dealer drums on the table.
	float y = UV.y;
	float spacing = mix(0.091,0.116,smoothstep(0.44,0.80,y));
	float ridge = 0.5-0.5*cos(6.283185*(UV.x-0.394)/spacing);
	float joint = exp(-pow(abs(y-0.432)*20.0,2.0))*ridge;
	// Sample the crease pairs at the actual proximal and distal joints.
	float finger = clamp(floor((UV.x-0.394)/spacing)+2.0,0.0,3.0);
	float span = finger < 0.5 ? 0.419 : (finger < 1.5 ? 0.454 : (finger < 2.5 ? 0.409 : 0.328));
	float along = (y-0.438)/span;
	float fold = min(abs(along-0.52),abs(along-0.78));
	float aa = clamp(fwidth(along),0.012,0.125);
	float bend = 1.0-smoothstep(0.014,0.020+aa,fold);
	float crown = exp(-pow(abs(along-0.455)*11.0,2.0));
	float cuticle = 1.0-smoothstep(0.012,0.022+aa,abs(along-0.846));
	float tendon = smoothstep(0.19,0.40,y)*(1.0-smoothstep(0.44,0.70,y))*ridge;
	vec3 base = complexion.rgb*mix(0.64,1.0,smoothstep(0.11,0.34,y));
	ALBEDO = base*(0.91+0.34*tendon+0.21*crown-0.33*bend-0.27*cuticle)+joint*vec3(0.047,0.009,0.004);
	ALBEDO *= 0.74+0.26*clamp(abs(dot(NORMAL,VIEW))*1.6,0.0,1.0);
	ROUGHNESS = 0.72-0.19*joint-0.09*crown;
	SPECULAR = 0.22;
}
"""
	skin.set_shader_parameter("complexion", Color("633f35"))
	for mesh: MeshInstance3D in meshes:
		if String(mesh.name).begins_with("Hand"):
			mesh.material_override = skin
		if mesh.skin == null:
			return false
		if mesh.name in [&"Visage", &"Mantlet", &"Cowl"]:
			mesh.hide()
			# The hood lining is occluded from the hall. Prevent the blue
			# environment reflection from outlining the cheeks.
			if mesh.name == &"Cowl":
				for i: int in range(mesh.mesh.get_surface_count()):
					var mat := mesh.mesh.surface_get_material(i)
					if mat != null and mat.resource_name == "Shadow":
						var lining := StandardMaterial3D.new()
						lining.cull_mode = BaseMaterial3D.CULL_DISABLED
						lining.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
						lining.albedo_color = Color("09050a")
						mesh.set_surface_override_material(i, lining)
	return meshes.size() == 10

func reveal_head(ink: Material) -> void:
	# Preserve the modeled eyes, skin, lips and hair as distinct lit surfaces.
	var shader := Shader.new()
	shader.code = """
shader_type spatial;
render_mode cull_disabled;
uniform vec4 pigment : source_color;
uniform float shine;
uniform sampler2D paint : source_color, filter_linear, repeat_disable;
void fragment(){
	float x = UV.x-0.5;
	float y = (1.0-UV.y)*3.0;
	float rim = 1.0-smoothstep(0.14,0.32,abs(x));
	float shade = 1.0-smoothstep(2.01,2.23,y+abs(x)*0.30);
	float orbit = length(vec2((abs(x)-0.128)*8.0,(y-2.057)*14.0));
	float ao = (0.19+0.81*rim)*(0.10+0.9*shade)*(0.48+0.52*smoothstep(0.3,1.15,orbit));
	float planes = max(0.0,dot(normalize(vec3(-0.75,0.57,0.39)),NORMAL));
	float nose = exp(-pow(abs(x)*26.0,2.0)-pow(abs(y-1.983)*11.0,2.0));
	float cheek = exp(-pow(abs(abs(x)-0.17)*10.0,2.0)-pow(abs(y-1.95)*15.0,2.0));
	vec3 dye = pigment.rgb*(ao*(0.33+0.93*planes)+0.23*nose);
	dye *= mix(vec3(1.0),vec3(1.13,0.90,0.82),cheek);
	dye *= mix(vec3(1.24,1.27,1.29),vec3(1.0),smoothstep(1.68,1.83,y));
	// D416 nose, moustache and beard in bind-space. Preserve modeled eyes.
	vec2 uv=vec2(0.5+x*1.16,0.158+(1.944-y)*0.746);
	vec3 brush=texture(paint,clamp(uv,vec2(0.001),vec2(0.999))).rgb;
	float coverage=(1.0-smoothstep(0.224,0.312,abs(x)))*(1.0-smoothstep(1.95,2.04,y));
	float hood=1.0-0.89*smoothstep(1.963,2.083,y+abs(x)*0.13);
	float hair=1.0-smoothstep(1.78,1.94,y);
	vec3 relief=mix(dye,brush*(0.70+0.28*planes)+dye*0.26,coverage*(0.54+hair*0.28));
	// Keep the modeled hair's silver ridges distinct from its charcoal roots.
	float fiber = (1.0-smoothstep(1.75,1.89,y))*smoothstep(1.03,1.27,y);
	float side = 1.0-smoothstep(0.15,0.31,abs(x));
	relief *= mix(vec3(1.0),vec3(0.92,1.025,1.075)*(0.72+0.31*side),fiber);
	ALBEDO = mix(relief,pigment.rgb,shine)*max(hood,shine*0.37);
	EMISSION = ALBEDO*(0.11+shine*0.21+hair*0.39);
	SPECULAR = 0.07+0.10*fiber;
	ROUGHNESS = 0.93;
}
"""
	for index: int in range(portrait.mesh.get_surface_count()):
		var source := portrait.mesh.surface_get_material(index) as StandardMaterial3D
		if source == null:
			continue
		var mat := ShaderMaterial.new()
		mat.shader = shader
		mat.set_shader_parameter("paint",ink.get_shader_parameter("portrait"))
		mat.set_shader_parameter("pigment",source.albedo_color)
		mat.set_shader_parameter("shine",1.0 if source.resource_name in ["Iris","Catchlight"] else (0.37 if source.resource_name == "Sclera" else 0.0))
		portrait.set_surface_override_material(index,mat)
	for part: String in ["Visage", "Cowl", "Mantlet"]:
		(rig.find_child(part, true, false) as MeshInstance3D).show()

func aim(yaw: float, pitch: float) -> void:
	glance = clampf(yaw * 8.0,-1.0,1.0)
	rig.set_bone_pose_rotation(head, Quaternion(Vector3.UP, yaw) * Quaternion(Vector3.RIGHT, pitch))

func pose(time: float, selected: int, beat: float) -> void:
	var blink := 1.0 - smoothstep(0.015,0.122,absf(fposmod(time,4.8)-2.0))
	var glance_down := absf(glance)
	for i: int in range(2):
		var side := -1.0 if i == 0 else 1.0
		var raised := maxf(0.0,side*glance)
		var squint := 0.005*glance_down + 0.006*beat
		# Lid and lash move together. The sclera closes toward the lower rim.
		_offset(lids[i],Vector3(0,-0.044*blink-squint*(1.0-blink),0.007*blink))
		_offset(eyes[i],Vector3(0,-0.017*blink,0))
		rig.set_bone_pose_scale(eyes[i],Vector3(1.0,1.0-0.985*blink,1.0))
		_offset(irises[i],Vector3(0.012*glance,-0.004*glance_down,-0.004*side*glance))
		_offset(brows[i],Vector3(0,0.034*raised-0.009*glance_down-0.012*beat,0.0))
	rig.set_bone_pose_rotation(beard,Quaternion(Vector3.RIGHT,0.013*sin(time*1.9)+beat*0.047))
	for index: int in range(digits.size()):
		var phase := fposmod(time+float(index%4)*0.12+float(index/4)*2.5,5.0)
		var lift := 1.0-smoothstep(0.0,0.36,absf(phase-1.42))
		rig.set_bone_pose_rotation(digits[index],Quaternion(Vector3.RIGHT,-0.21*lift))
	# Rotate the chest about the vertical to keep both hands supported.
	rig.set_bone_pose_rotation(chest, Quaternion(Vector3.UP, 0.005*sin(time*1.35)))
	for i: int in range(2):
		var sweep := beat if selected >= 0 and selected != i else 0.0
		var inward := 1.0 if i == 0 else -1.0
		rig.set_bone_pose_rotation(elbows[i], Quaternion(Vector3.UP, inward*0.14*sweep) * Quaternion(Vector3.RIGHT, -0.19*sweep))
		rig.set_bone_pose_rotation(wrists[i], Quaternion(Vector3.RIGHT, 0.115*sweep) * Quaternion(Vector3.BACK, inward*0.12*sweep))

func _offset(bone: int, delta: Vector3) -> void:
	rig.set_bone_pose_position(bone,rig.get_bone_rest(bone).origin+delta)

func check_motion() -> bool:
	pose(0, -1, 0)
	rig.force_update_all_bone_transforms()
	pose(2.0,-1,0.0)
	if rig.get_bone_pose_position(lids[0]).y >= rig.get_bone_rest(lids[0]).origin.y-0.04:
		return false
	pose(0.0,-1,0.0)
	for yaw: float in [-0.17, 0.17]:
		aim(yaw, 0.085)
		pose(0.0,-1,0.0)
		if (rig.get_bone_pose_position(irises[0]).x-rig.get_bone_rest(irises[0]).origin.x)*signf(yaw)<0.01:
			return false
		rig.force_update_all_bone_transforms()
		var nose := rig.get_bone_global_pose(head) * Vector3(0, 0.39, 0.61)
		if nose.x * signf(yaw) < 0.09:
			return false
	aim(0.0, 0.0)
	var rest := [rig.get_bone_global_pose(wrists[0]).origin, rig.get_bone_global_pose(wrists[1]).origin]
	for pick: int in range(2):
		pose(0, pick, 1)
		rig.force_update_all_bone_transforms()
		var moving := 1-pick
		var origin: Vector3 = rest[moving]
		if rig.get_bone_global_pose(wrists[moving]).origin.y < origin.y + 0.15:
			return false
		if not rig.get_bone_global_pose(wrists[pick]).origin.is_equal_approx(rest[pick]):
			return false
	pose(0, -1, 0)
	rig.force_update_all_bone_transforms()
	return rig.get_bone_global_pose(wrists[0]).origin.is_equal_approx(rest[0]) and rig.get_bone_global_pose(wrists[1]).origin.is_equal_approx(rest[1])
