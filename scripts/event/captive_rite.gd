extends RefCounted
## Pure presentation. act_choice owns costs, recruitment, save and Travel.
const CRAFT := preload("res://scripts/event/relic_craft.gd")
const GRASP := preload("res://scripts/event/ritual_grasp.gd")
const ASH := preload("res://scripts/event/well_ash.gd")
const FIGURE := preload("res://scripts/event/captive_knight.gd")
const STRAND := preload("res://scripts/event/captive_chain.gd")
const BASE := Vector3(0,1.138,-1.65)
const HASP := Vector3(0,0.407,0.541)
const REST := Vector3(0.925,0.329,-0.301)
const BOW := Vector3(0,0,0.395)
const WARD := Vector3(0,-0.007,0.116)
const PURSE := Vector3(0.78,0.022,-0.16)
enum Act { BREAK, KEY, SEARCH, LEAVE, RELIC }
var host: Node3D
var grip: GRASP
var scene := Node3D.new()
var knight: FIGURE
var strands: Array[STRAND] = []
var lock := Node3D.new()
var bail := Node3D.new()
var wards := Node3D.new()
var key: Node3D
var bag := Node3D.new()
var coins: Array[Node3D] = []
var sparks: Array[MeshInstance3D] = []
var flash := OmniLight3D.new()
var ash: ASH
var shadow: MeshInstance3D
var iron: StandardMaterial3D
var steel: StandardMaterial3D
var bronze: StandardMaterial3D
var recess: StandardMaterial3D
var seal: StandardMaterial3D
var played := {}
var branch := -1
var contact := 0.0
var grip_error := 0.0
var grip_samples := 0
var key_error := 0.0
var inserted := false
var opened := false
var money_out := false
var reaction := false

