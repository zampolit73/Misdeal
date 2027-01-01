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
var smoke: ShaderMaterial
var hall: Node
var last_focus := -1
var gust := 0.0
var _in_pavilion := false
var state := Vector4.ZERO
var phase := 0.0
var clock := 0.0
var strength := 0.0

func mount(stage: Node, road: bool) -> void:
	hall = stage
	_in_pavilion = road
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
	_air()

# One instanced pass. The three plumes use wick positions, the motes stay
# in world space so leaning over the table does not move them with the lens.
func _air() -> void:
	var air := MultiMeshInstance3D.new()
	air.name = "CandleAir"
	var batch := MultiMesh.new()
	batch.transform_format = MultiMesh.TRANSFORM_3D
	batch.mesh = QuadMesh.new()
	batch.instance_count = 33
	for i in batch.instance_count:
		var anchor := Vector3(3.24*sin(i*4.78),1.28+0.74*fposmod(i*0.733,1.0),1.46*cos(1.82*i))
		if i<3:
			anchor = flames[i].position
		batch.set_instance_transform(i,Transform3D(Basis.IDENTITY,anchor))
	air.multimesh = batch
	air.custom_aabb = AABB(Vector3(-4.6,0.9,-2.4),Vector3(9.2,2.7,5.0))
	air.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	smoke = ShaderMaterial.new()
	smoke.shader = Shader.new()
	smoke.shader.code = AIR
	air.material_override = smoke
	add_child(air)

const AIR := """
shader_type spatial;
render_mode unshaded,blend_mix,cull_disabled,depth_draw_never;
uniform vec4 draft;
varying float seed;
varying float particle;
void vertex(){
	float i=float(INSTANCE_ID);
	seed=i*3.17;
	particle=step(2.5,i);
	vec3 origin=MODEL_MATRIX[3].xyz;
	float t=draft.x;
	vec2 v=VERTEX.xy;
	if(particle<0.5){
		origin.y-=draft.z*vec3(0.29,0.176,0.107)[INSTANCE_ID];
		v.y=(v.y+0.5)*0.68+0.015;
		v.x*=0.43;
	}else{
		origin+=vec3(0.28*sin(t*0.57+seed),0.23*cos(t*0.83+seed),0.29*sin(t*0.33+seed));
		v*=0.011+0.014*fract(i*0.382);
	}
	vec3 world=origin+INV_VIEW_MATRIX[0].xyz*v.x+INV_VIEW_MATRIX[1].xyz*v.y;
	POSITION=PROJECTION_MATRIX*VIEW_MATRIX*vec4(world,1.0);
}
void fragment(){
	float t=draft.x;
	float y=1.0-UV.y;
	if(particle<0.5){
		float x=UV.x-0.5+y*(0.132*sin(8.1*y-2.6*t+seed)+0.095*sin(y*14.0-4.4*t)+0.18*draft.y);
		float plume=1.0-smoothstep(0.0,0.065+0.23*y,abs(x));
		float puff=0.69+0.29*sin(y*21.0-5.1*t+seed);
		ALBEDO=vec3(0.66,0.62,0.59);
		ALPHA=plume*puff*(0.058+0.33*draft.w)*smoothstep(0.0,0.22,y)*(1.0-smoothstep(0.32,0.94,y));
	}else{
		float life=0.5+0.5*sin(t*1.56+seed);
		ALBEDO=mix(vec3(0.68,0.79,1.0),vec3(1.0,0.74,0.38),fract(seed));
		ALPHA=(1.0-smoothstep(0.05,0.49,length(UV-0.5)))*life*life*0.49;
	}
}
"""

