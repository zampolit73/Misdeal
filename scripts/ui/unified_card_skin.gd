extends RefCounted
## Physical Cards C — shared stock, tactile motion and live card states. No gameplay actions.
const FRAME := preload("res://assets/pixel/ui/physical_cards_c2/bronze_face.webp")
const MOTION := preload("res://scripts/ui/ui_motion.gd")
const LIFT := preload("res://scripts/table/table_card_lift.gd")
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
const PHYSICAL_HOVER_TIME := 0.16
const PHYSICAL_PRESS_TIME := 0.08
const PHYSICAL_Z_INDEX := 20

static var _fonts: Dictionary = {}
static var _buttons: Dictionary = {}
static var _cut_mask: Texture2D
static var _edge_light: Texture2D

static func face(_split: float = SPLIT, hidden: bool = false) -> Texture2D:
	# The matte face is continuous; art/copy proportions change without deforming the print.
	return UNKNOWN if hidden else FRAME

static func serif(bold: bool = false) -> Font:
	if not _fonts.has(bold) and OS.get_environment("MISDEAL_FONT_QA") == "liberation":
		var path := "res://assets/fonts/typography_qa/LiberationSerif-Bold.ttf" if bold else "res://assets/fonts/typography_qa/LiberationSerif-Regular.ttf"
		var bundled := load(path) as FontFile
		assert(bundled != null, "Typography QA font missing")
		_fonts[bold] = bundled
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

static func mount(host: Control, area: Rect2, split: float = SPLIT, node_name := "UnifiedCardFrame", mask_baked := false, stock_textures: Dictionary = {}) -> TextureRect:
	var frame := TextureRect.new()
	frame.name = node_name
	frame.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	frame.stretch_mode = TextureRect.STRETCH_SCALE
	frame.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	frame.texture = stock_textures.get("face", face(split)) as Texture2D
	frame.set_meta("open_face", frame.texture)
	host.add_child(frame)
	place(frame, area)
	host.move_child(frame, 0)
	# The same printed edge and card-stock depth on every card size.
	var stock := Panel.new()
	stock.name = "PaperStock"
	stock.show_behind_parent = true
	frame.add_child(stock)
	place(stock, Rect2(Vector2(2, 3), area.size - Vector2(3, 3)))
	stock.add_theme_stylebox_override("panel", stock_style(false, area.size))
	# Use the real alpha silhouette for the exposed, layered cut, not a
	# larger rounded rectangle that would read as a second frame.
	var cut := Control.new()
	cut.name = "PaperCut"
	cut.show_behind_parent = true
	frame.add_child(cut)
	place(cut, Rect2(Vector2.ZERO, area.size))
	for spec in [["EndGrain", Color("30221a")], ["PaperCore", Color("8b6844")], ["FaceSeam", Color("493428")]]:
		var ply := TextureRect.new()
		ply.name = spec[0]
		ply.texture = stock_textures.get("cut", _paper_cut_mask()) as Texture2D
		ply.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ply.stretch_mode = TextureRect.STRETCH_SCALE
		ply.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		ply.self_modulate = spec[1]
		cut.add_child(ply)
		place(ply, Rect2(Vector2.ZERO, area.size))
	_apply_cut_depth(frame, 0.0)
	# A light on the actual upper/left silhouette replaces the geometric
	# focus rectangle. The printed bronze border itself is not redrawn.
	var highlight := TextureRect.new()
	highlight.name = "PaperFocus"
	highlight.texture = stock_textures.get("light", _paper_edge_light()) as Texture2D
	highlight.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	highlight.stretch_mode = TextureRect.STRETCH_SCALE
	highlight.self_modulate = Color("edc69aa8")
	highlight.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	frame.add_child(highlight)
	place(highlight, Rect2(Vector2.ZERO, area.size))
	highlight.hide()
	if mask_baked:
		var backing := ColorRect.new()
		backing.name = "OldPlateMask"
		backing.color = STONE
		host.add_child(backing)
		place(backing, area)
		host.move_child(backing, 0)
	return frame

