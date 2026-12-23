extends Node3D
## Local to one FateCircle. No gameplay clocks or random draws.
const PRINT := preload("res://scripts/table/fate_table_print.gd")
const VELVET := preload("res://assets/pixel/table/fate_seal/velvet.webp")
const SURFACE := 1.086
var finish: ShaderMaterial
var clasp: Sprite3D
var flames: Array[MeshInstance3D] = []
var light: OmniLight3D
var phase := 0.0
var clock := 0.0
var strength := 0.0

func mount(stage: Node, road: bool) -> void:
	finish = stage._hide_material
	if finish != null:
		finish.set_shader_parameter("velvet",VELVET)
	clasp = _sprite(PRINT.SKULL,0.321,Vector3.ZERO,0.0)
	clasp.name = "SkullClasp"
	clasp.render_priority = 4
	if not road:
		# Avoid the two interactive folios on the road.
		var binding := _material(Color("391910"),0.12)
		var volume := BoxMesh.new()
		volume.size = Vector3(0.884,0.117,1.183)
		var book := Vector3(-3.34,1.148,1.28)
		_mesh(volume,book,binding).rotation.y = -0.24
		_sprite(Rect2(94,640,445,588),0.96,book+Vector3.UP*0.062,-0.24)
		_sprite(Rect2(652,636,531,586),1.02,Vector3(3.18,1.10,1.22),0.19).modulate = Color("bc9274")
		_coins()
	_candles()

func _exit_tree() -> void:
	if finish != null:
		finish.set_shader_parameter("ritual",Vector4.ZERO)
		finish.set_shader_parameter("velvet",null)

func _sprite(region: Rect2, width: float, at: Vector3, yaw: float) -> Sprite3D:
	var piece := Sprite3D.new()
	piece.texture = PRINT.RELICS
	piece.region_enabled = true
	piece.region_rect = region
	piece.pixel_size = width/region.size.x
	piece.position = at
	piece.basis = Basis(Vector3.UP,yaw)*Basis(Vector3.RIGHT,-PI/2)
	piece.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	add_child(piece)
	return piece

func _material(color: Color, metal: float, shine := 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.metallic = metal
	m.roughness = 0.72-0.38*metal
	m.emission_enabled = shine>0
	m.emission = color
	m.emission_energy_multiplier = shine
	return m

func _mesh(shape: Mesh, at: Vector3, m: Material) -> MeshInstance3D:
	var item := MeshInstance3D.new()
	item.mesh = shape
	item.material_override = m
	item.position = at
	item.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(item)
	return item

func _disc(r: float, h: float, at: Vector3, m: Material) -> void:
	var coin := CylinderMesh.new()
	coin.top_radius = r
	coin.bottom_radius = r
	coin.height = h
	coin.radial_segments = 24
	coin.rings = 1
	_mesh(coin,at,m)

func _coins() -> void:
	var brass := _material(Color("d79a4d"),0.64,0.15)
	var patina := _material(Color("814421"),0.56,0.17)
	for p in [Vector2(-3.47,0.21),Vector2(-3.21,0.08),Vector2(-3.42,-0.09),Vector2(-2.84,1.94),Vector2(3.47,0.24)]:
		var at := Vector3(p.x,SURFACE+0.018,p.y)
		_disc(0.115,0.031,at,brass)
		_disc(0.093,0.006,at+Vector3.UP*0.016,patina)
		var stamp := BoxMesh.new()
		stamp.size = Vector3(0.031,0.012,0.133)
		for arm in 3:
			_mesh(stamp,at+Vector3.UP*(0.02+arm*0.001),brass).rotation.y = p.x+p.y+arm*PI/3.0

func _candles() -> void:
	var metal := _material(Color("502813"),0.54,0.075)
	var wax := ShaderMaterial.new()
	wax.shader = Shader.new()
	wax.shader.code = """
shader_type spatial;
render_mode unshaded;
varying vec3 local;
void vertex() {
	local=VERTEX;
}
void fragment() {
	float side=clamp(dot(NORMAL,normalize(vec3(-0.48,0.25,0.86))),0.0,1.0);
	float stripe=sin(97.0*local.x+3.0*sin(65.0*local.z+local.y*5.0));
	float crown=smoothstep(0.025,0.37,local.y+stripe*0.016);
	float high=pow(side,14.0);
	vec3 base=mix(vec3(0.062,0.014,0.015),vec3(0.47,0.048,0.031),side*side);
	ALBEDO=base*(0.83+0.14*stripe)+vec3(0.16,0.082,0.061)*high+vec3(0.48,0.18,0.037)*crown;
}
"""
	var drip := _material(Color("a94126"),0.11,0.10)
	var ember := _material(Color("ff9826"),0.0,2.4)
	var soot := _material(Color("291412"),0)
	var base := Vector3(3.65,SURFACE,-0.48)
	_disc(0.367,0.061,base+Vector3.UP*0.032,metal)
	for i in 3:
		var h: float = [0.54,0.77,0.32][i]
		var foot := base+Vector3(cos(i*2.094)*0.184,0.063,sin(i*2.094)*0.184)
		_disc(0.146,h,foot+Vector3.UP*h/2,wax)
		var top := foot+Vector3.UP*h
		_disc(0.10,0.008,top,drip)
		_disc(0.041,0.009,top,soot)
		_disc(0.016,0.073,top+Vector3.UP*0.035,soot)
		for j in 7:
			var drop := SphereMesh.new()
			drop.radial_segments = 8
			drop.rings = 4
			drop.radius = 0.018+0.007*cos(j)
			drop.height = h*(0.29+0.21*cos(7*i+j*5))
			_mesh(drop,top+Vector3(sin(j*0.898)*0.144,0.01-drop.height*0.47,cos(j*0.898)*0.144),drip)
		var fire := SphereMesh.new()
		fire.radius = 0.043
		fire.height = 0.184
		fire.radial_segments = 10
		fire.rings = 5
		flames.append(_mesh(fire,top+Vector3.UP*0.128,ember))
	light = OmniLight3D.new()
	light.position = base+Vector3.UP*1.04
	light.light_color = Color("ff873c")
	light.omni_range = 1.68
	add_child(light)

func advance(delta: float, count: int, flight_time: float, center: Vector3, width: float, chains: Node3D) -> void:
	clock += delta
	for i in flames.size():
		var flicker := sin(clock*9.7+i)+0.65*sin(clock*13.1-i)
		flames[i].rotation.z = 0.15*flicker
		flames[i].scale.y = 1.0+0.12*flicker
	light.light_energy = 1.04+0.091*sin(clock*9.7)+0.047*sin(clock*13.1)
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
		finish.set_shader_parameter("ritual",Vector4(1,center.z,strength,shock))
	var strain := (1.0-release)*pow(charge,3.0)*(0.3+beat)
	chains.rotation.y = sin(31.0*clock)*strain*0.028
	chains.position.x = center.x+0.016*strain*sin(43.0*clock)
	clasp.visible = release<1.0
	if clasp.visible:
		clasp.position = center+Vector3(0.36*release,0.139*width+0.54*sin(PI*release),0.86*release)
		clasp.rotation.y = chains.rotation.y+release*4.0
		clasp.scale = Vector3.ONE*width*(1.0+0.048*strength)*(1.0-release)
		clasp.modulate = Color(1.13+strength*0.68,1.08,1.0,1.0-release)
