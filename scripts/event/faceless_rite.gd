extends RefCounted
## A single black leaf. No inventory or random reads during the deal.
## Only confirm() receives the committed Travel action and the awarded art.
const GRASP := preload("res://scripts/event/ritual_grasp.gd")
const ASH := preload("res://scripts/event/well_ash.gd")
const CRAFT := preload("res://scripts/event/relic_craft.gd")
const MASK := preload("res://scripts/event/faceless_cast.gd")
const LEAF := preload("res://shaders/faceless_leaf.gdshader")
const FIRE := preload("res://shaders/faceless_fire.gdshader")
const BASE := Vector3(0,1.138,-1.282)
const VALUE := {"reveal_gold":12, "burn_gold":4, "witnessless":10, "bribe":-6, "bribe_scar":-3}
var host: Node3D
var hands: GRASP
var body: Node3D
var card: Node3D
var tray: Node3D
var ash: ASH
var shadow: MeshInstance3D
var mask: MeshInstance3D
var fire: MeshInstance3D
var light := OmniLight3D.new()
var spark := MultiMeshInstance3D.new()
var mats: Array[ShaderMaterial] = []
var tongues := ShaderMaterial.new()
var knobs: Array[Node3D] = []
var coins: Array[Node3D] = []
var bronze := _finish("98643a",0.72,0.22)
var wire := _finish("e3b469",0.78,0.32)
var oxblood := _finish("611b28",0.07,0.25)
var onyx := _finish("231b20",0.37,0.22)
var enamel := _finish("bb261c",0.29,0.65)
var action := ""
var reward := ""
var payment := 0
var counted := 0
var burning := false
var debt := false
var leaving := false
var exhausted := false
var played := {}
var samples := Vector2i.ZERO
var grip_error := Vector2.ZERO
var contact := 0.
var peak := 0.
var turn := 0.
var fire_seen := false
var image_seen := false
var erased := false

