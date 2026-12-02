extends RefCounted
## Physical Cards C2 — provisional material for every shared card face. No gameplay actions.
const FRAME := preload("res://assets/pixel/ui/physical_cards_c2/tarot_face.webp")
const MOTION := preload("res://scripts/ui/ui_motion.gd")
const CARD_BACK := preload("res://assets/pixel/ui/cursed_deck_v2/card_back.webp")
const UNKNOWN := preload("res://assets/pixel/ui/cursed_deck_v2/card_unknown.webp")
const BUTTON_ROOT := "res://assets/pixel/ui/reward_development_v1/runtime/states/button_0_"
const GOLD := Color("#e8cb95")
const COPY := Color("#e5dbc4")
const POSITIVE := Color("#b8d49a")
const NEGATIVE := Color("#f0a299")
const DISABLED := Color("#b7aa95")
const INK := GOLD # Legacy caller name; face text is now light.
const BONE := Color("#f0d8b4")
const MUTED := Color("#c7b69b")
const STONE := Color("#161211")
const SPLIT := 0.45
const MINI_SPLIT := 0.72

static var _fonts: Dictionary = {}
static var _buttons: Dictionary = {}

static func face(_split: float = SPLIT, hidden: bool = false) -> Texture2D:
	# The matte face is continuous; art/copy proportions change without deforming the print.
	return UNKNOWN if hidden else FRAME

static func serif(bold: bool = false) -> Font:
	if not _fonts.has(bold):
		var font := SystemFont.new()
		font.font_names = PackedStringArray(["Georgia", "Liberation Serif", "DejaVu Serif", "Times New Roman"])
		font.font_weight = 700 if bold else 400
		_fonts[bold] = font
	return _fonts[bold]

static func place(node: Control, area: Rect2) -> void:
	node.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	node.custom_minimum_size = Vector2.ZERO
	node.position = area.position
	node.size = area.size
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE

static func mount(host: Control, area: Rect2, split: float = SPLIT, node_name := "UnifiedCardFrame", mask_baked := false) -> TextureRect:
	var frame := TextureRect.new()
	frame.name = node_name
	frame.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	frame.stretch_mode = TextureRect.STRETCH_SCALE
	frame.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	frame.texture = face(split)
	host.add_child(frame)
	place(frame, area)
	host.move_child(frame, 0)
	# The same printed edge and card-stock depth on every card size.
	var stock := Panel.new()
	stock.name = "PaperStock"
	stock.show_behind_parent = true
	frame.add_child(stock)
	place(stock, Rect2(Vector2(1, 2), area.size - Vector2(2, 0)))
	stock.add_theme_stylebox_override("panel", stock_style(false, area.size))
	var highlight := Panel.new()
	highlight.name = "PaperFocus"
	var edge := StyleBoxFlat.new()
	edge.draw_center = false
	edge.set_border_width_all(1)
	edge.border_color = Color("f0d8b4b5")
	edge.set_corner_radius_all(clampi(roundi(area.size.x * 0.046), 3, 12))
	highlight.add_theme_stylebox_override("panel", edge)
	frame.add_child(highlight)
	place(highlight, Rect2(Vector2(2, 2), area.size - Vector2(4, 4)))
	highlight.hide()
	if mask_baked:
		var backing := ColorRect.new()
		backing.name = "OldPlateMask"
		backing.color = STONE
		host.add_child(backing)
		place(backing, area)
		host.move_child(backing, 0)
	return frame

static func art_rect(extent: Vector2, split: float = SPLIT, tag: bool = true) -> Rect2:
	var top := 0.105 if tag else 0.060
	return Rect2(extent.x * 0.061, extent.y * top, extent.x * 0.878, extent.y * (split - top))

static func fit_art(art: TextureRect, area: Rect2, cover: bool = true) -> void:
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED if cover else TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	art.material = null
	art.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	place(art, area)

static func style_label(label: Label, area: Rect2, point: int, ink: Color, bold: bool = false, wrap: bool = true) -> void:
	label.add_theme_font_override("font", serif(bold))
	label.add_theme_font_size_override("font_size", point)
	label.add_theme_color_override("font_color", ink)
	label.add_theme_constant_override("outline_size", 0)
	label.add_theme_constant_override("shadow_offset_x", 0)
	label.add_theme_constant_override("shadow_offset_y", 0)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART if wrap else TextServer.AUTOWRAP_OFF
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.clip_text = true
	place(label, area)

static func label(host: Control, node_name: String, value: String, area: Rect2, point: int, ink: Color, bold: bool = false) -> Label:
	var result := Label.new()
	result.name = node_name
	result.text = value
	host.add_child(result)
	style_label(result, area, point, ink, bold)
	while point > 11 and result.get_line_count() * result.get_line_height() > area.size.y:
		point -= 1
		result.add_theme_font_size_override("font_size", point)
	result.size = area.size
	return result

static func blank_button(button: Button) -> void:
	for state in ["normal", "hover", "pressed", "hover_pressed", "disabled", "focus"]:
		button.add_theme_stylebox_override(state, StyleBoxEmpty.new())

