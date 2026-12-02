extends SceneTree
## Matched isolated Battle scene fixtures, no injected damage, no campaign reward.
## Usage: XDG_DATA_HOME=$(mktemp -d /tmp/misdeal-combat-audit-XXXXXX) godot --headless --path . --fixed-fps 60 --script res://scripts/dev/combat_gameplay_audit.gd -- [act1|act2|all] [seed] [encounter_id] [comma-separated plans] [formation] [protagonist] [deployment]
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
var protagonist := "knight"
var deployment := "default"
const LAST_BELL_PLANS := ["focus", "classic_hunt", "mixed", "mixed_direct", "direct_focus", "front_then_hunt"]

# Passive observation via existing combat signals, never changes combat state.
class Trace:
	var battle: Control
	var actors: Dictionary = {}
	var previous_positions: Dictionary = {}
	var deaths: Array = []
	var support_heal := 0.0

	func _init(scene: Control) -> void:
		battle = scene
		for actor: BattleUnit in battle.units:
			var key := label(actor)
			actors[key] = {"role":actor.visual_role, "team":actor.team, "attacks":0,
				"damage":0.0, "received":0.0, "healed":0.0, "first_attack":-1.0,
				"last_attack":-1.0, "alive_seconds":0.0, "out_of_range_seconds":0.0,
				"waypoint_seconds":0.0, "distance":0.0, "attack_targets":{}}
			previous_positions[key] = actor.global_position
			actor.diagnostic_attack.connect(on_attack)
			actor.diagnostic_damage.connect(on_damage)
			actor.diagnostic_heal.connect(on_heal)
			actor.died.connect(on_death)

	func label(actor: BattleUnit) -> String:
		return "%s#%d" % [actor.visual_role, actor.get_index()]

	func on_attack(actor: BattleUnit, victim: BattleUnit) -> void:
		var row: Dictionary = actors[label(actor)]
		row.attacks += 1
		if row.first_attack < 0.0:
			row.first_attack = battle.combat_elapsed
		row.last_attack = battle.combat_elapsed
		var target := label(victim)
		row.attack_targets[target] = row.attack_targets.get(target, 0) + 1

	func on_damage(actor: BattleUnit, victim: BattleUnit, amount: float) -> void:
		actors[label(actor)].damage += amount
		actors[label(victim)].received += amount

	func on_heal(_actor: BattleUnit, recipient: BattleUnit, amount: float) -> void:
		actors[label(recipient)].healed += amount
		if recipient.team == 1:
			support_heal += amount

	func on_death(actor: BattleUnit) -> void:
		deaths.append({"actor":label(actor), "team":actor.team, "time":battle.combat_elapsed})

	func sample() -> void:
		# Fixed-fps runner: frame samples are approximate exposure times,
		# inclusive of hit stop; attack/heal events above are exact.
		for actor: BattleUnit in battle.units:
			if not actor.alive or not actor.combat_started:
				continue
			var key := label(actor)
			var row: Dictionary = actors[key]
			row.alive_seconds += 1.0 / 60.0
			row.distance += actor.global_position.distance_to(previous_positions[key])
			previous_positions[key] = actor.global_position
			if is_instance_valid(actor.target) and actor.global_position.distance_to(actor.target.global_position) > actor.attack_range + actor.target.body_radius:
				row.out_of_range_seconds += 1.0 / 60.0
			if actor.plan_executor != null and actor.plan_executor.waypoint != Vector2.INF:
				row.waypoint_seconds += 1.0 / 60.0

	func detach() -> void:
		for actor: BattleUnit in battle.units:
			actor.diagnostic_attack.disconnect(on_attack)
			actor.diagnostic_damage.disconnect(on_damage)
			actor.diagnostic_heal.disconnect(on_heal)
			actor.died.disconnect(on_death)
		battle = null

	func result() -> Dictionary:
		return {"actors":actors, "deaths":deaths, "enemy_heal":support_heal}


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
	if not state.choose_protagonist(protagonist):
		return false
	var companions := ROLES.filter(func(role: String) -> bool: return role != protagonist)
	for i in range(count - 1):
		if not state.recruit_companion(companions[i], "Isolated combat audit"):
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
	var trace: Trace
	row["deployment"] = deployment
	row["protagonist"] = protagonist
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
				if deployment == "frontline":
					for hero: BattleUnit in b.units:
						if hero.team != 0:
							continue
						var desired: Vector2 = {"knight":Vector2(480,367), "ranger":Vector2(264,336), "mage":Vector2(264,402)}[hero.visual_role]
						hero.position = hero._clamp_to_placement_regions(desired)
					for hero: BattleUnit in b.units:
						if hero.team == 0 and hero._overlaps_friendly_unit():
							_report(row.merged({"error":"deployment overlap"}))
							b.queue_free()
							await _frame()
							return false
				if id == "last_bell":
					trace = Trace.new(b)
					row["positions"] = {}
					for actor: BattleUnit in b.units:
						row.positions[trace.label(actor)] = [actor.position.x,actor.position.y]
				presets.apply(controller.plans, "hunt" if LAST_BELL_PLANS.has(plan) else plan)
				if plan in ["focus", "mixed", "mixed_direct", "direct_focus"]:
					var focus: BattleUnit
					for enemy in b.units:
						if enemy.team == 1 and enemy.is_support_role():
							focus = enemy
							break
					for role in controller.plans:
						var order: Dictionary = controller.plans[role].orders[0]
						if plan in ["mixed", "mixed_direct"] and role == "knight":
							order.tactic = "assault"
							order.priority = "nearest"
							continue
						if plan in ["mixed_direct", "direct_focus"]:
							order.tactic = "assault"
						order.target = weakref(focus)
				if plan == "front_then_hunt":
					for role in controller.plans:
						var steps: Array = [presets.step("assault","nearest","time",6)]
						if role != "knight":
							steps.append(presets.step("hunt","support"))
						controller.plans[role].orders.assign(steps)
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
		if trace != null and started:
			trace.sample()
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
			if trace != null:
				row["trace"] = trace.result()
				trace.detach()
			if id.begins_with("act2_"):
				row["road_objective"] = b.objective_recovered
				row["trap_hits"] = b.trap_hits
				row["banner_peak"] = b.banner_peak
			_report(row)
			b.queue_free()
			await _frame()
			await _frame()
			return true
	if trace != null:
		row["trace"] = trace.result()
		trace.detach()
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
	if args.size() > 5:
		protagonist = args[5]
	if args.size() > 6:
		deployment = args[6]
	if deployment not in ["default", "frontline"] or (deployment != "default" and only != "last_bell"):
		push_error("Unknown deployment or test deployment outside last_bell")
		quit(2)
		return
	if protagonist not in ROLES or formation_index not in [0, 1]:
		push_error("Unknown protagonist or formation")
		quit(2)
		return
	if scope not in ["act1", "act2", "all"]:
		push_error("Unknown audit scope")
		quit(2)
		return
	for requested in extra.split(",", false):
		if requested not in ["assault", "hunt", "staged", "defense"] + LAST_BELL_PLANS or (LAST_BELL_PLANS.has(requested) and only != "last_bell"):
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
