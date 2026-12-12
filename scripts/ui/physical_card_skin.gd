extends RefCounted
## Physical Cards C · event-choice motion delegates to the shared card behavior.
## Decoration and tactile response only; no gameplay input or state mutation.
const UNIFIED := preload("res://scripts/ui/unified_card_skin.gd")
const VISUALS := ["DecisionFrame", "ChoiceArt", "DecisionPrintedAperture", "ActionType", "Copy"]
const GOLD_INK := Color("e8cb95")
const BLOOD_INK := UNIFIED.NEGATIVE
const FREE_INK := UNIFIED.COPY

static var _icons: Dictionary = {}

static func shade(frame: TextureRect, brightness: float, raised: bool = false) -> void:
	UNIFIED.shade_frame(frame, brightness, raised)

static func rule(parent: Control, area: Rect2) -> void:
	var line := ColorRect.new()
	line.color = Color("b3956055")
	parent.add_child(line)
	UNIFIED.place(line, area)

static func seal(parent: Control, area: Rect2, kind: String) -> void:
	# Small original printed symbols; no external assets or fonts.
	if not _icons.has(kind):
		var body := ""
		if kind == "gold":
			body = '<g stroke="#e1b76c" stroke-width="1.6" stroke-linejoin="round"><path d="M10 31v5c0 4 11 6 18 4v-5" fill="#79502d"/><ellipse cx="20" cy="31" rx="10" ry="4.7" fill="#ab7738"/><path d="M24 14v13c0 3.5 12 3.5 16 0V14Z" fill="#825329"/><ellipse cx="32" cy="14" rx="8" ry="4.5" fill="#c39450"/><path d="M24 19q8 6 16 0M24 23q8 6 16 0" fill="none"/><path d="M10 25v6c0 4 13 5 20 1v-7" fill="#895c30"/><ellipse cx="20" cy="25" rx="10" ry="5" fill="#ce9a4e"/></g>'
		elif kind == "blood":
			body = '<path d="M24 39C20 34 9 28 9 19c0-10 11-12 15-4 4-8 15-6 15 4 0 9-11 15-15 20Z" fill="#843f39" stroke="#e7a093" stroke-width="1.6"/><path d="M15 22h5l3-5 4 10 3-5h5" fill="none" stroke="#f2b6a6" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>'
		else:
			return
		var ink := "#ad8150" if kind == "gold" else "#9b554a"
		var svg := '<svg xmlns="http://www.w3.org/2000/svg" width="48" height="48" viewBox="0 0 48 48"><circle cx="24" cy="24" r="22" fill="#1c1715" stroke="%s" stroke-width="1.4"/>%s</svg>' % [ink, body]
		var image := Image.new()
		if image.load_svg_from_string(svg) != OK:
			return
		_icons[kind] = ImageTexture.create_from_image(image)
	var icon := TextureRect.new()
	icon.name = "Printed" + kind.capitalize()
	icon.texture = _icons[kind]
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	parent.add_child(icon)
	UNIFIED.place(icon, area)

static func prepare_motion(button: Button) -> void:
	UNIFIED.prepare_physical_layers(button, VISUALS, "event")

static func animate(button: Button, raised: bool, held: bool, tilt: Vector2 = Vector2.ZERO) -> void:
	var layers: Array = button.get_meta("physical_layers", [])
	UNIFIED.animate_physical_layers(button, layers, raised, held, tilt)

static func reset_motion(button: Button) -> void:
	var layers: Array = button.get_meta("physical_layers", [])
	UNIFIED.reset_physical_layers(button, layers)
