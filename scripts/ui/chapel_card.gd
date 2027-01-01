extends RefCounted
## CARDS 10.0. Reuse the two original Chapel plates at the host's card size.
## The arch and lower panel scale separately. No source image is rewritten.
const CHAPEL := preload("res://scripts/table/chapel_plates.gd")
const UI := preload("res://scripts/ui/unified_card_skin.gd")
const TITLE := Color("f1e1c5")
const GOLD := Color("e6c18a")
const COPY := Color("e3d4be")
const MUTED := Color("c5b294")
const COST := Color("efa092")
const GAIN := Color("bcd6a1")
# The 555 × 1014 plate has closed stone uprights and solid paper below y=603.
const PANEL_Y := 612.0
const WINDOW_Y := 578.0

static var _niche: GradientTexture2D

# One shared pool of warm light behind transparent objects. The original icon
# stays above the light and never receives a colour wash or a shader.
static func _relic_light() -> GradientTexture2D:
	if _niche == null:
		var ramp := Gradient.new()
		ramp.offsets = PackedFloat32Array([0.0, 0.55, 1.0])
		ramp.colors = PackedColorArray([Color("b6753d8a"), Color("56372550"), Color("0e0b0b99")])
		_niche = GradientTexture2D.new()
		_niche.gradient = ramp
		_niche.width = 256
		_niche.height = 160
		_niche.fill = GradientTexture2D.FILL_RADIAL
		_niche.fill_from = Vector2(0.50, 0.55)
		_niche.fill_to = Vector2(1.0, 0.55)
	return _niche


static func _surface(host: Control, key: String) -> TextureRect:
	var layer := host.get_node_or_null(NodePath(key)) as TextureRect
	if layer == null:
		layer = TextureRect.new()
		layer.name = key
		host.add_child(layer)
	layer.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	layer.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	layer.stretch_mode = TextureRect.STRETCH_SCALE
	layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return layer


static func _strip(from_y: float, to_y: float) -> AtlasTexture:
	var piece := AtlasTexture.new()
	piece.atlas = CHAPEL.GLASS
	piece.region = Rect2(0, from_y, CHAPEL.GLASS.get_width(), to_y - from_y)
	piece.filter_clip = true
	return piece


static func dress(host: Control, frame: TextureRect, art: TextureRect, aperture: TextureRect,
		end_y: float, contain := false) -> void:
	var size := frame.size
	var seam := roundf(end_y * PANEL_Y / WINDOW_Y)
	frame.texture = CHAPEL.FACE
	frame.set_meta("open_face", CHAPEL.FACE)
	host.set_meta("chapel_10", true)
	var box := Rect2(size.x * 0.086, end_y * 0.24, size.x * 0.828, end_y * 0.79)
	var light := frame.get_node_or_null("ObjectLight") as TextureRect
	if light != null:
		light.visible = contain
	if contain:
		light = _surface(frame, "ObjectLight")
		light.texture = _relic_light()
		UI.place(light, box)
		# The whole object fits below the curve, with room for its silhouette.
		box = relic_box(size, end_y)
	if art != null:
		UI.fit_art(art, Rect2(frame.position + box.position, box.size), not contain)
		art.z_index = 0
		if art.get_parent() == host:
			host.move_child(art, frame.get_index() + 1)
	var arch := _surface(host, "ChapelArch") if aperture == null else aperture
	arch.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	arch.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	arch.stretch_mode = TextureRect.STRETCH_SCALE
	arch.texture = _strip(0, PANEL_Y)
	arch.z_index = 0
	UI.place(arch, Rect2(frame.position, Vector2(size.x, seam)))
	var prior := art if art != null and art.get_parent() == host else frame
	host.move_child(arch, prior.get_index() + 1)
	var foot := _surface(arch, "ChapelPanel")
	foot.texture = _strip(PANEL_Y, CHAPEL.GLASS.get_height())
	UI.place(foot, Rect2(0, seam - 0.6, size.x, size.y - seam + 0.6))


static func action(button: Button, plate: TextureRect, selected := false) -> void:
	var active := button.has_focus() or button.is_hovered()
	var state := "hover" if active else "idle"
	if button.disabled:
		state = "disabled"
	if selected or button.is_pressed():
		state = "pressed"
	plate.texture = UI.button_texture(state, true)
	plate.self_modulate = Color.WHITE
	var caption := plate.get_node_or_null("Caption") as Label
	if caption != null:
		caption.add_theme_color_override("font_color", MUTED if state == "disabled" else (TITLE if active or selected else GOLD))


static func fit_title(label: Label, maximum: int, minimum := 12, lines := 2) -> void:
	var font := label.get_theme_font("font")
	var copy := label.text.to_upper() if label.uppercase else label.text
	var words := copy.replace("\n", " ").split(" ", false)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.max_lines_visible = lines
	for point in range(maximum, minimum - 1, -1):
		label.add_theme_font_size_override("font_size", point)
		var fits := true
		for word in words:
			if font.get_string_size(word, HORIZONTAL_ALIGNMENT_LEFT, -1, point).x > label.size.x - 2:
				fits = false
				break
		if fits and label.get_line_count() <= lines and label.get_visible_line_count() == label.get_line_count():
			break


static func relic_box(size: Vector2, end_y: float) -> Rect2:
	return Rect2(size.x * 0.25, end_y * 0.35, size.x * 0.50, end_y * 0.59)
