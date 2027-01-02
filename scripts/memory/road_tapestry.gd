extends Control
## Act II has its own reader. The original glass remains a child, not a duplicate save.
const CONTENT := preload("res://scripts/memory/road_chapters.gd")
const TYPE := preload("res://scripts/ui/misdeal_typography.gd")
const MAP := preload("res://assets/story/road_loom/map.webp")
const LOOM := preload("res://scripts/memory/road_loom.gdshader")
const STORIES := [preload("res://assets/story/road_loom/mill.webp"),
	preload("res://assets/story/road_loom/river.webp"),
	preload("res://assets/story/road_loom/fair.webp"),
	preload("res://assets/story/road_loom/gate.webp")]
const HORIZONS := [preload("res://assets/pixel/intro/act2_gateway/road.webp"),
	preload("res://assets/pixel/act2_red_sails/crossing.webp"),
	preload("res://assets/pixel/act2_red_sails/market.webp"),
	preload("res://assets/pixel/act2_southern_road/cards/act2_gart_xiii.webp")]
const PARTS := ["I","II","III","IV"]
const POINTS := [Vector2(204,537), Vector2(540,339), Vector2(342,409), Vector2(552,141)]
const TAGS := [Vector2(131,298),Vector2(645,329),Vector2(266,411),Vector2(631,143)]
const INK := Color("0b0e12")
const GOLD := Color("e5be80")
const BRASS := Color("89683f")
const BONE := Color("f5e7cd")
# Thread spine in original loom pixels. Share the route with the table and its unfolding animation.
const LOOM_SIZE := Vector2(1254,1254)
const SEAM := [
	Vector2(87,1169),Vector2(115,1148),Vector2(163,1126),Vector2(226,1111),Vector2(321,1104),
	Vector2(427,1093),Vector2(514,1081),Vector2(566,1065),Vector2(597,1042),Vector2(618,1017),
	Vector2(628,987),Vector2(626,946),Vector2(619,918),Vector2(600,887),Vector2(573,859),
	Vector2(538,832),Vector2(503,812),Vector2(452,796),Vector2(372,781),Vector2(293,770),
	Vector2(211,758),Vector2(160,745),Vector2(121,722),Vector2(104,699),Vector2(99,674),
	Vector2(107,647),Vector2(125,628),Vector2(154,612),Vector2(204,591),Vector2(252,574),
	Vector2(277,561),Vector2(301,544),Vector2(326,533),Vector2(389,520),Vector2(428,513),
	Vector2(473,498),Vector2(500,484),Vector2(529,470),Vector2(550,461),Vector2(568,455),
	Vector2(576,451),Vector2(577,448),Vector2(569,445),Vector2(545,438),Vector2(534,423),
	Vector2(536,405),Vector2(553,386),Vector2(581,370),Vector2(636,359),Vector2(702,352),
	Vector2(799,344),Vector2(889,335),Vector2(937,325),Vector2(962,312),Vector2(976,299),
	Vector2(968,290)
]

var pages: Array[Dictionary]
var selected := 0
var phase := 0.0
var detail := false
var actions: Dictionary = {}
var castle: Control
var stage := Control.new()
var cloth := TextureRect.new()
var overlay := Control.new()
var weave := ShaderMaterial.new()
var _clock := 0.0
var _guide := Curve2D.new()
var _focus := false
var _castle_count := 0

func configure(state: Node, route: RefCounted, castle_count: int) -> void:
	pages = CONTENT.chapters(state,route)
	selected = pages.size()-1
	_castle_count = castle_count

