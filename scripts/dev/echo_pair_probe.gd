extends SceneTree
const RUN := preload("res://scripts/core/act2_southern_road_run.gd")
const BATTLE := "res://scenes/battle/battle.tscn"
const DRIVER := "res://scripts/dev/act2_deck_battle.gd"
var build := 0
var health_pct := 100
var failed := false
const ORDERS := preload("res://scripts/battle/planning/battle_plan_presets.gd")
var plan := "assault"
var gear := ""
var alone := false

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	if not OS.get_user_data_dir().begins_with("/tmp/misdeal-control-"):
		quit(2)
		return
	plan = "defense"
	gear = "mourning_knot"
	await _trial(RUN.BOSS_ID, ["ranger"], 1)
	gear = ""
	for pct in [100,75]:
		health_pct = pct
		for upgrades in 8:
			build = upgrades
			for tactic in ["assault","hunt","staged","defense"]:
				plan = tactic
				for convoy in 3:
					alone = convoy == 2
					await _trial(RUN.BOSS_ID,["mage"],0 if convoy == 0 else 1)
	# Let audio tails, short scene timers and deferred frees settle before shutdown.
	for frame in 180:
		OS.delay_msec(16)
		await process_frame
	print("ECHO_PAIRS_DONE ",not failed)
	quit(1 if failed else 0)

func _trial(id: String, party: Array, variant: int) -> void:
	seed(713)
	var state: Node = root.get_node("RunState")
	state.reset_run()
	state.choose_protagonist(party.front())
	for role in party.slice(1): state.recruit_companion(role,"QA")
	if not gear.is_empty() and not state.add_artifact(gear): failed = true
	for idx in 3:
		if (build & (1 << idx)) != 0:
			if not state.add_hero_upgrade(["mage_wildfire","mage_glass_heart","mage_overload"][idx]): failed = true
	state.hero_current_hp[party.front()] = state.get_hero_max_hp(party.front()) * float(health_pct) / 100.0
	var road := RUN.new()
	road.setup(713)
	if alone: road.facts.deserters_left = true
	road.road_favors_enabled = true
	road.active = RUN.BOSS if id == RUN.BOSS_ID else road.remaining.filter(func(c):return c.id==id).front()
	if variant:
		if id == RUN.BOSS_ID: road.facts.horn_stopped = true
		else: road.history.append({"id":"act2_watchtower_whistle"})
	var battle := load(BATTLE).instantiate() as Control
	battle.set_script(load(DRIVER))
	battle.road_card = road.combat_card()
	battle.road_facts = road.facts
	battle.isolated_encounter_review = true
	state.select_encounter("")
	state.combat_formation_by_card[id] = 0
	root.add_child(battle)
	await process_frame
	ORDERS.apply(battle.combat_plan_controller.plans,plan)
	battle.combat_plan_controller.start_planned_battle()
	var wave_two := false
	var target_stats := ""
	for tick in 5400:
		if battle.battle_finished: break
		if battle.wave_intermission:
			battle.combat_plan_controller.start_planned_battle()
		if not wave_two and battle.battle_wave_index==2:
			wave_two = true
			for unit in battle.units:
				if unit.visual_role=="road_deserter_crossbow" and unit.alive:
					target_stats = str(unit.max_hp)+"/"+str(unit.damage)
		await process_frame
	var hp := 0.0
	var survivors := 0
	for hero in battle.units:
		if hero.team == 0 and hero.alive:
			hp += hero.hp
			survivors += 1
	if not battle.battle_finished: failed = true
	print("ECHO_PAIR ",id," ",party," ",variant," ",plan," ",gear," alone=",alone," won=",state.last_battle_won," hp=","%.15f" % hp," live=",survivors," build=",build," pct=",health_pct," time=",snappedf(battle.combat_elapsed,0.1)," reserve=",target_stats," ",battle._loss_readout(true) if not state.last_battle_won else "")
	battle.queue_free()
	await process_frame
	await process_frame
