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
			var elapsed: float = h.RECOVERY_SECONDS-h.remaining
			pose = 3 if elapsed < 0.12 else (4 if elapsed < 0.22 else (5 if elapsed < 0.33 else -1))
	h.source.present_qa_held_attack(pose,h.locked_direction.x < 0.0)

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


# Q03c isolated comparison. False on every ordinary route; only the
# disposable native capture toggles this instance flag after mounting.
var qa_caption_side_lanes := false
var _q03_join_search := false

func _joined_enemy_readout(unit: BattleUnit, occupied: Array[Rect2]) -> Rect2:
	_q03_join_search = qa_caption_side_lanes
	var result := super._joined_enemy_readout(unit, occupied)
	_q03_join_search = false
	return result

func _readout_rect(anchor: Vector2, extent: Vector2, occupied: Array[Rect2], prefer_up: bool) -> Rect2:
	var baseline := super._readout_rect(anchor, extent, occupied, prefer_up)
	if not _q03_join_search:
		return baseline
	var area := Rect2(8.0, 145.0, 1264.0, 411.0)
	anchor.x = clampf(anchor.x, area.position.x, area.end.x - extent.x)
	anchor.y = clampf(anchor.y, area.position.y, area.end.y - extent.y)
	var best := baseline
	var best_distance := baseline.position.distance_squared_to(anchor) if _float_lane_clear(baseline, area, occupied) else INF
	var lane_height := extent.y + 5.0
	# Preserve the existing joined name and HP block, obstacle union and
	# priority. Extend only horizontal candidate search, never actor placement.
	for lane in range(14):
		var dy := lane * lane_height
		if dy * dy >= best_distance:
			break
		for direction in [-1.0 if prefer_up else 1.0, 1.0 if prefer_up else -1.0]:
			for dx in [-100.0, 100.0, -125.0, 125.0, -150.0, 150.0, -175.0, 175.0, -200.0, 200.0, -225.0, 225.0]:
				var candidate := Rect2(anchor + Vector2(dx, direction * dy), extent)
				var distance := candidate.position.distance_squared_to(anchor)
				if distance >= best_distance or not _float_lane_clear(candidate, area, occupied):
					continue
				best = candidate
				best_distance = distance
	return best
