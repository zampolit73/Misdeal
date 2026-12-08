extends RefCounted
## Cinematic Command Ribbon A: native translucent shades, restrained gold and live text.
const DS3 := preload("res://scripts/ui/misdeal_ds3.gd")
const FRAGMENTS := preload("res://scripts/ui/battle_reference_fragments.gd")
const DOSSIER := preload("res://assets/pixel/ui/squad_dossier_d413/panel.webp")
const PARCHMENT_SOURCE := preload("res://assets/pixel/ui/card_ds3_locked/front_frame.webp")
const METAL_SOURCE := preload("res://assets/pixel/ui/battle_ds3_d303/idle_game.webp")
const SEAL := preload("res://assets/pixel/ui/squad_dossier_d287/ruby_crest.webp")
const INK := Color("#24160e")
const COPY := Color("#ead4b0")
const MUTED := Color("#c5ae90")
static var _tile_styles: Dictionary = {}
static var _dock_style: StyleBoxTexture
static var _strike_texture: Texture2D
static var _objective_style: StyleBoxTexture
static var _serif_fonts: Dictionary = {}
const PALE := Color("#f4d4a2")
const GILT := Color("#bd8c56")
const PAPER := Rect2(91, 354, 204, 29)
const METAL := Rect2(110, 12, 398, 86)

# Shared, read-only authored typography, including the Wizard's italic
# text as a distinct resource. Callers must request a variant, never mutate it.
static func serif(bold: bool = false, italic: bool = false) -> SystemFont:
	var key := int(bold)+2*int(italic)
	var font: SystemFont = _serif_fonts.get(key)
	if font == null:
		font = SystemFont.new()
		font.font_names = PackedStringArray(["Georgia", "Cambria", "Noto Serif", "DejaVu Serif"])
		font.font_weight = 700 if bold else 400
		font.font_italic = italic
		_serif_fonts[key]=font
	return font

static func slice(source: Texture2D, region: Rect2) -> AtlasTexture:
	var texture := AtlasTexture.new()
	texture.atlas = source
	texture.region = region
	texture.filter_clip = true
	return texture

static func textured(texture: Texture2D, edge: float, tint: Color = Color.WHITE) -> StyleBoxTexture:
	var box := StyleBoxTexture.new()
	box.texture = texture
	box.modulate_color = tint
	for side in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
		box.set_texture_margin(side, edge)
		box.set_content_margin(side, 5.0 if side in [SIDE_LEFT, SIDE_RIGHT] else 0.0)
	return box

static func frame(_compact: bool) -> StyleBoxTexture:
	if _dock_style == null:
		var fade := Gradient.new()
		fade.offsets = PackedFloat32Array([0.0, 0.23, 0.62, 1.0])
		fade.colors = PackedColorArray([Color(0.035, 0.026, 0.022, 0.08), Color(0.035, 0.026, 0.022, 0.56),
			Color(0.023, 0.018, 0.016, 0.74), Color(0.023, 0.018, 0.016, 0.82)])
		var texture := GradientTexture2D.new()
		texture.gradient = fade
		texture.width = 4
		texture.height = 160
		texture.fill_from = Vector2(0.0, 0.0)
		texture.fill_to = Vector2(0.0, 1.0)
		_dock_style = textured(texture, 0)
		_dock_style.expand_margin_left = 28
		_dock_style.expand_margin_right = 28
		_dock_style.expand_margin_bottom = 6
		for side in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
			_dock_style.set_content_margin(side, 0)
	return _dock_style

static func diamond(canvas: CanvasItem, point: Vector2, color: Color, size: float = 3.0) -> void:
	var points := PackedVector2Array([point + Vector2(0,-size), point + Vector2(size,0),
		point + Vector2(0,size), point + Vector2(-size,0), point + Vector2(0,-size)])
	canvas.draw_polyline(points, color, 1.0, true)

static func ribbon_rule(canvas: CanvasItem, start: Vector2, finish: Vector2) -> void:
	var color := Color(GILT, 0.72)
	canvas.draw_line(start + Vector2(4,0), finish - Vector2(4,0), color, 1.0, true)
	diamond(canvas, start, PALE, 3.0)
	diamond(canvas, finish, PALE, 3.0)

