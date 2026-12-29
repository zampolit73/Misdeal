extends RefCounted
## A response to the already resolved choice. No rolls, input, timers or run writes.
const KIT := preload("res://scripts/event/bridge_kit.gd")
const GRASP := preload("res://scripts/event/ritual_grasp.gd")
const CRAFT := preload("res://scripts/event/relic_craft.gd")
const ASH := preload("res://scripts/event/well_ash.gd")
# Leave the central seal and the near Tarot edge clear. Throw the
# longest arc first so the following coins cannot overtake it.
const LANDINGS := [-1.343,-1.011,-.679,.666,1.006]
const BASE := Vector3(0,1.142,-1.595)
var host: Node3D
var hands: GRASP
var scene: Node3D
var kit: KIT
var ash: ASH
var shadow: MeshInstance3D
var coins: Array[Node3D] = []
var marks: Array[MeshInstance3D] = []
var cues := {}
var outcome := ""
var contact := 0.
var samples := [0,0]
var grip_error := [0.,0.]
var strain := 0.
var steps := 0
var crossing := 0.
var dropped := 0.
var paid := 0

func _init(parent: Node3D,grip: GRASP,stage: Node3D,span: Node3D,gear: Node3D,meeting: bool) -> void:
	host = parent
	hands = grip
	scene = stage
	host.add_child(scene)
	scene.position = BASE
	kit = KIT.new(host,scene,span,gear,meeting)
	shadow = CRAFT.pool(host,BASE,Vector2(6.17,2.616))
	ash = ASH.new(host,scene)

func confirm(action: String,roll: Variant,delta_gold: int) -> void:
	if not outcome.is_empty(): return
	outcome = action
	if action=="rush": outcome = "win" if roll==true else "fall"
	# Each visible coin represents five gold actually credited by act_choice.
	paid = maxi(0,delta_gold)
	for i in floori(paid/5.):
		var coin: Node3D = host._coin()
		coin.reparent(scene,false)
		coin.hide()
		coins.append(coin)
		var spot := CRAFT.pool(host,BASE,Vector2(.379,.333))
		spot.hide()
		marks.append(spot)

func _cue(key: String,clip: String,db: float,pitch: float) -> void:
	if cues.has(key): return
	cues[key] = true
	var sound := host.get_node_or_null("/root/SoundDirector")
	if sound!=null: sound.play_scene_cue(host,clip,db,pitch)

func _reach(h: int,goal: Vector3,t: float,start:=.198,release:=1.014,curl:=.47) -> void:
	var w := smoothstep(start-.184,start,t)*(1.-smoothstep(release,release+.193,t))
	if w<=0.: return
	hands.reach(h,w,goal+Vector3.UP*(.246*sin(w*PI)),curl,.91,.248)
	if w>.999:
		var gap := hands.pad(h).distance_to(goal)
		grip_error[h] = maxf(grip_error[h],gap)
		samples[h] += 1
		contact = maxf(contact,1.-smoothstep(.019,.081,gap))

func _wind(h: int,t: float,angle: float) -> void:
	var wheel := kit.wheels[h]
	wheel.rotation.z = (1.-2.*h)*angle
	_reach(h,wheel.to_global(KIT.CRANK+Vector3.UP*.047),t)

func _rescue(t: float) -> void:
	# Lift the quiver out of its socket, clear the near chain and lay it
	# flat. The last part of the descent belongs to the released prop.
	var pick := smoothstep(.221,.944,t)
	var swing := sin(PI*pick)
	var q := kit.quiver
	q.position = KIT.QUIVER.lerp(Vector3(.615,.54,.622),pick)+Vector3.UP*.619*swing
	q.rotation = Vector3(.147*swing,-.24*swing,1.323*pick)
	_reach(1,q.to_global(Vector3(.112,.264,.071)),t,.206,.944,.521)
	var u := clampf((t-.944)/.179,0.,1.)
	var b := clampf((t-1.123)/.081,0.,1.)
	q.position.y -= .387*u*u-.018*sin(PI*b)
	q.position.z += .294*u+.065*b
	q.position.x -= .189*u
	q.rotation.z += (PI*.5-1.323)*u
	kit.scar.emission_energy_multiplier = .101+1.31*smoothstep(.613,1.007,t)-.72*smoothstep(1.12,1.501,t)
	if t>.647: _cue("scar","warden-bell",-22.,1.27)
	if t>=1.123: _cue("quiver","wood-step",-16.,1.311)

