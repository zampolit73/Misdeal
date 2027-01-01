extends CanvasLayer
## Only read the current offer. Selection and inspection stay on the live buttons.
const UI := preload("res://scripts/ui/unified_card_skin.gd")
const NORTH := preload("res://scripts/table/chapel_stakes.gd")
const SOUTH := preload("res://scripts/table/chapel_road_stakes.gd")
const BOUNDS := Vector2(368, 232)
const SINGLE_HINT := "ПКМ ПО КАРТЕ — ЧИТАТЬ ПОДРОБНЕЕ"
const PAIR_HINT := "SHIFT — СРАВНИТЬ   ·   ПКМ — ПОДРОБНЕЕ"

var _table: Control
var _hint: Label
var _offers: Array[Button]
var _hovered: Button
var _keyboard := false
var _dealing := false
var compare := false
var slips: Array[Slip] = []

# Attach once to the reusable Act I table or to Act II's per-deal screen.
static func attach(table: Control, parent: Control, offers: Array[Button], hint: Label) -> void:
	if offers.is_empty() or not offers[0].has_node("PrintedOfferRule"):
		return
	var reader := new()
	reader.name = "ChapelReader"
	reader.layer = 3
	parent.add_child(reader)
	reader._table = table
	reader._hint = hint
	reader._offers = offers.duplicate()
	reader._dealing = offers[0].disabled
	for i in offers.size():
		var b := offers[i]
		var slip := Slip.new()
		slip.name = "Reading" + str(i)
		reader.add_child(slip)
		slip.prepare(b, table)
		reader.slips.append(slip)
		b.mouse_entered.connect(reader._enter.bind(b))
		b.mouse_exited.connect(reader._leave.bind(b))
		b.focus_entered.connect(reader._focus)
		b.gui_input.connect(reader._card_input.bind(b))
		if b.is_hovered():
			reader._enter(b)

func _enter(b: Button) -> void:
	_hovered = b
	_keyboard = false

func _leave(b: Button) -> void:
	if _hovered == b:
		_hovered = null

func _focus() -> void:
	# Act II focuses the first button in the same callback that enables it.
	# Keep that default for Enter without opening a slip on every deal.
	if not _dealing:
		_keyboard = true

func _card_input(event: InputEvent, b: Button) -> void:
	if event is InputEventMouseMotion and b.is_hovered():
		_enter(b)
	elif event is InputEventScreenTouch and event.pressed and not b.disabled and _ready_to_read():
		# Never swallow the tap or synthesize a second click.
		_keyboard = true
		b.grab_focus()

func _ready_to_read() -> bool:
	if not _table.is_visible_in_tree() or get_tree().paused:
		return false
	if _table.has_method("can_open_table_modal"):
		return _table.can_open_table_modal()
	return not _table.has_table_modal()

func _input(event: InputEvent) -> void:
	if event is InputEventKey and not event.echo:
		if event.keycode == KEY_SHIFT or event.physical_keycode == KEY_SHIFT:
			compare = event.pressed and _ready_to_read()
		elif event.pressed and event.keycode in [KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_DOWN, KEY_ENTER, KEY_SPACE, KEY_I]:
			_keyboard = true
	elif event is InputEventJoypadButton and event.pressed:
		_keyboard = true

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_PAUSED:
		compare = false
		_keyboard = false
		_hovered = null
		for slip in slips:
			slip.conceal()

func _process(_delta: float) -> void:
	if _dealing and not _offers[0].disabled:
		_dealing = false
	var blocked := not _ready_to_read()
	if blocked:
		compare = false
	var focused := get_viewport().gui_get_focus_owner()
	var target: Control = focused if _keyboard else _hovered
	var pair := _offers.size() == 2 and _offers[1].visible
	var prompt := PAIR_HINT if pair else SINGLE_HINT
	if _hint.text != prompt:
		_hint.text = prompt
	for i in _offers.size():
		var b := _offers[i]
		if blocked or b.disabled or not b.is_visible_in_tree():
			slips[i].conceal()
		else:
			slips[i].present(compare or b == target, i, pair)

