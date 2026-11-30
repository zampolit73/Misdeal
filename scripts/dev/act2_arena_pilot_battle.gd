extends "res://scripts/dev/act2_deck_battle.gd"
## Review accepted arenas plus isolated candidates; the normal deck never sees candidate IDs.

const PILOT_PLATES := {
	"act2_sack_under_canvas": "res://assets/pixel/battle/arenas/act2_southern_road/sack_under_canvas.webp",
	"act2_broken_signpost": "res://assets/pixel/battle/arenas/act2_southern_road/broken_signpost.webp",
	"act2_night_collectors": "res://assets/pixel/battle/arenas/act2_southern_road/night_collectors.webp",
	"act2_mill_channel": "res://assets/pixel/battle/arenas/act2_southern_road/mill_channel_scale_v2.webp",
	"act2_flour_on_boots": "res://assets/pixel/battle/arenas/act2_southern_road/flour_on_boots_scale_v2.webp",
	"act2_water_gate": "res://assets/pixel/battle/arenas/act2_southern_road/water_gate_scale_v2.webp",
	"act2_watchtower_whistle": "res://assets/pixel/battle/arenas/act2_southern_road/watchtower_whistle.webp",
	"act2_snare_on_trail": "res://assets/pixel/battle/arenas/act2_southern_road/snare_on_trail.webp",
	"act2_pine_marks": "res://assets/pixel/battle/arenas/act2_southern_road/pine_marks.webp",
	"act2_white_dust": "res://assets/pixel/battle/arenas/act2_southern_road/white_dust.webp",
	"act2_three_stone_knocks": "res://assets/pixel/battle/arenas/act2_southern_road/three_stone_knocks.webp",
	"act2_convoy_in_ditch": "res://assets/pixel/battle/arenas/act2_southern_road/convoy_in_ditch.webp",
	"act2_sealed_granary": "res://assets/pixel/battle/arenas/act2_southern_road/sealed_granary.webp",
	"act2_burning_hay": "res://assets/pixel/battle/arenas/act2_southern_road/burning_hay.webp",
	"act2_guard_change": "res://assets/pixel/battle/arenas/act2_southern_road/guard_change.webp",
	"act2_signal_horn": "res://assets/pixel/battle/arenas/act2_southern_road/signal_horn.webp",
	"act2_false_pass": "res://assets/pixel/battle/arenas/act2_southern_road/false_pass.webp",
	"act2_two_captains_yard": "res://assets/pixel/battle/arenas/act2_southern_road/two_captains_yard.webp",
}
# Retain the existing isolated review route with exactly the accepted floor.
# The full deck now owns the same art/floor contract; this preview no longer
# overrides it.
const PILOT_FLOOR := Rect2(110, 310, 1060, 132)


# Final ordinary city candidates: paint the dry floor to the accepted native boot band, not
# the local unit origins. UnitsLayer (20,96) + FLOOR_CONTACT_Y (36) shifts
# PILOT_FLOOR to visible boot positions x=130..1190, y=442..574.
# Inherit the existing placement and sprite scale; never resize the actors.
const CANDIDATE_ARENAS := {
	"act2_signal_horn": {"plate": PILOT_PLATES["act2_signal_horn"], "floor": PILOT_FLOOR},
	"act2_false_pass": {"plate": PILOT_PLATES["act2_false_pass"], "floor": PILOT_FLOOR},
	"act2_two_captains_yard": {"plate": PILOT_PLATES["act2_two_captains_yard"], "floor": PILOT_FLOOR},
}

func _arena_profile() -> Dictionary:
	if CANDIDATE_ARENAS.has(road_card.id):
		return CANDIDATE_ARENAS[road_card.id]
	return super._arena_profile()
