extends "res://scripts/dev/act2_recovery_stage_v31.gd"

# A dying hero may leave an empty target slot for several frames.
var last_aim := {}
var redirect_time := {}
var recovering := {}

func refine_transition(actor: BattleUnit, point: Vector2, prior: Dictionary, target_id: int, dt: float) -> Vector2:
	var elapsed := float(redirect_time.get(actor, 1.0)) + dt
	if target_id != 0:
		if last_aim.get(actor, target_id) != target_id:
			elapsed = 0.0
			# Snapshot once. The base timer also resets on the redirect itself.
			recovering[actor] = float(prior.get("age", 1.0)) < 0.30 or actor.attack_cooldown > float(prior.get("clock", 0.0)) + 0.001
		last_aim[actor] = target_id
	redirect_time[actor] = elapsed
	if elapsed >= 0.18 or prior.is_empty() or recovering.get(actor, false):
		return point
	# Limit the initial change of direction, then release to V31's speed.
	var speed := lerpf(210.0, 428.0, smoothstep(0.0, 0.14, elapsed))
	return Vector2(prior.point).move_toward(point, speed * dt)

# A short independent step into the duel. Remove it before V31 reads
# offsets so the recovery filter cannot accumulate the same correction.
var duel_step := {}
var duel_goal := {}

var knight_stride := Vector2.ZERO
var ranger_clearance := {}
var boot_pose := {}

