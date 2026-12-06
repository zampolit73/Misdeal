extends "res://scripts/dev/combat_diversity_orchard_battle.gd"
## Isolated visual candidates; use the exact same coordinated mechanics.
@export var preview_texture: Texture2D
@export var preview_label := ""

func _ready() -> void:
	super._ready()
	if not is_instance_valid(orchard_tactics) or preview_texture == null:
		return
	battle_backdrop.texture = preview_texture
	# The existing field's living mask must never sample its old source plate.
	battle_backdrop.living_profile_id = ""
	battle_backdrop._configure_living_arena()
	battle_backdrop.set_living_enabled(false)
	deal_label.text = "АКТ II · QA · ФОН " + preview_label + (" · ВЫБРАНО" if preview_label == "B" else "")
	HUD.fit_battle_progress(deal_label)

func _finish_battle(player_won: bool) -> void:
	super._finish_battle(player_won)
	result_subtitle.text = "QA: фон " + preview_label + (" · выбранное оформление." if preview_label == "B" else " · альтернативное оформление.")
