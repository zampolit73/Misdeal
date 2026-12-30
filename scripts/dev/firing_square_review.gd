extends SceneTree
## Native A/B recorder. Run unchanged against base and candidate in separate worktrees.
const BACKDROP := preload("res://scripts/battle/authored_backdrop.gd")
const CARD := "firing_square"
var dst: String
var trace: FileAccess
var shots := [0,0]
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
	view.set_arena_id(CARD,CARD)
	print("SQUARE plate ",Engine.get_process_frames())
	for f in range(384):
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
			push_error("SQUARE incomplete fight "+str(formation))
			quit(3)
			return
	trace.close()
	print("SQUARE_PASS")
	quit()

func _hit(actor: BattleUnit, victim: BattleUnit) -> void:
	if actor.visual_role == "bone_archer":
		shots[int(actor.position.x >= 640.0)] += 1
		print("SQUARE shot ",frame," ",actor.position.x," ",victim.visual_role)
	trace.store_line(JSON.stringify(["attack",frame,actor.visual_role,actor.position.x,victim.visual_role]))

func _fight(formation: int) -> bool:
	seed(713)
	var state := root.get_node("RunState")
	state.reset_run()
	state.choose_protagonist("knight")
	state.recruit_companion("ranger","D383 F6 crossfire pilot")
	state.recruit_companion("mage","D383 F6 crossfire pilot")
	state.active_card_id = CARD
	state.select_encounter("res://resources/encounters/firing_square.tres")
	state.combat_formation_by_card[CARD] = formation
	seed(713)
	var b := (load("res://scenes/battle/battle.tscn") as PackedScene).instantiate() as Control
	root.add_child(b)
	await process_frame
	if not b.combat_audio.enable_qa_recording_clock(60):
		return false
	var plan: Node = b.combat_plan_controller
	plan.PRESETS.apply(plan.plans,"assault")
	var wait := 0
	var tail := 0
	shots = [0,0]
	for f in range(2400):
		await process_frame
		frame = Engine.get_process_frames()
		for u: BattleUnit in b.units:
			if not u.diagnostic_attack.is_connected(_hit):
				u.diagnostic_attack.connect(_hit)
		if b.wave_intermission:
			wait += 1
		if f == 36 or (wait == 48 and b.wave_intermission):
			print("SQUARE start ",formation," ",frame)
			if plan.editable():
				plan.start_planned_battle()
			else:
				b.fight_button.pressed.emit()
		await RenderingServer.frame_post_draw
		var row := [formation,frame,b.battle_wave_index,b.wave_intermission,b.combat_live,b.battle_finished]
		for u: BattleUnit in b.units:
			row.append([u.visual_role,u.position.x,u.position.y,u.hp,u.alive,u.frame_state])
		trace.store_line(JSON.stringify(row))
		if f==260 or (b.battle_wave_index==2 and f%210==0 and tail==0):
			root.get_texture().get_image().save_png(dst.path_join("fight_%d_%d.png"%[formation,f]))
		if b.battle_finished:
			tail+=1
			if tail>=40: break
	print("SQUARE end ",formation," ",frame," ",shots," won ",state.last_battle_won)
	var ok: bool = b.enemy_formation_variant==formation and b.battle_wave_index==2 and b.battle_finished and shots[1]>0
	b.queue_free()
	for i in range(8):
		await process_frame
	return ok
