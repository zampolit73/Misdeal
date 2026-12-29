extends RefCounted
## The span is built in table space. Each eye and chain follows a real moving sleeper.
const CRAFT := preload("res://scripts/event/relic_craft.gd")
const COUNT := 13
const STEP := .254
const ANCHOR := Vector3(1.906,.697,.432)
const QUIVER := Vector3(1.368,.459,.073)
const POUCH := Vector3(1.212,.125,.51)
const CRANK := Vector3(.135,.067,.115)
const CLASP := Vector3(0,-.249,.398)
const JOINTS := [0,3,6,9,12]
var host: Node3D
var root: Node3D
var deck: Array[Node3D] = []
var wheels: Array[Node3D] = []
var lamps: Array[Node3D] = []
var fires: Array[StandardMaterial3D] = []
var lights: Array[OmniLight3D] = []
var chain: MultiMesh
var chain_node := MultiMeshInstance3D.new()
var quiver: Node3D
var bag: Node3D
var flap: Node3D
var walker: Node3D
var step_light := OmniLight3D.new()
var metal: StandardMaterial3D
var brass: StandardMaterial3D
var trim: StandardMaterial3D
var bone: StandardMaterial3D
var basalt: StandardMaterial3D
var pale: StandardMaterial3D
var black: StandardMaterial3D
var hide: StandardMaterial3D
var leather: StandardMaterial3D
var red: StandardMaterial3D
var green: StandardMaterial3D
var rune: StandardMaterial3D
var scar: StandardMaterial3D
var link_error := 0.

func _mat(hex: String, sheen: float, warm: float, pitch:=1.62, stretch:=Vector3.ONE) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(hex)
	m.metallic = sheen
	m.emission_enabled = true
	m.emission = m.albedo_color
	m.emission_energy_multiplier = warm
	CRAFT.finish(m,pitch,.52,.86 if sheen>.5 else 1.,stretch)
	return m

func _init(parent: Node3D, stage: Node3D, crossing: Node3D, gear: Node3D, meeting: bool) -> void:
	host = parent
	root = stage
	stage.add_child(crossing)
	stage.add_child(gear)
	metal = _mat("575b60",.76,.166)
	brass = _mat("d39952",.65,.23)
	trim = _mat("88401f",.58,.16)
	bone = _mat("d1ad79",.03,.26,2.21)
	pale = _mat("817567",.12,.116)
	basalt = _mat("4c4750",.19,.13)
	black = _mat("180f13",.1,.049)
	hide = _mat("844027",.06,.16)
	leather = _mat("50231b",.031,.11)
	red = _mat("912620",.02,.18)
	green = _mat("22564c",.13,.32)
	rune = _mat("ffc364",.34,1.1)
	scar = _mat("b32113",.22,.09)
	for side: int in [-1,1]:
		_bank(side)
	_span(crossing)
	if meeting:
		_equipment(gear)
		gear.add_child(step_light)
		step_light.light_energy = 0.
	else: _lantern(gear)

