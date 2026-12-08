extends "res://scripts/dev/battery_campaign_front_hold_run.gd"
## 6.9f QA contrast: advance the complete ranged rear by 25 px,
## without narrowing spacing between rear actors or changing y / orders.
func _preparation_modes() -> Array[String]:
	var modes := super._preparation_modes()
	modes.append("guarded_depth40")
	return modes

func _guarded_mode() -> String:
	return "guarded_depth40" if preparation=="guarded_depth40" else super._guarded_mode()

func _uses_rear_depth() -> bool:
	return preparation=="guarded_depth40"

func _adjust_guard_points(humans: Array[BattleUnit], points: Dictionary) -> bool:
	if not _uses_rear_depth():
		return super._adjust_guard_points(humans,points)
	var front: Vector2=points["knight"]
	for actor in humans:
		if actor.visual_role=="knight":
			continue
		var desired: Vector2=points[actor.visual_role]+Vector2(25.0,0.0)
		if not desired.is_equal_approx(actor._clamp_to_placement_regions(desired)) or desired.x>=front.x or absf(desired.y-front.y)<=46.0:
			return false
		points[actor.visual_role]=desired
	# Existing final native placement validator checks all human/Jack body
	# separations after assigning points; never clamp or fall back silently.
	return true
