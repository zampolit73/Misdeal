extends "res://scripts/dev/act2_granary_v24.gd"
var flank_enabled := true

func _ready() -> void:
	super._ready()
	if flank_enabled:
		_ritual_stage = preload("res://scripts/dev/act2_flank_stage_v25.gd").new()
		_ritual_stage.mount(self)
