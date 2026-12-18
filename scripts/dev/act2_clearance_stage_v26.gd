extends "res://scripts/dev/act2_flank_stage_v25.gd"

# Resolve the last step of the opponent in the same projected lane.
# Strip the previous correction before V17 updates the shield's own route.
var pursuit := {}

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
				reach = middle+(reach-middle).limit_length(maxf(0.0,88.0-middle.length()))
			goal = (reach-gap)*near
		var shift := prior.move_toward(goal,234.0*dt)
		pursuit[actor] = shift
		offsets[actor] = Vector2(offsets.get(actor,Vector2.ZERO))+shift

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

func _paired_block(actor: BattleUnit) -> bool:
	return (actor.visual_role=="knight" or battle._join_enemy_caption(actor)) and actor.name_label.is_visible_in_tree() and actor.health_bar.is_visible_in_tree()

func _labels(living: Array[BattleUnit]) -> void:
	# Include the medic in projected placement. Reserve projected bodies and rings.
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
		var hp := actor.health_bar
		if not hp.is_visible_in_tree(): continue
		var shift := _delta_at(actor)
		var pad := Vector2(15,5)
		var anchor := actor.global_position + shift + actor.health_bar_anchor - pad
		if _paired_block(actor):
			var label := actor.name_label
			var size: Vector2 = battle._name_readout_extent(label)
			var rise := size.y+5.0
			var width := maxf(hp.size.x+30.0,size.x)
			var center := actor.global_position+shift+actor.health_bar_anchor+Vector2(hp.size.x*0.5,0)
			var block: Rect2 = battle._readout_rect(center-Vector2(width*0.5,rise+5),Vector2(width,hp.size.y+10+rise),occupied,true)
			if battle._join_enemy_caption(actor):
				# The ordinary allocator can return a least-overlap fallback.
				# Search above the current row before letting a moving ward
				# cover a head. Keep both rows together and clear of the HUD.
				var preferred := block
				var best := INF
				for dx: float in [0.0, -36.0, 36.0, -76.0, 76.0, -118.0, 118.0]:
					var test := preferred
					test.position.x += dx
					if test.position.x<8.0 or test.end.x>1272.0: continue
					for row in 16:
						var margin := test.grow(10.0)
						var clear := true
						for obstacle in occupied:
							if obstacle.intersects(margin):
								clear = false
								break
						if clear:
							var score := preferred.position.distance_squared_to(test.position)
							if score<best:
								best = score
								block = test
							break
						test.position.y -= 10.0
						if test.position.y<178.0: break
					if best==0.0: break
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
		if actor == reserved or _paired_block(actor): continue
		var label := actor.name_label
		if not label.is_visible_in_tree(): continue
		var size: Vector2 = battle._name_readout_extent(label)
		var shift := _delta_at(actor)
		var anchor := actor.global_position+shift+Vector2(-size.x*0.5,actor.name_label_anchor_y)
		var rect := _place_caption(actor, anchor, size, occupied)
		label.size = size
		label.global_position = rect.position-shift
		occupied.append(rect)
	battle._layout_float_readouts(occupied)

func _reserve_caption(_living: Array[BattleUnit], _occupied: Array[Rect2]) -> BattleUnit:
	return null

func _place_caption(_actor: BattleUnit, anchor: Vector2, extent: Vector2, occupied: Array[Rect2]) -> Rect2:
	return battle._readout_rect(anchor, extent, occupied, false)
