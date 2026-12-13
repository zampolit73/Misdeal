extends RefCounted
## Decorative surfaces for event decisions. The scene's Button stays interactive.

const UNIFIED := preload("res://scripts/ui/unified_card_skin.gd")
const PRINTED := preload("res://scripts/ui/tarot_printed_face.gd")
const PAPER_INK := Color("#24180f")
const PAPER_NEGATIVE := Color("#792b24")
const PAPER_POSITIVE := Color("#344b25")
const PAPER_MUTED := Color("#573d28")
const SPLIT := 0.40
const PANEL := preload("res://assets/pixel/ui/squad_dossier_d413/panel.webp")
const HEIGHT := 454
const COPY_EXPANSION := 56

static var _plate: Texture2D
static func serif(bold: bool = false) -> Font:
	return UNIFIED.serif(bold)


# Decision cards need uninterrupted paper for their live cost/effect rows.
# The source stock's fixed central rule belongs to the offer grid, not this grid.
static func decision_face() -> Texture2D:
	return PRINTED.rank_face("", false, true)


static func paper_ink(legacy: Color) -> Color:
	if legacy == UNIFIED.NEGATIVE or legacy == Color("efa89d"):
		return PAPER_NEGATIVE
	if legacy == UNIFIED.POSITIVE:
		return PAPER_POSITIVE
	if legacy in [UNIFIED.MUTED, UNIFIED.DISABLED, Color("c5b3a4")]:
		return PAPER_MUTED
	return PAPER_INK


static func mount(button: Button, extent: Vector2, printed := false, slot := 0) -> void:
	UNIFIED.blank_button(button)
	var stock: Dictionary = {}
	if printed:
		stock = PRINTED.textures()
		stock["face"] = decision_face()
	UNIFIED.mount(button, Rect2(Vector2.ZERO, extent), SPLIT, "DecisionFrame", false, stock)
	var art := button.get_node("ChoiceArt") as TextureRect
	art.z_index = 1
	if printed:
		var wear := TextureRect.new()
		wear.name = "DecisionWear"
		wear.texture = PRINTED.wear_for("choice_" + str(slot * 2))
		wear.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		wear.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		wear.self_modulate.a = 0.65
		button.add_child(wear)
		button.move_child(wear, art.get_index())
		UNIFIED.place(wear, Rect2(Vector2.ZERO, extent))
		var aperture := TextureRect.new()
		aperture.name = "DecisionPrintedAperture"
		aperture.texture = PRINTED.aperture()
		aperture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		aperture.stretch_mode = TextureRect.STRETCH_SCALE
		aperture.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		aperture.mouse_filter = Control.MOUSE_FILTER_IGNORE
		aperture.z_index = 1
		button.add_child(aperture)
		button.move_child(aperture, art.get_index() + 1)
		UNIFIED.place(aperture, art.get_rect())


# Keep the shaped text and the original slot when a translation is long.
static func _space_heading(label: Label) -> void:
	var spaced := FontVariation.new()
	spaced.base_font = label.get_theme_font("font")
	spaced.spacing_glyph = 1
	var point := label.get_theme_font_size("font_size")
	if spaced.get_string_size(label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, point).x <= label.size.x - 3:
		label.add_theme_font_override("font", spaced)


static var _divider: Texture2D
static func _title_divider(line: ColorRect) -> void:
	if _divider == null:
		var image := Image.new()
		var svg := '<svg xmlns="http://www.w3.org/2000/svg" width="600" height="14" viewBox="0 0 300 7"><path fill="#583419" d="M0 3.5L135 2.8L144 3.5L135 4.2Z M300 3.5L165 2.8L156 3.5L165 4.2Z M144 3.5L148 2L150 0L152 2L156 3.5L152 5L150 7L148 5Z"/></svg>'
		if image.load_svg_from_string(svg) != OK:
			return
		_divider = ImageTexture.create_from_image(image)
	var engraving := TextureRect.new()
	engraving.name = "TitleEngraving"
	engraving.texture = _divider
	engraving.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	engraving.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	line.add_child(engraving)
	UNIFIED.place(engraving, Rect2(0, -3, line.size.x, 7))
	line.color = Color.TRANSPARENT



# A pair of small printer's ornaments follows the live caption, including
# the wider end-of-event labels. The original plate still owns feedback.
static var _sprig: Texture2D

