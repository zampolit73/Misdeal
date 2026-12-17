extends "res://scripts/dev/act2_sight_stage_v28.gd"

# This offset is local to the approaching fighter. Always restore the
# V28 position before computing pursuit or the shared shield angle.
var approach_steps := {}

func _advance(living: Array[BattleUnit], dt: float) -> void:
	var knight: BattleUnit
	for actor in living:
		if actor.visual_role=="knight": knight = actor
		if approach_steps.has(actor):
			offsets[actor] = Vector2(offsets[actor])-Vector2(approach_steps[actor])
	super._advance(living,dt)
	# Keep the shared shield and its engaged caster the same distance
	# apart while placing the helmet on the Knight's diagonal downswing.
	var turn := Vector2.ZERO
	var partner: BattleUnit
	if is_instance_valid(knight) and is_instance_valid(guard) and guard.alive and knight.target==guard:
		var gap := display_point(guard)-display_point(knight)
		var weight := smoothstep(62.0,70.0,gap.y)*(1.0-smoothstep(30.0,44.0,absf(gap.x)))
		weight *= 1.0-smoothstep(82.0,145.0,knight.position.distance_to(guard.position))
		var side := 1.0 if guard.position.x>=knight.position.x else -1.0
		turn = (Vector2(side*48.0,23.0)-gap)*weight
		if is_instance_valid(guard.target) and guard.target.alive and guard.target in support:
			partner = guard.target
			var space := display_point(partner)-display_point(knight)
			turn.y = maxf(turn.y,minf(0.0,111.0-space.y))
	for actor in living:
		var goal := Vector2.ZERO
		if actor==guard or actor==partner:
			goal = turn
		elif is_instance_valid(knight) and knight.target==actor:
			var gap := display_point(actor)-display_point(knight)
			var contact := gap
			match actor.visual_role:
				"road_cleaver":
					contact = gap.clamp(Vector2(-48,-36),Vector2(48,36))
				"road_field_medic":
					# The medic can also be approached from below.
					# Preserve the existing near-side contact.
					contact.y = minf(38.0,gap.y)
			var near := 1.0-smoothstep(81.0,164.0,actor.position.distance_to(knight.position))
			near *= smoothstep(22.0,35.0,absf(gap.x))
			goal = (contact-gap)*near
		var prior := Vector2(approach_steps.get(actor,Vector2.ZERO))
		var step := prior.move_toward(goal,(420.0 if actor==guard or actor==partner else 235.0)*dt)
		approach_steps[actor] = step
		offsets[actor] = Vector2(offsets.get(actor,Vector2.ZERO))+step
