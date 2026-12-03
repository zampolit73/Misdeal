extends "res://scripts/dev/recruitment_incentive_audit.gd"
## Matched late Act I checkpoint fights, with the original relics and wounds
## preserved. Add eligible relics for free only to isolate combat value.
## This is not an acquisition-rate or campaign win-rate simulator.
const CLASS_RELICS := {
	"knight": ["vanguard_spurs", "executioner_blade"],
	"ranger": ["watchful_eye", "hunter_charm"],
	"mage": ["eclipse_shard", "ash_chalice"],
}
var extra_relics: Array = []

func _prepare(count: int, profile: String) -> bool:
	if not super._prepare(count, profile):
		return false
	for id in extra_relics:
		if id not in state.get_available_artifact_ids() or not state.add_artifact(id):
			push_error("Ineligible audit relic: " + id)
			return false
	details["after"] = _stat_snapshot()
	return true

func _report(row: Dictionary) -> void:
	row["added_relics"] = extra_relics.duplicate()
	row["checkpoint_party"] = source.party
	row["checkpoint_relics"] = source.build.artifact_ids
	print("RELIC_AUDIT " + JSON.stringify(row))

func _run() -> void:
	if not OS.get_user_data_dir().begins_with("/tmp/misdeal-combat-audit-"):
		push_error("Use isolated XDG_DATA_HOME under /tmp/misdeal-combat-audit-")
		quit(2)
		return
	state = root.get_node("RunState")
	presets = load("res://scripts/battle/planning/battle_plan_presets.gd")
	var args := OS.get_cmdline_user_args()
	protagonist = args[0] if not args.is_empty() else "knight"
	if protagonist not in ROLES:
		quit(2)
		return
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(FIXTURES))
	source = data[protagonist].late
	case_seed = 29100
	var pair: Array = CLASS_RELICS[protagonist]
	var group: String = "hermit_medallion" if source.party.size() == 1 else "oath_banner"
	var builds: Array = [[], [pair[0]], [pair[1]], pair, ["cursed_hourglass"],
		["iron_rosary"], [group], [pair[0], pair[1], group]]
	var complete := 0
	var total := 0
	for spec in [["ossuary_gate", 0, "hunt"], ["firing_square", 0, "assault"]]:
		formation_index = spec[1]
		for build in builds:
			extra_relics = build
			total += 1
			if await _battle(spec[0], source.party.size(), "late_checkpoint", spec[2]):
				complete += 1
	print("RELIC_AUDIT " + JSON.stringify({"kind":"summary", "protagonist":protagonist,
		"complete":complete, "total":total}))
	quit(0 if complete == total else 1)
