extends "res://scripts/dev/combat_gameplay_audit.gd"
## Replays combat from actual Act I checkpoints; then calls the real recruitment
## operation before the same encounter. Counterfactual additions are free only
## to isolate size effects; this is NOT an event-price simulator.
const FIXTURES := "res://docs/qa/recruitment_incentive_2026-12-02/checkpoint_profiles.json"
const BUILD_ARRAYS := ["hero_upgrade_ids", "artifact_ids", "rescue_scar_roles"]
const BUILD_VALUES := ["party_hp_bonus", "party_damage_bonus", "last_deal_hp_penalty", "event_outcomes",
	"wizard_debt_active", "wizard_mark_danger_active", "starting_style", "oath_rank", "hero_fates"]
var source: Dictionary
var add_roles: Array = []
var details: Dictionary
var candidate_label := "baseline"
var include_boss := false

func _stat_snapshot() -> Dictionary:
	var heroes := {}
	for role in state.party_roles:
		var stats: Dictionary = state.get_effective_hero_stats(role)
		heroes[role] = {"current":state.get_hero_current_hp(role), "max":stats.hp,
			"damage":stats.damage, "interval":stats.attack_interval, "dps":stats.dps}
	return {"heroes":heroes, "enemy_hp":state.get_enemy_hp_multiplier(),
		"enemy_damage":state.get_enemy_damage_multiplier()}

func _prepare(count: int, _profile: String) -> bool:
	state.reset_run()
	if state.has_meta("battle_plan_drafts"):
		state.remove_meta("battle_plan_drafts")
	seed(case_seed)
	if not state.choose_protagonist(protagonist):
		return false
	for role in source.party.slice(1):
		if not state.recruit_companion(role, "Checkpoint party"):
			return false
	for key in BUILD_ARRAYS:
		var values: Array = state.get(key)
		values.assign(source.build[key])
	for key in BUILD_VALUES:
		var value: Variant = source.build[key]
		if key in ["party_hp_bonus", "party_damage_bonus", "last_deal_hp_penalty"]: value = float(value)
		if key == "oath_rank": value = int(value)
		state.set(key, value.duplicate(true) if value is Dictionary else value)
	state.cards_resolved = int(source.slot)
	state.gold = int(source.gold)
	state.hero_current_hp = source.hp.duplicate(true)
	state.clamp_party_health()
	details = {"candidate":candidate_label,"checkpoint":source.slot,
		"source_party":source.party,"recruits":add_roles.duplicate(),
		"before":_stat_snapshot(),"source_hp":source.hp,
		"source_upgrades":source.build.hero_upgrade_ids,"source_relics":source.build.artifact_ids}
	for role in add_roles:
		if not state.recruit_companion(role, "Counterfactual recruitment, no event cost"):
			return false
	details["after"] = _stat_snapshot()
	return state.get_party_size() == count

func _report(row: Dictionary) -> void:
	row.merge(details, false)
	print("RECRUIT_AUDIT " + JSON.stringify(row))

func _test_checkpoint(encounters: Array, profile: String) -> Vector2i:
	var total := 0
	var complete := 0
	var missing: Array = []
	for hero in ROLES:
		if source.build.hero_fates[hero] == "unknown":
			missing.append(hero)
	var orders: Array = [[]]
	for role in missing:
		orders.append([role])
	if missing.size() == 2:
		orders.append(missing.duplicate())
	for encounter in encounters:
		formation_index = int(encounter[1])
		for order in orders:
			add_roles = order
			total += 1
			if await _battle(encounter[0], source.party.size() + add_roles.size(), profile, "assault"):
				complete += 1
	return Vector2i(complete,total)

func _run() -> void:
	if not OS.get_user_data_dir().begins_with("/tmp/misdeal-combat-audit-"):
		push_error("Use isolated XDG_DATA_HOME under /tmp/misdeal-combat-audit-")
		quit(2)
		return
	state = root.get_node("RunState")
	presets = load("res://scripts/battle/planning/battle_plan_presets.gd")
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(FIXTURES))
	var args := OS.get_cmdline_user_args()
	protagonist = args[0] if args.size() > 0 else "knight"
	candidate_label = args[1] if args.size() > 1 else "baseline"
	include_boss = args.size() > 2 and args[2] == "boss"
	if not data is Dictionary or protagonist not in ROLES or not data.has(protagonist):
		push_error("Invalid checkpoint or protagonist")
		quit(2)
		return
	case_seed = 29100
	var results := Vector2i.ZERO
	if include_boss:
		source = data[protagonist].boss
		results += await _test_checkpoint([["bone_warden",0]], "boss_checkpoint")
	else:
		source = data[protagonist].early
		results += await _test_checkpoint([["bone_patrol",0],["last_bell",0]], "early_checkpoint")
		source = data[protagonist].late
		results += await _test_checkpoint([["ossuary_gate",0],["ossuary_gate",1],["firing_square",0]], "late_checkpoint")
	print("RECRUIT_AUDIT " + JSON.stringify({"kind":"summary","candidate":candidate_label,
			"protagonist":protagonist,"complete":results.x,"total":results.y}))
	quit(0 if results.x == results.y and results.y > 0 else 1)
