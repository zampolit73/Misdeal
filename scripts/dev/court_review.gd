extends SceneTree
## Native comparison recorder. Use isolated data and the same script on both revisions.
const BACKDROP := preload("res://scripts/battle/authored_backdrop.gd")
const HUB := "res://scenes/dev/qa_hub.tscn"
const FIXTURE := preload("res://scripts/dev/court_redirect133_fixture.gd")
const CARD := "court_of_the_mute"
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
	view.set_arena_id(CARD,CARD)
	print("COURT plate ",Engine.get_process_frames())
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
	change_scene_to_file(HUB)
	var hub:=await _wait_hub()
	if not is_instance_valid(hub):
		quit(3)
		return
	var session: Node=hub.session
	for key: String in FIXTURE.CASES:
		_search(hub,"court133")
		if not _choose(hub,"court133:"+key):
			quit(4)
			return
		hub._launch.pressed.emit()
		var b:=await _wait_fixture(key)
		if not is_instance_valid(b) or not await _fight(b,key):
			push_error("COURT failed "+key)
			quit(5)
			return
		_key(session,KEY_F10)
		hub=await _wait_hub()
		if not is_instance_valid(hub):
			quit(6)
			return
	trace.close()
	print("COURT_REVIEW_PASS")
	quit()

func _wait_hub() -> Node:
	for i in range(300):
		await process_frame
		if is_instance_valid(current_scene) and current_scene.scene_file_path==HUB and is_instance_valid(current_scene.session):
			return current_scene
	return null

func _wait_fixture(key: String) -> Control:
	for i in range(300):
		await process_frame
		if is_instance_valid(current_scene) and current_scene.has_node("CourtRedirect133Fixture"):
			var helper: Node = current_scene.get_node("CourtRedirect133Fixture")
			if helper.case_id==key:
				return current_scene as Control
	return null

func _key(session: Node, code: Key) -> void:
	var event := InputEventKey.new()
	event.keycode=code
	event.pressed=true
	session._input(event)

func _search(hub: Node, query: String) -> void:
	hub._search.text=query
	hub._search.text_changed.emit(query)

func _choose(hub: Node, id: String) -> bool:
	for i in range(hub._entries.size()):
		if hub._entries[i].id==id:
			var button: Button=hub._list.get_node_or_null("Scene"+str(i))
			if not is_instance_valid(button):
				return false
			button.pressed.emit()
			return true
	return false

func _fight(b: Control, key: String) -> bool:
	if not b.combat_audio.enable_qa_recording_clock(60):
		return false
	var court: CourtVerdictController=b.court_verdict_controller
	print("COURT plan ",key," ",Engine.get_process_frames())
	for i in range(60):
		await process_frame
	var old := {}
	var old_phase := court.phase
	var strict := 0
	var retained := 0
	print("COURT start ",key," ",Engine.get_process_frames())
	b.combat_plan_controller.ui.start_button.pressed.emit()
	for i in range(3600):
		await process_frame
		if not is_instance_valid(b): break
		frame = Engine.get_process_frames()
		# Sample the phase, seal and both targets on the same rendered frame.
		await RenderingServer.frame_post_draw
		var mark: BattleUnit=court.marked_hero
		if court.phase=="active" and old_phase=="warning" and is_instance_valid(mark) and mark.alive:
			for guard: BattleUnit in court.bailiffs:
				var before: BattleUnit=old.get(guard.get_instance_id()) as BattleUnit
				if guard.alive and is_instance_valid(before) and before.alive and before.visual_role=="mage" and guard.target==mark:
					if mark.visual_role=="knight":
						strict+=1
					elif before==mark:
						retained+=1
		old.clear()
		for guard: BattleUnit in court.bailiffs:
			if guard.alive and is_instance_valid(guard.target) and guard.target.alive:
				old[guard.get_instance_id()]=guard.target
		var role := mark.visual_role if is_instance_valid(mark) else ""
		if old_phase!=court.phase:
			print("COURT phase ",key," ",frame," ",court.phase," ",role," redirected ",court.bailiff_redirects)
		if old_phase!=court.phase or i in [30,120,162,205,246,330]:
			root.get_texture().get_image().save_png(dst.path_join("%s_%d.png"%[key,frame]))
		var row := [key,frame,b.battle_wave_index,court.phase,role,court.bailiff_redirects,b.battle_finished]
		for u: BattleUnit in b.units:
			var target_role := u.target.visual_role if is_instance_valid(u.target) else ""
			row.append([u.visual_role,u.position.x,u.position.y,u.hp,u.alive,u.frame_state,target_role])
		trace.store_line(JSON.stringify(row))
		old_phase=court.phase
		if b.battle_finished: break
	print("COURT end ",key," ",frame," strict ",strict," retained ",retained)
	var expected := 2 if key=="positive" else 0
	return is_instance_valid(b) and b.battle_finished and root.get_node("RunState").last_battle_won and retained==2-expected and strict==expected and court.bailiff_redirects==expected
