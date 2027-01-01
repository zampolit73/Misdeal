extends "res://scripts/dev/combat_diversity_kennels_art_battle.gd"
## Real isolated B/C mechanics with original role candidate atlases. No
## gameplay identity, body size, resource, global animation cache or RNG change.
const CANDIDATE := preload("res://scripts/dev/kennels_hound_animation_preview.gd")
const CONTACT := {"prep":[1,2],"contact":3,"recovery":[[0.085,3],[0.16,4],[0.23,5]]}
@export var arena_review := false
# Only the dedicated 5.2 route opts in; every old plate remains static.
@export var living_courtyard := false
const COURTYARD_PLATE := "res://assets/pixel/battle/arenas/qa_combat_diversity_kennels/b.webp"
const COURTYARD_SHADER := preload("res://shaders/kennels_courtyard_living.gdshader")
var pair_art_ready := false
var _chain_tension := Vector2.ZERO
var _released_at := Vector2(-10, -10)
var _seen_launches := 0
var _caption_material_cache: Dictionary = {}
var _caption_idle_envelopes: Dictionary = {}

func _ready() -> void:
	super._ready()
	if not is_instance_valid(kennels_tactics):
		return
	var hound_frames := CANDIDATE.load_candidate()
	var handler_frames := CANDIDATE.load_candidate(true)
	if hound_frames == null or handler_frames == null or kennels_tactics.hounds.size() != 2 or not is_instance_valid(kennels_tactics.handler):
		_fail_pair_art("missing strict atlas or roster")
		return
	var handler: BattleUnit = kennels_tactics.handler
	var command := handler_frames.get_frame_texture("idle", 3)
	var hound_top := _idle_top(hound_frames)
	var handler_top := _idle_top(handler_frames)
	# The raised chain is not repeated in the normal idle cycle.
	handler_frames.remove_frame("idle", 3)
	var ok := handler.install_qa_enemy_frames(handler_frames, CONTACT, "Псарь", handler_top)
	handler.qa_command_texture = command
	# Keep named preparation targets but follow ordinary enemy presentation
	# during combat: HP badges identify the actors without stacking names.
	handler.show_enemy_name = false
	handler.name_label_anchor_y = BattleUnit.FLOOR_CONTACT_Y + 3.0
	for i in range(kennels_tactics.hounds.size()):
		var hound: BattleUnit = kennels_tactics.hounds[i]
		ok = hound.install_qa_enemy_frames(hound_frames, CONTACT, "Гончая %d" % (i+1), hound_top) and ok
		hound.show_enemy_name = false
		hound.name_label_anchor_y = BattleUnit.FLOOR_CONTACT_Y + 3.0
	pair_art_ready = ok
	if not ok:
		_fail_pair_art("candidate install rejected")
		return
	if not _campaign_context():
		deal_label.text = "АКТ I · QA · ПСАРНЯ " + ("C" if individual_rest else "B") + " · НОВЫЕ РОЛИ"
		if arena_review:
			deal_label.text = "АКТ I · QA · ПСАРНЯ · ФОН " + preview_label
	if campaign_kennels and not living_courtyard:
		_fail_pair_art("registered living courtyard required")
		return
	if living_courtyard:
		if not arena_review or preview_label != "B" or preview_texture == null or preview_texture.resource_path != COURTYARD_PLATE or preview_texture.get_size() != Vector2(1280,720):
			push_error("KENNELS_LIVING_FAIL: exact selected B required")
			if campaign_kennels:
				_fail_pair_art("exact selected B required")
			return
		# Base art scene already clears the crypt mask. Preserve the established
		# authored backdrop time, enable/pause/result lifecycle.
		var courtyard_material := ShaderMaterial.new()
		courtyard_material.shader = COURTYARD_SHADER
		courtyard_material.set_shader_parameter("gate_chains", campaign_kennels)
		battle_backdrop.living_material = courtyard_material
		battle_backdrop.set_living_enabled(true)
		if not _campaign_context():
			deal_label.text += " · ЖИВОЙ"
	if _campaign_context() and battle_finished:
		battle_backdrop.finish_living_arena(RunState.last_battle_won)
	HUD.fit_battle_progress(deal_label)

func _fail_pair_art(reason: String) -> void:
	push_error("KENNELS_PAIR_ART_FAIL: " + reason)
	if campaign_kennels:
		_set_status("Псарня недоступна: ошибка ресурсов. Откройте главное меню.")
		fight_button.disabled = true
		if is_instance_valid(combat_plan_controller):
			combat_plan_controller.ui.start_button.disabled = true
		set_process(false)

static func _idle_top(frames: SpriteFrames) -> float:
	var top := 96.0
	for index in range(frames.get_frame_count("idle")):
		var image := frames.get_frame_texture("idle", index).get_image()
		top = minf(top, float(image.get_used_rect().position.y))
	return top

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
# 96x96 cell. In combat keep the previous per-displayed-cel reservation.
func _caption_obstacles() -> Array[Rect2]:
	var result: Array[Rect2] = []
	if not pair_art_ready:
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
	return pair_art_ready and unit.team == 1 and unit.qa_contact_frames != null and not combat_live and not battle_finished


func _process(delta: float) -> void:
	super._process(delta)
	if not pair_art_ready or not is_instance_valid(kennels_tactics):
		return
	if campaign_kennels:
		_sync_kennel_chains(delta)
	var handler: BattleUnit = kennels_tactics.handler
	if is_instance_valid(handler):
		handler.qa_command_active = combat_live and not battle_finished and handler.alive and kennels_tactics.running and kennels_tactics.phase == TACTICS.WARN
		if not handler.qa_command_active and handler.art_sprite.texture == handler.qa_command_texture:
			handler.art_sprite.texture = handler.sprite_frames.get_frame_texture("idle", 0)
			handler._sync_rim_visual()

# Only read the controller after its turn. A cancelled order unwinds quietly.
# The launch counter, not proximity or the hit, releases the matching gate.
func _sync_kennel_chains(delta: float) -> void:
	var iron: ShaderMaterial = battle_backdrop.living_material
	if iron == null or iron.shader != COURTYARD_SHADER or battle_backdrop.living_finished:
		return
	var launched: bool = kennels_tactics.launches > _seen_launches
	_seen_launches = kennels_tactics.launches
	if not battle_backdrop.living_enabled:
		_chain_tension = Vector2.ZERO
		_released_at = Vector2(-10, -10)
	elif battle_backdrop.living_paused or get_tree().paused:
		return
	else:
		_chain_tension = _chain_tension.move_toward(Vector2.ZERO, 3.2 * delta)
		var gate: int = kennels_tactics.active_path.get("hound", -1)
		if gate in [0, 1] and kennels_tactics.running:
			if kennels_tactics.phase == TACTICS.WARN:
				_chain_tension[gate] = 1.0 - smoothstep(0.0, TACTICS.WARNING_SECONDS, kennels_tactics.remaining)
			elif launched and kennels_tactics.phase == TACTICS.LUNGE:
				_chain_tension[gate] = 0.0
				_released_at[gate] = battle_backdrop.living_elapsed
	iron.set_shader_parameter("tension", _chain_tension)
	iron.set_shader_parameter("released_at", _released_at)


func _finish_battle(player_won: bool) -> void:
	super._finish_battle(player_won)
	if not _campaign_context():
		result_subtitle.text = "QA: новые гончие и псарь · фон " + preview_label + (" · живой двор" if living_courtyard else "") + " · без изменения механики."
