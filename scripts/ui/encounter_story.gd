extends Control
## B+D for live table rituals and illustrated road encounters. The controller's own
## labels, accessibility, button metadata, pricing and readers remain authoritative.
const TYPE := preload("res://scripts/ui/misdeal_typography.gd")
const GOLD := Color("d7a667")
var choices: Node
var ritual: Node
var road := false
var voice: Label
var body: Label
var heading: Label
var pool: GradientTexture2D
var fields := Rect2()
var spread := Rect2()
var border := Rect2()
var voice_y := 0.0
var copy_y := 0.0
var rule_y := 0.0
var age := 0.0
var settled := false
var fade := 0.0
var attention := 0.0
var keyboard := false
var shade_top := 0.0
var title_size := 0.0


static func present(surface: Control, presentation: Node, title: Label, line: Label, description: Label,
		readouts: Array[Label], owner_ritual: Node = null) -> bool:
	var story := new()
	if story._mount(surface, presentation, title, line, description, readouts, owner_ritual):
		return true
	story.free()
	return false


func _mount(surface: Control, presentation: Node, title: Label, line: Label, description: Label,
		readouts: Array[Label], owner_ritual: Node = null) -> bool:
	ritual = owner_ritual
	road = ritual == null
	choices = presentation
	var last_metric := 0.0
	var strip := surface.get_node("EventStats") as Control
	for value in readouts:
		var drawn := _width(value.get_theme_font("font"), value.text, value.get_theme_font_size("font_size"))
		last_metric = maxf(last_metric, value.position.x + drawn)
	var start := maxf(745.0, last_metric + 14.0)
	var area := 1156.0 - start
	# A debt or a held card can occupy the right end of the strip.
	# Give the title its own space instead of hiding a condition.
	var separate := _width(TYPE.face(true), title.text, 17) > area - 60.0
	if separate:
		start = 745.0 if road else 64.0
		area = 411.0 if road else 354.0
	var pt := 20
	while pt > 17 and _width(TYPE.face(true), title.text, pt) > area - 60.0:
		pt -= 1
	title_size = _width(TYPE.face(true), title.text, pt)
	if title_size > area - 60.0:
		return false
	name = "EncounterStory"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	process_priority = 4
	z_index = strip.z_index + 1
	surface.add_child(self)
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	heading = _new_line(TYPE.face(true), Color("ffe0a1"), 0)
	voice = _new_line(TYPE.face(false, true), TYPE.WIZARD_INK, 2)
	body = _new_line(TYPE.face(), Color("f5e8d0"), 2)
	var x := 119.0 if road else 64.0
	var w := (613.0 if not line.text.is_empty() else 528.0) if road else 354.0
	var limit := 104.0 if road else 248.0
	var text_h := 0.0
	var gap := (15.0 if road else 31.0) if not line.text.is_empty() else 0.0
	for step in 4:
		if not _typeset(voice, line.text, w, TYPE.WIZARD_SIZE - step) or not _typeset(body, description.text, w, 20 - step):
			text_h = INF
			continue
		text_h = (voice.size.y if voice.visible else 0.0) + body.size.y + gap
		if text_h <= limit:
			break
	if text_h > limit:
		hide()
		surface.remove_child(self)
		return false
	# Keep the original labels and reader intact until the replacement fits.
	for source in [title, line, description]:
		source.hide()
	surface.get_node("EventHeader").hide()
	if road:
		strip.position.y = 6
		for value in readouts:
			value.position.y = 10
	shade_top = strip.get_rect().end.y + 1.0
	border = Rect2(start, strip.position.y + 1, area, strip.size.y - 2)
	if separate:
		border.position.y = 55 if road else 38
	heading.add_theme_font_size_override("font_size", pt)
	heading.text = title.text
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	heading.position = border.position
	heading.size = border.size
	var y := roundf((99.0 if road else 194.0) - text_h * 0.5)
	fields = Rect2(x, y, w, text_h)
	voice_y = y
	rule_y = y + voice.size.y + gap * 0.50
	copy_y = y + (voice.size.y if voice.visible else 0.0) + gap
	voice.position = Vector2(x, voice_y)
	body.position = Vector2(x, copy_y)
	spread = fields.grow_individual(190, 70, 170, 76) if road else fields.grow_individual(134, 111, 99, 109)
	var read := presentation.get("_reader_button") as Button
	if read.visible:
		read.position = Vector2(997, 100) if road else Vector2(x, fields.end.y + 9)
	pool = GradientTexture2D.new()
	pool.width = 416
	pool.height = 256
	pool.fill = GradientTexture2D.FILL_RADIAL
	pool.fill_from = Vector2(0.5, 0.5)
	pool.fill_to = Vector2(1, 0.5)
	pool.gradient = Gradient.new()
	pool.gradient.offsets = PackedFloat32Array([0.0, 0.49, 0.68, 0.84, 1.0])
	pool.gradient.colors = PackedColorArray([Color("0d0605e6"), Color("0c0708df"), Color("0b0606b4"), Color("0b06064c"), Color("08050800")])
	_update(0.0)
	return true


