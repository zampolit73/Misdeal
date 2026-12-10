extends "res://scripts/dev/act2_deck_battle.gd"
## Isolated Mill comparison, never referenced from an actual campaign scene.
## Reuse the same obstacle policy as the registered Armory and Kennels.
var qa_reserve_silhouettes := false
var _paint_cache: Dictionary = {}
var _idle_cache: Dictionary = {}
# B2: transient geometry of the visible owners in this caption pass only.
var _owner_ink: Dictionary = {}
# B3: previous safe slot relative to the actor, presentation-only.
var _previous_hp_offset: Dictionary = {}

func _painted(texture: Texture2D) -> Rect2:
	var id := texture.get_instance_id()
	if not _paint_cache.has(id):
		var image := texture.get_image()
		_paint_cache[id] = Rect2(image.get_used_rect()) if image != null else Rect2(Vector2.ZERO,texture.get_size())
	return _paint_cache[id]

func _idle_envelope(actor: BattleUnit) -> Rect2:
	var frames := actor.sprite_frames
	if frames == null or not frames.has_animation("idle") or frames.get_frame_count("idle")==0:
		return _painted(actor.art_sprite.texture)
	var id := frames.get_instance_id()
	if not _idle_cache.has(id):
		var envelope := Rect2()
		for cel in range(frames.get_frame_count("idle")):
			var painted := _painted(frames.get_frame_texture("idle",cel))
			if painted.has_area():
				envelope = envelope.merge(painted) if envelope.has_area() else painted
		_idle_cache[id] = envelope
	return _idle_cache[id]

func _caption_obstacles() -> Array[Rect2]:
	var result: Array[Rect2] = super._caption_obstacles()
	_owner_ink.clear()
	if not qa_reserve_silhouettes or not isolated_encounter_review or road_card.get("id","") != "act2_mill_channel":
		return result
	for actor: BattleUnit in units:
		if not is_instance_valid(actor) or not actor.alive:
			continue
		var sprite := actor.art_sprite
		if not sprite.is_visible_in_tree() or sprite.texture == null:
			continue
		var tex := sprite.texture
		var painted := _painted(tex) if combat_live else _idle_envelope(actor)
		if not painted.has_area():
			continue
		if sprite.flip_h:
			painted.position.x = tex.get_size().x-painted.end.x
		if sprite.flip_v:
			painted.position.y = tex.get_size().y-painted.end.y
		painted.position += sprite.get_rect().position
		var ink := sprite.global_transform * painted
		result.append(ink)
		_owner_ink[actor] = ink
	return result

# Only intercept an actual HP placement request. Name, warning and transient
# readouts still use the inherited layout. All actor/gameplay state is untouched.
func _readout_rect(anchor: Vector2, extent: Vector2, occupied: Array[Rect2], prefer_up: bool) -> Rect2:
	var baseline := super._readout_rect(anchor, extent, occupied, prefer_up)
	if _owner_ink.is_empty():
		_previous_hp_offset.clear()
		return baseline
	var owner: BattleUnit = null
	for actor: BattleUnit in units:
		if not _owner_ink.has(actor) or not actor.health_bar.is_visible_in_tree():
			continue
		var desired := actor.global_position + actor.health_bar_anchor - Vector2(15.0, 5.0)
		var expected_extent := actor.health_bar.size + Vector2(15.0, 10.0)
		if anchor.is_equal_approx(desired) and extent.is_equal_approx(expected_extent):
			owner = actor
			break
	if owner == null:
		return baseline
	var area := Rect2(8.0, 145.0, 1264.0, 411.0)
	var own_ink: Rect2 = _owner_ink[owner]
	var best := baseline
	var best_score := INF
	if _float_lane_clear(baseline, area, occupied):
		best_score = _owner_score(baseline, owner, own_ink, anchor)
	# Preserve the original collision-safe fallback, but search horizontal
	# alternatives and positions just above/below the actual painted body.
	# The collision extent includes the badge and padding; the score uses HP only.
	var ys: Array[float] = [anchor.y, own_ink.position.y - extent.y - 4.0, own_ink.end.y + 4.0]
	for lane in range(1, 9):
		ys.append(anchor.y - lane * (extent.y + 5.0))
		ys.append(anchor.y + lane * (extent.y + 5.0))
	var xs: Array[float] = [anchor.x, own_ink.position.x - extent.x - 4.0, own_ink.end.x + 4.0, own_ink.get_center().x - extent.x * 0.5]
	if _previous_hp_offset.has(owner):
		var previous: Vector2 = owner.global_position + _previous_hp_offset[owner]
		var retained := Rect2(previous, extent)
		if _float_lane_clear(retained, area, occupied):
			var retained_score := _owner_score(retained, owner, own_ink, anchor)
			if retained_score < best_score:
				best = retained
				best_score = retained_score
		xs.append(previous.x)
		ys.append(previous.y)
	for lane in range(1, 6):
		xs.append(anchor.x - lane * 25.0)
		xs.append(anchor.x + lane * 25.0)
	for y: float in ys:
		for x: float in xs:
			var candidate := Rect2(Vector2(clampf(x, area.position.x, area.end.x - extent.x), clampf(y, area.position.y, area.end.y - extent.y)), extent)
			if not _float_lane_clear(candidate, area, occupied):
				continue
			var score := _owner_score(candidate, owner, own_ink, anchor)
			if score < best_score:
				best_score = score
				best = candidate
	if _float_lane_clear(best, area, occupied):
		_previous_hp_offset[owner] = best.position - owner.global_position
	else:
		_previous_hp_offset.erase(owner)
	return best

func _rect_gap(a: Rect2, b: Rect2) -> float:
	var dx := maxf(0.0, maxf(a.position.x - b.end.x, b.position.x - a.end.x))
	var dy := maxf(0.0, maxf(a.position.y - b.end.y, b.position.y - a.end.y))
	return Vector2(dx, dy).length()

func _owner_score(candidate: Rect2, owner: BattleUnit, own_ink: Rect2, anchor: Vector2) -> float:
	var bar := Rect2(candidate.position + Vector2(15.0, 5.0), owner.health_bar.size)
	var own_gap := _rect_gap(bar, own_ink)
	var other_gap := INF
	for actor in _owner_ink:
		if actor != owner:
			var other_ink: Rect2 = _owner_ink[actor]
			other_gap = minf(other_gap, _rect_gap(bar, other_ink))
	var risk := maxf(0.0, own_gap - other_gap - 15.0)
	# Prefer no wrong-nearest-owner risk; then keep both the actual body and
	# the authored anchor close. No claim of temporal stability until native review.
	var movement := 0.0
	if _previous_hp_offset.has(owner):
		var previous: Vector2 = owner.global_position + _previous_hp_offset[owner]
		movement = candidate.position.distance_to(previous)
	# Hard ownership priority stays intact. Prefer the authored anchor and
	# avoid gratuitous lane hops; an unsafe old lane never gets retained.
	return (100000.0 if risk > 0.0 else 0.0) + risk * 100.0 + own_gap * 0.5 + candidate.position.distance_to(anchor) * 2.0 + movement * 1.5
