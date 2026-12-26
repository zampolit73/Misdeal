extends Node3D
## Card motion is cosmetic. Only the original buttons own input and rewards.
const GRASP := preload("res://scripts/event/ritual_grasp.gd")
const STEP := 0.72
const DEAL_END := 1.76
const RETURN_AT := 1.32
const WIDTH := 1.18
const LENGTH := 1.77
const ROWS := 16
var edge_ink := StandardMaterial3D.new()
var grip: GRASP
var camera: Camera3D
var faces: Array[Control]
var buttons: Array[Button]
var leaves: Array[MeshInstance3D] = []
var prints: Array[StandardMaterial3D] = []
var backs: Array[StandardMaterial3D] = []
var filters: Array[int] = []
var delivered := 0
var collected := 0
var dealt_touch := 0
var taken_touch := 0
var opening := true
var chosen := -1
var take_order: Array[int] = []
var lanes: Array[int] = []


func _paper(tex: Texture2D) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	m.alpha_scissor_threshold = 0.34
	m.vertex_color_use_as_albedo = true
	m.albedo_texture = tex
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR
	return m


func mount(hands: GRASP, view: Camera3D, row: Array[Button], art: Array[Control], reverse: Texture2D) -> void:
	edge_ink.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	edge_ink.cull_mode = BaseMaterial3D.CULL_DISABLED
	edge_ink.vertex_color_use_as_albedo = true
	grip = hands
	camera = view
	faces = art
	buttons = row
	for i in row.size():
		# Print once from the same labels, restrictions and atlas cell as
		# the live card. Never call get_image() on the GPU during a throw.
		var press := SubViewport.new()
		press.size = Vector2i(art[i].size)
		press.disable_3d = true
		press.transparent_bg = true
		press.gui_disable_input = true
		press.render_target_update_mode = SubViewport.UPDATE_ONCE
		add_child(press)
		var proof := art[i].duplicate(0) as Control
		proof.position = Vector2.ZERO
		proof.rotation = 0.0
		proof.scale = Vector2.ONE
		proof.modulate = Color.WHITE
		press.add_child(proof)
		prints.append(_paper(press.get_texture()))
		backs.append(_paper(reverse))
		var leaf := MeshInstance3D.new()
		leaf.name = "Tarot%d" % (i+1)
		leaf.mesh = ImmediateMesh.new()
		leaf.extra_cull_margin = 1.0
		add_child(leaf)
		leaves.append(leaf)
		filters.append(row[i].mouse_filter)
		lanes.append(0 if i*2<row.size() else 1)
		take_order.append(0)
		art[i].hide()
		row[i].mouse_filter = Control.MOUSE_FILTER_IGNORE


func commit(slot: int) -> void:
	if chosen>=0: return
	chosen = slot
	var count := [0,0]
	# With three cards, give the middle one to the free arm. With four
	# cards one arm makes a second trip, without crossing the kept card.
	if faces.size()==3 and slot!=1:
		lanes[1] = 0 if slot==0 else 1
	for step in 2:
		for i in faces.size():
			if i==slot or int(_outer(i))!=step: continue
			var h := lanes[i]
			take_order[i] = count[h]
			count[h] += 1
	reveal()


func reveal() -> void:
	if not opening: return
	opening = false
	for i in faces.size():
		_show_face(i)


func _show_face(i: int) -> void:
	if delivered & (1<<i): return
	delivered |= 1<<i
	leaves[i].hide()
	faces[i].show()
	buttons[i].mouse_filter = filters[i]


func _outer(i: int) -> bool:
	return i==0 or i==faces.size()-1


func _edge(i: int, h: int) -> Vector3:
	var side := 2.0*h-1.0
	var x := 1.93 if faces.size()==3 else 2.07
	if not _outer(i): x = 0.33 if faces.size()==3 else 0.97
	return Vector3(side*x,1.173,-0.73)


func advance(age: float, after: float) -> void:
	if opening and age>=DEAL_END:
		reveal()
	if opening:
		for i in faces.size():
			var h := lanes[i]
			var t := age-0.085*h-(0.0 if _outer(i) else STEP)
			_deal(i,h,t)
	elif chosen>=0 and after>=RETURN_AT:
		for i in faces.size():
			if i==chosen or collected & (1<<i): continue
			var h := lanes[i]
			var t := after-RETURN_AT-0.075*h-STEP*take_order[i]
			if t>=0.0:
				_take(i,h,t)
			elif take_order[i]>0 and t>LIFT-STEP:
				_stroke(i,h,t,true)
	else:
		return
	get_parent().call("_update_contact")


