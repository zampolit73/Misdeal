extends "res://scripts/travel/act2_batch2_motion.gd"
## Presentation-only films for the three road-side trade/debt events.
const MARKET := preload("res://resources/travel/act2/batch4_motion.json")
const MARKET_ROOT := "res://assets/pixel/travel/act2_batch4/"

static func supports_market_event(id: String, outcome: String) -> bool:
	return MARKET.data.has(id) and MARKET.data[id].branches.has(outcome)

func _event_profile(id: String) -> Dictionary:
	return MARKET.data.get(id, {})

func _asset_root() -> String:
	return MARKET_ROOT