func _advance(living: Array[BattleUnit], dt: float) -> void:
	for actor in living:
		if actor.visual_role == "knight" and knight_stride != Vector2.ZERO:
			offsets[actor] = Vector2(offsets[actor]) - knight_stride
		if ranger_clearance.has(actor):
			offsets[actor] = Vector2(offsets[actor]) - Vector2(ranger_clearance[actor])
		if duel_step.has(actor):
			offsets[actor] = Vector2(offsets[actor]) - Vector2(duel_step[actor])
	super._advance(living, dt)
	for actor in living:
		if actor.visual_role != "royal_deserter_shield": continue
		var age := float(redirect_time.get(actor, 1.0))
		var hero := actor.target
		var goal := Vector2.ZERO
		if age < 0.56 and is_instance_valid(hero) and hero.visual_role == "knight" and hero.target == actor:
			var gap := display_point(actor) - display_point(hero)
			if not duel_goal.has(actor) and age >= 0.07 and gap.y > 24.0 and absf(gap.x) > 48.0:
				duel_goal[actor] = Vector2(-signf(gap.x) * 10.0, -11.0)
			var weight := smoothstep(0.07, 0.21, age) * (1.0 - smoothstep(0.32, 0.56, age))
			goal = Vector2(duel_goal.get(actor, Vector2.ZERO)) * weight
		else:
			duel_goal.erase(actor)
		var step := Vector2(duel_step.get(actor, Vector2.ZERO)).move_toward(goal, 155.0 * dt)
		duel_step[actor] = step
		offsets[actor] = Vector2(offsets.get(actor, Vector2.ZERO)) + step

	# The rear Knight reaches a diagonal opponent later than the lead.
	# Restore the base projection on the next tick, as for the shield.
	for knight in living:
		if knight.visual_role != "knight": continue
		var opponent := knight.target
		var stride := Vector2.ZERO
		if is_instance_valid(opponent) and opponent.alive and opponent.visual_role in ["royal_deserter_shield", "road_field_medic"]:
			var gap := display_point(opponent) - display_point(knight)
			var near := 1.0 - smoothstep(82.0, 141.0, knight.position.distance_to(opponent.position))
			var diagonal := smoothstep(50.0, 61.0, gap.x) * smoothstep(40.0, 48.0, gap.y)
			if opponent.visual_role == "road_field_medic":
				diagonal = smoothstep(47.0, 55.0, gap.x) * smoothstep(0.0, 10.0, gap.y)
			# Close primarily along the blade axis without dropping into
			# the caster lane below. Ease out when pursuit breaks.
			stride = Vector2(maxf(0.0, gap.x - 39.0), clampf(gap.y - 38.0, 0.0, 10.0)) * near * diagonal
		# A forward Mage can stand directly below the blade. Keep the
		# Knight's boots above that hood as both close on the same guard.
		if support.size() == 2 and is_instance_valid(support[1]) and support[1].alive and support[1].visual_role == "mage":
			var separation := display_point(support[1]) - display_point(knight) - stride
			var aligned := 1.0 - smoothstep(42.0, 86.0, absf(separation.x))
			stride.y -= clampf(132.0 - separation.y, 0.0, 28.0) * aligned
		knight_stride = knight_stride.move_toward(stride, 355.0 * dt)
		offsets[knight] = Vector2(offsets.get(knight, Vector2.ZERO)) + knight_stride

	# Leave the shared Knight/shield line intact. Give the bow room
	# between melee strikes, returning before either attacker connects.
	for ranger in living:
		if ranger.visual_role != "ranger": continue
		var space := 0.0
		var release := 1.0
		for foe in living:
			if foe.team == ranger.team or foe.attack_range >= 100.0 or foe.target != ranger: continue
			var gap := display_point(foe) - display_point(ranger)
			# A distant medic can have a ready attack throughout pursuit.
			# Only yield the lane as that attacker actually closes in.
			var reach := foe.attack_range + ranger.body_radius
			var distance := foe.position.distance_to(ranger.position)
			var closing := 1.0 - smoothstep(reach + 12.0, reach + 52.0, distance)
			var ready := 1.0 - smoothstep(0.10, 0.41, foe.attack_cooldown)
			release = minf(release, 1.0 - closing * ready)
			if foe.visual_role != "royal_deserter_shield" or float(redirect_time.get(foe, 10.0)) >= 2.4 or not recovering.has(foe): continue
			var age := float(redirect_time[foe])
			var weight := smoothstep(0.0, 0.30, age) * (1.0 - smoothstep(2.0, 2.4, age))
			weight *= 1.0 - smoothstep(75.0, 108.0, absf(gap.y))
			weight *= smoothstep(0.0, 18.0, gap.x)
			space = maxf(space, clampf(80.0 - gap.x, 0.0, 38.0) * weight)
		var prior := Vector2(ranger_clearance.get(ranger, Vector2.ZERO))
		var shift := prior.move_toward(Vector2(-space * release, 0.0), 220.0 * dt)
		boot_pose.erase(ranger)
		if absf(shift.x - prior.x) > 40.0 * dt:
			# Reverse the planted-foot sequence when backing away.
			boot_pose[ranger] = clampi(int(-shift.x / 9.5), 0, 3)
			boot_pose[ranger] = 4 - int(boot_pose[ranger])
		ranger_clearance[ranger] = shift
		offsets[ranger] = Vector2(offsets.get(ranger, Vector2.ZERO)) + shift

func _reserve_caption(living: Array[BattleUnit], occupied: Array[Rect2]) -> BattleUnit:
	# Keep fallen bodies in the layout while their painted pose is still visible.
	for fallen: BattleUnit in battle.units:
		if not is_instance_valid(fallen) or fallen.alive or fallen.modulate.a <= 0.05: continue
		var art := fallen.art_sprite
		if not art.is_visible_in_tree() or art.texture == null: continue
		var ink: Rect2 = battle._mill_painted(art.texture)
		if art.flip_h: ink.position.x = art.texture.get_width() - ink.end.x
		ink.position += art.get_rect().position
		ink = art.global_transform * ink
		ink.position += _delta_at(fallen)
		occupied.append(ink)
	if not is_instance_valid(guard) or not recovering.has(guard): return null
	for unit in living:
		if unit.visual_role != "ranger" or not unit.name_label.is_visible_in_tree(): continue
		var label := unit.name_label
		var extent: Vector2 = battle._name_readout_extent(label)
		var shift := _delta_at(unit)
		var anchor := unit.global_position + shift + Vector2(-extent.x * 0.5, BattleUnit.FLOOR_CONTACT_Y + 17.0)
		var slot := Rect2(anchor, extent)
		if not Rect2(8, 145, 1264, 449).encloses(slot): return null
		for obstacle in occupied:
			if slot.grow(2).intersects(obstacle): return null
		label.size = extent
		label.global_position = slot.position - shift
		occupied.append(slot)
		return unit
	return null