func _metal(code: String, metal: float, glow: float, grain: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(code)
	m.metallic = metal
	m.emission_enabled = true
	m.emission = m.albedo_color
	m.emission_energy_multiplier = glow
	CRAFT.finish(m,1.58,grain,0.83)
	return m

func _init(parent: Node3D, hands: GRASP, rescue: bool) -> void:
	host = parent
	grip = hands
	host.add_child(scene)
	scene.position = BASE
	shadow = CRAFT.pool(host,BASE,Vector2(5.4,2.64))
	iron = _metal("606877",0.78,0.20,0.61)
	steel = _metal("a1aabb",0.81,0.19,0.33)
	bronze = _metal("d39a4c",0.68,0.25,0.47)
	recess = _metal("211c21",0.33,0.045,0.68)
	seal = _metal("b5391d",0.37,0.29,0.19)
	var wool := _metal("7c1b22",0.025,0.17,0.92)
	knight = FIGURE.new(host,scene,iron,steel,bronze,recess,wool)
	for h in 2:
		strands.append(STRAND.new(host,scene,h*2.0-1.0,iron,steel,bronze))
	_make_lock()
	if not rescue: _make_key()
	_make_purse()
	ash = ASH.new(host,scene)
	var fleck := _metal("ffab49",0.1,3.2,0.11)
	for i in 21:
		var spark: MeshInstance3D = host._bead(scene,0.009+0.004*cos(i*3.0),fleck)
		spark.hide()
		sparks.append(spark)
	flash.position = HASP+Vector3(0,0.27,0.31)
	flash.omni_range = 1.85
	flash.light_energy = 0.0
	scene.add_child(flash)

func _make_lock() -> void:
	scene.add_child(lock)
	lock.add_child(bail)
	# Captive U-bar hinged at the left socket. The broken right socket stays behind.
	bail.position = Vector3(-0.146,0.131,0)
	host._rim(bail,0.146,0.034,steel,Vector3(0.146,0.039,0)).rotation.x = PI/2
	for side: float in [-1.0,1.0]:
		host._disc(lock,0.051,0.071,iron,Vector3(side*0.146,0.147,0),12)
		host._rim(lock,0.075,0.022,bronze,Vector3(side*0.194,0.044,0)).rotation.x = PI*0.5
	host._cut(lock,Vector3.ZERO,Vector3(0.412,0.30,0.144),iron)
	host._cut(lock,Vector3(0,0,0.071),Vector3(0.356,0.252,0.027),recess)
	for s: float in [-1.0,1.0]:
		host._cut(lock,Vector3(0,0.136*s,0.047),Vector3(0.424,0.033,0.094),bronze)
		for d: float in [-1.0,1.0]:
			host._disc(lock,0.022,0.033,bronze,Vector3(0.146*s,0.087*d,0.086),8).rotation.x = PI/2
	lock.add_child(wards)
	wards.position = WARD
	host._disc(wards,0.113,0.048,bronze,Vector3(0,0,-0.015),8).rotation.x = PI/2
	host._disc(wards,0.037,0.017,recess,Vector3(0,0.019,0.014),12).rotation.x = PI/2
	host._cut(wards,Vector3(0,-0.033,0.015),Vector3(0.039,0.081,0.016),recess)
	for i in 3:
		host._cut(lock,Vector3((i-1)*0.04,-0.136,0.096),Vector3(0.012,0.029,0.009),seal)

func _make_key() -> void:
	# Support the shaft above the knuckles' clearance plane, with the bow
	# overhanging the two forks so the index can actually close on it.
	var foot := Vector3(REST.x+0.232,0.036,REST.z+0.009)
	host._cut(scene,foot,Vector3(0.565,0.066,0.271),iron)
	host._cut(scene,foot+Vector3.UP*0.041,Vector3(0.519,0.021,0.204),bronze)
	for offset: float in [0.147,0.225]:
		var base := Vector3(REST.x+offset,0.182,REST.z+offset*0.041)
		host._disc(scene,0.044,0.221,iron,base,10)
		host._rim(scene,0.046,0.015,bronze,base+Vector3.UP*0.071)
		host._cut(scene,base+Vector3.UP*0.099,Vector3(0.067,0.031,0.126),bronze)
		for sign_z: float in [-1.0,1.0]:
			host._cut(scene,base+Vector3(0,0.124,sign_z*0.056),Vector3(0.031,0.052,0.025),iron)
	key = Node3D.new()
	scene.add_child(key)
	host._rim(key,0.116,0.026,bronze,BOW)
	host._rim(key,0.081,0.012,steel,BOW)
	host._disc(key,0.032,0.295,bronze,Vector3.BACK*0.148,14).rotation.x = PI/2
	for k: float in [0.078,0.105,0.248,0.273]:
		host._disc(key,0.047,0.022,steel,Vector3.BACK*k,12).rotation.x = PI/2
	for j in 2:
		host._cut(key,Vector3(0,-0.044,0.017+0.054*j),Vector3(0.031,0.091+0.03*j,0.034),bronze)
	host._cut(key,BOW,Vector3(0.063,0.063,0.051),seal).rotation.z = PI/4

func _make_purse() -> void:
	scene.add_child(bag)
	var leather := _metal("875331",0.035,0.16,1.12)
	var profile := PackedVector2Array([Vector2(0.148,0),Vector2(0.197,0.082),Vector2(0.166,0.186),Vector2(0.08,0.245),Vector2(0.12,0.311)])
	host._piece(bag,CRAFT.turn(profile,9,0.062),leather,Vector3.ZERO)
	host._rim(bag,0.091,0.019,bronze,Vector3.UP*0.233)
	host._disc(bag,0.105,0.027,recess,Vector3.UP*0.3)
	for j in 4:
		var coin: Node3D = host._disc(scene,0.109,0.033,bronze,Vector3.ZERO,18)
		host._rim(coin,0.084,0.01,steel,Vector3.UP*0.017)
		coin.hide()
		coins.append(coin)

func _cue(id: String, clip: String, db: float, pitch: float) -> void:
	if played.has(id): return
	played[id] = true
	var director := host.get_node_or_null("/root/SoundDirector")
	if director!=null: director.play_scene_cue(host,clip,db,pitch)

func _take(hand: int, weight: float, target: Vector3, squeeze: float, yaw: float) -> void:
	if weight<=0.0: return
	var goal := BASE+target
	grip.reach(hand,weight,goal,squeeze,yaw,0.36)
	if weight>0.999:
		var gap := goal.distance_to(grip.pad(hand))
		contact = maxf(contact,1.0-smoothstep(0.02,0.13,gap))
		grip_error = maxf(grip_error,gap)
		grip_samples += 1

func _unlock(t: float) -> void:
	var up := smoothstep(0.22,0.55,t)
	var seat := smoothstep(0.53,0.666,t)
	var twist := smoothstep(0.666,0.855,t)
	var socket := lock.transform*WARD
	var start := REST
	var basis := Basis(Vector3.UP,1.53*(1.0-up))*Basis(Vector3.BACK,-twist*1.38)
	var tip := start.lerp(socket+Vector3.BACK*0.032,up)
	tip.y += 0.59*sin(PI*up)
	tip = tip.lerp(socket-Vector3.BACK*0.081,seat)
	wards.rotation.z = -twist*1.38
	if t>=0.666:
		basis = lock.basis*Basis(Vector3.BACK,-twist*1.38)
		tip = socket-lock.basis.z*0.081
		inserted = true
		_cue("fit","metal",-19,1.26)
	key.transform = Transform3D(basis,tip)
	if t>=0.0 and t<1.3:
		var touch := key.transform*(BOW+Vector3(-0.089,0.024,-0.068))
		_switch(t,touch,0.86,0.87-0.34*twist,0.73+0.32*twist)
		if t>=0.209 and t<=0.86:
			key_error = maxf(key_error,grip.pad(1).distance_to(BASE+touch))

# Leave the ring at the previous contact, not at the idle wrist position.
func _switch(t: float, target: Vector3, leave: float, squeeze: float, yaw: float) -> void:
	var u := smoothstep(0.0,0.209,t)
	var path := Vector3(1.506,0.527,0.39).lerp(target,u)+Vector3.UP*0.267*sin(PI*u)
	_take(1,1.0-smoothstep(leave,1.284,t),path,squeeze,yaw)

func _search(t: float) -> void:
	var up := smoothstep(0.207,0.51,t)
	var tip := smoothstep(0.44,0.697,t)
	var down := smoothstep(0.884,1.174,t)
	bag.position = PURSE+Vector3(up*0.28,0.817*up,0.57*up)+Vector3(0.24,-0.65,0.0)*down
	bag.rotation.z = -tip*2.58+down*1.08
	if t<1.31:
		var handle := bag.transform*Vector3(0,0.239,0.05)
		_switch(t,handle,0.91,0.8-0.23*tip,0.76)
	if t>=0.214: _cue("leather","creak",-20,1.05)
	for i in coins.size():
		var flight := t-0.658-i*0.071
		var coin := coins[i]
		coin.visible = flight>=0.0
		if not coin.visible: continue
		var u := minf(flight,0.331)
		var slide := 1.0-exp(-5.2*maxf(0.0,flight-0.331))
		coin.position = Vector3(1.234+(i-1.5)*0.80*u+0.11*slide,0.561-4.905*u*u,0.447+1.008*u+0.116*cos(i*3.0)*slide)
		coin.rotation = Vector3(sin(PI*u/0.331)*(i+0.7),i*1.17+slide,0.33*sin(PI*u/0.331))
		if flight>=0.331:
			money_out = true
			_cue("gold","coins",-14,0.93)

func _fall(t: float, free: float, pull: float, snapped: bool) -> void:
	var f := maxf(free,0.0)
	var impact := 0.389 if snapped else 0.252
	var flight := minf(f/impact,1.0)
	var rebound := maxf(0.0,f-impact)
	var rock := maxf(0.0,1.02*rebound-4.905*rebound*rebound)
	var initial := HASP+Vector3.UP*pull*0.115
	var end := Vector3(-0.422 if snapped else -0.188,0.119,0.788)
	lock.position = initial.lerp(end,flight*flight)
	lock.position.y += (0.201 if snapped else 0.037)*sin(PI*flight)+rock
	lock.rotation = Vector3(-1.47*flight,0.34*flight,-0.29*flight+sin(22.0*rebound)*rock)
	bail.rotation.z = (1.18 if snapped else 0.73)*smoothstep(0.0,0.152,f)
	bail.position.y = 0.131+0.087*smoothstep(0.0,0.118,f)
	if free>=impact: _cue("floor","armor-fall",-17,1.14)
	if branch==Act.KEY: _unlock(t)

func _burst(free: float, snapped: bool) -> void:
	var f := maxf(free,0.0)
	var n := smoothstep(0.0,0.051,f)*(1.0-smoothstep(0.072,0.391,f))
	var warmth := smoothstep(0.0,0.48,f)*(1.0-smoothstep(1.0,1.88,f))
	flash.light_color = Color("ffc885") if branch!=Act.RELIC else Color("8acced")
	flash.light_energy = 0.12+(n*(2.45 if snapped else 0.47)+0.48*warmth)
	seal.emission_energy_multiplier = 0.34+n*2.25
	for i in sparks.size():
		var spark := sparks[i]
		var a := i*2.3999
		var u := f-0.012*(i%3)
		var v := Vector3(cos(a)*(2.304+0.784*sin(3.1*i)),1.18+1.55*sin(a),0.76+0.6*cos(1.17*i))
		var pos := HASP+Vector3(0,0.17,0.106)+v*u+Vector3.DOWN*4.905*u*u
		spark.visible = snapped and free>0.0 and u>=0.0 and u<0.23+0.019*(i%10) and pos.y>=0.028
		if spark.visible:
			spark.position = pos
			spark.rotation.z = atan2(v.y-9.81*u,v.x)
			spark.scale.x = 1.0+3.5*(1.0-smoothstep(0.0,0.37,u))

func _strand(h: int, age: float, t: float, free: float, pull: float, snapped: bool, dt: float) -> void:
	var s := h*2.0-1.0
	var recoil := smoothstep(0.0,0.256,free) if snapped else 0.0
	var other := h==1 and branch in [Act.SEARCH,Act.KEY]
	var release := (0.926 if snapped else (0.854 if branch==Act.KEY else 0.435))+0.048*h
	if other: release = 0.0
	var approach := smoothstep(0.078+0.064*h,0.49+0.064*h,age)
	var up := smoothstep(0.46,0.816,age)
	var weight := approach*(1.0-smoothstep(release,release+0.254,t))
	var ring := Vector3(s*(1.506+0.193*pull+0.31*recoil),
		0.168+0.23*up+0.236*pull+0.092*sin(PI*recoil),0.39+0.125*pull)
	var grip_point := ring+Vector3(0,0.129+0.217*sin(PI*approach),0)
	if not other:
		_take(h,weight,grip_point,0.53+0.29*up+0.168*pull,0.67)
	var a := HASP+Vector3(0.221*s,0.044+0.115*pull,0)
	var end := ring-Vector3.RIGHT*0.091*s
	strands[h].advance(a,end,opened,t>=release,maxf(0.0,free),dt,snapped)

func advance(age: float, t: float, choice: int, rescue: bool, dt: float) -> void:
	if branch<0 and choice>=0:
		branch = [Act.BREAK,Act.SEARCH,Act.LEAVE][choice] if rescue else [Act.KEY,Act.RELIC,Act.SEARCH,Act.LEAVE][choice]
	var snapped := branch in [Act.BREAK,Act.RELIC]
	var trigger := 0.564 if snapped else 0.855
	var free := t-trigger if snapped or branch==Act.KEY else -1.0
	opened = free>=0.0
	var pull := smoothstep(0.072,0.558,t) if snapped else 0.0
	var bow := smoothstep(0.174,0.961,t) if branch in [Act.LEAVE,Act.SEARCH] else 0.0
	var reveal := smoothstep(0.02,0.62,age)*(1.0-smoothstep(2.382,3.08,t))
	scene.visible = reveal>0.0
	shadow.visible = scene.visible
	shadow.scale = Vector3.ONE*maxf(0.01,reveal)
	ash.draw(scene,reveal,t>=2.38)
	if age>=0.092: _cue("ash","paper",-24,0.63)
	if age>=0.508: _cue("lift","metal",-21,0.74)
	if snapped and t>=0.102: _cue("strain","creak",-16,0.75)
	if opened:
		_cue("open","metal",-13,0.68 if snapped else 1.46)
		if free>=0.49: _cue("rise","cloth-hit",-19,0.78)
	elif branch in [Act.LEAVE,Act.SEARCH] and t>=0.51:
		_cue("left","metal",-19,0.57)
	if not reaction and (opened or bow>0.5):
		reaction = true
		grip.body.react_to(["respect","respect","smirk","contempt","satisfaction"][branch])
	knight.pose(age,free,pull*(1.0-smoothstep(0.0,0.24,free)),bow)
	for h in 2: _strand(h,age,t,free,pull,snapped,dt)
	bag.position = PURSE
	if branch==Act.SEARCH: _search(t)
	_fall(t,free,pull,snapped)
	if not rescue and branch!=Act.KEY: _unlock(-1.0)
	_burst(free,snapped)
