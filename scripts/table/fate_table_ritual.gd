extends Node3D
## Local to one FateCircle. No gameplay clocks or random draws.
const METAL := preload("res://scripts/table/fate_table_metalwork.gd")
const VELVET := preload("res://assets/pixel/table/fate_seal/velvet.webp")
const SURFACE := 1.086
const PROPS := preload("res://scripts/table/fate_table_props.gd")
var patina: ShaderMaterial
var finish: ShaderMaterial
var rim: ShaderMaterial
var clasp: MeshInstance3D
var plate: MeshInstance3D
var flames: Array[MeshInstance3D] = []
var light: OmniLight3D
var phase := 0.0
var clock := 0.0
var strength := 0.0

func mount(stage: Node, road: bool) -> void:
	finish = stage._hide_material
	var edge := stage.get_node_or_null("TurnedRim") as MeshInstance3D
	if edge != null:
		rim = edge.material_override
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
	light.omni_range = 2.03
	light.light_color = Color("ffac59")
	add_child(light)

func _exit_tree() -> void:
	if rim != null:
		rim.set_shader_parameter("firelight",Vector3.ZERO)
	if finish != null:
		finish.set_shader_parameter("firelight",Vector3.ZERO)
		finish.set_shader_parameter("ritual",Vector4.ZERO)
		finish.set_shader_parameter("velvet",null)

func advance(delta: float, count: int, flight_time: float, center: Vector3, width: float, chains: Node3D) -> void:
	clock += delta
	# One slow cross-draught, three different wicks. Drive the flame,
	# wax and reflections together without three more shadow maps.
	var wind := sin(2.73*clock)+0.42*sin(4.21*clock+1.14)
	var power_w := Vector3.ZERO
	for i in flames.size():
		var flutter := sin(clock*(7.7+i*0.51)+i*2.4)+0.58*sin(clock*12.4-i)
		var flame := flames[i]
		var glow := 1.0+0.105*wind+0.085*flutter
		flame.rotation.z = 0.094*wind+0.081*flutter
		flame.scale.y = glow*(1.08-0.075*i)
		power_w[i] = glow*glow*(1.0-0.11*i)
	var energy := power_w.dot(Vector3(0.45,0.37,0.28))
	light.light_energy = 1.27*energy
	light.position = PROPS.TRAY+Vector3(0.032*wind,SURFACE+0.67+0.076*energy,0.015*wind)
	if rim != null:
		rim.set_shader_parameter("firelight",power_w)
	if finish != null:
		finish.set_shader_parameter("firelight",power_w)
	patina.set_shader_parameter("firelight",power_w)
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