# Reach once for a pair. The first release is also the start of the next
# approach, so no frame sends the wrist back to the idle pose in between.
const TOUCH := 0.255
const LIFT := 0.595
const END := 0.91
const PAD_ROW := 1
const GAP := 0.008
var contact_error := 0.0
var rolled_out := 0
var rolled_in := 0


func _stack(i: int, side: float, taking: bool) -> Vector3:
	if taking:
		var layer := take_order[i]
		return Vector3(side*(2.14+layer*0.10),1.18+layer*0.036,-1.69+layer*0.09)
	if _outer(i):
		return Vector3(side*1.48,1.215,-1.62)
	return Vector3(side*1.56,1.175,-1.5)


func _hinge(side: float, stroke: float, turn: float) -> Vector3:
	return _heading(side,stroke).x*(-side*0.5*WIDTH*cos(PI*turn))


func _partner(i: int, h: int, taking: bool) -> int:
	for other in faces.size():
		if other==i or lanes[other]!=h or other==chosen: continue
		if taking and take_order[other]!=take_order[i]: return other
		if not taking and _outer(i)!=_outer(other): return other
	return -1


func _deal(i: int, h: int, t: float) -> void:
	if delivered & (1<<i): return
	if t>=END:
		_show_face(i)
		return
	_stroke(i,h,t,false)


func _take(i: int, h: int, t: float) -> void:
	faces[i].hide()
	buttons[i].mouse_filter = Control.MOUSE_FILTER_IGNORE
	leaves[i].show()
	_stroke(i,h,t,true)
	if t>=0.76:
		collected |= 1<<i


func _stroke(i: int, h: int, t: float, taking: bool) -> void:
	var side := 2.0*h-1.0
	var pile := _stack(i,side,taking)
	var edge := _edge(i,h)
	var lead := smoothstep(0.0,TOUCH,t)
	var travel := smoothstep(TOUCH,LIFT,t)
	var open := 1.0-travel if taking else travel
	var flip := smoothstep(0.035,0.965,open)
	var read := 1.0-smoothstep(0.035,TOUCH,t) if taking else smoothstep(LIFT,END,t)
	var held := t>=TOUCH and t<=LIFT
	var anchor := pile.lerp(edge,open)
	var first := take_order[i]==0 if taking else _outer(i)
	var partner := _partner(i,h,taking)
	# Solve the hand along a smooth path between the two low corners.
	# The page rotates around that path, not around its own centre.
	var from := pile+_hinge(side,0.0,0.0)
	var to := edge+_hinge(side,1.0,1.0)
	var aim := from.lerp(to,open)
	var arch := sin(PI*travel)
	aim.y += 0.126*arch
	aim.z += (0.13 if taking else -0.07)*arch
	var yaw := lerpf(0.75,0.18 if _outer(i) else 0.54,open)
	var pressure := 0.25+0.52*arch
	var weight := 1.0
	if t<TOUCH:
		if first or partner<0:
			weight = lead
			aim.y += 0.26*sin(PI*lead)
			pressure *= lead
		else:
			var bridge := smoothstep(LIFT-STEP,TOUCH,t)
			var last := _stack(partner,side,true)+_hinge(side,0.0,0.0) if taking else _edge(partner,h)+_hinge(side,1.0,1.0)
			aim = last.lerp(aim,bridge)
			aim.y += 0.32*sin(PI*bridge)
			aim.z -= 0.15*sin(PI*bridge)
			yaw = lerpf(0.75 if taking else 0.18,yaw,bridge)
			pressure -= 0.19*sin(PI*bridge)
			if t<=LIFT-STEP: weight = 0.0
	elif t>LIFT:
		var let_go := smoothstep(LIFT,0.76 if taking else END,t)
		weight = 0.0 if first and partner>=0 else 1.0-let_go
		aim.y += 0.19*sin(PI*let_go)
		pressure *= weight
	if weight>0.0:
		grip.reach(h,weight,aim,pressure,yaw,arch)
	if held:
		anchor = grip.pad(h)-_hinge(side,open,flip)
		if taking: taken_touch |= 1<<i
		else: dealt_touch |= 1<<i
	_draw_card(i,anchor,side,flip,read,open,h if held else -1,taking)


