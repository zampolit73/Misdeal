extends Control
## One member of the battle party, painted in a 418 × 184 local canvas.
## No input, tweens or battle state here. The owner supplies the same reversible
## fold for all portraits, even when a second wave starts early.
const SKIN := preload("res://scripts/battle/planning/battle_plan_skin.gd")
const GLASS := preload("res://assets/pixel/ui/development_a1/paths.webp")
const FRAME := preload("res://assets/pixel/ui/combat_hud_v1/orders_frame.webp")
const GILT := preload("res://assets/pixel/ui/squad_dossier_d287/gilt_corner.webp")
const CROP := {
	"knight": Rect2(92, 4, 304, 380),
	"ranger": Rect2(499, 55, 304, 380),
	"mage": Rect2(1021, 4, 304, 380),
}
const TINT := {"knight": Color("b54e33"), "ranger": Color("418569"), "mage": Color("9962bc")}
const GOLD := Color("b38554")
const LIGHT := Color("ffda8c")
const BONE := Color("fcf0d7")
const INK := Color("100b0a")
const STAGES := ["I", "II", "III"]
const SLOTS := [Vector2(169, 147), Vector2(212, 147), Vector2(255, 147)]

var _plate: Control
var _window: Control
var _wing: Control
var _ring: Control
var _frame: StyleBoxTexture
var _data: Dictionary
var _time := 0.0
var _crop: Rect2
var _tone: Color
var _ratio := 1.0
var _health := ""
var _turn := 0.0

func _init() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	texture_filter = TEXTURE_FILTER_LINEAR
	size = Vector2(418, 184)
	_frame = SKIN.textured(FRAME, 28)
	_plate = _layer("Plaque", _draw_plate)
	_plate.pivot_offset = Vector2(209, 169)
	_wing = _layer("LiveOrder", _draw_wing)
	_window = _layer("Glass", _draw_window)
	_ring = _layer("Pendant", _draw_ring)

func _layer(key: String, paint: Callable) -> Control:
	var layer := Control.new()
	layer.name = key
	layer.mouse_filter = MOUSE_FILTER_IGNORE
	layer.hide()
	add_child(layer)
	layer.draw.connect(paint)
	return layer

func set_data(data: Dictionary, collapse: float, seconds: float, arch_scale := 1.0) -> void:
	var a := clampf(collapse, 0.0, 1.0)
	var q := smoothstep(0.0, 0.96, a)
	var flight := sin(PI * q)
	var hp := maxf(0.0, data.hp)
	var cap := maxf(1.0, data.max_hp)
	var changed := is_same(_data, data) or _data != data
	_data = data
	_crop = CROP.get(data.role, CROP.knight)
	_tone = TINT.get(data.role, TINT.knight)
	_time = seconds
	_ratio = clampf(hp / cap, 0.0, 1.0)
	_health = "%s / %d" % [str(roundf(hp * 10.0) / 10.0).trim_suffix(".0").replace(".", ","), ceili(cap)]
	_turn = TAU * smoothstep(0.0, 0.46, float(data.change))
	_plate.position = Vector2(0, a * 116.0)
	_plate.scale = Vector2.ONE * (1.0 - a * 0.16)
	_show(_plate, 1.0 - smoothstep(0.10, 0.79, a), changed)
	var wing := smoothstep(0.38, 0.97, a)
	_wing.position = Vector2(209, 111 + (1.0 - wing) * 70)
	_show(_wing, wing, changed)
	var center := Vector2(81, 171 - 82 * arch_scale).lerp(Vector2(104, 109), q) - Vector2(0, 31 * flight)
	_window.position = center
	_window.scale = Vector2.ONE * lerpf(arch_scale, 0.36, a)
	_show(_window, 1.0 - smoothstep(0.30, 0.60, a), true)
	_ring.position = center
	_ring.rotation = flight * 0.32
	_ring.scale = Vector2.ONE * (1.0 - q * 0.15)
	_show(_ring, smoothstep(0.25, 0.66, a), changed)

