extends SceneTree
## Read-only comparison. Mode 0 requires the pre-2.6 code, mode 1 the new defaults. See docs/qa/act1_vfx_26.md.
const CARDS := ["bone_patrol","graveyard_ambush","grave_crossfire","gallows_volley","firing_square"]
const HERO_FX := {"knight":"knight_contact", "ranger":"ranger_fx", "mage":"mage_fx"}
var tick := 0
var battle: Control
var log_file: FileAccess
var hits: Array = []
var total := 0
var targets := {}
var expected: Array = []
var actual: Array = []

func _initialize() -> void:
	_run.call_deferred()

# A wave transition can clear the target before diagnostic_damage fires.
func _attack(source: BattleUnit, victim: BattleUnit) -> void:
	targets[source.get_instance_id()] = victim.get_instance_id()

func _hit(source: BattleUnit, victim: BattleUnit, amount: float) -> void:
	var primary: bool = targets.get(source.get_instance_id()) == victim.get_instance_id()
	hits.append([battle.units.find(source), battle.units.find(victim), amount, primary])
	if amount <= 0.0:
		return
	if source.visual_role in ["skeleton", "bone_archer", "crypt_guard"] or victim.visual_role in ["skeleton", "bone_archer", "crypt_guard"]:
		expected.append([tick, source.get_instance_id(), victim.get_instance_id()])
		total += int(primary)
		print("CONTACT " if primary else "SPLASH ", tick, " ", source.visual_role, " ", victim.visual_role, " ", source.position.round(), " ", victim.position.round(), " hp=", victim.hp)

func _mark(source_id: int, victim_id: int) -> void:
	actual.append([tick, source_id, victim_id])

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() not in [5,6] or not args[0].is_absolute_path() or not OS.get_user_data_dir().simplify_path().begins_with(args[0].path_join("profile").simplify_path() + "/"):
		push_error("Use an isolated XDG_DATA_HOME at <output>/profile")
		quit(1)
		return
	var mode := int(args[1])
	var layout := int(args[2])
	var hero := args[3]
	var card := args[4]
	if card not in CARDS or args[1] not in ["0","1"] or args[2] not in ["0","1"] or args[3] not in ["knight","mage","ranger","trio"]:
		quit(2)
		return
	var native := DisplayServer.get_name() != "headless"
	log_file = FileAccess.open(args[0].path_join("combat.jsonl"), FileAccess.WRITE)
	root.size = Vector2i(1280, 720)
	seed(713)
	var state := root.get_node("RunState")
	state.reset_run()
	state.choose_protagonist("mage" if hero == "trio" else hero)
	if hero == "trio":
		state.recruit_companion("knight", "QA")
		state.recruit_companion("ranger", "QA")
	if args.size() == 6:
		if args[5] != "wounded":
			quit(2)
			return
		for role in state.party_roles:
			state.hero_current_hp[role] = state.get_hero_current_hp(role)*0.35
	state.active_card_id = card
	state.select_encounter("res://resources/encounters/%s.tres" % card)
	state.combat_formation_by_card[card] = layout
	seed(713)
	battle = (load("res://scenes/battle/battle.tscn") as PackedScene).instantiate()
	root.add_child(battle)
	await process_frame
	if (native and not Engine.get_write_movie_path().is_empty() and not battle.combat_audio.enable_qa_recording_clock(60)) or battle.units.size() != (6 if hero == "trio" else 4):
		quit(3)
		return
	var rest := -1
	var checked := 0
	var max_flights := 0
	var max_blades := 0
	var plan: Node = battle.combat_plan_controller
	plan.PRESETS.apply(plan.plans, "assault")
	for i in range(4800):
		await process_frame
		tick = i
		if i == 42:
			plan.start_planned_battle()
		if battle.wave_intermission:
			if rest < 0: rest = i
			if i == rest + 60: plan.start_planned_battle()
		if checked != battle.battle_wave_index:
			checked = battle.battle_wave_index
			var need_guard := mode == 1 and card == "firing_square" and checked == 1
			if is_instance_valid(battle.bones_fx) != (mode == 1) or is_instance_valid(battle.guard_fx) != need_guard:
				push_error("Unexpected wave effects on " + card)
				quit(4)
				return
			for layer: Node in [battle.bones_fx, battle.guard_fx]:
				if is_instance_valid(layer):
					layer.connect("landed", _mark)
			for actor: BattleUnit in battle.units:
				if actor.visual_role in HERO_FX and is_instance_valid(actor.get(HERO_FX[actor.visual_role])) != (mode == 1):
					push_error("Wrong hero effect on " + actor.visual_role)
					quit(6)
					return
		for u: BattleUnit in battle.units:
			if not u.diagnostic_damage.is_connected(_hit):
				u.diagnostic_attack.connect(_attack)
				u.diagnostic_damage.connect(_hit)
		if native:
			await RenderingServer.frame_post_draw
		else:
			await process_frame_end()
		if mode == 1:
			max_flights = maxi(max_flights, battle.bones_fx.flights.size())
			max_blades = maxi(max_blades, battle.bones_fx.blades.size())
		var row := [i, battle.battle_wave_index, battle.combat_live, battle.wave_intermission, battle.battle_finished, hits]
		for u: BattleUnit in battle.units:
			row.append([u.visual_role,u.position.x,u.position.y,u.hp,u.alive,u.frame_state,u.frame_time,u.attack_cooldown,u.hit_stop_time,battle.units.find(u.target) if is_instance_valid(u.target) else -1])
		log_file.store_line(JSON.stringify(row))
		hits.clear()
		if battle.battle_finished: break
	log_file.close()
	var ok: bool = battle.battle_finished and checked > 0 and battle.encounter.encounter_id == card and battle.enemy_formation_variant == layout and total > 0
	ok = ok and (actual.is_empty() if mode == 0 else actual == expected)
	print("WAVES ", checked, " MAX_FLIGHTS ", max_flights, " MAX_BLADES ", max_blades)
	print("HITS ", expected.size(), " MARKS ", actual.size())
	print("VFX_RESULT ", tick, " ", total, " ", state.last_battle_won)
	for i in 60: await process_frame
	var voices: Array[AudioStreamPlayer] = []
	voices.assign(battle.find_children("*", "AudioStreamPlayer", true, false))
	await root.get_node("SoundDirector").release_for_exit(voices)
	battle.queue_free()
	for i in 18: await process_frame
	if ok: print("VFX26_PASS ", mode, " ", layout)
	quit(0 if ok else 5)

func process_frame_end() -> void:
	# Run after unit _process without adding a simulation tick in headless mode.
	await create_timer(0.0, true, false, true).timeout
