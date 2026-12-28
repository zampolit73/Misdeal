extends RefCounted
## One clock for the stack, its light, plume and embers. No scene timers or run RNG.
const CRAFT := preload("res://scripts/event/relic_craft.gd")
const FIRE := preload("res://shaders/camp_fire.gdshader")
const CHAR := preload("res://shaders/camp_char.gdshader")
const TOP := Vector3(0.025,0.393,0.09)
const END := Vector3(0,0.654,0)
var host: Node3D
var root: Node3D
var veneers: Array[ShaderMaterial] = []
var plumes: Array[ShaderMaterial] = []
var fuel: Node3D
var flare := OmniLight3D.new()
var sparks := MultiMeshInstance3D.new()
var fire := 0.0
var haze := 0.0
var kicked := false
var charcoal: StandardMaterial3D
var edge: StandardMaterial3D

func _init(parent: Node3D, scene: Node3D) -> void:
	host = parent
	root = scene
	charcoal = _rock("302827")
	edge = _rock("91603c")
	var shale := [_rock("807168"),_rock("514845"),_rock("625852"),_rock("524e4f")]
	host._disc(root,0.96,0.051,charcoal,Vector3.UP*0.026).scale.z = 0.66
	var rng := RandomNumberGenerator.new()
	rng.seed = 782
	for i in 17:
		var a := TAU*(i+rng.randf_range(-0.108,0.108))/17
		var p := Vector3(1.01*cos(a),0,0.643*sin(a))
		var r := 0.193+0.034*cos(i*1.6)
		var size := Vector3(r,rng.randf_range(0.12,0.237),0.17+0.04*sin(i*1.9))
		var stone: Node3D = host._piece(root,_shard(rng,size),shale[i%4],p)
		stone.rotation.y = -a+0.34*sin(i*1.3)
	for i in 31:
		var a := i*2.3999
		var r := sqrt((i+0.5)/31.0)*0.895
		var point := Vector3(r*cos(a),0.053,0.609*r*sin(a))
		var shard: Node3D = host._piece(root,_shard(rng,Vector3(0.117,0.056+rng.randf()*0.071,0.09)),charcoal if i%3 else shale[1],point)
		shard.rotation.y = a
	_log(Vector3(0.02,0.206,-0.11),0.69,0.119,-0.54,0.03)
	_log(Vector3(-0.006,0.212,0.139),0.69,0.112,0.64,-0.068)
	fuel = _log(TOP,END.y,0.103,0.25,0.068)
	_log(Vector3(0.103,0.372,-0.20),0.533,0.089,-0.24,-0.13)
	flare.omni_range = 2.34
	flare.light_color = Color("ff9a4c")
	flare.light_energy = 0.0
	root.add_child(flare)

# Angular fractured rim, with a level base and an offset chipped crown.
func _shard(rng: RandomNumberGenerator, size: Vector3) -> Mesh:
	var mesh := SurfaceTool.new()
	mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
	var ring := PackedVector3Array()
	for i in 8:
		var a := i*TAU/8.0+rng.randf_range(-0.11,0.11)
		var d := Vector3(cos(a),0,-sin(a))*rng.randf_range(0.84,1.16)
		ring.append(size*d*0.86)
		ring.append(size*(d+Vector3.UP*rng.randf_range(0.34,0.69)))
		ring.append(size*(d*rng.randf_range(0.42,0.78)+Vector3(0.092,rng.randf_range(0.78,1.0),0.1)))
	ring.append(size*Vector3(0.15,1.04,0.07))
	mesh.set_smooth_group(-1)
	for i in 8:
		var a := 3*i
		var b := (a+3)%24
		for index: int in [a,a+1,b,b,a+1,b+1,a+1,a+2,b+1,b+1,a+2,b+2,a+2,24,b+2]:
			mesh.add_vertex(ring[index])
	mesh.generate_normals()
	return mesh.commit()

func _rock(hex: String) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(hex)
	CRAFT.finish(mat,2.1,0.85,0.98)
	return mat

func _log(center: Vector3, span: float, radius: float, heading: float, tilt: float) -> Node3D:
	var mat := ShaderMaterial.new()
	mat.shader = CHAR
	mat.set_shader_parameter("phase",veneers.size()*8.71)
	mat.set_shader_parameter("origin",root.global_position)
	veneers.append(mat)
	var rings := PackedVector2Array()
	for i in 10:
		rings.append(Vector2(radius*(1.04+0.067*sin(i*2.7)-0.011*i),span*(2.0*i/9.0-1.0)))
	var stick: Node3D = host._piece(root,CRAFT.turn(rings,11,0.042),mat,center)
	stick.rotation = Vector3(0,heading,PI/2+tilt)
	for side: float in [-1.0,1.0]:
		var end := Vector3.UP*side*span
		host._disc(stick,radius*0.977,0.012,edge,end,12)
		for j in 2:
			host._rim(stick,radius*(0.39+0.41*j),0.007,charcoal,end+Vector3.UP*0.006*side)
	return stick

