extends RefCounted
## The tabletop figure is articulated in its own local space. Boots stay planted.
const CRAFT := preload("res://scripts/event/relic_craft.gd")
var host: Node3D
var root := Node3D.new()
var chest := Node3D.new()
var helm := Node3D.new()
var legs: Array[Node3D] = []
var arms: Array[Node3D] = []
var fists: Array[Node3D] = []
var knees: Array[Node3D] = []
var mantle: Node3D
var iron: Material
var steel: Material
var gold: Material
var dark: Material
var cloth: Material
var rise := 0.0
var look := 0.0

func _turned(parent: Node3D, path: Array, m: Material, at: Vector3, depth := 1.0, folds := 0) -> Node3D:
	var profile := PackedVector2Array()
	for i in range(0,path.size(),2): profile.append(Vector2(path[i],path[i+1]))
	var piece: Node3D = host._piece(parent,CRAFT.turn(profile,folds,0.076 if folds else 0.0),m,at)
	piece.scale.z = depth
	return piece

func _init(owner: Node3D, parent: Node3D, old_iron: Material, plate: Material, trim: Material, mail: Material, fabric: Material) -> void:
	host = owner
	iron = old_iron
	steel = plate
	gold = trim
	dark = mail
	cloth = fabric
	parent.add_child(root)
	root.add_child(chest)
	chest.add_child(helm)
	# Fitted cuirass with overlapping faulds, a split mantle and rolled gorget.
	_turned(chest,[0.13,0.03,0.161,0.086,0.14,0.18,0.211,0.31,0.227,0.379,0.148,0.46,0.094,0.47],iron,Vector3.ZERO,0.76)
	_turned(chest,[0.161,0.16,0.221,0.32,0.22,0.37,0.148,0.444],steel,Vector3.ZERO,0.81)
	for k in 3:
		_turned(chest,[0.188-k*0.009,-0.048,0.165-k*0.009,0.014],iron if k<2 else gold,Vector3.UP*(0.034+k*0.052),0.82)
	_turned(chest,[0.152,0.429,0.143,0.462,0.10,0.48],gold,Vector3.ZERO,0.86)
	mantle = _turned(chest,[0.26,-0.30,0.244,-0.17,0.21,0.08,0.252,0.4,0.14,0.46],cloth,Vector3(0,0,-0.143),0.4,13)
	host._cut(chest,Vector3(0,0.302,0.167),Vector3(0.029,0.215,0.038),gold).rotation.x = 0.22
	host._cut(chest,Vector3(0,0.346,0.184),Vector3(0.166,0.032,0.022),gold)
	# Closed bascinet, recessed sight, brass nasal strip and pierced bevor.
	_turned(helm,[0.093,-0.117,0.142,-0.024,0.149,0.041,0.124,0.126,0.073,0.166,0.008,0.19],steel,Vector3.ZERO,1.12)
	_turned(helm,[0.114,-0.109,0.148,-0.03,0.153,0.025,0.152,0.044],dark,Vector3.ZERO,1.22)
	_turned(helm,[0.102,-0.127,0.153,-0.025,0.152,0.009],iron,Vector3.ZERO,1.24)
	_turned(helm,[0.157,0.043,0.159,0.059,0.14,0.074],gold,Vector3.ZERO,1.21)
	host._cut(helm,Vector3(0,0.001,0.183),Vector3(0.024,0.18,0.021),gold).rotation.x = 0.14
	host._cut(helm,Vector3(0,0.155,0.027),Vector3(0.024,0.052,0.193),gold).rotation.x = 0.35
	for i in 2:
		var s := i*2.0-1.0
		for j in 3:
			var x := (0.039+j*0.027)*s
			host._cut(helm,Vector3(x,-0.037,0.176-absf(x)*0.44),Vector3(0.012,0.041,0.019),dark).rotation.x = 0.38
		host._disc(helm,0.029,0.023,gold,Vector3(s*0.148,0.027,0),10).rotation.z = PI/2
		var shin := Node3D.new()
		var thigh := Node3D.new()
		var knee := Node3D.new()
		var elbow := Node3D.new()
		var fore := Node3D.new()
		var fist := Node3D.new()
		for n in [shin,thigh,knee,elbow,fore,fist]: root.add_child(n)
		legs.append(thigh)
		legs.append(shin)
		arms.append(elbow)
		arms.append(fore)
		fists.append(fist)
		knees.append(knee)
		var boot := Vector3(s*0.169,0.052,0.215 if i==0 else -0.32)
		host._cut(root,boot+Vector3.BACK*0.057,Vector3(0.145,0.10,0.265),dark)
		for j in 3:
			host._cut(root,boot+Vector3(0,0.044-0.011*j,0.059+j*0.044),Vector3(0.153,0.056,0.063),steel if j==0 else iron)
		_turned(thigh,[0.08,-0.20,0.10,-0.08,0.105,0.14,0.078,0.206],dark,Vector3.ZERO)
		_turned(shin,[0.076,-0.2,0.066,-0.106,0.096,0.12,0.087,0.21],steel,Vector3.ZERO)
		host._rim(shin,0.085,0.014,gold,Vector3.UP*0.124)
		_turned(knee,[0.039,-0.094,0.092,-0.06,0.103,0.036,0.069,0.087,0.01,0.093],iron,Vector3.ZERO,1.13)
		host._cut(knee,Vector3(0,0,0.10),Vector3(0.054,0.054,0.024),gold).rotation.z = PI/4
		_turned(elbow,[0.068,-0.145,0.085,-0.016,0.098,0.117,0.078,0.15],dark,Vector3.ZERO)
		_turned(elbow,[0.129,0.043,0.14,0.106,0.117,0.175,0.07,0.219,0.008,0.234],steel,Vector3.ZERO,1.04)
		host._rim(elbow,0.13,0.014,gold,Vector3.UP*0.058)
		host._rim(elbow,0.115,0.014,iron,Vector3.UP*0.013)
		_turned(fore,[0.065,-0.15,0.064,-0.091,0.085,0.073,0.088,0.141],steel,Vector3.ZERO)
		host._rim(fore,0.074,0.021,iron,Vector3.DOWN*0.083)
		_turned(fist,[0.035,-0.075,0.067,-0.052,0.071,0.03,0.039,0.068],dark,Vector3.ZERO)
		for j in 3:
			host._cut(fist,Vector3(0,0.029-0.03*j,0.052),Vector3(0.108,0.026,0.036),iron)

