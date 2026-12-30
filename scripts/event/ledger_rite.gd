extends RefCounted
## A physical receipt. Read only the committed deltas, never the random stream.
const GRASP := preload("res://scripts/event/ritual_grasp.gd")
const CRAFT := preload("res://scripts/event/relic_craft.gd")
const BINDING := preload("res://scripts/event/ledger_binding.gd")
const ASH := preload("res://scripts/event/well_ash.gd")
const ORIGIN := Vector3(0,1.146,-0.396)
var host: Node3D
var hands: GRASP
var body: Node3D
var kit: BINDING
var shadow: MeshInstance3D
var ash: ASH
var light := OmniLight3D.new()
var coins: Array[Node3D] = []
var slot := -1
var entry := ""
var payment := 0
var blood := 0.
var counted := 0
var has_art := false
var played := {}
var samples := Vector2i.ZERO
var grip_error := Vector2.ZERO
var trace_error := 0.
var trace_samples := 0
var contact := 0.
var signed_to := 0.
var closed := 0.
var seen := false

func _init(parent: Node3D, grip: GRASP, assembly: Node3D, book: Node3D, quill: Node3D) -> void:
	host = parent
	hands = grip
	body = assembly
	body.position = ORIGIN
	host.add_child(body)
	shadow = CRAFT.pool(host,ORIGIN+Vector3(0,0,-0.855),Vector2(4.526,3.302))
	kit = BINDING.new(host,body,book,quill)
	ash = ASH.new(host,body)
	light.omni_range = 2.25
	light.light_energy = 0.
	body.add_child(light)

func confirm(choice: int, delta: int, loss: float, item: String, art: Texture2D, skill: bool) -> void:
	if slot!=-1: return
	slot = choice
	entry = item
	has_art = art!=null
	payment = delta
	blood = loss
	for i in range(0,absi(payment),5):
		var coin: Node3D = host._coin()
		coin.reparent(body,false)
		coin.hide()
		coins.append(coin)
	if slot!=3:
		kit.write(slot==2)
		kit.writing.set_shader_parameter("choice",slot)
	for page in kit.paper:
		page.set_shader_parameter("choice",slot)
		page.set_shader_parameter("prize",has_art)
		page.set_shader_parameter("skill",skill)
		if has_art: page.set_shader_parameter("portrait",art)

func _cue(key: String, sound: String, level: float, pitch: float) -> void:
	if played.has(key): return
	played[key] = true
	var director := host.get_node_or_null("/root/SoundDirector")
	if director!=null: director.play_scene_cue(host,sound,level,pitch)

func _reach(h: int, weight: float, target: Vector3, squeeze: float, roll: float) -> void:
	if weight<=0.: return
	# Ease off the nib once it is seated. The pen is clear of the page
	# on the return, so it does not need a second full-height lift.
	var lift := .106 if h==1 and slot!=3 and signed_to>=1.0 else .227
	var arc := Vector3.UP*(lift*sin(PI*weight))
	hands.reach(h,weight,target+arc,squeeze,0.932+0.061*roll,roll)
	if weight>0.999:
		samples[h] += 1
		var gap := hands.pad(h).distance_to(target)
		grip_error[h] = maxf(grip_error[h],gap)
		contact = maxf(contact,1.-smoothstep(0.019,0.081,gap))

func _write(t: float) -> void:
	# Ink travels along the same spline as the nib. A deliberate crossing-out
	# uses one fast stroke, without the little pauses at the signature loops.
	var strike := slot==2
	var take := smoothstep(0.198,0.436,t)
	var release := smoothstep(0.953,1.157,t)
	signed_to = smoothstep(0.439,0.828 if strike else 0.944,t)
	var p := BINDING.line_at(signed_to,strike)
	var nib := kit.book.transform*p
	var v := take-release
	kit.quill.position = BINDING.INK.lerp(nib,v)+Vector3.UP*0.354*sin(PI*v)
	kit.quill.rotation = Vector3(-0.08*v,0.158*sin(signed_to*PI*4.)*v,0.123*sin(PI*v)+0.082*cos(signed_to*PI*6.)*v)
	if signed_to>0. and signed_to<1.:
		trace_error = maxf(trace_error,kit.quill.position.distance_to(nib))
		trace_samples += 1
	kit.writing.set_shader_parameter("advance",signed_to)
	var support := kit.book.to_global(Vector3(-1.321,0.047,-1.328))
	var weight := smoothstep(0.025,0.239,t)*(1.-smoothstep(1.042,1.273,t))
	_reach(0,weight,support,0.34,0.233)
	var pinch := smoothstep(0.,0.188,t)*(1.-smoothstep(1.158,1.315,t))
	var target := kit.quill.to_global(BINDING.GRIP+Vector3(0.016,0.008,0.023))
	_reach(1,pinch,target,0.68+0.071*sin(13.*t),0.322)
	if t>=0.201: _cue("lift","metal",-23.,1.364)
	if t>=0.44: _cue("nib","paper",-16.,0.612 if strike else 1.174)
	if not strike and t>=0.681: _cue("loop","paper",-20.,0.817)
	if t>=1.153: _cue("well","metal",-21.,1.07)
	if t>=1.233 and slot==1: _cue("debt","warden-bell",-22.,0.572)
	if t>=1.284 and has_art and slot!=2: _cue("found","metal",-20.,1.47)

