extends Node3D
## Card motion is cosmetic. Only the original buttons own input and rewards.
const GRASP := preload("res://scripts/event/ritual_grasp.gd")
const STEP := 0.72
const DEAL_END := 1.76
const RETURN_AT := 1.32
const WIDTH := 1.18
const LENGTH := 1.77
const ROWS := 16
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
	m.albedo_texture = tex
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR
	return m


func mount(hands: GRASP, view: Camera3D, row: Array[Button], art: Array[Control], reverse: Texture2D) -> void:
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
	var x := 2.26 if faces.size()==3 else 2.47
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
			if t>=0.0: _take(i,h,t)
	else:
		return
	get_parent().call("_update_contact")


func _deal(i: int, h: int, t: float) -> void:
	if delivered & (1<<i): return
	if t>=0.91:
		_show_face(i)
		return
	var side := 2.0*h-1.0
	var outer := _outer(i)
	var pile := Vector3(side*(1.12 if outer else 1.22),1.205 if outer else 1.17,-1.61 if outer else -1.53)
	var slide := smoothstep(0.23,0.56,t)
	var p := pile.lerp(_edge(i,h),slide)
	var touch := smoothstep(0.0,0.23,t)
	var withdraw := smoothstep(0.54,0.72 if outer else 0.91,t)
	var press := touch*(1.0-withdraw)
	p.y += 0.22*sin(PI*touch)+0.155*sin(PI*slide)+0.14*sin(PI*withdraw)
	if press>0.0:
		var yaw := lerpf(0.72,0.16 if outer else 0.56,slide)
		grip.reach(h,press,p,0.14+0.43*sin(PI*slide),yaw)
	var anchor := pile.lerp(_edge(i,h),slide)
	anchor.y += 0.155*sin(PI*slide)
	if t>=0.23 and t<=0.54:
		anchor = grip.pad(h)
		dealt_touch |= 1<<i
	var flip := smoothstep(0.54,0.85,t)
	var settle := smoothstep(0.65,0.91,t)
	_draw_card(i,anchor,side,flip,settle,slide)


func _take(i: int, h: int, t: float) -> void:
	faces[i].hide()
	buttons[i].mouse_filter = Control.MOUSE_FILTER_IGNORE
	leaves[i].show()
	var side := 2.0*h-1.0
	var pile := Vector3(side*(2.15+take_order[i]*0.07),1.17+take_order[i]*0.034,-1.64+take_order[i]*0.08)
	var press := smoothstep(0.0,0.275,t)
	var pull := smoothstep(0.28,0.565,t)
	var relax := smoothstep(0.565,0.72,t)
	var weight := press*(1.0-relax)
	var start := _edge(i,h)
	if _outer(i): start.x = side*2.08
	var p := start.lerp(pile,pull)
	p.y += 0.22*sin(PI*pull)
	var flip := 1.0-smoothstep(0.28,0.56,t)
	# Roll the print around its low corner. Solve for the pad, then feed
	# the fitted pad back into the sheet so reach limits cannot split them.
	var along := _heading(side,1.0-pull)
	var hinge := along.x*(-side*0.5*WIDTH*cos(PI*flip))
	var aim := p+hinge
	aim.y += 0.17*sin(PI*press)+0.14*sin(PI*relax)
	if weight>0.0:
		var yaw := lerpf(0.16 if _outer(i) else 0.56,0.52,pull)
		grip.reach(h,weight,aim,0.23+0.57*sin(PI*pull),yaw)
	if t>=0.275 and t<=0.565:
		p = grip.pad(h)-hinge
		taken_touch |= 1<<i
	_draw_card(i,p,side,flip,1.0-press,1.0-pull)
	if t>=0.72:
		collected |= 1<<i
		# The returned back stays in its pile, but needs no more updates.


# Match the projected corners of the actual button at the hand-off. The
# ray/plane intersection keeps the tilted face above the felt at both ends.
func _surface(pixel: Vector2, height: float) -> Vector3:
	var ray := camera.project_ray_normal(pixel)
	return camera.global_position+ray*((height-camera.global_position.y)/ray.y)


func _heading(side: float, slide: float) -> Basis:
	return Basis(Vector3.UP,-side*(0.105*(1.0-slide)+0.085*sin(slide*PI)))


func _draw_card(i: int, anchor: Vector3, side: float, turn: float, read: float, slide: float) -> void:
	var mesh := leaves[i].mesh as ImmediateMesh
	var front := turn>0.5
	var ink := prints[i] if front else backs[i]
	var roll := PI*turn
	var tilt := sin(roll)
	var span := cos(roll)
	var rotation := _heading(side,slide)
	var along := rotation*Vector3.BACK
	var across := rotation*Vector3.RIGHT
	var edge := anchor-Vector3.UP*0.018-along*0.09
	var lit := (1.0-0.18*tilt)*lerpf(1.0,faces[i].modulate.r,read)
	ink.albedo_color = Color(lit,lit,lit)
	var page := faces[i]
	var placement := page.get_global_transform()
	mesh.clear_surfaces()
	mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP,ink)
	for step in ROWS+1:
		var v := float(step)/ROWS
		var point := edge+along*(LENGTH*v)
		# The lower edge trails the finger and the paper bows in flight.
		point.y = lerpf(edge.y,1.148+(edge.y-1.15)*0.43,v)
		point.y += sin(PI*v)*(0.105*sin(PI*slide)+0.062*tilt)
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
			mesh.surface_set_uv(uv)
			mesh.surface_add_vertex(pos)
	mesh.surface_end()
