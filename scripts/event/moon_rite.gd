extends RefCounted
## Moon Seal. All poses are in the existing hall, sampled on the Tarot clock.
## The decision, the promise remembered by the crypt and all costs belong to ActChoice.
const GRASP := preload("res://scripts/event/ritual_grasp.gd")
const CRAFT := preload("res://scripts/event/relic_craft.gd")
const ASH := preload("res://scripts/event/well_ash.gd")
const DIE := preload("res://shaders/moon_dial.gdshader")
# Leave room behind the hinged upper arc for the fitted cowl and beard.
# This is a constant object scale, independent of input or zoom.
const BASE := Vector3(0,1.138,-0.791)
const SIZE := 0.823
const STUD := [Vector3(-0.981,0.163,0),Vector3(0.698,0.206,0)]
enum Act { KEEP, SELL, BURN, LEAVE }

var host: Node3D
var hands: GRASP
var body: Node3D
var frame: Node3D
var lift: Node3D
var stems: Array[Node3D] = []
var shadow: MeshInstance3D
var ash: ASH
var outer := Node3D.new()
var inner := Node3D.new()
var token := Node3D.new()
var dies: Array[ShaderMaterial] = []
var coins: Array[Node3D] = []
var debris := MultiMeshInstance3D.new()
var light := OmniLight3D.new()
var brass: StandardMaterial3D
var iron: StandardMaterial3D
var silver: StandardMaterial3D
var enamel: StandardMaterial3D
var inlay: StandardMaterial3D
var branch := -1
var played := {}
var samples := Vector2i.ZERO
var grip_error := Vector2.ZERO
var transfer_error := 0.0
var max_adjustment := 0.0
var transfer_samples := 0
var contact := 0.0
var seated := false
var paid := 0
var broken := false
var peak := 0.0

