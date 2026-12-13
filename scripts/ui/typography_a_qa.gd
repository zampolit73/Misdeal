extends RefCounted
## QA-only font access. Do not rely on host-installed families in variant B.
static var _faces: Dictionary = {}
static func enabled() -> bool:
	return OS.get_environment("MISDEAL_FONT_QA") == "liberation"

static func face(bold := false, italic := false) -> Font:
	var style := "BoldItalic" if bold and italic else ("Bold" if bold else ("Italic" if italic else "Regular"))
	if not _faces.has(style):
		var font := load("res://assets/fonts/typography_qa/LiberationSerif-" + style + ".ttf") as FontFile
		assert(font != null, "Missing typography QA font")
		for letter in "АБВГДЕЁЖЗИЙКЛМНОПРСТУФХЦЧШЩЪЫЬЭЮЯабвгдеёжзийклмнопрстуфхцчшщъыьэюя0123456789«»—":
			assert(font.has_char(letter.unicode_at(0)), "Missing Cyrillic/punctuation in " + style)
		_faces[style] = font
	return _faces[style] 
