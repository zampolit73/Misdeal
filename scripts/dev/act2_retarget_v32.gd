extends "res://scripts/dev/act2_recovery_v31.gd"

func _ready() -> void:
	recovery_enabled = false
	super._ready()
	_ritual_stage = preload("res://scripts/dev/act2_retarget_stage_v32.gd").new()
	_ritual_stage.mount(self)
