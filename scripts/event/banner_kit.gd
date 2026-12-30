extends RefCounted
## Dressing station in miniature. The pole, shears, spindle and wrist
## each have a separate pivot so that the grips follow the geometry.
const CRAFT := preload("res://scripts/event/relic_craft.gd")
const CLOTH := preload("res://scripts/event/banner_cloth.gd")
const REST := Vector3(1.28,.515,.314)
const ROLL := Vector3(1.726,.193,.68)
const LOOP := Vector3(.438,.06,0)
const WRIST := Vector3(-1.691,.336,.413)
var host: Node3D
var root: Node3D
var rail: Node3D
var tool: Node3D
var forearm: Node3D
var linen_roll: Node3D
var cloth: CLOTH
var dressing: Node3D
var blades: Array[Node3D] = []
var light := OmniLight3D.new()
var flame: Node3D
var brass: StandardMaterial3D
var iron: StandardMaterial3D
var steel: StandardMaterial3D
var wood: StandardMaterial3D
var hide: StandardMaterial3D
var red: StandardMaterial3D
var black: StandardMaterial3D
var ivory: StandardMaterial3D
var flax: StandardMaterial3D
var worn: StandardMaterial3D
var binding: StandardMaterial3D

func _finish(hex: String, metal: float, glow: float, scale:=1.87) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(hex)
	mat.metallic = metal
	mat.emission_enabled = true
	mat.emission = mat.albedo_color
	mat.emission_energy_multiplier = glow
	CRAFT.finish(mat,scale,.55,.61 if metal>.51 else .98)
	return mat

func _init(parent: Node3D, stage: Node3D, bar: Node3D, scissors: Node3D) -> void:
	host = parent
	root = stage
	rail = bar
	tool = scissors
	root.add_child(rail)
	root.add_child(tool)
	brass = _finish("d5a256",.69,.236)
	iron = _finish("595559",.72,.147)
	steel = _finish("cdc7b9",.77,.233)
	wood = _finish("69412b",.087,.124)
	hide = _finish("5d2119",.02,.18)
	red = _finish("912e1e",.017,.233)
	black = _finish("1d1416",.15,.068)
	ivory = _finish("c5a076",.039,.248,2.7)
	flax = _finish("d9bb94",.01,.274,3.4)
	flax.albedo_texture = CRAFT.vellum
	worn = _finish("aa885d",.014,.149,3.08)
	binding = _finish("70372b",.01,.215)
	_standard()
	_clippers()
	_captain()
	_stock()
	_candle()
	cloth = CLOTH.new(host,root,rail)

func _standard() -> void:
	rail.position.y = CLOTH.LEVEL
	host._bar(rail,Vector3.LEFT*1.58,Vector3.RIGHT*1.58,.049,wood)
	for s: int in [-1,1]:
		var foot: Node3D = host._pivot(root,Vector3(1.291*s,0,0))
		host._block(foot,Vector3(.412,.087,.425),Vector3.UP*.05,wood)
		host._disc(foot,.136,.116,brass,Vector3.UP*.141)
		host._disc(foot,.061,.706,iron,Vector3.UP*.546)
		for h: float in [.232,.774,.829]:
			host._rim(foot,.069,.014,brass,Vector3.UP*h)
		for k: int in [-1,1]:
			host._bar(foot,Vector3(0,.82,0),Vector3(.101*k,.97,0),.025,brass)
		var end: Node3D = host._pivot(rail,Vector3(1.544*s,0,0))
		for j in 4:
			host._rim(end,.057,.013,brass if not j%3 else hide,Vector3(.046*s*(j-1),0,0)).rotation.z = PI*.5
		host._stone(end,Vector3(.136*s,0,0),.097,brass).scale.x = 1.29
		host._stone(end,Vector3(.148*s,0,.077),.044,red)
	for j in 7:
		var x := -.996+.264*j
		host._rim(rail,.065,.017,brass,Vector3(x,-.022,0)).rotation.z = PI*.5
		host._stone(rail,Vector3(x,-.068,.073),.026,brass)

func _clippers() -> void:
	tool.position = REST
	tool.rotation.z = -.152
	for s: int in [-1,1]:
		var blade: Node3D = host._pivot(tool,Vector3(0,0,s*.014))
		blades.append(blade)
		# Tapered tips, bright honed edges and oblong finger bows.
		var mesh := PrismMesh.new()
		mesh.size = Vector3(.114,.488,.022)
		var leaf: Node3D = host._piece(blade,mesh,steel,Vector3(-.225,0,0))
		leaf.rotation.z = PI*.5
		host._bar(blade,Vector3(-.447,0,.012),Vector3(.009,.044*s,.012),.011,iron)
		host._bar(blade,Vector3.ZERO,Vector3(.304,.044*s,0),.031,iron)
		var bow: Node3D = host._rim(blade,.099,.023,brass,Vector3(.433,.057*s,0))
		bow.rotation.x = PI*.5
		bow.scale.x = 1.49
	host._bar(tool,Vector3.FORWARD*.037,Vector3.BACK*.041,.057,brass)
	host._stone(tool,Vector3.BACK*.047,.027,black)
	# The cutting tool rests on two hooks clear of the rolls.
	for x: float in [1.232,1.654]:
		host._bar(root,Vector3(x,.029,.302),Vector3(x,.436,.302),.024,iron)
		host._bar(root,Vector3(x,.436,.267),Vector3(x,.436,.378),.021,brass)