class Slip extends TextureRect:
	const STOCK := preload("res://assets/pixel/ui/chapel_v23/face.webp")
	const ICONS := {
		"gold": preload("res://assets/ui/table_hud_d/gold.png"),
		"relics": preload("res://assets/ui/table_hud_d/relics.png"),
		"upgrades": preload("res://assets/ui/table_hud_d/upgrades.png"),
		"party": preload("res://assets/ui/table_hud_d/party.png"),
	}
	const INK := Color("fff0d4")
	const GOLD := Color("e6be84")
	var source: Button
	var table: Control
	var heading: Label
	var rank: Label
	var copy: Label
	var terms: Control
	var shown := false
	var move: Tween
	var home: Vector2
	var _card_id := ""
	var _rim := StyleBoxFlat.new()
	var _lining := StyleBoxFlat.new()

	func prepare(b: Button, host: Control) -> void:
		source = b
		table = host
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		UI.place(self, Rect2(Vector2.ZERO, BOUNDS))
		_rim.set_corner_radius_all(5)
		_rim.set_border_width_all(1)
		_rim.border_color = Color("bc925e")
		_rim.bg_color = Color("171211")
		_rim.shadow_color = Color("080504c0")
		_rim.shadow_size = 10
		_rim.shadow_offset = Vector2(0, 5)
		_lining.draw_center = false
		_lining.set_border_width_all(1)
		_lining.border_color = Color("ae895285")
		_lining.set_corner_radius_all(3)
		heading = UI.label(self, "Heading", "", Rect2(17, 14, 334, 27), 17, Color("f0d298"), true)
		terms = Control.new()
		terms.name = "Terms"
		add_child(terms)
		UI.place(terms, Rect2(20, 44, 328, 80))
		copy = UI.label(self, "Copy", "", Rect2(20, 139, 328, 52), 20, Color("ebdec8"), true)
		copy.add_theme_constant_override("line_spacing", -1)
		rank = UI.label(self, "Rank", "", Rect2(14, 192, 340, 26), 18, GOLD, true)
		hide()
		modulate.a = 0.0

	func _draw() -> void:
		draw_style_box(_rim, Rect2(Vector2.ZERO, size))
		draw_texture_rect_region(STOCK, Rect2(1, 1, 366, 230), Rect2(36, 46, 350, 564))
		draw_style_box(_lining, Rect2(5, 5, 358, 222))
		var tint := Color("d2a864")
		for side in [-1, 1]:
			var at := Vector2(184 + side * 11, 131)
			draw_line(at, at + Vector2(side * 124, 0), Color("ba955781"))
		draw_colored_polygon(PackedVector2Array([Vector2(180, 131), Vector2(184, 127),
				Vector2(188, 131), Vector2(184, 135)]), tint)

	func _line(label: Label, value: String, preferred: int) -> void:
		label.autowrap_mode = TextServer.AUTOWRAP_OFF
		label.text = value
		var font := label.get_theme_font("font")
		var point := preferred
		while point > 13 and font.get_string_size(value, HORIZONTAL_ALIGNMENT_LEFT, -1, point).x > label.size.x:
			point -= 1
		label.add_theme_font_size_override("font_size", point)

	func _awards(items: Array) -> void:
		var width := terms.size.x / items.size()
		for i in items.size():
			var x := width * i
			var key: String = items[i][0]
			if i > 0:
				var rule := ColorRect.new()
				rule.color = Color("a877455c")
				terms.add_child(rule)
				UI.place(rule, Rect2(x, 4, 1, 68))
			if ICONS.has(key):
				var icon := TextureRect.new()
				icon.name = "Icon" + str(i)
				icon.texture = ICONS[key]
				icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				terms.add_child(icon)
				UI.place(icon, Rect2(x + (width - 45) / 2.0, 3, 45, 45))
			else:
				var amount := UI.label(terms, "Amount" + str(i), "", Rect2(x + 3, 3, width - 6, 45), 26, GOLD, true)
				_line(amount, key, 26)
			var caption := UI.label(terms, "Award" + str(i), "", Rect2(x + 2, 50, width - 4, 26), 18, INK, true)
			_line(caption, items[i][1], 18)

	func _options(rows: Array) -> void:
		var height := minf(33, terms.size.y / rows.size())
		for i in rows.size():
			var y := (terms.size.y - rows.size() * height) * 0.5 + i * height
			var price: String = rows[i][1]
			var w := minf(120, UI.serif(true).get_string_size(price, HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x + 2)
			var left := UI.label(terms, "Option" + str(i), "", Rect2(5, y, 303 - w, height), 19, INK, true)
			left.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
			_line(left, rows[i][0], 19)
			var right := UI.label(terms, "Price" + str(i), "", Rect2(323 - w, y, w, height), 18, GOLD, true)
			right.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
			_line(right, price, 18)
			var length := UI.serif(true).get_string_size(left.text, HORIZONTAL_ALIGNMENT_LEFT, -1, left.get_theme_font_size("font_size")).x
			if not price.is_empty() and 303 - w - length > 4:
				var leader := ColorRect.new()
				leader.color = Color("cda37455")
				terms.add_child(leader)
				UI.place(leader, Rect2(13 + length, y + height * 0.6, 303 - w - length, 1))

	# Keep the two lines close in width, favouring a break after punctuation.
	func _description(value: String) -> void:
		var font := copy.get_theme_font("font")
		copy.text = value
		for point in range(20, 13, -1):
			copy.add_theme_font_size_override("font_size", point)
			if copy.get_line_count() == 1:
				return
			if copy.get_line_count() > 2:
				continue
			var best := INF
			var split := -1
			for i in range(1, value.length() - 1):
				if value[i] != " ":
					continue
				var left := font.get_string_size(value.left(i), HORIZONTAL_ALIGNMENT_LEFT, -1, point).x
				if left > copy.size.x:
					break
				var right := font.get_string_size(value.substr(i + 1), HORIZONTAL_ALIGNMENT_LEFT, -1, point).x
				if right > copy.size.x:
					continue
				var cost := absf(left - right)
				if value[i - 1] in [".", ",", "!", "?"]:
					cost -= 55
				elif i > 1 and value[i - 2] == " ":
					cost += 48
				if cost < best:
					best = cost
					split = i
			if split > 0:
				copy.text = value.left(split) + "\n" + value.substr(split + 1)
				return

	func _update_copy(id: String) -> bool:
		var model: Dictionary = SOUTH.describe(table, id) if id.begins_with("act2_") else NORTH.describe(table, id)
		if model.is_empty():
			return false
		_card_id = id
		for child in terms.get_children():
			terms.remove_child(child)
			child.queue_free()
		if model.has("awards"):
			_awards(model.awards)
		else:
			_options(model.rows)
		_line(heading, String(model.heading).to_upper(), 17)
		var roman: String = source.get_node("DS3Roman").text
		var kind: String = source.get_node("Type").text
		var risk: String = model.get("risk", "")
		_line(rank, roman + "  ·  " + kind.capitalize() + ("  ·  " + risk if not risk.is_empty() else ""), 18)
		_description(model.get("copy", source.get_node("Description").text))
		return true

	func conceal() -> void:
		if not visible:
			return
		shown = false
		if move != null:
			move.kill()
		hide()
		modulate.a = 0.0

	func present(value: bool, index: int, pair: bool) -> void:
		if value:
			var id: String = source.get_meta("card_id")
			if (not shown or id != _card_id) and not _update_copy(id):
				conceal()
				return
		if value == shown:
			return
		shown = value
		if move != null:
			move.kill()
		if value:
			var y := clampf(source.get_global_rect().get_center().y - 182, 316, 388)
			home = Vector2(38 if index == 0 else 874, y) if pair else Vector2(778, y)
		var near := home + Vector2(12 if home.x < 640 else -12, 0)
		if not visible:
			position = near
			show()
		move = create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		var duration := 0.14 if value else 0.10
		move.tween_property(self, "modulate:a", 1.0 if value else 0.0, duration)
		move.tween_property(self, "position", home if value else near, duration)
		if not value:
			move.chain().tween_callback(hide)
