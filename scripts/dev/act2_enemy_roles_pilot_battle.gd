extends "res://scripts/dev/act2_arena_pilot_battle.gd"
## Candidate roster only. Do not replace an approved ordinary-deck encounter
## until the player reviews the full animation packs and native fights.

const SCOUT := "res://resources/units/road_scout.tres"
const MEDIC := "res://resources/units/road_field_medic.tres"

func _load_selected_encounter() -> EncounterData:
	var data := super._load_selected_encounter()
	match String(road_card.id):
		"act2_watchtower_whistle", "act2_signal_horn":
			var index := int(road_card.fight.target)
			data.enemy_unit_paths[index] = SCOUT
			data.enemy_names[index] = "Дозорный"
		"act2_three_stone_knocks":
			data.second_wave_unit_paths[1] = MEDIC
			data.second_wave_names[1] = "Полевой лекарь"
			data.second_wave_hint = "Лекарь лечит раненых рядом. Охота позволит сосредоточиться на нём."
			data.wave_two_status = "ВОЛНА II · Полевой лекарь лечит своих."
	return data

func _update_objective() -> void:
	super._update_objective()
	if not is_instance_valid(objective_panel) or not is_instance_valid(objective_actor):
		return
	if objective_actor.visual_role == "road_scout" and not objective_recovered and combat_elapsed < float(road_card.fight.time):
		objective_panel.text = "ДОЗОРНЫЙ · ПЕРЕХВАТ %.1f сек." % (float(road_card.fight.time) - combat_elapsed)
