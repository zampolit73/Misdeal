extends "res://scripts/dev/combat_diversity_kennels_battle.gd"
## Isolated visual candidates; the fixed-path lunges stay exactly as in 1.6 B.
@export var preview_texture: Texture2D
@export var preview_label := ""

func _ready() -> void:
	super._ready()
	if not is_instance_valid(kennels_tactics) or preview_texture == null:
		return
	battle_backdrop.texture = preview_texture
	# Do not apply a crypt-specific living mask to a different painting.
	battle_backdrop.living_profile_id = ""
	battle_backdrop._configure_living_arena()
	battle_backdrop.set_living_enabled(false)
	if not _campaign_context():
		deal_label.text = "АКТ I · QA · ФОН " + preview_label
	HUD.fit_battle_progress(deal_label)

func _finish_battle(player_won: bool) -> void:
	super._finish_battle(player_won)
	if not _campaign_context():
		result_subtitle.text = "QA: фон " + preview_label + " · псы и псарь пока временные."
