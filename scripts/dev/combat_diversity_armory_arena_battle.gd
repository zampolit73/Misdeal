extends "res://scripts/dev/combat_diversity_armory_contact_battle.gd"
## Only the exact scene-local background changes; both formations retain B.
@export var preview_texture: Texture2D
@export var preview_label := ""
# Explicit opt-in: only the separate selected B living QA route uses this.
@export var living_forge := false
const FORGE_PLATE := "res://assets/pixel/battle/arenas/qa_combat_diversity_armory/b.webp"
const FORGE_SHADER := preload("res://shaders/armory_forge_living.gdshader")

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
	if living_forge:
		if preview_texture.resource_path != FORGE_PLATE or preview_label != "B":
			_fail_art("living forge requires the exact owner-selected B plate")
			return
		# Reuse the backdrop's local clock, pause, static toggle and result freeze.
		# No production profile, shared shader, global RNG or gameplay change.
		var forge_material := ShaderMaterial.new()
		forge_material.shader = FORGE_SHADER
		battle_backdrop.living_material = forge_material
		battle_backdrop.set_living_enabled(true)
	if campaign_armory:
		deal_label.text = RunState.get_progress_text()
	elif campaign_trial:
		deal_label.text = RunState.get_progress_text() + " · QA"
	else:
		deal_label.text = "АКТ I · QA · ОРУЖЕЙНАЯ · ФОН " + preview_label + (" · ЖИВАЯ" if living_forge else "")
	if _campaign_context() and battle_finished:
		battle_backdrop.finish_living_arena(RunState.last_battle_won)
	HUD.fit_battle_progress(deal_label)

func _finish_battle(player_won: bool) -> void:
	super._finish_battle(player_won)
	if not _campaign_context():
		result_subtitle.text = "QA: фон " + preview_label + (" · живая кузница" if living_forge else "") + " · замах 110° · три оригинальные роли."
