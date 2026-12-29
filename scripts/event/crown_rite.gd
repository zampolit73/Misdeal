extends RefCounted
## The Keeper never awards an item. The receipt arrives once from the
## completed choice, then all movement follows the same clock as the Tarot.
const GRASP := preload("res://scripts/event/ritual_grasp.gd")
const CRAFT := preload("res://scripts/event/relic_craft.gd")
const SMITH := preload("res://scripts/event/crown_smith.gd")
const ASH := preload("res://scripts/event/well_ash.gd")
const METAL := preload("res://shaders/crown_metal.gdshader")
const ORIGIN := Vector3(0,1.146,-1.37)
enum { WEAR, SPLIT, MELT, LEAVE }
var host: Node3D
var hands: GRASP
var body: Node3D
var halves: Array[Node3D] = []
var coins: Array[Node3D] = []
var drops: Array[Node3D] = []
var token := Node3D.new()
var metal := ShaderMaterial.new()
var light := OmniLight3D.new()
var ash: ASH
var shadow: MeshInstance3D
var slot := -1
var imprint := ""
var has_art := false
var samples := [0,0]
var grip_error := [0.,0.]
var contact := 0.
var played := {}

func _init(parent: Node3D, grip: GRASP, stage: Node3D, left: Node3D, right: Node3D) -> void:
	host = parent
	hands = grip
	body = stage
	host.add_child(body)
	body.position = ORIGIN
	body.hide()
	shadow = CRAFT.pool(host,ORIGIN,Vector2(4.76,3.75))
	shadow.hide()
	metal.shader = METAL
	halves.assign([left,right])
	for h in 2:
		body.add_child(halves[h])
		host._piece(halves[h],SMITH.new().cast(2.*h-1.),metal,Vector3.ZERO)
	var velvet: StandardMaterial3D = host.oxblood
	velvet.albedo_color = Color("611825")
	velvet.metallic = .035
	velvet.emission_energy_multiplier = .042
	CRAFT.finish(velvet,1.52,.37,1.)
	CRAFT.finish(host.brass,1.87,.53,.87)
	host._disc(body,1.28,.095,host.coal,Vector3.UP*.048,48)
	host._rim(body,1.255,.029,host.brass,Vector3.UP*.062)
	var profile := PackedVector2Array([Vector2(.001,.074),Vector2(1.18,.074),Vector2(1.248,.132),
		Vector2(1.162,.188),Vector2(1.05,.195),Vector2(.84,.195),Vector2(.62,.166),Vector2(.001,.16)])
	host._piece(body,CRAFT.turn(profile,40,.012),velvet,Vector3.ZERO)
	host._rim(body,1.22,.014,host.gilding,Vector3.UP*.147)
	for i in 24:
		var a := i*TAU/24.
		host._stone(body,Vector3(1.185*sin(a),.171,1.185*cos(a)),.021,host.brass)
	for s: int in [-1,1]:
		var ear: Node3D = host._rim(body,.154,.028,host.brass,Vector3(1.302*s,.194,0))
		ear.rotation.z = PI*.5
	light.omni_range = 2.58
	light.light_energy = 0.
	light.position = Vector3(0,.92,.65)
	body.add_child(light)
	ash = ASH.new(host,body)
	body.add_child(token)
	token.hide()

