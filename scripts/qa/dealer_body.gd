extends Node3D
## Editor/CI study only. GLB is outside the player import graph.
var rig: Skeleton3D
var elbows: Array[int] = []
var wrists: Array[int] = []
var chest: int
var head: int
var beard: int
var eyes: Array[int] = []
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
		eyes.append(rig.find_bone("Blink"+suffix))
		for finger: int in range(4):
			digits.append(rig.find_bone("Digit"+suffix+str(finger)))
		elbows.append(rig.find_bone("Elbow"+suffix))
		wrists.append(rig.find_bone("Wrist"+suffix))
	if beard < 0 or eyes.has(-1) or digits.has(-1) or chest < 0 or elbows.has(-1) or wrists.has(-1):
		return false
	var meshes := model.find_children("*", "MeshInstance3D", true, false)
	for mesh: MeshInstance3D in meshes:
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

func reveal_head(_ink: Material) -> void:
	# Preserve the modeled eyes, skin, lips and hair as distinct lit surfaces.
	var shader := Shader.new()
	shader.code = """
shader_type spatial;
render_mode cull_disabled;
uniform vec4 pigment : source_color;
uniform float shine;
void fragment(){
	float x = UV.x-0.5;
	float y = (1.0-UV.y)*3.0;
	float rim = 1.0-smoothstep(0.14,0.32,abs(x));
	float shade = 1.0-smoothstep(2.01,2.23,y+abs(x)*0.30);
	float orbit = length(vec2((abs(x)-0.128)*8.0,(y-2.057)*14.0));
	float ao = (0.19+0.81*rim)*(0.10+0.9*shade)*(0.48+0.52*smoothstep(0.3,1.15,orbit));
	float planes = max(0.0,dot(normalize(vec3(-0.75,0.57,0.39)),NORMAL));
	float nose = exp(-pow(abs(x)*26.0,2.0)-pow(abs(y-1.983)*11.0,2.0));
	vec3 dye = pigment.rgb*(ao*(0.24+1.04*planes)+0.38*nose);
	ALBEDO = mix(dye,pigment.rgb,shine);
	EMISSION = ALBEDO*(0.085+shine*0.37);
	SPECULAR = 0.13;
	ROUGHNESS = 0.8;
}
"""
	for index: int in range(portrait.mesh.get_surface_count()):
		var source := portrait.mesh.surface_get_material(index) as StandardMaterial3D
		if source == null:
			continue
		var mat := ShaderMaterial.new()
		mat.shader = shader
		mat.set_shader_parameter("pigment",source.albedo_color)
		mat.set_shader_parameter("shine",1.0 if source.resource_name in ["Iris","Catchlight"] else (0.37 if source.resource_name == "Sclera" else 0.0))
		portrait.set_surface_override_material(index,mat)
	for part: String in ["Visage", "Cowl", "Mantlet"]:
		(rig.find_child(part, true, false) as MeshInstance3D).show()

func aim(yaw: float, pitch: float) -> void:
	rig.set_bone_pose_rotation(head, Quaternion(Vector3.UP, yaw) * Quaternion(Vector3.RIGHT, pitch))

func pose(time: float, selected: int, beat: float) -> void:
	var blink := 1.0 - smoothstep(0.015,0.122,absf(fposmod(time,4.8)-2.0))
	for eye: int in eyes:
		rig.set_bone_pose_scale(eye,Vector3(1.0,1.0-0.98*blink,1.0))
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

func check_motion() -> bool:
	pose(0, -1, 0)
	rig.force_update_all_bone_transforms()
	for yaw: float in [-0.17, 0.17]:
		aim(yaw, 0.085)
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
