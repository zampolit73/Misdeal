extends RefCounted
## One visual denomination is five gold. Only the confirmed branch drives this scene.
const CRAFT := preload("res://scripts/event/relic_craft.gd")
const GRASP := preload("res://scripts/event/ritual_grasp.gd")
const ASH := preload("res://scripts/event/well_ash.gd")
const BASE := Vector3(0,1.138,-1.79)
const REST := Vector3(-1.037,0.0,0.032)
const NECK := Vector3(0,0.726,0)
const THICK := 0.066
const BED := 0.129
const N := [3,7,11,0]
var host: Node3D
var grip: GRASP
var scene := Node3D.new()
var pouch := Node3D.new()
var collar := Node3D.new()
var disks: Array[Node3D] = []
var ties: Array[Node3D] = []
var ends: Array[Node3D] = []
var shadow: MeshInstance3D
var ash: ASH
var shine := OmniLight3D.new()
var hide: StandardMaterial3D
var lining: StandardMaterial3D
var thread: StandardMaterial3D
var gold: StandardMaterial3D
var tarnish: StandardMaterial3D
var seal: StandardMaterial3D
var branch := -1
var contact := 0.0
var error := Vector2.ZERO
var samples := Vector2i.ZERO
var counted := 0
var landed := 0
var played := {}

func _finish(code: String, metal: float, glow: float, rough: float, grain: float) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(code)
	mat.metallic = metal
	mat.emission_enabled = true
	mat.emission = mat.albedo_color
	mat.emission_energy_multiplier = glow
	CRAFT.finish(mat,grain,0.78,rough)
	return mat

func _init(parent: Node3D, hands: GRASP) -> void:
	host = parent
	grip = hands
	host.add_child(scene)
	scene.position = BASE
	scene.add_child(pouch)
	pouch.add_child(collar)
	collar.position = NECK
	shadow = CRAFT.pool(host,BASE,Vector2(5.33,2.5))
	hide = _finish("88412b",0.04,0.21,0.86,3.7)
	lining = _finish("361b16",0.03,0.15,0.93,2.2)
	thread = _finish("deb076",0.1,0.24,0.94,6.2)
	gold = _finish("f6bb54",0.72,0.36,0.66,2.5)
	tarnish = _finish("996028",0.62,0.25,0.84,2.8)
	seal = _finish("92201c",0.18,0.24,0.62,1.9)
	_bag()
	_tray()
	ash = ASH.new(host,scene)
	shine.light_color = Color("ffb85e")
	shine.omni_range = 2.4
	shine.light_energy = 0
	scene.add_child(shine)

func _bag() -> void:
	# The top folds move with the drawstrings. The base carries the weight.
	var body := PackedVector2Array([Vector2(0.01,0.003),Vector2(0.364,0.008),Vector2(0.468,0.071),Vector2(0.516,0.243),Vector2(0.48,0.392),Vector2(0.402,0.541),Vector2(0.311,0.648),Vector2(0.241,0.719),Vector2(0.119,0.732)])
	host._piece(pouch,CRAFT.turn(body,11,0.055),hide,Vector3.ZERO)
	host._rim(pouch,0.443,0.027,lining,Vector3.UP*0.063)
	for i in 28:
		var a := TAU*i/28
		host._cut(pouch,Vector3(0.469*sin(a),0.08,0.469*cos(a)),Vector3(0.058,0.014,0.018),thread).rotation.y = a
	var mouth := PackedVector2Array([Vector2(0.295,-0.094),Vector2(0.239,0),Vector2(0.266,0.071),Vector2(0.354,0.181),Vector2(0.325,0.202),Vector2(0.193,0.043)])
	host._piece(collar,CRAFT.turn(mouth,10,0.142),hide,Vector3.ZERO)
	host._disc(collar,0.224,0.018,lining,Vector3.UP*0.039)
	for i in 3:
		host._rim(collar,0.248,0.017,thread if i==1 else lining,Vector3.UP*(0.031*i-0.023))
	for i in 10:
		var a := TAU*i/10
		var eye: Node3D = host._rim(collar,0.032,0.009,tarnish,Vector3(0.281*sin(a),0.084,0.281*cos(a)))
		eye.rotation = Vector3(PI/2,a,0)
	# Stitched front panel and the Keeper's stamped wax seal.
	host._cut(pouch,Vector3(0,0.385,0.482),Vector3(0.291,0.433,0.042),lining).rotation.x = -0.34
	for side: float in [-1.,1.]:
		for j in 6:
			host._cut(pouch,Vector3(side*0.115,0.221+j*0.061,0.563-j*0.021),Vector3(0.012,0.036,0.016),thread).rotation.x = -0.34
	var stamp: Node3D = host._disc(pouch,0.154,0.047,seal,Vector3(0,0.317,0.554),13)
	stamp.rotation.x = 1.23
	host._rim(stamp,0.128,0.013,tarnish,Vector3.UP*0.023)
	_mark(stamp,0.03)
	for i in 2:
		var rope := Node3D.new()
		scene.add_child(rope)
		ties.append(rope)
		for j in 15: host._disc(rope,0.017,1.0,thread if i==0 else hide,Vector3.ZERO,7)
		var knot: Node3D = host._bead(scene,0.061,lining)
		host._disc(knot,0.043,0.117,tarnish,Vector3.DOWN*0.077,10)
		host._rim(knot,0.046,0.01,gold,Vector3.DOWN*0.112)
		ends.append(knot)

