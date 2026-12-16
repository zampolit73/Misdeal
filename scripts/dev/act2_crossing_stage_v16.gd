extends "res://scripts/battle/bone_ritual_stage.gd"
## Draw the ranged unit on the far edge of the road as it takes its first steps.
## Inherit submission, hit anchors and teardown only. No ritual attacks or pulses.
const REAR := "road_deserter_crossbow"
const FRONT := "road_spearman"
var rear: BattleUnit
var front: BattleUnit

func mount(host: Control, _impacts := false, _ranged := false, _knight := false) -> void:
	battle = host
	name = "CrossingStage"
	for actor: BattleUnit in battle.units:
		if actor.visual_role == REAR: rear = actor
		if actor.visual_role == FRONT: front = actor
	assert(is_instance_valid(rear) and is_instance_valid(front))
	battle.units_layer.add_child(self)
	RenderingServer.frame_pre_draw.connect(_submit)

func _advance(living: Array[BattleUnit], dt: float) -> void:
	# Diverge on the opening walk. A retreating shooter already has some
	# depth, so only supply the missing clearance. Preserve the final
	# drawing offset when a unit dies.
	if is_instance_valid(rear) and rear.alive:
		var old := Vector2(offsets.get(rear,Vector2.ZERO))
		var depth := 96.0
		if is_instance_valid(front) and front.alive:
			depth = clampf(134.0-(front.position.y-rear.position.y),0.0,96.0)
		var goal := maxf(202.0-rear.position.y,-depth*smoothstep(0.0,0.84,last_time))
		offsets[rear] = Vector2(0,move_toward(old.y,goal,186.0*dt))
	# Keep the pursuing Knight between the lanes and ease out at handoff.
	for hero in living:
		if hero.team!=0 or hero.attack_range>=100.0: continue
		var goal := 0.0
		if is_instance_valid(rear) and rear.alive and hero.target==rear:
			var gap := hero.position.distance_to(rear.position)
			var closing := 1.0-smoothstep(85.0,232.0,gap)
			goal = clampf(display_point(rear).y+38.0-hero.position.y,-70.0,0.0)*closing
		var previous := Vector2(offsets.get(hero,Vector2.ZERO))
		offsets[hero] = Vector2(0,move_toward(previous.y,goal,109.0*dt))
	# A diagonal pursuit can stretch the apparent reach of the near guard.
	# Let him close horizontally as he enters range. Never cross his target.
	if not is_instance_valid(front) or not front.alive: return
	var step := 0.0
	var victim := front.target
	if is_instance_valid(victim) and victim.alive and victim.visual_role=="knight":
		var gap := display_point(victim)-front.position
		var reach := front.attack_range+victim.body_radius
		var near := 1.0-smoothstep(reach,reach+72.0,front.position.distance_to(victim.position))
		var span := sqrt(maxf(0.0,reach*reach-gap.y*gap.y))
		step = signf(gap.x)*clampf(absf(gap.x)-maxf(58.0,span),0.0,52.0)*near
	var prior := Vector2(offsets.get(front,Vector2.ZERO))
	offsets[front] = Vector2(move_toward(prior.x,step,168.0*dt),0)

func _follow_effects() -> void:
	# Amber damage numbers above the far bar disappear into the wheat.
	# Pick the ground beside the shooter on creation. Keep the original
	# emitter, rise, lane release and timer, including on a lethal hit.
	for node in get_tree().get_nodes_in_group("combat_float_readouts"):
		var label := node as Label
		if label == null or not label.text.begins_with("-"): continue
		var anchor := label.get_parent() as Node2D
		if anchor == null or anchor.get_parent()!=battle.units_layer: continue
		if not anchor.has_meta("ritual_shift") and is_instance_valid(rear) and _nearest(anchor.position,true)==rear:
			anchor.set_meta("ritual_shift",_delta_at(rear)+Vector2(-72.0,100.0))
			label.set_meta("far_lane",true)
			label.add_theme_constant_override("outline_size",4)
		if label.has_meta("far_lane"):
			# Match V14's contrast curve without extending the label lifetime.
			var alpha := anchor.modulate.a
			var weight := clampf(inverse_lerp(0.12,0.55,alpha),0.0,1.0)
			label.self_modulate.a = lerpf(0.12,1.0,weight)/alpha if alpha>0.12 else 1.0
	super._follow_effects()
	# The inherited pass handles ranged marks, local hit lines and numbers.
	# Short-range marks have no release coordinate. Shift their endpoints once.
	var fx: Node2D = battle._readability_fx
	if not is_instance_valid(fx): return
	for mark: Dictionary in fx.marks:
		if mark.has("ritual") or not mark.has("target") or not mark.has("source"): continue
		mark.ritual = true
		mark.target += _delta_at(_nearest(mark.target))
		mark.source += _delta_at(_nearest(mark.source))
		fx._redraw()

func _labels(living: Array[BattleUnit]) -> void:
	# Reserve the far name above its own bar instead of letting it drift
	# into the near unit's face. Use the existing caption allocator for hits.
	var occupied: Array[Rect2] = []
	for actor in living:
		var sprite := actor.art_sprite
		if not sprite.is_visible_in_tree() or sprite.texture == null: continue
		var ink: Rect2 = battle._mill_painted(sprite.texture)
		if sprite.flip_h:
			ink.position.x = sprite.texture.get_width()-ink.end.x
		ink.position += sprite.get_rect().position
		ink = sprite.global_transform * ink
		ink.position += _delta_at(actor)
		occupied.append(ink)
	for actor in living:
		var hp := actor.health_bar
		if not hp.is_visible_in_tree(): continue
		var shift := _delta_at(actor)
		var pad := Vector2(15,5)
		var anchor := actor.global_position + shift + actor.health_bar_anchor - pad
		var bar: Rect2 = battle._readout_rect(anchor,hp.size+Vector2(15,10),occupied,true)
		actor.place_health_readout(bar.position+pad-shift)
		occupied.append(bar)
	for actor in living:
		var label := actor.name_label
		if not label.is_visible_in_tree(): continue
		var size: Vector2 = battle._name_readout_extent(label)
		var shift := _delta_at(actor)
		var anchor := actor.global_position+shift+Vector2(-size.x*0.5,actor.name_label_anchor_y)
		if actor == rear:
			anchor.y = actor.health_bar.global_position.y + shift.y - size.y - 9.0
		var rect: Rect2 = battle._readout_rect(anchor,size,occupied,actor == rear)
		label.size = size
		label.global_position = rect.position-shift
		occupied.append(rect)
	battle._layout_float_readouts(occupied)