func _ready() -> void:
	assert(not pages.is_empty())
	name = "RoadTapestry"
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_STOP
	stage.size = Vector2(1280,720)
	stage.texture_filter = TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	stage.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(stage)
	stage.draw.connect(_panel)
	stage.add_child(cloth)
	cloth.texture = MAP
	cloth.mouse_filter = MOUSE_FILTER_IGNORE
	cloth.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	cloth.size = Vector2(720,720)
	weave.shader = LOOM
	cloth.material = weave
	stage.add_child(overlay)
	overlay.size = stage.size
	overlay.mouse_filter = MOUSE_FILTER_IGNORE
	overlay.draw.connect(_map_ink)
	for pos: Vector2 in SEAM:
		_guide.add_point(pos * 720.0 / LOOM_SIZE)
	_button("glass", "Витраж замка",Rect2(1037,10,179,48),_glass)
	_button("exit", "Вернуться к столу",Rect2(1220,6,52,53),queue_free)
	for i in 4:
		var unlocked := i < pages.size()
		var caption: String = pages[i].place if unlocked else "Путь ещё не пройден"
		var place := _button("spot%d"%i,caption,Rect2(POINTS[i]-Vector2(69,61),Vector2(138,122)),show_story.bind(i))
		place.disabled = not unlocked
		place.focus_mode = FOCUS_NONE
		if TAGS[i].distance_to(POINTS[i]) > 60:
			var pin := _button("pin%d"%i,caption,Rect2(TAGS[i]-Vector2(33,33),Vector2(66,66)),show_story.bind(i))
			pin.disabled = not unlocked
			pin.focus_mode = FOCUS_NONE
		var tab := _button("tab%d"%i,caption,Rect2(829+90*i,550,72,95),show_story.bind(i))
		tab.disabled = not unlocked
		if not unlocked:
			tab.tooltip_text = "Откроется на следующем участке дороги" if i == pages.size() else "Путь ещё не пройден"
	_button("left","Предыдущая сцена",Rect2(746,552,66,89),_step.bind(-1))
	_button("right","Следующая сцена",Rect2(1190,552,66,89),_step.bind(1))
	_button("back","Вернуть полотно",Rect2(0,0,720,720),_return_map).focus_mode = FOCUS_NONE
	_button("toggle","Открыть сцену",Rect2(749,661,319,50),_toggle)
	_button("table","К столу",Rect2(1081,661,175,50),queue_free)
	resized.connect(_fit)
	_fit()
	_update()
	actions.toggle.grab_focus()

func _fit() -> void:
	var factor := minf(size.x/1280.0,size.y/720.0)
	stage.scale = Vector2.ONE*factor
	stage.position = (size-stage.size*factor)*0.5

func _button(id: String, caption: String, box: Rect2, method: Callable) -> Button:
	var b := Button.new()
	b.name = id
	b.flat = true
	b.position = box.position
	b.size = box.size
	b.accessibility_name = caption
	b.mouse_default_cursor_shape = CURSOR_POINTING_HAND
	for key in ["normal","pressed","hover","hover_pressed","focus","disabled"]:
		b.add_theme_stylebox_override(key,StyleBoxEmpty.new())
	b.pressed.connect(method)
	b.mouse_entered.connect(stage.queue_redraw)
	b.mouse_exited.connect(stage.queue_redraw)
	b.focus_entered.connect(stage.queue_redraw)
	b.focus_exited.connect(stage.queue_redraw)
	actions[id] = b
	stage.add_child(b)
	return b

func _update() -> void:
	weave.set_shader_parameter("tapestry",STORIES[selected])
	weave.set_shader_parameter("target",POINTS[selected]/720.0)
	for id: String in actions:
		var btn: Button = actions[id]
		if id.begins_with("spot") or id.begins_with("pin"):
			btn.visible = not detail and phase < 0.001
		btn.mouse_default_cursor_shape = CURSOR_ARROW if btn.disabled else CURSOR_POINTING_HAND
	actions.left.disabled = selected == 0
	actions.right.disabled = selected == pages.size()-1
	actions.back.visible = detail
	actions.toggle.accessibility_name = "К полотну" if detail else "Открыть сцену"
	stage.queue_redraw()
	overlay.queue_redraw()

func show_story(index: int) -> void:
	if index < 0 or index >= pages.size() or is_instance_valid(castle):
		return
	if detail and index != selected:
		phase = 0.48
	selected = index
	detail = true
	_update()
	actions.toggle.grab_focus()

func _toggle() -> void:
	if detail: _return_map()
	else: show_story(selected)

func _step(direction: int) -> void:
	var next := selected+direction
	if next < 0 or next >= pages.size():
		return
	if detail:
		show_story(next)
	else:
		selected = next
		_update()
		actions["tab%d"%selected].grab_focus()

func _return_map() -> void:
	detail = false
	_update()
	var target: Button = actions["tab%d"%selected]
	target.grab_focus()

func _glass() -> void:
	if is_instance_valid(castle):
		return
	var viewer := load("res://scripts/memory/memory_viewer.gd") as Script
	castle = viewer.new()
	stage.hide()
	castle.tree_exited.connect(_restore)
	add_child(castle)

func _restore() -> void:
	castle = null
	if is_queued_for_deletion() or not is_inside_tree():
		return
	stage.show()
	actions.glass.grab_focus.call_deferred()

func close() -> void:
	if is_instance_valid(castle):
		castle.close()
	elif detail:
		_return_map()
	else:
		queue_free()