func _mark(disk: Node3D, y: float) -> void:
	for j in 5:
		var x := -0.057 if j<2 else -0.01+0.035*(j-2)
		var stroke: Node3D = host._cut(disk,Vector3(x,y,0),Vector3(0.015,0.009,0.113),gold)
		if j<2: stroke.rotation.y = 0.48*(2*j-1)

func _tray() -> void:
	# Raised leather counting board keeps the fingertips clear of the table.
	var p := Vector3(1.115,0.056,0.061)
	host._cut(scene,p,Vector3(1.992,0.112,0.912),lining)
	host._cut(scene,p+Vector3.UP*0.064,Vector3(1.904,0.018,0.826),_finish("41262a",0.01,0.2,1.0,5.4))
	for s: float in [-1.,1.]:
		host._cut(scene,p+Vector3(0,0.06,s*0.426),Vector3(1.928,0.019,0.017),tarnish)
		for e: float in [-1.,1.]:
			host._cut(scene,p+Vector3(e*0.949,0.064,s*0.38),Vector3(0.102,0.024,0.144),tarnish)
			host._disc(scene,0.019,0.018,gold,p+Vector3(e*0.951,0.082,s*0.393),8)
	for j in 3:
		host._rim(scene,0.216,0.006,tarnish,_seat(j))
	for i in 11:
		var disk: Node3D = host._disc(scene,0.18,0.05,tarnish,Vector3.ZERO,24)
		host._rim(disk,0.166,0.009,gold,Vector3.UP*0.024)
		host._rim(disk,0.169,0.008,gold,Vector3.DOWN*0.024)
		_mark(disk,0.027)
		disk.hide()
		disks.append(disk)

func _seat(j: int) -> Vector3:
	return Vector3(1.686-0.562*j,BED,-0.012)

func _sound(key: String, sample: String, db: float, pitch: float) -> void:
	if played.has(key): return
	played[key] = true
	var director := host.get_node_or_null("/root/SoundDirector")
	if director!=null: director.play_scene_cue(host,sample,db,pitch)

func _reach(h: int, target: Vector3, weight: float, close: float) -> void:
	if weight<=0: return
	var goal := BASE+target+Vector3.UP*0.238*sin(weight*PI)
	grip.reach(h,weight,goal,close,0.57,0.28)
	if weight>=0.999:
		var gap := goal.distance_to(grip.pad(h))
		error[h] = maxf(error[h],gap)
		samples[h] += 1
		contact = maxf(contact,1.0-smoothstep(0.015,0.095,gap))

func _pose(t: float) -> Transform3D:
	var lift := smoothstep(0.177,0.425,t)-smoothstep(0.759,0.984,t)
	var tilt := 0.14
	var p := REST
	if branch==3:
		p.x -= 0.403*smoothstep(0.574,0.966,t)
	else:
		tilt += (1.07+0.1*maxi(0,branch))*lift
		p += Vector3(0.084,0.697,-0.058)*lift
		p.y += 0.108*sin(PI*lift)
		if branch==2: p.x -= 0.487*smoothstep(0.754,0.984,t)
	p.y += 0.067
	return Transform3D(Basis(Vector3.BACK,-tilt),p)

