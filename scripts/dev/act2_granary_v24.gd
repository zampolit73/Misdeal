extends "res://scripts/dev/act2_grain_v23.gd"
## Reserve the medic's name and HP as one block during the granary fight.
var joined_medic := true

func _join_enemy_caption(actor: BattleUnit) -> bool:
	return joined_medic and combat_live and road_card.id==STOREHOUSE and actor.visual_role=="road_field_medic"

func _joined_enemy_readout(actor: BattleUnit, occupied: Array[Rect2]) -> Rect2:
	# Additional obstacles are local to this placement. Keep the other
	# readouts on the existing allocator, including transient numbers.
	var reserved: Array[Rect2] = occupied.duplicate()
	for unit: BattleUnit in units:
		if not is_instance_valid(unit) or not unit.alive: continue
		var sprite := unit.art_sprite
		if sprite.texture == null or not sprite.is_visible_in_tree(): continue
		var ink := _mill_painted(sprite.texture)
		if sprite.flip_h: ink.position.x = sprite.texture.get_width()-ink.end.x
		ink.position += sprite.get_rect().position
		reserved.append(sprite.global_transform * ink)
		var half := Vector2(maxf(22.0,unit.body_radius*1.05)+7.0,10.0)
		reserved.append(Rect2(unit.global_position+Vector2(0,BattleUnit.FLOOR_CONTACT_Y)-half,half*2))
	return super._joined_enemy_readout(actor,reserved)
