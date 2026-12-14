extends "res://scripts/battle/battle.gd"
## Shared exact Armory implementation. Historical QA A/B/C and registered encounter routes.
const SWEEP := preload("res://scripts/dev/combat_diversity_armory_hazard.gd")
const DEFINITION := preload("res://resources/encounters/qa_combat_diversity/cursed_armory.tres")
@export var sweeping := true
@export var narrow_sweep := false
@export var campaign_trial := false
@export var campaign_armory := false
var armory_hazard: Node2D
var _pilot_started := false
var _last_phase := -2

func _campaign_context() -> bool:
	return campaign_trial or campaign_armory

func _new_armory_hazard() -> Node2D:
	return SWEEP.new()

func _ready() -> void:
	if campaign_armory:
		if campaign_trial or not sweeping or narrow_sweep or not SceneTransition.cursed_armory_active():
			push_error("ARMORY_REGISTERED_FAIL: invalid registered route")
			set_process(false)
			get_tree().change_scene_to_file.call_deferred("res://scenes/main/main.tscn")
			return
	elif campaign_trial:
		if not SceneTransition.qa_armory_trial_active() or not RunState.has_chosen_protagonist():
			push_error("ARMORY_CAMPAIGN_TRIAL_FAIL: unauthorized route")
			get_tree().quit(1)
			return
	else:
		var session := get_tree().root.get_node_or_null("QAHubSession")
		if not is_instance_valid(session) or not session.available or not RunState.has_chosen_protagonist():
			set_process(false)
			get_tree().change_scene_to_file.call_deferred("res://scenes/dev/qa_hub.tscn")
			return
		isolated_encounter_review = true
		isolated_review_action_label = "В QA HUB"
		isolated_review_finished.connect(session.return_to_hub)
		RunState.combat_formation_by_card["qa_diversity_cursed_armory"] = clampi(int(session.last_entry.get("variant", 0)), 0, 1)
	super._ready()
	if not campaign_armory:
		deal_label.text = "АКТ I · QA-МАКЕТ"
		HUD.fit_battle_progress(deal_label)
	armory_hazard = _new_armory_hazard()
	units_layer.add_child(armory_hazard)
	armory_hazard.configure(_get_combat_bounds(), units, sweeping)
	armory_hazard.narrow_sweep = narrow_sweep
	if battle_finished:
		armory_hazard.stop()

func _registered_encounter_id() -> String:
	return RunState.active_card_id if campaign_trial else super._registered_encounter_id()

func _load_selected_encounter() -> EncounterData:
	if campaign_armory:
		return super._load_selected_encounter().duplicate() as EncounterData
	var data := DEFINITION.duplicate() as EncounterData
	# Match the control card's number of formation choices and persist only its
	# registered identity, never the experimental encounter id.
	if campaign_trial:
		var original := load(RunState.selected_encounter_path) as EncounterData
		if original.get_formation_count() == 1:
			data.alternate_enemy_positions = PackedVector2Array()
	if not sweeping:
		data.title = "ПРОКЛЯТАЯ ОРУЖЕЙНАЯ · A"
		data.planning_hint = "ОБЫЧНЫЕ АТАКИ · КОНТРОЛЬНАЯ ГРУППА."
		data.planning_hint_detail = "Те же противники и характеристики, но доспехи атакуют одного героя без специального замаха или уязвимости."
	elif narrow_sweep:
		data.title += " · C"
		data.planning_hint = "ЗАМАХ 70° · ПОСЛЕ УДАРА ЛАТЫ УЯЗВИМЫ."
	return data

func _get_placement_regions() -> Array[Rect2]:
	return [PLAYER_PLACEMENT_BOUNDS.intersection(_get_combat_bounds())]

func _get_combat_start_wizard_line() -> String:
	return encounter.wizard_line

func _process(delta: float) -> void:
	super._process(delta)
	if not is_instance_valid(armory_hazard):
		return
	if combat_live and not battle_finished:
		if not _pilot_started:
			_pilot_started = true
			armory_hazard.start()
		armory_hazard.advance(delta)
		var phase: int = armory_hazard.phase if armory_hazard.running else -1
		if phase != _last_phase:
			_last_phase = phase
			match phase:
				SWEEP.WARN: _set_enemy_label("ДОСПЕХИ · ЗАМАХ")
				SWEEP.RECOVER: _set_enemy_label("ДОСПЕХИ · УЯЗВИМЫ (+25% УРОНА)")
				_: _set_enemy_label("НЕЖИТЬ")

func _finish_battle(player_won: bool) -> void:
	if is_instance_valid(armory_hazard):
		armory_hazard.stop()
	super._finish_battle(player_won)
	if not _campaign_context():
		result_subtitle.text = "QA-макет: механика проверяется отдельно, арт временный."

func _exit_tree() -> void:
	if is_instance_valid(armory_hazard):
		armory_hazard.stop()
