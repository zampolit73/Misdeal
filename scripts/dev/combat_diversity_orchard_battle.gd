extends "res://scripts/battle/battle.gd"
## Isolated A/B; same encounter, same normal combat in both paths.
const TACTICS := preload("res://scripts/dev/combat_diversity_orchard_tactics.gd")
const DEFINITION := preload("res://resources/encounters/qa_combat_diversity/abandoned_orchard.tres")
@export var coordinated := true
@export var reachable_focus := false
var orchard_tactics: Node2D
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
	RunState.combat_formation_by_card["qa_diversity_abandoned_orchard"] = clampi(int(session.last_entry.get("variant", 0)), 0, 1)
	super._ready()
	deal_label.text = "АКТ II · QA-МАКЕТ"
	HUD.fit_battle_progress(deal_label)
	orchard_tactics = TACTICS.new()
	units_layer.add_child(orchard_tactics)
	orchard_tactics.configure(units, coordinated)
	orchard_tactics.reachable_focus = reachable_focus

func _load_selected_encounter() -> EncounterData:
	var data := DEFINITION.duplicate() as EncounterData
	if not coordinated:
		data.title += " · A"
		data.planning_hint = "ОБЫЧНЫЕ АТАКИ · КОНТРОЛЬНАЯ ГРУППА."
		data.planning_hint_detail = "Те же противники, позиции и характеристики. Пращник и засадный боец выбирают цели как обычно, без совместной метки."
	elif reachable_focus:
		data.title += " · C"
		data.planning_hint_detail += " Приоритет — цель, до которой оба нападающих могут добраться; метка действует до 6 сек."
	return data

func _get_combat_bounds() -> Rect2:
	return Rect2(110, 310, 1060, 132)

func _get_placement_regions() -> Array[Rect2]:
	# Same safe, visibly marked central deployment for both enemy layouts.
	return [Rect2(240, 310, 295, 118)]

func _get_combat_start_wizard_line() -> String:
	return encounter.wizard_line

func _process(delta: float) -> void:
	super._process(delta)
	if not is_instance_valid(orchard_tactics):
		return
	if combat_live and not battle_finished:
		if not _pilot_started:
			_pilot_started = true
			orchard_tactics.start()
		orchard_tactics.advance(delta)
		var phase: int = orchard_tactics.phase if orchard_tactics.running else -1
		if phase != _last_phase:
			_last_phase = phase
			match phase:
				TACTICS.WARN: _set_enemy_label("ПРАЩНИК · СИГНАЛ ЗАСАДЫ")
				TACTICS.FOCUS: _set_enemy_label("НАЛЁТЧИКИ · ОБЩАЯ ЦЕЛЬ")
				_: _set_enemy_label("НАЛЁТЧИКИ")

func _finish_battle(player_won: bool) -> void:
	if is_instance_valid(orchard_tactics):
		orchard_tactics.stop()
	super._finish_battle(player_won)
	result_subtitle.text = "QA-макет сада: механика отдельно, фон и спрайты временные."

func _exit_tree() -> void:
	if is_instance_valid(orchard_tactics):
		orchard_tactics.stop()
