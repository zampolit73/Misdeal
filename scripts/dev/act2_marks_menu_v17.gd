extends "res://scripts/dev/act2_arena_pilot.gd"

func card_ids() -> Array:
	return ["act2_pine_marks","act2_white_dust"]

func _paths_script() -> Script:
	return preload("res://scripts/dev/act2_marks_v17.gd")
