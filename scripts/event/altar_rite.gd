extends RefCounted
## A cosmetic presentation. Choices, prices and recruitment stay in act_choice.
const CRAFT := preload("res://scripts/event/relic_craft.gd")
const ASH := preload("res://scripts/event/well_ash.gd")
const GRASP := preload("res://scripts/event/ritual_grasp.gd")
const FLOOR := Vector3(0,1.138,-1.46)
const LIP := Vector3(0,0.951,0.055)
const TRAY := Vector3(1.00,0.57,0.305)
const BLOOD := 0
const GOLD := 1
const TAKE := 2
const PASS := 3
var host: Node3D
var hands: GRASP
var altar := Node3D.new()
var ash: ASH
var shadow: MeshInstance3D
var carved := ShaderMaterial.new()
var liquid := ShaderMaterial.new()
var pool: MeshInstance3D
var inscription: MeshInstance3D
var gem: StandardMaterial3D
var wet: StandardMaterial3D
var gilt: StandardMaterial3D
var pile := Node3D.new()
var coins: Array[MeshInstance3D] = []
var lamps: Array[Node3D] = []
var light := OmniLight3D.new()
var flow: MeshInstance3D
var drops: Array[MeshInstance3D] = []
var ember: StandardMaterial3D
var played := {}
var branch := -1
var hand_error := 0.0
var grips := 0
var hit := -1.0
var released := Vector3.ZERO
var contact := 0.0
var handoff := false
var stream_seen := false
var peak := 0.0

func _finish(hex: String, metal: float, relief: float, emission := 0.085) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(hex)
	m.metallic = metal
	m.emission_enabled = true
	m.emission = m.albedo_color
	m.emission_energy_multiplier = emission
	CRAFT.finish(m,1.48,relief,0.92)
	return m

func _init(parent: Node3D, solver: GRASP) -> void:
	host = parent
	hands = solver
	host.add_child(altar)
	altar.position = FLOOR
	shadow = CRAFT.pool(host,FLOOR,Vector2(5.3,2.65))
	var basalt := _finish("59505a",0.09,1.36,0.11)
	var obsidian := _finish("302932",0.26,0.87)
	var bronze := _finish("b47a48",0.74,0.39,0.17)
	var worn := _finish("d0a568",0.68,0.31,0.23)
	var iron := _finish("50414a",0.73,0.55)
	# Rebated foot, continuous frieze and a deep cornice with bronze fillets.
	for layer: Array in [
		[3.42,0.10,1.29,0.05,obsidian],[3.34,0.044,1.21,0.113,bronze],
		[3.19,0.284,1.12,0.263,basalt],[3.31,0.045,1.19,0.409,bronze],
		[3.45,0.116,1.28,0.486,obsidian],[3.34,0.028,1.18,0.551,worn]]:
		host._cut(altar,Vector3.UP*layer[3],Vector3(layer[0],layer[1],layer[2]),layer[4])
	for side: float in [-1.0,1.0]:
		for x: float in [1.42,1.54]:
			host._cut(altar,Vector3(side*x,0.27,0.567),Vector3(0.065,0.265,0.058),bronze)
		var boss: Node3D = host._cut(altar,Vector3(side*1.48,0.27,0.61),Vector3(0.125,0.125,0.068),worn)
		boss.rotation.z = PI/4
		host._rim(altar,0.127,0.035,bronze,Vector3(1.67*side,0.297,0.12)).rotation.x = PI/2
		host._disc(altar,0.063,0.19,iron,Vector3(1.61*side,0.299,0.12),10).rotation.z = PI/2
		_lamp(side,bronze,iron,worn)
	var panel := QuadMesh.new()
	panel.size = Vector2(2.71,0.246)
	carved.shader = preload("res://shaders/altar_runes.gdshader")
	inscription = host._piece(altar,panel,carved,Vector3(0,0.267,0.565))
	# Hammered wine cup with a dark interior and a fluted lower shell.
	var profile := PackedVector2Array([Vector2(0.305,0.56),Vector2(0.33,0.595),
		Vector2(0.25,0.628),Vector2(0.17,0.645),Vector2(0.154,0.68),
		Vector2(0.32,0.708),Vector2(0.485,0.774),Vector2(0.585,0.874),
		Vector2(0.616,0.947),Vector2(0.56,0.952),Vector2(0.513,0.864),
		Vector2(0.394,0.793),Vector2(0.01,0.757)])
	host._piece(altar,CRAFT.turn(profile,24,0.028),bronze,Vector3(0,0,LIP.z))
	for rim: Vector2 in [Vector2(0.314,0.59),Vector2(0.217,0.664),Vector2(0.574,0.871),Vector2(0.606,0.948)]:
		host._rim(altar,rim.x,0.022,worn,Vector3(0,rim.y,LIP.z))
	gem = _finish("912433",0.22,0.12,0.52)
	for i in 13:
		var a := TAU*i/13.0
		var jewel: Node3D = host._cut(altar,Vector3(0.557*sin(a),0.828,0.557*cos(a)+LIP.z),Vector3(0.077,0.077,0.038),gem if i%3==0 else worn)
		jewel.rotation = Vector3(-0.48,a,PI/4)
	var disc := PlaneMesh.new()
	disc.size = Vector2(1.16,1.16)
	liquid.shader = preload("res://shaders/altar_offering.gdshader")
	pool = host._piece(altar,disc,liquid,Vector3(0,0.86,LIP.z))
	host._disc(altar,0.295,0.043,iron,TRAY,16)
	host._rim(altar,0.273,0.026,bronze,TRAY+Vector3.UP*0.033)
	altar.add_child(pile)
	pile.position = TRAY
	gilt = _finish("edb349",0.72,0.26,0.26)
	for i in 5:
		var p := Vector3(0.037*sin(i*2.0),0.049+i*0.044,0.026*cos(i*5.0))
		var coin: MeshInstance3D = host._disc(pile,0.176,0.043,gilt,p,24)
		coin.rotation.y = 2.6*i
		coins.append(coin)
	host._rim(coins[4],0.139,0.013,gilt,Vector3.UP*0.024)
	for i in 3:
		host._cut(coins[4],Vector3((i-1)*0.048,0.026,0),Vector3(0.018,0.015,0.132),iron)
	# Red glass seal under the Keeper's finger, separate from the coin tray.
	host._disc(altar,0.233,0.072,bronze,Vector3(-0.98,0.596,0.26),12)
	host._disc(altar,0.191,0.061,gem,Vector3(-0.98,0.657,0.26),12)
	host._rim(altar,0.183,0.019,worn,Vector3(-0.98,0.685,0.26))
	ash = ASH.new(host,altar)
	wet = _finish("bf0d24",0.08,0.1,0.4)
	wet.clearcoat_enabled = true
	wet.clearcoat = 0.88
	flow = host._disc(host,0.024,1.0,wet,Vector3.ZERO,10)
	flow.hide()
	for i in 5:
		var drop: MeshInstance3D = host._bead(host,0.034+0.005*sin(i),wet)
		drop.hide()
		drops.append(drop)
	light.omni_range = 2.15
	light.light_energy = 0
	host.add_child(light)

