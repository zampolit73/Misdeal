extends CanvasLayer
## The live offer buttons keep all selection and inspection handlers. Their
## labels remain the source of truth across holds and the wizard's swaps.
const UI := preload("res://scripts/ui/unified_card_skin.gd")
const PRINT := preload("res://scripts/ui/tarot_printed_face.gd")
const BOUNDS := Vector2(368, 204)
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
		slip.prepare(b)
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
	static var _inserts := {}
	var source: Button
	var rank: Label
	var copy: Label
	var prize: Label
	var seal: TextureRect
	var shown := false
	var move: Tween
	var home: Vector2

	static func _stock(b: Button) -> Texture2D:
		var stock := b.get_meta("reading_stock") as Texture2D if b.has_meta("reading_stock") else PRINT.unruled_face()
		if not _inserts.has(stock):
			var sheet := stock.get_image()
			sheet.rotate_90(CLOCKWISE)
			_inserts[stock] = ImageTexture.create_from_image(sheet)
		return _inserts[stock]

	func prepare(b: Button) -> void:
		source = b
		expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		UI.place(self, Rect2(Vector2.ZERO, BOUNDS))
		rank = UI.label(self, "Rank", "", Rect2(22, 14, 324, 33), 22, Color("642c1e"), true)
		copy = UI.label(self, "Copy", "", Rect2(17, 54, 334, 86), 24, PRINT.INK, true)
		copy.add_theme_constant_override("line_spacing", -1)
		copy.add_theme_font_override("font", PRINT.body_font())
		prize = UI.label(self, "Prize", "", Rect2(16, 148, 336, 40), 22, PRINT.INK, true)
		seal = _ornament("Seal", PRINT.seal(), Rect2(103, 155, 162, 24))
		for y in [47, 138]:
			_ornament("Rule" + str(y), PRINT.offer_rule(), Rect2(87, y, 193, 10))
		hide()
		modulate.a = 0.0

	func _ornament(id: String, art: Texture2D, box: Rect2) -> TextureRect:
		var ornament := TextureRect.new()
		ornament.name = id
		ornament.texture = art
		ornament.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ornament.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		add_child(ornament)
		UI.place(ornament, box)
		return ornament

	func _fit(label: Label, value: String, preferred: int) -> void:
		if label.text == value:
			return
		label.text = value
		for point in range(preferred, 12, -1):
			label.add_theme_font_size_override("font_size", point)
			if label.get_line_count() * label.get_line_height() <= label.size.y:
				break

	func _update_copy() -> void:
		var roman: String = source.get_node("DS3Roman").text
		var kind: String = source.get_node("Type").text
		var payoff: String = source.get_node("Hint").text
		_fit(rank, roman + "  ·  " + kind, 22)
		_fit(copy, source.get_node("Description").text, 24)
		_fit(prize, payoff, 22)
		prize.visible = payoff not in ["ВЫБРАТЬ", "ПРИНЯТЬ ВЫЗОВ", ""]
		seal.visible = not prize.visible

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
			_update_copy()
		if value == shown:
			return
		shown = value
		if move != null:
			move.kill()
		if value:
			texture = _stock(source)
			var y := clampf(source.get_global_rect().get_center().y - 168, 320, 425)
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