# Generate two tiny shared runtime textures from the approved face alpha.
# The actual card face and the painted art are never modified. At 260x454
# one shared mask is adequate for all full cards and smaller Fate slots.
static func _ensure_stock_masks() -> void:
	if _cut_mask != null:
		return
	var source := FRAME.get_image().duplicate() as Image
	source.resize(260, 454, Image.INTERPOLATE_LANCZOS)
	source.convert(Image.FORMAT_RGBA8)
	var bytes := source.get_data()
	var cut := bytes.duplicate()
	var light := bytes.duplicate()
	var width := source.get_width()
	var height := source.get_height()
	for y in height:
		for x in width:
			var i := (y * width + x) * 4
			var a := int(bytes[i + 3])
			var solid := mini(255, roundi(float(a) * 255.0 / 246.0))
			var left := int(bytes[i - 1]) if x > 0 else 0
			var top := int(bytes[i - width * 4 + 3]) if y > 0 else 0
			# The exposed cut is solid paper, and edge light follows only
			# the actual upper/left contour, never an inner decorative line.
			cut[i] = 255
			cut[i + 1] = 255
			cut[i + 2] = 255
			cut[i + 3] = solid
			light[i] = 255
			light[i + 1] = 255
			light[i + 2] = 255
			light[i + 3] = maxi(0, a - mini(left, top))
	_cut_mask = ImageTexture.create_from_image(Image.create_from_data(width, height, false, Image.FORMAT_RGBA8, cut))
	_edge_light = ImageTexture.create_from_image(Image.create_from_data(width, height, false, Image.FORMAT_RGBA8, light))

static func _paper_cut_mask() -> Texture2D:
	_ensure_stock_masks()
	return _cut_mask

static func _paper_edge_light() -> Texture2D:
	_ensure_stock_masks()
	return _edge_light

# The thickness exists even at rest. Apparent offset changes slightly
# with presentation height, but the frame/illustration/hitbox never resize.
static func _apply_cut_depth(frame: TextureRect, elevation: float) -> void:
	var cut := frame.get_node_or_null("PaperCut") as Control
	if cut == null:
		return
	var factor := clampf(frame.size.x / 260.0, 0.30, 1.2)
	var offset := (Vector2(1.7, 3.2) + elevation * (Vector2(1.1, 1.6) if elevation >= 0.0 else Vector2(0.8, 1.4))) * factor
	if frame.get_meta("printed_offer_depth", false):
		# Preserve a legible core at 75% scale even on narrow tarot faces.
		var raised := maxf(elevation, 0.0)
		var contact := maxf(-elevation, 0.0)
		offset = Vector2(1.5 + 1.2 * raised, 3.8 + 1.6 * raised - 1.1 * contact)
		(cut.get_node("PaperCore") as TextureRect).self_modulate = Color("#b78a53").lerp(Color("#d6a873"), raised)
	(cut.get_node("EndGrain") as Control).position = offset
	(cut.get_node("PaperCore") as Control).position = offset * 0.74
	(cut.get_node("FaceSeam") as Control).position = offset * 0.42

static func is_open_face(frame: TextureRect) -> bool:
	return frame.texture == frame.get_meta("open_face", FRAME)

# Hidden and sealed cards retain their former surfaces and stock.
static func set_face_texture(frame: TextureRect, texture: Texture2D) -> void:
	if texture != FRAME:
		reset_card_lift(frame.get_parent() as Control)
	frame.texture = texture
	var cut := frame.get_node_or_null("PaperCut") as Control
	if cut != null:
		cut.visible = texture == FRAME
	if texture != FRAME:
		var light := frame.get_node_or_null("PaperFocus") as CanvasItem
		if light != null:
			light.hide()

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
	# The paper edge stays the same material at every elevation.
	style.border_width_right = 1
	style.border_width_bottom = 1
	_apply_stock_depth(style, extent, 1.0 if raised else 0.0)
	return style

# -1 = pressed/contact, 0 = resting, 1 = raised. Interpolate the existing
# style rather than replacing it on each pointer event.
static func _apply_stock_depth(style: StyleBoxFlat, extent: Vector2, elevation: float) -> void:
	var depth := clampf(extent.x / 260.0, 0.30, 1.0)
	var spread := 6.0 + elevation * (6.0 if elevation >= 0.0 else 3.0)
	var distance := 5.0 + elevation * (4.0 if elevation >= 0.0 else 3.0)
	style.shadow_size = maxi(1, roundi(spread * depth))
	style.shadow_offset = Vector2(2.0 + minf(elevation, 0.0), distance) * depth
	style.shadow_color = Color(0.02, 0.01, 0.0, 0.66 + elevation * (0.14 if elevation >= 0.0 else 0.12))
	style.border_color = Color(0.61, 0.45, 0.29, 0.26 + elevation * (0.20 if elevation >= 0.0 else 0.08))

