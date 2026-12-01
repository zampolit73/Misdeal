extends RefCounted
## Prepare an isolated continuation from the authoritative Act I victory.
## No mutation, file writes, new run UID, heal, grant or default hero.
const HANDOFF := preload("res://scripts/core/act2_gateway_handoff.gd")
const SAVE := preload("res://scripts/core/run_save_service.gd")
# Act I's dealer/encounter-local machinery is archived with the source
# checkpoint. Act II owns its own history, offers, boss and numeric road debt.
const ACT_LOCAL := [
	"cards_resolved", "boss_defeated", "run_failed", "run_end_reason",
	"last_battle_won", "selected_encounter_path", "combat_formation_by_card",
	"active_card_id", "active_rejected_card_id", "remaining_card_ids",
	"current_offer_ids", "resolved_card_ids", "rejected_card_ids", "fate_choice_history",
	"fate_spread_last_milestone_shown", "camp_stop", "pending_wager_artifact_id",
	"current_major_upgrade_offer_ids", "current_bonus_upgrade_offer_ids",
	"claimed_upgrade_tiers", "forced_combat_slots",
	"wizard_meddling_slots", "wizard_meddling_consumed_slots", "wizard_meddling_pending",
	"wizard_meddling_offer_index", "wizard_meddling_original_id", "wizard_meddling_replacement_id",
	"wizard_wager_slots", "wizard_wager_consumed_slots", "wizard_wager_pending",
	"held_card_id", "held_card_return_at", "wizard_mark_slots", "wizard_mark_consumed_slots",
	"wizard_mark_card_id", "wizard_mark_danger_active", "last_deal_pending",
	"last_deal_offer_artifact_id",
]

static func prepare(state: Node, checkpoint: Dictionary) -> Dictionary:
	var handoff := HANDOFF.from_checkpoint(state, checkpoint)
	if handoff.is_empty():
		return _error("Для перехода нужна подтверждённая победа над Стражем XIII.")
	var values: Dictionary = handoff.checkpoint.state.duplicate(true)
	if handoff.checkpoint.memory_run.is_empty() or values.last_deal_pending:
		return _error("В победном сохранении нет завершённого состояния забега.")
	# Do not reconstruct missing schema-1 HP as full health or clamp a corrupt
	# value silently. The same effective stats must yield the exact saved HP.
	var candidate: Node = state.get_script().new()
	SAVE.new().restore_values(candidate, values)
	for role in values.party_roles:
		var hp: Variant = values.hero_current_hp.get(role)
		var maximum: float = candidate.get_hero_max_hp(role)
		if not hp is float or not is_finite(hp) or hp <= 0.0 or not is_finite(maximum) or hp > maximum:
			candidate.free()
			return _error("Не удалось подтвердить сохранённое здоровье отряда. Нельзя восстанавливать его автоматически.")
	candidate.free()
	# Fresh default values only for act-local fields, not reset_run (which
	# creates a new run UID and destroys the player's character and resources).
	var defaults: Node = state.get_script().new()
	for key in ACT_LOCAL:
		var value: Variant = defaults.get(key)
		values[key] = value.duplicate(true) if value is Array or value is Dictionary else value
	defaults.free()
	return {"error": "", "handoff": handoff, "values": values}

static func _error(message: String) -> Dictionary:
	return {"error": message, "handoff": {}, "values": {}}
