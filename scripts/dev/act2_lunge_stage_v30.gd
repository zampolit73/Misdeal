extends "res://scripts/dev/act2_reach_stage_v29.gd"

# Apply only the last part of a real enemy windup. Never feed this
# projection back into the V29 approach, AI or attack clocks.
var strides := {}

func _advance(living: Array[BattleUnit], dt: float) -> void:
	var knight: BattleUnit
	for actor in living:
		if actor.visual_role=="knight": knight = actor
		if strides.has(actor):
			offsets[actor] = Vector2(offsets[actor])-Vector2(strides[actor])
	super._advance(living,dt)
	for actor in living:
		if actor.team!=1 or actor.attack_range>=100.0: continue
		var previous := Vector2(strides.get(actor,Vector2.ZERO))
		var goal := Vector2.ZERO
		var victim := actor.target
		if is_instance_valid(victim) and victim.alive:
			var reach := actor.attack_range+victim.body_radius
			var near := 1.0-smoothstep(reach,reach+22.0,actor.position.distance_to(victim.position))
			var windup := 1.0-smoothstep(0.04,0.29,actor.attack_cooldown)
			var gap := display_point(actor)-display_point(victim)
			var contact := gap.clamp(Vector2(-48,-30),Vector2(48,30))
			# Keep a diagonal strike on the visible side of the victim.
			if absf(gap.y)>36.0 and absf(gap.x)<33.0:
				contact.x = 35.0 if actor.position.x>=victim.position.x else -35.0
			if is_instance_valid(knight) and knight!=victim and knight.target==actor:
				var duel := 1.0-smoothstep(82.0,120.0,knight.position.distance_to(actor.position))
				windup *= 1.0-duel*(1.0-smoothstep(0.04,0.19,knight.attack_cooldown))
			goal = (contact-gap)*near*windup
		var step := previous.move_toward(goal,320.0*dt)
		strides[actor] = step
		offsets[actor] = Vector2(offsets.get(actor,Vector2.ZERO))+step
