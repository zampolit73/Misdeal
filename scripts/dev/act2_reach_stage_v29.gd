extends "res://scripts/dev/act2_sight_stage_v28.gd"

# This offset is local to the closing opponent. Always restore the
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
		if actor.team!=1 or actor.visual_role not in ["road_cleaver","road_field_medic","royal_deserter_shield"]: continue
		var goal := Vector2.ZERO
		if is_instance_valid(knight) and knight.target==actor:
			var gap := display_point(actor)-display_point(knight)
			var contact := gap
			match actor.visual_role:
				"road_cleaver":
					contact = gap.clamp(Vector2(-48,-36),Vector2(48,36))
				"road_field_medic":
					# The medic can also be approached from below.
					# Preserve the existing near-side contact.
					contact.y = minf(38.0,gap.y)
				"royal_deserter_shield":
					# Keep the lateral step shared with the other hero.
					contact.y = minf(70.0,gap.y)
			var near := 1.0-smoothstep(81.0,164.0,actor.position.distance_to(knight.position))
			goal = (contact-gap)*near
		var prior := Vector2(approach_steps.get(actor,Vector2.ZERO))
		var step := prior.move_toward(goal,184.0*dt)
		approach_steps[actor] = step
		offsets[actor] = Vector2(offsets.get(actor,Vector2.ZERO))+step
