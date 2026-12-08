extends "res://scripts/dev/battery_campaign_early_support_run.gd"
## 6.9l: after timing-only rejection, test closer rear geometry.
## Only healthy guard's ranged positions advance 30px from depth40,
## retaining the two lanes, pairwise rear spacing and 2s/4s 6.9i orders.

func _preparation_modes() -> Array[String]:
	var modes := super._preparation_modes()
	modes.append("guarded_level_support")
	return modes

func _guarded_mode() -> String:
	return "guarded_level_support" if preparation == "guarded_level_support" else super._guarded_mode()

func _uses_rear_depth() -> bool:
	return preparation == "guarded_level_support" or super._uses_rear_depth()

func _guard_assault_priority(actor: BattleUnit) -> String:
	if preparation == "guarded_level_support" and actor.visual_role in ["mage", "ranger"]:
		return "support"
	return super._guard_assault_priority(actor)

func _adjust_guard_points(humans: Array[BattleUnit], points: Dictionary) -> bool:
	if not super._adjust_guard_points(humans, points):
		return false
	if preparation != "guarded_level_support":
		return true
	var front: Vector2 = points["knight"]
	for actor in humans:
		if actor.visual_role == "knight":
			continue
		var desired: Vector2 = points[actor.visual_role] + Vector2(30.0, 0.0)
		if not desired.is_equal_approx(actor._clamp_to_placement_regions(desired)) or desired.x >= front.x or absf(desired.y - front.y) <= 46.0:
			return false
		points[actor.visual_role] = desired
	return true

func _tracks_outgoing() -> bool:
	return preparation == "guarded_level_support" or super._tracks_outgoing()