# Draw a distance-indexed walk only over resting or walking cells.
# A one-shot may still report attack while displaying its idle recovery.
func _labels(living: Array[BattleUnit]) -> void:
	_present_boot_pose()
	super._labels(living)

func _present_boot_pose() -> void:
	if DisplayServer.get_name() == "headless" or RenderingServer.frame_post_draw.is_connected(_restore_boot_pose): return
	for unit: BattleUnit in support:
		if not boot_pose.has(unit): continue
		if not is_instance_valid(unit) or not unit.alive or unit.frame_state == "hit": continue
		var frames := unit.sprite_frames
		if frames == null or frames.get_frame_count("walk") != 6: continue
		var original := unit.art_sprite.texture
		for state in ["idle", "walk", "attack"]:
			for i in frames.get_frame_count(state):
				if frames.get_frame_texture(state, i) != original: continue
				if state == "attack" and (i != 0 or unit.frame_time < 0.15): continue
				var cell := frames.get_frame_texture("walk", int(boot_pose[unit]))
				unit.art_sprite.texture = cell
				unit._sync_rim_visual()
				RenderingServer.frame_post_draw.connect(_restore_boot_pose.bind(unit, original, cell), CONNECT_ONE_SHOT)
				return

func _restore_boot_pose(unit: BattleUnit, original: Texture2D, cell: Texture2D) -> void:
	if is_instance_valid(unit) and unit.art_sprite.texture == cell:
		unit.art_sprite.texture = original
		unit._sync_rim_visual()

var last_fall_caption := Vector2.ZERO
var last_fall_time := -1.0

# Living actors already reserve their ink. Preserve the same exclusion
# for the Mage as the last pose rolls out below the shield.
func _place_caption(actor: BattleUnit, anchor: Vector2, extent: Vector2, occupied: Array[Rect2]) -> Rect2:
	if actor != guard: return super._place_caption(actor, anchor, extent, occupied)
	for mage: BattleUnit in support:
		if not is_instance_valid(mage) or mage.visual_role != "mage" or mage.alive: continue
		var art := mage.art_sprite
		if not art.is_visible_in_tree() or art.texture == null or mage.modulate.a <= 0.17: continue
		var body: Rect2 = battle._mill_painted(art.texture)
		if art.flip_h: body.position.x = art.texture.get_width() - body.end.x
		body.position += art.get_rect().position
		body = art.global_transform * body
		body.position += _delta_at(mage)
		if not body.grow(48.0).intersects(Rect2(anchor, extent)): continue
		var blocked := occupied.duplicate()
		blocked.append(body.grow(4.0))
		# Keep a stable side even as the width of the death frames changes.
		var beside := anchor
		beside.x = maxf(body.end.x + 9.0, anchor.x + extent.x * 0.5 + 55.0)
		beside.y -= 28.0
		var clear: Rect2 = battle._readout_rect(beside, extent, blocked, false)
		last_fall_time = battle.combat_elapsed
		last_fall_caption = clear.position
		return clear
	var normal := super._place_caption(actor, anchor, extent, occupied)
	var elapsed: float = battle.combat_elapsed - last_fall_time
	if last_fall_time >= 0.0 and elapsed < 0.32:
		# Descend outside the shield ring before crossing under it.
		var desired := last_fall_caption
		desired.y = lerpf(last_fall_caption.y, normal.position.y, smoothstep(0.0, 0.12, elapsed))
		desired.x = lerpf(last_fall_caption.x, normal.position.x, smoothstep(0.07, 0.32, elapsed))
		return battle._readout_rect(desired, extent, occupied, false)
	return normal
