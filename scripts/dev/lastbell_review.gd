extends SceneTree
## Native A/B recorder. Run unchanged against base and candidate in separate worktrees.
const BACKDROP := preload("res://scripts/battle/authored_backdrop.gd")
const CARD := "last_bell"
var dst: String
var trace: FileAccess
var frame := 0
var last_heal := -1000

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
		push_error("BELL incomplete fight")
		quit(3)
		return
	trace.close()
	print("BELL_PASS")
	quit()

func _fight(formation: int) -> bool:
	seed(713)
	var state := root.get_node("RunState")
	state.reset_run()
	state.choose_protagonist("knight")
	state.recruit_companion("ranger", "Last Bell visibility")
	state.recruit_companion("mage", "Last Bell visibility")
	state.active_card_id = "jack"
	state.gold = maxi(state.gold, state.JACK_RESCUE_PRICE)
	if not state.resolve_jack_event("recruited") or not state.has_jack_companion():
		return false
	state.active_card_id = CARD
	state.select_encounter("res://resources/encounters/last_bell.tres")
	state.combat_formation_by_card[CARD] = formation
	seed(713)
	var b := (load("res://scenes/battle/battle.tscn") as PackedScene).instantiate() as Control
	root.add_child(b)
	await process_frame
	if not b.combat_audio.enable_qa_recording_clock(60):
		return false
	var plan: Node = b.combat_plan_controller
	plan.PRESETS.apply(plan.plans,"assault")
	if b.units.size() != 8:
		return false
	for actor: BattleUnit in b.units:
		if actor.visual_role == "grave_bellkeeper":
			actor.diagnostic_heal.connect(_heal.bind(formation))
	last_heal = -1000
	for f in range(4200):
		await process_frame
		frame = Engine.get_process_frames()
		if f == 144:
			print("BELL start ",formation," ",frame)
			plan.start_planned_battle()
		await RenderingServer.frame_post_draw
		var row := [formation,frame,b.combat_live,b.battle_finished]
		for u: BattleUnit in b.units:
			var target := u.target.visual_role if is_instance_valid(u.target) else ""
			row.append([u.visual_role,u.position.x,u.position.y,u.hp,u.alive,u.frame_state,target])
		row.append([b._jack_occlusion.ratio, b._jack_occlusion.active])
		trace.store_line(JSON.stringify(row))
		if f in [26,103,145,198,220,245,307,386,490] or frame-last_heal in [0,19,45] or f % 330 == 310:
			print("BELL phase ",formation," ",frame," ")
			root.get_texture().get_image().save_png(dst.path_join("fight_%d_%d.png"%[formation,frame]))
		if b.battle_finished: break
	print("BELL end ",formation," ",frame," won ",state.last_battle_won)
	var ok: bool = b.enemy_formation_variant==formation and b.battle_finished and state.has_jack_companion()
	b.queue_free()
	for i in range(8):
		await process_frame
	return ok

func _heal(healer: BattleUnit, recipient: BattleUnit, amount: float, slot: int) -> void:
	last_heal = Engine.get_process_frames()
	print("BELL heal ",slot," ",last_heal," ",healer.get_index()," ",recipient.get_index()," ",amount)