func _input(event: InputEvent) -> void:
	if is_instance_valid(castle) or get_tree().paused:
		return
	if event is InputEventMouseButton and event.pressed:
		_focus = false
		stage.queue_redraw()
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	_focus = true
	match event.keycode:
		KEY_ESCAPE: close()
		KEY_LEFT, KEY_PAGEUP: _step(-1)
		KEY_RIGHT, KEY_PAGEDOWN: _step(1)
		KEY_TAB:
			var enabled: Array[Button] = []
			for b: Button in actions.values():
				if b.visible and not b.disabled and b.focus_mode != FOCUS_NONE:
					enabled.append(b)
			var pos := enabled.find(get_viewport().gui_get_focus_owner())
			enabled[posmod(pos + (-1 if event.shift_pressed else 1),enabled.size())].grab_focus()
		KEY_M: queue_free()
		_: return
	get_viewport().set_input_as_handled()
	stage.queue_redraw()

func _process(delta: float) -> void:
	if not stage.visible or not is_inside_tree():
		return
	_clock += delta
	var old := phase
	phase = move_toward(phase,1.0 if detail else 0.0,delta/(0.84 if detail else 0.62))
	weave.set_shader_parameter("phase",phase)
	weave.set_shader_parameter("breath",sin(_clock*1.7))
	if old != 0 and phase == 0: _update()
	overlay.queue_redraw()

func _map_ink() -> void:
	if phase > 0.32:
		return
	overlay.modulate.a = 1.0 - smoothstep(0.0,0.32,phase)
	var along := fmod(_clock*0.152,1.0)*_guide.get_baked_length()
	var p := _guide.sample_baked(along,true)
	for j in 20:
		var e := _guide.sample_baked(maxf(0,along-j*3.0),true)
		overlay.draw_circle(e,2.3,Color(1,0.87,0.46,0.55-j*0.026),true,-1,true)
	for r in 6:
		overlay.draw_circle(p,3+r*3,Color(1,0.73,0.22,0.08),true,-1,true)
	_star(overlay,p,7,Color("fff2be"))
	for i in 4:
		if i >= pages.size(): continue
		var hot: bool = actions["spot%d"%i].is_hovered() or actions["tab%d"%i].is_hovered() or (actions.has("pin%d"%i) and actions["pin%d"%i].is_hovered())
		var on := i==selected or hot
		var v: Vector2 = TAGS[i]
		var radius := 19.0 if on else 16.0
		if on:
			overlay.draw_arc(v,radius+4+sin(_clock*3)*1.2,0,TAU,44,Color("e3ae6790"),1.2,true)
		overlay.draw_circle(v,radius+2,Color("141015eb"),true,-1,true)
		overlay.draw_circle(v,radius,Color("663d21") if on else Color("1b1a18"),true,-1,true)
		overlay.draw_arc(v,radius,0,TAU,44,GOLD if on else BRASS,1.5,true)
		overlay.draw_string(TYPE.face(),v+Vector2(-19,6),PARTS[i],HORIZONTAL_ALIGNMENT_CENTER,38,18,BONE)
		if on: _star(overlay,v+Vector2(0,radius+3),5,GOLD)

func _star(where: Control, at: Vector2, radius: float, ink: Color) -> void:
	var verts := PackedVector2Array()
	for j in 8:
		verts.append(at+Vector2.from_angle(j*PI/4.0)*radius*(1.0 if j%2==0 else 0.36))
	where.draw_colored_polygon(verts,ink)

func _text(value: String, x: float, y: float, width: float, pt: int, color: Color, italic := false) -> void:
	var font := TYPE.face(false,italic)
	var actual := pt
	while actual > 15 and font.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,actual).x > width:
		actual -= 1
	stage.draw_string(font,Vector2(x-width/2,y),value,HORIZONTAL_ALIGNMENT_CENTER,width,actual,color)

func _rule(y: float, span: float) -> void:
	for side in [-1,1]:
		for j in 22:
			var i := j/22.0
			stage.draw_line(Vector2(1000+side*(10+i*span),y),Vector2(1000+side*(10+(j+1)/22.0*span),y),Color(GOLD,(1.0-i)*0.73),1)
	_star(stage,Vector2(1000,y),5,GOLD)

