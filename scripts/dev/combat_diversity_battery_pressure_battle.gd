extends "res://scripts/dev/combat_diversity_battery_original_battle.gd"
## Actual isolated F6 comparison only; no campaign encounter registration.
const PRESSURE_HAZARD := preload("res://scripts/dev/combat_diversity_battery_pressure_hazard.gd")
@export_enum("1.35:135","1.15:115") var bolt_damage_percent := 135

func _create_diversity_hazard() -> Node2D:
	var controller := PRESSURE_HAZARD.new()
	controller.variant = mechanic_variant
	controller.damage_percent = bolt_damage_percent
	return controller

func _ready() -> void:
	super._ready()
	if not is_instance_valid(diversity_hazard) or not original_art_ready:
		return
	if bolt_damage_percent not in [135,115]:
		_fail_art("invalid isolated bolt damage variant")
		return
	deal_label.text = RunState.get_progress_text() if registered_battery else "АКТ I · QA · БАЛЛИСТА ×"+_factor_label()
	HUD.fit_battle_progress(deal_label)

func _factor_label() -> String:
	return ("%.2f" % (float(bolt_damage_percent)/100.0)).replace(".",",")

func _finish_battle(player_won: bool) -> void:
	super._finish_battle(player_won)
	if not registered_battery:
		result_subtitle.text = "QA: залп ×"+_factor_label()+" · обычные атаки без изменений."
