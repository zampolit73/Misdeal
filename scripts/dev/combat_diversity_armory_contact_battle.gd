extends "res://scripts/dev/combat_diversity_armory_original_battle.gd"
const DIRECTIONAL := preload("res://scripts/dev/armorer_contact_candidate.gd")
var directional_ready := false

func _ready() -> void:
	super._ready()
	if not original_art_ready:
		return
	for actor: BattleUnit in units:
		if actor.team==1 and actor.visual_role=="bone_bailiff":
			if not DIRECTIONAL.install(actor.sprite_frames):
				_fail_art("directional armorer atlas rejected")
				return
			actor.diagnostic_attack.connect(_select_armorer_pose)
			directional_ready = true
			if not campaign_armory:
				deal_label.text = "АКТ I · QA · ОРУЖЕЙНАЯ B · УДАР МОЛОТОМ"
				HUD.fit_battle_progress(deal_label)
			return
	_fail_art("directional armorer not mounted")

func _select_armorer_pose(attacker: BattleUnit,victim: BattleUnit) -> void:
	attacker.select_qa_attack_variant(DIRECTIONAL.choose(attacker.global_position,victim.global_position))