static func hero_rule(canvas: Control) -> void:
	canvas.draw_line(Vector2(8, canvas.size.y + 1), Vector2(1185, canvas.size.y + 1), Color(GILT, 0.32), 1.0, true)

static func _light_plate(fill: Color, rim: Color, bottom_only: bool = false) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = fill
	box.border_color = rim
	box.border_width_bottom = 1
	if not bottom_only:
		box.border_width_left = 1
		box.border_width_right = 1
		box.border_width_top = 1
		box.set_corner_radius_all(3)
	box.content_margin_left = 7.0
	box.content_margin_right = 7.0
	return box

static func mount(parent: Control, texture: Texture2D, at: Vector2, dimensions: Vector2, flip: bool = false) -> TextureRect:
	var art := TextureRect.new()
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	art.texture = texture
	art.flip_h = flip
	art.position = at
	art.size = dimensions
	parent.add_child(art)
	return art

static func action(button: Button, font: Font, primary: bool = false) -> void:
	for state in ["normal", "hover", "pressed", "hover_pressed", "disabled"]:
		var active: bool = state == "hover" or state == "hover_pressed"
		var down: bool = state == "pressed" or state == "hover_pressed"
		var style: StyleBox
		if primary:
			var tone := Color("#dfc6ac") if not active else Color("#ffffff")
			if down:
				tone = Color("#bb9684")
			if state == "disabled":
				tone = Color("#786c65")
			style = _strike_style(tone)
		else:
			var fill := Color(0.06, 0.043, 0.03, 0.22)
			if active:
				fill = Color(0.23, 0.15, 0.09, 0.68)
			if down:
				fill = Color(0.27, 0.15, 0.08, 0.82)
			style = _light_plate(fill, Color(GILT, 0.82 if active else 0.43), true)
		button.add_theme_stylebox_override(state, style)
	button.add_theme_stylebox_override("focus", focus())
	if button.get_theme_font("font") != font:
		button.add_theme_font_override("font", font)
	for name in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		button.add_theme_color_override(name, PALE)
	button.add_theme_color_override("font_disabled_color", Color(MUTED, 0.65))

# Objective & Action B: thin engraved bronze, translucent charcoal and lacquer.
# Independent scalable plates, never a screenshot or duplicate control.
static func _svg_texture(markup: String) -> ImageTexture:
	var image := Image.new()
	image.load_svg_from_string(markup)
	return ImageTexture.create_from_image(image)

static func _strike_style(tone: Color) -> StyleBoxTexture:
	if _strike_texture == null:
		_strike_texture = _svg_texture('<svg xmlns="http://www.w3.org/2000/svg" width="202" height="36" viewBox="0 0 202 36"><defs><linearGradient id="lacquer" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#762a20" stop-opacity="0.94"/><stop offset="0.48" stop-color="#461611" stop-opacity="0.91"/><stop offset="1" stop-color="#210d0a" stop-opacity="0.96"/></linearGradient></defs><path d="M17 1 H185 L201 18 L185 35 H17 L1 18 Z" fill="url(#lacquer)" stroke="#d5ad72" stroke-width="1.2"/><path d="M19 4 H183 L197 18 L183 32 H19 L5 18 Z" fill="none" stroke="#a87543" stroke-opacity="0.6" stroke-width="0.8"/><path d="M2 18 L8 14 L14 18 L8 22 Z M188 18 L194 14 L200 18 L194 22 Z" fill="#30150f" stroke="#dfb87e" stroke-width="1"/></svg>')
	# Corners and diamonds retain their proportions in the classic button.
	var box := textured(_strike_texture, 0, tone)
	for side in [SIDE_LEFT, SIDE_RIGHT]:
		box.set_texture_margin(side, 20)
		box.set_content_margin(side, 26 if side == SIDE_LEFT else 14)
	for side in [SIDE_TOP, SIDE_BOTTOM]:
		box.set_texture_margin(side, 8)
	return box

