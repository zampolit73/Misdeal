extends RefCounted
## Props in the dealer's right hand. The visor, roll and tools share a tabletop origin.
const CRAFT := preload("res://scripts/event/relic_craft.gd")
const KIT := Vector3(1.563,0.035,0.072)
const RACK := Vector3(1.91,0.282,-0.008)
var host: Node3D
var scene: Node3D
var helm := Node3D.new()
var tools: Array[Node3D] = []
var coins: Array[Node3D] = []
var links: Array[Node3D] = []
var iron: StandardMaterial3D
var gold: StandardMaterial3D
var lining: StandardMaterial3D
var bright: StandardMaterial3D
var hide: StandardMaterial3D
var scar: StandardMaterial3D
var rune: StandardMaterial3D

func _finish(hex: String, metal: float, emission: float, roughness: float) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(hex)
	mat.metallic = metal
	mat.emission_enabled = true
	mat.emission = mat.albedo_color
	mat.emission_energy_multiplier = emission
	CRAFT.finish(mat,1.94,0.63,roughness)
	return mat

func _init(parent: Node3D, root: Node3D, rescue: bool) -> void:
	host = parent
	scene = root
	iron = _finish("69707b",0.71,0.17,0.9)
	bright = _finish("b7c0ca",0.79,0.23,0.72)
	lining = _finish("21191b",0.23,0.056,0.95)
	gold = _finish("d69642",0.66,0.34,0.74)
	hide = _finish("663326",0.04,0.15,0.96)
	scar = _finish("8b2519",0.47,0.23,0.82)
	rune = _finish("df892f",0.45,0.18,0.76)
	# Rolled wool, straps, cut ends and brass buckles.
	var pack := Node3D.new()
	scene.add_child(pack)
	pack.position = Vector3(1.797,0.207,-0.334)
	pack.rotation.y = -0.28
	var wool := _finish("752d25",0.025,0.19,1.0)
	host._disc(pack,0.187,1.048,wool,Vector3.ZERO).rotation.z = PI/2
	for side: float in [-1.0,1.0]:
		var p := Vector3.RIGHT*side*0.305
		host._disc(pack,0.202,0.104,hide,p).rotation.z = PI/2
		host._cut(pack,p+Vector3(0,0.156,0.133),Vector3(0.125,0.04,0.105),gold).rotation.x = 0.64
		for j in 3: host._rim(pack,0.047+0.049*j,0.015,hide,Vector3.RIGHT*side*0.524).rotation.z = PI/2
	scene.add_child(helm)
	if rescue:
		_armour()
		for i in 5:
			var piece: Node3D = host._coin()
			piece.reparent(scene,false)
			piece.scale = Vector3.ONE*0.79
			piece.visible = false
			coins.append(piece)
	else:
		_rack()

func _armour() -> void:
	# Segmented great helm, recessed sight band and riveted cheek plates.
	var shell := PackedVector2Array([Vector2(0.31,0.01),Vector2(0.336,0.052),Vector2(0.317,0.274),Vector2(0.278,0.306),Vector2(0.288,0.371),Vector2(0.318,0.386),Vector2(0.303,0.476),Vector2(0.249,0.559),Vector2(0.126,0.622),Vector2(0.001,0.631)])
	host._piece(helm,CRAFT.turn(shell,8,0.009),iron,Vector3.ZERO)
	host._disc(helm,0.296,0.076,lining,Vector3.UP*0.339)
	for k in 3:
		host._rim(helm,0.323 if k==0 else 0.314,0.018,bright if k==1 else gold,Vector3.UP*[0.039,0.291,0.395][k])
	host._cut(helm,Vector3(0,0.264,0.321),Vector3(0.054,0.465,0.036),gold)
	for i in 12:
		var a := TAU*i/12
		var stud: Node3D = host._bead(helm,0.019,gold)
		stud.position = Vector3(0.316*sin(a),0.437,0.316*cos(a))
	for side: float in [-1.0,1.0]:
		for i in 4:
			var a := side*(0.26+0.198*i)
			host._cut(helm,Vector3(0.332*sin(a),0.16,0.332*cos(a)),Vector3(0.026,0.115,0.02),lining).rotation.y = a
		host._disc(helm,0.067,0.055,gold,Vector3(0.301*side,0.334,0),10).rotation.z = PI/2
	for i in 8:
		var link: Node3D = host._rim(scene,0.062,0.017,scar if i%2==0 else iron,Vector3(1.08+i*0.133,0.058,0.449+0.068*sin(i*0.8)))
		link.scale.x = 1.43
		link.rotation.x = (0.61 if i%2 else -0.39)
		links.append(link)
	helm.position = KIT+Vector3.UP*0.112
	helm.rotation = Vector3(0.07,-0.55,-0.541)

