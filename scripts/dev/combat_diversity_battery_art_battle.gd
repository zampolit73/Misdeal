extends "res://scripts/dev/combat_diversity_pilot_battle.gd"
## Review-only artwork. Keep the same encounter, planner and ballista controller.
@export var preview_texture: Texture2D
@export var preview_label := ""
@export var preview_selected := false

func _ready() -> void:
	super._ready()
	if not is_instance_valid(diversity_hazard) or preview_texture == null:
		return
	battle_backdrop.texture = preview_texture
	# Never reuse authored masks or a source-plate shader from the temporary arena.
	battle_backdrop.living_profile_id = ""
	battle_backdrop._configure_living_arena()
	battle_backdrop.set_living_enabled(false)
	deal_label.text = "АКТ I · QA · АРЕНА " + preview_label
	HUD.fit_battle_progress(deal_label)

func _finish_battle(player_won: bool) -> void:
	super._finish_battle(player_won)
	if not registered_battery:
		result_subtitle.text = "QA: арена " + preview_label + (" · оформление выбрано." if preview_selected else " · вариант для сравнения.")
