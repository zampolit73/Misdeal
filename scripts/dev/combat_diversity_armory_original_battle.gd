extends "res://scripts/dev/combat_diversity_armory_battle.gd"
## Three selected B designs, shared instance-local art. No global role or simulation-clock mutations.
const CANDIDATE := preload("res://scripts/dev/armory_plate_animation_preview.gd")
const CONTACT := {"prep":[1,2],"contact":3,"recovery":[[0.085,3],[0.16,4],[0.23,5]]}
const ROLE_NAMES := ["Пустые доспехи","Оружейник","Караульный"]
const ROLE_IDS := ["crypt_guard","bone_bailiff","bone_thrall"]
var original_art_ready := false
var _caption_material_cache: Dictionary = {}
var _caption_idle_envelopes: Dictionary = {}

func _load_selected_encounter() -> EncounterData:
	var data := super._load_selected_encounter()
	data.enemy_names = PackedStringArray(ROLE_NAMES)
	return data

func _ready() -> void:
	super._ready()
	if not is_instance_valid(armory_hazard):
		return
	var packs: Array[SpriteFrames] = [CANDIDATE.load_plate_candidate(), CANDIDATE.load_armorer_candidate(), CANDIDATE.load_watchman_candidate()]
	var enemies: Array[BattleUnit] = []
	for actor: BattleUnit in units:
		if actor.team == 1:
			enemies.append(actor)
	if enemies.size() != 3 or enemies[0] != armory_hazard.source:
		_fail_art("unexpected enemy roster")
		return
	var scales := [CANDIDATE.PLATE_SCALE,CANDIDATE.ARMORER_SCALE,CANDIDATE.WATCHMAN_SCALE]
	for i in range(3):
		if packs[i] == null or enemies[i].visual_role != ROLE_IDS[i] or not enemies[i].uses_polished_enemy_art or not enemies[i].base_sprite_scale.is_equal_approx(Vector2.ONE * scales[i]):
			_fail_art("missing strict atlas, role or scale mismatch")
			return
	for i in range(3):
		var actor := enemies[i]
		var top := float(CANDIDATE.CELL.y)
		for cel in range(packs[i].get_frame_count("idle")):
			top = minf(top, float(packs[i].get_frame_texture("idle",cel).get_image().get_used_rect().position.y))
		if not actor.install_qa_enemy_frames(packs[i],CONTACT,ROLE_NAMES[i],top,float(CANDIDATE.CELL.y),CANDIDATE.SOLE_Y+0.5,true):
			_fail_art("candidate install rejected")
			return
		actor.name_label.visible = true
		actor.show_enemy_name = false
		actor.name_label_anchor_y = BattleUnit.FLOOR_CONTACT_Y + 3.0
	original_art_ready = true
	armory_hazard.sweep_resolving.connect(_sweep_contact)
	if not campaign_armory:
		deal_label.text = "АКТ I · QA · ОРУЖЕЙНАЯ " + ("C" if narrow_sweep else ("B" if sweeping else "A")) + " · НОВЫЕ РОЛИ"
		HUD.fit_battle_progress(deal_label)

func _fail_art(reason: String) -> void:
	push_error("ARMORY_ORIGINAL_ART_FAIL: "+reason)
	if campaign_armory:
		# A broken art pack must not allow the wrong encounter to run or quit
		# a player's app. Return via the existing pause/Main checkpoint flow.
		_set_status("Оружейная недоступна: ошибка ресурсов. Откройте главное меню.")
		fight_button.disabled = true
		if is_instance_valid(combat_plan_controller):
			combat_plan_controller.ui.start_button.disabled = true
		set_process(false)
		return
	if campaign_trial:
		get_tree().quit(1)
		return
	var qa_session := get_tree().root.get_node_or_null("QAHubSession")
	if is_instance_valid(qa_session):
		qa_session.return_to_hub.call_deferred()

func _sweep_contact() -> void:
	# The real hazard is already in RECOVER and about to call take_damage.
	# No animation callback can initiate/retime a sweep.
	if original_art_ready:
		armory_hazard.source.present_qa_held_attack(3,armory_hazard.locked_direction.x < 0.0)