func _new_line(face: Font, color: Color, spacing: int) -> Label:
	var item := Label.new()
	item.mouse_filter = Control.MOUSE_FILTER_IGNORE
	item.add_theme_font_override("font", face)
	item.add_theme_color_override("font_color", color)
	item.add_theme_constant_override("line_spacing", spacing)
	item.add_theme_color_override("font_shadow_color", Color("090302eb"))
	item.add_theme_constant_override("shadow_offset_y", 1)
	item.add_theme_constant_override("shadow_outline_size", 3)
	item.clip_text = true
	add_child(item)
	return item


func _width(face: Font, value: String, pt: int) -> float:
	return face.get_string_size(value, HORIZONTAL_ALIGNMENT_LEFT, -1, pt).x

# Balance words within each authored paragraph, preferring a pause at a
# sentence boundary. Keep Russian one-letter prepositions with their noun.
func _flow(value: String, face: Font, pt: int, width: float) -> String:
	var result := PackedStringArray()
	for paragraph in value.split("\n"):
		var words := paragraph.split(" ", false)
		var n := words.size()
		if n == 0:
			continue
		var cost: Array[float] = []
		var ends: Array[int] = []
		cost.resize(n + 1)
		ends.resize(n)
		cost[n] = 0
		for i in range(n - 1, -1, -1):
			cost[i] = INF
			var part := ""
			for j in range(i, n):
				part += (" " if j > i else "") + words[j]
				var remaining := width - _width(face, part, pt)
				if remaining < 0 and i != j:
					break
				var score := cost[j + 1] + remaining * remaining + width * width * 0.75
				if j < n - 1:
					if words[j].length() == 1 or words[j].to_lower() in ["из", "на", "не", "за", "об", "по", "под", "или"]:
						score += width * width * 0.70
					if words[j].right(1) in [".", "?", "!", ":", "…"]:
						score -= width * width * 0.14
					if words[j + 1] == "—":
						score += width * width * 0.3
				if score < cost[i]:
					cost[i] = score
					ends[i] = j + 1
		var at := 0
		while at < n:
			result.append(" ".join(words.slice(at, ends[at])))
			at = ends[at]
	return "\n".join(result)


func _typeset(item: Label, value: String, width: float, point: int) -> bool:
	item.add_theme_font_size_override("font_size", point)
	item.text = _flow(value, item.get_theme_font("font"), point, width - 2.0)
	item.visible = not item.text.is_empty()
	if not item.visible:
		item.size = Vector2(width, 0)
		return true
	for row in item.text.split("\n"):
		if _width(item.get_theme_font("font"), row, point) > width:
			return false
	var h := (item.get_line_height() + item.get_theme_constant("line_spacing")) * (item.text.count("\n") + 1)
	item.size = Vector2(width, h)
	return true


func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and not event.relative.is_zero_approx():
		keyboard = false
	if event is InputEventKey and event.pressed and event.keycode in [KEY_LEFT, KEY_RIGHT, KEY_TAB]:
		keyboard = true


