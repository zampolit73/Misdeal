extends SceneTree
## Two real orders with a fixed seed. Only the backdrop motion differs between takes.
const BACKDROP := preload("res://scripts/battle/authored_backdrop.gd")
const CARD := "funeral_procession"
var trace: FileAccess
var dst: String
var animated: bool
var small: bool


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() < 2 or not args[0].is_absolute_path() or args[1] not in ["A", "B"]:
		push_error("Provide an absolute output directory and A or B.")
		quit(1)
		return
	dst = args[0]
	if not OS.get_user_data_dir().simplify_path().begins_with(dst.path_join("profile").simplify_path() + "/"):
		push_error("Isolate XDG_DATA_HOME under the output directory in profile/.")
		quit(1)
		return
	animated = args[1] == "B"
	small = args.has("--small")
	root.size = Vector2i(960, 540) if small else Vector2i(1280, 720)
	trace = FileAccess.open(dst.path_join("fight.jsonl"), FileAccess.WRITE)
	var view := BACKDROP.new()
	view.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	view.size = Vector2(1280, 720)
	root.add_child(view)
	view.set_arena_id("graveyard", CARD)
	view.set_living_enabled(animated)
	for f in range(5 if small else 244):
		await RenderingServer.frame_post_draw
		if f in [2, 96, 210]:
			root.get_texture().get_image().save_png(dst.path_join("plate_%d.png" % f))
	view.queue_free()
	await process_frame
	for formation in [0, 1]:
		if not await _fight(formation):
			push_error("Unexpected rite or recording clock")
			quit(1)
			return
	trace.close()
	print("PASS Funeral procession paired review")
	quit()


func _fight(formation: int) -> bool:
	seed(713)
	var state := root.get_node("RunState")
	state.reset_run()
	state.choose_protagonist("knight")
	state.active_card_id = CARD
	state.select_encounter("res://resources/encounters/funeral_procession.tres")
	state.combat_formation_by_card[CARD] = formation
	seed(713)
	var b := (load("res://scenes/battle/battle.tscn") as PackedScene).instantiate() as Control
	root.add_child(b)
	b.battle_backdrop.set_living_enabled(animated)
	await process_frame
	if not Engine.get_write_movie_path().is_empty() and not b.combat_audio.enable_qa_recording_clock(60):
		return false
	var rite: LastRiteController = b.last_rite_controller
	var plan: Node = b.combat_plan_controller
	plan.PRESETS.apply(plan.plans, "assault" if formation == 0 else "defense")
	var event := -1
	for f in range(660):
		await process_frame
		if f == 20:
			plan.start_planned_battle()
		await RenderingServer.frame_post_draw
		if rite.revive_count + rite.fury_count > 0 and event < 0:
			event = f
			print("RITE ", formation, " frame ", Engine.get_process_frames(), " revive ", rite.revive_count, " fury ", rite.fury_count)
		var row := [formation, f, b.combat_live, b.battle_finished, rite.phase, rite.revive_count, rite.fury_count]
		for u: BattleUnit in b.units:
			row.append([u.visual_role, u.global_position.x, u.global_position.y, u.hp, u.alive, u.frame_state])
		trace.store_line(JSON.stringify(row))
		if f in [188, 442] or (event >= 0 and f - event in [0, 16, 42, 102]):
			root.get_texture().get_image().save_png(dst.path_join("fight_%d_%d.png" % [formation, f]))
		if event >= 0 and f - event >= 155:
			break
	var ok: bool = b.enemy_formation_variant == formation and rite.revive_count == 1 - formation and rite.fury_count == formation
	b.queue_free()
	for i in range(8):
		await process_frame
	return ok