func _captain() -> void:
	host._block(root,Vector3(1.587,.091,.716),Vector3(-1.796,.056,.445),wood)
	host._block(root,Vector3(1.482,.112,.632),Vector3(-1.796,.146,.445),hide)
	forearm = host._pivot(root,WRIST)
	for s: int in [-1,1]:
		host._bar(forearm,Vector3(-.688,0,.072*s),Vector3(.108,.019,.057*s),.056,ivory)
	var gauntlet: Node3D = host._disc(forearm,.177,.351,iron,Vector3(-.512,.043,0),16)
	gauntlet.rotation.z = PI*.5
	for j in 4:
		host._rim(gauntlet,.175,.018,brass if not j%3 else black,Vector3.UP*(j*.111-.166))
	for j in 5:
		var link: Node3D = host._disc(forearm,.153+.009*sin(j*2.1),.096,flax if j%2 else worn,Vector3(-.281+.067*j,.046,0))
		link.rotation.z = PI*.5+.192*cos(j*4.)
		link.rotation.y = .12*sin(j)
	for j in 4:
		var p := Vector3(.064,.031,(j-1.5)*.079)
		var joint := p+Vector3(.182+.047*sin(.97*j),.061,(j-1.5)*.027)
		host._bar(forearm,p,joint,.036,ivory)
		for k in 3:
			var length := (.146-.029*k)*(1.-.123*absf(j-1))
			var next := joint+Vector3(length,-.024-.011*k,.016*(j-1.5))
			host._stone(forearm,joint,.046-.006*k,ivory)
			host._bar(forearm,joint,next,.031-.004*k,ivory)
			joint = next
	host._bar(forearm,Vector3(.061,.029,.103),Vector3(.221,.077,.247),.046,ivory)
	host._bar(forearm,Vector3(.221,.077,.247),Vector3(.345,.064,.241),.036,ivory)
	dressing = host._pivot(forearm,Vector3(-.079,.046,0))
	for j in 7:
		var o := TAU*j/7.
		var stitch: Node3D = host._block(dressing,Vector3(.131,.024,.152),Vector3(0,.154*cos(o),.154*sin(o)),flax)
		stitch.rotation.x = o
	host._stone(dressing,Vector3(0,.169,0),.043,binding)

func _roll(p: Vector3, radius: float) -> Node3D:
	var reel: Node3D = host._pivot(root,p)
	var tube: Node3D = host._disc(reel,radius,.495,worn,Vector3.ZERO,28)
	tube.rotation.x = PI*.5
	for j in 5:
		var curl: Node3D = host._rim(tube,radius*(.18+j*.177),.011,flax if j%3 else worn,Vector3(.004*cos(j),.248,.008*sin(j)))
		curl.scale.z = .92+.05*cos(j*1.9)
	host._disc(tube,.024,.014,hide,Vector3.UP*.249)
	for j in 3:
		host._rim(tube,radius,.014,binding,Vector3.UP*(.024*j-.047)).rotation.z = .059*j
	host._stone(reel,Vector3(0,radius,-.017),.042,worn)
	return reel

func _stock() -> void:
	host._block(root,Vector3(.922,.092,.635),Vector3(2.192,.053,.156),wood)
	for j in 2: _roll(Vector3(2.015+.345*j,.269,.176),.171)
	_roll(Vector3(2.173,.566,.143),.164)
	linen_roll = _roll(ROLL,.181)

func _candle() -> void:
	var stand: Node3D = host._pivot(root,Vector3(-2.695,0,-.169))
	host._disc(stand,.239,.094,black,Vector3.UP*.054)
	host._rim(stand,.217,.026,brass,Vector3.UP*.109)
	host._disc(stand,.119,.649,ivory,Vector3.UP*.419)
	for j in 7:
		var p := Vector3(.11*cos(2.34*j),.722,.11*sin(2.34*j))
		host._bar(stand,p,p-Vector3.UP*(.185+.12*sin(j*3.71)),.019,flax)
	host._bar(stand,Vector3.UP*.728,Vector3.UP*.819,.016,black)
	flame = host._stone(stand,Vector3.UP*.872,.072,_finish("ffaf49",0.,3.4))
	host._stone(flame,Vector3(0,-.019,.037),.044,_finish("fff1c5",0.,4.7))
	stand.add_child(light)
	light.position = Vector3(.137,.974,.162)
	light.light_color = Color("ffac57")
	light.omni_range = 2.37
	light.light_energy = 0.
