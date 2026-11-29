extends RefCounted
## Read-only bridge from the completed Act I checkpoint. No game/save mutations,
## restore, rewards, new act counters or implicit decisions about carryover policy.
const SAVE := preload("res://scripts/core/run_save_service.gd")
const SLOT := "user://current_run.json"
const VERSION := 1
const BOSS := "bone_warden"
const WELL := "whispering_well"
const ROLE_NAMES := {"knight": "Рыцарь", "ranger": "Следопыт", "mage": "Маг"}

static func from_state(state: Node) -> Dictionary:
	var service := SAVE.new()
	return from_checkpoint(state, service.snapshot(state), service)

static func read_completed_slot(state: Node, filename: String = SLOT) -> Dictionary:
	# A private reader: never alter SAVE.shared/path/loading or write any profile.
	var reader := SAVE.new()
	if not FileAccess.file_exists(filename):
		return {"handoff": {}, "error": "Сохранение первого акта не найдено."}
	var checkpoint: Dictionary = reader.read_slot(state, filename)
	if checkpoint.is_empty():
		return {"handoff": {}, "error": reader.error_message}
	var handoff := from_checkpoint(state, checkpoint, reader)
	var error := "" if not handoff.is_empty() else "Для перехода нужна завершённая победа над Стражем XIII (12 + XIII)."
	return {"handoff": handoff, "error": error}

static func from_checkpoint(state: Node, checkpoint: Dictionary, reader: RefCounted = null) -> Dictionary:
	if reader == null:
		reader = SAVE.new()
	# read_slot already migrates legacy schemas. Direct snapshots are current.
	if checkpoint.get("version") != SAVE.SCHEMA or not reader.validate(checkpoint, state):
		return {}
	var values: Dictionary = checkpoint.state
	var history: Array = values.resolved_card_ids
	if checkpoint.scene != SAVE.TABLE or not checkpoint.finished or not values.boss_defeated or values.run_failed or not values.last_battle_won:
		return {}
	if values.cards_resolved != state.ACT_CARD_TARGET or not values.active_card_id.is_empty():
		return {}
	if history.size() != state.ACT_CARD_TARGET + 1 or history.back() != BOSS or history.count(BOSS) != 1:
		return {}
	var roles: Array = values.party_roles
	if roles.is_empty() or values.hero_fates.get(values.protagonist_role) != state.FATE_PROTAGONIST:
		return {}
	var seen := {}
	for role in roles:
		if seen.has(role) or (role != values.protagonist_role and values.hero_fates.get(role) != state.FATE_JOINED):
			return {}
		seen[role] = true
	for role in state.HERO_ROLES:
		if values.hero_fates.get(role) == state.FATE_JOINED and not roles.has(role):
			return {}
	# Preserve the entire authoritative checkpoint; future Act II initialization
	# is a separate policy/transaction once the Southern Road deck is ready.
	var original := checkpoint.duplicate(true)
	return {
		"version": VERSION, "from_act": 1, "to_act": 2,
		"checkpoint": original,
		"presentation": _presentation(original.state, state),
	}

static func _presentation(values: Dictionary, state: Node) -> Dictionary:
	var names: PackedStringArray = []
	var health: PackedStringArray = []
	for role in values.party_roles:
		names.append(ROLE_NAMES[role])
		# Schema 1 migration cannot reconstruct historical wounds. Unknown stays
		# unknown, rather than calculating HP from the current (different) RunState.
		var hp := "—"
		if values.hero_current_hp.has(role):
			hp = String.num(float(values.hero_current_hp[role]), 1)
		health.append("%s %s HP" % [ROLE_NAMES[role], hp])
	var jack: bool = values.party_roles.has("ranger") and values.event_outcomes.get("jack") == "recruited"
	var summary := "%s  ·  Золото: %d  ·  Реликвии: %d" % [", ".join(names), values.gold, values.artifact_ids.size()]
	if jack:
		summary += "  ·  Джек"
	return {
		"name": "Реальная победа · только чтение",
		"roles": values.party_roles.duplicate(),
		"well": _well(values, state),
		"jack": jack,
		"summary": summary,
		"health": "  ·  ".join(health),
	}

static func _well(values: Dictionary, state: Node) -> String:
	# The legacy Well scene resolves its card and records Mage's fate but does
	# not save batch_03_action. These are the actual stable persisted facts;
	# don't invent payment or infer anything from localized hero_fate_notes.
	if not values.whispering_well_resolved or not values.resolved_card_ids.has(WELL):
		return ""
	if values.protagonist_role == "mage":
		return ""
	var fate: String = values.hero_fates.get("mage", state.FATE_UNKNOWN)
	var outcome: String = str(values.event_outcomes.get(WELL, ""))
	if fate == state.FATE_JOINED and values.party_roles.has("mage"):
		if outcome in ["rescue_blood", "rescue_gold"]:
			return outcome
		if outcome.is_empty():
			return "rescue"
	elif fate == state.FATE_LOST and not values.party_roles.has("mage"):
		if outcome in ["", "leave_lost"]:
			return "leave_lost"
	return ""
