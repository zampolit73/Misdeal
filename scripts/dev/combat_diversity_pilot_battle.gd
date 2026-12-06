extends "res://scripts/battle/battle.gd"
## Both inherited scenes are reachable only from an isolated F6 session.
const HAZARD := preload("res://scripts/dev/combat_diversity_hazard.gd")
const PROTOTYPES := {
	"last_battery": "res://resources/encounters/qa_combat_diversity/last_battery.tres",
	"weavers_yard": "res://resources/encounters/qa_combat_diversity/weavers_yard.tres",
}
@export var pilot_id := "last_battery"
var diversity_hazard: Node2D
var _pilot_started := false
var _last_phase := -1

func _ready() -> void:
	var session := get_tree().root.get_node_or_null("QAHubSession")
	if not is_instance_valid(session) or not session.available or not RunState.has_chosen_protagonist():
		set_process(false)
		get_tree().change_scene_to_file.call_deferred("res://scenes/dev/qa_hub.tscn")
		return
	isolated_encounter_review = true
	isolated_review_action_label = "В QA HUB"
	isolated_review_finished.connect(session.return_to_hub)
	RunState.combat_formation_by_card["qa_diversity_" + pilot_id] = clampi(int(session.last_entry.get("variant", 0)), 0, 1)
	super._ready()
	deal_label.text = "АКТ I · QA-МАКЕТ" if pilot_id == "last_battery" else "АКТ II · QA-МАКЕТ"
	HUD.fit_battle_progress(deal_label)
	diversity_hazard = HAZARD.new()
	units_layer.add_child(diversity_hazard)
	diversity_hazard.configure(pilot_id, _get_combat_bounds(), units)

func _load_selected_encounter() -> EncounterData:
	return load(PROTOTYPES[pilot_id]) as EncounterData

func _get_combat_bounds() -> Rect2:
	return GALLOWS_VOLLEY_COMBAT_BOUNDS if pilot_id == "last_battery" else Rect2(110, 310, 1060, 132)

func _get_placement_regions() -> Array[Rect2]:
	return [PLAYER_PLACEMENT_BOUNDS.intersection(_get_combat_bounds())]

func _process(delta: float) -> void:
	super._process(delta)
	if not is_instance_valid(diversity_hazard):
		return
	if combat_live and not battle_finished:
		if not _pilot_started:
			_pilot_started = true
			diversity_hazard.start()
		diversity_hazard.advance(delta)
		var phase: int = diversity_hazard.phase if diversity_hazard.running else -1
		if phase != _last_phase and not battle_finished:
			_last_phase = phase
			match phase:
				HAZARD.WARN:
					_set_enemy_label("БАЛЛИСТА · ПРИЦЕЛ" if pilot_id == "last_battery" else "ЛОВЕЦ · БРОСОК СЕТИ")
				HAZARD.RECOVER:
					_set_enemy_label("БАЛЛИСТА · ЗАЛП" if pilot_id == "last_battery" else ("СЕТЬ · ПОПАДАНИЕ" if diversity_hazard.last_hits > 0 else "СЕТЬ · ПРОМАХ"))
				_:
					_set_enemy_label("НЕЖИТЬ" if pilot_id == "last_battery" else "НАЛЁТЧИКИ")

func _get_combat_start_wizard_line() -> String:
	return encounter.wizard_line

func _finish_battle(player_won: bool) -> void:
	if is_instance_valid(diversity_hazard):
		diversity_hazard.stop()
	super._finish_battle(player_won)
	result_subtitle.text = "QA-макет: механика проверяется отдельно, арт временный."

func _exit_tree() -> void:
	if is_instance_valid(diversity_hazard):
		diversity_hazard.stop()
