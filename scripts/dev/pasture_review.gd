extends SceneTree
## Native A/B recorder. Run unchanged against base and candidate in separate worktrees.
const BACKDROP := preload("res://scripts/battle/authored_backdrop.gd")
const CARD := "bone_shepherd"
var dst: String
var trace: FileAccess
var frame := 0

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.is_empty() or not args[0].is_absolute_path():
		quit(1)
		return
	dst = args[0]
	if not OS.get_user_data_dir().simplify_path().begins_with(dst.path_join("profile").simplify_path()+"/"):
		quit(1)
		return
	root.size = Vector2i(1280,720)
	trace = FileAccess.open(dst.path_join("fight.jsonl"),FileAccess.WRITE)
	var view := BACKDROP.new()
	view.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	view.size = Vector2(1280,720)
	root.add_child(view)
	view.set_arena_id("graveyard",CARD)
	print("PASTURE plate ",Engine.get_process_frames())
	for f in range(486):
		await RenderingServer.frame_post_draw
		if f in [20,104,214,342]:
			root.get_texture().get_image().save_png(dst.path_join("plate_%d.png"%f))
	view.set_living_paused(true)
	var frozen := view.living_elapsed
	for f in range(6):
		await RenderingServer.frame_post_draw
	if view.living_elapsed != frozen:
		quit(2)
		return
	view.set_living_enabled(false)
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(dst.path_join("static.png"))
	view.queue_free()
	for f in range(5):
		await process_frame
	for formation in [0,1]:
		if not await _fight(formation):
			push_error("PASTURE incomplete fight "+str(formation))
			quit(3)
			return
	trace.close()
	print("PASTURE_PASS")
	quit()

func _fight(formation: int) -> bool:
	seed(713)
	var state := root.get_node("RunState")
	state.reset_run()
	state.choose_protagonist("knight")
	state.active_card_id = CARD
	state.select_encounter("res://resources/encounters/bone_shepherd.tres")
	state.combat_formation_by_card[CARD] = formation
	seed(713)
	var b := (load("res://scenes/battle/battle.tscn") as PackedScene).instantiate() as Control
	root.add_child(b)
	await process_frame
	if not b.combat_audio.enable_qa_recording_clock(60):
		return false
	var plan: Node = b.combat_plan_controller
	plan.PRESETS.apply(plan.plans,"defense")
	var call_state: BoneShepherdWhistleController = b.shepherd_whistle_controller
	var previous := -1
	for f in range(3600):
		await process_frame
		frame = Engine.get_process_frames()
		if f == 42:
			print("PASTURE start ",formation," ",frame)
			plan.start_planned_battle()
		await RenderingServer.frame_post_draw
		var row := [formation,frame,b.combat_live,b.battle_finished,call_state.phase,call_state.warning_count,call_state.rush_count]
		for u: BattleUnit in b.units:
			var target := u.target.visual_role if is_instance_valid(u.target) else ""
			row.append([u.visual_role,u.position.x,u.position.y,u.hp,u.alive,u.frame_state,target])
		trace.store_line(JSON.stringify(row))
		if previous != call_state.phase or f in [23,165,335,425,450,473,497]:
			print("PASTURE phase ",formation," ",frame," ",call_state.phase)
			root.get_texture().get_image().save_png(dst.path_join("fight_%d_%d.png"%[formation,frame]))
		previous = call_state.phase
		if b.battle_finished: break
	print("PASTURE end ",formation," ",frame," warnings ",call_state.warning_count," rushes ",call_state.rush_count," won ",state.last_battle_won)
	var ok: bool = b.enemy_formation_variant==formation and b.battle_finished and call_state.rush_count>0 and state.last_battle_won
	b.queue_free()
	for i in range(8):
		await process_frame
	return ok