func _show(part: Control, weight: float, redraw: bool) -> void:
	if weight <= 0.001:
		part.hide()
		return
	if redraw or not part.visible:
		part.queue_redraw()
	part.modulate.a = weight
	part.show()

func _copy(canvas: Control, value: String, left: int, y: int, width: int, point: int, tint: Color,
		right := false, bold := true, italic := false) -> void:
	if value.is_empty():
		return
	var font := SKIN.serif(bold, italic)
	while point > 14 and font.get_string_size(value, HORIZONTAL_ALIGNMENT_LEFT, -1, point).x > width:
		point -= 1
	if font.get_string_size(value, HORIZONTAL_ALIGNMENT_LEFT, -1, point).x > width:
		while value.length() > 1 and font.get_string_size(value + "…", HORIZONTAL_ALIGNMENT_LEFT, -1, point).x > width:
			value = value.left(-1)
		value += "…"
	var at := Vector2(left, roundf(y + (font.get_ascent(point) - font.get_descent(point)) * 0.5))
	var alignment := HORIZONTAL_ALIGNMENT_RIGHT if right else HORIZONTAL_ALIGNMENT_LEFT
	canvas.draw_string_outline(font, at, value, alignment, width, point, 2, Color("070405ee"))
	canvas.draw_string(font, at, value, alignment, width, point, tint)

func _gem(canvas: Control, at: Vector2, r: float, tint: Color, h := 1.0) -> void:
	var half := Vector2(r, 0)
	var rise := Vector2(0, r * h)
	canvas.draw_colored_polygon(PackedVector2Array([at - half, at - rise, at + half, at + rise]), tint)

func _pane(canvas: Control, edge: PackedVector2Array, bounds: Rect2) -> void:
	var uv := PackedVector2Array()
	for p in edge:
		var unit := ((p - bounds.position) / bounds.size).clamp(Vector2.ZERO, Vector2.ONE)
		uv.append((_crop.position + unit * _crop.size) / GLASS.get_size())
	canvas.draw_colored_polygon(edge, Color.WHITE if _data.alive else Color("5b5251"), uv, GLASS)