func _bank(side: int) -> void:
	var b: Node3D = host._pivot(root,Vector3(1.928*side,0,0))
	# Staggered stone courses with a projecting cap and a dark mortar bed.
	host._block(b,Vector3(.744,.396,.881),Vector3(0,.2,0),black)
	for tier in 3:
		for lane in 2:
			var offset := (.038 if tier==1 else -.018)*side
			var span := .421+offset*(2*lane-1)
			var pos := Vector3((lane-.5)*.423-offset*.5,.079+tier*.143,.006)
			var stone: Node3D = host._block(b,Vector3(span-.01,.147,.954+.034*cos(4*tier+lane)),pos,pale if (tier+lane)%3==0 else basalt)
			stone.rotation.y = .054*sin(7*tier+lane*5.)
	host._block(b,Vector3(.878,.103,1.065),Vector3(0,.458,0),pale)
	var post: Node3D = host._pivot(b,Vector3(.193*side,.496,-.193))
	host._disc(post,.136,.832,leather,Vector3(0,.152,0),10)
	for k in 4:
		host._rim(post,.132,.024,brass if k in [0,3] else trim,Vector3.UP*(.094+k*.109))
	var lamp: Node3D = host._pivot(post,Vector3.UP*.493)
	lamps.append(lamp)
	var fire := _mat("ff9d39",.024,1.62)
	fires.append(fire)
	host._disc(lamp,.189,.078,metal,Vector3.ZERO,10)
	host._stone(lamp,Vector3.UP*.124,.111,fire).scale = Vector3(1.,1.49,1.)
	for i in 6:
		var axis := Vector3(sin(i*PI/3.),0,cos(i*PI/3.))
		host._bar(lamp,axis*.181,axis*.139+Vector3.UP*.263,.017,metal)
	host._rim(lamp,.141,.021,brass,Vector3.UP*.256)
	var light := OmniLight3D.new()
	light.light_color = Color("ff964b")
	light.omni_range = 1.39
	light.light_energy = 0.
	lamp.add_child(light)
	light.position = Vector3(.114*-side,.155,.149)
	lights.append(light)
	# A human skull carved into the outer face of each abutment.
	var head: Node3D = host._pivot(b,Vector3(.195*side,.285,.503))
	head.rotation = Vector3(-.214,-.204*side,.063*side)
	host._stone(head,Vector3.UP*.071,.166,bone).scale = Vector3(.94,1.07,.772)
	host._block(head,Vector3(.178,.111,.118),Vector3(0,-.081,.057),bone)
	for s: int in [-1,1]:
		host._stone(head,Vector3(.106*s,-.014,.053),.052,bone)
		host._stone(head,Vector3(.065*s,.05,.111),.054,black).scale = Vector3(.966,1.,.51)
	host._stone(head,Vector3(0,-.025,.128),.028,black).scale.y = 1.34
	for i in 4:
		host._block(head,Vector3(.031,.052,.036),Vector3(.038*(i-1.5),-.092,.118),bone)
	var shaft := ANCHOR*Vector3(side,1,1)
	host._block(root,Vector3(.189,.345,.205),shaft-Vector3(0,.133,.051),leather)
	var wheel: Node3D = host._pivot(root,shaft)
	wheels.append(wheel)
	host._disc(wheel,.187,.089,metal,Vector3.ZERO,12).rotation.x = PI*.5
	host._rim(wheel,.153,.021,brass,Vector3.BACK*.046).rotation.x = PI*.5
	host._bar(wheel,Vector3(-.134,-.067,.064),CRANK,.029,trim)
	host._stone(wheel,CRANK,.061,brass)

func _span(crossing: Node3D) -> void:
	var oak := _mat("88502f",.034,.151,1.64,Vector3(2.97,1.,.39))
	var heart := _mat("603524",.018,.17,1.58,Vector3(3.21,1.,.38))
	for i in COUNT:
		var plank: Node3D = host._pivot(crossing,Vector3.ZERO)
		deck.append(plank)
		var depth := .794+.061*sin(2.19*i)
		host._block(plank,Vector3(STEP-.014,.108,depth),Vector3.ZERO,heart if i%3 else oak)
		# Pale bone cross-ties and the iron rivets through the ends.
		host._bar(plank,Vector3(0,-.068,-.421),Vector3(0,-.068,.421),.044,bone)
		for s: int in [-1,1]:
			host._stone(plank,Vector3(0,-.064,.418*s),.057,bone).scale.x = 1.37
			host._stone(plank,Vector3(0,.055,.31*s),.026,brass)
			if i in JOINTS:
				var foot := Vector3(0,.052,.339*s)
				host._bar(plank,foot,foot+Vector3.UP*.299,.028,metal)
				host._rim(plank,.047,.016,brass,foot+Vector3.UP*.302).rotation.x = PI*.5
		for j in 3:
			var p := Vector3(.063*(j-1),.055,.095*sin(4.*i+j))
			host._block(plank,Vector3(.008,.004,.22+.093*cos(i+j)),p,black).rotation.y = sin(i+3*j)*.086
	# One shared mesh for alternating iron links. Each run ends at a deck eye.
	chain = MultiMesh.new()
	var loop := TorusMesh.new()
	loop.inner_radius = .029
	loop.outer_radius = .061
	loop.rings = 12
	loop.ring_segments = 6
	chain.transform_format = MultiMesh.TRANSFORM_3D
	chain.mesh = loop
	chain.instance_count = 2*4*9
	chain_node.multimesh = chain
	chain_node.material_override = metal
	crossing.add_child(chain_node)

