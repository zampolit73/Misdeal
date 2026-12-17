extends RefCounted

const GART := preload("res://scripts/event/act2_gart_bread.gd")
const LEDGER := "act2_grain_ledger"
const HEALER := "act2_river_healer"
const RECEIPT := "act2_false_receipt"
const MARKET := "act2_closing_market"
const PROOF := "grain_provenance_documented"
const WAGONS := "wagons_hired"
const LAYOUT := {
	LEDGER: [["check", "Сверить ведомость"], ["wagons", "Нанять подводы"], ["leave", "Уйти"]],
	HEALER: [["treat", "Получить лечение"], ["fund", "Помочь лазарету"], ["leave", "Уйти"]],
}
const TREATMENT := 22.0

static func price(state: Node, id: String, choice: String) -> int:
	match choice:
		"check":
			return 5 if GART.story_context(state).grain_source_lead == "three_yards_miller_witness" else 14
		"wagons":
			return 12
		"treat", "fund":
			return 10
	return 0

static func healing_preview(state: Node) -> Dictionary:
	var amounts := {}
	for role in state.party_roles:
		var missing: float = state.get_hero_max_hp(role) - state.get_hero_current_hp(role)
		amounts[role] = clampf(missing, 0.0, TREATMENT)
	return amounts

static func needs_treatment(state: Node) -> bool:
	for amount in healing_preview(state).values():
		if amount > 0.0:
			return true
	return false

static func available(state: Node, id: String, choice: String) -> bool:
	if state == null or state.has_active_card() or state.party_roles.is_empty() or state.has_event_outcome(id):
		return false
	if not LAYOUT.has(id):
		return false
	for option in LAYOUT[id]:
		if option[0] == choice:
			if id == HEALER and choice == "treat" and not needs_treatment(state):
				return false
			return state.gold >= price(state, id, choice)
	return false

static func resolve(state: Node, id: String, choice: String) -> Dictionary:
	if not available(state, id, choice):
		return {}
	var cost := price(state, id, choice)
	var outcome := choice
	var healed := {}
	match choice:
		"check":
			outcome = PROOF
		"wagons":
			outcome = WAGONS
		"treat":
			for role in state.party_roles:
				healed[role] = state.change_hero_hp(role, TREATMENT)
		"fund":
			outcome = "infirmary_supplied"
	state.gold -= cost
	state.set_event_outcome(id, outcome)
	return {"outcome": outcome, "cost": cost, "healed": healed}
