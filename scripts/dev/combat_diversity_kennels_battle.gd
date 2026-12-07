extends "res://scripts/battle/battle.gd"
## Isolated Kennels A/B; same roster, floor, plans and stats.
const TACTICS := preload("res://scripts/dev/combat_diversity_kennels_tactics.gd")
const DEFINITION := preload("res://resources/encounters/qa_combat_diversity/cursed_kennels.tres")
@export var lunging := true
@export var individual_rest := false
@export var campaign_trial := false
@export var campaign_kennels := false
var kennels_tactics: Node2D
var _pilot_started := false
var _last_phase := -2

func _campaign_context() -> bool:
	return campaign_trial or campaign_kennels

func _ready() -> void:
	var session := get_tree().root.get_node_or_null("QAHubSession")
	if campaign_kennels:
		if campaign_trial or not lunging or individual_rest or not SceneTransition.cursed_kennels_active():
			push_error("KENNELS_REGISTERED_FAIL: invalid registered route")
			set_process(false)
			get_tree().change_scene_to_file.call_deferred("res://scenes/main/main.tscn")
			return
	elif campaign_trial:
		if not SceneTransition.qa_kennels_trial_active() or not RunState.has_chosen_protagonist() or not lunging or individual_rest:
			push_error("KENNELS_CAMPAIGN_TRIAL_FAIL: unauthorized route")
			set_process(false)
			get_tree().change_scene_to_file.call_deferred("res://scenes/dev/qa_hub.tscn")
			return
	else:
		if not is_instance_valid(session) or not session.available or not RunState.has_chosen_protagonist():
			set_process(false)
			get_tree().change_scene_to_file.call_deferred("res://scenes/dev/qa_hub.tscn")
			return
		isolated_encounter_review = true
		isolated_review_action_label = "В QA HUB"
		isolated_review_finished.connect(session.return_to_hub)
		RunState.combat_formation_by_card["qa_diversity_cursed_kennels"] = clampi(int(session.last_entry.get("variant", 0)), 0, 1)
	super._ready()
	if campaign_trial:
		deal_label.text = RunState.get_progress_text() + " · QA"
	elif not campaign_kennels:
		deal_label.text = "АКТ I · QA-МАКЕТ"
	HUD.fit_battle_progress(deal_label)
	kennels_tactics = TACTICS.new()
	units_layer.add_child(kennels_tactics)
	kennels_tactics.configure(units,lunging,campaign_kennels)
	kennels_tactics.individual_rest = individual_rest
	if battle_finished:
		kennels_tactics.stop()
	for actor: BattleUnit in units:
		if actor.team == 1:
			actor.show_enemy_name = true
			actor.name_label.visible = true

# Only the two QA pressure routes may call this instance-only adjustment.
# Keep UnitData identity; the lunge controller recognizes the original path.
func _apply_qa_hound_hp(unit: BattleUnit, percent: int) -> void:
	if percent not in [25, 50] or unit.team != 1 or unit.unit_data.resource_path != "res://resources/units/bone_raider.tres":
		return
	unit.max_hp *= 1.0 + float(percent) / 100.0
	unit.hp = unit.max_hp
	unit.health_bar.max_value = unit.max_hp
	unit.health_bar.value = unit.hp

func _spawn_unit(data: UnitData, team: int, spawn_position: Vector2, name_override: String = "") -> void:
	super._spawn_unit(data, team, spawn_position, name_override)
	if campaign_trial:
		# Returns zero outside the authorized headless, isolated natural route.
		# The persistent manual F6 campaign and original B stay untouched.
		var percent := SceneTransition.qa_kennels_natural_trial_hound_hp_percent()
		if percent == 50:
			_apply_qa_hound_hp(units.back(), percent)

func _registered_encounter_id() -> String:
	return RunState.active_card_id if campaign_trial else super._registered_encounter_id()

func _load_selected_encounter() -> EncounterData:
	if campaign_kennels:
		return super._load_selected_encounter().duplicate() as EncounterData
	var data := DEFINITION.duplicate() as EncounterData
	if not lunging:
		data.title += " · A"
		data.planning_hint = "ОБЫЧНЫЕ АТАКИ · КОНТРОЛЬНАЯ ГРУППА."
		data.planning_hint_detail = "Те же противники, позиции и характеристики; без особых рывков."
	elif individual_rest:
		data.title += " · C"
		data.planning_hint_detail += " После броска каждый пёс не менее 3 секунд действует в обычном бою перед новой командой псаря."
	if campaign_trial:
		# Natural A/B routes keep the control's number of RNG formation draws.
		# The manual F6 profile retains both Kennels layouts.
		if SceneTransition.qa_kennels_natural_trial_active():
			var control := load(RunState.selected_encounter_path) as EncounterData
			if control != null and control.get_formation_count() == 1:
				data.alternate_enemy_positions = PackedVector2Array()
		data.enemy_names = PackedStringArray(["Гончая 1", "Гончая 2", "Псарь"])
		data.planning_hint_detail = data.planning_hint_detail.trim_suffix(" Спрайты временные.")
	return data

func _get_placement_regions() -> Array[Rect2]:
	return [PLAYER_PLACEMENT_BOUNDS.intersection(_get_combat_bounds())]

func _get_combat_start_wizard_line() -> String:
	return encounter.wizard_line

func _process(delta: float) -> void:
	super._process(delta)
	if not is_instance_valid(kennels_tactics):
		return
	if combat_live and not battle_finished:
		if not _pilot_started:
			_pilot_started = true
			kennels_tactics.start()
		kennels_tactics.advance(delta)
		var phase: int = kennels_tactics.phase if kennels_tactics.running else -1
		if phase != _last_phase:
			_last_phase = phase
			match phase:
				TACTICS.WARN: _set_enemy_label("ПСАРНЯ · ЛИНИЯ БРОСКА")
				TACTICS.LUNGE: _set_enemy_label("ПСАРНЯ · РЫВОК")
				TACTICS.RECOVER: _set_enemy_label("ПСАРНЯ · ПЕРЕДЫШКА")
				_: _set_enemy_label("ПСАРНЯ")

func _finish_battle(player_won: bool) -> void:
	if is_instance_valid(kennels_tactics):
		kennels_tactics.stop()
	super._finish_battle(player_won)
	if not _campaign_context():
		result_subtitle.text = "QA-макет псарни: механика отдельно, фон и спрайты временные."

func _exit_tree() -> void:
	if is_instance_valid(kennels_tactics):
		kennels_tactics.stop()