func confirm(index: int, delta_gold: int, skill: String, art: Texture2D) -> void:
	if slot!=-1: return
	slot = index
	for i in floori(maxi(0,delta_gold)/5.):
		var coin: Node3D = host._coin()
		coin.reparent(body,false)
		coin.hide()
		coins.append(coin)
	if slot==SPLIT or slot==MELT:
		for i in 21:
			var bead: Node3D = host._stone(body,Vector3.ZERO,.016+.006*(i%4),host.fire if slot==MELT or i%3==0 else host.gilding)
			bead.hide()
			drops.append(bead)
	if slot!=MELT or skill.is_empty(): return
	imprint = skill
	host._disc(token,.643,.092,host.brass,Vector3.ZERO,12)
	host._disc(token,.57,.104,host.black,Vector3.ZERO,32)
	host._rim(token,.589,.019,host.gilding,Vector3.UP*.055)
	for i in 12:
		var a := TAU*i/12.
		host._stone(token,Vector3(.531*cos(a),.062,.531*sin(a)),.025,host.ruby if i%3==0 else host.brass)
	if art==null: return
	has_art = true
	var enamel := StandardMaterial3D.new()
	var face: Texture2D = host._cell(art)
	enamel.albedo_texture = face
	enamel.albedo_color = Color("c49c78")
	enamel.vertex_color_use_as_albedo = true
	enamel.roughness = .62
	enamel.metallic_specular = .12
	enamel.emission_enabled = true
	enamel.emission_texture = face
	enamel.emission = Color("ffd490")
	enamel.emission_energy_multiplier = .64
	host._rim(token,.471,.018,host.gilding,Vector3.UP*.068)
	host._piece(token,_cameo(),enamel,Vector3.UP*.057)

# Map the actual reward onto a convex round enamel inset. The last ring
# slips below the bezel. Shade the perimeter to keep the drawing legible.
func _cameo() -> ArrayMesh:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for j in 7:
		var r := j/6.
		for k in 48:
			var a := TAU*k/48.
			var p := Vector2(cos(a),sin(a))*r
			var shade := 1.-.67*smoothstep(.63,1.,r)
			tool.set_color(Color(shade,shade,shade))
			tool.set_uv(Vector2(.5,.5)+p*.489)
			tool.set_normal(Vector3(p.x*.278,1.,p.y*.278).normalized())
			tool.add_vertex(Vector3(p.x*.475,.062*(1.-r*r),p.y*.475))
			if j==0: continue
			var i := j*48+k
			var n := j*48+(k+1)%48
			for idx: int in [i-48,i,n]: tool.add_index(idx)
			if j>1:
				for idx: int in [i-48,n,n-48]: tool.add_index(idx)
	return tool.commit()

func _cue(key: String, sound: String, level: float, pitch: float) -> void:
	if played.has(key): return
	played[key] = true
	var director := host.get_node_or_null("/root/SoundDirector")
	if director!=null: director.play_scene_cue(host,sound,level,pitch)

func _handling(t: float) -> void:
	var lift := smoothstep(.225,.579,t)*(1.-smoothstep(.72,1.041,t))
	var take := smoothstep(.232,1.01,t) if slot==LEAVE else 0.
	var tear := smoothstep(.486,.734,t) if slot==SPLIT else 0.
	var bind := smoothstep(.435,.682,t) if slot==WEAR else 0.
	var kick := sin(tear*PI)
	body.position = ORIGIN+Vector3(0,.067*sin(take*PI),-.586*take)
	shadow.position.z = body.position.z
	for h in 2:
		var side := h*2.-1.
		var half := halves[h]
		var rise := lift*(.499 if slot==WEAR else .371) if slot!=LEAVE else 0.
		var gap := .06*(1.-bind)+.464*tear+.057*kick
		half.position = Vector3(side*gap,.192+rise,.129*rise)
		half.rotation = Vector3(-.201*rise,-side*.295*tear,-side*(.061*kick+.049*rise))
		var target := half.to_global(Vector3(side*1.157,.447,0))
		if slot==LEAVE: target = body.to_global(Vector3(side*1.302,.369,0))
		var weight := smoothstep(.024*h,.187+.028*h,t)*(1.-smoothstep(1.047,1.284,t))
		hands.reach(h,weight,target+Vector3.UP*(.195*sin(weight*PI)),.36+.105*weight,.943,.201)
		if weight>.999:
			var error := hands.pad(h).distance_to(target)
			samples[h] += 1
			grip_error[h] = maxf(grip_error[h],error)
			contact = maxf(contact,1.-smoothstep(.019,.081,error))
	if t>=.215: _cue("seat","creak" if slot==LEAVE else "metal",-21.,.74)
	if slot==SPLIT and t>=.503: _cue("crack","metal",-13.,1.426)
	if slot==WEAR and t>=.648: _cue("vow","warden-bell",-16.,.725)
	if t>=1.024: _cue("set","creak" if slot==LEAVE else "metal",-20.,.604)