static func action_ink(plate: TextureRect, muted: bool, active: bool) -> void:
	var caption := plate.get_node("Caption") as Label
	if _sprig == null:
		var image := Image.new()
		var svg := '<svg xmlns="http://www.w3.org/2000/svg" width="152" height="40" viewBox="0 0 76 20"><g fill="#fff"><path d="M1 12Q17 5 34 10T63 10Q49 16 33 12T1 12M13 9Q20 7 27 9Q22 2 13 3Q16 5 18 7ZM27 10Q34 8 43 12Q39 6 29 4L33 8ZM46 12Q50 5 60 4Q56 10 46 12M17 9Q12 16 4 16Q8 11 17 9M39 12Q32 20 22 16Q26 16 30 12ZM62 10L68 8L70 4L72 8L76 10L72 12L70 16L68 12Z"/></g></svg>'
		if image.load_svg_from_string(svg) != OK:
			return
		_sprig = ImageTexture.create_from_image(image)
	var font := caption.get_theme_font("font")
	var width := font.get_string_size(caption.text, HORIZONTAL_ALIGNMENT_CENTER, -1, caption.get_theme_font_size("font_size")).x
	var gap := ceilf(width * 0.5) + 9.0
	var center := plate.size * 0.5
	var span := minf(65.0, center.x - gap - 15.0)
	for right in [false, true]:
		var key := "SprigRight" if right else "SprigLeft"
		var sprig := plate.get_node_or_null(key) as TextureRect
		if sprig == null:
			sprig = TextureRect.new()
			sprig.name = key
			sprig.texture = _sprig
			sprig.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			sprig.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
			sprig.flip_h = right
			sprig.mouse_filter = Control.MOUSE_FILTER_IGNORE
			plate.add_child(sprig)
		sprig.visible = not muted and span >= 29.0
		if sprig.visible:
			sprig.self_modulate = Color("#732813") if active else Color("#543315")
			UNIFIED.place(sprig, Rect2(center.x + (gap if right else -gap - span), center.y - 8, span, 16))


# Keep the existing row and illustration bounds. Fit the final live text
# after the common row expansion so a larger point never shrinks the art.
static func _print_label(label: Label, face: Font, preferred: int) -> void:
	label.add_theme_font_override("font", face)
	for point in range(preferred, 11, -1):
		label.add_theme_font_size_override("font_size", point)
		if label.text.is_empty():
			break
		if label.autowrap_mode == TextServer.AUTOWRAP_OFF and face.get_string_size(label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, point).x > label.size.x:
			continue
		var lines := label.get_line_count()
		if lines * (label.get_line_height() + 1) <= label.size.y and label.get_visible_line_count() == lines:
			break


static func ink_copy(button: Button) -> void:
	var category := button.get_node("ActionType") as Label
	category.add_theme_color_override("font_color", paper_ink(category.get_theme_color("font_color")))
	var copy := button.get_node("Copy") as Control
	_print_label(category, EVENT_STORY, 17)
	_space_heading(category)
	var first_rule := true
	for child in copy.get_children():
		if child is Label:
			if child.name in ["CostHeader", "EffectHeader", "RewardHeader"]:
				_print_label(child, EVENT_TITLE, 14)
				_space_heading(child)
			elif child.name == "Action":
				_print_label(child, EVENT_TITLE, 21)
			elif child.name == "Outcome":
				_print_label(child, EVENT_STORY, 18)
			elif child.name == "Availability":
				_print_label(child, EVENT_VOICE, 16)
			elif child.name == "Cost" and child.text == "Без платы":
				_print_label(child, EVENT_STORY, 16)
			elif child.name in ["Cost", "Reward"] or String(child.name).begins_with("Effect"):
				_print_label(child, EVENT_TITLE, 18)
			child.add_theme_color_override("font_color", paper_ink(child.get_theme_color("font_color")))
		elif child is ColorRect:
			if first_rule:
				_title_divider(child)
				first_rule = false
			else:
				child.color = Color("#69401d60")
	var action := copy.get_node("UnifiedAction") as TextureRect
	action.self_modulate = Color("#795737")
	var caption := action.get_node("Caption") as Label
	_print_label(caption, EVENT_TITLE, 17)
	_space_heading(caption)
	caption.add_theme_color_override("font_color", PAPER_MUTED if button.disabled else PAPER_INK)
	action_ink(action, button.disabled, false)

static func shade(button: Button, brightness: float) -> void:
	var frame := button.get_node("DecisionFrame") as TextureRect
	UNIFIED.shade_frame(frame, brightness)


static func enlarge_copy(button: Button) -> void:
	var frame := button.get_node("DecisionFrame") as TextureRect
	frame.texture = UNIFIED.face(SPLIT - float(COPY_EXPANSION) / HEIGHT)


