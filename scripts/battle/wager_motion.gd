extends Node2D
## Child of the V1 painting. Only the gallery above the battle floor is sampled.
const GALLERY := Rect2(0, 0, 1280, 288)
const SURFACE := preload("res://shaders/death_wager.gdshader")

var elapsed := 0.0
var toss_age := -1.0
var _started := false
var _plate: Texture2D


func mount(view: TextureRect) -> void:
	_plate = view.texture
	var surface := ShaderMaterial.new()
	surface.shader = SURFACE
	surface.set_shader_parameter("source_plate", _plate)
	material = surface
	view.resized.connect(_resize.bind(view))
	_resize(view)


func _resize(view: TextureRect) -> void:
	scale = view.size / _plate.get_size()


func sync_motion(enabled: bool, frozen: bool) -> void:
	visible = enabled
	set_process(enabled and not frozen)
	if not enabled:
		toss_age = -1.0
		material.set_shader_parameter("toss_age", toss_age)


func place_bet() -> void:
	if _started:
		return
	_started = true
	if visible and is_processing():
		toss_age = 0.0
		material.set_shader_parameter("toss_age", toss_age)


func _process(delta: float) -> void:
	elapsed += delta
	material.set_shader_parameter("elapsed", elapsed)
	if toss_age >= 0.0:
		toss_age += delta
		if toss_age > 8.0:
			toss_age = -1.0
		material.set_shader_parameter("toss_age", toss_age)


func _draw() -> void:
	draw_texture_rect_region(_plate, GALLERY, GALLERY)
