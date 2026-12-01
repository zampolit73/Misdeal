extends "res://scripts/travel/act2_batch6_motion.gd"
## Early road films. Only exact previously resolved outcomes are supported.
const EARLY := preload("res://resources/travel/act2/batch8_motion.json")
const EARLY_ROOT := "res://assets/pixel/travel/act2_batch8/"

static func supports_early_event(id: String, outcome: String) -> bool:
	return EARLY.data.has(id) and EARLY.data[id].branches.has(outcome)

func _event_profile(id: String) -> Dictionary:
	return EARLY.data.get(id, {})

func _asset_root() -> String:
	return EARLY_ROOT
