extends SceneTree
## Run at 60 fixed steps/s on a disposable profile. See docs/qa/knight_vfx_21.md.
const CARD := "iron_wall"
var tick := 0
var battle: Control
var log_file: FileAccess
var hits: Array = []
var total := 0
var targets := {}
var expected: Array[String] = []
var actual: Array[String] = []

func _initialize() -> void:
	_run.call_deferred()

# A wave transition can clear the target before diagnostic_damage fires.
func _attack(source: BattleUnit, victim: BattleUnit) -> void:
	targets[source.get_instance_id()] = victim.get_instance_id()

func _hit(source: BattleUnit, victim: BattleUnit, amount: float) -> void:
	var primary: bool = targets.get(source.get_instance_id()) == victim.get_instance_id()
	hits.append([source.visual_role, victim.visual_role, amount, primary])
	if not primary or amount <= 0.0:
		return
	if source.visual_role == "knight":
		var material := "metal" if victim.visual_role == "crypt_guard" else "bone"
		expected.append(material + ("-C" if victim.hp <= 0.0 else "-B"))
		total += 1
		print("CONTACT ", tick, " ", victim.visual_role, " ", source.position.round(), " ", victim.position.round())
	elif victim.visual_role == "knight" and source.visual_role in ["crypt_guard","skeleton"]:
		expected.append("shield-B")

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 4 or not args[0].is_absolute_path() or not OS.get_user_data_dir().simplify_path().begins_with(args[0].path_join("profile").simplify_path() + "/"):
		push_error("Use an isolated XDG_DATA_HOME at <output>/profile")
		quit(1)
		return
	var mode := int(args[1])
	var layout := int(args[2])
	var trio := args[3] == "trio"
	if args[1] not in ["0","1"] or args[2] not in ["0","1"] or args[3] not in ["solo","trio"]:
		quit(2)
		return
	var native := DisplayServer.get_name() != "headless"
	log_file = FileAccess.open(args[0].path_join("combat.jsonl"), FileAccess.WRITE)
	root.size = Vector2i(1280, 720)
	seed(713)
	var state := root.get_node("RunState")
	state.reset_run()
	state.choose_protagonist("knight")
	if trio:
		state.recruit_companion("ranger", "QA")
		state.recruit_companion("mage", "QA")
	state.active_card_id = CARD
	state.select_encounter("res://resources/encounters/iron_wall.tres")
	state.combat_formation_by_card[CARD] = layout
	seed(713)
	battle = (load("res://scenes/battle/battle.tscn") as PackedScene).instantiate()
	root.add_child(battle)
	await process_frame
	if (native and not Engine.get_write_movie_path().is_empty() and not battle.combat_audio.enable_qa_recording_clock(60)) or battle.units.size() != (5 if trio else 3):
		quit(3)
		return
	var knight: BattleUnit = battle.units[0]
	var fx := knight.knight_contact
	if not is_instance_valid(fx):
		quit(4)
		return
	if mode == 0:
		knight.knight_contact = null
	var captured := {}
	var seen := 0
	var plan: Node = battle.combat_plan_controller
	plan.PRESETS.apply(plan.plans, "assault")
	var rest := -1
	for i in range(2400):
		await process_frame
		tick = i
		if i == 42:
			plan.start_planned_battle()
		if battle.wave_intermission:
			if rest < 0: rest = i
			if i == rest + 60: plan.start_planned_battle()
		for u: BattleUnit in battle.units:
			if not u.diagnostic_damage.is_connected(_hit):
				u.diagnostic_attack.connect(_attack)
				u.diagnostic_damage.connect(_hit)
		if native:
			await RenderingServer.frame_post_draw
		else:
			await process_frame_end()
		for index in range(fx.marks.size() - (fx._sequence - seen), fx.marks.size()):
			var mark: Dictionary = fx.marks[index]
			var kind := "shield" if mark.incoming else ("bone" if mark.bone else "metal")
			var key := "%s-%s" % [kind, "C" if mark.power else "B"]
			actual.append(key)
			if native and not captured.has(key):
				var image := root.get_texture().get_image()
				if image.save_png(args[0].path_join(key+".png")) != OK:
					quit(6)
					return
			captured[key] = int(captured.get(key, 0)) + 1
		seen = fx._sequence
		var row := [i, battle.battle_wave_index, battle.combat_live, battle.wave_intermission, battle.battle_finished, hits]
		for u: BattleUnit in battle.units:
			row.append([u.visual_role,u.position.x,u.position.y,u.hp,u.alive,u.frame_state,u.frame_time,u.attack_cooldown,u.hit_stop_time,battle.units.find(u.target) if is_instance_valid(u.target) else -1])
		log_file.store_line(JSON.stringify(row))
		hits.clear()
		if battle.battle_finished: break
	log_file.close()
	var ok: bool = battle.battle_finished and battle.battle_wave_index == 2 and battle.enemy_formation_variant == layout and state.last_battle_won and total > 0
	ok = ok and (seen == 0 if mode == 0 else actual == expected and seen == actual.size())
	if mode == 1 and not trio:
		for key in ["metal-B", "metal-C", "bone-B", "bone-C", "shield-B"]:
			ok = ok and captured.has(key)
	print("CONTACT_COUNTS ", captured)
	print("VFX_RESULT ", tick, " ", total, " ", state.last_battle_won)
	for i in 60: await process_frame
	var voices: Array[AudioStreamPlayer] = []
	voices.assign(battle.find_children("*", "AudioStreamPlayer", true, false))
	await root.get_node("SoundDirector").release_for_exit(voices)
	battle.queue_free()
	for i in 18: await process_frame
	if ok: print("VFX21_PASS ", mode, " ", layout)
	quit(0 if ok else 5)

func process_frame_end() -> void:
	# Run after unit _process without adding a simulation tick in headless mode.
	await create_timer(0.0, true, false, true).timeout