func _eye(i: int, side: int) -> Vector3:
	return deck[i].transform*Vector3(0,.354,.339*side)

func tension(drop: float) -> void:
	var n := 0
	for s: int in [-1,1]:
		for j in 4:
			var a := _eye(JOINTS[j],s)
			var b := _eye(JOINTS[j+1],s)
			var last := a
			for k in 9:
				var u := (k+1)/9.
				var next := a.lerp(b,u)-Vector3.UP*(4.*u*(1.-u)*(.105+.043*drop))
				var x := last.direction_to(next)
				var z := x.cross(Vector3.UP).normalized()
				var frame := Basis(x,z.cross(x),z)*Basis(Vector3.RIGHT,.39 if k%2 else 1.35)
				frame.x *= last.distance_to(next)/.074
				var pose := Transform3D(frame,(next+last)*.5)
				chain.set_instance_transform(n,pose)
				if k==0 or k==8:
					var edge := pose*Vector3(.037 if k else -.037,0,0)
					link_error = maxf(link_error,edge.distance_to(b if k else a))
				n += 1
				last = next

func _equipment(gear: Node3D) -> void:
	quiver = host._pivot(gear,QUIVER)
	host._disc(quiver,.129,.414,green,Vector3.UP*.216,12)
	for y: float in [.04,.272,.388]:
		host._rim(quiver,.127,.019,brass,Vector3.UP*y)
	host._rim(quiver,.132,.021,scar,Vector3.UP*.136)
	for j in 5:
		var p := Vector3(.039*(j-2),.37,.043*cos(j*2.38))
		var tip := Vector3(.092*(j-2),.732+.063*sin(3.9*j),.056*cos(j*2.38))
		host._bar(quiver,p,tip,.013,brass)
		var feather: Node3D = host._block(quiver,Vector3(.046,.122,.026),tip-Vector3.UP*.045,red if j%2 else bone)
		feather.rotation.z = -.163*(j-2)
	bag = host._pivot(gear,POUCH)
	host._block(bag,Vector3(.646,.456,.404),Vector3.UP*.153,hide)
	for s: int in [-1,1]:
		host._block(bag,Vector3(.071,.447,.423),Vector3(.205*s,.151,0),leather)
	flap = host._pivot(bag,Vector3(0,.415,-.172))
	host._block(flap,Vector3(.662,.069,.408),Vector3(0,-.017,.187),leather)
	host._block(flap,Vector3(.635,.195,.063),Vector3(0,-.126,.373),hide)
	host._block(flap,Vector3(.126,.291,.052),Vector3(0,-.148,.394),leather)
	host._stone(flap,CLASP,.077,brass).scale.z = .535

func _lantern(gear: Node3D) -> void:
	walker = host._pivot(gear,Vector3.ZERO)
	host._disc(walker,.119,.046,metal,Vector3.UP*.029,8)
	host._disc(walker,.088,.183,rune,Vector3.UP*.137,6)
	for j in 4:
		var p := Vector3(sin(j*PI*.5),0,cos(j*PI*.5))*.104
		host._bar(walker,p,p+Vector3.UP*.231,.014,trim)
	host._disc(walker,.126,.044,brass,Vector3.UP*.249,8)
	host._rim(walker,.068,.015,brass,Vector3.UP*.317).rotation.x = PI*.5
	step_light.light_color = Color("ffba66")
	step_light.omni_range = .942
	step_light.light_energy = 0.
	walker.add_child(step_light)
	step_light.position = Vector3(0,.169,.135)