static func set_card_shadow(frame: TextureRect, raised: bool, held: bool = false, immediate: bool = false) -> void:
	var stock := frame.get_node_or_null("PaperStock") as Panel
	if stock == null:
		return
	var elevation := -1.0 if held else (1.0 if raised else 0.0)
	if not immediate and float(stock.get_meta("shadow_target", 0.0)) == elevation:
		return
	stock.set_meta("shadow_target", elevation)
	var style := stock.get_theme_stylebox("panel") as StyleBoxFlat
	if style == null:
		return
	var update := func(value: float) -> void:
		stock.set_meta("shadow_elevation", value)
		_apply_stock_depth(style, frame.size, value)
		_apply_cut_depth(frame, value)
	if immediate or not stock.is_inside_tree():
		MOTION.stop(stock, &"physical_shadow")
		update.call(elevation)
		return
	var tween := MOTION.replace_tween(stock, &"physical_shadow")
	tween.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.tween_method(update, float(stock.get_meta("shadow_elevation", 0.0)), elevation,
		PHYSICAL_PRESS_TIME if held else PHYSICAL_HOVER_TIME)

static func shade_frame(frame: TextureRect, brightness: float, raised: bool = false) -> void:
	var value := clampf(brightness, 0.87, 1.06)
	frame.modulate = Color(value, value, value)
	var edge := frame.get_node_or_null("PaperFocus") as CanvasItem
	if edge != null:
		edge.visible = brightness > 1.01 and is_open_face(frame)
	# When the card has a physical pose controller, that alone drives its
	# shadow. A focus/selection ink refresh must not cancel a held pose.
	if not frame.get_parent().has_meta("physical_layers") and not frame.get_parent().has_meta("table_card_lift"):
		set_card_shadow(frame, raised)

# Attach one projective controller to the existing card host. Original
# direct child references remain authoritative. No new clickable control.
static func _attach_lift(host: Control, frame: TextureRect, layers: Array, profile: String) -> Node:
	var existing := host.get_node_or_null("PhysicalCardLift")
	if existing != null:
		return existing
	var lift := LIFT.new()
	lift.name = "PhysicalCardLift"
	host.add_child(lift)
	lift.setup(host, load("res://scripts/ui/unified_card_skin.gd") as Script, frame, layers, profile)
	host.set_meta("physical_layers", layers)
	host.set_meta("physical_rest_z_index", host.z_index)
	return lift

static func prepare_physical_layers(button: Button, node_names: Array, profile := "card") -> Array:
	var layers: Array = []
	for node_name in node_names:
		var layer := button.get_node_or_null(String(node_name)) as Control
		if layer != null:
			layers.append(layer)
	var frame := _physical_frame(button)
	if frame != null:
		_attach_lift(button, frame, layers, profile)
	return layers

static func pointer_tilt(button: Control) -> Vector2:
	return LIFT.pointer(button)

static func animate_physical_layers(button: Button, _layers: Array, raised: bool, held: bool, tilt: Vector2 = Vector2.ZERO) -> void:
	var lift := button.get_node_or_null("PhysicalCardLift")
	if lift == null:
		return
	if button.disabled or not button.is_visible_in_tree():
		lift.reset()
		return
	lift.pose(-1 if held else (1 if raised else 0), tilt)

# The screen owns the idle/selected order; the controller owns temporary lift.
static func set_rest_z_index(button: Button, rest_z: int) -> void:
	button.set_meta("physical_rest_z_index", rest_z)
	var lift := button.get_node_or_null("PhysicalCardLift")
	if lift != null:
		lift.set_rest_z(rest_z)
	else:
		button.z_index = rest_z

static func reset_card_lift(host: Control) -> void:
	if host == null:
		return
	var lift := host.get_node_or_null("PhysicalCardLift")
	if lift != null:
		lift.reset()

static func reset_physical_layers(button: Button, _layers: Array) -> void:
	reset_card_lift(button)

# Read-only face preview: only the printed region follows the pointer. No
# clicks, no new gameplay actions, no keyboard focus or hidden information.
static func bind_face_preview(host: Control, frame: TextureRect, layers: Array,
		profile := "mini", use_host_hitbox := false) -> void:
	var lift := _attach_lift(host, frame, layers, profile)
	lift._mute = true
	var area: Control = host
	if not use_host_hitbox:
		area = Control.new()
		area.name = "CardHoverArea"
		host.add_child(area)
		place(area, Rect2(frame.position, frame.size))
		area.mouse_filter = Control.MOUSE_FILTER_PASS
		area.focus_mode = Control.FOCUS_NONE
	area.mouse_entered.connect(func() -> void:
		lift.pose(1, LIFT.pointer(area)))
	area.mouse_exited.connect(func() -> void: lift.pose(0))
	area.gui_input.connect(func(event: InputEvent) -> void:
		if event is InputEventMouseMotion:
			lift.pose(1, LIFT.pointer(area)))