func _process(delta: float) -> void:
	super._process(delta)
	if not original_art_ready or not is_instance_valid(armory_hazard):
		return
	var h: Node2D = armory_hazard
	var pose := -1
	if h.running and h.held and h.source.alive and combat_live and not battle_finished:
		if h.phase == h.WARN:
			var elapsed: float = h.WARNING_SECONDS-h.remaining
			pose = 0 if elapsed < 0.22 else (1 if elapsed < 0.70 else 2)
		elif h.phase == h.RECOVER:
			pose = _recovery_pose(h)
	h.source.present_qa_held_attack(pose,h.locked_direction.x < 0.0)

func _recovery_pose(h: Node2D) -> int:
	var elapsed: float = h.RECOVERY_SECONDS-h.remaining
	return 3 if elapsed < 0.12 else (4 if elapsed < 0.22 else (5 if elapsed < 0.33 else -1))

func _finish_battle(player_won: bool) -> void:
	super._finish_battle(player_won)
	if original_art_ready:
		armory_hazard.source.present_qa_held_attack(-1,false)
		if not _campaign_context():
			result_subtitle.text = "QA: три новые роли Оружейной · механика без изменений."

# Cache per-texture painted alpha, then reserve the union of all idle
# cels in preparation. A breathing frame must never move a clickable
# name by a whole lane while the player is reaching for it.
func _painted_rect(tex: Texture2D) -> Rect2:
	var id := tex.get_instance_id()
	if not _caption_material_cache.has(id):
		var image := tex.get_image()
		_caption_material_cache[id] = Rect2(image.get_used_rect()) if image != null else Rect2(Vector2.ZERO,tex.get_size())
	return _caption_material_cache[id]

func _idle_envelope(actor: BattleUnit) -> Rect2:
	var frames := actor.sprite_frames
	if frames == null or not frames.has_animation("idle") or frames.get_frame_count("idle") == 0:
		return _painted_rect(actor.art_sprite.texture)
	var id := frames.get_instance_id()
	if not _caption_idle_envelopes.has(id):
		var envelope := Rect2()
		for cel in range(frames.get_frame_count("idle")):
			var painted := _painted_rect(frames.get_frame_texture("idle",cel))
			if painted.has_area():
				envelope = envelope.merge(painted) if envelope.has_area() else painted
		_caption_idle_envelopes[id] = envelope
	return _caption_idle_envelopes[id]

# Reserve actual painted bounds, not mechanical hit circles or the entire
# atlas cell. In combat keep the previous per-displayed-cel reservation.
func _caption_obstacles() -> Array[Rect2]:
	var result: Array[Rect2] = []
	if not original_art_ready:
		return result
	for actor: BattleUnit in units:
		if not is_instance_valid(actor) or not actor.alive:
			continue
		var sprite := actor.art_sprite
		if not sprite.is_visible_in_tree() or sprite.texture == null:
			continue
		var tex := sprite.texture
		var painted := _painted_rect(tex) if combat_live else _idle_envelope(actor)
		if not painted.has_area():
			continue
		if sprite.flip_h:
			painted.position.x = tex.get_size().x - painted.end.x
		if sprite.flip_v:
			painted.position.y = tex.get_size().y - painted.end.y
		painted.position += sprite.get_rect().position
		result.append(sprite.global_transform * painted)
	return result

func _join_enemy_caption(unit: BattleUnit) -> bool:
	return original_art_ready and unit.team == 1 and unit.qa_contact_frames != null and not combat_live and not battle_finished


# Reference Gap Closure: preparation-only owner-aware joined caption.
# Enabled for the registered Armory presentation after paired native evidence.
# Reversible per instance for A/B review; never changes live combat lanes.
var qa_caption_owner_aware := true
var _gap_caption_owner: BattleUnit
# One exact-input result per actor; no stale occupancy or approximate geometry.
var _gap_caption_cache: Dictionary = {}
var qa_caption_cache_hits := 0
var qa_caption_cache_misses := 0

func _joined_enemy_readout(unit: BattleUnit, occupied: Array[Rect2]) -> Rect2:
	if not qa_caption_owner_aware or not _join_enemy_caption(unit):
		return super._joined_enemy_readout(unit, occupied)
	_gap_caption_owner = unit
	var result := super._joined_enemy_readout(unit, occupied)
	_gap_caption_owner = null
	return result

func _gap_actor_ink(actor: BattleUnit) -> Rect2:
	var sprite := actor.art_sprite
	if not sprite.is_visible_in_tree() or sprite.texture == null:
		return Rect2()
	var painted := _idle_envelope(actor)
	if sprite.flip_h:
		painted.position.x = sprite.texture.get_size().x - painted.end.x
	if sprite.flip_v:
		painted.position.y = sprite.texture.get_size().y - painted.end.y
	painted.position += sprite.get_rect().position
	return sprite.global_transform * painted

