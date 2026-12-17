extends "res://scripts/dev/act2_granary_v24.gd"
var clearance_enabled := true

func _ready() -> void:
	super._ready()
	if clearance_enabled:
		_ritual_stage = preload("res://scripts/dev/act2_clearance_stage_v26.gd").new()
		_ritual_stage.mount(self)
