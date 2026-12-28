extends Node3D
## Cosmetic world-space feedback. No run mutations, input or scene timers.
const CRAFT := preload("res://scripts/event/relic_craft.gd")
const GRASP := preload("res://scripts/event/ritual_grasp.gd")
const INK := preload("res://shaders/ritual_engraving.gdshader")
const WATER := preload("res://shaders/whispering_pool.gdshader")
const ART := preload("res://scripts/ui/card_art_catalog.gd")
# Earliest visible response per story. A fast click still resolves at once.
const READY := [1.32,1.57,1.04,1.35,1.84]
const SURFACE := 1.132
const JET := Vector3(1.03,SURFACE,-1.47)

const BASIN := Vector3(0,1.448,-1.48)
var bounce: OmniLight3D
var spray: Array[MeshInstance3D] = []
var hit := Vector3.ZERO
var surface: MeshInstance3D
const WELL_TRACE := preload("res://scripts/event/well_trace.gd")
var ground: WELL_TRACE
const FRONT := preload("res://scripts/event/well_ash.gd")
const FOLEY := preload("res://scripts/event/well_foley.gd")
var ash_front: FRONT
var foley: FOLEY
var crank: MeshInstance3D
var ritual_complete := false
var crank_samples := 0
var crank_error := 0.0
var carry_samples := 0
var carry_error := 0.0
var grip: GRASP
var ink: ShaderMaterial
var story: int
var rescue: bool
var age := 0.0
var after := -1.0
var choice := -1
var light: OmniLight3D
var brass := _metal("dca058",0.24)
var iron := _metal("918276",0.13)
var coal := _metal("3d2920",0.04)
var ruby := _metal("a31a18",0.33)
var parts: Array[Node3D] = []
var sparks: Array[Node3D] = []
var speeds: Array[Vector3] = []
var release := Vector3.ZERO
var impact := -1.0
var travel := 0.0
var velocity := 0.0
var contact := 0.0
var scenery : Node3D
var axle : Node3D
var clasp : Node3D
var cinders: Array[Node3D] = []
var slate := _metal("645c53",0.12)
var saddle := _metal("763d2c",0.14)
var gilding := _metal("e4b967",0.31)
var flame := _metal("ff982c",2.3)


func install(id: String, kind: int, available: bool, portrait: Texture2D) -> void:
	story = kind
	rescue = available
	grip = GRASP.new(get_parent().body_study)
	ink = ShaderMaterial.new()
	ink.shader = WATER if story==0 else INK
	var art: Texture2D = ART.get_run_card_texture(id)
	ink.set_shader_parameter("painting",_cell(art))
	if story==0:
		ink.set_shader_parameter("rescue",rescue)
		if rescue:
			ink.set_shader_parameter("portrait",_cell(portrait))
	else:
		ink.set_shader_parameter("story",story)
		ink.set_shader_parameter("captive",rescue)
	var page := PlaneMesh.new()
	page.size = Vector2(6.08 if story==0 else 5.76,3.60)
	page.subdivide_depth = 19
	var print_view := _piece(self,page,ink,Vector3(0,SURFACE,-1.94))
	if story==0:
		surface = print_view
		print_view.position = BASIN
		page.size = Vector2(3.12,2.12)
		page.subdivide_width = 91
		page.subdivide_depth = 63
		var water := _metal("76b1bb",0.42)
		water.albedo_texture = null
		water.metallic = 0.19
		water.roughness = 0.12
		for i in 11:
			var drop := _bead(self,0.012+0.005*cos(i*3.7),water)
			drop.hide()
			spray.append(drop)
	print_view.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	light = OmniLight3D.new()
	light.omni_range = 1.7
	light.light_energy = 0.0
	light.light_color = Color(["68d4ee","ffbd64","ff3812","edc292","ff8228"][story])
	add_child(light)
	match story:
		0:
			bounce = OmniLight3D.new()
			bounce.light_color = Color("ffbe77")
			bounce.omni_range = 1.18
			bounce.light_energy = 0.0
			add_child(bounce)
			parts.append(_coin())
			parts.append(_bead(self,0.071,ruby))
			for part in parts: part.hide()
		1:
			for i in 12:
				var coin := _coin()
				coin.position = Vector3((1.0 if i%2 else -1.0)*(0.47+0.29*(i/2)),1.16,-1.46+sin(i*1.7)*0.18)
				coin.rotation.y = i*1.17
				parts.append(coin)
				speeds.append(Vector3.ZERO)
		2:
			_disc(self,0.4,0.08,coal,JET,8)
			_rim(self,0.34,0.029,brass,JET+Vector3.UP*0.049)
			var key := _disc(self,0.25,0.092,brass,JET,8)
			_disc(key,0.207,0.068,ruby,Vector3.UP*0.051,8)
			parts.append(key)
		3:
			for i in 24:
				parts.append(_rim(self,0.081,0.023,iron,Vector3.ZERO))
		4:
			var poker := _disc(self,0.031,1.58,iron,Vector3.ZERO)
			_disc(poker,0.056,0.46,coal,Vector3.DOWN*0.56)
			for y: float in [-0.76,-0.36,0.65]:
				_disc(poker,0.065,0.048,brass,Vector3.UP*y)
			_disc(poker,0.047,0.14,ruby,Vector3.UP*0.73)
			parts.append(poker)
			for i in 9:
				var ember := _bead(self,0.08+0.028*sin(i*7.0),ruby if i%3 else coal)
				ember.position = Vector3(0.13+0.25*sin(i*2.35),1.161,-1.48+0.17*cos(i*2.35))
				ember.scale.y = 0.68
	_dress_table()
	if story==0:
		ash_front = FRONT.new(self,scenery)
		foley = FOLEY.new()
	if story>=2:
		var heat := _metal("ffac42",2.4)
		for i in 18:
			sparks.append(_bead(self,0.013,heat))


