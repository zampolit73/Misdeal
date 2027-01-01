extends SceneTree
## Capture the actual Battle on an isolated profile at 60 fixed steps/s.
## Arguments after -- are the output directory, formation (0/1) and party (solo/trio).
const CARD := "defiled_laboratory"

func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 3 or not args[0].is_absolute_path() or args[1] not in ["0", "1"] or args[2] not in ["solo", "trio"]:
		quit(1)
		return
	if not OS.get_user_data_dir().simplify_path().begins_with(args[0].path_join("profile").simplify_path() + "/"):
		push_error("Set XDG_DATA_HOME to <output>/profile")
		quit(2)
		return
	var trace := FileAccess.open(args[0].path_join("combat.jsonl"), FileAccess.WRITE)
	var layout := int(args[1])
	var native := DisplayServer.get_name() != "headless"
	root.size = Vector2i(1280, 720)
	seed(713)
	var state := root.get_node("RunState")
	state.reset_run()
	state.choose_protagonist("knight")
	if args[2] == "trio":
		state.recruit_companion("ranger", "QA")
		state.recruit_companion("mage", "QA")
	state.active_card_id = CARD
	state.select_encounter("res://resources/encounters/defiled_laboratory.tres")
	state.combat_formation_by_card[CARD] = layout
	seed(713)
	var battle := (load("res://scenes/battle/battle.tscn") as PackedScene).instantiate() as Control
	root.add_child(battle)
	await process_frame
	var hazards: LaboratoryHazardController = battle.laboratory_hazards_controller
	if hazards == null or battle.enemy_formation_variant != layout or battle.units.size() != (6 if args[2] == "trio" else 4):
		quit(3)
		return
	if not Engine.get_write_movie_path().is_empty() and not battle.combat_audio.enable_qa_recording_clock(60):
		quit(4)
		return
	var plan: Node = battle.combat_plan_controller
	plan.PRESETS.apply(plan.plans, "assault")
	var last := []
	for tick in range(3600):
		await process_frame
		if tick == 72:
			plan.start_planned_battle()
		if native:
			await RenderingServer.frame_post_draw
		else:
			await create_timer(0.0, true, false, true).timeout
		var fields := [hazards.phase, hazards.warnings, hazards.spills, hazards.pulses, hazards.zones.size()]
		if last != fields:
			print("LAB ", tick, " ", Engine.get_process_frames(), " ", fields)
			last = fields
		var row := [tick, battle.combat_live, battle.battle_finished, fields, hazards.remaining, hazards.zones, hazards._marked_position]
		for unit: BattleUnit in battle.units:
			row.append([unit.visual_role, unit.position.x, unit.position.y, unit.alive, unit.hp, unit.frame_state, unit.attack_cooldown, battle.units.find(unit.target)])
		trace.store_line(JSON.stringify(row))
		if battle.battle_finished:
			break
	trace.close()
	var ok: bool = battle.battle_finished and not hazards.running and hazards.zones.is_empty() and battle.battle_backdrop.living_finished
	print("LAB_RESULT ", layout, " ", args[2], " ", state.last_battle_won, " finished=", ok)
	var voices: Array[AudioStreamPlayer] = []
	voices.assign(battle.find_children("*", "AudioStreamPlayer", true, false))
	await root.get_node("SoundDirector").release_for_exit(voices)
	battle.queue_free()
	for i in 12:
		await process_frame
	quit(0 if ok else 5)
