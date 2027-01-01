extends RefCounted
## Decorative surfaces for event decisions. The scene's Button stays interactive.

const UNIFIED := preload("res://scripts/ui/unified_card_skin.gd")
const C10 := preload("res://scripts/ui/chapel_card.gd")
const PAPER_INK := C10.COPY
const PAPER_NEGATIVE := C10.COST
const PAPER_POSITIVE := C10.GAIN
const PAPER_MUTED := C10.MUTED
const SPLIT := 0.40
const PANEL := preload("res://assets/pixel/ui/squad_dossier_d413/panel.webp")
const HEIGHT := 454
const COPY_EXPANSION := 56

static var _plate: Texture2D
static func serif(bold: bool = false) -> Font:
	return UNIFIED.serif(bold)


static func decision_face() -> Texture2D:
	return C10.CHAPEL.FACE


static func paper_ink(legacy: Color) -> Color:
	if legacy == UNIFIED.NEGATIVE or legacy == Color("efa89d"):
		return PAPER_NEGATIVE
	if legacy == UNIFIED.GOLD:
		return C10.GOLD
	if legacy == UNIFIED.POSITIVE:
		return PAPER_POSITIVE
	if legacy in [UNIFIED.MUTED, UNIFIED.DISABLED, Color("c5b3a4")]:
		return PAPER_MUTED
	return PAPER_INK


static func mount(button: Button, extent: Vector2) -> void:
	UNIFIED.blank_button(button)
	UNIFIED.mount(button, Rect2(Vector2.ZERO, extent), SPLIT, "DecisionFrame")
	# Keep the named surface registered with the physical lift. It owns
	# both parts of the arch, even when the whole row needs a shorter image.
	var aperture := TextureRect.new()
	aperture.name = "DecisionPrintedAperture"
	button.add_child(aperture)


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
		var svg := '<svg xmlns="http://www.w3.org/2000/svg" width="600" height="14" viewBox="0 0 300 7"><path fill="#c99b60" d="M0 3.5L135 2.8L144 3.5L135 4.2Z M300 3.5L165 2.8L156 3.5L165 4.2Z M144 3.5L148 2L150 0L152 2L156 3.5L152 5L150 7L148 5Z"/></svg>'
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
	var copy := button.get_node("Copy") as Control
	var art := button.get_node("ChoiceArt") as TextureRect
	var heading := copy.get_node("Action") as Label
	var end_y := heading.position.y - 25.0
	C10.dress(button, button.get_node("DecisionFrame"), art, button.get_node("DecisionPrintedAperture"),
		end_y, art.stretch_mode == TextureRect.STRETCH_KEEP_ASPECT_CENTERED)
	category.position.y = end_y + 6
	category.size.y = 20
	_print_label(category, EVENT_STORY, 15)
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
			var ink := paper_ink(child.get_theme_color("font_color"))
			child.add_theme_color_override("font_color", C10.TITLE if child.name == "Action" else ink)
		elif child is ColorRect:
			if first_rule:
				_title_divider(child)
				first_rule = false
			else:
				child.color = Color("#cfab7355")
	var action := copy.get_node("UnifiedAction") as TextureRect
	var caption := action.get_node("Caption") as Label
	_print_label(caption, EVENT_TITLE, 17)
	_space_heading(caption)
	C10.action(button, action)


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
