extends "res://scripts/dev/act2_arena_pilot.gd"

func card_ids() -> Array:
	return ["act2_pine_wind","act2_white_dust"]

func _paths_script() -> Script:
	return preload("res://scripts/dev/act2_wind_v18.gd")