func _shut(t: float) -> void:
	closed = smoothstep(0.226,0.973,t)
	var thump := sin(PI*smoothstep(0.973,1.088,t))
	kit.left.rotation.z = -PI*closed+0.036*thump
	# Guide the far side only to the balance point. Momentum closes it.
	var outer := kit.left.to_global(Vector3(-1.433,-0.207,-1.858))
	_reach(0,smoothstep(0.,0.177,t)*(1.-smoothstep(0.609,0.801,t)),outer,0.411,0.294)
	var grip := kit.book.to_global(Vector3(1.497,0.017,-1.279))
	var latch := kit.clasp.to_global(Vector3(-0.241,0.074,0))
	_reach(1,smoothstep(0.018,0.212,t)*(1.-smoothstep(1.123,1.299,t)),grip.lerp(latch,smoothstep(0.812,1.081,t)),0.293,0.198)
	if t>=0.251: _cue("hinge","creak",-17.,0.799)
	if t>=0.777: _cue("sheets","paper",-14.,0.761)
	if t>=0.965: _cue("close","creak",-14.,0.571)
	if t>=1.077: _cue("lock","metal",-16.,0.86)

func _gold(t: float,fill: float) -> void:
	var pay := payment<0
	for i in coins.size():
		var coin := coins[i]
		var u := clampf((t-(0.013 if pay else 1.046)-i*0.047)/0.453,0.,1.)
		coin.visible = u>0. and (u<1. or not pay) and fill>0.
		if u<=0.: continue
		var s := 1. if i%2 else -1.
		var target := Vector3(s*(1.39+(i%3)*0.235),0.047+floorf(i/6.)*0.049,-0.034+0.128*(i%3))
		var start := kit.book.transform*Vector3(-0.758,0.136,-1.189)
		if pay: coin.position = Vector3(-1.933,0.111,0.238).lerp(start,u)
		else: coin.position = start.lerp(target,u)
		coin.position += Vector3(0,0.352,0.49)*sin(u*PI)
		coin.rotation = Vector3(u*TAU+kit.book.rotation.x*(u if pay else 1.-u),i*2.97,sin(PI*u)*0.328)
		coin.scale = Vector3.ONE*maxf(0.002,1.-smoothstep(0.84,1.,u) if pay else smoothstep(0.,0.207,u))
		if u>=1.:
			counted = i+1
			_cue("tender","coins",-15.,1.094 if pay else 0.81)

func advance(age: float, t: float) -> void:
	var fill := smoothstep(0.,0.523,age)*(1.-smoothstep(2.367,3.076,t))
	body.visible = fill>0.
	shadow.visible = body.visible
	shadow.transparency = 1.-fill
	var refuse := slot==3
	var raise := smoothstep(0.201,0.47,t)
	var centre := smoothstep(0.443,1.083,t) if refuse else 0.
	kit.book.position.x = -0.754*centre
	# Guide the far brass corner before presenting the closed cover.
	# Keeping the lectern shallow until the balance point clears the wrist.
	var tilt := smoothstep(0.684,1.141,t) if refuse else raise
	kit.book.rotation.x = 0.341+0.404*tilt+0.019*sin(PI*tilt)
	kit.quill.position = BINDING.INK
	kit.clasp.visible = refuse and t>0.968
	kit.clasp.rotation.z = 1.428*(1.-smoothstep(0.961,1.084,t))
	var bend := maxf(smoothstep(0.504,1.113,age),smoothstep(0.,0.187,t))
	kit.turn.visible = bend<1. and fill>0.
	kit.leaf.set_shader_parameter("bend",bend)
	kit.leaf.set_shader_parameter("appear",fill)
	if bend>0.01: _cue("leaf","paper",-18.,0.804)
	if t>=0. and slot>=0:
		if refuse: _shut(t)
		else: _write(t)
	_gold(t,fill)
	var change := smoothstep(0.878,1.34,t) if not refuse else 0.
	var beat := smoothstep(0.398,0.905,t)*(1.-smoothstep(1.326,1.94,t))
	if slot==1: beat *= (0.8+0.2*cos(t*16.))*clampf(blood/25.,0.55,1.)
	if has_art and (change>0.99 if slot!=2 else t>0. and change<0.2): seen = true
	for page in kit.paper:
		page.set_shader_parameter("appear",fill)
		page.set_shader_parameter("response",change)
		page.set_shader_parameter("writing",signed_to)
		page.set_shader_parameter("pulse",beat)
	kit.writing.set_shader_parameter("bright",beat)
	kit.garnet.emission_energy_multiplier = 0.42+0.92*beat
	light.position = kit.book.transform*Vector3(0.449,0.964,-0.924)
	light.light_color = Color("ed2417") if slot==1 else Color("ffc16a")
	light.light_energy = fill*(0.081+beat*(0.1 if refuse else 0.576))
	ash.draw(body,fill,t>2.36)
