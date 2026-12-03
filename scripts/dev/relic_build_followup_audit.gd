extends "res://scripts/dev/recruitment_incentive_audit.gd"
## Paired counterfactual combat fixtures. Same old late checkpoint, absolute
## HP, formation, upgrades, plan and battle seed. Added relics are free only
## in this isolated test; no claim about availability on that actual route.
const STOPS := preload("res://scripts/core/run_camp_stops.gd")
const GROUPS := {
	"knight": {"encounters": ["ossuary_gate", "act2_sealed_granary"], "builds": {
		"baseline": [], "spurs": ["vanguard_spurs"], "execution": ["executioner_blade"],
		"vanguard": ["vanguard_spurs", "executioner_blade", "oath_banner"],
		"opening": ["cursed_hourglass", "iron_rosary"]}},
	"ranger": {"encounters": ["crypt_guard", "act2_gart_xiii"], "builds": {
		"baseline": [], "range": ["watchful_eye"], "elite": ["hunter_charm"],
		"hermit": ["hermit_medallion"], "hunter": ["watchful_eye", "hunter_charm", "hermit_medallion"]}},
	"mage": {"encounters": ["last_bell", "act2_three_stone_knocks"], "builds": {
		"baseline": [], "eclipse": ["eclipse_shard"], "chalice": ["ash_chalice"],
		"conflict": ["eclipse_shard", "ash_chalice"], "ashes": ["ash_chalice", "ash_grimoire"]}}
}
const HEALTHY_BUILDS := {"healthy_base": [], "clock_rosary": ["cursed_hourglass", "iron_rosary"], "bell_rosary": ["watch_bell", "iron_rosary"]}
const SOLO_MAGE_BUILDS := {"baseline": [], "eclipse": ["eclipse_shard"], "chalice": ["ash_chalice"], "ashes": ["ash_chalice", "ash_grimoire"], "focus": ["cracked_focus"], "focus_eclipse": ["cracked_focus", "eclipse_shard"]}
var build_id := ""
var added: Array = []
var healthy := false

func _prepare(count: int, profile: String) -> bool:
	if not super._prepare(count, profile):
		return false
	for id in added:
		if not state.get_available_artifact_ids().has(id) or not state.add_artifact(id):
			push_error("Ineligible audit relic: " + id)
			return false
	if healthy:
		state.hero_current_hp.clear()
		state.clamp_party_health()
	details["build_id"] = build_id
	details["added"] = added.duplicate()
	details["healthy"] = healthy
	details["after"] = _stat_snapshot()
	return true

func _report(row: Dictionary) -> void:
	row.merge(details, false)
	print("RELIC_AUDIT " + JSON.stringify(row))

func _economy() -> bool:
	var passed := true
	# Most favorable authored stock: key + ordinary + premium, eligible with
	# rescue scar. Compare actual apply() transactions, not just percentages.
	for oath in [0, 1, 2, 3, 4, 5]:
		var results := {}
		for mode in ["no_key", "buy_key", "found_key"]:
			state.reset_run()
			state.choose_protagonist("knight")
			state.oath_rank = oath
			state.cards_resolved = 8
			state.gold = 300
			state.camp_stop = {"slot":8, "stock":["relic/usurer_key", "relic/iron_rosary", "relic/scar_seal"], "sold":[]}
			state.rescue_scar_roles.assign(["knight"])
			var ok := true
			if mode == "buy_key":
				ok = STOPS.apply(state, "relic/usurer_key")
			elif mode == "found_key":
				ok = state.add_artifact("usurer_key")
			ok = STOPS.apply(state, "relic/iron_rosary") and ok
			ok = STOPS.apply(state, "relic/scar_seal") and ok
			results[mode] = {"spent":300-state.gold, "ok":ok}
			passed = passed and ok
		print("RELIC_ECONOMY " + JSON.stringify({"oath":oath, "results":results}))
	for oath in [0, 2, 5]:
		var results := {}
		for has_flask in [false, true]:
			state.reset_run()
			state.choose_protagonist("knight")
			state.oath_rank = oath
			state.cards_resolved = 12
			state.camp_stop = {"slot":12, "stock":[], "sold":[]}
			var maximum: float = state.get_hero_max_hp("knight")
			state.record_battle_health("knight", maximum * 0.30)
			if has_flask:
				passed = state.add_artifact("pilgrim_flask") and passed
			passed = STOPS.apply(state, "rest") and passed
			results["flask" if has_flask else "base"] = state.get_hero_current_hp("knight") / maximum
		print("RELIC_REST " + JSON.stringify({"oath":oath, "end_fraction":results}))
	return passed

func _run() -> void:
	if not OS.get_user_data_dir().begins_with("/tmp/misdeal-combat-audit-"):
		quit(2)
		return
	state = root.get_node("RunState")
	presets = load("res://scripts/battle/planning/battle_plan_presets.gd")
	catalog = load("res://resources/act2/southern_road_deck.json").data
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(FIXTURES))
	var args := OS.get_cmdline_user_args()
	var filter := args[0] if not args.is_empty() else "all"
	case_seed = int(args[1]) if args.size() > 1 else 29100
	if not data is Dictionary or (filter not in ["all", "mage_solo"] and not GROUPS.has(filter)):
		quit(2)
		return
	var total := 0
	var complete := 0
	for role in GROUPS:
		if filter != "all" and filter != role:
			continue
		protagonist = role
		source = data[role].late
		healthy = false
		for id in GROUPS[role].encounters:
			for build in GROUPS[role].builds:
				build_id = build
				added = GROUPS[role].builds[build]
				total += 1
				if await _battle(id, source.party.size(), "late_checkpoint", "assault"):
					complete += 1
		if role == "knight":
			healthy = true
			for build in HEALTHY_BUILDS:
				build_id = build
				added = HEALTHY_BUILDS[build]
				total += 1
				if await _battle("firing_square", source.party.size(), "late_checkpoint", "assault"):
					complete += 1
	if filter in ["all", "mage_solo"]:
		protagonist = "mage"
		source = data.mage.early
		healthy = false
		for id in ["crypt_guard", "bone_swarm"]:
			for build in SOLO_MAGE_BUILDS:
				build_id = build
				added = SOLO_MAGE_BUILDS[build]
				total += 1
				if await _battle(id, 1, "early_solo_checkpoint", "assault"):
					complete += 1
	var economy_passed := _economy()
	print("RELIC_AUDIT_SUMMARY " + JSON.stringify({"complete":complete, "total":total, "seed":case_seed, "economy_passed":economy_passed}))
	quit(0 if total > 0 and total == complete and economy_passed else 1)
