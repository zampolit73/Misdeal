extends RefCounted
## Cosmetic response to a confirmed Ash Rest choice. No input, loot rolls,
## party writes, camera movement or Travel scheduling in this performance.
const GRASP := preload("res://scripts/event/ritual_grasp.gd")
const CRAFT := preload("res://scripts/event/relic_craft.gd")
const KIT := preload("res://scripts/event/ash_rest_kit.gd")
const FIRE := preload("res://scripts/event/camp_fire.gd")
const SOUND := preload("res://scripts/event/camp_foley.gd")
const ASH := preload("res://scripts/event/well_ash.gd")
const BASE := Vector3(0,1.142,-1.58)
enum { INVITE, SUPPLIES, DEPART, KNIGHT, RANGER, MAGE, PASS_BY }
var host: Node3D
var hands: GRASP
var scene: Node3D
var kit: KIT
var fire: FIRE
var sound: SOUND
var ash: ASH
var shadow: MeshInstance3D
var branch := -1
var rescue: bool
var coins: Array[Node3D] = []
var seal := Node3D.new()
var imprint := ""
var samples := [0,0]
var grip_error := [0.,0.]
var contact := 0.
var peak := 0.
var opening := 0.
var draw := 0.

func _init(parent: Node3D, grip: GRASP, tray: Node3D, hearth: Node3D, gear: Node3D, meeting: bool) -> void:
	host = parent
	hands = grip
	scene = tray
	rescue = meeting
	host.add_child(scene)
	scene.position = BASE
	scene.add_child(hearth)
	scene.add_child(gear)
	shadow = CRAFT.pool(host,BASE,Vector2(6.55,2.95))
	hearth.position = Vector3.UP*.231
	hearth.scale = Vector3(.726,.733,.785)
	fire = FIRE.new(host,hearth)
	kit = KIT.new(host,gear,rescue)
	ash = ASH.new(host,scene)
	fire.ignite()
	sound = SOUND.new(host)
	scene.add_child(seal)
	seal.hide()

func confirm(index: int,gold: int,skill: String,art: Texture2D) -> void:
	if branch>=0: return
	branch = index if rescue else KNIGHT+index
	if branch==SUPPLIES:
		for i in floori(maxi(0,gold)/5.):
			var coin: Node3D = host._coin()
			coin.reparent(scene,false)
			coin.hide()
			coins.append(coin)
	if skill.is_empty() or art==null: return
	imprint = skill
	# Burnished travelling badge. The image comes from the learned upgrade.
	var enamel := StandardMaterial3D.new()
	var face: Texture2D = host._cell(art)
	enamel.albedo_texture = face
	enamel.albedo_color = Color("bcb4a3")
	enamel.roughness = .83
	enamel.metallic_specular = .093
	enamel.emission_enabled = true
	enamel.emission_texture = face
	enamel.emission = Color("ffdeab")
	enamel.emission_energy_multiplier = .51
	host._disc(seal,.544,.091,kit.copper,Vector3.ZERO,16)
	host._rim(seal,.521,.027,kit.brass,Vector3.UP*.034)
	host._rim(seal,.463,.019,kit.brass,Vector3.UP*.058)
	var inset := SurfaceTool.new()
	inset.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 48:
		for v: int in [-1,i,i+1]:
			var p := Vector2.ZERO if v<0 else Vector2.from_angle(v*TAU/48.)
			inset.set_normal(Vector3(p.x*.26,1.,p.y*.26).normalized())
			inset.set_uv(Vector2(.5,.5)+p*.49)
			inset.add_vertex(Vector3(.466*p.x,.091 if v<0 else .055,.466*p.y))
	host._piece(seal,inset.commit(),enamel,Vector3.ZERO)
	for i in 8:
		var a := TAU*i/8.
		host._stone(seal,Vector3(.498*cos(a),.064,.498*sin(a)),.025,kit.bone)

func _take(h: int,goal: Vector3,t: float,start:=.195,end:=1.036,curl:=.51) -> void:
	var weight := smoothstep(start-.177,start,t)*(1.-smoothstep(end,end+.199,t))
	if weight<=0.: return
	var arc := Vector3.UP*(.217*sin(PI*weight))
	hands.reach(h,weight,goal+arc,curl,.912,.264)
	if weight>.999:
		var error := hands.pad(h).distance_to(goal)
		grip_error[h] = maxf(grip_error[h],error)
		samples[h] += 1
		contact = maxf(contact,1.-smoothstep(.019,.081,error))

