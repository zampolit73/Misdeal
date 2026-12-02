extends SceneTree
## Matched isolated Battle scene fixtures, no injected damage, no campaign reward.
## Usage: XDG_DATA_HOME=$(mktemp -d /tmp/misdeal-combat-audit-XXXXXX) godot --headless --path . --fixed-fps 60 --script res://scripts/dev/combat_gameplay_audit.gd -- [act1|act2|all] [seed] [encounter_id] [comma-separated plans] [formation]
const BATTLE := "res://scenes/battle/battle.tscn"
const CASES := [
	["last_bell", "bare", "hunt"],
	["ossuary_gate", "equipped", "hunt"],
	["firing_square", "equipped", "staged"],
	["bone_warden", "equipped", "staged"],
	["act2_pine_marks", "equipped", "hunt"],
	["act2_three_stone_knocks", "equipped", "hunt"],
	["act2_sealed_granary", "equipped", "hunt"],
	["act2_guard_change", "equipped", "hunt"],
	["act2_false_pass", "equipped", "staged"],
	["act2_gart_xiii", "equipped", "staged"],
]
const ROLES := ["knight", "ranger", "mage"]
const UPGRADES := {"knight":"knight_iron_oath", "ranger":"ranger_longshot", "mage":"mage_wildfire"}
const ARTIFACT := "dead_mans_shield"
var state: Node
var presets: Script
var catalog: Array
var case_seed := 29100
var formation_index := 0

func _initialize() -> void:
	call_deferred("_run")

func _frame() -> void:
	await process_frame
	if DisplayServer.get_name() == "headless":
		RenderingServer.frame_post_draw.emit()

func _report(row: Dictionary) -> void:
	print("COMBAT_AUDIT " + JSON.stringify(row))

func _prepare(count: int, profile: String) -> bool:
	state.reset_run()
	if state.has_meta("battle_plan_drafts"):
		state.remove_meta("battle_plan_drafts")
	seed(case_seed)
	if not state.choose_protagonist("knight"):
		return false
	for i in range(1, count):
		if not state.recruit_companion(ROLES[i], "Isolated combat audit"):
			return false
	if profile == "equipped":
		for role in state.party_roles:
			if not state.add_hero_upgrade(UPGRADES[role]):
				return false
		if not state.add_artifact(ARTIFACT):
			return false
	# Controlled healthy start, not a heal or full progression claim.
	state.hero_current_hp.clear()
	state.clamp_party_health()
	return true

func _heroes(b: Control) -> Array:
	var data: Array = []
	for actor in b.units:
		if actor.team == 0 and actor.visual_role != "jack":
			data.append({"role": actor.visual_role, "hp": maxf(0.0, actor.hp), "max_hp": actor.max_hp, "alive": actor.alive})
	return data

func _roster(b: Control) -> Array:
	var data: Array = []
	for actor in b.units:
		if actor.team == 1:
			data.append(actor.visual_role)
	return data

