extends "res://scripts/dev/act2_flank_stage_v25.gd"

# Keep the pass open through the final turn. The V17 goal can move
# horizontally toward a shoulder, so sample both ends of that step.
func _guide(unit: BattleUnit, goal: Vector2, step: float) -> void:
	if unit.visual_role=="knight":
		var here := display_point(unit)
		for ally in support:
			if not is_instance_valid(ally) or not ally.alive: continue
			var point := display_point(ally)
			var dx := minf(absf(here.x-point.x),absf(unit.position.x+goal.x-point.x))
			var weight := 1.0-smoothstep(86.0,171.0,dx)
			var ceiling := point.y-143.0-unit.position.y
			goal.y = lerpf(goal.y,minf(goal.y,ceiling),weight)
		step *= 1.18
	elif unit==guard and is_instance_valid(unit.target) and unit.target.alive and unit.target.visual_role=="knight":
		# Follow the Knight only in a mutual duel. A shield attacking a
		# caster still uses the midpoint selected by V17.
		var knight := unit.target
		if knight.target==unit:
			var near := 1.0-smoothstep(85.0,194.0,unit.position.distance_to(knight.position))
			goal.y = (display_point(knight).y+24.0-unit.position.y)*near
	super._guide(unit,goal,step)

func _knight_block(actor: BattleUnit) -> bool:
	return actor.visual_role=="knight" and actor.name_label.is_visible_in_tree() and actor.health_bar.is_visible_in_tree()

func _labels(living: Array[BattleUnit]) -> void:
	# Keep the stationary medic on V24. Reserve projected bodies and rings.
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
		var half := Vector2(maxf(22.0,actor.body_radius*1.05)+7.0,10.0)
		occupied.append(Rect2(actor.global_position+_delta_at(actor)+Vector2(0,BattleUnit.FLOOR_CONTACT_Y)-half,half*2))
	for actor in living:
		if battle._join_enemy_caption(actor):
			occupied.append(battle._joined_enemy_readout(actor,occupied))
			continue
		var hp := actor.health_bar
		if not hp.is_visible_in_tree(): continue
		var shift := _delta_at(actor)
		var pad := Vector2(15,5)
		var anchor := actor.global_position + shift + actor.health_bar_anchor - pad
		if _knight_block(actor):
			var label := actor.name_label
			var size: Vector2 = battle._name_readout_extent(label)
			var rise := size.y+5.0
			var width := maxf(hp.size.x+30.0,size.x)
			var center := actor.global_position+shift+actor.health_bar_anchor+Vector2(hp.size.x*0.5,0)
			var block: Rect2 = battle._readout_rect(center-Vector2(width*0.5,rise+5),Vector2(width,hp.size.y+10+rise),occupied,true)
			var mid := block.get_center().x
			label.size = size
			label.global_position = Vector2(mid-size.x*0.5,block.position.y)-shift
			actor.place_health_readout(Vector2(mid-hp.size.x*0.5,block.position.y+rise+5)-shift)
			occupied.append(block)
			continue
		var bar: Rect2 = battle._readout_rect(anchor,hp.size+Vector2(15,10),occupied,true)
		actor.place_health_readout(bar.position+pad-shift)
		occupied.append(bar)
	for actor in living:
		if battle._join_enemy_caption(actor) or _knight_block(actor): continue
		var label := actor.name_label
		if not label.is_visible_in_tree(): continue
		var size: Vector2 = battle._name_readout_extent(label)
		var shift := _delta_at(actor)
		var anchor := actor.global_position+shift+Vector2(-size.x*0.5,actor.name_label_anchor_y)
		var rect: Rect2 = battle._readout_rect(anchor,size,occupied,false)
		label.size = size
		label.global_position = rect.position-shift
		occupied.append(rect)
	battle._layout_float_readouts(occupied)