func _cell(tex: Texture2D) -> Texture2D:
	return ImageTexture.create_from_image(tex.get_image()) if tex is AtlasTexture else tex


func _metal(hex: String, glow: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(hex)
	m.metallic = 0.53
	m.roughness = 0.37
	m.emission_enabled = true
	m.emission = m.albedo_color
	m.emission_energy_multiplier = glow
	if glow<0.6:
		CRAFT.finish(m,1.24,0.46,0.95)
		m.emission_energy_multiplier = glow*0.51
		m.metallic = 0.65
	if hex in ["df3416","882b25"]:
		m.clearcoat_enabled = true
		m.clearcoat = 0.76
		m.clearcoat_roughness = 0.18
	return m


func _piece(root: Node3D, mesh: Mesh, mat: Material, point: Vector3) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.material_override = mat
	node.position = point
	root.add_child(node)
	return node


func _disc(root: Node3D, radius: float, height: float, mat: Material, point: Vector3, n:=24) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.radial_segments = n
	mesh.rings = 0
	return _piece(root,mesh,mat,point)


func _rim(root: Node3D, radius: float, wire: float, mat: Material, point: Vector3) -> MeshInstance3D:
	var mesh := TorusMesh.new()
	mesh.inner_radius = radius-wire
	mesh.outer_radius = radius+wire
	mesh.rings = 36
	mesh.ring_segments = 10
	return _piece(root,mesh,mat,point)


func _bead(root: Node3D, radius: float, mat: Material) -> MeshInstance3D:
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius*2
	mesh.radial_segments = 10
	mesh.rings = 5
	return _piece(root,mesh,mat,Vector3.ZERO)


func _coin() -> Node3D:
	var finish := brass
	if story==0:
		finish = _metal("c18c47",0.15)
		finish.metallic_specular = 0.27
		finish.roughness_texture = null
		finish.roughness = 0.62
	var disk := _disc(self,0.137,0.045,finish,Vector3.ZERO)
	_rim(disk,0.115,0.012,finish,Vector3.UP*0.024)
	for k in 9:
		var angle := k*TAU/9
		_disc(disk,0.008,0.006,gilding,Vector3(0.092*cos(angle),0.028,0.092*sin(angle)),6)
	for i in 3:
		var die := BoxMesh.new()
		die.size = Vector3(0.014,0.012,0.105)
		_piece(disk,die,coal,Vector3((i-1)*0.043,0.024,0))
	return disk


func advance(t: float, elapsed: float, selected: int, payment: int, dt: float) -> void:
	age = t
	after = minf(elapsed,age-READY[story]) if selected>=0 else -1.0
	choice = selected if after>=0.0 else -1
	if choice<0:
		payment = 0
	ink.set_shader_parameter("age",age)
	ink.set_shader_parameter("after",after)
	match story:
		0:
			_follow_through()
			_well(payment)
			foley.advance(self,age,after,choice,impact)
		1: _coins(dt)
		2: _altar(dt)
		3: _chains()
		4: _coals()
	if story!=0:
		_follow_through()
		ink.set_shader_parameter("choice",choice)
	get_parent().call("_update_contact")


func _glow(at: Vector3, power: float) -> void:
	light.position = at+Vector3.UP*0.22
	light.light_energy = power
	for i in sparks.size():
		var u := fposmod(age*(0.66+0.19*cos(i*3.0))+i*0.237,1.0)
		var p := at+Vector3(sin(i*7.0)*u*0.57+0.06*sin(age*3+i),u*0.91,cos(i)*0.25*u)
		sparks[i].position = p
		sparks[i].scale = Vector3(0.85,1.95,0.85)*maxf(0.001,power*sin(u*PI))


func _well(payment: int) -> void:
	var gold := payment==2
	var paid := payment in [1,2]
	var enter := smoothstep(0.72,1.21,age)
	var lift := smoothstep(0.15,0.61,after)
	var cast := smoothstep(0.64,1.09,after)
	var retreat := smoothstep(1.21,1.94,after) if paid else smoothstep(0.0,0.89,after)
	_direct_well()
	if age<0.72 or after>=2.17:
		bounce.light_energy = 0.0
		light.light_energy = 0.0
		parts[0].hide()
		parts[1].hide()
		for drop in spray: drop.hide()
		return
	var seat := Vector3(1.84,SURFACE+0.026,-1.18)
	var at := seat+Vector3.UP*(0.012+0.33*sin(PI*enter))
	if paid:
		at = at.lerp(Vector3(1.49 if gold else 0.84,2.13,-1.14),lift)
		at = at.lerp(Vector3(0.28,2.01,-1.41),cast)
	at.y += 0.28*sin(PI*retreat)
	var hold := smoothstep(0.0,0.14,after)*(1.0-smoothstep(1.06,1.22,after)) if gold else 0.0
	grip.reach(1,enter*(1.0-retreat),at,0.11+0.87*hold,0.72+0.37*cast-0.18*sin(PI*lift),0.74*lift+0.24*sin(PI*cast))
	var tip := grip.pad(1)
	# Warm candle bounce on the hand, independently of the cold water.
	bounce.position = tip+Vector3(0.21,0.23,0.51)
	bounce.light_energy = enter*(1.0-retreat)*(0.18+0.21*lift+0.08*sin(PI*cast))
	contact = maxf(contact,enter*(1.0-smoothstep(0.04,0.15,tip.distance_to(seat))))
	var pulse := maxf(0.0,after-impact) if impact>=0.0 else 0.0
	light.light_color = Color("cf2530") if payment==1 else (Color("ffc173") if gold else Color("68d4ee"))
	_glow(BASIN,enter*(0.39+sin(PI*cast)*0.36+1.05*exp(-pulse*4.0)*minf(1.0,pulse*21.0))*(1.0-retreat*0.8))
	ink.set_shader_parameter("payment",payment)
	var coin := parts[0]
	coin.visible = age>0.45
	coin.scale = Vector3.ONE*maxf(0.001,smoothstep(0.72,0.94,age))
	coin.position = seat
	if not paid: return
	var token := coin if gold else parts[1]
	var point := grip.pinch(1) if gold else tip
	if release == Vector3.ZERO:
		token.position = seat.lerp(point+Vector3.DOWN*0.081,smoothstep(0.13,0.25,after)) if gold else point+Vector3.DOWN*0.055
		if after>=1.09: release = token.position
	var fall := maxf(0.0,after-1.09)
	if release != Vector3.ZERO:
		token.position = release+Vector3(-0.63*fall,-4.905*fall*fall,0.07*fall)
	token.rotation.x = 1.21*lift+0.26*sin(PI*cast)+fall*6.3
	token.rotation.z = 0.37*sin(PI*cast)-0.17*lift
	if not gold:
		token.scale = Vector3.ONE*maxf(0.001,smoothstep(0.46,0.91,after))
	if gold and release==Vector3.ZERO:
		# Project the tilted coin onto the felt until the hand clears it.
		var vertical := absf(token.transform.basis.y.y)
		var height := 0.137*sqrt(maxf(0.0,1.0-vertical*vertical))+0.023*vertical
		token.position.y = maxf(token.position.y,SURFACE+height)
	token.visible = release==Vector3.ZERO or token.position.y>BASIN.y
	if not token.visible and impact<0.0:
		impact = after
		hit = Vector3(token.position.x,BASIN.y,token.position.z)
		ink.set_shader_parameter("strike",Vector2((token.position.x-BASIN.x)/1.23,(token.position.z-BASIN.z)/0.82))
	ink.set_shader_parameter("after",after-impact if impact>=0.0 else -1.0)
	if gold and impact>=0.0:
		for i in spray.size():
			var t := after-impact-0.009*(i%4)
			var speed := 1.82+0.50*sin(i*4.68)
			var height := t*(speed-4.905*t)
			var drop := spray[i]
			drop.visible = height>0.0
			if not drop.visible: continue
			var angle := 2.39996*i
			var spread := 0.07+(0.55+0.29*cos(i*7.4))*t
			drop.position = hit+Vector3(cos(angle)*spread,height,sin(angle)*spread)
			drop.scale.y = 1.0+0.53*absf(speed-9.81*t)


func _coins(dt: float) -> void:
	var pads: Array[Vector3] = []
	var take := choice in [0,1,2]
	var count: int = [3,7,12][choice] if take else 0
	for h in 2:
		var enter := smoothstep(0.06+0.19*h,0.84+0.19*h,age)
		var rake := smoothstep(0.76+h*0.18,1.66+h*0.2,age)
		var move := smoothstep(0.0,0.81,after) if take else 0.0
		var lift := smoothstep(0.65,1.55,after)
		var at := Vector3((h*2-1)*(2.06-0.98*rake-0.76*move),1.147+0.32*sin(PI*enter)+0.34*sin(PI*lift),-1.42+move*0.33)
		grip.reach(h,enter*(1.0-lift),at,0.21+move*0.51,0.92)
		for finger in 3:
			pads.append(grip.pad(h,finger))
	# Sweep collisions in the table plane. Drag damps the impulse after
	# contact ends. Only the chosen portion leaves the table.
	for i in parts.size():
		var coin := parts[i]
		var u := smoothstep(0.41+i*0.022,1.12+i*0.022,after) if i<count else 0.0
		var p := coin.position
		p.y = 1.16
		p += speeds[i]*minf(dt,0.05)
		speeds[i] *= exp(-8.0*dt)
		for f in 3:
			var pad := pads[3*(i%2)+f]
			var separation := (p-pad).slide(Vector3.UP)
			if pad.y<1.235 and separation.length()<0.216 and u==0.0:
				contact = 1.0
				var normal := separation.normalized()
				p += normal*(0.216-separation.length())
				speeds[i] = normal*0.78
		for j in i:
			var gap := (p-parts[j].position).slide(Vector3.UP)
			if gap.length()<0.27 and parts[j].visible and u==0.0:
				p += gap.normalized()*(0.27-gap.length())
		p.z = clampf(p.z,-2.14,-0.83)
		coin.position = p
		coin.position.y += 0.34*sin(PI*u)
		coin.rotation.x = u*PI+0.27*sin(u*TAU)*sin(i*4.7)
		coin.rotation.y += minf(dt,0.05)*(speeds[i].length()*7.2+sin(PI*u)*(4.2+i*0.32))
		coin.scale = Vector3.ONE*maxf(0.001,(1.0-u)*smoothstep(0.0,0.34,age))
		coin.visible = u<1.0
	_glow(Vector3(0,1.36,-1.47),0.48)


func _altar(dt: float) -> void:
	var enter := smoothstep(0.02,1.08,age)
	var offering := choice in [0,1] or (choice==2 and not rescue)
	var push := smoothstep(0.0,0.43,after) if offering else 0.0
	var lift := smoothstep(0.58,1.43,after) if offering else smoothstep(0.0,0.94,after)
	var at := JET+Vector3(0,0.235-push*0.115+0.33*sin(PI*enter)+0.28*sin(PI*lift),0)
	grip.reach(1,enter*(1.0-lift),at,0.09+0.25*push,0.89)
	var pad := grip.pad(1)
	var limit := clampf(JET.y+0.235-pad.y,0.0,0.115) if absf(pad.x-JET.x)<0.23 else 0.0
	# Compression follows the actual finger. Spring back only when unloaded.
	for i in 4:
		var step := minf(0.05,dt)*0.25
		velocity += (-236.0*travel-21.0*velocity)*step
		travel = maxf(limit,travel+velocity*step)
		if travel<=limit: velocity = 0.0
	parts[0].position = JET+Vector3.UP*(0.15-travel)
	contact = maxf(contact,travel)
	ruby.emission_energy_multiplier = 0.55+travel*21.0
	_glow(JET,0.24+travel*9.0)
	ink.set_shader_parameter("after",after-0.34)


func _chains() -> void:
	var free := choice==0 or (not rescue and choice==1)
	var pull := smoothstep(0.0,0.52,after) if free else 0.0
	var snap := smoothstep(0.52,1.03,after) if free else 0.0
	var let_go := smoothstep(0.98,1.63,after)
	for h in 2:
		var side := 2.0*h-1.0
		var enter := smoothstep(0.07+0.09*h,0.94+0.09*h,age)
		var hold := smoothstep(0.83,1.35,age)*(1.0-let_go)
		var at := Vector3(side*(1.21+0.42*pull+0.19*snap),1.21+0.22*hold+0.15*pull+0.30*sin(PI*enter)-0.30*snap,-1.22)
		grip.reach(h,enter*(1.0-let_go),at,0.18+0.82*hold,0.67)
		var rest := Vector3(side*1.35,1.21,-1.23)
		if free:
			rest = rest.lerp(Vector3(2.46*side,1.21,-1.44),snap)
		var end := rest.lerp(grip.pinch(h),hold)
		contact = maxf(contact,hold*(1.0-smoothstep(0.03,0.12,end.distance_to(grip.pinch(h)))))
		var start := Vector3(side*(0.058+snap*1.06),1.22+0.20*hold+0.15*pull+0.22*sin(PI*snap)-0.27*snap,-1.11)
		if free:
			start.y = maxf(1.21,start.y)
		for i in 12:
			var u := i/11.0
			var link := parts[h*12+i]
			link.position = start.lerp(end,u)
			link.position.y = maxf(1.209,link.position.y-sin(PI*u)*(0.18-0.14*pull))
			link.position.z += sin(PI*u)*(0.28-0.24*pull+0.33*snap)
			var whip := sin(PI*snap)*sin(12.0*u-10.0*snap)
			link.position.y += 0.063*absf(whip)
			link.position.z += side*0.055*whip
			link.rotation = Vector3(0.19+0.4*whip+(i%2)*1.21+sin(snap*PI)*i*0.39,side*(2.0*u-1.0)*0.50,0)
			link.scale = Vector3(1.29,1,0.86)
	_glow(Vector3(0,1.48,-1.12),sin(PI*snap)*1.28)
	ink.set_shader_parameter("after",after-0.35)


func _coals() -> void:
	var enter := smoothstep(0.03,0.93,age)
	var close := smoothstep(0.8,1.21,age)
	var stir := smoothstep(1.09,1.98,age)
	var push := smoothstep(0.0,0.56,after)
	var leave := smoothstep(0.76,1.62,after)
	var at := Vector3(-1.68+0.58*stir+0.24*push,1.23+0.33*sin(PI*enter)+0.31*close-0.19*push,-1.28+0.2*sin(PI*stir))
	grip.reach(0,enter*(1.0-leave),at,0.15+0.85*close*(1.0-leave),0.93)
	var handle := Vector3(-1.74,1.21,-1.27).lerp(grip.pinch(0),close*(1.0-leave))
	var dir := Vector3(1.0,-(handle.y-1.20)/1.32,-0.17+0.31*sin(PI*stir)-0.18*push).normalized()
	var tip := handle+dir*1.34
	parts[0].position = handle+dir*0.55
	parts[0].quaternion = Quaternion(Vector3.UP,dir)
	var heat := 1.0-smoothstep(0.15,0.65,tip.distance_to(Vector3(0.12,1.21,-1.48)))
	contact = maxf(contact,heat*close)
	var decay := 1.0-0.89*push if choice==(2 if rescue else 3) else 1.0
	ruby.emission_energy_multiplier = (0.62+heat*1.76)*decay
	_glow(tip,(0.28+heat*0.85+0.09*sin(11*age))*decay)


func _cut(target: Node3D, p: Vector3, size: Vector3, material: Material) -> Node3D:
	return _piece(target,CRAFT.block(size,minf(0.026,size[size.min_axis_index()]*0.26)),material,p)


func _dress_table() -> void:
	scenery = Node3D.new()
	axle = Node3D.new()
	clasp = Node3D.new()
	add_child(scenery)
	scenery.position = Vector3(0,SURFACE+0.006,-1.48)
	scenery.add_child(axle)
	scenery.add_child(clasp)
	slate.metallic = 0.08
	saddle.metallic = 0.03
	CRAFT.finish(slate,1.5,1.1,1.0)
	CRAFT.finish(saddle,1.7,0.58,1.0,Vector3(0.5,1.8,1.5))
	match story:
		0:
			ground = WELL_TRACE.new()
			add_child(ground)
			for side: float in [-1.0,1.0]:
				# Bronze lifting handles set into opposite stones.
				var handle := _rim(scenery,0.119,0.032,brass,Vector3(side*1.53,0.253,0.0))
				handle.rotation.x = PI*0.5
				_disc(scenery,0.066,0.08,iron,Vector3(side*1.51,0.252,0)).rotation.z = PI/2
			var limestone := _metal("c4ac8e",0.16)
			limestone.metallic = 0.02
			limestone.vertex_color_use_as_albedo = true
			CRAFT.finish(limestone,1.48,1.12,1.0)
			_piece(scenery,preload("res://scripts/event/well_masonry.gd").build(),limestone,Vector3.ZERO)
			# Recessed mortar closes hairline gaps without filling the shaft.
			var mortar := _metal("302923",0.025)
			mortar.metallic = 0.0
			var core := CRAFT.turn(PackedVector2Array([Vector2(1.27,0),Vector2(1.48,0),Vector2(1.48,0.38),Vector2(1.27,0.38),Vector2(1.27,0)]))
			_piece(scenery,core,mortar,Vector3.ZERO).scale.z = 0.704
			# Offset timber gantry keeps the drop and the mage in sight.
			var oak := _metal("976040",0.18)
			oak.metallic = 0.035
			CRAFT.finish(oak,2.6,0.94,1.0,Vector3(1.45,0.12,1.45))
			var hemp := _metal("b09368",0.18)
			hemp.metallic = 0.0
			var bands := _metal("55443b",0.08)
			for x: float in [-1.24,1.24]:
				var p := Vector3(x,0.76,-0.44)
				_cut(scenery,p,Vector3(0.16,0.94,0.172),oak)
				for y: float in [0.51,1.067,1.204]:
					_cut(scenery,Vector3(x,y,p.z),Vector3(0.194,0.068,0.194),iron)
					_disc(scenery,0.026,0.026,brass,Vector3(x,y,p.z+0.102),8).rotation.x = PI/2
				_cut(scenery,Vector3(x,0.63,-0.22),Vector3(0.102,0.62,0.11),oak).rotation.x = -0.79
			axle.position = Vector3(0,1.067,-0.44)
			_disc(axle,0.079,2.97,oak,Vector3.ZERO).rotation.z = PI/2
			for x: float in [-1.39,-0.93,-0.42,1.39]:
				_disc(axle,0.11,0.065,brass,Vector3.RIGHT*x,14).rotation.z = PI/2
			for x: float in [-1.09,0.98,1.09]:
				_disc(axle,0.092,0.062,bands,Vector3.RIGHT*x,16).rotation.z = PI/2
				for k in 4:
					_bead(axle,0.016,brass).position = Vector3(x,0.093*cos(k*PI/2),0.093*sin(k*PI/2))
			# One continuous coil around the rotating drum.
			var coil := Curve3D.new()
			for j in 241:
				var a := TAU*j/20.0
				coil.add_point(Vector3(-0.88+0.41*j/240.0,0.093*sin(a),0.093*cos(a)))
			coil.bake_interval = 0.014
			_wind(axle,coil,hemp)
			_cut(axle,Vector3(-1.49,0.137,0),Vector3(0.064,0.315,0.068),brass)
			crank = _disc(axle,0.065,0.302,saddle,Vector3(-1.64,0.275,0))
			crank.rotation.z = PI/2
			_disc(crank,0.078,0.048,brass,Vector3.UP*0.146)
			_disc(clasp,0.019,1.0,hemp,Vector3.UP*0.5)
			_rim(clasp,0.079,0.014,iron,Vector3.DOWN*0.066).rotation.x = PI/2
			var profile := PackedVector2Array([Vector2(0.11,-0.32),Vector2(0.138,-0.31),Vector2(0.166,-0.113),Vector2(0.14,-0.11),Vector2(0.114,-0.29)])
			_piece(clasp,CRAFT.turn(profile),oak,Vector3.ZERO)
			_rim(clasp,0.166,0.014,brass,Vector3.DOWN*0.13)
			_rim(clasp,0.141,0.014,iron,Vector3.DOWN*0.282)
		1:
			# Slumped leather pouch, mouth facing the scatter.
			clasp.position = Vector3(-0.67,0.179,-0.38)
			clasp.rotation.z = -1.28
			var profile := PackedVector2Array([Vector2(0.01,-0.39),Vector2(0.19,-0.37),Vector2(0.282,-0.27),Vector2(0.301,-0.07),Vector2(0.25,0.13),Vector2(0.152,0.249),Vector2(0.214,0.36),Vector2(0.176,0.38),Vector2(0.14,0.27)])
			_piece(clasp,CRAFT.turn(profile,9,0.076),saddle,Vector3.ZERO)
			_rim(clasp,0.17,0.026,brass,Vector3.UP*0.247)
			_disc(clasp,0.14,0.02,coal,Vector3.UP*0.268)
			for k in 9: _disc(clasp,0.018,0.026,gilding,Vector3(0.181*sin(k),0.305,0.181*cos(k)),8)
			CRAFT.pool(scenery,Vector3(-0.72,0.003,-0.36),Vector2(1.48,0.8))
		2:
			# A carved retable framing the existing spring-mounted seal.
			for s: int in [-1,1]:
				var base := Vector3(-0.68+s*0.52,0,-0.12)
				_disc(scenery,0.172,0.132,slate,base+Vector3.UP*0.066,8)
				_disc(scenery,0.083,0.306,coal,base+Vector3.UP*0.269,8)
				for h: float in [0.14,0.35,0.421]:
					_rim(scenery,0.093,0.022,brass,base+Vector3.UP*h)
				var fire := _bead(scenery,0.046,flame)
				fire.position = base+Vector3.UP*0.508
				cinders.append(fire)
			_cut(scenery,Vector3(-0.68,0.09,-0.12),Vector3(0.932,0.18,0.46),slate)
			_cut(scenery,Vector3(-0.68,0.207,-0.12),Vector3(1.061,0.07,0.518),coal)
			for k in 7:
				var boss := _cut(scenery,Vector3(-0.68+(k-3)*0.115,0.09,0.114),Vector3(0.074,0.074,0.018),brass)
				boss.rotation.z = PI/4
			_rim(parts[0],0.18,0.015,gilding,Vector3.UP*0.089)
			for i in 3: _cut(parts[0],Vector3(0.058*(i-1),0.088,0),Vector3(0.027,0.019,0.172),coal)
		3:
			_rim(clasp,0.124,0.032,iron,Vector3.UP*0.08).rotation.x = PI/2
			_cut(clasp,Vector3.ZERO,Vector3(0.33,0.26,0.137),brass)
			_cut(clasp,Vector3(0,0,0.071),Vector3(0.256,0.187,0.021),saddle)
			_disc(clasp,0.046,0.018,coal,Vector3(0,0.02,0.091)).rotation.x = PI/2
			_cut(clasp,Vector3(0,-0.039,0.09),Vector3(0.038,0.069,0.029),coal)
			for h in 2:
				_rim(parts[h*12+10],0.156,0.04,brass,Vector3.ZERO).rotation.z = PI/2
		4:
			CRAFT.pool(scenery,Vector3.ZERO,Vector2(1.9,1.1))
			for k in 15:
				var a := TAU*k/15
				var rock := _cut(scenery,Vector3(cos(a)*0.55,0.053,sin(a)*0.348),Vector3(0.18,0.113,0.124),slate)
				rock.rotation = Vector3(0.16*sin(k),-a+PI/2,k*0.033)
			for j in 5:
				var log_piece := _disc(scenery,0.057,0.61,saddle,Vector3(0.12,0.084+j*0.021,0.015),9)
				log_piece.rotation = Vector3(0.1,j*2.05,PI/2)
				var spark := _bead(scenery,0.057,flame)
				spark.position = Vector3(0.12+sin(j*7)*0.21,0.21,cos(j*5)*0.119)
				cinders.append(spark)
			for k in 8: _rim(parts[0],0.058,0.011,saddle,Vector3.UP*(-0.72+0.043*k))


func _follow_through() -> void:
	var enter := smoothstep(0.0,0.68,age)
	var respond := smoothstep(0.0,0.83,after)
	scenery.position.z = -1.48-0.53*(1.0-enter)
	scenery.position.y = SURFACE+0.006-0.81*(1.0-enter)
	match story:
		0:
			ink.set_shader_parameter("bucket",after-0.32)
			var lower := smoothstep(0.02,0.59,after)
			var lift := smoothstep(0.66,1.20,after) if choice in [0,1] else 0.0
			var depth := 0.32*lower-0.39*lift
			axle.rotation.x = -depth/0.093
			var settle := maxf(age-0.71,0.0)
			var lag := 0.058*sin(14.0*settle)*exp(-3.9*settle)-0.045*sin(PI*smoothstep(2.51,3.08,after))
			var swing := lag+0.024*sin(age*3.2)+0.106*sin(10.0*maxf(after,0.0))*lower*exp(-1.6*maxf(0.0,after-0.86))
			var length := 0.307+depth
			clasp.position = axle.position+Vector3(-0.65+swing,-sqrt(length*length-swing*swing),0.093)
			var line := clasp.get_child(0) as MeshInstance3D
			var end := axle.position+Vector3(-0.65,0,0.093)-clasp.position
			line.position = end*0.5
			line.scale.y = length
			line.rotation.z = atan2(swing,end.y)
		1:
			clasp.rotation.x = 0.23*sin(PI*enter)+sin(respond*PI)*0.29
			clasp.position.x = -0.67-0.34*respond
		3:
			var snap := smoothstep(0.46,0.86,after) if choice==0 or (not rescue and choice==1) else 0.0
			clasp.position = to_local(parts[0].global_position.lerp(parts[12].global_position,0.5))-scenery.position
			clasp.position.y = maxf(0.132,clasp.position.y-0.12+sin(PI*snap)*0.21)
			clasp.position.z += 0.09+0.26*snap
			clasp.rotation = Vector3(-PI*0.48*snap,0.56*snap,0.106*sin(age*4.4)+snap*PI)
	for k in cinders.size():
		var ember := cinders[k]
		var gust := sin(age*13.1+k*7.1)*0.21+0.43*sin(respond*PI)
		ember.rotation.z = gust
		ember.scale = Vector3(0.77,1.86+0.51*cos(k*5.1+age*10.0),0.62)
		if story==4:
			ember.scale *= maxf(0.012,ruby.emission_energy_multiplier*0.61)
			ember.position.x = 0.12+sin(k*7)*0.21+0.18*sin(PI*respond)


func _wind(parent: Node3D, path: Curve3D, fiber: Material) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for j in path.point_count-1:
		for k in 7:
			for c: int in [0,1,2,2,1,3]:
				var i := j+(c&1)
				var a := TAU*(k+(c>>1))/7.0
				var p := path.get_point_position(i)
				var normal := Vector3.RIGHT*cos(a)+Vector3(0,p.y,p.z).normalized()*sin(a)
				st.set_normal(normal)
				st.add_vertex(p+normal*0.016)
	st.index()
	fiber.cull_mode = BaseMaterial3D.CULL_DISABLED
	_piece(parent,st.commit(),fiber,Vector3.ZERO)


# The prop is a summoned miniature. Hands close on the handles before
# it takes weight, and the retreat reverses that path after the cards clear.
func _direct_well() -> void:
	# Slow the lift under load, then arrest the descent at the felt.
	var down := clampf((age-0.2)/0.51,0.0,1.0)
	var up := clampf((after-2.51)/0.59,0.0,1.0)
	var remove := up*up*(2.0-up)
	var travel_weight := 1.0-smoothstep(0.0,1.0,down)+remove
	var appear := smoothstep(0.07,0.65,age)*(1.0-smoothstep(2.55,3.14,after))
	var rise := 0.42*(1.0-down*down)+0.49*remove
	var load_angle := 0.043*travel_weight*smoothstep(0.08,0.64,appear)
	scenery.rotation.z = load_angle
	scenery.position = Vector3(-0.39*travel_weight,SURFACE+0.006+rise+1.7*load_angle,-1.48-0.41*travel_weight)
	ash_front.draw(scenery,appear,after>=2.55)
	scenery.visible = appear>0.01
	surface.visible = appear>0.4
	ink.set_shader_parameter("presence",smoothstep(0.4,0.62,appear))
	surface.transform = scenery.transform*Transform3D(Basis.IDENTITY,Vector3.UP*0.31)
	ink.set_shader_parameter("settle",age-0.71)
	var collect := smoothstep(2.17,2.45,after)*(1.0-smoothstep(3.04,3.25,after))
	var place := smoothstep(0.12,0.33,age)*(1.0-smoothstep(0.72,1.02,age))
	var carry := maxf(collect,place)
	if carry>0.0:
		for hand in 2:
			var side := hand*2.0-1.0
			var handle := scenery.position+scenery.basis.orthonormalized()*Vector3(side*1.64,0.29,0.0)
			var weight := smoothstep(0.36,0.64,age)*(1.0-smoothstep(0.73,0.98,age))
			var brace := smoothstep(2.22,2.49,after)*(1.0-smoothstep(2.83,3.12,after))
			grip.reach(hand,carry,handle,0.74+0.22*(weight+brace),0.62,0.52+0.32*(weight+brace))
			if carry>=0.999 and appear>=0.42:
				carry_samples += 1
				carry_error = maxf(carry_error,grip.pad(hand).distance_to(handle))
	# Follow the actual rotating wood in world space, including the return
	# stroke. Release before the dealer takes back the unchosen Tarot.
	var wind := smoothstep(0.92,1.30,age)*(1.0-smoothstep(1.20,1.32,after))
	if wind>0.0:
		var aim := crank.global_position+Vector3(0.0,0.041,0.04)
		grip.reach(0,wind,aim,0.88,0.54+0.12*sin(axle.rotation.x),0.76+0.2*cos(axle.rotation.x))
		if after>=0.0 and after<=1.20 and wind>=0.999:
			crank_samples += 1
			crank_error = maxf(crank_error,grip.pad(0).distance_to(aim))
	if not ritual_complete and choice>=0 and ((choice==2 and after>=0.88) or impact>=0.0):
		ritual_complete = true
		grip.body.react_to(["satisfaction","curiosity","contempt"][choice])
