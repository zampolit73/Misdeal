extends "res://scripts/dev/act2_deck_battle.gd"
## Isolated arena art review. The active deck and its rules are unchanged.

const PILOT_PLATES := {
	"act2_sack_under_canvas": "res://assets/pixel/battle/arenas/act2_southern_road/sack_under_canvas.webp",
	"act2_broken_signpost": "res://assets/pixel/battle/arenas/act2_southern_road/broken_signpost.webp",
	"act2_night_collectors": "res://assets/pixel/battle/arenas/act2_southern_road/night_collectors.webp",
}
# Feet, not sprite rectangles. Restrict the far edge to the continuous
# earthen yard, below scenery; preserve original source formation/target order.
const PILOT_FLOOR := Rect2(110, 310, 1060, 132)

func _get_combat_bounds() -> Rect2:
	return PILOT_FLOOR

func _get_placement_regions() -> Array[Rect2]:
	return [PLAYER_PLACEMENT_BOUNDS.intersection(PILOT_FLOOR)]

func _ready() -> void:
	super._ready()
	var path := str(PILOT_PLATES.get(road_card.id, ""))
	if not path.is_empty():
		battle_backdrop.texture = load(path) as Texture2D
