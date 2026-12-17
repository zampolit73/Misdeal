extends "res://scripts/dev/act2_recovery_stage_v31.gd"

# A dying hero may leave an empty target slot for several frames.
var last_aim := {}
var redirect_time := {}

func refine_transition(actor: BattleUnit, point: Vector2, prior: Dictionary, target_id: int, dt: float) -> Vector2:
	var elapsed := float(redirect_time.get(actor, 1.0)) + dt
	if target_id != 0:
		if last_aim.get(actor, target_id) != target_id:
			elapsed = 0.0
		last_aim[actor] = target_id
	redirect_time[actor] = elapsed
	if elapsed >= 0.18 or prior.is_empty():
		return point
	# Limit the initial change of direction, then release to V31's speed.
	var speed := lerpf(210.0, 428.0, smoothstep(0.0, 0.14, elapsed))
	return Vector2(prior.point).move_toward(point, speed * dt)
