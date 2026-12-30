extends Node2D
## Terrace V1 only. The original atmosphere, candles and floor remain on the parent.
const SURFACE := preload("res://shaders/last_bell.gdshader")
const FLOCK := preload("res://scripts/battle/last_bell_flock.gd")
const PATCHES := [
	Rect2(226,0,86,222), Rect2(366,89,148,181),
	Rect2(566,51,91,211), Rect2(858,41,341,178)
]
const SETTLE := 4.1
var elapsed := 0.0
var age := -1.0
var flight := -1.0
var _flushed := false
var _plate: Texture2D
var _frozen := false
var _birds: FLOCK


func mount(view: TextureRect) -> void:
	_plate = view.texture
	var surface := ShaderMaterial.new()
	surface.shader = SURFACE
	surface.set_shader_parameter("source_plate", _plate)
	material = surface
	_birds = FLOCK.new()
	add_child(_birds)
	view.resized.connect(_resize.bind(view))
	_resize(view)


func _resize(view: TextureRect) -> void:
	scale = view.size / _plate.get_size()


func sync_motion(enabled: bool, frozen: bool) -> void:
	visible = enabled
	_frozen = frozen
	set_process(enabled and not frozen)
	if not enabled:
		age = -1.0
		flight = -1.0
		material.set_shader_parameter("age", age)
		_birds.advance(flight)


func strike() -> void:
	# Healing several allies (or two simultaneous casters) produces one swing.
	if not visible or _frozen or age >= 0.0:
		return
	age = 0.0
	if not _flushed:
		_flushed = true
		flight = 0.0


func _process(delta: float) -> void:
	elapsed += delta
	material.set_shader_parameter("elapsed", elapsed)
	if age >= 0.0:
		age += delta
		if age >= SETTLE:
			age = -1.0
		material.set_shader_parameter("age", age)
	if flight >= 0.0:
		flight += delta
		if flight >= 5.6:
			flight = -1.0
		_birds.advance(flight)


func _draw() -> void:
	for patch: Rect2 in PATCHES:
		draw_texture_rect_region(_plate, patch, patch)
