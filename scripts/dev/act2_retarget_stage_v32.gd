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
	# Keep the Knight's descending cut within reach after the shield turns.
	var hero := actor.target
	if elapsed < 1.0 and actor.visual_role == "royal_deserter_shield" and is_instance_valid(hero) and hero.visual_role == "knight" and hero.target == actor:
		var gap := point - display_point(hero)
		var reach := 1.0 - smoothstep(82.0, 144.0, actor.position.distance_to(hero.position))
		reach *= smoothstep(0.0, 0.12, elapsed) * (1.0 - smoothstep(0.78, 1.0, elapsed))
		var correction := (gap.clamp(Vector2(-61,-26), Vector2(61,26)) - gap) * reach
		point += correction.limit_length(110.0 * dt + 16.0 * smoothstep(0.10, 0.21, elapsed))
	if elapsed >= 0.18 or prior.is_empty() or recovering.get(actor, false):
		return point
	# Limit the initial change of direction, then release to V31's speed.
	var speed := lerpf(210.0, 428.0, smoothstep(0.0, 0.14, elapsed))
	return Vector2(prior.point).move_toward(point, speed * dt)