func _battle(id: String, count: int, profile: String, plan: String) -> bool:
	var row := {"id":id,"party":count,"profile":profile,"plan":plan,"seed":case_seed,"formation":0}
	if not _prepare(count, profile):
		_report(row.merged({"error":"fixture setup"}))
		return false
	var b := (load(BATTLE) as PackedScene).instantiate() as Control
	b.isolated_encounter_review = true
	if id.begins_with("act2_"):
		var card: Dictionary = {}
		if id == "act2_gart_xiii":
			card = load("res://scripts/core/act2_southern_road_run.gd").BOSS
		else:
			for candidate in catalog:
				if candidate.id == id:
					card = candidate
					break
		if card.is_empty() or card.fight.get("native", false):
			_report(row.merged({"error":"unsupported fixture card"}))
			b.free()
			return false
		state.select_encounter("")
		b.set_script(load("res://scripts/dev/act2_deck_battle.gd"))
		b.road_card = card
		b.road_facts = {}
		b.isolated_encounter_review = true
	else:
		state.select_encounter("res://resources/encounters/%s.tres" % id)
	state.combat_formation_by_card[id] = formation_index
	root.add_child(b)
	var started := false
	var wave_two := false
	var phase_two := false
	var enraged := false
	var wave_break_started := false
	var prep_frames := 0
	for frame in range(60 * 150):
		await _frame()
		if not started:
			prep_frames += 1
			if b.warden_intro == null and b.combat_plan_controller != null:
				var controller: Node = b.combat_plan_controller
				presets.apply(controller.plans, "hunt" if plan == "focus" or plan == "classic_hunt" else plan)
				if plan == "focus":
					for enemy in b.units:
						if enemy.team == 1 and enemy.is_support_role():
							for hero_plan in controller.plans.values():
								hero_plan.orders[0].target = weakref(enemy)
							break
				row["start"] = _heroes(b)
				row["enemies"] = _roster(b)
				row["formation"] = b.enemy_formation_variant
				if plan == "classic_hunt":
					controller.return_to_hub()
					b._select_tactical_order("hunt", false)
					b._on_fight_pressed()
				else:
					controller.start_planned_battle()
				started = true
		if started and b.wave_intermission and not wave_break_started:
			wave_break_started = true
			row["wave1_end"] = _heroes(b)
			# Reapply the same policy; no mid-battle healing/reposition/injected hits.
			presets.apply(b.combat_plan_controller.plans, plan)
			b.combat_plan_controller.start_planned_battle()
		if b.battle_wave_index == 2:
			wave_two = true
		if b.boss_reinforcements_spawned:
			phase_two = true
		for actor in b.units:
			if actor.team == 1 and actor.enraged:
				enraged = true
		if b.battle_finished:
			row["enraged"] = enraged
			row["won"] = state.last_battle_won
			row["seconds"] = b.combat_elapsed
			row["wave2"] = wave_two
			row["warden_reinforcements"] = phase_two
			row["end"] = _heroes(b)
			var journals := {}
			for role in b.combat_plan_controller.executors:
				var journal: Array = b.combat_plan_controller.executors[role].journal
				var targets: Array = []
				var transitions: Array = []
				for event in journal:
					if event.kind == "target" and not targets.has(event.actual):
						targets.append(event.actual)
					if event.kind == "end":
						transitions.append(event.reason)
				journals[role] = {"targets":targets,"transitions":transitions}
			row["journal"] = journals
			if id.begins_with("act2_"):
				row["road_objective"] = b.objective_recovered
				row["trap_hits"] = b.trap_hits
				row["banner_peak"] = b.banner_peak
			_report(row)
			b.queue_free()
			await _frame()
			await _frame()
			return true
	row["error"] = "timeout"
	row["started"] = started
	row["seconds"] = b.combat_elapsed
	row["end"] = _heroes(b)
	_report(row)
	b.queue_free()
	await _frame()
	await _frame()
	return false

func _run() -> void:
	if not OS.get_user_data_dir().begins_with("/tmp/misdeal-combat-audit-"):
		push_error("Use isolated XDG_DATA_HOME under /tmp/misdeal-combat-audit-")
		quit(2)
		return
	state = root.get_node("RunState")
	presets = load("res://scripts/battle/planning/battle_plan_presets.gd")
	catalog = load("res://resources/act2/southern_road_deck.json").data
	var args := OS.get_cmdline_user_args()
	var scope := args[0] if not args.is_empty() else "all"
	if args.size() > 1:
		case_seed = int(args[1])
	var only := args[2] if args.size() > 2 else ""
	var extra := args[3] if args.size() > 3 else ""
	if args.size() > 4:
		formation_index = int(args[4])
	if scope not in ["act1", "act2", "all"]:
		push_error("Unknown audit scope")
		quit(2)
		return
	for requested in extra.split(",", false):
		if requested not in ["assault", "hunt", "staged", "defense", "focus", "classic_hunt"] or (requested in ["focus", "classic_hunt"] and only != "last_bell"):
			push_error("Unknown policy or diagnostic policy outside last_bell")
			quit(2)
			return
	var total := 0
	var complete := 0
	for c in CASES:
		var id: String = c[0]
		if (scope == "act1" and id.begins_with("act2_")) or (scope == "act2" and not id.begins_with("act2_")) or (not only.is_empty() and id != only):
			continue
		for size in [1,2,3]:
			for plan in (["assault",c[2]] if extra.is_empty() else extra.split(",")):
				total += 1
				if await _battle(id, size, c[1], plan):
					complete += 1
	_report({"kind":"summary","complete":complete,"total":total,"seed":case_seed})
	quit(0 if total > 0 and total == complete else 1)
