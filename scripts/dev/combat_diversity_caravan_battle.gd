extends "res://scripts/battle/battle.gd"
## Isolated Caravan A/B; same human stand-ins, plans and stats.
const TACTICS := preload("res://scripts/dev/combat_diversity_caravan_charge.gd")
const DEFINITION := preload("res://resources/encounters/qa_combat_diversity/caravan_camp.tres")
@export var charging := true
@export var longer_rest := false
var caravan_charge: Node2D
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
	RunState.combat_formation_by_card["qa_diversity_caravan_camp"] = clampi(int(session.last_entry.get("variant", 0)), 0, 1)
	super._ready()
	deal_label.text = "АКТ II · QA-МАКЕТ"
	HUD.fit_battle_progress(deal_label)
	caravan_charge = TACTICS.new()
	units_layer.add_child(caravan_charge)
	caravan_charge.configure(_get_combat_bounds(),units,charging,longer_rest)
	for actor: BattleUnit in units:
		if actor.team == 1:
			actor.show_enemy_name = true
			actor.name_label.visible = true

func _load_selected_encounter() -> EncounterData:
	var data := DEFINITION.duplicate() as EncounterData
	if not charging:
		data.title += " · A"
		data.planning_hint = "ОБЫЧНЫЕ АТАКИ · КОНТРОЛЬНАЯ ГРУППА."
		data.planning_hint_detail = "Те же противники, позиции и характеристики; без конного прохода."
		data.formation_hint = "Налётчик наверху, копейщик внизу."
		data.alternate_formation_hint = "Налётчик внизу, копейщик наверху."
	elif longer_rest:
		data.title += " · C"
		data.planning_hint_detail += " После передышки — не менее 5 с обычного боя до следующего налёта."
	return data

func _get_combat_bounds() -> Rect2:
	return Rect2(110,310,1060,132)

func _get_placement_regions() -> Array[Rect2]:
	return [Rect2(140,310,395,132)]

func _get_combat_start_wizard_line() -> String:
	return encounter.wizard_line

func _process(delta: float) -> void:
	super._process(delta)
	if not is_instance_valid(caravan_charge):
		return
	if combat_live and not battle_finished:
		if not _pilot_started:
			_pilot_started = true
			caravan_charge.start()
		caravan_charge.advance(delta)
		var phase: int = caravan_charge.phase if caravan_charge.running else -1
		if phase != _last_phase:
			_last_phase = phase
			match phase:
				TACTICS.WARN: _set_enemy_label("ВСАДНИК · КОРИДОР НАЛЁТА")
				TACTICS.CHARGE: _set_enemy_label("ВСАДНИК · ПРОХОД")
				TACTICS.RECOVER: _set_enemy_label("ВСАДНИК · ПЕРЕДЫШКА")
				_: _set_enemy_label("ВСАДНИК · ОБЫЧНЫЙ БОЙ" if longer_rest and caravan_charge.running else "НАЛЁТЧИКИ")

func _finish_battle(player_won: bool) -> void:
	if is_instance_valid(caravan_charge):
		caravan_charge.stop()
	super._finish_battle(player_won)
	result_subtitle.text = "QA-макет стоянки: всадник, фон и спрайты временные."

func _exit_tree() -> void:
	if is_instance_valid(caravan_charge):
		caravan_charge.stop()
