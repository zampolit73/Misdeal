extends RefCounted
## A reliquary cut from slate, with two counter-rotating leaves. All coordinates
## below are relative to the plinth. Each bronze pull owns its contact point.
const CRAFT := preload("res://scripts/event/relic_craft.gd")
const DIAL := preload("res://shaders/moon_dial.gdshader")
const HINGE := 0.645
const CREST := Vector3(0,1.368,0.114)
var host: Node3D
var frame: Node3D
var doors: Array[Node3D] = []
var studs: Array[Node3D] = []
var bolts: Array[Node3D] = []
var crown := Node3D.new()
var moon: ShaderMaterial
var stone := _surface("716b62",0.06,0.14,1.33)
var edge := _surface("aa9575",0.16,0.19,0.83)
var metal := _surface("c28a4c",0.73,0.24,0.49)
var gold := _surface("eeb866",0.72,0.38,0.25)
var black := _surface("15212b",0.37,0.20,0.45)
var bronze := _surface("366161",0.63,0.18,0.76)
var fire := _surface("ffba51",0.15,1.53,0.17)
var ice := _surface("76dcff",0.21,0.31,0.14)
var red := _surface("a12520",0.15,0.24,0.44)
var paper := _surface("eac48b",0.0,0.37,0.18)

func _surface(hex: String, alloy: float, glow: float, relief: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(hex)
	m.emission_enabled = true
	m.emission = m.albedo_color
	m.emission_energy_multiplier = glow
	m.metallic = alloy
	CRAFT.finish(m,1.65,relief,0.93)
	return m

func _init(parent: Node3D, mount: Node3D, kept: bool, origin: Vector3) -> void:
	host = parent
	frame = mount
	paper.albedo_texture = CRAFT.vellum
	block(frame,Vector3(0,0.054,0),Vector3(2.71,0.108,0.994),stone)
	block(frame,Vector3(0,0.116,0),Vector3(2.61,0.026,0.92),metal)
	block(frame,Vector3(0,0.156,0),Vector3(2.52,0.059,0.857),edge)
	block(frame,Vector3(0,0.604,-0.258),Vector3(1.56,0.876,0.227),black)
	block(frame,Vector3(0,1.119,-0.171),Vector3(1.327,0.16,0.39),bronze)
	block(frame,Vector3(0,1.277,-0.16),Vector3(0.759,0.294,0.361),black)
	for h in 2:
		var side := h*2.0-1.0
		_arch(side)
		_column(side)
		_leaf(side)
	_lock(kept,origin)

func block(root: Node3D, p: Vector3, size: Vector3, m: Material) -> Node3D:
	return host._cut(root,p,size,m)

func face(root: Node3D, p: Vector3, r: float, depth: float, m: Material, sides:=24) -> Node3D:
	var part: Node3D = host._disc(root,r,depth,m,p,sides)
	part.rotation.x = PI*0.5
	return part

func ring(root: Node3D, p: Vector3, r: float, wire: float, m: Material) -> Node3D:
	var part: Node3D = host._rim(root,r,wire,m,p)
	part.rotation.x = PI*0.5
	return part

func _rib_point(side: float, t: float) -> Vector3:
	# Two centres give a pointed arch instead of a semicircular lintel.
	var a := t*1.017
	return Vector3(side*(1.194*cos(a)-0.627),1.045+0.788*sin(a),0)

func _arch(side: float) -> void:
	for j in 7:
		var a := _rib_point(side,j/7.0)
		var b := _rib_point(side,(j+1)/7.0)
		var axis := b-a
		var center := (a+b)*0.5
		var angle := atan2(-axis.x,axis.y)
		var span := axis.length()
		block(frame,center,Vector3(0.225,span*1.062,0.239),edge if j%3==1 else stone).rotation.z = angle
		block(frame,center+Vector3.BACK*0.132,Vector3(0.064,span*1.09,0.037),metal).rotation.z = angle
		face(frame,center+Vector3.BACK*0.157,0.018,0.021,gold,8)
	# Narrow side chapels, with a stepped spire and pairs of inset shafts.
	var x := 1.049*side
	block(frame,Vector3(x,0.558,-0.132),Vector3(0.338,0.753,0.43),stone)
	block(frame,Vector3(x,0.571,0.088),Vector3(0.241,0.598,0.026),black)
	for k in 3:
		var line_x := x+(k-1)*0.076
		var high := 0.327 if k==1 else 0.215
		block(frame,Vector3(line_x,0.479+high*0.5,0.109),Vector3(0.025,high,0.02),metal)
		block(frame,Vector3(line_x,0.488+high,0.113),Vector3(0.043,0.043,0.021),gold).rotation.z = PI/4
	ring(frame,Vector3(x,0.387,0.124),0.079,0.012,metal)
	face(frame,Vector3(x,0.387,0.125),0.039,0.025,fire,8)
	block(frame,Vector3(x,0.937,-0.124),Vector3(0.39,0.079,0.498),edge)
	var profile := PackedVector2Array([Vector2(0.198,0),Vector2(0.152,0.095),Vector2(0.105,0.111),Vector2(0.126,0.136),Vector2(0.029,0.347),Vector2(0.001,0.395)])
	host._piece(frame,CRAFT.turn(profile,8,0.15),bronze,Vector3(x,0.971,-0.126))
	host._rim(frame,0.121,0.015,metal,Vector3(x,1.104,-0.126))

func _column(side: float) -> void:
	var foot := Vector3(side*0.774,0.182,0.055)
	var profile := PackedVector2Array([Vector2(0.173,0),Vector2(0.173,0.086),Vector2(0.118,0.145),Vector2(0.095,0.224),Vector2(0.095,0.703),Vector2(0.132,0.763),Vector2(0.167,0.832),Vector2(0.167,0.89),Vector2(0.004,0.902)])
	host._piece(frame,CRAFT.turn(profile,12,0.057),edge,foot)
	for y: float in [0.094,0.19,0.703,0.848]:
		host._rim(frame,0.162 if y<0.1 or y>0.8 else 0.109,0.021,metal,foot+Vector3.UP*y)
	for i in 3:
		var a := (i-1)*0.941
		host._disc(frame,0.019,0.521,bronze,foot+Vector3(0.091*sin(a),0.447,0.091*cos(a)),8)
	var finial := Vector3(foot.x,1.111,foot.z)
	block(frame,finial,Vector3(0.312,0.102,0.335),stone)
	host._disc(frame,0.102,0.048,metal,finial+Vector3.UP*0.074,12)
	var flame: Node3D = host._bead(frame,0.058,fire)
	flame.position = finial+Vector3.UP*0.18
	flame.scale = Vector3(0.68,1.86,0.68)

func _leaf(side: float) -> void:
	var leaf := Node3D.new()
	frame.add_child(leaf)
	doors.append(leaf)
	leaf.position = Vector3(HINGE*side,0.205,0.029)
	var x := -side*0.321
	block(leaf,Vector3(x,0.404,0),Vector3(0.637,0.793,0.089),bronze)
	block(leaf,Vector3(x,0.404,0.051),Vector3(0.523,0.702,0.023),black)
	for i in 3:
		var dx := x+(i-1)*0.154
		var y := 0.579 if i==1 else 0.481
		block(leaf,Vector3(dx,0.097+y*0.5,0.074),Vector3(0.109,y,0.024),bronze)
		block(leaf,Vector3(dx,0.091+y,0.076),Vector3(0.079,0.079,0.026),bronze).rotation.z = PI/4
		block(leaf,Vector3(dx,0.094+y*0.5,0.098),Vector3(0.016,y,0.012),metal)
	for y: float in [0.124,0.46,0.727]:
		block(leaf,Vector3(x,y,0.101),Vector3(0.623,0.047,0.039),metal)
		for k in 3:
			face(leaf,Vector3(x+(k-1)*0.243,y,0.128),0.017,0.016,gold,8)
		host._disc(leaf,0.047,0.142,metal,Vector3(0,y,0),10)
	var bolt := block(leaf,Vector3(x,0.267,0.112),Vector3(0.405,0.061,0.059),gold)
	bolts.append(bolt)
	face(leaf,Vector3(x,0.459,0.132),0.112,0.059,black,10)
	ring(leaf,Vector3(x,0.459,0.167),0.093,0.016,gold)
	ring(leaf,Vector3(x,0.372,0.179),0.081,0.016,metal)
	var stud := face(leaf,Vector3(x,0.459,0.181),0.062,0.049,ice,10)
	studs.append(stud)

func _lock(kept: bool, origin: Vector3) -> void:
	frame.add_child(crown)
	crown.position = CREST
	face(crown,Vector3.ZERO,0.349,0.113,black,32)
	ring(crown,Vector3.BACK*0.062,0.336,0.022,metal)
	ring(crown,Vector3.BACK*0.075,0.279,0.014,gold)
	for i in 13:
		var a := TAU*i/13.0
		var stud := face(crown,Vector3(0.311*sin(a),0.311*cos(a),0.083),0.016,0.018,edge,6)
		stud.rotation.y = a
	if kept:
		moon = ShaderMaterial.new()
		moon.shader = DIAL
		moon.set_shader_parameter("band",2)
		moon.set_shader_parameter("origin",origin)
		moon.set_shader_parameter("radius",0.268)
		face(crown,Vector3.BACK*0.083,0.268,0.046,moon,48)
	else:
		# The brass socket is empty. No copy of the lost seal.
		face(crown,Vector3.BACK*0.067,0.247,0.025,bronze,13)
		face(crown,Vector3(0,0.054,0.089),0.097,0.024,black)
		block(crown,Vector3(0,-0.063,0.09),Vector3(0.089,0.183,0.023),black)
		ring(crown,Vector3.BACK*0.091,0.214,0.014,metal)