static func objective_plate() -> StyleBoxTexture:
	if _objective_style == null:
		var texture := _svg_texture('<svg xmlns="http://www.w3.org/2000/svg" width="250" height="108" viewBox="0 0 250 108"><defs><linearGradient id="shade" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#191715" stop-opacity="0.82"/><stop offset="0.65" stop-color="#16120f" stop-opacity="0.74"/><stop offset="1" stop-color="#332319" stop-opacity="0.64"/></linearGradient></defs><path d="M10 1 H237 L249 13 V95 L237 107 H10 L1 97 V11 Z" fill="url(#shade)" stroke="#bd8c56" stroke-opacity="0.82" stroke-width="1"/><path d="M12 4 H235 L246 15 V93 L235 104 H12 L4 95 V13 Z" fill="none" stroke="#5e452d" stroke-opacity="0.30" stroke-width="0.8"/></svg>')
		_objective_style = textured(texture, 13)
	return _objective_style

static func focus() -> StyleBoxFlat:
	var box := DS3.make_plate(Color.TRANSPARENT, PALE, 1, 0)
	box.draw_center = false
	return box

static func _tile_style(filled: bool, selected: bool, state: String) -> StyleBoxTexture:
	# Procedural nine-slot artwork, not a baked screenshot: chamfered edges,
	# a translucent gradient and a dashed add-slot perimeter.
	var key := "%s/%s/%s" % [filled, selected, state]
	if _tile_styles.has(key):
		return _tile_styles[key]
	var highlighted := selected or state == "hover" or state == "focus"
	var stroke := "#c89d65" if highlighted else "#796142"
	var rim_alpha := "0.88" if highlighted else ("0.74" if not filled else "0.43")
	var fill := "#35271b" if highlighted else "#211d18"
	var alpha := "0.78" if highlighted else ("0.50" if filled else "0.16")
	if state == "pressed":
		fill = "#56351e"
		alpha = "0.82"
	var dash := "" if filled else ' stroke-dasharray="5 5"'
	var svg := '<svg xmlns="http://www.w3.org/2000/svg" width="328" height="35" viewBox="0 0 328 35">' \
		+ '<defs><linearGradient id="ink" x2="0" y2="1"><stop offset="0" stop-color="%s" stop-opacity="%s"/><stop offset="1" stop-color="#100d0b" stop-opacity="0.39"/></linearGradient></defs>' % [fill, alpha] \
		+ '<path d="M10 1 H318 L326 10 L323 17 L326 25 L318 34 H10 L2 25 L5 17 L2 10 Z" fill="url(#ink)" stroke="%s" stroke-opacity="%s" stroke-width="1"%s/></svg>' % [stroke, rim_alpha, dash]
	var image := Image.new()
	image.load_svg_from_string(svg)
	var box := textured(ImageTexture.create_from_image(image), 0)
	_tile_styles[key] = box
	return box

static func order(button: Button, filled: bool, selected: bool) -> void:
	for state in ["normal", "hover", "pressed", "hover_pressed", "disabled"]:
		button.add_theme_stylebox_override(state, _tile_style(filled, selected, "pressed" if state == "hover_pressed" else state))
	button.add_theme_stylebox_override("focus", focus())

static func field(control: Control, font: Font) -> void:
	for state in ["normal", "hover", "pressed", "read_only"]:
		var highlight: bool = state == "hover" or state == "pressed"
		var style := _light_plate(Color(0.09, 0.067, 0.05, 0.81 if highlight else 0.59), Color(GILT, 0.9 if highlight else 0.55))
		style.content_margin_left = 9
		style.content_margin_right = 9
		control.add_theme_stylebox_override(state, style)
	control.add_theme_stylebox_override("focus", focus())
	control.add_theme_font_override("font", font)
	for name in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_uneditable_color", "caret_color"]:
		control.add_theme_color_override(name, COPY)
	if control is OptionButton:
		control.add_theme_constant_override("modulate_arrow", 1)
		var choices: PopupMenu = control.get_popup()
		choices.add_theme_font_override("font", font)
		choices.add_theme_color_override("font_color", PALE)
		choices.add_theme_color_override("font_hover_color", PALE.lightened(0.24))
		choices.add_theme_stylebox_override("panel", DS3.make_plate(DS3.OBSIDIAN, GILT, 1, 4))
		choices.add_theme_stylebox_override("hover", DS3.make_plate(Color("#42241d"), GILT, 0, 0))

