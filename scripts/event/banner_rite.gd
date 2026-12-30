extends RefCounted
## Display only. The outcome is the one already saved by FinalFiveEvents.
const KIT := preload("res://scripts/event/banner_kit.gd")
const GRASP := preload("res://scripts/event/ritual_grasp.gd")
const CRAFT := preload("res://scripts/event/relic_craft.gd")
const ASH := preload("res://scripts/event/well_ash.gd")
const BASE := Vector3(0,1.142,-1.771)
var host: Node3D
var hands: GRASP
var scene: Node3D
var kit: KIT
var ash: ASH
var shadow: MeshInstance3D
var roll_shadow: MeshInstance3D
var gauze: Node3D
var outcome := ""
var contact := 0.
var samples := [0,0]
var grip_error := [0.,0.]
var cues := {}
var scissor_error := 0.
var peak := 0.
var unrolled := 0.
var targets := [Vector3.ZERO,Vector3.ZERO]
var holding := [false,false]

func _init(parent: Node3D, grip: GRASP, stage: Node3D, rail: Node3D, scissors: Node3D) -> void:
	host = parent
	hands = grip
	scene = stage
	host.add_child(scene)
	scene.position = BASE
	kit = KIT.new(host,scene,rail,scissors)
	gauze = host._pivot(scene,Vector3.ZERO)
	host._block(gauze,Vector3(1.,.018,.385),Vector3.ZERO,kit.flax)
	for side: int in [-1,1]:
		host._block(gauze,Vector3(1.,.019,.016),Vector3(0,.001,.152*side),kit.worn)
	ash = ASH.new(host,scene)
	shadow = CRAFT.pool(host,BASE,Vector2(6.19,2.237))
	roll_shadow = CRAFT.pool(host,BASE,Vector2(.783,.798))

func _cue(key: String, clip: String, db: float, pitch: float) -> void:
	if cues.has(key): return
	cues[key] = true
	var sound := host.get_node_or_null("/root/SoundDirector")
	if sound!=null: sound.play_scene_cue(host,clip,db,pitch)

func _reach(h: int, goal: Vector3, t: float, start:=.192, release:=1.053, curl:=.421) -> void:
	var w := smoothstep(start-.177,start,t)*(1.-smoothstep(release,release+.177,t))
	if w<=0.: return
	hands.reach(h,w,goal+Vector3.UP*.243*sin(w*PI),curl,.89,.213)
	if w>.999:
		targets[h] = goal
		holding[h] = true
		contact = maxf(contact,1.-smoothstep(.019,.081,hands.pad(h).distance_to(goal)))

# Measured after both the prop and Tarot poses have been applied.
func trace() -> void:
	for h in 2:
		if holding[h]:
			grip_error[h] = maxf(grip_error[h],hands.pad(h).distance_to(targets[h]))
			samples[h] += 1

func _cut(t: float, progress: float) -> void:
	var pick := smoothstep(.21,.327,t)*(1.-smoothstep(.91,1.068,t))
	var squeeze := pow(sin(progress*3.*PI),2.)
	var hinge := kit.cloth.edge()+Vector3(.221,0,0)
	kit.tool.position = KIT.REST.lerp(hinge,pick)+Vector3.BACK*.255*sin(PI*pick)
	kit.tool.rotation.z = -.152*(1.-pick)
	if t>=.331 and t<=.91:
		scissor_error = maxf(scissor_error,(kit.tool.transform*(Vector3.LEFT*.221)).distance_to(kit.cloth.edge()))
	for i in 2:
		kit.blades[i].rotation.z = (2.*i-1.)*(.084+.212*pick*(1.-squeeze))
	_reach(0,kit.rail.to_global(Vector3(-1.563,.061,.027)),t)
	_reach(1,kit.blades[1].to_global(KIT.LOOP+Vector3.UP*.084),t,.2,1.073,.341+.231*squeeze)
	for k in 3:
		if progress>(k+.5)/3.: _cue("cut"+str(k),"metal",-19.,1.42+.063*k)
	if t>.93: _cue("strip","paper",-12.,.972)
	if t>1.169: _cue("land","wood-step",-22.,1.27)

func _raise(t: float) -> void:
	for h in 2:
		_reach(h,kit.rail.to_global(Vector3((2*h-1)*1.563,.061,.027)),t,.187+.026*h,1.071)
	if t>.29: _cue("silk","paper",-13.,.67)
	if t>.965: _cue("seat","wood-step",-18.,.926)

func _bind(t: float) -> void:
	var pull := smoothstep(.224,.988,t)
	var lift := sin(PI*pull)
	unrolled = 1.147*pull
	var reel := kit.linen_roll
	reel.position = KIT.ROLL+Vector3.LEFT*unrolled
	reel.rotation.z = unrolled/.181
	gauze.visible = unrolled>.001
	gauze.position = KIT.ROLL+Vector3(-unrolled*.5,-.181,0)
	gauze.scale.x = maxf(.001,unrolled)
	kit.forearm.position = KIT.WRIST+Vector3(.107*pull,.11*lift,0)
	kit.forearm.rotation.x = -.398*lift
	kit.dressing.rotation.x = -3.9*pull
	var pad := kit.dressing.global_position+Vector3(0,.154,.033)
	_reach(0,pad,t,.196,1.015,.328)
	_reach(1,reel.global_position+Vector3(0,.176,-.067),t,.214,1.012,.369)
	if t>.244: _cue("linen","paper",-13.,.817)
	if t>.886: _cue("knot","wood-step",-21.,1.23)

func advance(age: float,t: float) -> void:
	holding.fill(false)
	var fill := smoothstep(0.,.56,age)*(1.-smoothstep(2.37,3.043,t))
	scene.visible = fill>0.
	shadow.visible = scene.visible
	shadow.transparency = 1.-fill
	roll_shadow.visible = scene.visible
	roll_shadow.transparency = 1.-fill
	ash.draw(scene,fill,t>2.37)
	var raise_by := smoothstep(.235,.584,t)*(1.-smoothstep(.724,1.041,t)) if outcome=="standard" else 0.
	var cut := smoothstep(.331,.91,t) if outcome=="bandages" else 0.
	peak = maxf(peak,raise_by)
	kit.rail.position = Vector3(.038*raise_by,KIT.CLOTH.LEVEL+.474*raise_by,.118*raise_by)
	kit.rail.rotation.z = raise_by*.079
	kit.cloth.advance(t,fill,raise_by,cut)
	gauze.hide()
	match outcome:
		"bandages": _cut(t,cut)
		"standard": _raise(t)
		"passed": _bind(t)
	roll_shadow.position = BASE+Vector3(kit.linen_roll.position.x,.003,KIT.ROLL.z)
	var flicker := .989+.089*sin(17.*age)+.067*cos(23.1*age)
	kit.light.light_energy = fill*.619*flicker
	kit.flame.scale = Vector3(.78,flicker*1.86,.78)
	kit.flame.rotation.z = .093*sin(7.*age)-.361*raise_by
