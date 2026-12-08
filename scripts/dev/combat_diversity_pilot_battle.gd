extends "res://scripts/battle/battle.gd"
## Both inherited scenes are reachable only from an isolated F6 session.
const STAGED := preload("res://scripts/dev/combat_diversity_weaver_tactics.gd")
const HAZARD := preload("res://scripts/dev/combat_diversity_hazard.gd")
const PROTOTYPES := {
	"last_battery": "res://resources/encounters/qa_combat_diversity/last_battery.tres",
	"weavers_yard": "res://resources/encounters/qa_combat_diversity/weavers_yard.tres",
}
@export var pilot_id := "last_battery"
@export var battery_campaign_trial := false
@export var registered_battery := false
@export var linked_net := false
@export var staged_net := false
var diversity_hazard: Node2D
var protected_deployment := false
var _pilot_started := false
var _last_phase := -1

func _ready() -> void:
	if registered_battery:
		if battery_campaign_trial or pilot_id != "last_battery" or not SceneTransition.last_battery_active():
			push_error("BATTERY_REGISTERED_FAIL: invalid canonical route")
			set_process(false)
			get_tree().change_scene_to_file.call_deferred("res://scenes/main/main.tscn")
			return
	elif battery_campaign_trial:
		if pilot_id != "last_battery" or SceneTransition.qa_battery_trial_factor() == 0 or not RunState.has_chosen_protagonist():
			push_error("BATTERY_CAMPAIGN_TRIAL_FAIL: unauthorized route")
			set_process(false)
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
		var selection := clampi(int(session.last_entry.get("variant", 0)), 0, 3 if pilot_id == "weavers_yard" else 1)
		protected_deployment = selection >= 2
		RunState.combat_formation_by_card["qa_diversity_" + pilot_id] = selection % 2
	super._ready()
	deal_label.text = "АКТ I · QA-МАКЕТ" if pilot_id == "last_battery" else "АКТ II · QA-МАКЕТ"
	HUD.fit_battle_progress(deal_label)
	diversity_hazard = _create_diversity_hazard()
	units_layer.add_child(diversity_hazard)
	diversity_hazard.configure(pilot_id, _get_combat_bounds(), units, linked_net)
	if battle_finished:
		diversity_hazard.stop()

func _create_diversity_hazard() -> Node2D:
	return STAGED.new() if staged_net else HAZARD.new()

func _registered_encounter_id() -> String:
	return RunState.active_card_id if battery_campaign_trial else super._registered_encounter_id()

func _load_selected_encounter() -> EncounterData:
	if registered_battery:
		return super._load_selected_encounter().duplicate() as EncounterData
	var data := load(PROTOTYPES[pilot_id]) as EncounterData
	if battery_campaign_trial:
		data = data.duplicate() as EncounterData
		var original := load(RunState.selected_encounter_path) as EncounterData
		if original.get_formation_count() == 1:
			data.alternate_enemy_positions = PackedVector2Array()
	elif pilot_id == "weavers_yard" and (linked_net or protected_deployment):
		data = data.duplicate() as EncounterData
	if protected_deployment:
		# Same three live humans and exact UnitData. Spearman screens the
		# trapper and cleaver, who now have space/time to execute the combo.
		data.enemy_positions = PackedVector2Array([Vector2(955,242),Vector2(1070,350),Vector2(785,220)])
		data.alternate_enemy_positions = PackedVector2Array([Vector2(950,350),Vector2(1070,180),Vector2(795,320)])
		data.formation_hint = "Копейщик впереди, ловец и рубака разнесены в тылу."
		data.alternate_formation_hint = "Копейщик прикрывает нижнюю линию, рубака выходит сверху."
	if linked_net and pilot_id == "weavers_yard":
		data.title = "ТКАЦКИЙ ДВОР · СВЯЗКА"
		data.planning_hint = "СЕТЬ И РУБАКА · РАЗДЕЛИТЕ ОТРЯД."
		data.planning_hint_detail = "Рубака бросается к ближайшему пойманному герою. Он атакует только в обычной досягаемости. Устраните ловца или рубаку, разделите линии."
	if staged_net and pilot_id == "weavers_yard":
		data.title = "ТКАЦКИЙ ДВОР · C"
		data.planning_hint = "РАЗДЕЛИТЕ ОТРЯД · ОБОЙДИТЕ ЗОНУ СЕТИ."
		data.planning_hint_detail = "Ловец отмечает круг, рубака заранее подходит к нему. После попадания рубака атакует пойманного героя только обычным ударом. Устраните одного из противников или выйдите из круга."
	return data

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
	if not registered_battery:
		result_subtitle.text = "QA-макет: механика проверяется отдельно, арт временный."

func _exit_tree() -> void:
	if is_instance_valid(diversity_hazard):
		diversity_hazard.stop()
