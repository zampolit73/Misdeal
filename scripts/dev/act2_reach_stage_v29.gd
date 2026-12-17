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
	for actor in living:
		if actor!=knight and actor.visual_role not in ["road_cleaver","road_field_medic"]: continue
		var goal := Vector2.ZERO
		if actor==knight and is_instance_valid(guard) and guard.alive and knight.target==guard:
			# A vertically stacked shield may already be engaged with a
			# caster. Step the Knight down and to the side, preserving
			# both the guard's reach and the allied passing lane.
			var gap := display_point(guard)-display_point(knight)
			var side := 1.0 if guard.position.x>=knight.position.x else -1.0
			var weight := smoothstep(66.0,82.0,gap.y)*(1.0-smoothstep(18.0,42.0,absf(gap.x)))
			weight *= 1.0-smoothstep(82.0,145.0,knight.position.distance_to(guard.position))
			goal = (gap-Vector2(side*44.0,35.0))*weight
			for ally in support:
				if not is_instance_valid(ally) or not ally.alive: continue
				var space := display_point(ally)-display_point(knight)
				if absf(space.x-goal.x)<105.0:
					goal.y = minf(goal.y,maxf(0.0,space.y-126.0))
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
		var step := prior.move_toward(goal,184.0*dt)
		approach_steps[actor] = step
		offsets[actor] = Vector2(offsets.get(actor,Vector2.ZERO))+step
