extends "res://scripts/dev/act2_deck_battle.gd"
## Review accepted arenas and the isolated Gart combat art candidate.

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
	"act2_gart_xiii": "res://assets/pixel/battle/arenas/act2_southern_road/gart_xiii.webp",
}
# All accepted arena profiles now belong to the normal deck.
const PILOT_FLOOR := Rect2(110, 310, 1060, 132)
const GART_UNIT := "res://resources/units/gart.tres"

func _paths(pattern: String) -> Array[String]:
	var paths := super._paths(pattern)
	# Only XIII's g slot changes visual identity; escort and mechanics stay.
	if road_card.id == RUN.BOSS_ID:
		for index in pattern.length():
			if pattern[index] == "g":
				paths[index] = GART_UNIT
	return paths