func _panel() -> void:
	var page: Dictionary = pages[selected]
	stage.draw_rect(Rect2(720,0,560,720),INK)
	var sky: Texture2D = HORIZONS[selected]
	var src := Rect2(0,sky.get_height()*0.08,sky.get_width(),sky.get_width()*0.36)
	stage.draw_texture_rect_region(sky,Rect2(720,65,560,202),src)
	for row in 202:
		var alpha := 0.12 + 0.88*smoothstep(72,193,row)
		stage.draw_rect(Rect2(720,65+row,560,1),Color(INK,alpha))
	for i in 3:
		stage.draw_line(Vector2(721+i*3,0),Vector2(721+i*3,720),[BRASS,GOLD,BRASS][i])
	for y in [6,64,654,714]:
		stage.draw_line(Vector2(728,y),Vector2(1272,y),BRASS)
	for y in [64,235,475,654]:
		_star(stage,Vector2(724,y),7,GOLD)
	_text("Полотно судеб",886,46,298,36,BONE)
	_text("Витраж I  ·  %d/24"%_castle_count,1127,43,175,21,GOLD)
	_text("×",1245,46,39,35,BONE)
	_rule(232,187)
	stage.draw_circle(Vector2(1000,232),21,Color("141718"),true,-1,true)
	stage.draw_arc(Vector2(1000,232),21,0,TAU,48,GOLD,1.1,true)
	_text(PARTS[selected],1000,240,36,21,GOLD)
	_text(String(page.place).to_upper(),1000,286,504,20,GOLD)
	_text(page.title,1000,337,510,46,BONE)
	_rule(357,194)
	var lines := _wrap(page.text,23,495)
	var y := 411.0 - (lines.size()-1)*13.0
	for s in lines:
		_text(s,1000,y,499,23,Color("e1d7c7"))
		y += 27.0
	stage.draw_rect(Rect2(752,466,496,73),Color("b7844511"))
	_rule(466,238)
	_text(page.note,1000,494,480,24,GOLD,true)
	_text(page.fact,1000,524,480,21,BONE)
	_rule(539,238)
	for i in 4: _arch(i)
	_text("‹",778,608,40,49,GOLD if selected>0 else BRASS)
	_text("›",1221,608,40,49,GOLD if selected<pages.size()-1 else BRASS)
	_text("К полотну" if detail else "Открыть сцену",907,694,289,25,GOLD)
	_star(stage,Vector2(1075,685),4,BRASS)
	_text("К столу",1168,694,160,24,BONE)
	for key: String in actions:
		var b: Button = actions[key]
		if b.focus_mode == FOCUS_NONE or not b.visible or b.disabled:
			continue
		if b.is_hovered() or (_focus and b.has_focus()):
			var area := b.get_rect().grow(-2)
			stage.draw_rect(area,Color("ebb85b15"))
			stage.draw_line(Vector2(area.position.x+7,area.end.y-2),area.end-Vector2(7,2),GOLD,2)

func _wrap(text: String, point: int, max_width: float) -> Array[String]:
	var lines: Array[String] = []
	var current := ""
	for word in text.split(" "):
		var trial := current + " " + word if current != "" else word
		if TYPE.face().get_string_size(trial,HORIZONTAL_ALIGNMENT_LEFT,-1,point).x>max_width:
			lines.append(current)
			current = word
		else:
			current = trial
	lines.append(current)
	return lines

func _arch(i: int) -> void:
	var lit := i == selected
	var open := i < pages.size()
	var base := Vector2(865+i*90,634 if lit else 641)
	var poly := PackedVector2Array()
	var uv := PackedVector2Array()
	for v: Vector2 in [Vector2(-33,0),Vector2(-33,-53),Vector2(-30,-65),Vector2(-23,-73),Vector2(-12,-81),Vector2(0,-85),Vector2(12,-81),Vector2(23,-73),Vector2(30,-65),Vector2(33,-53),Vector2(33,0)]:
		poly.append(base+v)
		uv.append(Vector2(0.5+v.x/93.0,0.965+v.y/93.0))
	if open:
		stage.draw_colored_polygon(poly,Color.WHITE if lit else Color("b8b0a2"),uv,STORIES[i])
	else:
		stage.draw_colored_polygon(poly,Color("1a1919"))
		var p := base-Vector2(0,37)
		stage.draw_arc(p-Vector2(0,5),7,PI,TAU,16,BRASS,2,true)
		stage.draw_rect(Rect2(p-Vector2(10,5),Vector2(20,16)),BRASS)
		stage.draw_circle(p+Vector2(0,1),2.5,INK)
	poly.append(poly[0])
	stage.draw_polyline(poly,GOLD if lit else BRASS,2.2 if lit else 1.0,true)
	if lit:
		stage.draw_line(base+Vector2(-33,7),base+Vector2(33,7),GOLD,1.5)
		_star(stage,base+Vector2(0,7),5,GOLD)