func _lamp(side: float, bronze: Material, iron: Material, worn: Material) -> void:
	var p := Vector3(1.435*side,0.555,-0.342)
	var foot := PackedVector2Array([Vector2(0.193,0),Vector2(0.149,0.076),Vector2(0.075,0.11),
		Vector2(0.062,0.307),Vector2(0.168,0.367),Vector2(0.192,0.445),Vector2(0.02,0.447)])
	host._piece(altar,CRAFT.turn(foot,8,0.055),iron,p)
	for v: Vector2 in [Vector2(0.172,0.03),Vector2(0.086,0.132),Vector2(0.111,0.317),Vector2(0.191,0.439)]:
		host._rim(altar,v.x,0.018,bronze,p+Vector3.UP*v.y)
	for j in 6:
		var a := j*TAU/6
		var tine := CylinderMesh.new()
		tine.top_radius = 0
		tine.bottom_radius = 0.037
		tine.height = 0.194
		tine.radial_segments = 6
		host._piece(altar,tine,worn,p+Vector3(0.179*cos(a),0.476,0.179*sin(a)))
	if ember==null: ember = host._metal("ff9b36",2.15)
	var tongue := PackedVector2Array([Vector2(0.01,0),Vector2(0.087,0.078),Vector2(0.076,0.176),Vector2(0.031,0.265),Vector2(0.002,0.392)])
	var lamp: MeshInstance3D = host._piece(altar,CRAFT.turn(tongue,3,0.13),ember,p+Vector3.UP*0.432)
	var glow := OmniLight3D.new()
	glow.light_color = Color("ff9a42")
	glow.omni_range = 1.24
	glow.position = Vector3.UP*0.115
	lamp.add_child(glow)
	lamps.append(lamp)

func _cue(key: String, sample: String, gain: float, pitch: float) -> void:
	if played.has(key): return
	played[key] = [sample,gain,pitch]
	var director := host.get_node_or_null("/root/SoundDirector")
	if director!=null:
		director.play_scene_cue(host,sample,gain,pitch)