func _loot(t: float,fill: float) -> void:
	for i in coins.size():
		var coin := coins[i]
		var start := .463+.089*i
		var origin := Vector3(1.291-.216*i,.799,.348)
		if outcome=="loot_recruitment":
			origin = KIT.POUCH+Vector3(0,.409,.021)
			start += .15
		elif outcome=="win":
			origin = Vector3(1.239,.672,-.039)
			start += .223
		var u := clampf((t-start)/.631,0.,1.)
		var b := clampf((t-start-.631)/.196,0.,1.)
		coin.visible = u>0. and fill>.17
		if not coin.visible:
			marks[i].hide()
			continue
		var lane := i+1 if coins.size()==3 else i
		var dest := Vector3(LANDINGS[lane],.027,.394+.066*cos(i*3.58))
		var pos := origin.lerp(dest,u)
		pos.y += (.532+.057*sin(i*4.3))*4.*u*(1.-u)+.106*sin(b*PI)
		pos.z += .332*sin(u*PI)+.075*b
		coin.position = pos
		coin.rotation = Vector3((1.-u)*TAU+.168*sin(b*PI),i*1.37+u*2.31,.221*sin(u*PI))
		coin.scale = Vector3.ONE*smoothstep(.17,.638,fill)
		marks[i].visible = true
		marks[i].position = BASE+Vector3(pos.x,.004,pos.z)
		marks[i].transparency = 1.-fill*(1.-smoothstep(.025,.77,pos.y))
		if u>=1.: _cue("coin"+str(i),"coins",-19.-i,.923+.116*i)

func _span(t: float) -> void:
	var rushed := outcome in ["win","fall"]
	var careful := outcome=="careful"
	var falls := outcome=="fall"
	var lost := outcome in ["abandon","loot_recruitment"]
	var center := smoothstep(.204,.818 if rushed else (1.932 if careful else 1.272),t)
	crossing = minf(.5,center) if falls else center
	var f := crossing*10.+1.
	var pull := smoothstep(.197,.607,t)*(1.-smoothstep(.721,1.24,t))
	var slack := smoothstep(.441,.872,t) if lost else 0.
	var collapse := smoothstep(.503,.782,t) if falls else 0.
	var shock := .0
	if falls:
		var dt := maxf(0.,t-.782)
		shock = sin(dt*25.)*exp(-dt*5.21)
	dropped = collapse
	for i in KIT.COUNT:
		var p := kit.deck[i]
		var middle := sin(PI*i/(KIT.COUNT-1))
		var stress := exp(-.773*(i-f)*(i-f))*sin(PI*crossing)
		var force := .048 if careful else (.154 if rushed else .097)
		var wave := sin(i*1.25-17.*t)*pull
		var depth := force*stress*(1.-collapse)
		var breakage := clampf(1.68-.565*absf(i-6),0.,1.)
		var sag := .172+depth+.033*wave+.136*slack
		if outcome=="recruit": sag -= .146*pull
		if outcome=="scavenge": sag += .06*pull
		var drop := (.233*collapse-.046*shock)*breakage
		p.position = Vector3((i-6)*KIT.STEP,.639-sag*middle-drop,.014*middle*wave)
		p.rotation.z = .071*(i-6)/6.+.047*wave+.18*drop*signf(i-6)
		p.rotation.x = .041*sin(i*7.68)+.093*wave+.286*drop*sin(1.61*i)
		strain = maxf(strain,absf(sag-.172)*middle+drop)
	kit.tension(slack+collapse)
	if kit.walker!=null:
		var n := mini(11,floori(f))
		var a := f-n
		var hop := sin(PI*a)
		var travel := kit.deck[n].position.lerp(kit.deck[n+1].position,a)
		kit.walker.position = travel+Vector3(.031*hop,.063+hop*(.074 if rushed else .023),.025)
		kit.walker.rotation = Vector3(.013*sin(PI*f),.143*hop,.116*sin(TAU*f)+collapse*.99+.171*shock)
		kit.walker.position.y += .077*collapse
		kit.walker.position.z += .113*collapse
		if crossing>0. and n>steps:
			steps = n
			if n%3==1: _cue("step"+str(n),"wood-step",-22.,.751+n*.051)
	if falls and t>.527: _cue("break","wood-step",-10.,.52)
	if falls and t>.714: _cue("fall","metal",-12.,.711)
	if lost and t>.61: _cue("slack","creak",-14.,.607)

