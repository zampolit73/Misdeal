extends "res://scripts/dev/combat_diversity_armory_contact_battle.gd"
## Only the exact scene-local background changes; both formations retain B.
@export var preview_texture: Texture2D
@export var preview_label := ""

func _ready() -> void:
	super._ready()
	if not directional_ready:
		return
	if preview_texture == null or preview_texture.get_size() != Vector2(1280,720) or preview_label.is_empty():
		_fail_art("invalid new Armory arena plate")
		return
	battle_backdrop.texture = preview_texture
	# Never reuse the Iron Wall mask on the new artwork.
	battle_backdrop.living_profile_id = ""
	battle_backdrop._configure_living_arena()
	battle_backdrop.set_living_enabled(false)
	deal_label.text = "АКТ I · QA · ОРУЖЕЙНАЯ · ФОН " + preview_label
	HUD.fit_battle_progress(deal_label)

func _finish_battle(player_won: bool) -> void:
	super._finish_battle(player_won)
	result_subtitle.text = "QA: фон " + preview_label + " · замах 110° · три оригинальные роли."