static func plate_style(compact: bool = false) -> StyleBoxTexture:
	if _plate == null:
		var image := PANEL.get_image()
		image.resize(384, 256, Image.INTERPOLATE_LANCZOS)
		_plate = ImageTexture.create_from_image(image)
	var box := StyleBoxTexture.new()
	box.texture = _plate
	box.texture_margin_left = 23
	box.texture_margin_right = 23
	box.texture_margin_top = 13 if compact else 23
	box.texture_margin_bottom = box.texture_margin_top
	box.set_content_margin_all(0)
	box.modulate_color = Color("a79c94")
	return box


# Only a committed choice receives the ribbon. The caption stays live.
static var _verdict: Texture2D

static func mark_selected(plate: TextureRect) -> void:
	if _verdict == null:
		var image := Image.new()
		var svg := """<svg xmlns="http://www.w3.org/2000/svg" width="520" height="72" viewBox="0 0 260 36">
		<defs><linearGradient id="wine" x2="0" y2="1">
		<stop stop-color="#481414"/><stop offset=".24" stop-color="#8d2d21"/>
		<stop offset=".8" stop-color="#681912"/><stop offset="1" stop-color="#3a1011"/>
		</linearGradient></defs>
		<path fill="url(#wine)" stroke="#401913" stroke-width="1.4" d="M1 3L24 5L30 1H230L236 5L259 3L250 18L259 33L236 31L230 35H30L24 31L1 33L10 18Z"/>
		<path fill="none" stroke="#d39a58" d="M7 6L25 8L31 4H229L235 8L253 6L246 18L253 30L235 28L229 32H31L25 28L7 30L14 18Z"/>
		<path fill="#e6b874" d="M15 18L19 13L23 18L19 23ZM237 18L241 13L245 18L241 23Z"/>
		</svg>"""
		if image.load_svg_from_string(svg) != OK:
			return
		_verdict = ImageTexture.create_from_image(image)
	plate.texture = _verdict
	plate.self_modulate = Color.WHITE
	var caption := plate.get_node("Caption") as Label
	caption.add_theme_color_override("font_color", Color("#ffe8b2"))
	if not plate.has_node("SprigLeft") or not plate.has_node("SprigRight"):
		return
	var left := plate.get_node("SprigLeft") as TextureRect
	var trim := maxf(0.0, 0.11 * plate.size.x - left.position.x)
	for side in ["SprigLeft", "SprigRight"]:
		var ornament := plate.get_node(side) as TextureRect
		ornament.self_modulate = Color("#edbf78")
		# Reserve the notched ends without moving the inner points.
		if ornament.visible and trim > 0:
			ornament.size.x -= trim
			if side == "SprigLeft":
				ornament.position.x += trim


# Event lettering stays local to the three live narrative labels.
const EVENT_TITLE := preload("res://assets/fonts/liberation/LiberationSerif-Bold.ttf")
const EVENT_VOICE := preload("res://assets/fonts/liberation/LiberationSerif-Italic.ttf")
const EVENT_STORY := preload("res://assets/fonts/liberation/LiberationSerif-Regular.ttf")
static var _header_print: Texture2D

static func header_print(panel: Panel) -> void:
	if _header_print == null:
		var image := Image.new()
		var svg := """<svg xmlns="http://www.w3.org/2000/svg" width="2176" height="238" viewBox="0 0 1088 119">
		<defs>
		<linearGradient id="wash"><stop stop-color="#571c16" stop-opacity=".76"/><stop offset=".52" stop-color="#341912" stop-opacity=".36"/><stop offset="1" stop-color="#100e0c" stop-opacity=".15"/></linearGradient>
		<linearGradient id="fade"><stop stop-color="#daac67"/><stop offset="1" stop-color="#80502d" stop-opacity="0"/></linearGradient>
		</defs>
		<rect x="6" y="6" width="1076" height="107" rx="9" fill="url(#wash)"/>
		<path fill="url(#fade)" d="M18 15L20 22V99L18 106L16 99V22Z M26 44H727V45H26Z"/>
		<g fill="#edbf78"><path d="M18 12L22 19L18 26L14 19ZM18 94L22 101L18 108L14 101Z"/></g>
		<g transform="translate(1035 26)" fill="#d9a76a"><path d="M-10 -14A17 17 0 1 1 -10 14A15 15 0 1 0 -10 -14Z M-9 0L-3 -2L0 -10L3 -2L9 0L3 2L0 10L-3 2Z M-20 0L-16 -2L-14 0L-16 2Z M-25 0L-142 .6L-25 1.2Z"/></g>
		</svg>"""
		if image.load_svg_from_string(svg) != OK:
			return
		_header_print = ImageTexture.create_from_image(image)
	var layer := TextureRect.new()
	layer.name = "NarrativePrint"
	layer.texture = _header_print
	layer.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	layer.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	panel.add_child(layer)
	UNIFIED.place(layer, Rect2(Vector2.ZERO, panel.size))
