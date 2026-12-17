extends "res://scripts/dev/act2_granary_v24.gd"
var lunge_enabled := true

func _ready() -> void:
	super._ready()
	if lunge_enabled:
		_ritual_stage = preload("res://scripts/dev/act2_lunge_stage_v30.gd").new()
		_ritual_stage.mount(self)
