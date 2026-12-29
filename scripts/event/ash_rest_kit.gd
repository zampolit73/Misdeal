extends RefCounted
## Field gear for Ash Rest. All pivots are in the local frame of the fire tray.
const CRAFT := preload("res://scripts/event/relic_craft.gd")
const PALM := Vector3(-1.752,.55,.222)
const CLASP := Vector3(0,-.223,.424)
const TIP := Vector3(.384,.601,0)
const HANDLE := Vector3(1.067,.372,.046)
var host: Node3D
var root: Node3D
var bow := Node3D.new()
var arms: Array[Node3D] = []
var string: Array[Node3D] = []
var nock := Node3D.new()
var flap: Node3D
var bag: Node3D
var shield: Node3D
var boss: Node3D
var fractures: Array[Node3D] = []
var iron: StandardMaterial3D
var copper: StandardMaterial3D
var brass: StandardMaterial3D
var bone: StandardMaterial3D
var suede: StandardMaterial3D
var hide: StandardMaterial3D
var linen: StandardMaterial3D
var scar: StandardMaterial3D
var coal: StandardMaterial3D
var lens: StandardMaterial3D
var weld: StandardMaterial3D
var string_error := 0.

func _finish(hex: String,metal: float,glow: float) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(hex)
	mat.metallic = metal
	mat.emission_enabled = true
	mat.emission = mat.albedo_color
	mat.emission_energy_multiplier = glow
	CRAFT.finish(mat,1.68,.57,.86 if metal>.4 else 1.)
	return mat

func _init(parent: Node3D,scene: Node3D,rescue: bool) -> void:
	host = parent
	root = scene
	iron = _finish("636d71",.74,.14)
	copper = _finish("9b4925",.66,.18)
	brass = _finish("e0ac58",.69,.26)
	bone = _finish("dec18b",.08,.21)
	suede = _finish("553022",.02,.15)
	hide = _finish("954929",.04,.15)
	linen = _finish("dec58f",.0,.39)
	scar = _finish("9b2121",.075,.18)
	coal = _finish("241b18",.32,.042)
	lens = _finish("45998b",.45,.24)
	weld = _finish("df8336",.57,.21)
	_brazier()
	_hunter()
	if rescue: _satchel()
	else: _buckler()

func _brazier() -> void:
	var basin := Node3D.new()
	root.add_child(basin)
	basin.scale.z = .737
	var profile := PackedVector2Array([Vector2(.01,.012),Vector2(.62,.012),Vector2(.709,.065),
		Vector2(.665,.121),Vector2(.78,.151),Vector2(.91,.293),Vector2(.92,.329),
		Vector2(.84,.337),Vector2(.732,.212),Vector2(.01,.209)])
	host._piece(basin,CRAFT.turn(profile,20,.014),iron,Vector3.ZERO)
	for y: float in [.078,.169,.321]:
		host._rim(basin,.69 if y<.1 else (.81 if y<.2 else .92),.026,brass,Vector3.UP*y)
	for i in 20:
		var angle := i*TAU/20.
		var p := Vector3(sin(angle),0,cos(angle))
		host._bar(basin,p*.798+Vector3.UP*.155,p*.911+Vector3.UP*.304,.023,copper)
		host._stone(basin,.913*p+Vector3.UP*.292,.032,brass)
	for side: int in [-1,1]:
		var handle := HANDLE*Vector3(side,1,1)
		host._bar(root,Vector3(.871*side,.287,.046),handle,.04,copper)
		host._rim(root,.113,.026,brass,handle-Vector3.UP*.116).rotation.x = PI*.5
		host._stone(root,handle,.063,brass)

