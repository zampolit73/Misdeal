extends RefCounted
## Physical Cards 1.0 · C2 Tarot. Decoration and motion only, no gameplay input.
const UNIFIED := preload("res://scripts/ui/unified_card_skin.gd")
const MOTION := preload("res://scripts/ui/ui_motion.gd")
const FACE := preload("res://assets/pixel/ui/physical_cards_c2/tarot_face.webp")
const VISUALS := ["DecisionFrame", "ChoiceArt", "ActionType", "Copy"]
const GOLD_INK := Color("e8cb95")
const BLOOD_INK := UNIFIED.NEGATIVE
const FREE_INK := UNIFIED.COPY
const MOTION_KEY := &"tarot_visual_motion"

static var _icons: Dictionary = {}

static func mount(frame: TextureRect) -> void:
	frame.texture = FACE
	var stock := Panel.new()
	stock.name = "PaperStock"
	stock.show_behind_parent = true
	frame.add_child(stock)
	UNIFIED.place(stock, Rect2(Vector2(1, 2), frame.size - Vector2(2, 0)))
	stock.add_theme_stylebox_override("panel", _stock(false))
	# A focus ring is ink, not a second metal border.
	var focus := frame.get_node("PaperFocus") as Panel
	var edge := StyleBoxFlat.new()
	edge.draw_center = false
	edge.set_border_width_all(1)
	edge.border_color = Color("f0d8b4b5")
	edge.set_corner_radius_all(12)
	focus.add_theme_stylebox_override("panel", edge)
	UNIFIED.place(focus, Rect2(Vector2(2, 2), frame.size - Vector2(4, 4)))

static func _stock(raised: bool) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color("60452f")
	style.set_corner_radius_all(11)
	style.shadow_color = Color(0.02, 0.01, 0.0, 0.78 if raised else 0.66)
	style.shadow_size = 10 if raised else 5
	style.shadow_offset = Vector2(2, 8 if raised else 4)
	return style

static func shade(frame: TextureRect, brightness: float, raised: bool = false) -> void:
	UNIFIED.shade_frame(frame, brightness)
	var stock := frame.get_node_or_null("PaperStock") as Panel
	if stock != null:
		stock.add_theme_stylebox_override("panel", _stock(raised))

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
	# Transform the four decorative layers around the same centre, NOT the
	# HBox-managed hit box. Hover cannot cause enter/exit oscillation or reflow.
	for name in VISUALS:
		var layer := button.get_node(name) as Control
		layer.set_meta("tarot_rest", layer.position)
		layer.pivot_offset = button.custom_minimum_size * 0.5 - layer.position

static func animate(button: Button, raised: bool, held: bool, tilt: float = 0.0) -> void:
	var tween := MOTION.replace_tween(button, MOTION_KEY)
	tween.set_parallel(true).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	var scale_value := Vector2.ONE * (0.985 if held else (1.016 if raised else 1.0))
	var lift := Vector2(0, -5 if raised and not held else 0)
	var duration := 0.09 if held else 0.15
	for name in VISUALS:
		var layer := button.get_node(name) as Control
		var rest: Vector2 = layer.get_meta("tarot_rest", layer.position)
		tween.tween_property(layer, "position", rest + lift, duration)
		tween.tween_property(layer, "scale", scale_value, duration)
		tween.tween_property(layer, "rotation", clampf(tilt, -0.009, 0.009) if raised and not held else 0.0, duration)

static func reset_motion(button: Button) -> void:
	MOTION.stop(button, MOTION_KEY)
	for name in VISUALS:
		var layer := button.get_node(name) as Control
		layer.position = layer.get_meta("tarot_rest", layer.position)
		layer.scale = Vector2.ONE
		layer.rotation = 0.0
