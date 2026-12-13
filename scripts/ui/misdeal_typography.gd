extends RefCounted
## Exact, unmodified Liberation Serif 2.1.5 (SIL OFL 1.1).
## Preserve authored sizes and select real font faces.
const REGULAR := preload("res://assets/fonts/liberation_serif/LiberationSerif-Regular.ttf")
const BOLD := preload("res://assets/fonts/liberation_serif/LiberationSerif-Bold.ttf")
const ITALIC := preload("res://assets/fonts/liberation_serif/LiberationSerif-Italic.ttf")
const BOLD_ITALIC := preload("res://assets/fonts/liberation_serif/LiberationSerif-BoldItalic.ttf")

static func face(bold := false, italic := false) -> Font:
	if bold:
		return BOLD_ITALIC if italic else BOLD
	return ITALIC if italic else REGULAR