func advance(age: float,t: float) -> void:
	var fill := smoothstep(0.,.566,age)*(1.-smoothstep(2.37,3.043,t))
	scene.visible = fill>0.
	shadow.visible = scene.visible
	shadow.transparency = 1.-fill
	kit.chain_node.visible = fill>.21
	kit.chain_node.transparency = 1.-smoothstep(.21,.87,fill)
	ash.draw(scene,fill,t>2.37)
	_span(t)
	var turn := smoothstep(.215,.989,t)
	var angle := 2.031*turn
	match outcome:
		"recruit":
			_wind(0,t,angle)
			_rescue(t)
		"loot_recruitment":
			_wind(0,t,-angle*.64)
			kit.flap.rotation.x = -1.679*smoothstep(.218,.816,t)
			_reach(1,kit.flap.to_global(KIT.CLASP+Vector3(0,.037,.026)),t,.204,1.032,.343)
			if t>.51: _cue("bag","paper",-17.,1.047)
		"abandon":
			_wind(0,t,-angle)
			_wind(1,t,-angle*.86)
		"scavenge":
			_wind(0,t,angle)
			var snag := smoothstep(.23,.82,t)
			_reach(1,scene.to_global(_hook(snag)),t,.212,.96,.382)
		"win","fall","careful":
			var effort := .52 if outcome=="careful" else 1.28
			_wind(0,t,angle*effort)
			_wind(1,t,angle*effort-.72*dropped)
	if t>.207: _cue("start","creak",-21.,1.219)
	_loot(t,fill)
	for i in 2:
		var flame := .812+.081*sin(age*15.7+i)+.05*cos(age*25.3+i*1.7)
		if i==1 and outcome in ["abandon","loot_recruitment"]:
			flame *= 1.-smoothstep(.422,1.134,t)
		if outcome=="fall": flame *= 1.-.76*dropped
		if outcome=="win": flame += .49*smoothstep(.691,.938,t)
		kit.lights[i].light_energy = .504*flame*fill
		kit.fires[i].emission_energy_multiplier = 2.35*flame
		kit.fires[i].albedo_color = Color("2e1916").lerp(Color("ff9d39"),minf(1.,flame*2.))
		kit.lamps[i].rotation.z = .065*sin(age*11.+i)*sin(turn*PI)
	if kit.walker!=null:
		kit.rune.emission_energy_multiplier = 2.36-2.29*dropped
		kit.rune.albedo_color = Color("ffbd5a").lerp(Color("601b11"),dropped)
		kit.step_light.light_energy = fill*(.496+.094*sin(age*11.))*(1.-dropped)

func _hook(amount: float) -> Vector3:
	var a := kit.deck[12].transform*Vector3(0,.354,.339)
	var b := kit.deck[9].transform*Vector3(0,.354,.339)
	return a.lerp(b,amount)+Vector3.UP*(.018-.42*amount*(1.-amount))
