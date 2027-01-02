extends RefCounted
## Unmodified Liberation Serif 2.1.5 (SIL OFL 1.1).
## First editor scan must not preload an unimported TTF.
## Resolve each real face only when a live UI requests it.
const WIZARD_INK := Color("ffdcaa")
const WIZARD_SIZE := 23
const FONT_ROOT := "res://assets/fonts/liberation/LiberationSerif-"
static var _faces: Dictionary = {}

static func face(bold := false, italic := false) -> Font:
	var style := "BoldItalic" if bold and italic else ("Bold" if bold else ("Italic" if italic else "Regular"))
	if not _faces.has(style):
		var font := load(FONT_ROOT + style + ".ttf") as FontFile
		assert(font != null, "Bundled Liberation Serif face not imported: " + style)
		if font == null:
			push_error("Bundled font missing: " + style)
			return ThemeDB.fallback_font
		for letter in "АБВГДЕЁЖЗИЙКЛМНОПРСТУФХЦЧШЩЪЫЬЭЮЯабвгдеёжзийклмнопрстуфхцчшщъыьэюя0123456789«»—":
			assert(font.has_char(letter.unicode_at(0)), "Missing Cyrillic/punctuation in " + style)
		_faces[style] = font
	return _faces[style] as Font

# Flank the spoken line only where both marks fit. Draw in the label's
# local space so they share its reveal, clipping and mouse transparency.
static func style_voice(label: Label) -> void:
	label.add_theme_font_override("font", face(false, true))
	label.add_theme_color_override("font_color", WIZARD_INK)
	label.add_theme_color_override("font_shadow_color", Color("0b0705ee"))
	label.add_theme_constant_override("shadow_offset_y", 2)
	label.add_theme_constant_override("shadow_outline_size", 2)
	label.draw.connect(_voice_marks.bind(label))


static func _voice_marks(label: Label) -> void:
	if label.text.is_empty() or label.get_line_count() != 1:
		return
	var width := face(false, true).get_string_size(label.text, HORIZONTAL_ALIGNMENT_CENTER,
			-1, label.get_theme_font_size("font_size")).x
	var length := minf(72.0, floorf((label.size.x - width) * 0.5) - 20.0)
	if length < 19.0:
		return
	for side in [-1, 1]:
		var tip := (label.size * 0.5).round() + Vector2(side * (ceilf(width * 0.5) + 14.0), 0)
		var axis := Vector2(side, 0)
		var gold := Color("daa765bb")
		label.draw_colored_polygon(PackedVector2Array([tip - Vector2(3, 0), tip - Vector2(0, 2),
				tip + Vector2(3, 0), tip + Vector2(0, 2)]), gold)
		label.draw_polyline_colors(PackedVector2Array([tip + axis * 6, tip + axis * length]),
				PackedColorArray([gold, Color(gold, 0.0)]), 1.0, true)
