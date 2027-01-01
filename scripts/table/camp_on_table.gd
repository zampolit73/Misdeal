extends Control
## Controls and labels for the relief on the dealer's table.
signal action_requested(action: String)
const CENTERS := [222., 640., 1058.]
const TITLES := ["ПЕРЕДОХНУТЬ", "ТРЕНИРОВКА", "ТЁМНЫЙ ОБРЯД"]
const CAPTIONS := ["ОТДОХНУТЬ", "ТРЕНИРОВАТЬ", "ПРОВЕСТИ ОБРЯД"]
const BRASS := Color("bb9058")
const HONEY := Color("ffda8a")
const BONE := Color("f7e7cc")
const FAWN := Color("d7c7b3")
const BLOOD := Color("ff9077")
const LEAF := Color("c2e19d")
var action_buttons: Array[Button] = []
var message: Label
var current := -1
var pupil := 0
var model: Dictionary
var normal: Font
var bold: Font
var ink := Control.new()
var stamp := Button.new()
var scene_title: String
var clock := 0.
var heat := Vector3(1, 0, 0)
var switched := 0.
var changed := -3.
var sealed := -1.
var receipt := ""
var controls: Array[Button] = []
var description := Label.new()


func build(title: String, data: Dictionary, face: Font, strong: Font) -> void:
	name = "CampRest"
	mouse_filter = MOUSE_FILTER_IGNORE
	size = Vector2(1280, 720)
	normal = face
	bold = strong
	scene_title = title
	model = data
	pupil = model.trainee
	ink.size = size
	ink.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(ink)
	ink.draw.connect(_paint)
	for i in 3:
		var b := _target("Action"+str(i), Rect2(CENTERS[i]-208., 485., 416., 161.), TITLES[i])
		action_buttons.append(b)
		b.disabled = (i == 1 and model.training.is_empty()) or (i == 2 and not model.rite.is_empty())
		b.focus_mode = FOCUS_NONE if b.disabled else FOCUS_ALL
		b.mouse_entered.connect(_hover.bind(i))
		b.focus_entered.connect(_focus.bind(i))
		b.pressed.connect(_claim.bind(i))
		b.gui_input.connect(_key.bind(i))
		var gap := 242.
		var box := Rect2(640.+(i-1)*gap-.5*gap, 245., gap, 240.)
		var area := _target("Piece"+str(i), box, TITLES[i])
		area.disabled = b.disabled
		if b.disabled:
			b.mouse_default_cursor_shape = CURSOR_ARROW
			area.mouse_default_cursor_shape = CURSOR_ARROW
		area.mouse_entered.connect(_hover.bind(i))
		area.pressed.connect(_claim.bind(i))
	controls.append(_switcher(-1, Rect2(452, 518, 47, 43)))
	controls.append(_switcher(1, Rect2(781, 518, 47, 43)))
	stamp.name = "Confirm"
	add_child(stamp)
	_clear_button(stamp, Rect2(488, 656, 304, 52))
	stamp.pressed.connect(func(): _claim(current))
	description.mouse_filter = MOUSE_FILTER_IGNORE
	description.position = Vector2(869, 572)
	description.size = Vector2(378, 73)
	description.add_theme_font_override("font", normal)
	description.add_theme_color_override("font_color", BONE)
	description.add_theme_constant_override("line_spacing", 0)
	description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	description.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	description.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	description.text = model.effect
	add_child(description)
	var pt := 19
	while pt > 14 and normal.get_multiline_string_size(description.text, HORIZONTAL_ALIGNMENT_CENTER, 372., pt).y > 73.:
		pt -= 1
	description.add_theme_font_size_override("font_size", pt)
	message = Label.new()
	message.position = Vector2(15, 660)
	message.size = Vector2(450, 47)
	message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	message.mouse_filter = MOUSE_FILTER_IGNORE
	message.add_theme_font_size_override("font_size", 16)
	message.add_theme_font_override("font", normal)
	message.add_theme_color_override("font_color", BLOOD)
	add_child(message)
	action_buttons[0].accessibility_description = _health_text()
	action_buttons[2].accessibility_description = model.relic+" "+model.cost+" "+model.effect+" "+model.rite
	_refresh_pupil()
	for i in 3:
		var b := action_buttons[i]
		for direction in [-1, 1]:
			var other: int = posmod(i+direction, 3)
			while action_buttons[other].disabled:
				other = posmod(other+direction, 3)
			if direction == 1:
				b.focus_neighbor_right = b.get_path_to(action_buttons[other])
			else:
				b.focus_neighbor_left = b.get_path_to(action_buttons[other])
	action_buttons[0].grab_focus()
	_focus(0)


func _target(key: String, area: Rect2, caption: String) -> Button:
	var b := Button.new()
	b.name = key
	add_child(b)
	_clear_button(b, area)
	b.accessibility_name = caption
	return b