func _rack() -> void:
	for x: float in [1.28,1.89]:
		host._cut(scene,Vector3(x,0.12,0.1),Vector3(0.117,0.24,0.617),hide)
		for i in 3:
			var y := 0.025+i*0.063
			host._cut(scene,Vector3(x,0.228+y*0.5,0.212-i*0.185),Vector3(0.126,y,0.104),gold)
	for i in 3:
		var tool := Node3D.new()
		helm.add_child(tool)
		tools.append(tool)
		tool.position = RACK+Vector3(0.066*i,0.065*i,0.22-0.185*i)
		tool.rotation = Vector3(0,0.091-0.186*i,1.44+0.069*i)
		host._disc(tool,0.049,0.391,hide,Vector3.ZERO,10)
		for j in 4:
			host._rim(tool,0.047,0.009,iron,Vector3.UP*(0.097*j-0.151))
		host._disc(tool,0.061,0.061,gold,Vector3.DOWN*0.217,10)
		match i:
			0:
				host._cut(tool,Vector3.UP*0.206,Vector3(0.379,0.056,0.083),gold)
				host._cut(tool,Vector3.UP*0.572,Vector3(0.129,0.716,0.048),bright)
				host._cut(tool,Vector3.UP*0.563,Vector3(0.023,0.627,0.057),iron)
				var tip := CylinderMesh.new()
				tip.radial_segments = 4
				tip.top_radius = 0.001
				tip.bottom_radius = 0.075
				tip.height = 0.215
				host._piece(tool,tip,bright,Vector3.UP*1.03).scale.z = 0.35
			1:
				for j in 3:
					var shaft := Vector3(0.058*(j-1),0.53+0.069*j,0)
					host._disc(tool,0.017,0.847,hide,shaft,8)
					host._cut(tool,shaft+Vector3.UP*0.408,Vector3(0.091,0.105,0.026),bright).rotation.z = 0.74
					host._cut(tool,shaft-Vector3.UP*0.247,Vector3(0.06,0.154,0.037),scar)
			2:
				host._disc(tool,0.047,0.733,iron,Vector3.UP*0.528,10)
				host._disc(tool,0.071,0.133,gold,Vector3.UP*0.874,10)
				host._rim(tool,0.143,0.019,gold,Vector3.UP*1.066).rotation.x = PI/2
				host._cut(tool,Vector3.UP*1.066,Vector3(0.141,0.141,0.128),rune).rotation.z = PI/4

func poker(root: Node3D) -> void:
	# Origin at the steel working tip. The arm follows the wrapped grip.
	host._disc(root,0.033,1.215,iron,Vector3.LEFT*0.604,10).rotation.z = PI/2
	host._cut(root,Vector3(-0.049,-0.007,0),Vector3(0.128,0.055,0.077),bright)
	host._cut(root,Vector3(-0.109,0.038,0),Vector3(0.126,0.032,0.031),iron).rotation.z = -0.74
	host._disc(root,0.068,0.407,hide,Vector3.LEFT*1.03,14).rotation.z = PI/2
	for j in 9:
		host._rim(root,0.071,0.012,gold if j in [0,8] else lining,Vector3.LEFT*(0.826+0.051*j)).rotation.z = PI/2
	host._rim(root,0.092,0.021,gold,Vector3.LEFT*1.333).rotation.x = PI/2
	# Separate stand supports the handle between uses.
	host._disc(scene,0.168,0.054,iron,Vector3(-1.98,0.027,0.28),8)
	host._disc(scene,0.048,0.189,gold,Vector3(-1.98,0.148,0.28),8)
	host._cut(scene,Vector3(-1.98,0.242,0.28),Vector3(0.152,0.049,0.18),iron)