static func _physical_frame(button: Button) -> TextureRect:
	for child in button.get_children():
		if child is TextureRect and child.get_node_or_null("PaperStock") is Panel:
			return child as TextureRect
	return null

static func refresh(button: Button, frame: TextureRect, plate: TextureRect, selected: bool = false) -> void:
	var highlighted := button.has_focus() or button.is_hovered()
	var state := "pressed" if selected else ("disabled" if button.disabled else ("pressed" if button.is_pressed() else ("hover" if highlighted else "idle")))
	plate.texture = button_texture(state)
	var caption := plate.get_node_or_null("Caption") as Label
	if caption != null:
		caption.add_theme_color_override("font_color", DISABLED if state == "disabled" else GOLD)
	var brightness := 0.86 if button.disabled and not selected else (1.13 if highlighted or selected else 1.0)
	shade_frame(frame, brightness, highlighted and not button.disabled and not selected)
	if button.disabled and button.has_meta("physical_feedback_sync"):
		var sync: Callable = button.get_meta("physical_feedback_sync")
		sync.call()

static func bind_action(button: Button, frame: TextureRect, plate: TextureRect) -> void:
	var update := func() -> void: refresh(button, frame, plate)
	for signal_value: Signal in [button.mouse_entered, button.mouse_exited, button.focus_entered, button.focus_exited, button.button_down, button.button_up]:
		signal_value.connect(update)
	button.set_meta("unified_refresh", update)
	update.call()

# Shared cards animate their printed layers, not the Button hitbox. The Table
# keeps its authored deal/hover choreography; nested selectors stay fixed.
static func bind_physical_feedback(button: Button, excluded: Array[String] = [], profile := "card") -> void:
	if button.has_meta("physical_feedback"):
		return
	button.set_meta("physical_feedback", true)
	var layers: Array = []
	for child in button.get_children():
		if child is Control and not child is BaseButton and child.mouse_filter == Control.MOUSE_FILTER_IGNORE and child.name != "OldPlateMask" and not excluded.has(String(child.name)):
			layers.append(child)
	var frame := _physical_frame(button)
	if frame == null:
		return
	_attach_lift(button, frame, layers, profile)
	# Do not move the clickable Button or baked compatibility mask.
	var pose := func(raised: bool, held: bool, tilt: Vector2 = Vector2.ZERO) -> void:
		for fixed: BaseButton in button.get_meta("physical_fixed_controls", []):
			if fixed.is_visible_in_tree() and (fixed.is_hovered() or fixed.has_focus() or
					(fixed is OptionButton and fixed.get_popup().visible)):
				reset_card_lift(button)
				return
		animate_physical_layers(button, layers, raised, held, tilt)
	var sync := func() -> void:
		if button.disabled:
			pose.call(false, false, Vector2.ZERO)
			return
		var active := button.is_hovered() or button.has_focus()
		var held := button.is_pressed()
		pose.call(active, held, pointer_tilt(button) if button.is_hovered() and not held else Vector2.ZERO)
	button.set_meta("physical_feedback_sync", sync)
	button.mouse_entered.connect(func() -> void:
		if button.disabled:
			pose.call(false, false, Vector2.ZERO)
		else:
			pose.call(true, button.is_pressed(), pointer_tilt(button)))
	button.mouse_exited.connect(func() -> void:
		pose.call(button.has_focus() and not button.disabled, false, Vector2.ZERO))
	button.focus_entered.connect(func() -> void:
		pose.call(not button.disabled, button.is_pressed() and not button.disabled, Vector2.ZERO))
	button.focus_exited.connect(func() -> void:
		pose.call(button.is_hovered() and not button.disabled, button.is_hovered() and button.is_pressed() and not button.disabled,
			pointer_tilt(button) if button.is_hovered() and not button.disabled else Vector2.ZERO))
	button.button_down.connect(func() -> void:
		pose.call(false, not button.disabled, Vector2.ZERO))
	button.button_up.connect(func() -> void:
		if button.disabled:
			pose.call(false, false, Vector2.ZERO)
		else:
			pose.call(button.is_hovered() or button.has_focus(), false,
				pointer_tilt(button) if button.is_hovered() else Vector2.ZERO))
	button.pressed.connect(func() -> void:
		if button.disabled:
			pose.call(false, false, Vector2.ZERO)
		else:
			pose.call(button.is_hovered() or button.has_focus(), false,
				pointer_tilt(button) if button.is_hovered() else Vector2.ZERO))
	button.gui_input.connect(func(event: InputEvent) -> void:
		if event is InputEventMouseMotion and button.is_hovered() and not button.disabled and not button.is_pressed():
			pose.call(true, false, pointer_tilt(button)))
