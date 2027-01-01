extends SceneTree
## Run this identical probe against the reference checkout and the three speeds.
## Use --fixed-fps 60 and a disposable XDG_DATA_HOME. See docs/qa/combat_tempo_c.md.
const ROAD := preload("res://scripts/core/act2_southern_road_run.gd")
var events := []
var battle: Control
var frames := 0
var first := -1
var mode := -1

func _initialize() -> void:
	_run.call_deferred()

func _hit(source: BattleUnit, victim: BattleUnit, amount: float) -> void:
	if first < 0:
		first = frames
	events.append([roundi(battle.combat_elapsed * 60), battle.units.find(source),
			battle.units.find(victim), snappedf(amount, 0.0001)])

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() < 3 or args[1] not in ["-1", "0", "1", "2", "3"] or not args[0].is_absolute_path() or not OS.get_user_data_dir().simplify_path().begins_with(args[0].path_join("profile").simplify_path() + "/"):
		quit(2)
		return
	mode = int(args[1])
	var state := root.get_node("RunState")
	var cases := {}
	for id in state.ACT1_CARD_IDS + ["bone_warden"]:
		if ResourceLoader.exists("res://resources/encounters/" + id + ".tres"):
			cases[id] = {}
	for card: Dictionary in ROAD.CATALOG.data + [ROAD.BOSS]:
		if card.has("fight"):
			cases[card.id] = card
	var tested := 0
	for role in args[2].split(","):
		for id in cases:
			if args.size() > 3 and id not in args[3].split(","):
				continue
			if not await _case(state, id, cases[id], role):
				push_error("TEMPO_INCOMPLETE " + id + " " + role)
				quit(1)
				return
			tested += 1
	await root.get_node("SoundDirector").release_for_exit()
	# In fixed-fps runs the real audio mixer can outlive a freed battle.
	var settle_until := Time.get_ticks_msec() + 400
	while Time.get_ticks_msec() < settle_until:
		await process_frame
	print("TEMPO_COMPLETE ", tested)
	quit(0 if tested > 0 else 2)

func _case(state: Node, id: String, card: Dictionary, role: String) -> bool:
	events.clear()
	frames = 0
	first = -1
	seed(713)
	state.reset_run()
	state.choose_protagonist("mage" if role == "trio" else role)
	if role == "trio":
		state.recruit_companion("knight", "QA")
		state.recruit_companion("ranger", "QA")
	var path := "res://scenes/battle/battle.tscn"
	if id == "cursed_armory":
		path = "res://scenes/battle/cursed_armory/battle.tscn"
	battle = (load(path) as PackedScene).instantiate()
	if card.is_empty():
		state.active_card_id = id
		state.select_encounter("res://resources/encounters/%s.tres" % id)
	else:
		state.select_encounter(load("res://resources/cards/%s.tres" % id).target_path if card.fight.get("native", false) else "")
		if id in ["act2_closing_market", "act2_false_receipt"]:
			battle.set_script(load("res://scripts/dev/act2_red_sails_battle.gd"))
		else:
			battle.set_script(load("res://scripts/dev/act2_deck_battle.gd"))
			battle.road_card = card.duplicate(true)
			battle.road_facts = {}
		battle.isolated_encounter_review = true
	state.last_battle_won = false
	state.combat_formation_by_card[id] = 0
	seed(713)
	root.add_child(battle)
	await process_frame
	if battle.warden_intro != null:
		var skip := InputEventKey.new()
		skip.keycode = KEY_ESCAPE
		skip.pressed = true
		root.push_input(skip)
		await process_frame
	if battle.encounter.encounter_id != id:
		return false
	if mode >= 0:
		battle.tempo.select_speed(mode % 3)
	var plan: Node = battle.combat_plan_controller
	plan.PRESETS.apply(plan.plans, "assault")
	plan.start_planned_battle()
	var rest := -1
	for i in 12000:
		for actor: BattleUnit in battle.units:
			if not actor.diagnostic_damage.is_connected(_hit):
				actor.diagnostic_damage.connect(_hit)
		if battle.combat_live:
			if mode >= 0 and not battle.tempo.active:
				return false
			if mode == 3 and frames % 79 == 0:
				battle.tempo.select_speed(int(frames / 79) % 3)
			frames += 1
		if battle.wave_intermission:
			if rest < 0:
				rest = i
			if i == rest + 60:
				plan.start_planned_battle()
		if battle.battle_finished:
			break
		await process_frame
	var hp := []
	for actor: BattleUnit in battle.units:
		hp.append([actor.visual_role, snappedf(actor.hp, 0.0001)])
	var outcome := [state.last_battle_won, hp, battle.battle_wave_index,
			battle.side_objective_failed, battle.get("objective_recovered"), battle.get("book_recovered"),
			roundi(battle.combat_elapsed * 60), events.size(), JSON.stringify(events).sha256_text()]
	print("TEMPO_CASE ", JSON.stringify([role, id, first, frames, outcome]))
	var ok: bool = battle.battle_finished and first > 0
	battle.queue_free()
	await process_frame
	await process_frame
	return ok