# These transient layers have their own exposure, independent of the ash front.
func ignite() -> void:
	for i in 4:
		var vapour := i==3
		var mat := ShaderMaterial.new()
		mat.shader = FIRE
		mat.render_priority = -1 if vapour else 0
		mat.set_shader_parameter("phase",i*13.47)
		mat.set_shader_parameter("plume",vapour)
		var quad := QuadMesh.new()
		quad.size = [Vector2(1.49,1.34),Vector2(1.06,1.02),Vector2(1.10,0.815),Vector2(1.98,2.07)][i]
		var p := [Vector3(-0.07,0.22,-0.08),Vector3(0.246,0.245,0.082),Vector3(-0.21,0.135,0.324),Vector3(0.01,0.235,0.19)][i] as Vector3
		var sheet: MeshInstance3D = host._piece(root,quad,mat,p+Vector3.UP*quad.size.y/2)
		sheet.rotation.y = [0.0,0.25,-0.15,0.0][i]
		sheet.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		plumes.append(mat)
	var grain := BoxMesh.new()
	grain.size = Vector3(0.019,0.037,0.012)
	var hot := StandardMaterial3D.new()
	hot.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	hot.vertex_color_use_as_albedo = true
	grain.material = hot
	var batch := MultiMesh.new()
	batch.transform_format = MultiMesh.TRANSFORM_3D
	batch.use_colors = true
	batch.mesh = grain
	batch.instance_count = 57
	sparks.multimesh = batch
	sparks.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(sparks)

func roll(push: float) -> Vector3:
	# The poker follows the moving cut face until the stick is seated again.
	fuel.position = TOP+Vector3(0.223*push,0.056*sin(push*PI)-0.063*push,-0.092*push)
	fuel.rotation = Vector3(0,0.25-0.23*push,PI/2+0.068+0.17*sin(PI*push))
	fuel.rotate_object_local(Vector3.UP,1.87*push)
	return fuel.transform*END

func advance(age: float, t: float, fill: float, boost: float, fade: float) -> void:
	var glow := smoothstep(0.18,0.81,fill)
	var pulse := 0.08*sin(13.1*age)+0.045*sin(23.63*age+1.6)+0.12*sin(4.3*age)
	fire = glow*(0.84+0.41*boost+pulse)*(1.0-fade)
	haze = glow*(0.324+0.09*boost+0.534*fade)
	flare.position = Vector3(0.082*sin(age*6.2),0.61+0.53*pulse,0.10)
	flare.light_energy = 2.48*fire+0.39*glow
	for mat in plumes:
		mat.set_shader_parameter("seconds",age)
		mat.set_shader_parameter("strength",fire)
		mat.set_shader_parameter("smoke",haze)
		mat.set_shader_parameter("draft",0.055*sin(age*2.6)+0.14*boost)
	for mat in veneers:
		mat.set_shader_parameter("seconds",age)
		mat.set_shader_parameter("heat",glow*0.45+0.71*fire)
		mat.set_shader_parameter("fill",fill)
	for i in sparks.multimesh.instance_count:
		var spray := i>=23
		var u := fposmod(0.6321*i+age*(0.61+0.17*sin(i*5.1)),1.0)
		var tilt := 0.59*sin(i*7.15)
		var pos := Vector3(tilt+0.14*sin(i+u*4.5)*u,0.15+(0.87+0.43*cos(i*4.67))*u,0.236*cos(i*2.4)+0.39*u)
		var scale := (0.67+0.53*cos(i*4.7))*sin(PI*u)*fire
		if spray:
			var s := maxf(0,t-0.456-0.16*fposmod(i*0.688,1.0))
			var duration := 0.67+0.246*sin(i*1.74)
			u = clampf(s/duration,0,1)
			var drift := (1.0-exp(-s*2.55))*1.27
			pos = Vector3(-0.361+drift*(0.33+sin(3.67*i)),0.33+3.96*duration*s-4.09*s*s,0.18+drift*(0.23+0.31*cos(i*0.42)))
			scale = sin(PI*u)*(0.85+0.47*cos(i))*glow
			if scale>0.4: kicked = true
		var basis := Basis.from_euler(Vector3(i+u*13.,i,tilt+u*3.9)).scaled(Vector3.ONE*maxf(0.0001,scale))
		sparks.multimesh.set_instance_transform(i,Transform3D(basis,pos))
		var ink := Color("e7c395") if i%5==0 else Color("ffdc82").lerp(Color("db4514"),u)
		sparks.multimesh.set_instance_color(i,ink)
