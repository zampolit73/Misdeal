extends "res://scripts/dev/act2_clearance_stage_v26.gd"

# Use the outside of the two melee ranges instead of stacking the
# shield on top of the near caster and below the passing Knight.
func _advance(living: Array[BattleUnit], dt: float) -> void:
	var knight: BattleUnit
	for actor in living:
		if actor.visual_role=="knight": knight = actor
		if pursuit.has(actor):
			offsets[actor] = Vector2(offsets[actor])-Vector2(pursuit[actor])
	super._advance(living,dt)
	for actor in living:
		if actor.team!=1: continue
		var prior := Vector2(pursuit.get(actor,Vector2.ZERO))
		var goal := Vector2.ZERO
		if is_instance_valid(knight) and (knight.target==actor or (actor.target==knight and actor.attack_range<100)):
			var near := 1.0-smoothstep(86.0,186.0,actor.position.distance_to(knight.position))
			var gap := display_point(actor)-display_point(knight)
			var reach := gap.limit_length(84.0)
			if is_instance_valid(actor.target) and actor.target in support and actor.target.alive and actor.attack_range<100:
				# Preserve the second contact when a cleaver threatens a caster.
				var other := display_point(actor.target)-display_point(knight)
				var middle := other*0.5
				var radius := sqrt(maxf(0.0,87.0*87.0-middle.length_squared()))
				var normal := Vector2(other.y,-other.x).normalized()
				if normal.x<0.0: normal = -normal
				var outside := middle+normal*minf(51.0,radius)
				var base := middle+(reach-middle).limit_length(maxf(0.0,88.0-middle.length()))
				var aligned := 1.0-smoothstep(28.0,92.0,absf(other.x))
				var close := 1.0-smoothstep(86.0,157.0,actor.position.distance_to(actor.target.position))
				reach = base.lerp(outside,aligned*close)
			goal = (reach-gap)*near
		var shift := prior.move_toward(goal,234.0*dt)
		pursuit[actor] = shift
		offsets[actor] = Vector2(offsets.get(actor,Vector2.ZERO))+shift