func _hunter() -> void:
	# Lacquered yew, antler tips and separate moving limbs, bound at the riser.
	root.add_child(bow)
	bow.position = PALM
	bow.rotation = Vector3(.642,0,.255)
	host._disc(bow,.071,.305,suede,Vector3.ZERO,12)
	for j in 9:
		host._rim(bow,.071,.011,brass if j%4==0 else scar,Vector3(0,(j-4)*.033,0)).rotation.z = -.093
	for side: int in [-1,1]:
		var arm := Node3D.new()
		bow.add_child(arm)
		arm.position.y = side*.136
		arms.append(arm)
		var path := PackedVector2Array([Vector2.ZERO,Vector2(-.02,.105),Vector2(.009,.211),
			Vector2(.064,.306),Vector2(.154,.391),Vector2(.248,.442),Vector2(.342,.48),Vector2(.4,.547),Vector2(TIP.x,TIP.y)])
		for j in path.size()-1:
			var a := Vector3(path[j].x,side*path[j].y,0)
			var b := Vector3(path[j+1].x,side*path[j+1].y,0)
			var r := .061-.0046*j
			var dir := a.direction_to(b)
			host._bar(arm,a-.013*dir,b+.013*dir,r,bone if j>=6 else hide)
			host._bar(arm,a+Vector3.BACK*r,b+Vector3.BACK*(r-.004),.012,brass)
			if j in [0,3,6]:
				host._bar(arm,a,a+.037*dir,r+.009,brass)
		host._stone(arm,Vector3(TIP.x,side*TIP.y,0),.042,copper)
		string.append(host._disc(bow,.009,1.,linen,Vector3.ZERO,6))
	bow.add_child(nock)
	host._disc(nock,.023,.089,brass,Vector3.ZERO,8)
	bend(0.)
	# Recessed arrow cup behind the bow.
	var cup := Node3D.new()
	root.add_child(cup)
	cup.position = Vector3(-1.463,.068,-.176)
	cup.rotation.z = -.176
	host._disc(cup,.197,.57,suede,Vector3.UP*.285,16)
	for y: float in [.04,.461,.563]:
		host._rim(cup,.193,.02,brass,Vector3.UP*y)
	host._disc(cup,.17,.013,coal,Vector3.UP*.572,16)
	for i in 4:
		var feather := Node3D.new()
		cup.add_child(feather)
		feather.position = Vector3(.058*i-.079,.509,.089*sin(i*2.))
		feather.rotation.z = .24-.176*i
		var span := .492+.112*sin(2.1*i)
		host._disc(feather,.016,span,hide,Vector3.UP*(span*.5),8)
		for s: int in [-1,1]:
			host._cut(feather,Vector3(.026*s,span-.121,0),Vector3(.044,.171,.015),bone if i%2 else copper).rotation.z = -.193*s

# Keep both strands at their braced length. The rigid limb pivots inward
# at the binding as the nocking point moves away from the tips.
func bend(pull: float) -> void:
	var d := TIP.x+pull
	var anchor := Vector3(d,-.136,0)
	var cosine := (anchor.length_squared()+TIP.length_squared()-pow(TIP.y+.136,2.))/(2.*anchor.length()*TIP.length())
	var angle := atan2(anchor.y,anchor.x)+acos(clampf(cosine,-1.,1.))-atan2(TIP.y,TIP.x)
	nock.position.x = d
	for h in 2:
		var side := 2*h-1
		arms[h].rotation.z = side*angle
		var end := arms[h].transform*Vector3(TIP.x,side*TIP.y,0)
		var cord := end-nock.position
		string[h].position = nock.position+cord*.5
		string[h].quaternion = Quaternion(Vector3.UP,cord.normalized())
		string[h].scale.y = cord.length()
		string_error = maxf(string_error,absf(cord.length()-(TIP.y+.136)))

