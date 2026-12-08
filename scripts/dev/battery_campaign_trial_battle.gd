extends "res://scripts/dev/combat_diversity_battery_original_battle.gd"
## Preserve the original card identity / reward flow. Only the actual battle
## instance is swapped in the explicitly authorized natural trial.
const PRESSURE_HAZARD := preload("res://scripts/dev/combat_diversity_battery_pressure_hazard.gd")
var trial_factor := 0

func _ready() -> void:
	trial_factor = SceneTransition.qa_battery_trial_factor()
	super._ready()
	if not original_art_ready:
		get_tree().quit(1)
		return
	deal_label.text = "АКТ I · QA · БАТАРЕЯ ×%.2f" % (trial_factor/100.0)
	HUD.fit_battle_progress(deal_label)

func _create_diversity_hazard() -> Node2D:
	if trial_factor == 170:
		return super._create_diversity_hazard()
	var controller := PRESSURE_HAZARD.new()
	controller.variant = mechanic_variant
	controller.damage_percent = trial_factor
	return controller

func _finish_battle(player_won: bool) -> void:
	super._finish_battle(player_won)
	result_subtitle.text = "QA: Последняя батарея ×%.2f · проба кампании." % (trial_factor/100.0)
