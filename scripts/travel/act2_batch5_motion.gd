extends "res://scripts/travel/act2_batch4_motion.gd"
## Isolated riverside/road films calibrated against furniture and wheel geometry.
const RIVER_ROAD := preload("res://resources/travel/act2/batch5_motion.json")
const RIVER_ROAD_ROOT := "res://assets/pixel/travel/act2_batch5/"

static func supports_river_road_event(id: String, outcome: String) -> bool:
	return RIVER_ROAD.data.has(id) and RIVER_ROAD.data[id].branches.has(outcome)

func _event_profile(id: String) -> Dictionary:
	return RIVER_ROAD.data.get(id, {})

func _asset_root() -> String:
	return RIVER_ROAD_ROOT
