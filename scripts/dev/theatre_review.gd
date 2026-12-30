extends SceneTree
## Native A/B recorder. Run unchanged against base and candidate in separate worktrees.
const BACKDROP := preload("res://scripts/battle/authored_backdrop.gd")
const CARD := "threadbare_theatre"
var dst: String
var trace: FileAccess
var frame := 0
var last_event := -1000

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
	var plate := BACKDROP.new()
	plate.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	plate.size = Vector2(1280,720)
	root.add_child(plate)
	plate.set_arena_id(CARD,CARD)
	for i in range(320):
		await RenderingServer.frame_post_draw
		if i in [18,89,158,223,307]:
			root.get_texture().get_image().save_png(dst.path_join("hall_%d.png"%i))
	plate.set_living_paused(true)
	for i in range(8):
		await RenderingServer.frame_post_draw
		if i in [1,7]:
			root.get_texture().get_image().save_png(dst.path_join("pause_%d.png"%i))
	plate.set_living_enabled(false)
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(dst.path_join("static.png"))
	plate.queue_free()
	for i in range(5):
		await process_frame
	if not await _fight(0) or not await _fight(1):
		push_error("STAGE incomplete fight")
		quit(3)
		return
	trace.close()
	print("STAGE_PASS")
	quit()

func _fight(formation: int) -> bool:
	seed(713)
	var state := root.get_node("RunState")
	state.reset_run()
	state.choose_protagonist("ranger")
	state.recruit_companion("knight", "Theatre visibility")
	state.recruit_companion("mage", "Theatre visibility")
	state.active_card_id = "jack"
	state.gold = maxi(state.gold, state.JACK_RESCUE_PRICE)
	if not state.resolve_jack_event("recruited") or not state.has_jack_companion():
		return false
	state.active_card_id = CARD
	state.select_encounter("res://resources/encounters/threadbare_theatre.tres")
	state.combat_formation_by_card[CARD] = formation
	seed(713)
	var b := (load("res://scenes/battle/battle.tscn") as PackedScene).instantiate() as Control
	root.add_child(b)
	await process_frame
	if not b.combat_audio.enable_qa_recording_clock(60):
		return false
	var plan: Node = b.combat_plan_controller
	plan.PRESETS.apply(plan.plans,"assault")
	if b.units.size() != 7:
		return false
	var ropes: ThreadTetherController = b.thread_tether_controller
	if ropes == null:
		return false
	var last := [-1,-1,-1]
	last_event = -1000
	for f in range(4200):
		await process_frame
		frame = Engine.get_process_frames()
		if f == 144:
			print("STAGE start ",formation," ",frame)
			plan.start_planned_battle()
		await RenderingServer.frame_post_draw
		var row := [formation,frame,b.combat_live,b.battle_finished]
		for u: BattleUnit in b.units:
			var target := u.target.visual_role if is_instance_valid(u.target) else ""
			row.append([u.visual_role,u.position.x,u.position.y,u.hp,u.alive,u.frame_state,target])
		var counts := [ropes.connections_made, ropes.connections_broken, ropes.master_death_breaks]
		if counts != last:
			last_event = frame
			last = counts
			print("STAGE links ",formation," ",frame," ",counts)
		row.append([b._jack_occlusion.ratio, b._jack_occlusion.active, counts,
			ropes.is_linked(ropes.marionettes[0]),ropes.is_linked(ropes.marionettes[1]),
			ropes.marionettes[0].damage_taken_multiplier,ropes.marionettes[1].damage_taken_multiplier])
		trace.store_line(JSON.stringify(row))
		if f in [26,103,145,198,220,245,307,386,490] or frame-last_event in [0,8,19,45] or f % 330 == 310:
			print("STAGE phase ",formation," ",frame," ")
			root.get_texture().get_image().save_png(dst.path_join("fight_%d_%d.png"%[formation,frame]))
		if b.battle_finished: break
	print("STAGE end ",formation," ",frame," won ",state.last_battle_won)
	var ok: bool = b.enemy_formation_variant==formation and b.battle_finished and state.has_jack_companion()
	b.queue_free()
	for i in range(8):
		await process_frame
	return ok
