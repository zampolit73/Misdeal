extends "res://scripts/dev/act2_granary_v24.gd"
var recovery_enabled := true

func _ready() -> void:
	super._ready()
	if recovery_enabled:
		_ritual_stage = preload("res://scripts/dev/act2_recovery_stage_v31.gd").new()
		_ritual_stage.mount(self)