func _finish(hex: String, alloy: float, glow: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(hex)
	m.metallic = alloy
	m.emission_enabled = true
	m.emission = m.albedo_color
	m.emission_energy_multiplier = glow
	CRAFT.finish(m,1.9,0.65,0.96)
	return m

func _init(parent: Node3D, grip: GRASP, assembly: Node3D, sheet: Node3D, base: Node3D) -> void:
	host = parent
	hands = grip
	body = assembly
	card = sheet
	tray = base
	body.position = BASE
	host.add_child(body)
	body.add_child(tray)
	body.add_child(card)
	shadow = CRAFT.pool(host,BASE,Vector2(4.03,3.41))
	_plinth()
	for i in 12:
		var coin: Node3D = host._coin()
		coin.reparent(body,false)
		coin.hide()
		coins.append(coin)
	ash = ASH.new(host,body)
	for i in 2:
		var material := ShaderMaterial.new()
		material.shader = LEAF
		material.set_shader_parameter("portrait",i==1)
		mats.append(material)
	host._piece(card,CRAFT.block(Vector3(1.246,1.752,0.051),0.018),mats[0],Vector3.ZERO)
	mask = host._piece(card,MASK.mesh(),mats[1],Vector3.ZERO)
	mask.hide()
	var sheet_fire := QuadMesh.new()
	sheet_fire.size = Vector2(1.54,2.83)
	tongues.shader = FIRE
	fire = host._piece(card,sheet_fire,tongues,Vector3(0,0.388,0.184))
	fire.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	fire.hide()
	_cinders()
	light.omni_range = 2.45
	light.light_energy = 0
	body.add_child(light)

func _plinth() -> void:
	# Velvet folio with brass fore-edge, garnet clasp and two hinged pulls.
	host._cut(tray,Vector3.UP*0.066,Vector3(1.783,0.12,2.104),onyx)
	host._cut(tray,Vector3.UP*0.122,Vector3(1.811,0.038,2.128),bronze)
	host._cut(tray,Vector3.UP*0.177,Vector3(1.742,0.083,2.063),oxblood)
	for side: float in [-1.,1.]:
		host._cut(tray,Vector3(side*0.813,0.222,0),Vector3(0.022,0.011,1.97),wire)
		host._cut(tray,Vector3(0,0.222,side*0.982),Vector3(1.619,0.011,0.022),wire)
		for corner: float in [-1.,1.]:
			var p := Vector3(side*0.746,0.227,corner*0.917)
			host._cut(tray,p,Vector3(0.156,0.028,0.155),bronze).rotation.y = PI/4
			host._rim(tray,0.061,0.013,wire,p+Vector3.UP*0.019)
			host._stone(tray,p+Vector3.UP*0.031,0.039,enamel)
		for k in 7:
			var p := Vector3(side*0.738,0.224,(k-3)*0.206)
			host._cut(tray,p,Vector3(0.082,0.014,0.082),bronze).rotation.y = PI/4
			host._disc(tray,0.016,0.009,wire,p+Vector3.UP*0.008,8)
		var handle := Vector3(side*0.987,0.159,0.)
		host._rim(tray,0.183,0.026,bronze,handle)
		for end: float in [-1.,1.]:
			host._bar(tray,Vector3(side*0.861,0.122,end*0.138),handle+Vector3(0,0,end*0.17),0.032,wire)
		var ball: Node3D = host._stone(tray,handle+Vector3(side*0.169,0.012,0.),0.077,wire)
		knobs.append(ball)
		# Groove for the lower edge when the Keeper stands the card upright.
		host._cut(tray,Vector3(side*0.452,0.254,0.746),Vector3(0.187,0.087,0.062),bronze)
	for j in 13:
		host._cut(tray,Vector3((j-6)*0.131,0.097,1.059),Vector3(0.049,0.052,0.014),wire).rotation.z = PI/4
	host._disc(tray,0.139,0.036,bronze,Vector3(0,0.118,1.071),12).rotation.x = PI/2
	host._rim(tray,0.099,0.016,wire,Vector3(0,0.118,1.094)).rotation.x = PI/2
	host._stone(tray,Vector3(0,0.118,1.104),0.072,enamel).scale.z = 0.59

func _cinders() -> void:
	var flakes := MultiMesh.new()
	flakes.transform_format = MultiMesh.TRANSFORM_3D
	flakes.use_colors = true
	var chip := BoxMesh.new()
	chip.size = Vector3(0.024,0.046,0.012)
	var color := StandardMaterial3D.new()
	color.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	color.vertex_color_use_as_albedo = true
	chip.material = color
	flakes.mesh = chip
	flakes.instance_count = 92
	spark.multimesh = flakes
	spark.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	body.add_child(spark)
	spark.hide()

func confirm(result: String, item: String, art: Texture2D) -> void:
	if not action.is_empty(): return
	action = result
	reward = item
	leaving = result=="leave"
	burning = result.begins_with("burn_")
	debt = result=="burn_debt"
	exhausted = result.ends_with("_empty")
	payment = 7 if exhausted else int(VALUE.get(result,0))
	tongues.set_shader_parameter("debt",debt)
	for material in mats:
		material.set_shader_parameter("debt",debt)
		material.set_shader_parameter("spent",1.0 if burning else 0.0)
		material.set_shader_parameter("missing",result=="witnessless")
		material.set_shader_parameter("empty",exhausted)
		material.set_shader_parameter("scars",result.begins_with("scarred") or result=="bribe_scar")
		material.set_shader_parameter("signatures",result.begins_with("riskbound"))
		if art!=null:
			material.set_shader_parameter("prize",true)
			material.set_shader_parameter("upgrade",not result.ends_with("_relic"))
			material.set_shader_parameter("prize_art",art)

func _cue(key: String, clip: String, db: float, pitch: float) -> void:
	if played.has(key): return
	played[key] = true
	var player := host.get_node_or_null("/root/SoundDirector")
	if player!=null: player.play_scene_cue(host,clip,db,pitch)

func _pose(t: float) -> void:
	var up := smoothstep(0.234,0.697,t)
	var arc := 0. if leaving else sin(PI*up)
	turn = smoothstep(0.402,0.897,t) if not leaving else 0.
	var rest := smoothstep(0.734,1.024,t)
	var withdraw := smoothstep(0.263,0.914,t) if leaving else 0.
	body.position = BASE+Vector3(0,0,-0.517*withdraw)
	shadow.position.z = body.position.z
	if leaving: up = 0.
	card.position = Vector3(0,0.318+0.912*up-0.167*rest*turn+0.048*arc,0.418*up)
	card.rotation = Vector3(PI/2.-1.882*turn,0.076*sin(turn*PI),-0.098*sin(turn*PI))
	if t>=0.232: _cue("touch","paper",-17.,0.84)
	if t>=0.431: _cue("turn","creak" if leaving else "paper",-19.,0.73 if leaving else 1.15)
	if not leaving and t>=0.965: _cue("seat","metal",-21.,1.29)
	for h in 2:
		var side := 2.*h-1.
		var weight := smoothstep(0.041*h,0.179+0.041*h,t)*(1.-smoothstep(1.016+0.033*h,1.307+0.035*h,t))
		if weight<=0.: continue
		# Slip over the gilt edge as the back turns away. On refusal the
		# fingers move the folio by the side pulls and never flip the leaf.
		var rim := Vector3(0.612*side,0.014+0.087*turn,lerpf(-0.025,0.025,turn))
		var target := knobs[h].to_global(Vector3.UP*0.077) if leaving else card.to_global(rim)
		var aim := target+Vector3.UP*0.197*sin(PI*weight)
		hands.reach(h,weight,aim,0.377+0.303*turn,0.87+0.129*turn,0.283)
		if weight>0.999:
			var gap := hands.pad(h).distance_to(target)
			samples[h] += 1
			grip_error[h] = maxf(grip_error[h],gap)
			contact = maxf(contact,1.-smoothstep(0.019,0.081,gap))

func _gold(t: float) -> void:
	var paying := payment<0
	var start := 0.063 if paying else (1.378 if burning else 1.125)
	for i in absi(payment):
		var coin := coins[i]
		var v := clampf((t-start-i*0.038)/(0.419 if paying else 0.489),0.,1.)
		coin.visible = v>0. and (not paying or v<1.)
		if not coin.visible and v==0.: continue
		var side := 2.*(i%2)-1.
		var land := Vector3(side*(1.268+0.31*(i%3)),0.036+0.048*floorf(i/6.),0.591+0.188*(i%3))
		if paying:
			coin.position = Vector3(side*(1.09+0.204*(i%3)),0.263,1.524).lerp(Vector3(side*0.26,0.251,0.02),v)
			coin.position.y += 0.117*sin(PI*v)
		else:
			coin.position = Vector3(0,0.924,0.733).lerp(land,v)+Vector3.UP*(0.449*sin(PI*v))
		coin.rotation = Vector3(v*TAU,2.41*i,sin(PI*v)*0.46)
		if v>=1.:
			counted = i+1
			_cue("money","coins",-15.,0.824 if paying else 1.136)

func _embers(t: float, burn: float) -> void:
	fire.visible = burning and burn>0. and burn<1.
	spark.visible = burning and t>0.935 and t<2.245
	if fire.visible:
		fire_seen = true
		tongues.set_shader_parameter("progress",burn)
		tongues.set_shader_parameter("tick",t)
	if not spark.visible: return
	for i in spark.multimesh.instance_count:
		var f := fposmod(i*0.618,1.)
		var u := clampf((t-0.967-f*0.704)/0.543,0.,1.)
		var p := Vector3(0.551*sin(2.4*i),0.834-1.655*f,0.161)
		p = card.transform*p+Vector3(0.387*sin(4.31*i)*u,u*(1.22+0.412*sin(i))-0.357*u*u,0.197*u)
		var b := Basis.from_euler(Vector3(8.*u,4.*u+i,11.*u+i)).scaled(Vector3.ONE*maxf(0.001,sin(PI*u)))
		spark.multimesh.set_instance_transform(i,Transform3D(b,p))
		spark.multimesh.set_instance_color(i,(Color("ba8bf3") if debt else Color("ffbe5d")).lerp(Color("382935"),u))

func advance(age: float, t: float) -> void:
	var fill := smoothstep(0.,0.574,age)*(1.-smoothstep(2.297,3.039,t))
	body.visible = fill>0.
	shadow.visible = body.visible
	shadow.transparency = 1.-fill
	ash.draw(body,fill,t>2.297)
	_pose(t)
	_gold(t)
	var burn := smoothstep(0.881,1.895,t) if burning else 0.
	_embers(t,burn)
	var active := not leaving and not action.is_empty()
	var awake := smoothstep(0.439,0.726,t) if active else 0.
	var dissolve := 1.684 if action=="reveal_gold" else (0.963 if burning else 1.004)
	var morph := smoothstep(dissolve,dissolve+0.423,t)
	var rise := smoothstep(0.431,0.792,t)*awake
	var depth := rise*(1.-morph)
	var eyes := smoothstep(0.686,0.84,t)*(1.-smoothstep(dissolve-0.085,dissolve+0.204,t))
	var gaze := 0.022*sin(t*5.31)+0.018*cos(t*13.2)
	peak = maxf(peak,depth)
	card.visible = burn<1.
	mask.visible = depth>0.001
	if active and morph==1.: erased = true
	if not reward.is_empty() and morph>0.98: image_seen = true
	for mat in mats:
		mat.set_shader_parameter("fill",fill)
		mat.set_shader_parameter("awake",awake)
		mat.set_shader_parameter("relief",depth)
		mat.set_shader_parameter("blink",eyes)
		mat.set_shader_parameter("gaze",gaze)
		mat.set_shader_parameter("change",morph)
		mat.set_shader_parameter("charred",burn)
		mat.set_shader_parameter("tick",maxf(0.,t))
	var halo := smoothstep(0.458,0.807,t)*(1.-smoothstep(1.503,2.142,t)) if active else 0.
	light.position = Vector3(0.371*sin(t*4.1),card.position.y+0.28,1.097)
	light.light_color = Color("a46aff") if debt else (Color("ff581b") if burning else Color("ffb55b"))
	light.light_energy = fill*(0.106+halo*(1.156+0.134*sin(age*18.74)))
	enamel.emission_energy_multiplier = 0.34+0.112*sin(age*3.)+halo*0.94
	if active and t>=0.707: _cue("gaze","warden-bell",-23.,0.574 if debt else 0.947)
	if burning and t>=0.972: _cue("ash","paper",-14.,0.49)
	if debt and t>=1.37: _cue("free","metal",-18.,0.573)
