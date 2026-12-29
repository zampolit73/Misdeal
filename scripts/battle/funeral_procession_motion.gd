extends Node2D
## Cathedral B only. Each rectangle samples the original painting in plate space.
const SHADER := preload("res://shaders/funeral_procession.gdshader")
const PATCHES := [
	Rect2(6, 78, 101, 300), Rect2(198, 193, 120, 110), Rect2(324, 156, 84, 154),
	Rect2(524, 165, 136, 145), Rect2(663, 188, 178, 119), Rect2(841, 165, 87, 145),
	Rect2(980, 220, 89, 90), Rect2(1069, 200, 109, 103), Rect2(1180, 120, 96, 258),
]
var rite: LastRiteController
var elapsed := 0.0
var warning := 0.0
var revival_age := -1.0
var fury_age := -1.0
var _revivals := 0
var _plate: Texture2D


func mount(view: TextureRect, controller: LastRiteController) -> void:
	_plate = view.texture
	var surface := ShaderMaterial.new()
	surface.shader = SHADER
	surface.set_shader_parameter("source_plate", _plate)
	material = surface
	# Read the resolved combat state after the controller on the same frame.
	process_priority = 1
	view.resized.connect(_resize.bind(view))
	_resize(view)
	bind_rite(controller)
	queue_redraw()


func _resize(view: TextureRect) -> void:
	scale = view.size / _plate.get_size()


func bind_rite(controller: LastRiteController) -> void:
	rite = controller
	_revivals = rite.revive_count if is_instance_valid(rite) else 0
	revival_age = -1.0
	_sync_light(0.0)


func sync_motion(enabled: bool, frozen: bool) -> void:
	if visible != enabled:
		visible = enabled
		bind_rite(rite)
	set_process(enabled and not frozen)


func _process(delta: float) -> void:
	elapsed += delta
	_sync_light(delta)


func _sync_light(delta: float) -> void:
	warning = 0.0
	fury_age = -1.0
	if not is_instance_valid(rite) or rite.phase == LastRiteController.IDLE:
		revival_age = -1.0
	else:
		if rite.phase == LastRiteController.TELEGRAPH:
			warning = 1.0 - rite.seconds_remaining / rite.data.telegraph_seconds
		if rite.phase == LastRiteController.FURY:
			fury_age = rite.data.fury_seconds - rite.seconds_remaining
		if _revivals != rite.revive_count:
			_revivals = rite.revive_count
			revival_age = 0.0
		elif revival_age >= 0.0:
			revival_age += delta
			if revival_age >= 2.2:
				revival_age = -1.0
	material.set_shader_parameter("clock", Vector4(elapsed, warning, revival_age, fury_age))


func _draw() -> void:
	for patch: Rect2 in PATCHES:
		draw_texture_rect_region(_plate, patch, patch)
