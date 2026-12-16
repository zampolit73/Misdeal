extends "res://scripts/dev/act2_living_paths_v15.gd"

# F6 only. Keep the two V15 backgrounds and the original encounter resources.
func _ready() -> void:
	super._ready()
	if isolated_encounter_review and road_card.id == FORK and _ritual_stage == null:
		_ritual_stage = preload("res://scripts/dev/act2_crossing_stage_v16.gd").new()
		_ritual_stage.mount(self)
