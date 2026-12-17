extends "res://scripts/dev/act2_granary_v24.gd"
var angle_enabled := true

func _ready() -> void:
	super._ready()
	if angle_enabled:
		_ritual_stage = preload("res://scripts/dev/act2_angle_stage_v27.gd").new()
		_ritual_stage.mount(self)
