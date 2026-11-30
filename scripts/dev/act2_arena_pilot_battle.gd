extends "res://scripts/dev/act2_deck_battle.gd"
## Review accepted arenas plus isolated candidates; the normal deck never sees candidate IDs.

const PILOT_PLATES := {
	"act2_sack_under_canvas": "res://assets/pixel/battle/arenas/act2_southern_road/sack_under_canvas.webp",
	"act2_broken_signpost": "res://assets/pixel/battle/arenas/act2_southern_road/broken_signpost.webp",
	"act2_night_collectors": "res://assets/pixel/battle/arenas/act2_southern_road/night_collectors.webp",
	"act2_mill_channel": "res://assets/pixel/battle/arenas/act2_southern_road/mill_channel.webp",
	"act2_flour_on_boots": "res://assets/pixel/battle/arenas/act2_southern_road/flour_on_boots.webp",
	"act2_water_gate": "res://assets/pixel/battle/arenas/act2_southern_road/water_gate.webp",
}
# Retain the existing isolated review route with exactly the accepted floor.
# The full deck now owns the same art/floor contract; this preview no longer
# overrides it.
const PILOT_FLOOR := Rect2(110, 310, 1060, 132)


# The mill landscapes have a lower horizon. Translate the same-height walkable
# strip and deployment region down onto dry gravel or intact floorboards.
const CANDIDATE_ARENAS := {
	"act2_mill_channel": {"plate": PILOT_PLATES["act2_mill_channel"], "floor": Rect2(110, 385, 1060, 132), "placement": Rect2(140, 391, 395, 124)},
	"act2_flour_on_boots": {"plate": PILOT_PLATES["act2_flour_on_boots"], "floor": Rect2(110, 410, 1060, 132), "placement": Rect2(140, 416, 395, 124)},
	"act2_water_gate": {"plate": PILOT_PLATES["act2_water_gate"], "floor": Rect2(110, 390, 1060, 132), "placement": Rect2(140, 396, 395, 124)},
}

func _arena_profile() -> Dictionary:
	if CANDIDATE_ARENAS.has(road_card.id):
		return CANDIDATE_ARENAS[road_card.id]
	return super._arena_profile()
