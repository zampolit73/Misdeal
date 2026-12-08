extends "res://scripts/dev/battery_campaign_level_support_run.gd"
## 6.9m QA: a full HP bar is not necessarily a healthy rear unit.
## If a rear actor cannot survive two actual unmitigated battery hits,
## use the already-audited front4 formation/order policy for the party.
## Otherwise apply the unchanged level-support geometry.

var fragile_rear := false

func _preparation_modes() -> Array[String]:
	var modes := super._preparation_modes()
	modes.append("guarded_reserve_support")
	return modes

func _guarded_mode() -> String:
	return "guarded_reserve_support" if preparation == "guarded_reserve_support" else super._guarded_mode()

func _prepare(b: Node) -> bool:
	if preparation == "guarded_reserve_support":
		fragile_rear = false
		var projected: Array[Dictionary] = []
		var hazard: Node = b.diversity_hazard
		for actor: BattleUnit in b.units:
			if actor.team != 0 or actor.visual_role not in ["mage", "ranger"]:
				continue
			var hit: float = hazard.source.damage * hazard._battery_damage_multiplier() * actor.damage_taken_multiplier
			var vulnerable: bool = actor.hp <= 2.0 * hit
			fragile_rear = fragile_rear or vulnerable
			projected.append({"role": actor.visual_role, "hp": actor.hp, "source_damage": hazard.source.damage, "factor": hazard._battery_damage_multiplier(), "taken": actor.damage_taken_multiplier, "hit": hit, "fragile": vulnerable})
		print("BATTERY_REAR_RESERVE " + JSON.stringify({"attempt": prepared_attempts + 1, "fragile_rear": fragile_rear, "actors": projected}))
	return super._prepare(b)

func _uses_rear_depth() -> bool:
	return not fragile_rear if preparation == "guarded_reserve_support" else super._uses_rear_depth()

func _front_hold_seconds() -> int:
	if preparation == "guarded_reserve_support" and fragile_rear:
		return 4
	return super._front_hold_seconds()

func _guard_assault_priority(actor: BattleUnit) -> String:
	if preparation == "guarded_reserve_support" and actor.visual_role in ["mage", "ranger"]:
		return "nearest" if fragile_rear else "support"
	return super._guard_assault_priority(actor)

func _adjust_guard_points(humans: Array[BattleUnit], points: Dictionary) -> bool:
	if not super._adjust_guard_points(humans, points):
		return false
	if preparation != "guarded_reserve_support" or fragile_rear:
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
	return preparation == "guarded_reserve_support" or super._tracks_outgoing()
