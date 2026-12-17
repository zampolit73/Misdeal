extends "res://scripts/dev/act2_reach_stage_v29.gd"

# Apply only the last part of a real enemy windup. Never feed this
# projection back into the V29 approach, AI or attack clocks.
var strides := {}
var edge := {}

func _advance(living: Array[BattleUnit], dt: float) -> void:
	var knight: BattleUnit
	for actor in living:
		if actor.visual_role=="knight": knight = actor
		if edge.has(actor): offsets[actor] = Vector2(offsets[actor])-Vector2(edge[actor])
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
			var near := 1.0-smoothstep(reach,reach+36.0,actor.position.distance_to(victim.position))
			var windup := 1.0-smoothstep(0.055,0.34,actor.attack_cooldown)
			var gap := display_point(actor)-display_point(victim)
			var side := 1.0 if actor.position.x>=victim.position.x else -1.0
			var span := 58.0 if actor.visual_role=="royal_deserter_shield" else 52.0
			var contact := Vector2(side*span,clampf(gap.y,-19.0,19.0))
			if is_instance_valid(knight) and knight!=victim and knight.target==actor:
				var duel := 1.0-smoothstep(87.0,145.0,knight.position.distance_to(actor.position))
				if actor.visual_role=="road_cleaver": duel *= 0.5
				windup *= 1.0-duel*(1.0-smoothstep(0.080,0.25,knight.attack_cooldown))
			goal = (contact-gap)*near*windup
		# Release a step early if a new Knight target is already
		# striking. Keep a cleaver in its own diagonal lane.
		var returning := goal.length_squared()<previous.length_squared()
		var step := previous.move_toward(goal,(490.0 if returning else 390.0)*dt)
		strides[actor] = step
		offsets[actor] = Vector2(offsets.get(actor,Vector2.ZERO))+step

	# Keep the close pair on the road when pursuit passes the lower edge.
	# Lift nearby combatants together, leaving distant shooters stationary.
	var bottom := 0.0
	for actor in living:
		bottom = maxf(bottom,display_point(actor).y)
	var excess := maxf(0.0,bottom-455.0)
	for actor in living:
		var y := display_point(actor).y
		var lift := minf(excess,maxf(0.0,y-338.0))
		edge[actor] = Vector2(0,-lift)
		offsets[actor] = Vector2(offsets.get(actor,Vector2.ZERO))+Vector2(edge[actor])