func _ear(h: int,t: float) -> void:
	_take(h,scene.to_global(KIT.HANDLE*Vector3(2*h-1,1,1)+Vector3.UP*.063),t)

# The wrist stops at release. Give the stave its own short flight until
# the leather binding and the horn of each limb rest on the tabletop.
func _land(t: float,forward: float) -> void:
	var dt := t-.965
	if dt<=0.: return
	var bow := kit.bow
	var drop := bow.position.y-.078
	var duration := sqrt(2.*drop/19.6)
	var u := minf(1.,dt/duration)
	var rebound := clampf((dt-duration)/(.38*duration),0.,1.)
	bow.position.y += drop*(.1444*rebound*(1.-rebound)-u*u)
	bow.position.z += forward*(.926*u+.074*rebound*(2.-rebound))
	bow.rotation.z += (PI*.5-bow.rotation.z)*u
	if dt>=duration: sound.cue("land","wood-step",-21.,1.237)

func _invite(t: float) -> void:
	var offer := smoothstep(.213,.963,t)
	var bow := kit.bow
	bow.position = KIT.PALM.lerp(Vector3(-.836,.443,.649),offer)+Vector3.UP*.435*sin(offer*PI)
	bow.rotation.x = .642*(1.-offer)
	bow.rotation.z = .255+offer*1.212
	bow.rotation.y = -.38*sin(offer*PI)
	kit.scar.emission_energy_multiplier = .13+1.68*sin(offer*PI)+.62*offer
	_take(0,bow.to_global(Vector3(-.065,.012,0)),t,.195,.961)
	_land(t,.385)
	_ear(1,t)
	if t>.622: sound.cue("scar","warden-bell",-20.,.641)

func _supplies(t: float) -> void:
	var lift := smoothstep(.224,.676,t)
	kit.flap.rotation.x = -1.528*lift-.085*sin(lift*PI)
	kit.bag.position.z = .106+.204*smoothstep(.685,1.032,t)
	opening = lift
	_ear(0,t)
	_take(1,kit.flap.to_global(KIT.CLASP+Vector3.BACK*.104),t,.214,1.047,.38)
	for i in coins.size():
		var u := (t-.576-.082*i)/.658
		var coin := coins[i]
		coin.visible = u>0.
		if u<=0.: continue
		var v := minf(1.,u)
		var b := clampf((u-1.)*3.71,0.,1.)
		var pos := Vector3(1.635,.565,.244).lerp(Vector3(.715+.339*i,.023,.981+.153*sin(2.7*i)),v)
		coin.position = pos+Vector3.UP*((2.583+.18*i)*v*(1.-v)+.431*b*(1.-b))
		coin.rotation = Vector3(TAU*(v-1.)+.249*sin(b*PI),v*(2.96+i),.19*sin(v*PI))
		if u>1.: sound.cue("till"+str(i),"coins",-18.-i,.95+.07*i)

func _depart(t: float) -> void:
	var lower := smoothstep(.235,.963,t)
	kit.bow.rotation.x = .642*(1.-lower)
	kit.bow.rotation.z = .255+1.246*lower
	kit.bow.position = KIT.PALM.lerp(Vector3(-1.645,.315,.484),lower)
	kit.bow.position.y += .21*sin(lower*PI)
	kit.bag.position.z = .106-.385*lower
	_take(0,kit.bow.to_global(Vector3(-.073,.02,0)),t,.195,.961)
	_land(t,.188)
	_take(1,kit.bag.to_global(Vector3(0,.432,.445)),t)

func _repair(t: float) -> void:
	var up := smoothstep(.222,.528,t)-smoothstep(.773,1.042,t)
	var set := smoothstep(.499,.809,t)
	var strike := sin(PI*set)
	var shield := kit.shield
	shield.position = Vector3(1.713,.604,.035)+Vector3(-.467,.432,.405)*up-Vector3.UP*.183*strike
	shield.rotation = Vector3(-.325+.173*up,-.24+.203*up,.268*up-.165*strike)
	for i in kit.fractures.size():
		kit.fractures[i].visible = set<.171+.197*i
	kit.weld.emission_energy_multiplier = .151+2.09*strike
	_ear(0,t)
	_take(1,shield.to_global(Vector3(.566,.089,.027)),t,.205,1.066)
	if t>=.623: sound.cue("join","metal",-12.,1.213)