# Match the projected corners of the actual button at the hand-off. The
# ray/plane intersection keeps the tilted face above the felt at both ends.
func _surface(pixel: Vector2, height: float) -> Vector3:
	var ray := camera.project_ray_normal(pixel)
	return camera.global_position+ray*((height-camera.global_position.y)/ray.y)


func _heading(side: float, slide: float) -> Basis:
	return Basis(Vector3.UP,-side*(0.105*(1.0-slide)+0.085*sin(slide*PI)))


func _draw_card(i: int, anchor: Vector3, side: float, turn: float, read: float, slide: float, hand: int, taking: bool) -> void:
	var mesh := leaves[i].mesh as ImmediateMesh
	var front := turn>0.5
	var ink := prints[i] if front else backs[i]
	var roll := PI*turn
	var tilt := sin(roll)
	var span := cos(roll)
	var rotation := _heading(side,slide)
	var along := rotation*Vector3.BACK
	var across := rotation*Vector3.RIGHT
	var edge := anchor-Vector3.UP*GAP-along*(LENGTH*PAD_ROW/ROWS)
	var lit := (1.0-0.095*tilt)*lerpf(1.0,faces[i].modulate.r,read)
	ink.albedo_color = Color(lit,lit,lit)
	var page := faces[i]
	var placement := page.get_global_transform()
	var outline := PackedVector3Array()
	outline.resize(2*(ROWS+1))
	mesh.clear_surfaces()
	mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP,ink)
	for step in ROWS+1:
		var v := float(step)/ROWS
		var point := edge+along*(LENGTH*v)
		# The lower edge trails the finger and the paper bows in flight.
		var bend := maxf(0.0,float(step-PAD_ROW)/(ROWS-PAD_ROW))
		point.y = lerpf(edge.y,1.153+(edge.y-1.15)*0.52,bend)
		point.y += sin(PI*bend)*(0.102*sin(PI*slide)+0.04*tilt)
		for j in 2:
			var u := float(j)
			var pos := point+across*((u-0.5)*WIDTH*span)
			pos.y += WIDTH*tilt*(0.5+side*(u-0.5))
			var uv := Vector2(1.0-u if front else u,v)
			if read>0.0:
				var pixel := placement*(page.size*uv)
				pos = pos.lerp(_surface(pixel,lerpf(1.22,1.16,v)),read)
				# Clear the book and side decks along the original view ray.
				# Zero offset at physical contact, no change to projected size.
				if _outer(i):
					pos = pos.lerp(camera.global_position,0.23*smoothstep(0.0,0.37,read))
			if hand>=0 and step==PAD_ROW and j==1-hand:
				var gap := pos.distance_to(grip.pad(hand))
				contact_error = maxf(contact_error,gap)
				if tilt>0.70 and gap<=0.012:
					if taking: rolled_in |= 1<<i
					else: rolled_out |= 1<<i
			var light := 1.0
			if hand>=0 and j==1-hand:
				light -= 0.30*exp(-10.0*bend)
			var warm := (1.0-read)*tilt*(0.05+0.12*u)
			mesh.surface_set_color(Color(light+warm,light+0.3*warm,light-0.12*warm))
			outline[step if j==0 else outline.size()-1-step] = pos
			mesh.surface_set_uv(uv)
			mesh.surface_add_vertex(pos)
	mesh.surface_end()

	# A narrow cut edge stays visible when the page turns edge-on.
	# Retire the strip as the print becomes the live, flat button.
	if read>0.99: return
	var normal := Vector3.UP*span-across*(side*tilt)
	var thickness := normal*(0.009*(1.0-read))
	var gold := Color("bd8743").lerp(Color("ffdb88"),tilt*0.68)
	mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP,edge_ink)
	for k in outline.size()+1:
		var point := outline[k%outline.size()]
		mesh.surface_set_color(gold)
		mesh.surface_add_vertex(point+thickness)
		mesh.surface_set_color(Color("61422a"))
		mesh.surface_add_vertex(point-thickness)
	mesh.surface_end()
