extends RefCounted
## No state changes. The player has already resolved the encounter when the
## leaves begin moving. The table provides the previous seal and the prize.
const GRASP := preload("res://scripts/event/ritual_grasp.gd")
const CRAFT := preload("res://scripts/event/relic_craft.gd")
const ASH := preload("res://scripts/event/well_ash.gd")
const KIT := preload("res://scripts/event/crypt_kit.gd")
const BASE := Vector3(0,1.138,-0.998)
enum Act { OPEN, GOLD, LISTEN, CLOSE }
var host: Node3D
var hands: GRASP
var body: Node3D
var kit: KIT
var shadow: MeshInstance3D
var ash: ASH
var light := OmniLight3D.new()
var shrine := Node3D.new()
var icon := StandardMaterial3D.new()
var orders: Array[Node3D] = []
var coins: Array[Node3D] = []
var payout := 0
var waves: Array[Node3D] = []
var drops: Array[Node3D] = []
var kept := false
var branch := -1
var reward := ""
var empty := false
var scar := false
var clue := false
var played := {}
var samples := Vector2i.ZERO
var grip_error := Vector2.ZERO
var contact := 0.0
var peak := 0.0
var paid := 0
var shown := false
var echoes := 0

func _init(parent: Node3D, grip: GRASP, assembly: Node3D, previous: String) -> void:
	host = parent
	hands = grip
	body = assembly
	kept = previous=="kept"
	host.add_child(body)
	body.position = BASE
	body.scale = Vector3.ONE*0.93
	kit = KIT.new(host,body,kept,BASE)
	shadow = CRAFT.pool(host,BASE,Vector2(4.86,2.18))
	_contents()
	ash = ASH.new(host,body)
	light.omni_range = 1.85
	light.light_energy = 0
	light.position = Vector3(0,0.667,0.238)
	body.add_child(light)

func _contents() -> void:
	for i in 8:
		var coin: Node3D = host._coin()
		coin.reparent(body,false)
		coin.hide()
		coins.append(coin)
	body.add_child(shrine)
	shrine.hide()
	kit.face(shrine,Vector3.ZERO,0.325,0.101,kit.black,32)
	kit.ring(shrine,Vector3.BACK*0.052,0.32,0.018,kit.metal)
	kit.ring(shrine,Vector3.BACK*0.058,0.283,0.009,kit.edge)
	var plane := QuadMesh.new()
	plane.size = Vector2(0.565,0.565)
	icon.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	icon.alpha_scissor_threshold = 0.38
	icon.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	host._piece(shrine,plane,icon,Vector3.BACK*0.069)
	for side: float in [-1.,1.]:
		var scroll := Node3D.new()
		body.add_child(scroll)
		orders.append(scroll)
		scroll.hide()
		kit.block(scroll,Vector3.ZERO,Vector3(0.31,0.475,0.018),kit.paper)
		for y: float in [-0.229,0.235]:
			host._disc(scroll,0.033,0.342,kit.paper,Vector3(0,y,0.018),12).rotation.z = PI*0.5
		for i in 6:
			var span := 0.21-0.053*fposmod(i*0.618+side*0.22,1.)
			kit.block(scroll,Vector3(span/2-0.104,0.156-i*0.037,0.013),Vector3(span,0.011,0.007),kit.black)
		for signum: float in [-1.,1.]:
			kit.block(scroll,Vector3(signum*0.036,-0.209,0.014),Vector3(0.041,0.183,0.011),kit.red).rotation.z = 0.217*signum
		kit.face(scroll,Vector3(0,-0.136,0.024),0.068,0.036,kit.red if side<0 else kit.bronze,10)
		kit.ring(scroll,Vector3(0,-0.136,0.044),0.047,0.009,kit.gold)
		var drop: Node3D = host._bead(body,0.046,kit.red)
		drop.hide()
		drops.append(drop)
	for i in 3:
		var wave := kit.ring(body,Vector3.ZERO,0.44,0.013,kit.ice)
		wave.hide()
		waves.append(wave)

func confirm(slot: int, artifact: String, art: Texture2D) -> void:
	if branch!=-1: return
	branch = slot
	reward = artifact
	empty = slot==Act.OPEN and reward.is_empty()
	scar = slot==Act.LISTEN or (slot==Act.OPEN and not empty and not kept)
	clue = slot==Act.LISTEN or (slot==Act.OPEN and kept)
	if not reward.is_empty(): icon.albedo_texture = art
	# Coin stacks use the same five-gold denomination as the lost purse.
	payout = 7 if empty else ((8 if kept else 5) if slot==Act.GOLD else 0)

func _cue(key: String, clip: String, db: float, pitch: float) -> void:
	if played.has(key): return
	played[key] = true
	var director := host.get_node_or_null("/root/SoundDirector")
	if director!=null: director.play_scene_cue(host,clip,db,pitch)

func _hands(t: float) -> void:
	for h in 2:
		var weight := smoothstep(0.025*h,0.205+0.025*h,t)*(1.-smoothstep(0.919+0.041*h,1.201+0.039*h,t))
		if weight<=0.: continue
		var aim := kit.studs[h].to_global(Vector3.UP*0.026)
		var curl := 0.35+0.34*smoothstep(0.174,0.429,t)
		var goal := aim+Vector3.UP*0.193*sin(PI*weight)
		hands.reach(h,weight,goal,curl,0.892,0.32)
		if weight>0.999:
			var gap := hands.pad(h).distance_to(aim)
			samples[h] += 1
			grip_error[h] = maxf(grip_error[h],gap)
			contact = maxf(contact,1.-smoothstep(0.019,0.081,gap))