static func button_texture(state: String, on_paper: bool = true) -> Texture2D:
	# On a card the action is printed ink and two quiet rules, not a metal button.
	# The existing cabinet is a separate physical surface and keeps its dark plate.
	var key := state + ("_paper" if on_paper else "_cabinet")
	if not _buttons.has(key):
		if not on_paper:
			_buttons[key] = load(BUTTON_ROOT + state + ".webp") as Texture2D
		else:
			var image := Image.create_empty(256, 48, false, Image.FORMAT_RGBA8)
			image.fill(Color.TRANSPARENT)
			var ink := Color("c3a36faf")
			match state:
				"hover":
					ink = Color("e8cb95e0")
					image.fill_rect(Rect2i(8, 4, 240, 40), Color("e8cb9516"))
				"pressed":
					ink = Color("e8b57cda")
					image.fill_rect(Rect2i(8, 4, 240, 40), Color("843f3528"))
				"disabled":
					ink = Color("b7aa9584")
			image.fill_rect(Rect2i(10, 1, 236, 2), ink)
			_buttons[key] = ImageTexture.create_from_image(image)
	return _buttons[key]

static func action(host: Control, area: Rect2, value: String = "ВЫБРАТЬ", point: int = 16,
		on_paper: bool = true) -> TextureRect:
	var plate := TextureRect.new()
	plate.name = "UnifiedAction"
	plate.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	plate.texture = button_texture("idle", on_paper)
	host.add_child(plate)
	place(plate, area)
	label(plate, "Caption", value, Rect2(Vector2.ZERO, area.size), point, GOLD if on_paper else BONE, true)
	return plate

static func stock_style(raised: bool, extent: Vector2) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color("60452f")
	style.set_corner_radius_all(clampi(roundi(extent.x * 0.042), 3, 11))
	style.shadow_color = Color(0.02, 0.01, 0.0, 0.78 if raised else 0.66)
	var depth := clampf(extent.x / 260.0, 0.30, 1.0)
	style.shadow_size = maxi(1, roundi((10 if raised else 5) * depth))
	style.shadow_offset = Vector2(2, 8 if raised else 4) * depth
	return style

static func shade_frame(frame: TextureRect, brightness: float, raised: bool = false) -> void:
	var value := clampf(brightness, 0.87, 1.06)
	frame.modulate = Color(value, value, value)
	var edge := frame.get_node_or_null("PaperFocus") as Panel
	if edge != null:
		edge.visible = brightness > 1.01
	var stock := frame.get_node_or_null("PaperStock") as Panel
	if stock != null:
		stock.add_theme_stylebox_override("panel", stock_style(raised, frame.size))

static func refresh(button: Button, frame: TextureRect, plate: TextureRect, selected: bool = false) -> void:
	var highlighted := button.has_focus() or button.is_hovered()
	var state := "pressed" if selected else ("disabled" if button.disabled else ("pressed" if button.is_pressed() else ("hover" if highlighted else "idle")))
	plate.texture = button_texture(state)
	var caption := plate.get_node_or_null("Caption") as Label
	if caption != null:
		caption.add_theme_color_override("font_color", DISABLED if state == "disabled" else GOLD)
	var brightness := 0.86 if button.disabled and not selected else (1.13 if highlighted or selected else 1.0)
	shade_frame(frame, brightness, highlighted and not button.disabled and not selected)

static func bind_action(button: Button, frame: TextureRect, plate: TextureRect) -> void:
	var update := func() -> void: refresh(button, frame, plate)
	for signal_value: Signal in [button.mouse_entered, button.mouse_exited, button.focus_entered, button.focus_exited, button.button_down, button.button_up]:
		signal_value.connect(update)
	button.set_meta("unified_refresh", update)
	update.call()

# Used by self-contained choice cards; table/reward already have authored deal/hover
# choreography, and nested interactive controls (e.g. the training selector) stay put.
static func bind_physical_feedback(button: Button, excluded: Array[String] = []) -> void:
	if button.has_meta("physical_feedback"):
		return
	button.set_meta("physical_feedback", true)
	var layers: Array[Control] = []
	for child in button.get_children():
		if child is Control and not child is BaseButton and child.mouse_filter == Control.MOUSE_FILTER_IGNORE and child.name != "OldPlateMask" and not excluded.has(String(child.name)):
			layers.append(child)
			child.set_meta("physical_rest", child.position)
			child.pivot_offset = button.size * 0.5 - child.position
	# Do not move the card's hitbox or a baked mask. Do not add a second
	# button transform to the authored Table/Reward deal/selection sequence.
	var pose := func(raised: bool, held: bool) -> void:
		var tween := MOTION.replace_tween(button, &"physical_card_feedback")
		tween.set_parallel(true).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		var enabled := not button.disabled
		var scale_value := Vector2.ONE * (0.985 if held and enabled else (1.016 if raised and enabled else 1.0))
		var lift := Vector2(0, -5 if raised and enabled and not held else 0)
		for layer in layers:
			var rest: Vector2 = layer.get_meta("physical_rest")
			tween.tween_property(layer, "position", rest + lift, 0.09 if held else 0.15)
			tween.tween_property(layer, "scale", scale_value, 0.09 if held else 0.15)
	button.mouse_entered.connect(func() -> void: pose.call(true, false))
	button.mouse_exited.connect(func() -> void: pose.call(false, false))
	button.button_down.connect(func() -> void: pose.call(false, true))
	button.button_up.connect(func() -> void: pose.call(button.is_hovered(), false))
	button.pressed.connect(func() -> void: pose.call(false, false))
