extends "res://scripts/battle/battle.gd"
## Isolated Chain Ferry A/B; same human stand-ins, plans and stats.
const TACTICS := preload("res://scripts/dev/combat_diversity_ferry_hook.gd")
const FOLLOWUP := preload("res://scripts/dev/combat_diversity_ferry_followup.gd")
const DEFINITION := preload("res://resources/encounters/qa_combat_diversity/chain_ferry.tres")
@export var hooking := true
@export var coordinated_followup := false
var ferry_hook: Node2D
var _pilot_started := false
var _last_phase := -2

func _ready() -> void:
	var session := get_tree().root.get_node_or_null("QAHubSession")
	if not is_instance_valid(session) or not session.available or not RunState.has_chosen_protagonist():
		set_process(false)
		get_tree().change_scene_to_file.call_deferred("res://scenes/dev/qa_hub.tscn")
		return
	isolated_encounter_review = true
	isolated_review_action_label = "В QA HUB"
	isolated_review_finished.connect(session.return_to_hub)
	RunState.combat_formation_by_card["qa_diversity_chain_ferry"] = clampi(int(session.last_entry.get("variant", 0)), 0, 1)
	super._ready()
	battle_backdrop.texture = preload("res://assets/pixel/battle/arenas/act2_southern_road/water_gate_scale_v2.webp")
	battle_backdrop.living_profile_id = ""
	battle_backdrop._configure_living_arena()
	battle_backdrop.set_living_enabled(false)
	deal_label.text = "АКТ II · QA-МАКЕТ"
	HUD.fit_battle_progress(deal_label)
	ferry_hook = FOLLOWUP.new() if coordinated_followup else TACTICS.new()
	units_layer.add_child(ferry_hook)
	ferry_hook.configure(_get_combat_bounds(),units,hooking)
	for actor: BattleUnit in units:
		if actor.team == 1:
			actor.show_enemy_name = true
			actor.name_label.visible = true

func _load_selected_encounter() -> EncounterData:
	var data := DEFINITION.duplicate() as EncounterData
	if not hooking:
		data.title += " · A"
		data.planning_hint = "ОБЫЧНЫЕ АТАКИ · КОНТРОЛЬНАЯ ГРУППА."
		data.planning_hint_detail = "Те же противники, позиции и характеристики; без броска крюка."
		data.formation_hint = "Крючник наверху, копейщик внизу."
		data.alternate_formation_hint = "Крючник внизу, копейщик наверху."
	elif coordinated_followup:
		data.title += " · C"
		data.planning_hint_detail += " После приземления ближайший доступный сообщник попробует нанести один обычный удар."
	return data

func _get_combat_bounds() -> Rect2:
	return Rect2(110,310,1060,132)

func _get_placement_regions() -> Array[Rect2]:
	return [Rect2(140,310,395,132)]

func _get_combat_start_wizard_line() -> String:
	return encounter.wizard_line

func _process(delta: float) -> void:
	super._process(delta)
	if not is_instance_valid(ferry_hook):
		return
	if combat_live and not battle_finished:
		if not _pilot_started:
			_pilot_started = true
			ferry_hook.start()
		ferry_hook.advance(delta)
		var phase: int = ferry_hook.phase if ferry_hook.running else -1
		if phase != _last_phase:
			_last_phase = phase
			match phase:
				TACTICS.WARN: _set_enemy_label("КРЮЧНИК · БРОСОК")
				TACTICS.PULL: _set_enemy_label("КРЮЧНИК · ПРИТЯГИВАНИЕ")
				TACTICS.RECOVER: _set_enemy_label("КРЮЧНИК · ПЕРЕДЫШКА")
				_: _set_enemy_label("НАЛЁТЧИКИ")

func _finish_battle(player_won: bool) -> void:
	if is_instance_valid(ferry_hook):
		ferry_hook.stop()
	super._finish_battle(player_won)
	result_subtitle.text = "QA-макет переправы: фон и крючник временные."

func _exit_tree() -> void:
	if is_instance_valid(ferry_hook):
		ferry_hook.stop()
