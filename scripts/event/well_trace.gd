extends Node3D
## Transient traces in table coordinates. No physics bodies or run RNG.
const INK := preload("res://shaders/well_contact.gdshader")
const CENTER := Vector3(0,1.138,-1.48)
var shade := ShaderMaterial.new()
var motes := MultiMeshInstance3D.new()
var glow := OmniLight3D.new()
var pads := PackedVector3Array()
var strength := 0.0

func _init() -> void:
	pads.resize(10)
	var patch := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(8,4.8)
	patch.mesh = plane
	patch.position = CENTER
	shade.shader = INK
	patch.material_override = shade
	patch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(patch)
	var fleck := SphereMesh.new()
	fleck.radius = 0.011
	fleck.height = 0.022
	fleck.radial_segments = 6
	fleck.rings = 3
	var amber := StandardMaterial3D.new()
	amber.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	amber.albedo_color = Color("ffcb7d")
	amber.vertex_color_use_as_albedo = true
	fleck.material = amber
	var batch := MultiMesh.new()
	batch.transform_format = MultiMesh.TRANSFORM_3D
	batch.use_colors = true
	batch.mesh = fleck
	batch.instance_count = 65
	motes.multimesh = batch
	motes.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(motes)
	glow.light_color = Color("ffad5d")
	glow.omni_range = 2.36
	glow.light_energy = 0.0
	add_child(glow)

func trace(hands: RefCounted, well: Node3D, age: float, after: float) -> void:
	visible = after<3.18
	if not visible: return
	for i in 10:
		pads[i] = hands.pad(i/5,i%5)-CENTER
	var leaving := after>=2.36
	var t := clampf((3.18-after)/0.82 if leaving else age/0.89,0.0,1.0)
	strength = smoothstep(0.0,0.19,t)*(1.0-smoothstep(0.58,1.0,t))
	shade.set_shader_parameter("tips",pads)
	shade.set_shader_parameter("base",well.position-CENTER)
	shade.set_shader_parameter("presence",smoothstep(0.0,0.81,well.scale.x))
	shade.set_shader_parameter("summon",strength)
	shade.set_shader_parameter("contact_wave",clampf((age-0.71)/0.32,0.0,1.0))
	glow.position = well.position+Vector3(0,0.37,1.22)
	glow.light_energy = 0.96*strength
	motes.visible = strength>0.001
	if not motes.visible: return
	for i in 65:
		var u := clampf((t-0.064*(i%5)-0.11*absf(sin(i*3.1)))*1.68,0.0,1.0)
		var angle := TAU*(i%13)/13.0
		var start := CENTER+Vector3(1.84*cos(angle),0.012,1.38*sin(angle))
		var arc := sin(PI*u)
		angle += 0.66*u+0.23*arc*sin(i*5.7)
		var target := well.transform*Vector3(1.52*cos(angle),0.19+0.185*cos(i*7.3),1.1*sin(angle))
		var pos := start.lerp(target,u)+Vector3.UP*arc*(0.14+0.32*absf(cos(i*4.1)))
		var size := maxf(0.001,arc*strength*(1.0+0.37*cos(i*6.7)))
		motes.multimesh.set_instance_transform(i,Transform3D(Basis.from_scale(Vector3(1,1.95,1)*size),pos))
		motes.multimesh.set_instance_color(i,Color(1,0.72+0.22*cos(i*4.6),0.6))
