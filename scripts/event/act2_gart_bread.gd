extends RefCounted
## First Southern Road event. Only an isolated Act II review uses this pilot.
## Outcome is a stable ID in the existing event_outcomes store. No castle fact,
## new save schema, archive unlock, auto-resolution, or change to Act I.
const ID := "act2_bread_with_crown"
const TAKE := "take_ration"
const FAMILY := "pay_for_family"
const FAMILY_GOLD := 15
const RATION_HP := 18.0
const CHOICES := [TAKE, FAMILY]

static func available(state: Node, choice: String) -> bool:
	if state == null or state.has_active_card() or state.party_roles.is_empty() or state.has_event_outcome(ID):
		return false
	if not CHOICES.has(choice):
		return false
	return choice != FAMILY or state.gold >= FAMILY_GOLD

static func healing_preview(state: Node) -> Dictionary:
	var healed := {}
	for role in state.party_roles:
		var missing: float = maxf(0.0, state.get_hero_max_hp(role) - state.get_hero_current_hp(role))
		healed[role] = minf(missing, RATION_HP)
	return healed

static func resolve(state: Node, choice: String) -> Dictionary:
	if not available(state, choice):
		return {}
	var result := {"outcome": choice, "gold_delta": 0, "healed": {}}
	match choice:
		TAKE:
			for role in state.party_roles:
				result.healed[role] = state.change_hero_hp(role, RATION_HP)
		FAMILY:
			state.gold -= FAMILY_GOLD
			result.gold_delta = -FAMILY_GOLD
	state.set_event_outcome(ID, choice)
	return result

## A later river card can inspect this branch without guessing from gold/HP.
## The lead is a witness, not documentary proof of the grain's provenance.
static func story_context(state: Node) -> Dictionary:
	var outcome: String = state.get_event_outcome(ID)
	return {
		"outcome": outcome,
		"family_helped": outcome == FAMILY,
		"grain_source_lead": "three_yards_miller_witness" if outcome == FAMILY else "",
	}
