extends "res://scripts/dev/recruitment_incentive_audit.gd"
## Actual first XIII checkpoint, with full reckoning counters and no damage injection.
const WARDEN_FIXTURES := "res://docs/qa/warden_balance_2026-12-02/checkpoints.json"
var fixture_id := ""
var variant := ""
var plan_mode := ""
var damage_by := {}
var attacks_by := {}
var primary_targets := {}
var deaths := []
var connected: Array[BattleUnit] = []
var b: Control

func _prepare(count: int, profile: String) -> bool:
	if not super._prepare(count, profile):
		return false
	state.wizard_wagers_accepted = int(source.build.wizard_wagers_accepted)
	state.wizard_memory_counts = source.build.wizard_memory_counts.duplicate(true)
	if state.get_act1_reckoning_profile() != source.build.reckoning_profile:
		push_error("Reckoning mismatch")
		return false
	return true

func _label(unit: BattleUnit) -> String:
	return "%s#%d" % [unit.visual_role, unit.get_index()]

func _connect_actors() -> void:
	for actor: BattleUnit in b.units:
		if connected.has(actor): continue
		connected.append(actor)
		actor.diagnostic_attack.connect(_on_attack)
		actor.diagnostic_damage.connect(_on_damage)
		actor.diagnostic_heal.connect(_on_heal)
		actor.died.connect(_on_death)

func _on_attack(actor: BattleUnit, victim: BattleUnit) -> void:
	var key := _label(actor)
	attacks_by[key] = attacks_by.get(key, 0) + 1
	primary_targets[key] = _label(victim)

func _on_damage(actor: BattleUnit, victim: BattleUnit, amount: float) -> void:
	var key := _label(actor) + ">" + _label(victim)
	var mode := "splash" if primary_targets.get(_label(actor), "") != _label(victim) else "direct"
	if actor.visual_role == "bone_warden":
		mode += "_rage" if actor.enraged else "_phase1"
	key += ":" + mode
	damage_by[key] = damage_by.get(key, 0.0) + amount

func _on_heal(actor: BattleUnit, victim: BattleUnit, amount: float) -> void:
	var key := _label(actor) + ">" + _label(victim) + ":heal"
	damage_by[key] = damage_by.get(key, 0.0) + amount

func _on_death(actor: BattleUnit) -> void:
	deaths.append({"role":actor.visual_role,"team":actor.team,"time":b.combat_elapsed})

func _actors() -> Array:
	var result := []
	for actor: BattleUnit in b.units:
		result.append({"role":actor.visual_role,"team":actor.team,"hp":actor.hp,"max":actor.max_hp,"alive":actor.alive,
			"x":actor.position.x,"y":actor.position.y})
	return result

func _set_plan(controller: Node, mode: String) -> bool:
	var boss: BattleUnit
	for actor: BattleUnit in b.units:
		if actor.visual_role == "bone_warden":
			boss = actor
	if mode in ["spread","focus","clear_then_focus"] and state.get_party_size() > 1:
		# Valid player-drag positions on the authored XIII placement rectangle.
		var positions := {"knight":Vector2(520,367),"ranger":Vector2(375,320),"mage":Vector2(255,414)}
		for actor: BattleUnit in b.units:
			if actor.team == 0 and positions.has(actor.visual_role):
				actor.position = actor._clamp_to_placement_regions(positions[actor.visual_role])
				actor.z_index = int(actor.position.y)
		b._separate_jack_from_heroes()
		for actor: BattleUnit in b.units:
			if actor.team == 0 and actor._overlaps_friendly_unit():
				push_error("Invalid placement overlap")
				return false
	presets.apply(controller.plans, "staged" if mode == "staged" else ("hunt" if mode == "hunt" else "assault"))
	if mode in ["focus","clear_then_focus"]:
		for role in controller.plans:
			var direct: Dictionary = presets.step("assault","nearest")
			direct.target = weakref(boss)
			var steps: Array = [direct]
			if mode == "clear_then_focus":
				steps.push_front(presets.step("assault","nearest","personal_kill",8))
			controller.plans[role].orders.assign(steps)
	return true

func _case(mode: String) -> bool:
	if not _prepare(source.party.size(), ""):
		return false
	state.select_encounter("res://resources/encounters/bone_warden.tres")
	b = (load(BATTLE) as PackedScene).instantiate()
	b.isolated_encounter_review = true
	damage_by.clear()
	attacks_by.clear()
	primary_targets.clear()
	deaths.clear()
	connected.clear()
	root.add_child(b)
	var row := {"fixture":fixture_id,"candidate":variant,"plan":mode,"reckoning":state.get_act1_reckoning_profile(),"seed":case_seed,"build":details.after}
	var started := false
	var phase_two := false
	for frame in range(60 * 150):
		await _frame()
		if not started and b.warden_intro == null and b.combat_plan_controller != null:
			if not _set_plan(b.combat_plan_controller, mode):
				break
			_connect_actors()
			row["start"] = _actors()
			b.combat_plan_controller.start_planned_battle()
			started = true
		if started:
			_connect_actors()
		if started and b.boss_reinforcements_spawned and not phase_two:
			phase_two = true
			row["phase2"] = _actors()
			row["phase2_time"] = b.combat_elapsed
		if b.battle_finished:
			row["won"] = state.last_battle_won
			row["end"] = _actors()
			row["seconds"] = b.combat_elapsed
			row["damage"] = damage_by.duplicate()
			row["attacks"] = attacks_by.duplicate()
			row["deaths"] = deaths.duplicate()
			print("WARDEN " + JSON.stringify(row))
			_cleanup()
			await _frame()
			await _frame()
			return true
	_cleanup()
	await _frame()
	return false

func _cleanup() -> void:
	for actor in connected:
		if not is_instance_valid(actor): continue
		actor.diagnostic_attack.disconnect(_on_attack)
		actor.diagnostic_damage.disconnect(_on_damage)
		actor.diagnostic_heal.disconnect(_on_heal)
		actor.died.disconnect(_on_death)
	connected.clear()
	b.queue_free()

func _run() -> void:
	if not OS.get_user_data_dir().begins_with("/tmp/misdeal-combat-audit-"):
		quit(2)
		return
	state = root.get_node("RunState")
	presets = load("res://scripts/battle/planning/battle_plan_presets.gd")
	var args := OS.get_cmdline_user_args()
	fixture_id = args[0] if args.size() > 0 else "knight29002"
	variant = args[1] if args.size() > 1 else "baseline"
	var modes: Array = ["assault","spread","staged","focus","clear_then_focus"]
	if args.size() > 2: modes = args[2].split(",")
	var fixture_path := args[3] if args.size() > 3 else WARDEN_FIXTURES
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(fixture_path))
	if not data is Dictionary or not data.has(fixture_id):
		quit(2)
		return
	var fixture: Dictionary = data[fixture_id]
	source = fixture.first
	protagonist = fixture.protagonist
	case_seed = 29100
	var complete := 0
	for mode in modes:
		if await _case(mode):
			complete += 1
	print("WARDEN " + JSON.stringify({"kind":"summary","fixture":fixture_id,"candidate":variant,"complete":complete,"total":modes.size()}))
	quit(0 if complete == modes.size() else 1)