func _cords(t: float, age: float) -> void:
	var pull := smoothstep(0.268,0.552,t) if branch==3 else 0.0
	collar.scale = Vector3(1.-0.421*pull,1.+0.072*pull,1.-0.421*pull)
	for i in 2:
		var start := collar.global_transform*Vector3(0.162,0.014,0.215-i*0.045)-BASE
		var slack := 1.0 if branch==3 else 1.-smoothstep(0.181,0.413,t)
		var rest := start+Vector3(0.318+0.083*i+0.893*slack,-0.433,0.138-i*0.093)
		rest.x += 0.079*sin(age*5.1+i)*smoothstep(0.166,0.424,t)*(1.0-smoothstep(0.82,1.47,t))
		rest.y = maxf(0.183,rest.y)
		var end := rest.lerp(Vector3(1.051,0.742,0.082+i*0.068),pull*(1.-smoothstep(0.624,0.981,t)))
		ends[i].position = end
		var last := start
		for j in 15:
			var u := (j+1)/15.0
			var next := start.lerp(end,u)+Vector3(0.088*(1.-pull),-0.306+0.237*pull,0.086)*sin(PI*u)
			next.y = maxf(0.148 if next.x>0.11 else 0.024,next.y)
			var link := ties[i].get_child(j) as Node3D
			link.position = (last+next)*0.5
			link.quaternion = Quaternion(Vector3.UP,(next-last).normalized())
			link.scale.y = last.distance_to(next)+0.008
			last = next
	if branch==3: _reach(1,ends[0].position+Vector3.UP*0.045,smoothstep(0,0.26,t)*(1.-smoothstep(0.624,0.8,t)),0.78)

func _pour(t: float) -> void:
	for i: int in N[branch]:
		var group := floori((i+1)/4.0)
		var row := i if group==0 else (i+1)%4
		var launch := 0.303+0.033*i
		var delay := t-launch
		if delay<0: continue
		var flight := 0.213-0.017*group
		var u := clampf(delay/flight,0,1)
		var disk := disks[i]
		disk.visible = true
		var origin := _pose(launch)*Vector3(0,0.892,0)
		var seat := _seat(group)+Vector3(0.024*sin(i*2.4),THICK*(row+0.5),0.021*cos(5.2*i))
		var bounce := maxf(0.0,delay-flight)
		disk.position = origin.lerp(seat,u)+Vector3.UP*(0.82*u*(1.-u)+0.059*absf(sin(44.*bounce))*exp(-22.*bounce))
		disk.rotation = Vector3(TAU*u+0.28*sin(43.*bounce)*exp(-20.*bounce),i*2.4+u*3.14,0.74*sin(PI*u))
		if delay>=flight:
			landed = maxi(landed,i+1)
			if i in [0,3,7]: _sound("drop"+str(i),"coins",-17.0-group,1.28-group*0.16)
		if i in [2,6,10]:
			var slide := smoothstep(0.623+group*0.172,0.722+group*0.172,t)
			disk.position.z += 0.162*slide
			disk.rotation.y += slide*0.53
			if slide>=1.: counted = maxi(counted,group+1)
	var point := Vector3(1.69,0.57,0)
	for j in branch+1:
		var at := 0.623+j*0.172
		var disk := disks[2+j*4]
		var arrival := smoothstep(at-0.072,at,t)
		var pickup := disk.position+Vector3(0,0.034,-0.052)
		point = point.lerp(pickup,arrival)+Vector3.UP*0.15*sin(PI*arrival)
		if t>=at: _sound("tap"+str(j),"metal",-22.,1.36-j*0.147)
	_reach(1,point,smoothstep(0.263,0.543,t)*(1.-smoothstep(0.723+branch*0.172,0.865+branch*0.172,t)),0.36)

func advance(age: float, t: float, choice: int) -> void:
	if choice>=0: branch = choice
	var reveal := smoothstep(0.033,0.635,age)*(1.-smoothstep(2.39,3.067,t))
	scene.visible = reveal>0.
	shadow.visible = scene.visible
	shadow.transparency = 1.-reveal
	ash.draw(scene,reveal,t>2.39)
	pouch.transform = _pose(t)
	_cords(t,age)
	_reach(0,pouch.transform*Vector3(-0.325,0.475,0.288),smoothstep(0,0.177,t)*(1.-smoothstep(0.988,1.182,t)),0.84)
	if branch in [0,1,2]: _pour(t)
	if t>=0.16: _sound("rustle","creak",-19,1.28)
	if t>=0.49 and branch==3: _sound("cinch","cloth-hit",-18,0.93)
	if t>=0.956: _sound("down","wood-step",-21.,0.79)
	var curse := smoothstep(0.31,0.723,t)*(1.-smoothstep(1.01,1.84,t)) if branch in [1,2] else 0.
	seal.emission_energy_multiplier = 0.24+curse*branch*2.52
	shine.light_color = Color("ffbd65").lerp(Color("ff3821"),curse*0.41*branch)
	shine.position = Vector3(-0.26+1.41*smoothstep(0.319,0.82,t),0.701,0.393)
	shine.light_energy = reveal*(0.56+0.54*curse+0.092*sin(age*6.7))
