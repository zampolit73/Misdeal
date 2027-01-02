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
