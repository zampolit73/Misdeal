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


static func ink_copy(button: Button) -> void:
	var category := button.get_node("ActionType") as Label
	category.add_theme_color_override("font_color", paper_ink(category.get_theme_color("font_color")))
	var copy := button.get_node("Copy") as Control
	_space_heading(category)
	var first_rule := true
	for child in copy.get_children():
		if child is Label:
			if child.name in ["CostHeader", "EffectHeader", "RewardHeader"]:
				_space_heading(child)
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
	caption.add_theme_color_override("font_color", PAPER_MUTED if button.disabled else PAPER_INK)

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