func _finish(hex: String, metal: float, grain: float, glow: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(hex)
	m.metallic = metal
	m.emission_enabled = true
	m.emission = m.albedo_color
	m.emission_energy_multiplier = glow
	CRAFT.finish(m,1.77,grain,0.88)
	return m

func _init(parent: Node3D, grip: GRASP, assembly: Node3D, mechanism: Node3D, carriage: Node3D) -> void:
	host = parent
	hands = grip
	body = assembly
	frame = mechanism
	lift = carriage
	host.add_child(body)
	body.position = BASE
	body.scale = Vector3.ONE*SIZE
	body.add_child(lift)
	lift.add_child(frame)
	frame.add_child(outer)
	frame.add_child(inner)
	body.add_child(token)
	shadow = CRAFT.pool(host,BASE,Vector2(5.92,2.68)*SIZE)
	brass = _finish("c6904d",0.74,0.57,0.21)
	iron = _finish("46575a",0.63,0.74,0.13)
	silver = _finish("bdc9cb",0.83,0.36,0.19)
	enamel = _finish("152535",0.33,0.27,0.18)
	inlay = _finish("80cfee",0.31,0.12,0.43)
	_bowl()
	_dial()
	for i in 6:
		var coin: Node3D = host._coin()
		coin.reparent(body,false)
		coin.hide()
		coins.append(coin)
	ash = ASH.new(host,body)
	_cinders()
	light.omni_range = 2.64
	light.light_energy = 0.0
	body.add_child(light)

func _bowl() -> void:
	# Hammered foot, flared basin and two telescoping trunnions.
	var basin := Node3D.new()
	body.add_child(basin)
	basin.scale.z = 0.621
	var wall := PackedVector2Array([Vector2(0.01,0.01),Vector2(0.947,0.01),Vector2(1.078,0.054),Vector2(1.161,0.139),Vector2(1.279,0.186),Vector2(1.305,0.229),Vector2(1.253,0.254),Vector2(1.144,0.178),Vector2(0.967,0.082),Vector2(0.001,0.077)])
	host._piece(basin,CRAFT.turn(wall,24,0.009),iron,Vector3.ZERO)
	host._rim(basin,1.283,0.027,brass,Vector3.UP*0.236)
	host._rim(basin,1.098,0.019,brass,Vector3.UP*0.068)
	host._disc(basin,1.025,0.013,enamel,Vector3.UP*0.09,48)
	for j in 27:
		var a := TAU*j/27.
		var tooth: Node3D = host._cut(basin,Vector3(1.186*sin(a),0.129,1.186*cos(a)),Vector3(0.041,0.147,0.038),brass)
		tooth.rotation = Vector3(0.71,a,0.0)
	for side: float in [-1.,1.]:
		var x := side*1.323
		host._disc(body,0.265,0.075,iron,Vector3(x,0.041,0),10)
		host._rim(body,0.229,0.024,brass,Vector3(x,0.08,0))
		var sleeve := PackedVector2Array([Vector2(0.201,0.068),Vector2(0.174,0.142),Vector2(0.128,0.244),Vector2(0.149,0.315),Vector2(0.099,0.318)])
		host._piece(body,CRAFT.turn(sleeve,10,0.049),brass,Vector3.RIGHT*x)
		host._disc(body,0.097,0.274,iron,Vector3(x,0.275,0),12)
		host._rim(body,0.111,0.023,silver,Vector3(x,0.385,0))
		stems.append(host._disc(body,0.069,1.,brass,Vector3(x,0,0),12))
		host._disc(lift,0.091,0.453,iron,Vector3(side*1.29,0,0),16).rotation.z = PI/2
		host._disc(lift,0.167,0.161,brass,Vector3(x,0,0),12).rotation.z = PI/2
		host._rim(lift,0.125,0.021,silver,Vector3(x,0,0.083)).rotation.x = PI/2
		var rivet: Node3D = host._bead(lift,0.089,enamel)
		rivet.position = Vector3(x,0,0.113)
		var gem: Node3D = host._bead(lift,0.047,inlay)
		gem.position = Vector3(x,0,0.169)

func _die(radius: float) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = DIE
	mat.set_shader_parameter("origin",BASE)
	mat.set_shader_parameter("radius",radius)
	mat.set_shader_parameter("band",dies.size())
	dies.append(mat)
	return mat

func _dial() -> void:
	# Two pierced concentric rings. The first turns by its left crown,
	# the inner by its right. They run on the same hinged back plate.
	for j in 2:
		var ring := outer if j==0 else inner
		var r := 1.113 if j==0 else 0.819
		var hole := 0.857 if j==0 else 0.571
		var y := j*0.043
		var profile := PackedVector2Array([Vector2(hole,-0.047),Vector2(r,-0.047),Vector2(r,0.025),Vector2(r-0.014,0.048),Vector2(hole+0.013,0.048),Vector2(hole,0.031),Vector2(hole,-0.047)])
		host._piece(ring,CRAFT.turn(profile),_die(r),Vector3.UP*y)
		host._rim(ring,r,0.018,brass,Vector3.UP*(y+0.039))
		host._rim(ring,hole,0.013,silver,Vector3.UP*(y+0.035))
		var stud: Vector3 = STUD[j]
		host._disc(ring,0.092,0.072,brass,stud-Vector3.UP*0.077,10)
		host._rim(ring,0.074,0.014,silver,stud-Vector3.UP*0.044)
		var cabochon: Node3D = host._bead(ring,0.064,inlay)
		cabochon.position = stud-Vector3.UP*0.043
		cabochon.scale.y = 0.67
	for i in 8:
		var a := i*PI/4
		host._cut(frame,Vector3(0.778*sin(a),-0.062,0.778*cos(a)),Vector3(0.069,0.039,0.654),iron).rotation.y = a
	host._disc(frame,0.541,0.088,enamel,Vector3.UP*0.036,48)
	host._rim(frame,0.518,0.025,brass,Vector3.UP*0.098)
	for j in 13:
		var a := j*TAU/13.
		var stud: Node3D = host._bead(frame,0.026,brass)
		stud.position = Vector3(sin(a)*0.412,0.085,cos(a)*0.412)
	host._rim(frame,0.316,0.013,iron,Vector3.UP*0.086)
	host._disc(token,0.477,0.089,_die(0.477),Vector3.ZERO,64)

func _cinders() -> void:
	var quad := BoxMesh.new()
	quad.size = Vector3(0.028,0.043,0.016)
	var soot := StandardMaterial3D.new()
	soot.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	soot.vertex_color_use_as_albedo = true
	quad.material = soot
	var batch := MultiMesh.new()
	batch.transform_format = MultiMesh.TRANSFORM_3D
	batch.use_colors = true
	batch.mesh = quad
	batch.instance_count = 84
	debris.multimesh = batch
	debris.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	debris.visible = false
	body.add_child(debris)

func _burn(t: float) -> void:
	debris.visible = t>0.612 and t<1.971
	if not debris.visible: return
	for i in 84:
		var f := (i+0.5)/84.0
		var u := clampf((t-0.612-f*0.51)/(0.597+0.232*cos(i*3.5)),0,1)
		var z := 0.459-0.918*f
		var start := Vector3(sqrt(0.221-z*z)*sin(i*2.4),0.052,z)
		var p := token.transform*start+Vector3(sin(i*3.7)*u*0.61,u*(1.19+sin(i)*0.43)-0.63*u*u,0.27*u)
		var basis := Basis.from_euler(Vector3(5.*u+i,14.*u,i*2.7)).scaled(Vector3.ONE*maxf(0.001,sin(u*PI)))
		debris.multimesh.set_instance_transform(i,Transform3D(basis,p))
		debris.multimesh.set_instance_color(i,Color("ffcc64").lerp(Color("4b2920"),u) if i%3 else Color("c6b19a"))

func _cue(key: String, clip: String, db: float, pitch: float) -> void:
	if played.has(key): return
	played[key] = true
	var director := host.get_node_or_null("/root/SoundDirector")
	if director!=null: director.play_scene_cue(host,clip,db,pitch)

func _hands(t: float, stroke: float) -> void:
	for h in 2:
		var ring := outer if h==0 else inner
		var knob := ring.to_global(STUD[h])
		var takes := (branch==Act.KEEP and h==1) or (branch==Act.SELL and h==0)
		var start := 0.05*h
		var reach := smoothstep(start,0.218+start,t)
		var release := 1.059 if takes else (0.939 if branch==Act.LEAVE else 0.62)
		var withdraw := .293 if release<.9 else .207
		var weight := reach*(1.-smoothstep(release,release+withdraw,t))
		if weight<=0.0: continue
		var change := smoothstep(0.575,0.746,t) if takes else 0.0
		var rim := Vector3(0.369*(2*h-1),0.045,-0.164)
		var lip := token.to_global(rim)
		var goal := knob.lerp(lip,change)+Vector3.UP*(0.173*sin(change*PI)+0.164*sin(PI*weight))
		hands.reach(h,weight,goal,0.31+0.21*stroke+0.22*change,0.79+0.18*change,0.31)
		if weight>0.999 and change==0.0:
			var gap := hands.pad(h).distance_to(knob)
			_sample_knob(h,gap)
		if takes and t>=0.746 and t<=1.059:
			# A sold seal remains in the hand until occluded. Follow the solved
			# index, including the arm's reach limit, without stretching bones.
			if branch==Act.SELL:
				var correction := hands.pad(h)-lip
				max_adjustment = maxf(max_adjustment,correction.length())
				token.global_position += correction
			transfer_error = maxf(transfer_error,hands.pad(h).distance_to(token.to_global(rim)))
			transfer_samples += 1

func _sample_knob(h: int, gap: float) -> void:
	samples[h] += 1
	grip_error[h] = maxf(grip_error[h],gap)
	contact = maxf(contact,1.0-smoothstep(0.019,0.081,gap))

func _resolve(t: float, socket: Transform3D) -> void:
	token.transform = socket
	if branch==Act.KEEP or branch==Act.SELL:
		var sell := branch==Act.SELL
		var u := smoothstep(0.746,1.059,t)
		var end := Vector3(-2.026,0.533,-0.683) if sell else Vector3(2.083,0.071,-0.142)
		var p := socket.origin.lerp(end,u)+Vector3(0,0.49,0.234 if sell else 0.411)*sin(PI*u)
		token.transform = Transform3D(socket.basis.slerp(Basis(Vector3.RIGHT,2.78 if sell else 0.04),u),p)
		token.visible = not sell or u<1.0
		for i in (6 if sell else 2):
			var v := clampf((t-0.877-i*0.047)/0.391,0,1)
			var coin := coins[i]
			coin.visible = v>0
			if not coin.visible: continue
			var land := Vector3((-1.0 if not sell else 1.0)*(1.68+0.147*(i%3)),0.035+0.051*(i/3),0.154-0.258*(i%3))
			coin.position = (socket.origin+Vector3.BACK*0.21).lerp(land,v)+Vector3.UP*0.954*v*(1.-v)
			coin.rotation = Vector3(v*TAU,2.399*i,sin(v*PI)*0.52)
			if v>=1.: paid = i+1
		if t>=1.199: _cue("gold","coins",-16.,1.19 if sell else 0.87)
	elif branch==Act.BURN:
		var fire := smoothstep(0.61,1.14,t)
		dies[2].set_shader_parameter("scorch",fire)
		token.visible = fire<1.
		_burn(t)
		if t>=0.61: _cue("ignite","paper",-14.,0.46)
		if t>=1.14: broken = true
	elif branch==Act.LEAVE and t>=0.939:
		seated = true
		_cue("seat","stone-step",-17.,0.72)

func advance(age: float, t: float, selected: int) -> void:
	if selected>=0 and branch==-1: branch = selected
	var fill := smoothstep(0.035,0.651,age)*(1.-smoothstep(2.354,3.048,t))
	body.visible = fill>0
	shadow.visible = body.visible
	shadow.transparency = 1.-fill
	ash.draw(body,fill,t>2.354)
	var stroke := smoothstep(0.269,0.562,t)
	var reverse := smoothstep(0.576,0.939,t) if branch==Act.LEAVE else 0.
	var drive := stroke-reverse
	var up := smoothstep(0.17,0.56,t)-smoothstep(1.515,2.185,t)
	if branch==Act.LEAVE: up -= reverse-smoothstep(1.515,2.185,t)
	var weight := smoothstep(0.27,0.76,age)
	lift.position.y = 0.774+0.409*up-0.369*reverse
	for stem in stems:
		stem.position.y = (0.343+lift.position.y)*0.5
		stem.scale.y = lift.position.y-0.343
	frame.rotation.x = 0.346+0.701*up-0.34*reverse
	outer.rotation.y = 0.225-0.734*drive
	inner.rotation.y = -0.27+0.961*drive
	var socket := frame.transform
	socket.origin = lift.position+socket.basis.y*0.145
	_resolve(t,socket)
	_hands(t,drive)
	var warm := smoothstep(0.479,0.73,t)*(1.-smoothstep(1.05,1.58,t)) if branch==Act.BURN else 0.0
	var shine := weight*(0.23+0.067*sin(age*3.12)+0.72*drive)*(1.-reverse)*(1.-smoothstep(1.38,2.173,t))
	if t>=0.562: peak = maxf(peak,shine)
	inlay.emission_energy_multiplier = 0.32+1.41*shine
	light.position = lift.position+Vector3(0,0.171,0.572)
	light.light_color = Color("84ccff").lerp(Color("ff6f21"),warm)
	light.light_energy = fill*(0.073+shine*1.83)
	for mat in dies:
		mat.set_shader_parameter("reveal",fill)
		mat.set_shader_parameter("awake",shine)
		mat.set_shader_parameter("warmth",warm)
	if t>=0.229: _cue("ratchet","creak",-22.,1.29)
	if t>=0.533: _cue("lock","metal",-20.,1.15)
	if t>=0.587 and branch!=Act.LEAVE: _cue("ring","warden-bell",-24.,1.46)