func _satchel() -> void:
	bag = Node3D.new()
	flap = Node3D.new()
	root.add_child(bag)
	bag.position = Vector3(1.694,.012,.106)
	bag.rotation.y = -.201
	var profile := PackedVector2Array([Vector2(.017,.01),Vector2(.416,.01),Vector2(.56,.116),
		Vector2(.588,.382),Vector2(.492,.617),Vector2(.419,.638),Vector2(.366,.32),Vector2(.001,.312)])
	host._piece(bag,CRAFT.turn(profile,12,.025),suede,Vector3.ZERO).scale.z = .56
	host._rim(bag,.482,.027,hide,Vector3.UP*.62).scale.z = .56
	for s: int in [-1,1]:
		host._cut(bag,Vector3(.302*s,.31,.257),Vector3(.108,.561,.071),hide)
		for j in 4:
			host._stone(bag,Vector3(.302*s,.152+.081*j,.296),.014,brass)
		host._rim(bag,.109,.021,copper,Vector3(.54*s,.405,.028)).rotation.y = PI*.5
	var bed := Vector3(0,.756,-.398)
	host._disc(bag,.21,1.236,_finish("75372c",.025,.132),bed,24).rotation.z = PI*.5
	for s: int in [-1,1]:
		host._disc(bag,.224,.106,suede,bed+Vector3.RIGHT*.369*s,24).rotation.z = PI*.5
		for j in 3:
			host._rim(bag,.064+.058*j,.012,hide,bed+Vector3.RIGHT*.621*s).rotation.z = PI*.5
		host._cut(bag,bed+Vector3(.369*s,.201,.079),Vector3(.132,.029,.093),brass)
	bag.add_child(flap)
	flap.position = Vector3(0,.655,-.087)
	host._cut(flap,Vector3(0,0,.201),Vector3(1.01,.082,.472),hide)
	host._cut(flap,Vector3(0,-.133,.379),Vector3(.895,.287,.078),hide)
	for j in 17:
		host._cut(flap,Vector3((j-8)*.048,-.239,.42),Vector3(.031,.009,.012),bone)
	host._cut(flap,Vector3(0,-.175,.42),Vector3(.174,.337,.04),suede)
	host._rim(flap,.113,.027,brass,CLASP+Vector3.BACK*.021).rotation.x = PI*.5
	host._stone(flap,CLASP+Vector3.BACK*.039,.065,brass)
	host._disc(bag,.38,.033,coal,Vector3.UP*.53).scale.z = .51

func _buckler() -> void:
	shield = Node3D.new()
	boss = Node3D.new()
	root.add_child(shield)
	shield.position = Vector3(1.713,.604,.035)
	shield.rotation = Vector3(-.325,-.24,0)
	var plate := Node3D.new()
	shield.add_child(plate)
	plate.rotation.x = PI*.5
	var profile := PackedVector2Array([Vector2(.003,-.076),Vector2(.586,-.076),Vector2(.602,-.017),
		Vector2(.543,.027),Vector2(.386,.113),Vector2(.265,.162),Vector2(.002,.17)])
	host._piece(plate,CRAFT.turn(profile,14,.012),iron,Vector3.ZERO)
	for y: float in [.0,.059,.149]:
		host._rim(plate,.58-y*2.,.021,brass,Vector3.UP*y)
	for j in 16:
		var a := j*TAU/16.
		var dir := Vector3(sin(a),cos(a),0)
		host._stone(shield,dir*.529+Vector3.BACK*.043,.028,brass)
		if j%2==0:
			host._bar(shield,dir*.252+Vector3.BACK*.166,dir*.489+Vector3.BACK*.071,.015,copper)
	var split := [Vector3(.212,.128,.18),Vector3(.287,.212,.135),Vector3(.247,.291,.127),
		Vector3(.414,.331,.059),Vector3(.39,.391,.046)]
	for i in split.size()-1:
		fractures.append(host._bar(shield,split[i],split[i+1],.025,coal))
		host._bar(shield,split[i],split[i+1],.019,weld)
	shield.add_child(boss)
	boss.position = Vector3.BACK*.186
	host._disc(boss,.212,.105,copper,Vector3.ZERO,12).rotation.x = PI*.5
	host._rim(boss,.196,.018,brass,Vector3.BACK*.055).rotation.x = PI*.5
	var jewel: Node3D = host._stone(boss,Vector3.BACK*.065,.164,lens)
	jewel.scale = Vector3(1.,1.,.705)
	for j in 6:
		var p := Vector3(sin(j*PI/3.),cos(j*PI/3.),0)
		host._bar(boss,p*.187+Vector3.BACK*.068,p*.124+Vector3.BACK*.132,.014,brass)
