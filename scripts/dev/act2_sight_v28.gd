extends "res://scripts/dev/act2_granary_v24.gd"
var sight_enabled := true

func _ready() -> void:
	super._ready()
	if sight_enabled:
		_ritual_stage = preload("res://scripts/dev/act2_sight_stage_v28.gd").new()
		_ritual_stage.mount(self)