func _place(age: float, t: float, rescue: bool) -> void:
	var descent := clampf((age-0.21)/0.52,0.0,1.0)
	var remove := smoothstep(2.45,3.1,t) if rescue else 0.0
	var reveal := smoothstep(0.055,0.62,age)*(1.0-smoothstep(2.55,3.11,t))
	var height := 0.31*(1.0-descent*descent)+0.4*remove
	altar.position = FLOOR+Vector3(0,height,-0.82*height)
	altar.visible = reveal>0.0
	ash.draw(altar,reveal,remove>0.0)
	shadow.visible = altar.visible
	shadow.scale = Vector3.ONE*maxf(0.01,reveal-0.35*height)
	inscription.visible = reveal>=0.36
	carved.set_shader_parameter("opacity",smoothstep(0.36,0.59,reveal))
	pool.visible = reveal>0.68
	if age>=0.12: _cue("appear","paper",-22,0.52)
	if age>=0.73: _cue("land","stone-step",-14,0.72)
	if remove>0.0: _cue("clear","creak",-23,1.24)
	var place := smoothstep(0.13,0.36,age)*(1.0-smoothstep(0.74,1.0,age))
	if place<=0.0 and (not rescue or not hands.collecting(t)): return
	for hand in 2:
		var handle := altar.position+Vector3((hand*2.0-1.0)*1.762,0.35,0.12)
		var carry := place
		if place>0.0:
			hands.reach(hand,place,handle,0.83,0.64,0.67)
		else:
			carry = hands.carry_away(hand,t,handle,0.83,0.64,0.67)
		if carry>0.999 and reveal>0.58:
			grips += 1
			hand_error = maxf(hand_error,handle.distance_to(hands.pad(hand)))

func _blood(t: float) -> void:
	var start := smoothstep(0.0,0.16,t)
	var close := smoothstep(0.22,0.55,t)
	var away := smoothstep(0.93,1.30,t)
	var seal := FLOOR+Vector3(-0.98,0.696,0.26)
	var target := seal.lerp(FLOOR+Vector3(-0.04,1.393,LIP.z+0.11),close)
	target.y += 0.23*sin(PI*start)+0.25*sin(PI*close)+0.117*sin(PI*away)
	hands.reach(0,start*(1.0-away),target,0.17+0.52*close,0.83+0.14*close,0.72)
	var tip := hands.pad(0)
	contact = maxf(contact,start*(1.0-smoothstep(0.03,0.12,tip.distance_to(seal))))
	var attach := tip+Vector3.DOWN*0.031
	var level := FLOOR.y+pool.position.y
	var duration := sqrt(2.0*maxf(0.0,attach.y-level)/9.81)
	var elapsed := maxf(0.0,t-0.52)
	if elapsed>0.0 and elapsed>=duration and hit<0.0: hit = t
	var leading := minf(duration,elapsed)
	var trailing := minf(duration,maxf(0.0,t-0.874))
	var bottom := maxf(level,attach.y-4.905*leading*leading)
	var top := attach.y-4.905*trailing*trailing
	flow.visible = t>0.52 and t<1.08 and top>bottom+0.006
	if flow.visible:
		stream_seen = true
		flow.position = Vector3(attach.x,(bottom+top)*0.5,attach.z)
		flow.scale = Vector3(1.0,top-bottom,1.0)
	for i in drops.size():
		var u := t-0.51-i*0.105
		var drop := drops[i]
		drop.visible = u>=0.0 and u<duration and t<1.11
		if drop.visible:
			drop.position = attach+Vector3(0.016*sin(i*2.5),-4.905*u*u,0.009*cos(i*3.5))
			drop.scale.y = 1.14+u*2.6
	if t>=0.17: _cue("pulse","cloth-hit",-14,0.68)
	if hit>=0.0: _cue("blood","cloth-hit",-13,0.51)

func _coins(t: float, taking: bool) -> void:
	var start := smoothstep(0.0,0.16,t)
	var raise_hand := smoothstep(0.215,0.52,t)
	var swing := smoothstep(0.37,0.79,t)
	var away := smoothstep(0.89,1.31,t)
	var seat := FLOOR+TRAY+Vector3.UP*0.251
	var aim := seat+Vector3.UP*(0.17*sin(PI*start)+0.74*raise_hand+0.17*sin(swing*PI))
	aim += Vector3(0.85,0.0,0.81)*swing if taking else Vector3(-1.06,0.0,-0.18)*swing
	hands.reach(1,start*(1.0-away),aim,0.19+0.79*smoothstep(0.0,0.14,t)*(1.0-smoothstep(0.76,0.97,t)),0.72+0.24*swing,0.57)
	var tip := hands.pad(1)
	contact = maxf(contact,start*(1.0-smoothstep(0.03,0.11,tip.distance_to(seat))))
	if t<0.18 or released!=Vector3.ZERO: return
	var center := seat.lerp(hands.pinch(1),smoothstep(0.18,0.29,t))
	pile.position = center-altar.position-Vector3.UP*0.25
	pile.rotation.z = 0.17*sin(PI*raise_hand)
	_cue("lift","coins",-20,1.13)
	if t>=0.75: released = pile.position

