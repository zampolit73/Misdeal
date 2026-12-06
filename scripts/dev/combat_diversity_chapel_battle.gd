extends "res://scripts/battle/battle.gd"
## Isolated Chapel A/B; same roster, floor, plans and stats.
const TACTICS := preload("res://scripts/dev/combat_diversity_chapel_light.gd")
const DEFINITION := preload("res://resources/encounters/qa_combat_diversity/shattered_chapel.tres")
@export var light_enabled := true
@export_range(0.0,10.0,0.05) var native_rest_seconds := TACTICS.REST_SECONDS
var chapel_light: Node2D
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
	RunState.combat_formation_by_card["qa_diversity_shattered_chapel"] = clampi(int(session.last_entry.get("variant", 0)), 0, 1)
	super._ready()
	deal_label.text = "АКТ I · QA-МАКЕТ"
	HUD.fit_battle_progress(deal_label)
	chapel_light = TACTICS.new()
	units_layer.add_child(chapel_light)
	chapel_light.rest_seconds = native_rest_seconds
	chapel_light.configure(_get_combat_bounds(),units,light_enabled,enemy_formation_variant)
	for actor: BattleUnit in units:
		if actor.team == 1:
			actor.show_enemy_name = true
			actor.name_label.visible = true

func _load_selected_encounter() -> EncounterData:
	var data := DEFINITION.duplicate() as EncounterData
	if not light_enabled:
		data.title += " · A"
		data.planning_hint = "ОБЫЧНЫЕ АТАКИ · КОНТРОЛЬНАЯ ГРУППА."
		data.planning_hint_detail = "Те же противники, позиции и характеристики; без опасных полос света."
		data.formation_hint = "Служитель в тылу; караульные прикрывают."
		data.alternate_formation_hint = "Караульные поменялись местами."
	elif native_rest_seconds > TACTICS.REST_SECONDS:
		data.title += " · C"
		data.planning_hint_detail += " После серии служитель возвращается к обычным атакам не менее чем на %.1f сек." % native_rest_seconds
	return data

func _get_placement_regions() -> Array[Rect2]:
	return [PLAYER_PLACEMENT_BOUNDS.intersection(_get_combat_bounds())]

func _get_combat_start_wizard_line() -> String:
	return encounter.wizard_line

func _process(delta: float) -> void:
	super._process(delta)
	if not is_instance_valid(chapel_light):
		return
	if combat_live and not battle_finished:
		if not _pilot_started:
			_pilot_started = true
			chapel_light.start()
		chapel_light.advance(delta)
		var phase: int = chapel_light.phase if chapel_light.running else -1
		if phase != _last_phase:
			_last_phase = phase
			match phase:
				TACTICS.WARN: _set_enemy_label("СВЕТ · "+("ВЕРХ" if chapel_light.active_lane == 0 else "НИЗ")+" · ПРЕДУПРЕЖДЕНИЕ")
				TACTICS.ACTIVE: _set_enemy_label("СВЕТ · "+("ВЕРХ" if chapel_light.active_lane == 0 else "НИЗ")+" · ИМПУЛЬСЫ")
				TACTICS.RECOVER: _set_enemy_label("ЧАСОВНЯ · ПЕРЕДЫШКА")
				_: _set_enemy_label("ЧАСОВНЯ")

func _finish_battle(player_won: bool) -> void:
	if is_instance_valid(chapel_light):
		chapel_light.stop()
	super._finish_battle(player_won)
	result_subtitle.text = "QA-макет часовни: механика отдельно, фон и спрайты временные."

func _exit_tree() -> void:
	if is_instance_valid(chapel_light):
		chapel_light.stop()