func _foundry(t: float, fill: float) -> void:
	var melt := slot==MELT
	for i in drops.size():
		var a := i*2.39996
		var u := (t-(1.024 if melt else .491)-i*(.018 if melt else .004))/.547
		var bead := drops[i]
		bead.visible = u>0. and u<1.
		if not bead.visible: continue
		var p := Vector3(sin(a),0,cos(a))
		if melt:
			bead.position = p*(.969-.78*u*u)+Vector3.UP*(.215+(.952-.029*i)*(1.-u*u))
			bead.scale = Vector3(1.,1.+u*3.,1.)*(1.-pow(u,6.))
		else:
			bead.position = Vector3(1.42*u*p.x,.221+(1.-u)*(.694+u*(1.87+.11*(i%5))),.991+u*.53*p.z)
			bead.scale = Vector3(.7,1.67,.68)*(1.-u*u)
			bead.rotation.z = a+u*8.
	if melt:
		var v := smoothstep(1.41,1.906,t)
		token.visible = v>0. and has_art
		token.scale = Vector3.ONE*maxf(.001,v*smoothstep(.31,.73,fill))
		token.position = Vector3(0,.24+.608*v,.121)
		token.rotation = Vector3(1.163*v,.469*sin(PI*v),0)
		if t>=.963: _cue("heat","creak",-20.,1.378)
		if t>=1.638: _cue("die","metal",-15.,1.232)
	for i in coins.size():
		var u := (t-(1.417 if melt else .61)-.046*i)/.694
		var coin := coins[i]
		coin.visible = u>0.
		if u<=0.: continue
		var x := minf(1.,u)
		var side := 2.*(i%2)-1.
		var rank := floorf(i*.5)
		var bounce := maxf(0.,1.-absf(1.-(u-1.)*7.))
		var y := .029+(.886+1.746*x)*(1.-x)+.084*bounce*(2.-bounce)
		coin.position = Vector3(side*x*(1.389+.183*rank),y,.713+x*(.16+.307*rank))
		coin.rotation = Vector3(TAU*(x-1.)+.34*bounce,side*(i+3.)*x,0)
		coin.scale = Vector3.ONE*maxf(.001,smoothstep(.25,.77,fill))
		if u>=1. and i%2==0: _cue("gold"+str(i),"coins",-21.-i,.94+.051*i)

func advance(age: float,t: float) -> void:
	var fill := smoothstep(0.,.56,age)*(1.-smoothstep(2.339,3.038,t))
	body.visible = fill>0.
	shadow.visible = body.visible
	shadow.transparency = 1.-fill
	ash.draw(body,fill,t>2.339)
	_handling(t)
	_foundry(t,fill)
	var heat := smoothstep(.96,1.594,t) if slot==MELT else 0.
	var oath := smoothstep(.304,.669,t) if slot==WEAR else 0.
	var flash := sin(PI*heat)+.41*sin(PI*oath)
	var pulse := .5+.5*sin(3.93*age)
	metal.set_shader_parameter("fill",fill)
	metal.set_shader_parameter("forge",heat)
	metal.set_shader_parameter("pulse",pulse)
	metal.set_shader_parameter("oath",oath*(.49+.31*pulse))
	light.light_color = Color("ff3923") if slot==WEAR else Color("ffaf56")
	light.light_energy = fill*(.32+.074*pulse+1.94*flash+.33*oath)
