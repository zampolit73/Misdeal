extends "res://scripts/dev/combat_diversity_battery_mechanic_battle.gd"
## Isolated actual Battery B; only the per-instance presentation changes.
const CANDIDATE := preload("res://scripts/dev/battery_operator_animation_preview.gd")
const VISUAL_HAZARD := preload("res://scripts/dev/combat_diversity_battery_original_hazard.gd")
const CONTACT := {"prep":[1,2],"contact":3,"recovery":[[0.085,3],[0.16,4],[0.23,5]]}
const ROLE_NAMES := ["Расчётчик","Часовой 1","Часовой 2"]
const ROLE_IDS := ["bone_archer","skeleton","skeleton"]
var original_art_ready := false
var _caption_material_cache: Dictionary = {}
var _caption_idle_envelopes: Dictionary = {}

func _create_diversity_hazard() -> Node2D:
	var controller := VISUAL_HAZARD.new()
	controller.variant = mechanic_variant
	return controller

func _load_selected_encounter() -> EncounterData:
	var data := super._load_selected_encounter()
	data.enemy_names = PackedStringArray(ROLE_NAMES)
	return data

func _ready() -> void:
	super._ready()
	if not is_instance_valid(diversity_hazard):
		return
	_qa_ready_begin()
	var operator_pack := CANDIDATE.load_operator_candidate()
	_qa_ready_mark("operator_atlas")
	var sentry_pack := CANDIDATE.load_sentry_candidate()
	_qa_ready_mark("sentry_atlas")
	var packs: Array[SpriteFrames] = [operator_pack,sentry_pack,sentry_pack]
	var enemies: Array[BattleUnit] = []
	for actor: BattleUnit in units:
		if actor.team == 1:
			enemies.append(actor)
	if mechanic_variant != "b" or enemies.size() != 3 or enemies[0] != diversity_hazard.source:
		_fail_art("unexpected B roster")
		return
	var scales := [CANDIDATE.OPERATOR_SCALE,CANDIDATE.SENTRY_SCALE,CANDIDATE.SENTRY_SCALE]
	for i in range(3):
		var actor := enemies[i]
		var frames := packs[i]
		if frames == null or actor.visual_role != ROLE_IDS[i] or not actor.uses_polished_enemy_art or not actor.base_sprite_scale.is_equal_approx(Vector2.ONE * scales[i]):
			_fail_art("missing strict atlas, role or scale mismatch")
			return
		# Frame timers share native combat RNG; preserve count, fps and loops.
		for state: String in CANDIDATE.STATES:
			if actor.sprite_frames.get_frame_count(state) != frames.get_frame_count(state) or not is_equal_approx(actor.sprite_frames.get_animation_speed(state),frames.get_animation_speed(state)) or actor.sprite_frames.get_animation_loop(state) != frames.get_animation_loop(state):
				_fail_art("native animation clock mismatch")
				return
	_qa_ready_mark("clock_validation")
	for i in range(3):
		var actor := enemies[i]
		var top := float(CANDIDATE.CELL.y)
		for cel in range(packs[i].get_frame_count("idle")):
			top = minf(top,_painted_rect(packs[i].get_frame_texture("idle",cel)).position.y)
		if not actor.install_qa_enemy_frames(packs[i],CONTACT,ROLE_NAMES[i],top,float(CANDIDATE.CELL.y),CANDIDATE.SOLE_Y+0.5,true):
			_fail_art("candidate install rejected")
			return
		actor.name_label.visible = true
		actor.show_enemy_name = false
		actor.name_label_anchor_y = BattleUnit.FLOOR_CONTACT_Y + 3.0
	_qa_ready_mark("install_and_readback")
	# Measured tip of released crossbow in cel 3, relative to wide cell centre.
	enemies[0].qa_ranged_release_anchor = Vector2(30,-12)
	original_art_ready = true
	deal_label.text = "АКТ I · QA · БАТАРЕЯ · НОВЫЕ РОЛИ"
	HUD.fit_battle_progress(deal_label)
	_qa_ready_mark("final_labels")
	_qa_ready_report("battery_roles")

func _fail_art(reason: String) -> void:
	push_error("BATTERY_ORIGINAL_ART_FAIL: "+reason)
	fight_button.disabled = true
	if is_instance_valid(combat_plan_controller):
		combat_plan_controller.ui.start_button.disabled = true
	_set_status("Батарея недоступна: ошибка ресурсов. F10 — QA Hub.")
	set_process(false)

func _finish_battle(player_won: bool) -> void:
	super._finish_battle(player_won)
	if not registered_battery:
		result_subtitle.text = "QA: расчётчик и часовые A · арена и механика B."

# Same painted-bound collision-resolved readouts used by other role proposals.
func _painted_rect(tex: Texture2D) -> Rect2:
	var id := tex.get_instance_id()
	if not _caption_material_cache.has(id):
		if tex.has_meta(CANDIDATE.VALIDATED_CEL_BOUNDS):
			_caption_material_cache[id] = Rect2(tex.get_meta(CANDIDATE.VALIDATED_CEL_BOUNDS))
		else:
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