func _draw_plate() -> void:
	var p := _plate
	p.draw_style_box(_frame, Rect2(6, 35, 404, 138))
	p.draw_texture_rect_region(GLASS, Rect2(12, 42, 393, 124), _crop, Color(1, 1, 1, 0.16))
	p.draw_rect(Rect2(12, 42, 393, 124), Color(_tone, 0.12))
	p.draw_rect(Rect2(134, 42, 271, 124), Color("0a070ac0"))
	p.draw_texture_rect(GILT, Rect2(377, 42, -24, 24), false)
	p.draw_texture_rect(GILT, Rect2(377, 141, -24, -24), false)
	if _data.editing:
		p.draw_rect(Rect2(9, 38, 399, 132), LIGHT, false, 1)
	_copy(p, _data.hero, 155, 62, 127, 24, BONE)
	_copy(p, _health, 282, 63, 104, 18, _hp_color(), true)
	_draw_hp()
	if not _data.alive:
		SKIN.glyph(p, "defense", Vector2(170, 122), 1.3, GOLD)
		_copy(p, "Выбыл из боя", 195, 123, 190, 21, Color("cbb89c"), false, false, true)
		return
	p.draw_rect(Rect2(155, 102, 23, 22), INK)
	p.draw_rect(Rect2(155, 102, 23, 22), GOLD, false)
	var stage: String = STAGES[clampi(_data.step, 0, 2)]
	_copy(p, stage, 166 - roundi(SKIN.serif(true).get_string_size(stage, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x * 0.5), 113, 22, 14, LIGHT)
	_copy(p, _data.label, 185, 114, 93, 21, LIGHT)
	_copy(p, _data.timer, 278, 114, 108, 18, BONE, true, false)
	_copy(p, _data.target, 277, 148, 109, 16, Color("e2cdaa"), true, false, true)
	p.draw_line(SLOTS[0], SLOTS[2], GOLD, 1)
	for i in 3:
		var assigned: bool = i < _data.orders.size()
		var action: String = _data.orders[i] if assigned else ""
		var enabled: bool = i <= _data.orders.size()
		_coin(p, SLOTS[i], action, i == _data.step and assigned, i == _data.hover and enabled, enabled)

func _hp_color() -> Color:
	return Color("ffa083") if _ratio < 0.30 else Color("fbe6ba")

func _draw_hp() -> void:
	var p := _plate
	var bar := Rect2(157, 81, 227, 7)
	p.draw_rect(bar.grow(2), INK)
	p.draw_rect(bar.grow(2), GOLD, false)
	p.draw_rect(Rect2(bar.position, Vector2(227 * clampf(_data.trail, _ratio, 1.0), 7)), LIGHT)
	bar.size.x *= _ratio
	var low := _ratio < 0.30
	p.draw_rect(bar, Color("a3372c") if low else Color("326652"))
	bar.position.y += 1
	bar.size.y = 4
	p.draw_rect(bar, Color("fc7770") if low else Color("74b897"))
	p.draw_line(bar.position, bar.position + Vector2(bar.size.x, 0), Color("ffe1a7") if low else Color("b6efd3"), 1)
	for i in range(1, 4):
		p.draw_rect(Rect2(157 + 227 * i * 0.25, 81, 1, 7), Color("120909a0"))

func _coin(p: Control, at: Vector2, action: String, active: bool, hot := false, enabled := true) -> void:
	var lit := active or hot
	var rim := LIGHT if lit else GOLD if enabled else Color("584633")
	if hot:
		p.draw_circle(at, 19, Color("f4ae4844"), true, -1, true)
		p.draw_circle(at, 19, BONE, false, 1.5, true)
	p.draw_circle(at + Vector2.DOWN, 17, INK, true, -1, true)
	p.draw_circle(at, 15, Color("763b17") if lit else INK, true, -1, true)
	p.draw_circle(at, 15, rim, false, 1.5, true)
	p.draw_circle(at, 12, Color(rim, 0.65), false, 1, true)
	match action:
		"":
			for axis in [Vector2.RIGHT, Vector2.UP]:
				p.draw_line(at - axis * 5, at + axis * 5, rim, 1.5)
		"defiance", "formation":
			SKIN.glyph(p, "defense", at, 1.0, rim)
		"sacrifice":
			SKIN.glyph(p, "end", at, 1.15, rim)
		_:
			SKIN.glyph(p, action, at, 0.95, BONE if lit else rim)

func _draw_wing() -> void:
	var p := _wing
	var points := PackedVector2Array([Vector2(-130,-41), Vector2(137,-41), Vector2(154,-24),
		Vector2(146,0), Vector2(154,24), Vector2(137,41), Vector2(-130,41)])
	p.draw_colored_polygon(points, Color("0f0b0cea"))
	p.draw_polyline(points, Color("987343aa"), 1, true)
	for side in [-1, 1]:
		var y := 41.0 * float(side)
		p.draw_line(Vector2(-130, y), Vector2(137, y), Color("cf9d5c"), 1.25)
		p.draw_line(Vector2(-130, y - 3 * side), Vector2(128, y - 3 * side), Color("67472a"), 1)
		_gem(p, Vector2(137, y), 2.5, LIGHT, 1.6)
		for i in 3:
			var x := -120.0 + i * 6
			p.draw_colored_polygon(PackedVector2Array([Vector2(x + 6, y - 5 * side),
				Vector2(x - 10 - i * 3, y - (2 + i * 7) * side), Vector2(x + 1, y - (9 + i * 5) * side)]), GOLD)
	_copy(p, _data.hero, -55, -14, 103, 23, BONE)
	_copy(p, _health, 48, -13, 83, 17, _hp_color(), true)
	p.draw_line(Vector2(-55, 1), Vector2(131, 1), Color("795735"), 1)
	if _data.alive:
		var emphasis := 1.0 - smoothstep(0.0, 0.70, float(_data.change))
		_copy(p, _data.label, -55, 19, 95, 19, LIGHT.lerp(BONE, emphasis))
		_copy(p, _data.timer, 40, 19, 91, 17, BONE, true, false)
	else:
		_copy(p, "Выбыл из боя", -55, 18, 185, 19, Color("cbb89c"), false, false, true)

func _draw_ring() -> void:
	var p := _ring
	p.draw_circle(Vector2(0, 2), 49, INK, true, -1, true)
	p.draw_circle(Vector2.ZERO, 48, GOLD, false, 1.5, true)
	p.draw_circle(Vector2.ZERO, 40, LIGHT, false, 2, true)
	var circle := PackedVector2Array()
	for i in 64:
		circle.append(Vector2.from_angle(i * TAU / 64.0) * 39.0)
	_pane(p, circle, Rect2(-39, -43.68, 78, 97.5))
	p.draw_circle(Vector2.ZERO, 39, Color(_tone, 0.09), true, -1, true)
	if _data.flash > 0.0:
		p.draw_circle(Vector2.ZERO, 39, Color(Color("ff643e"), _data.flash * 0.48), true, -1, true)
	for i in 48:
		var radial := Vector2.from_angle(i * TAU / 48.0)
		p.draw_line(radial * 46.0, radial * 48.0, LIGHT, 1, true)
	for side in [-1, 1]:
		_gem(p, Vector2(50 * side, 0), 5, INK)
		_gem(p, Vector2(50 * side, 0), 3, LIGHT)
	if _data.alive:
		var start := -PI * 0.5
		var tail := clampf(_data.trail, _ratio, 1.0)
		if tail > _ratio:
			p.draw_arc(Vector2.ZERO, 43.5, start, start + tail * TAU, 84, LIGHT, 4.5, true)
		if _ratio > 0.0:
			p.draw_arc(Vector2.ZERO, 43.5, start, start + _ratio * TAU, 84,
				Color("ff7959") if _ratio < 0.3 else Color("83d4b6"), 4.5, true)
		for axis in [Vector2.RIGHT, Vector2.DOWN, Vector2.LEFT, Vector2.UP]:
			p.draw_line(axis * 41.0, axis * 46.0, INK, 1.5, true)
		_coin(p, Vector2(0, 47), _data.tactic, true)
		if _turn < TAU:
			_gem(p, Vector2(0, 47) + Vector2.from_angle(_turn) * 15.0, 3.5, BONE)
	else:
		SKIN.glyph(p, "assault", Vector2.ZERO, 1.8, Color("dfb796"))

func _arch(rad: float, top: float, bottom: float) -> PackedVector2Array:
	var shape := PackedVector2Array([Vector2(-rad, bottom)])
	var peak := Vector2(0, top)
	for side in [-1.0, 1.0]:
		var post := Vector2(rad * side, top + 1.3 * rad)
		var first := Vector2(post.x, top + 0.68 * rad)
		var last := Vector2(0.52 * post.x, top + 0.34 * rad)
		for j in 10:
			var phase := j / 10.0 if side < 0 else 1.0 - j / 10.0
			shape.append(post.bezier_interpolate(first, last, peak, phase))
	shape.append(Vector2(rad, top + 1.3 * rad))
	shape.append(Vector2(rad, bottom))
	return shape

func _draw_window() -> void:
	var p := _window
	for side in [-1, 1]:
		for i in 2:
			var x := float((57 + i * 7) * side)
			var top := -55.0 + i * 18
			p.draw_rect(Rect2(x - 4, top, 8, 81 - top), INK)
			p.draw_rect(Rect2(x - 2, top, 4, 81 - top), Color("715032"))
			p.draw_line(Vector2(x - side, top), Vector2(x - side, 81), GOLD, 1)
			for y in [top + 14, top + 18, top + 38, top + 40, 62, 66, 71]:
				p.draw_rect(Rect2(x - 5, y, 10, 1.5), GOLD)
			_gem(p, Vector2(x, top), 4.5, GOLD, 2.8)
			_gem(p, Vector2(x, top - 4), 2.5, LIGHT, 1.9)
		p.draw_line(Vector2(0, -78), Vector2(side * 59, -48), GOLD, 2, true)
		_gem(p, Vector2(39 * side, -55), 6, GOLD)
		_gem(p, Vector2(39 * side, -55), 3, INK)
	var rim := _arch(55, -81, 82)
	p.draw_colored_polygon(rim, INK)
	p.draw_polyline(rim, GOLD, 1.5, true)
	p.draw_polyline(_arch(52, -78, 78), Color("885632"), 3, true)
	p.draw_polyline(_arch(49, -74, 74), LIGHT, 1, true)
	var glass := _arch(46, -71, 68)
	_pane(p, glass, Rect2(-55, -66, 110, 137.5))
	var pulse := (sin(_time * 2.8 + _crop.position.x) + 1.0) * 0.055
	p.draw_colored_polygon(glass, Color(_tone, 0.07 + pulse))
	if _ratio < 1.0:
		var level := -71.0 + (1.0 - _ratio) * 139.0
		var shade := PackedVector2Array([Vector2(-47, -72), Vector2(47, -72),
			Vector2(47, level), Vector2(-47, level)])
		for mask in Geometry2D.intersect_polygons(glass, shade):
			p.draw_colored_polygon(mask, Color("08060899"))
	if _data.flash > 0.0:
		p.draw_colored_polygon(glass, Color(Color("ff7849"), _data.flash * 0.50))
	if _ratio < 0.34:
		p.draw_polyline(PackedVector2Array([Vector2(-46,-36),Vector2(-15,-11),Vector2(-21,-6),
			Vector2(8,9),Vector2(6,28),Vector2(30,52)]), Color("ffce92bd"), 1.2, true)
		p.draw_polyline(PackedVector2Array([Vector2(-16,-11),Vector2(-16,-35),Vector2(0,-45)]), Color("fbc987a0"), 1.0, true)
	for side in [-1, 1]:
		var x := float(side * 51)
		p.draw_rect(Rect2(x - 3, -18, 6, 82), Color("5a3719"))
		p.draw_line(Vector2(x + side, -18), Vector2(x + side, 64), LIGHT, 1.0)
		for y in [-21, -17, 46, 53, 57]:
			p.draw_rect(Rect2(x - 5, y, 10, 1.5), GOLD)
		_gem(p, Vector2(x, 25), 3, LIGHT, 2.6)
	_gem(p, Vector2(0, -76), 6, LIGHT, 1.7)
	_gem(p, Vector2(0, -76), 4, INK, 1.7)
	_gem(p, Vector2(0, -76), 2, LIGHT, 1.7)
	p.draw_rect(Rect2(-63, 67, 126, 16), Color("754c24"))
	for y in [67, 74, 77, 81]:
		p.draw_line(Vector2(-63, y), Vector2(63, y), LIGHT if y == 67 or y == 77 else INK, 1.5)
	for j in range(-3, 4):
		_gem(p, Vector2(j * 15, 71), 2.5, INK)
	for j in 7:
		var t := fposmod(j * 0.617 + _time * 0.17, 1.0)
		var mote := Vector2(-35 + fposmod(j * 17.1, 76.0) + sin(_time * 2 + j) * 4, 61 - 88 * t)
		p.draw_circle(mote, 1.1 * sin(PI * t), Color("ffd895bd"), true, -1, true)
