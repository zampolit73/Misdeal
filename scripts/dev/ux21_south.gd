extends "res://scripts/dev/act2_campaign_save_smoke.gd"
## Reuse the transaction fixture, then play the actual first card without a reload.
func _frames(count: int) -> void:
	for n in count:
		await process_frame
		if DisplayServer.get_name() == "headless": RenderingServer.frame_post_draw.emit()

func _shot(label: String) -> void:
	var folder := OS.get_environment("MISDEAL_UX_CAPTURE")
	if folder.is_empty() or DisplayServer.get_name() == "headless": return
	await RenderingServer.frame_post_draw
	_check(root.get_texture().get_image().save_png(folder.path_join(label+".png")) == OK, label)

# Native capture has a real renderer, unlike the inherited headless runner.
func _wait_scene(scene: String) -> bool:
	var transition := root.get_node("SceneTransition")
	var deadline := Time.get_ticks_msec() + 75000
	while Time.get_ticks_msec() < deadline:
		await _frames(1)
		if is_instance_valid(current_scene) and current_scene.scene_file_path == scene and not transition.get("_busy"):
			view = current_scene
			return true
		if DisplayServer.get_name() == "headless": OS.delay_msec(1)
	return _check(false, "scene routing timed out " + scene)

func _run() -> void:
	if not OS.get_user_data_dir().begins_with("/tmp/misdeal-control-"):
		quit(2)
		return
	state = root.get_node("RunState")
	SAVE = load("res://scripts/core/run_save_service.gd")
	MEMORY = load("res://scripts/memory/memory_profile.gd")
	ARCHIVE = load("res://scripts/core/wizard_archive.gd")
	ENTRY = load(ENTRY_PATH)
	CODEC = load("res://scripts/core/act2_campaign_save.gd")
	SAVE.shared = SAVE.new()
	MEMORY.shared = MEMORY.new()
	ARCHIVE.shared = ARCHIVE.new()
	service = SAVE.instance()
	path = "user://ux21_south.json"
	service.path = path
	ARCHIVE.instance().open_profile(path+".archive")
	Engine.time_scale = 3.0
	if not await _start(2):
		quit(1)
		return
	Engine.time_scale = 1.0
	await _frames(48)
	_check(host.route.road_favors_enabled and host.route.market_build_choices_enabled, "campaign benefits survive Continue")
	await _shot("south_table")
	var card: Dictionary = host.route.offered.front()
	var before: int = state.gold
	_check(host._commit_offer(card.id, true), "select with motion")
	await _frames(6)
	await _shot("south_choice")
	await _frames(27)
	if not _check(host.phase=="card", "event presented"):
		quit(1)
		return
	await _shot("south_event")
	var choice: Dictionary = host.route.options(state).filter(func(o): return o.enabled).front()
	_check(host.choose_event(choice.id), "commit event")
	for n in 900:
		if host.phase == "offer": break
		if n == 50: await _shot("south_road")
		await _frames(1)
	var route := host.table_view.get_node_or_null("FateSpreadButton/JourneyThread") as Node
	_check(is_instance_valid(route) and route.count==1 and route.returning, "return to first seal")
	if is_instance_valid(route):
		_check(not route.show_receipt and not route.result.is_empty(), "the top result replaces the floating receipt")
	_check(state.gold == before + int(choice.get("gold",0)) and _read().road.history.size()==1, "one payment")
	await _frames(8)
	await _shot("south_seal")
	await _frames(30)
	await _shot("south_return")
	print("UX21_SOUTH ",checks," checks ",failures," failures")
	_dispose_view()
	await _frames(10)
	OS.delay_msec(250)
	quit(0 if failures==0 else 1)
