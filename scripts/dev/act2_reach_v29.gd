extends "res://scripts/dev/act2_granary_v24.gd"
var reach_enabled := true

func _ready() -> void:
	super._ready()
	if reach_enabled:
		_ritual_stage = preload("res://scripts/dev/act2_reach_stage_v29.gd").new()
		_ritual_stage.mount(self)