func _string(t: float) -> void:
	var up := smoothstep(.191,.438,t)-smoothstep(.884,1.084,t)
	var pull := smoothstep(.461,.789,t)*(1.-smoothstep(.79,.854,t))
	var tail := maxf(0.,t-.854)
	var recoil := .052*sin(tail*61.)*exp(-tail*13.)
	var bow := kit.bow
	bow.position = KIT.PALM.lerp(Vector3(-.315,.894,.734),up)
	bow.position.y += .19*sin(PI*up)
	bow.rotation.x = .642*(1.-up)
	bow.rotation.z = .255*(1.-up)+.17*pull
	kit.bend(.445*pull+recoil)
	draw = maxf(draw,pull)
	_take(0,bow.to_global(Vector3(-.068,0,0)),t,.181,1.085,.638)
	_take(1,kit.nock.to_global(Vector3(.021,0,0)),t,.435,.791,.304)
	if t>.49: sound.cue("draw","creak",-18.,1.146)
	if t>.792: sound.cue("release","wood-step",-14.,1.84)

func _kindle(t: float) -> void:
	var arc := smoothstep(.226,.584,t)-smoothstep(.758,1.032,t)
	var pulse := sin(arc*PI)
	kit.boss.position = Vector3.BACK*.186+Vector3(-.794,.642,.581)*arc+Vector3(.0,.18,.188)*pulse
	kit.boss.rotation.y = .47*arc
	kit.lens.emission_energy_multiplier = .21+arc*1.08
	fire.roll(smoothstep(.523,.826,t))
	_ear(0,t)
	_take(1,kit.boss.to_global(Vector3(.177,.045,.09)),t,.204,1.057,.442)
	if t>=.606: sound.cue("breath","warden-bell",-18.,1.36)

func advance(age: float,t: float) -> void:
	var fill := smoothstep(0.,.532,age)*(1.-smoothstep(2.361,3.041,t))
	scene.visible = fill>0.
	shadow.visible = scene.visible
	shadow.transparency = 1.-fill
	ash.draw(scene,fill,t>2.361)
	match branch:
		INVITE: _invite(t)
		SUPPLIES: _supplies(t)
		DEPART: _depart(t)
		KNIGHT: _repair(t)
		RANGER: _string(t)
		MAGE: _kindle(t)
		PASS_BY:
			var away := smoothstep(.225,1.013,t)
			scene.position = BASE+Vector3(0,.077*sin(PI*away),-.602*away)
			shadow.position.z = scene.position.z
			for h in 2: _ear(h,t)
	var surge := smoothstep(.427,.676,t)*(1.-smoothstep(.816,1.358,t))
	var douse := smoothstep(.456,1.215,t) if branch in [SUPPLIES,DEPART,PASS_BY] else 0.
	var heat := 2.12 if branch==MAGE else (1.24 if branch==INVITE else .51)
	var active := branch not in [-1,DEPART,PASS_BY,SUPPLIES]
	fire.root.scale.y = .621+surge*(.307 if branch==MAGE else .119)
	fire.advance(age,t if active else -1.,fill,surge*heat if active else 0.,douse)
	fire.flare.light_energy *= (1.-.83*douse)
	peak = maxf(peak,fire.fire)
	sound.advance(age,t if active else -1.,fire.fire)
	if not active and t>=.261: sound.cue("hide","creak",-18.,.827)
	if not imprint.is_empty():
		var rise := smoothstep(1.105,1.604,t)
		seal.visible = rise>0. and fill>.296
		seal.position = Vector3(0,.303+.59*rise,.799)
		seal.rotation = Vector3(1.177*rise,.478*sin(PI*rise),0)
		seal.scale = Vector3.ONE*maxf(.001,rise*smoothstep(.29,.752,fill))
		if rise>.8: sound.cue("seal","metal",-19.,1.53)
	for coin in coins:
		coin.scale = Vector3.ONE*maxf(.001,smoothstep(.2,.66,fill))