func _gap_rect_distance(a: Rect2, b: Rect2) -> float:
	var dx := maxf(0.0, maxf(a.position.x - b.end.x, b.position.x - a.end.x))
	var dy := maxf(0.0, maxf(a.position.y - b.end.y, b.position.y - a.end.y))
	return Vector2(dx, dy).length()

func _gap_caption_score(block: Rect2, hp_offset: Vector2, hp_size: Vector2, own: Rect2, others: Array[Rect2], anchor: Vector2) -> Vector2:
	var hp := Rect2(block.position + hp_offset, hp_size)
	var own_gap := _gap_rect_distance(hp, own)
	var nearest := INF
	for other in others:
		nearest = minf(nearest, _gap_rect_distance(hp, other))
	return Vector2(maxf(0.0, own_gap - nearest + 5.0), block.position.distance_squared_to(anchor))

func _readout_rect(anchor: Vector2, extent: Vector2, occupied: Array[Rect2], prefer_up: bool) -> Rect2:
	if not is_instance_valid(_gap_caption_owner):
		return super._readout_rect(anchor, extent, occupied, prefer_up)
	var owner := _gap_caption_owner
	var own := _gap_actor_ink(owner)
	if not own.has_area():
		return super._readout_rect(anchor, extent, occupied, prefer_up)
	var others: Array[Rect2] = []
	for actor: BattleUnit in units:
		if actor != owner and is_instance_valid(actor) and actor.alive:
			var ink := _gap_actor_ink(actor)
			if ink.has_area():
				others.append(ink)
	var hp_size := owner.health_bar.size
	var name_size := _name_readout_extent(owner.name_label)
	var bar_local := Rect2(Vector2(-hp_size.x * 0.5 - 15.0, -5.0), hp_size + Vector2(15.0, 10.0))
	var name_local := Rect2(Vector2(-name_size.x * 0.5, -name_size.y - 2.0), name_size)
	var hp_offset := Vector2(-hp_size.x * 0.5, 0.0) - bar_local.merge(name_local).position
	var owner_id := owner.get_instance_id()
	var inputs := [anchor, extent, prefer_up, own, others, hp_offset, hp_size, occupied.duplicate()]
	var cached: Dictionary = _gap_caption_cache.get(owner_id, {})
	if not cached.is_empty() and cached["inputs"] == inputs:
		qa_caption_cache_hits += 1
		return cached["rect"]
	qa_caption_cache_misses += 1
	var baseline := super._readout_rect(anchor, extent, occupied, prefer_up)
	var area := Rect2(8.0, 145.0, 1264.0, 411.0)
	anchor.x = clampf(anchor.x, area.position.x, area.end.x - extent.x)
	anchor.y = clampf(anchor.y, area.position.y, area.end.y - extent.y)
	var best := baseline
	var score := _gap_caption_score(best, hp_offset, hp_size, own, others, anchor) if _float_lane_clear(best, area, occupied) else Vector2(INF, INF)
	if score.x <= 0.0:
		_gap_caption_cache[owner_id] = {"inputs":inputs,"rect":baseline}
		return baseline
	var candidates: Array[Vector2] = []
	for lane in range(14):
		for sign_y in [-1.0, 1.0]:
			for x in range(-225, 226, 25):
				candidates.append(anchor + Vector2(x, sign_y * lane * (extent.y + 5.0)))
	for y in [own.position.y - extent.y - 4.0, own.position.y, own.get_center().y - extent.y * 0.5, own.end.y - extent.y, own.end.y + 4.0]:
		candidates.append(Vector2(own.position.x - extent.x - 4.0, y))
		candidates.append(Vector2(own.end.x + 4.0, y))
	for pos in candidates:
		var candidate := Rect2(pos, extent)
		if not _float_lane_clear(candidate, area, occupied):
			continue
		var next_score := _gap_caption_score(candidate, hp_offset, hp_size, own, others, anchor)
		if next_score.x < score.x or (is_equal_approx(next_score.x, score.x) and next_score.y < score.y):
			score = next_score
			best = candidate
	_gap_caption_cache[owner_id] = {"inputs":inputs,"rect":best}
	return best