func _exit_tree() -> void:
	if rim != null:
		rim.set_shader_parameter("firelight",Vector3.ZERO)
		rim.set_shader_parameter("omens",Vector4.ZERO)
	if is_instance_valid(hall) and hall.has_method("table_wake"):
		hall.table_wake(Vector4.ZERO)
	if finish != null:
		finish.set_shader_parameter("firelight",Vector3.ZERO)
		finish.set_shader_parameter("omens",Vector4.ZERO)
		finish.set_shader_parameter("ritual",Vector4.ZERO)
		finish.set_shader_parameter("velvet",null)

func advance(delta: float, count: int, flight_time: float, center: Vector3, width: float, chains: Node3D) -> void:
	clock += delta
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
	# Progress is derived from resolved cards, so a save reload, F4 or
	# a trip to the road cannot advance the burn or replay the snuff.
	var melt := smoothstep(5.1,11.6,done)
	var veins := smoothstep(2.0,6.0,done)*(1.0-release)
	var intake := smoothstep(10.0,11.0,done)*(1.0-release)
	var snuff := 0.0
	if last:
		snuff = smoothstep(-0.12,0.065,flight_time)*(1.0-smoothstep(0.23,0.72,flight_time))
	var echo := smoothstep(8.0,10.0,done)*strength*(1.0-release)
	state = Vector4(veins,echo,melt,snuff)
	if hall.has_method("table_wake"):
		hall.table_wake(state)
		var focus: int = hall.inspected
		if focus!=last_focus:
			last_focus = focus
			gust = 0.68
		gust = maxf(gust-delta*2.65,0.0)
	# Dealer sweep and pressure wave from a real landing.
	var draught := gust+exp(-absf(flight_time+0.09)*8.0)
	if hall.has_method("table_wake"):
		draught += 0.74*clampf(hall.wrist_speed,0.0,1.0)
	var wind := sin(2.73*clock)+0.42*sin(4.21*clock+1.14)+1.41*draught
	# The three wicks bend at their roots. Never override the XIII snuff,
	# nor change the temperature or timing of a card landing.
	var air := Vector3.ZERO
	if _in_pavilion and hall.body_study!=null:
		air = hall.body_study.road_air
	var power_w := Vector3.ZERO
	for i in flames.size():
		var flutter := sin(clock*(7.7+i*0.51)+i*2.4)+0.58*sin(clock*12.4-i)
		var flame := flames[i]
		var glow := (1.0+0.105*wind+0.085*flutter)*(1.0-snuff)
		var draft := air.x*(0.89+0.08*sin(8.3*air.y-0.78*i))
		glow *= 1.0-air.z*(0.26+0.15*i)
		flame.visible = glow>0.055
		flame.rotation.z = 0.094*wind+0.081*flutter-0.61*draft
		flame.rotation.y = -0.79*intake
		flame.scale.y = maxf(0.016,glow*(1.08-0.075*i))
		flame.position.y = SURFACE+float([0.806,0.553,0.363][i])-melt*float([0.29,0.176,0.107][i])
		power_w[i] = glow*glow*(1.0-0.11*i)
	var energy := power_w.dot(Vector3(0.45,0.37,0.28))
	light.light_energy = 1.27*energy
	if _in_pavilion and hall.body_study!=null and hall.body_study.signet_light!=null:
		hall.body_study.signet_light.set_shader_parameter("reflected_wick",Vector2(energy,air.x))
	light.position = PROPS.TRAY+Vector3(0.032*wind+0.085*air.x,SURFACE+0.67+0.076*energy-0.205*melt,0.015*wind)
	smoke.set_shader_parameter("draft",Vector4(clock,wind-2.2*air.x,melt,snuff))
	if rim != null:
		rim.set_shader_parameter("firelight",power_w)
		rim.set_shader_parameter("omens",state)
	if finish != null:
		finish.set_shader_parameter("firelight",power_w)
		finish.set_shader_parameter("omens",state)
	patina.set_shader_parameter("omens",state)
	patina.set_shader_parameter("seconds",clock)
	patina.set_shader_parameter("firelight",power_w)
	patina.set_shader_parameter("flicker",light.light_energy)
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
