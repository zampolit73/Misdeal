extends RefCounted
## A miniature of the Ranger's decision. Only the resolved outcome animates it.
const KIT := preload("res://scripts/event/jack_kit.gd")
const GRASP := preload("res://scripts/event/ritual_grasp.gd")
const CRAFT := preload("res://scripts/event/relic_craft.gd")
const ASH := preload("res://scripts/event/well_ash.gd")
const BASE := Vector3(0,1.142,-1.78)
const REST := .683
const FLOOR := .044
var host: Node3D
var hands: GRASP
var scene: Node3D
var kit: KIT
var ash: ASH
var glint := OmniLight3D.new()
var shadows: Array[MeshInstance3D] = []
var cues := {}
var outcome := ""
var contact := 0.
var samples := [0,0]
var grip_error := [0.,0.]
var pin_error := 0.
var loose := false

func _init(parent: Node3D, grip: GRASP, root: Node3D, belt: Node3D, medal: Node3D) -> void:
	host = parent
	hands = grip
	scene = root
	host.add_child(scene)
	scene.position = BASE
	kit = KIT.new(host,scene,belt,medal)
	ash = ASH.new(host,scene)
	for span: Vector2 in [Vector2(3.6,1.95),Vector2(1.09,.88),Vector2(1.03,1.01),Vector2(1.,.91)]:
		shadows.append(CRAFT.pool(host,BASE,span))
	glint.light_color = Color("ffb56b")
	glint.omni_range = 1.94
	glint.light_energy = 0.
	scene.add_child(glint)

func _cue(clip: String, db: float, pitch: float) -> void:
	if cues.has(clip): return
	cues[clip] = true
	var sound := host.get_node_or_null("/root/SoundDirector")
	if sound!=null: sound.play_scene_cue(host,clip,db,pitch)

func _reach(h: int, goal: Vector3, t: float, start:=.21, release:=1.025, curl:=.456) -> void:
	var w := smoothstep(start-.193,start,t)*(1.-smoothstep(release,release+.197,t))
	if w<=0.: return
	hands.reach(h,w,goal+Vector3.UP*.271*sin(PI*w),curl,.89,.25)
	if w>.999:
		var gap := hands.pad(h).distance_to(goal)
		grip_error[h] = maxf(grip_error[h],gap)
		samples[h] += 1
		contact = maxf(contact,1.-smoothstep(.019,.081,gap))

func _hinge(angle: float, sway: float) -> void:
	# Keep the eye of the pendant in the ring during both translations.
	kit.tag.basis = kit.collar.basis*Basis(Vector3.RIGHT,angle)*Basis(Vector3.UP,sway)
	var pin := kit.collar.transform*KIT.PIN
	kit.tag.position = pin+kit.tag.basis*KIT.ARM
	pin_error = maxf(pin_error,pin.distance_to(kit.tag.transform*(-KIT.ARM)))

func _bind(t: float) -> void:
	# Unwind without sliding. The right hand draws the complete collar forward.
	var feed := smoothstep(.221,.946,t)
	var offer := smoothstep(.265,1.019,t)
	var distance := .949*feed
	kit.reel.position = KIT.REEL-Vector3.BACK*distance
	kit.reel.rotation.x = -distance/.314
	kit.gauze.scale.z = .523+distance
	kit.collar.position = Vector3(.108*offer,.178*sin(PI*offer),.492*offer)
	kit.collar.rotation.y = -.231*offer
	_hinge(REST+.294*sin(PI*offer),.147*sin(TAU*offer))
	_reach(0,kit.reel.global_position+Vector3(.041,.295,-.105),t,.198,.946,.362)
	_reach(1,kit.grips[1].global_position,t)
	if t>.26: _cue("paper",-14.,.83)
	if t>.932: _cue("metal",-21.,1.61)

func _pass(t: float) -> void:
	var away := smoothstep(.223,1.019,t)
	kit.collar.position = Vector3(-.154*away,0,-.314*away)
	kit.collar.rotation.y = -.328*away
	_hinge(REST-.17*sin(PI*away),.236*sin(TAU*away))
	for h in 2: _reach(h,kit.grips[h].global_position,t)
	if t>.34: _cue("wood-step",-18.,.594)

func _keep(t: float) -> void:
	var pull := smoothstep(.273,.914,t)
	var resist := smoothstep(.223,.372,t)
	var slide := smoothstep(.371,1.023,t)
	kit.collar.position = Vector3(-.247*slide,0,.069*resist-.318*slide)
	kit.collar.rotation.y = -.205*slide
	_hinge(REST,0.)
	_reach(0,kit.grips[0].global_position,t)
	# Tilt before slipping the ring, then carry by the rim. The wrist lets
	# go before the last drop and the medal settles flat under gravity.
	var rise := sin(PI*pull)
	var tag := kit.tag
	var target := Vector3(.964,.295,.897)
	var q := smoothstep(.271,.421,t)
	loose = q>0.
	tag.position = tag.position.lerp(target,pull)+Vector3(.08*q,.764*rise,.27*rise)
	tag.rotation = Vector3(REST+.395*rise-.443*pull,-.515*rise,.281*sin(TAU*pull))
	_reach(1,tag.to_global(Vector3(.238,.07,-.217)),t,.224,.915,.516)
	if t>.34: _cue("metal",-15.,1.44)
	var drop := maxf(0.,t-.915)
	if drop<=0.: return
	var u := minf(1.,drop/.158)
	var b := clampf((drop-.158)/.067,0.,1.)
	tag.position.y = FLOOR+(.295-FLOOR)*(1.-u*u)+.012*sin(PI*b)
	tag.position.z += .175*u+.047*b
	tag.rotation.x = .24*(1.-u)+.015*sin(PI*b)
	if u>=1.: _cue("coins",-17.,.782)

func advance(age: float, t: float) -> void:
	var fill := smoothstep(0.,.533,age)*(1.-smoothstep(2.368,3.042,t))
	scene.visible = fill>0.
	ash.draw(scene,fill,t>2.36)
	kit.gauze.scale.z = .523
	match outcome:
		"recruited": _bind(t)
		"passed": _pass(t)
		"token": _keep(t)
		_: _hinge(REST,.056*sin(age*3.4)*(1.-smoothstep(.62,1.11,age)))
	if t>.215: _cue("creak",-19.,1.141)
	var pulse := smoothstep(.227,.645,t)*(1.-smoothstep(.796,1.386,t))
	var retreat := smoothstep(.193,1.027,t) if outcome=="passed" else 0.
	var offer := smoothstep(.295,1.068,t) if outcome=="recruited" else 0.
	kit.paw.emission_energy_multiplier = .21-.14*retreat+.18*offer+.202*pulse*(1.-retreat)
	glint.position = kit.tag.position+Vector3(-.24,.677,.383)
	glint.light_energy = fill*(.169+.233*pulse+.095*offer)*(1.-retreat)
	var points := [kit.collar.position,kit.reel.position,KIT.BOTTLE,kit.tag.position]
	for i in shadows.size():
		var p: Vector3 = points[i]
		var shadow := shadows[i]
		shadow.visible = scene.visible
		shadow.position = BASE+Vector3(p.x,.003,p.z)
		shadow.transparency = 1.-fill*(1.-.8*smoothstep(.08,.95,p.y))
		if i==0: shadow.rotation.y = kit.collar.rotation.y
