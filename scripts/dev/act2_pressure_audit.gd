extends "res://scripts/dev/recruitment_incentive_audit.gd"
## Matched actual victorious Act I builds and HP from Act II route 713.
## Alternative encounters at the same tier are isolated, not a second campaign.
const PRESSURE_FIXTURES := "res://docs/qa/act2_pressure_2026-12-02/inherited_profiles.json"
const PRESSURE_CASES := [["act2_white_dust",0,"mid_hp"],["act2_sealed_granary",0,"late_hp"],
	["act2_guard_change",0,"late_hp"],["act2_guard_change",1,"late_hp"]]
var profile_id := ""
var pressure_candidate := ""

func _report(row: Dictionary) -> void:
	row["candidate"] = pressure_candidate
	row["profile_id"] = profile_id
	row["stats"] = details.get("after", {})
	print("PRESSURE " + JSON.stringify(row))

func _run() -> void:
	if not OS.get_user_data_dir().begins_with("/tmp/misdeal-combat-audit-"):
		push_error("Use isolated XDG_DATA_HOME under /tmp/misdeal-combat-audit-")
		quit(2)
		return
	state = root.get_node("RunState")
	presets = load("res://scripts/battle/planning/battle_plan_presets.gd")
	catalog = load("res://resources/act2/southern_road_deck.json").data
	var args := OS.get_cmdline_user_args()
	profile_id = args[0] if args.size() > 0 else "solo"
	pressure_candidate = args[1] if args.size() > 1 else "baseline"
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(PRESSURE_FIXTURES))
	if not data is Dictionary or not data.has(profile_id):
		quit(2)
		return
	protagonist = "ranger"
	case_seed = 29100
	var profile: Dictionary = data[profile_id]
	var complete := 0
	var total := 0
	for spec in PRESSURE_CASES:
		source = profile.act1_victory.duplicate(true)
		source.hp = profile[spec[2]].duplicate(true)
		formation_index = int(spec[1])
		var plans := ["assault", "hunt"]
		if args.size() > 2 and args[2] == "focus":
			plans = ["mixed_direct", "front_then_hunt"] if spec[0] != "act2_white_dust" else []
		for plan in plans:
			total += 1
			if await _battle(spec[0], source.party.size(), spec[2], plan):
				complete += 1
	print("PRESSURE " + JSON.stringify({"kind":"summary","profile_id":profile_id,"candidate":pressure_candidate,"complete":complete,"total":total}))
	quit(0 if complete == total and total > 0 else 1)
