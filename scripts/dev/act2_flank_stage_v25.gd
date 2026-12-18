extends "res://scripts/dev/act2_marks_stage_v17.gd"
## Use the V17 hero pass without allocating either archer lane.
## _lane skips unbound archers. Only a shield pressing a caster can pivot.
func mount(host: Control, _impacts := false, _ranged := false, _knight := false) -> void:
	battle = host
	name = "FlankStage"
	for actor: BattleUnit in battle.units:
		if actor.team==0 and actor.visual_role in ["ranger","mage"]:
			support.append(actor)
		elif actor.visual_role=="royal_deserter_shield":
			guard = actor
	support.sort_custom(func(a: BattleUnit,b: BattleUnit) -> bool: return a.position.x < b.position.x)
	battle.units_layer.add_child(self)
	RenderingServer.frame_pre_draw.connect(_submit)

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
	var reserved := _reserve_caption(living, occupied)
	for actor in living:
		if battle._join_enemy_caption(actor):
			occupied.append(battle._joined_enemy_readout(actor,occupied))
			continue
		var hp := actor.health_bar
		if not hp.is_visible_in_tree(): continue
		var shift := _delta_at(actor)
		var pad := Vector2(15,5)
		var anchor := actor.global_position + shift + actor.health_bar_anchor - pad
		var bar: Rect2 = battle._readout_rect(anchor,hp.size+Vector2(15,10),occupied,true)
		actor.place_health_readout(bar.position+pad-shift)
		occupied.append(bar)
	for actor in living:
		if actor == reserved or battle._join_enemy_caption(actor): continue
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

func _reserve_caption(_living: Array[BattleUnit], _occupied: Array[Rect2]) -> BattleUnit:
	return null
