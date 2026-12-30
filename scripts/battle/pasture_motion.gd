extends Node2D
## Painted pasture only. Sample above the posts, never touch the playable soil.
const SURFACE := preload("res://shaders/bone_shepherd.gdshader")
const PATCHES := [
	Rect2(316, 0, 770, 316), Rect2(1086, 106, 138, 132), Rect2(66, 182, 176, 135)
]
var whistle: BoneShepherdWhistleController
var elapsed := 0.0
var warning := 0.0
var swing := -1.0
var _rushes := 0
var _plate: Texture2D


func mount(view: TextureRect) -> void:
	_plate = view.texture
	var surface := ShaderMaterial.new()
	surface.shader = SURFACE
	surface.set_shader_parameter("source_plate", _plate)
	material = surface
	# Sample the resolved whistle phase on this very frame.
	process_priority = 1
	view.resized.connect(_resize.bind(view))
	_resize(view)


func _resize(view: TextureRect) -> void:
	scale = view.size / _plate.get_size()


func bind_whistle(controller: BoneShepherdWhistleController) -> void:
	whistle = controller
	_rushes = whistle.rush_count if is_instance_valid(whistle) else 0
	swing = -1.0
	warning = 0.0
	_update_surface()


func sync_motion(enabled: bool, frozen: bool) -> void:
	if visible != enabled:
		visible = enabled
		bind_whistle(whistle)
	set_process(enabled and not frozen)


func _process(delta: float) -> void:
	elapsed += delta
	# The wind subsides even if the warning is interrupted. Only a committed
	# charge can strike the bell. Let its inertia decay after the lambs stop.
	warning = move_toward(warning, 0.0, delta * 3.2)
	if swing >= 0.0:
		swing += delta
		if swing >= 3.5:
			swing = -1.0
	if is_instance_valid(whistle):
		if whistle.phase == BoneShepherdWhistleController.TELEGRAPH:
			warning = clampf(1.0 - whistle.seconds_remaining / whistle.data.warning_seconds, 0.0, 1.0)
		if _rushes != whistle.rush_count:
			_rushes = whistle.rush_count
			swing = 0.0
	_update_surface()


func _update_surface() -> void:
	material.set_shader_parameter("elapsed", elapsed)
	material.set_shader_parameter("warning", warning)
	material.set_shader_parameter("rush_age", swing)


func _draw() -> void:
	for patch: Rect2 in PATCHES:
		draw_texture_rect_region(_plate, patch, patch)
