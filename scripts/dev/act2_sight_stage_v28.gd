extends "res://scripts/dev/act2_angle_stage_v27.gd"

var closing := {}

func _advance(living: Array[BattleUnit], dt: float) -> void:
	var knight: BattleUnit
	for actor in living:
		# Only the leader belongs under the actors. HP and names retain
		# their original overlay depth. Leave visibility to BattleUnit.
		var line := actor.get_node_or_null("HealthLeader") as Line2D
		if line!=null and line.z_index!=2: line.z_index = 2
		if actor.visual_role=="knight": knight = actor
		if closing.has(actor):
			offsets[actor] = Vector2(offsets[actor])-Vector2(closing[actor])
	super._advance(living,dt)
	for actor in living:
		if actor.team!=1 or actor.visual_role!="road_deserter_crossbow": continue
		var goal := Vector2.ZERO
		if is_instance_valid(knight) and knight.target==actor:
			var gap := display_point(actor)-display_point(knight)
			var near := 1.0-smoothstep(81.0,158.0,actor.position.distance_to(knight.position))
			var contact := Vector2(clampf(gap.x,-49.0,49.0),clampf(gap.y,-34.0,34.0))
			goal = (contact-gap)*near
		var prior := Vector2(closing.get(actor,Vector2.ZERO))
		var step := prior.move_toward(goal,190.0*dt)
		closing[actor] = step
		offsets[actor] = Vector2(offsets.get(actor,Vector2.ZERO))+step