func _outcome(t: float) -> void:
	if scar:
		# The price is taken from the lock. No red flash on a free or empty opening.
		var flow := clampf((t-0.39)/0.49,0.,1.)
		for i in 2:
			var drop := drops[i]
			drop.visible = flow>0.0 and flow<1.0 and (i==0 or not kept)
			drop.position = body.to_local(kit.studs[i].global_position)+Vector3(0,-0.456*flow*flow,0.062)
			drop.scale.y = 1.+flow*1.53
	if not reward.is_empty():
		var rise := smoothstep(0.713,1.247,t)*(1.-smoothstep(1.692,2.141,t))
		shrine.visible = rise>0.
		shrine.position = Vector3(0,0.579+rise*0.157+0.039*sin(6.*t),-0.056+0.786*rise)
		shrine.rotation.x = -0.37*rise
		shrine.rotation.y = (1.-rise)*0.84+0.081*sin(t*5.2)
		if rise>=1.: shown = true
	if clue:
		var listen := branch==Act.LISTEN
		for i in 2:
			var u := smoothstep(0.807+0.089*i,1.376+0.089*i,t)*(1.-smoothstep(1.713,2.127,t))
			var side := i*2.0-1.
			var scroll := orders[i]
			scroll.visible = u>0.
			var dx := 0.241 if listen else 0.835
			scroll.position = Vector3(side*(0.103+dx*u*u*u),0.514+u*(0.35+0.056*sin(t*6.1+i*2.5)),0.122+0.826*u)
			scroll.rotation = Vector3(-0.324*u,side*(1.-u),side*(0.324*u+0.059*sin(5.*t)))
		if t>=0.948: _cue("orders","paper",-16.,0.73)
	if branch==Act.LISTEN:
		for i in waves.size():
			var u := (t-0.661-i*0.297)/0.868
			var wave := waves[i]
			wave.visible = u>0. and u<1.
			if not wave.visible: continue
			wave.position = Vector3(0,0.742+0.404*u,0.187+0.534*u)
			wave.scale = Vector3(0.34+2.24*u,0.31+1.17*u,1.)
			wave.rotation.x = PI*0.5-0.39
			echoes = maxi(echoes,i+1)
			_cue("echo"+str(i),"warden-bell",-17.-4.*i,0.63-0.02*i)
	for i in payout:
		var v := clampf((t-0.732-i*0.058)/0.536,0.,1.)
		var coin := coins[i]
		coin.visible = v>0.
		if not coin.visible: continue
		var side := 2.*(i%2)-1.
		var land := Vector3(side*(1.598+0.028*sin(i*1.4)),0.029+0.053*floorf(i*0.5),0.187+0.026*sin(i*2.4))
		coin.position = Vector3(0,0.622,0.172).lerp(land,v)+Vector3(0,0.559,0.713)*sin(PI*v)
		coin.rotation = Vector3(TAU*v,2.399*i,sin(v*PI)*0.65)
		if v>=1.:
			paid = i+1
			_cue("gold","coins",-15.,1.04)

func advance(age: float, t: float) -> void:
	var fill := smoothstep(0.025,0.651,age)*(1.-smoothstep(2.265,3.037,t))
	body.visible = fill>0.
	shadow.visible = body.visible
	shadow.transparency = 1.-fill
	ash.draw(body,fill,t>2.265)
	var closing := branch==Act.CLOSE
	var unlock := smoothstep(0.23,0.465,t)
	var drag := smoothstep(0.377,0.874,t)
	var force := branch==Act.OPEN and scar
	var recoil := sin(drag*TAU*2.)*sin(drag*PI) if force else 0.
	var travel := 1.0-smoothstep(1.929,2.424,t)
	var open := (0.112+0.023*sin(age*2.64))*(1.-drag)
	if not closing:
		open += drag*(0.91 if branch==Act.LISTEN else 1.428)*travel + 0.128*recoil
	peak = maxf(peak,open)
	for i in 2:
		var side := 2.0*i-1.0
		kit.doors[i].rotation.y = side*open
		kit.bolts[i].position.x = -side*(0.351+0.089*unlock if closing else 0.351-0.137*unlock)
	kit.crown.rotation.z = -1.093+(1.093 if not closing else -0.594)*unlock
	_hands(t)
	_outcome(t)
	var glow := smoothstep(0.204,0.551,t)*(1.-smoothstep(1.46,2.274,t))
	var pulse := 0.5+0.5*sin(age*3.84)
	var loss := smoothstep(0.231,0.404,t)*(1.-smoothstep(0.671,0.954,t)) if scar else 0.
	var flame := Color("ee3c18")
	var shine := (Color("7bcfff") if kept or branch==Act.LISTEN else Color("ffad50")).lerp(flame,loss)
	kit.ice.emission = shine
	kit.ice.emission_energy_multiplier = 0.27+0.15*pulse+1.97*glow
	kit.fire.emission_energy_multiplier = 1.28+0.62*sin(age*13.9)+0.41*sin(age*8.5)
	kit.red.emission_energy_multiplier = 0.197+1.36*loss
	light.light_color = shine
	light.light_energy = fill*(0.084+0.066*pulse+glow*(0.37 if closing else 1.529))
	if kept:
		kit.moon.set_shader_parameter("reveal",fill)
		kit.moon.set_shader_parameter("awake",0.18*pulse+glow)
	if t>=0.232: _cue("bolt","metal",-18.,0.76 if force else 1.17)
	if t>=0.407 and not closing: _cue("hinge","creak",-19.,0.64 if force else 0.92)
	if t>=0.526 and force: _cue("break","cloth-hit",-13.,0.61)
	if t>=0.85: _cue("stop","stone-step",-16.,0.67 if closing else 1.04)
	if shown: _cue("relic","warden-bell",-21.,1.22 if kept else 0.84)
