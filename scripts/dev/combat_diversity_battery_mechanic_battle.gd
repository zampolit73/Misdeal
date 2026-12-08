extends "res://scripts/dev/combat_diversity_battery_art_battle.gd"
## All three mechanical controls mount the exact owner-selected art B scene.
const BATTERY_MECHANICS := preload("res://scripts/dev/combat_diversity_battery_mechanics.gd")
@export_enum("a","b","c") var mechanic_variant := "a"

func _create_diversity_hazard() -> Node2D:
	var controller := BATTERY_MECHANICS.new()
	controller.variant = mechanic_variant
	return controller

func _ready() -> void:
	super._ready()
	if not is_instance_valid(diversity_hazard):
		return
	deal_label.text = "АКТ I · QA · МЕХАНИКА " + mechanic_variant.to_upper()
	HUD.fit_battle_progress(deal_label)
	for actor: BattleUnit in units:
		if actor.team == 1:
			actor.show_enemy_name = true
			actor.name_label.visible = true

func _load_selected_encounter() -> EncounterData:
	var data := super._load_selected_encounter().duplicate() as EncounterData
	if registered_battery:
		return data
	data.title += " · " + mechanic_variant.to_upper()
	if mechanic_variant == "a":
		data.planning_hint = "ОБЫЧНЫЕ АТАКИ · КОНТРОЛЬНАЯ ГРУППА."
		data.planning_hint_detail = "Те же противники и характеристики; баллиста отключена."
	elif mechanic_variant == "c":
		data.planning_hint_detail = "Расчёт прекращает обычные атаки на время прицела и залпа. Разделите линии или устраните расчёт. После выстрела он возвращается к обычным атакам."
	return data

func _finish_battle(player_won: bool) -> void:
	super._finish_battle(player_won)
	if not registered_battery:
		result_subtitle.text = "QA: механика "+mechanic_variant.to_upper()+" · выбранная арена B. Не входит в кампанию."