func _clear_button(b: Button, area: Rect2) -> void:
	b.flat = true
	b.position = area.position
	b.size = area.size
	b.focus_mode = FOCUS_NONE
	b.mouse_default_cursor_shape = CURSOR_POINTING_HAND
	for state in ["normal", "hover", "focus", "pressed", "disabled", "hover_pressed"]:
		b.add_theme_stylebox_override(state, StyleBoxEmpty.new())


func _health_text() -> String:
	var rows := PackedStringArray()
	for r: Array in model.rest:
		rows.append("%s  %s → %s / %s HP" % r)
	return "\n".join(rows)


func _switcher(step: int, area: Rect2) -> Button:
	var b := _target("Next" if step == 1 else "Previous", area, "Следующий герой" if step == 1 else "Предыдущий герой")
	b.visible = model.training.size() > 1
	b.pressed.connect(_cycle.bind(step))
	b.mouse_entered.connect(_hover.bind(1))
	return b


func _key(event: InputEvent, i: int) -> void:
	if i == 1 and (event.is_action_pressed("ui_up") or event.is_action_pressed("ui_down")):
		_cycle(1 if event.is_action_pressed("ui_down") else -1)
		accept_event()


func _cycle(step: int) -> void:
	if modulate.a < 0.66 or sealed >= 0. or model.training.is_empty(): return
	pupil = posmod(pupil+step, model.training.size())
	_hover(1)
	_refresh_pupil()
	changed = clock


func _refresh_pupil() -> void:
	if model.training.is_empty():
		action_buttons[1].accessibility_description = "Развитие исчерпано"
		return
	var skill: Dictionary = model.training[pupil]
	action_buttons[1].tooltip_text = skill.details
	action_buttons[1].accessibility_description = skill.hero+" · "+skill.title+" · "+skill.details


func _hover(i: int) -> void:
	if sealed < 0. and not action_buttons[i].disabled:
		action_buttons[i].grab_focus()
		_focus(i)


func _focus(i: int) -> void:
	if sealed >= 0. or current == i: return
	current = i
	switched = clock
	stamp.accessibility_name = CAPTIONS[i]


func _claim(i: int) -> void:
	if modulate.a < 0.66 or sealed >= 0. or i < 0 or action_buttons[i].disabled: return
	_focus(i)
	sealed = clock
	var event := "rest" if i == 0 else "rite"
	if i == 1: event = "upgrade/"+str(model.training[pupil].role)
	action_requested.emit(event)
	if receipt.is_empty():
		sealed = -1.


func _process(delta: float) -> void:
	clock += delta
	for i in 3:
		heat[i] = move_toward(heat[i], 1. if i == current else 0., delta*4.6)
	ink.queue_redraw()


func _line(a: Vector2, b: Vector2, c: Color, w := 1.) -> void:
	ink.draw_line(a, b, c, w, true)


func _rule(x: float, x2: float, y: float, clr: Color, w := 1.) -> void:
	_line(Vector2(x, y), Vector2(x2, y), clr, w)


func _rhombus(at: Vector2, r: float, c: Color) -> void:
	ink.draw_colored_polygon(PackedVector2Array([at+Vector2(0, -r), at+Vector2(.8*r, 0), at+Vector2(0, r), at-Vector2(.8*r, 0)]), c)


func _plate(cx: float, y: float, w: float, h: float, cut: float, fill: Color, outline: Color) -> void:
	var a := cx-w*.5
	var b := cx+w*.5
	var pts := PackedVector2Array([Vector2(a+cut, y), Vector2(b-cut, y), Vector2(b, y+cut), Vector2(b, y+h-cut), Vector2(b-cut, y+h), Vector2(a+cut, y+h), Vector2(a, y+h-cut), Vector2(a, y+cut)])
	ink.draw_colored_polygon(pts, fill)
	pts.append(pts[0])
	ink.draw_polyline(pts, outline, 1.3, true)


func _type(value: String, cx: float, baseline: float, pt: int, c: Color, w: float, strong := false) -> void:
	var f := bold if strong else normal
	while pt > 13 and f.get_string_size(value, HORIZONTAL_ALIGNMENT_LEFT, -1, pt).x > w:
		pt -= 1
	var at := Vector2(roundf(cx-w*.5), roundf(baseline))
	ink.draw_string(f, at+Vector2(1, 2), value, HORIZONTAL_ALIGNMENT_CENTER, w, pt, Color(0, 0, 0, .94))
	ink.draw_string(f, at, value, HORIZONTAL_ALIGNMENT_CENTER, w, pt, c)


