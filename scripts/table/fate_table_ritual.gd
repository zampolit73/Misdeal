extends Node3D
## Local to one FateCircle. No gameplay clocks or random draws.
const METAL := preload("res://scripts/table/fate_table_metalwork.gd")
const VELVET := preload("res://assets/pixel/table/fate_seal/velvet.webp")
const SURFACE := 1.086
const PROPS := preload("res://scripts/table/fate_table_props.gd")
var patina: ShaderMaterial
var finish: ShaderMaterial
var clasp: MeshInstance3D
var plate: MeshInstance3D
var flames: Array[MeshInstance3D] = []
var light: OmniLight3D
var phase := 0.0
var clock := 0.0
var strength := 0.0

func mount(stage: Node, road: bool) -> void:
	finish = stage._hide_material
	if finish != null:
		finish.set_shader_parameter("velvet",VELVET)
		finish.set_shader_parameter("desk_book",not road)
	clasp = METAL.make(METAL.SKULL)
	plate = METAL.make(METAL.SEAL)
	add_child(plate)
	add_child(clasp)
	var smith := PROPS.new()
	var furniture := smith.build(self,road,SURFACE)
	patina = furniture.material_override
	var wick := PROPS.fire_quad()
	for base in smith.wicks:
		var flame := MeshInstance3D.new()
		flame.mesh = wick
		flame.position = base+Vector3.UP*SURFACE
		flame.extra_cull_margin = 0.36
		flame.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(flame)
		flames.append(flame)
	light = OmniLight3D.new()
	light.position = PROPS.TRAY+Vector3.UP*(SURFACE+0.95)
	light.light_color = Color("ff873c")
	light.omni_range = 1.68
	add_child(light)

func _exit_tree() -> void:
	if finish != null:
		finish.set_shader_parameter("ritual",Vector4.ZERO)
		finish.set_shader_parameter("velvet",null)

func advance(delta: float, count: int, flight_time: float, center: Vector3, width: float, chains: Node3D) -> void:
	clock += delta
	for i in flames.size():
		var flicker := sin(clock*9.7+i)+0.65*sin(clock*13.1-i)
		flames[i].rotation.z = 0.094*flicker
		flames[i].scale.y = 1.0+0.082*flicker
	light.light_energy = 1.04+0.091*sin(clock*9.7)+0.047*sin(clock*13.1)
	patina.set_shader_parameter("flicker",light.light_energy)
	# Ramp up on landing, never anticipate the next offer. The final surge
	# dies back after the lock breaks so the boss illustration stays legible.
	var done := maxf(0,count-1.0+smoothstep(-0.32,0.06,flight_time))
	var charge := clampf(done/11.0,0.0,1.0)
	phase = fmod(phase+delta*lerpf(2.1,6.35,charge*charge),TAU)
	var beat := pow(0.5+0.5*sin(phase),3.0)
	var last := count == 12
	var release := smoothstep(0.0,0.68,flight_time) if last else 0.0
	strength = lerpf(0.018+0.28*charge+0.66*charge*charge*beat,0.035,release)
	var shock := 0.0
	if count>0 and count%4==0:
		shock = smoothstep(-0.15,0.025,flight_time)*(1.0-smoothstep(0.025,0.57,flight_time))
	if finish != null:
		finish.set_shader_parameter("wick_light",light.light_energy)
		finish.set_shader_parameter("ritual",Vector4(1,center.z,strength,shock))
	var strain := (1.0-release)*pow(charge,3.0)*(0.3+beat)
	chains.rotation.y = sin(31.0*clock)*strain*0.012
	chains.position.x = center.x+0.007*strain*sin(43.0*clock)
	var power := Vector2(strength,shock)
	chains.temper(power)
	plate.visible = not last or flight_time<0.19
	if plate.visible:
		plate.position = center
		plate.scale = Vector3.ONE*width
		plate.rotation.z = -PI*smoothstep(0.02,0.36,flight_time) if last else 0.0
		plate.material_override.set_shader_parameter("breath",power)
		var straps := Vector3.ONE
		for i in 3:
			var gate := (i+1)*4
			if count>=gate:
				straps[i] = 1.0-smoothstep(0.0,0.25,flight_time) if gate==count else 0.0
		plate.material_override.set_shader_parameter("straps",straps)
	clasp.visible = release<1.0
	if clasp.visible:
		var flight := sin(PI*release)
		var grip := 1.0-release
		clasp.position = center+Vector3(0.43*release,0.148*width+0.57*flight,0.86*release)
		clasp.rotation = Vector3(-0.84*flight,chains.rotation.y+release*4.0,-0.61*flight)
		clasp.scale = Vector3.ONE*width*(1.0+0.033*strength)*grip
		clasp.material_override.set_shader_parameter("breath",power)
