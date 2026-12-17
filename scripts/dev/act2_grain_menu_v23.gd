extends "res://scripts/dev/act2_arena_pilot.gd"

func card_ids() -> Array:
	return ["act2_sack_under_canvas","act2_sealed_granary"]

func _paths_script() -> Script:
	return preload("res://scripts/dev/act2_grain_v23.gd")