func _fall(t: float, taking: bool) -> void:
	# The fingers can be dealing cards again before the last coin lands.
	# Sample each trajectory from release so skipping a frame cannot lose the impact.
	var fall := maxf(0.0,t-0.75)
	if taking:
		if not pile.visible: return
		for i in coins.size():
			var coin := coins[i]
			var y := released.y+0.049+i*0.044
			var touch := sqrt(maxf(0.0,y-0.024)/4.905)
			var slide := maxf(0.0,fall-touch)
			var hop := maxf(0.0,0.95*slide-4.905*slide*slide)
			var flight := minf(fall,touch)
			var move := flight+slide*(0.92-0.23*minf(slide,0.8))
			coin.position = Vector3(0.037*sin(i*2.0)+move*(0.17+(i-2)*0.62),
				y-4.905*flight*flight+hop-released.y,0.026*cos(i*5.0)+move*(2.36+0.31*cos(3.4*i)))
			coin.rotation.x = flight*(3.0+i)*(1.0-smoothstep(0.0,0.17,slide))
			coin.rotation.y = i*2.6+1.15*move
			if fall>=touch and hit<0.0: hit = 0.75+touch
		pile.visible = fall<1.58
	else:
		for i in coins.size():
			var u := maxf(0.0,fall-i*0.039)
			var coin := coins[i]
			var rest := 0.792+0.044*i
			coin.position.y = maxf(rest-released.y,0.049+i*0.044-4.905*u*u)
			coin.rotation.x = 0.41*sin(PI*minf(1.0,u/0.26))
			if released.y+coin.position.y<=0.894 and hit<0.0: hit = t
		if hit>=0.0:
			var charred := smoothstep(0.0,0.32,t-hit)
			gilt.albedo_color = Color("edb349").lerp(Color("211822"),charred)
			gilt.emission_energy_multiplier = 0.26*(1.0-charred)
	if hit>=0.0: _cue("paid","coins" if taking else "metal",-18,0.82 if taking else 0.65)

func advance(age: float, t: float, choice: int, rescue: bool) -> void:
	_place(age,t,rescue)
	if choice>=0 and branch<0:
		branch = choice if rescue else (PASS if choice==3 else BLOOD)
	if t<1.32:
		match branch:
			BLOOD: _blood(t)
			GOLD,TAKE: _coins(t,branch==TAKE)
			PASS: pass
			_: pass
	if released!=Vector3.ZERO and (hit<0.0 or t-hit<1.2 or (branch==TAKE and pile.visible)):
		_fall(t,branch==TAKE)
	if branch==PASS and t>=0.15 and hit<0.0: hit = t
	var since := t-hit if hit>=0.0 else -1.0
	var flame := 1.0-smoothstep(0.15,0.68,since) if branch!=TAKE else 1.0
	var flash := smoothstep(0.0,0.22,since)*(1.0-smoothstep(0.52,1.16,since)) if branch!=PASS else 0.0
	if hit>=0.0 and not handoff:
		handoff = true
		hands.body.react_to(["satisfaction","respect","contempt","disappointment"][branch])
		_cue("verdict","warden-bell" if branch!=PASS else "paper",-25,[0.76,1.15,0.55,0.66][branch])
	for i in lamps.size():
		var lamp := lamps[i]
		var flicker := 0.88+0.10*sin(age*17.0+i)+0.08*sin(age*9.7+i*3.2)
		lamp.rotation.z = 0.12*cos(age*13.4+i)
		lamp.scale = Vector3(1.0,flicker+0.46*flash,1.0)*maxf(0.001,flame)
		var wick := lamp.get_child(0) as OmniLight3D
		wick.light_energy = 0.46*flicker*flame*smoothstep(0.28,0.54,age)
	peak = maxf(peak,flash)
	gem.emission_energy_multiplier = 0.31+flash*2.3
	carved.set_shader_parameter("ignition",since if branch!=PASS else -1.0)
	carved.set_shader_parameter("branch",branch)
	pool.position.y = 0.866+0.073*smoothstep(0.0,0.33,since) if branch==BLOOD else 0.871
	liquid.set_shader_parameter("age",age)
	liquid.set_shader_parameter("branch",branch)
	liquid.set_shader_parameter("moment",since)
	light.position = altar.position+LIP+Vector3(0,0.19,0.26)
	light.light_color = [Color("ff2715"),Color("ffb441"),Color("77bfff"),Color("a09090")][maxi(0,branch)]
	light.light_energy = (0.11*flame+1.13*flash)*smoothstep(0.52,0.76,age)*(1.0-smoothstep(2.53,3.04,t))
