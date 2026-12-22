extends SceneTree
const RUN := preload("res://scripts/core/act2_southern_road_run.gd")
const BATTLE := preload("res://scenes/battle/battle.tscn")
const DRIVER := preload("res://scripts/dev/act2_deck_battle.gd")
var failed := false

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	if not OS.get_user_data_dir().begins_with("/tmp/misdeal-control-"):
		quit(2)
		return
	for id in ["act2_false_pass","act2_two_captains_yard",RUN.BOSS_ID]:
		for party in [["mage"],["knight"],["ranger"],["knight","ranger","mage"]]:
			for variant in [0,1]:
				await _trial(id,party,variant)
	print("ECHO_PAIRS_DONE ",not failed)
	quit(1 if failed else 0)

func _trial(id: String, party: Array, variant: int) -> void:
	seed(713)
	var state: Node = root.get_node("RunState")
	state.reset_run()
	state.choose_protagonist(party.front())
	for role in party.slice(1): state.recruit_companion(role,"QA")
	var road := RUN.new()
	road.setup(713)
	road.road_favors_enabled = true
	road.active = RUN.BOSS if id == RUN.BOSS_ID else road.remaining.filter(func(c):return c.id==id).front()
	if variant:
		if id == RUN.BOSS_ID: road.facts.horn_stopped = true
		else: road.history.append({"id":"act2_watchtower_whistle"})
	var battle := BATTLE.instantiate() as Control
	battle.set_script(DRIVER)
	battle.road_card = road.combat_card()
	battle.road_facts = road.facts
	battle.isolated_encounter_review = true
	state.select_encounter("")
	state.combat_formation_by_card[id] = 0
	root.add_child(battle)
	await process_frame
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
	for hero in battle.units:
		if hero.team == 0 and hero.alive: hp += hero.hp
	if not battle.battle_finished: failed = true
	print("ECHO_PAIR ",id," ",party," ",variant," won=",state.last_battle_won," hp=",snappedf(hp,0.1)," time=",snappedf(battle.combat_elapsed,0.1)," reserve=",target_stats," ",battle._loss_readout(true) if not state.last_battle_won else "")
	battle.queue_free()
	await process_frame
	await process_frame
