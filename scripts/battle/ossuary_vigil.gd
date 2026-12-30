extends Node2D
## A single clock for the three hanging lamps and the stone choir.
## Only the encounter's painted V2 wall has these anchors.
const VIGIL := preload("res://shaders/ossuary_vigil.gdshader")
const PATCHES := [
	Rect2(0, 0, 146, 278), Rect2(302, 0, 104, 230), Rect2(1014, 0, 120, 221),
	Rect2(485, 32, 68, 165), Rect2(874, 32, 66, 165), Rect2(597, 9, 238, 279),
]
const ECHO_SECONDS := 3.25
const LAMPS := [Vector2(68, 177), Vector2(353, 165), Vector2(1068, 134)]
var elapsed := 0.0
var age := -1.0
var _clock := ShaderMaterial.new()
var _plate: Texture2D
var _glow: Node2D


func mount(view: TextureRect) -> void:
	_plate = view.texture
	_clock.shader = VIGIL
	_clock.set_shader_parameter("source_plate", _plate)
	material = _clock
	_glow = Node2D.new()
	_glow.name = "FlyingCoals"
	add_child(_glow)
	_glow.draw.connect(_coals)
	view.resized.connect(_fit.bind(view))
	_fit(view)


func _fit(view: TextureRect) -> void:
	scale = view.size / _plate.get_size()


func _draw() -> void:
	for patch: Rect2 in PATCHES:
		draw_texture_rect_region(_plate, patch, patch)


func enable_motion(enabled: bool) -> void:
	visible = enabled
	if not enabled:
		age = -1.0
		_clock.set_shader_parameter("age", age)


func answer() -> void:
	# One bell can heal several targets on the same frame.
	if visible and age < 0.0:
		age = 0.0
		_clock.set_shader_parameter("age", age)


func advance(delta: float) -> void:
	elapsed += delta
	_clock.set_shader_parameter("elapsed", elapsed)
	if age >= 0.0:
		age += delta
		if age >= ECHO_SECONDS:
			age = -1.0
		_clock.set_shader_parameter("age", age)
	_glow.queue_redraw()


func _coals() -> void:
	for lamp in LAMPS.size():
		var anchor: Vector2 = LAMPS[lamp]
		for i in 7:
			var seed_phase := float(i * 17 + lamp * 5)
			var life := fposmod(elapsed * (0.66 + 0.18 * sin(seed_phase)) + seed_phase * 0.37, 1.0)
			var drift := 9.0 * sin(seed_phase) + 8.0 * life * sin(seed_phase + 3.0 * life)
			var lift := 14.0 + life * (63.0 + 21.0 * cos(seed_phase))
			var pos := (anchor + Vector2(drift, -lift)).round()
			var intensity := sin(PI * life)
			_glow.draw_rect(Rect2(pos, Vector2(1, 2)), Color(1, 0.54, 0.16, 0.85 * intensity))
			_glow.draw_rect(Rect2(pos - Vector2.ONE, Vector2(3, 4)), Color(1, 0.25, 0.04, 0.13 * intensity))
