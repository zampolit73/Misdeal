extends "res://scripts/dev/act2_lunge_stage_v30.gd"

# Only smooth the displayed position. V30 must see its own previous
# projection before it computes the next approach and the lower edge.
var settling := {}

func _advance(living: Array[BattleUnit], dt: float) -> void:
	var knight: BattleUnit
	for actor in living:
		if actor.visual_role=="knight": knight = actor
		if settling.has(actor):
			offsets[actor] = Vector2(offsets[actor])-Vector2(settling[actor].correction)
	super._advance(living,dt)
	for actor in living:
		if actor.team!=1 or actor.attack_range>=100.0: continue
		var aim := display_point(actor)
		var target_id := actor.target.get_instance_id() if is_instance_valid(actor.target) else 0
		var prior: Dictionary = settling.get(actor,{})
		var point := aim
		var age := 1.0
		if not prior.is_empty():
			age = float(prior.age)+dt
			if actor.attack_cooldown>float(prior.clock)+0.001 or (prior.target!=0 and prior.target!=target_id):
				age = 0.0
			var weight := 1.0-smoothstep(0.18,0.36,age)
			# Release the filter before either side's next strike.
			weight *= smoothstep(0.07,0.22,actor.attack_cooldown)
			if is_instance_valid(knight) and knight.target==actor:
				var near := 1.0-smoothstep(86.0,154.0,knight.position.distance_to(actor.position))
				weight *= 1.0-near*(1.0-smoothstep(0.08,0.22,knight.attack_cooldown))
			var last := Vector2(prior.point)
			var eased := last.lerp(aim,1.0-exp(-17.0*dt))
			point = aim.lerp(eased,weight)
			if age<0.36 or Vector2(prior.correction).length_squared()>0.001:
				# A fading filter can otherwise spend several frames of lag
				# in one step as the incoming swing approaches.
				point = last.move_toward(point,428.0*dt)
		point = refine_transition(actor, point, prior, target_id, dt)
		var change := point-aim
		settling[actor] = {"point":point,"correction":change,"clock":actor.attack_cooldown,"target":target_id,"age":age}
		offsets[actor] = Vector2(offsets.get(actor,Vector2.ZERO))+change

func refine_transition(_actor: BattleUnit, point: Vector2, _prior: Dictionary, _target_id: int, _dt: float) -> Vector2:
	return point