static func etched_border(canvas: Control, selected: bool = false) -> void:
	var w := canvas.size.x
	var h := canvas.size.y
	var rim := PackedVector2Array([
		Vector2(7, 1), Vector2(w - 7, 1), Vector2(w - 1, 7), Vector2(w - 1, h - 7),
		Vector2(w - 7, h - 1), Vector2(7, h - 1), Vector2(1, h - 7), Vector2(1, 7), Vector2(7, 1),
	])
	canvas.draw_polyline(rim, Color("#21130e"), 3.0, true)
	canvas.draw_polyline(rim, PALE if selected else GILT.darkened(0.30), 1.0, true)
	for x in [2.0, w - 2.0]:
		canvas.draw_circle(Vector2(x, h * 0.5), 2.2, Color("#3b271a"), true, -1.0, true)
		canvas.draw_circle(Vector2(x, h * 0.5), 0.95, GILT, true, -1.0, true)

static func emblem(canvas: Control, role: String) -> void:
	var at := canvas.size * 0.5
	var radius := 14.0
	var fill := Color("#391e1a") if role != "ranger" else Color("#29251d")
	canvas.draw_circle(at, radius, Color("#0e0907"), true, -1.0, true)
	canvas.draw_circle(at, radius - 1.4, fill, true, -1.0, true)
	canvas.draw_arc(at, radius - 1.3, 0.0, TAU, 28, GILT, 1.0, true)
	canvas.draw_arc(at, radius - 3.1, 0.0, TAU, 24, GILT.darkened(0.45), 1.0, true)
	for direction in [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]:
		var tip: Vector2 = at + direction * radius
		canvas.draw_circle(tip, 1.4, PALE, true, -1.0, true)
	var shape: String = {"knight": "defense", "ranger": "bow", "mage": "book"}[role]
	glyph(canvas, shape, at, 0.83, PALE)

static func glyph(canvas: CanvasItem, kind: String, at: Vector2, scale: float, color: Color) -> void:
	canvas.draw_set_transform(at, 0.0, Vector2.ONE * scale)
	match kind:
		"defense":
			_path(canvas, [[-7,-7], [0,-9], [7,-7], [6,2], [3,6], [0,9], [-3,6], [-6,2], [-7,-7]], color)
			_path(canvas, [[0,-6], [0,6]], color)
		"assault":
			for direction in [-1.0, 1.0]:
				_path(canvas, [[-7*direction,-8], [-6*direction,-4], [4*direction,5], [8*direction,9]], color)
				_path(canvas, [[-7*direction,-8], [-3*direction,-7], [5*direction,4]], color)
				_path(canvas, [[0,7], [6*direction,1]], color)
		"hunt":
			canvas.draw_arc(Vector2.ZERO, 6.5, 0.0, TAU, 24, color, 1.5, true)
			for direction in [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]:
				canvas.draw_line(direction * 4.0, direction * 9.8, color, 1.4, true)
			canvas.draw_circle(Vector2.ZERO, 1.15, color, true, -1.0, true)
		"time":
			_path(canvas, [[-6,-7], [6,-7], [0,0], [6,7], [-6,7], [0,0], [-6,-7]], color)
		"end":
			_path(canvas, [[0,-7], [6,0], [0,7], [-6,0], [0,-7]], color)
			canvas.draw_circle(Vector2.ZERO, 1.6, color, true, -1.0, true)
		"bow":
			canvas.draw_arc(Vector2(-4, 0), 8, -1.27, 1.27, 18, color, 1.6, true)
			_path(canvas, [[-1,-8], [-1,8]], color)
			_path(canvas, [[-8,5], [7,-5], [3,-5]], color)
			_path(canvas, [[7,-5], [6,-1]], color)
		"book":
			_path(canvas, [[0,-5], [-4,-7], [-9,-6], [-9,5], [-4,4], [0,7], [4,4], [9,5], [9,-6], [4,-7], [0,-5], [0,7]], color)
			_path(canvas, [[-7,-3], [-3,-2]], color)
			_path(canvas, [[3,-2], [7,-3]], color)
	canvas.draw_set_transform(Vector2.ZERO)

static func _path(canvas: CanvasItem, corners: Array, color: Color) -> void:
	var points := PackedVector2Array()
	for corner in corners:
		points.append(Vector2(corner[0], corner[1]))
	canvas.draw_polyline(points, color, 1.65, true)
