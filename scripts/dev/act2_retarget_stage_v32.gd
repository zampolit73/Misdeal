extends "res://scripts/dev/act2_recovery_stage_v31.gd"

# A dying hero may leave an empty target slot for several frames.
var last_aim := {}
var redirect_time := {}
var recovering := {}

func refine_transition(actor: BattleUnit, point: Vector2, prior: Dictionary, target_id: int, dt: float) -> Vector2:
	var elapsed := float(redirect_time.get(actor, 1.0)) + dt
	if target_id != 0:
		if last_aim.get(actor, target_id) != target_id:
			elapsed = 0.0
			# Snapshot once. The base timer also resets on the redirect itself.
			recovering[actor] = float(prior.get("age", 1.0)) < 0.30 or actor.attack_cooldown > float(prior.get("clock", 0.0)) + 0.001
		last_aim[actor] = target_id
	redirect_time[actor] = elapsed
	if elapsed >= 0.18 or prior.is_empty() or recovering.get(actor, false):
		return point
	# Limit the initial change of direction, then release to V31's speed.
	var speed := lerpf(210.0, 428.0, smoothstep(0.0, 0.14, elapsed))
	return Vector2(prior.point).move_toward(point, speed * dt)

# A short independent step into the duel. Remove it before V31 reads
# offsets so the recovery filter cannot accumulate the same correction.
var duel_step := {}
var duel_goal := {}

func _advance(living: Array[BattleUnit], dt: float) -> void:
	for actor in living:
		if duel_step.has(actor):
			offsets[actor] = Vector2(offsets[actor]) - Vector2(duel_step[actor])
	super._advance(living, dt)
	for actor in living:
		if actor.visual_role != "royal_deserter_shield": continue
		var age := float(redirect_time.get(actor, 1.0))
		var hero := actor.target
		var goal := Vector2.ZERO
		if age < 0.56 and is_instance_valid(hero) and hero.visual_role == "knight" and hero.target == actor:
			var gap := display_point(actor) - display_point(hero)
			if not duel_goal.has(actor) and age >= 0.07 and gap.y > 24.0 and absf(gap.x) > 48.0:
				duel_goal[actor] = Vector2(-signf(gap.x) * 10.0, -11.0)
			var weight := smoothstep(0.07, 0.21, age) * (1.0 - smoothstep(0.32, 0.56, age))
			goal = Vector2(duel_goal.get(actor, Vector2.ZERO)) * weight
		else:
			duel_goal.erase(actor)
		var step := Vector2(duel_step.get(actor, Vector2.ZERO)).move_toward(goal, 155.0 * dt)
		duel_step[actor] = step
		offsets[actor] = Vector2(offsets.get(actor, Vector2.ZERO)) + step