func _span(n: Node3D, a: Vector3, b: Vector3, length: float) -> void:
	n.position = (a+b)*0.5
	var axis := a-b
	n.basis = Basis(Quaternion(Vector3.UP,axis.normalized())).scaled_local(Vector3(1,axis.length()/length,1))

func pose(age: float, free_time: float, pull: float, bow: float) -> void:
	var inhale := sin(3.74*age)*0.007
	var start := smoothstep(0.06,0.39,free_time)
	var brace := smoothstep(0.22,0.68,free_time)
	var salute := smoothstep(0.81,1.295,free_time)
	var nod := sin(PI*smoothstep(1.21,1.97,free_time))
	rise = smoothstep(0.39,1.22,free_time)
	look = start-0.6*bow
	var hip := Vector3(-0.056*brace*(1.0-rise)+0.039*rise,0.355+0.468*rise,-0.088+0.063*rise)
	chest.position = hip
	chest.rotation.x = 0.25+inhale+0.12*pull+0.18*bow-0.29*rise+0.19*sin(PI*brace)
	chest.rotation.y = -0.12+0.32*rise-0.07*pull
	helm.position = Vector3(0,0.569+inhale,0.036)
	helm.rotation.x = 0.30+0.15*pull-0.42*look+0.19*bow+0.213*nod
	helm.rotation.y = 0.16+0.21*start-0.49*rise
	mantle.rotation.x = 0.24+0.27*sin(PI*rise)+0.032*sin(age*3.72)
	for i in 2:
		var s := i*2.0-1.0
		var h := hip+Vector3(s*0.128,0,0)
		var ankle := Vector3(s*0.169,0.105,0.215 if i==0 else -0.32)
		var delta := ankle-h
		var pole := Vector3(s*0.31,0,1.0).slide(delta.normalized()).normalized()
		var knee := (h+ankle)*0.5+pole*sqrt(maxf(0.0,0.405*0.405-0.25*delta.length_squared()))
		knee.y = maxf(knee.y,0.105)
		knees[i].position = knee
		_span(legs[2*i],h,knee,0.405)
		_span(legs[2*i+1],knee,ankle,0.405)
		var shoulder := chest.transform*Vector3(s*0.232,0.363,0)
		var reach := smoothstep(0.06+0.05*i,0.43+0.08*i,free_time)
		var hand := Vector3(s*0.159,0.484+0.11*pull,0.36)
		hand = hand.lerp(hip+Vector3(s*(0.34+0.11*sin(PI*rise)),-0.079-0.135*rise,0.265-0.171*rise),reach)
		if i==0:
			# Fist to breastplate once the supporting leg takes the weight.
			hand = hand.lerp(chest.transform*Vector3(-0.036,0.3,0.25),salute)
			hand.z += 0.129*sin(PI*salute)
		else:
			hand.z += 0.089*rise
		var d := hand-shoulder
		var bend := Vector3(s*0.56,-0.72,-0.65).slide(d.normalized()).normalized()
		var joint := (shoulder+hand)*0.5+bend*sqrt(maxf(0.0,0.285*0.285-0.25*d.length_squared()))
		_span(arms[i*2],shoulder,joint,0.285)
		_span(arms[i*2+1],joint,hand,0.285)
		fists[i].position = hand
		fists[i].rotation.z = s*(1.31-1.0*reach)+(0.94*salute if i==0 else 0.0)