func _process(delta: float) -> void:
	if visible:
		_update(delta)


func _update(delta: float) -> void:
	# The spoken line follows the first sweep of the dealing hand.
	age = age + delta if road else float(ritual.age)
	var after := -1.0 if road else float(ritual.after)
	fade = 1.0 - smoothstep(0.0, 0.23, after)
	if fade <= 0:
		hide()
		set_process_input(false)
		set_process(false)
		return
	var reading := is_instance_valid(choices.get("_active_reader"))
	var hover := is_instance_valid(choices.get("_hovered"))
	var navigated: bool = keyboard and get_viewport().gui_get_focus_owner() in choices.get("_cards")
	var previous := attention
	attention = move_toward(attention, 1.0 if (hover or navigated) and not reading else 0.0, delta * 4.35)
	# No new drawing commands once the fade and rule have settled.
	if settled and after < 0.0 and is_equal_approx(attention, previous):
		return
	settled = age >= 1.0
	var luminance := fade * (1.0 - 0.235 * smoothstep(0, 1, attention))
	var speech := smoothstep(0.10 if road else 0.19, 0.50 if road else 0.64, age)
	var wait := (0.29 if voice.visible else 0.06) if road else 0.50
	var writing := smoothstep(wait, wait + 0.42, age)
	heading.modulate.a = fade * smoothstep(0.0, 0.30, age)
	voice.modulate.a = luminance * speech
	body.modulate.a = luminance * writing
	voice.position.y = voice_y + roundf(5.0 * (1.0 - speech))
	body.position.y = copy_y + roundf(5.0 * (1.0 - writing))
	queue_redraw()


func _lozenge(p: Vector2, h: float, tint: Color) -> void:
	var x := Vector2(h * 0.65, 0)
	var y := Vector2(0, h)
	draw_colored_polygon(PackedVector2Array([p - y, p + x, p + y, p - x]), tint)


func _draw() -> void:
	var ink := smoothstep(0.0, 0.3, age) * fade
	var anchor := border.get_center()
	# Keep the resource strip and the interaction row outside the vignette.
	var low := shade_top
	var start := maxf(low, spread.position.y)
	var high := minf(167.0 if road else 376.0, spread.end.y)
	for y in range(int(start), ceili(high), 3):
		var bh := minf(3.0, high - y)
		var roll := smoothstep(low, low + 22.0, y) * (1.0 - smoothstep(high - 25.0, high, y))
		var crop := Rect2(0, (y - spread.position.y) / spread.size.y * pool.height, pool.width, bh / spread.size.y * pool.height)
		var strip := Rect2(spread.position.x, y, spread.size.x, bh)
		draw_texture_rect_region(pool, strip, crop, Color(1, 1, 1, ink * roll * (1.0 - 0.09 * attention)))
	for side in [-1, 1]:
		var pos := anchor + Vector2(side * (title_size * 0.5 + 19), 0)
		_lozenge(pos, 4.3, Color("d8a85f", ink))
		_lozenge(pos, 2.0, Color("572817", ink))
		draw_line(pos + Vector2(side * 4.0, 0), pos + Vector2(side * 11.0, 0), Color("bb844b", ink * 0.67), 0.90, true)
	if voice.visible and not road:
		var strength := voice.modulate.a
		var center := Vector2(fields.position.x + fields.size.x * 0.5, roundf(rule_y))
		var reveal := smoothstep(0.27, 0.76, age)
		for side in [-1, 1]:
			for i in 30:
				var x := float(i) * 5
				var p := center + Vector2(side * (11 + x), 0)
				var opacity := (1.0 - i / 30.0) * smoothstep(float(i) / 30.0, float(i + 1) / 30.0, reveal)
				draw_line(p, p + Vector2(side * 5, 0), Color("c98b48", opacity * strength), 1.0)
			_lozenge(center + Vector2(side * 8, 0), 2, Color(GOLD, strength))
		_lozenge(center, 5.7, Color(GOLD, strength))
		_lozenge(center, 2.9, Color("641915", strength))