func _paint() -> void:
	# Split top rail to leave the face of the actual dealer entirely visible.
	_plate(208, 10, 394, 66, 12, Color("120f0eef"), Color(BRASS, .79))
	_type(scene_title, 208, 38, 24, BONE, 353, true)
	_type(("XII   ·   " if model.night else "IV   ·   ")+model.status, 208, 64, 18, FAWN, 376)
	_plate(1068, 10, 404, 44, 12, Color("120e0eea"), Color(BRASS, .74))
	_type(model.build, 1068, 38, 18, FAWN, 382)
	for j in 26:
		_rule(0, 1280, 458+j, Color(.03, .015, .01, .66*j/26.), 1.1)
	ink.draw_rect(Rect2(0, 484, 1280, 236), Color(.044, .025, .022, .94))
	for i in 3:
		var cx: float = CENTERS[i]
		var active := heat[i]
		var accent := BRASS.lerp(HONEY, active)
		var shade: Color = [Color("452611"), Color("273326"), Color("45181d")][i]
		_plate(cx, 486, 404, 161, 13, Color(shade.darkened(.59), .94), Color(accent, .42+.55*active))
		_plate(cx, 490, 396, 153, 11, Color.TRANSPARENT, Color(accent, .18+.30*active))
		if active > 0.:
			for j in 22:
				_rule(cx-164+j*2, cx+164-j*2, 490+j, Color(accent, .14*active*(1.-j/22.)))
		_type(TITLES[i], cx, 514, 24, HONEY if current == i else BONE, 333, true)
		var tab := Vector2(cx, 486.-active*3.)
		_rhombus(tab, 11.+3.*active, accent)
		_rhombus(tab, 9.+2.*active, Color("35180e"))
		_rhombus(tab, 4.+2.*active, HONEY if current == i else BRASS)
		if current == i:
			var rr := 12.+3.*sin(clock*4.)
			ink.draw_arc(tab, rr, 0., TAU, 30, Color(HONEY, .45), 1., true)
	_body()
	_rule(24, 1256, 651, Color(BRASS, .52))
	var stamp_color := Color("a64327") if stamp.is_hovered() else Color("752620")
	_plate(640, 657, 308, 49, 16, stamp_color.darkened(.28), BRASS)
	_plate(640, 661, 298, 41, 13, stamp_color, HONEY)
	for side in [-1, 1]:
		_rhombus(Vector2(640+side*125, 681), 6., HONEY)
		_rhombus(Vector2(640+side*125, 681), 3.5, Color("531910"))
	_type("ВЫБРАНО" if sealed >= 0. else CAPTIONS[maxi(current, 0)], 640, 689, 22, BONE, 230, true)
	if message.text.is_empty():
		_type("Можно выбрать одно действие", 243, 688, 18, FAWN, 462)
	_type("← →   Выбор      ↑ ↓   Герой      Enter   Подтвердить", 1035, 688, 17, FAWN, 451)
	if not receipt.is_empty():
		var rise := 1.-pow(1.-clampf((clock-sealed)*4.2, 0., 1.), 3.)
		var y := 392.+24.*(1.-rise)
		_plate(640, y, 666, 67, 17, Color(.065, .039, .032, .97), BRASS)
		_plate(640, y+4, 656, 59, 14, Color.TRANSPARENT, Color(BRASS, .58))
		for side in [-1, 1]:
			_rhombus(Vector2(640+side*298, y+34), 7., HONEY)
		_type(receipt, 640, y+42, 26, HONEY, 568, true)


func _body() -> void:
	_type("До %d%% макс. HP каждому герою" % model.fraction, 222, 546, 19, FAWN, 364)
	var y: float = 574.0 + (3 - model.rest.size()) * 13.5
	for row: Array in model.rest:
		_type(row[0], 120, y, 19, BONE, 116)
		_type(row[1], 214, y, 19, BONE, 66)
		_type("→", 258, y, 20, BRASS, 30)
		_type(row[2], 304, y, 20, LEAF if row[1] != row[2] else FAWN, 64, true)
		_type("/ "+row[3], 365, y, 17, FAWN, 65)
		y += 27.
	if not model.training.is_empty():
		var s: Dictionary = model.training[pupil]
		for i in 2:
			if not controls[i].visible: continue
			var sign_x := 1. if i == 1 else -1.
			var start := Vector2(640+sign_x*164, 538)
			var tint := HONEY if controls[i].is_hovered() else BRASS
			_line(start-Vector2(8*sign_x, 8), start, tint, 2.)
			_line(start-Vector2(8*sign_x, -8), start, tint, 2.)
		_type(s.hero+"  ·  "+s.title, 640, 545, 18, HONEY.lerp(Color.WHITE, maxf(0., 1.-(clock-changed)*3.)), 272, true)
		var step := minf(27., 87./s.rows.size()) if s.rows.size() > 0 else 31.
		y = 601.-(s.rows.size()-1)*step*.5
		for row: Array in s.rows:
			_type(row[0], 538, y, 19, BONE, 144)
			_type(row[1], 654, y, 19, BONE, 80)
			_type("→", 706, y, 20, BRASS, 29)
			_type(row[2], 766, y, 20, LEAF if row[3] else BLOOD, 90, true)
			y += step
	else:
		_type("Развитие исчерпано", 640, 561, 19, FAWN, 350)
	_type(model.relic, 1058, 545, 19, HONEY, 350, true)
	_type(model.cost if model.rite.is_empty() else model.rite, 1058, 568, 19, BLOOD, 358, true)
