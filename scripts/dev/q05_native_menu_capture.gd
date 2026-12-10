extends SceneTree
## Native UI baseline on the approved main menu; isolated synthetic save fixtures.
## No change to menu layout, art, routing, or player data.
var output: String
var state: Node
var save: GDScript
var fixture: String
var observations: Array[Dictionary] = []
var failures: Array[String] = []

func _initialize() -> void:
	call_deferred("_run")

func _check(ok: bool, message: String) -> bool:
	if not ok:
		failures.append(message)
		push_error("Q05_MENU_FAIL: " + message)
	return ok

func _capture(name: String) -> void:
	await process_frame
	await RenderingServer.frame_post_draw
	var image: Image = root.get_texture().get_image()
	_check(image != null and image.get_size() == Vector2i(1280, 720), name + " native framebuffer")
	if image != null:
		_check(image.save_png(output.path_join(name + ".png")) == OK, name + " capture saved")

func _rect(r: Rect2) -> Array:
	return [r.position.x, r.position.y, r.size.x, r.size.y]

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if not _check(args.size() == 1 and DisplayServer.get_name() != "headless", "native renderer and output folder required"):
		quit(1)
		return
	output = args[0]
	DirAccess.make_dir_recursive_absolute(output)
	root.size = Vector2i(1280, 720)
	state = root.get_node("RunState")
	save = load("res://scripts/core/run_save_service.gd")
	save.shared = save.new()
	load("res://scripts/memory/memory_profile.gd").shared = load("res://scripts/memory/memory_profile.gd").new()
	load("res://scripts/core/wizard_archive.gd").shared = load("res://scripts/core/wizard_archive.gd").new()
	fixture = output.path_join("qa_menu_fixture.json")
	save.shared.path = fixture
	for kind: String in ["empty", "resume_ranger", "corrupt"]:
		if FileAccess.file_exists(fixture):
			DirAccess.remove_absolute(fixture)
		state.reset_run()
		if kind == "resume_ranger":
			if not _check(state.choose_protagonist("ranger"), "ranger fixture selected"):
				quit(1)
				return
			if not _check(save.shared.write_slot(state), "valid isolated table checkpoint"):
				quit(1)
				return
		elif kind == "corrupt":
			var file := FileAccess.open(fixture, FileAccess.WRITE)
			if not _check(file != null, "corrupt fixture created"):
				quit(1)
				return
			file.store_string("Q05 deliberately invalid synthetic save")
			file.close()
		var before := FileAccess.get_sha256(fixture) if FileAccess.file_exists(fixture) else ""
		var menu: Control = load("res://scenes/main/main.tscn").instantiate()
		root.add_child(menu)
		current_scene = menu
		await create_timer(0.75).timeout
		var start: Button = menu.get_node("StartButton")
		var resume: Button = menu.get_node("ContinueButton")
		var status: Label = menu.get_node("Status")
		var focus := root.gui_get_focus_owner()
		_check(resume.disabled == (kind != "resume_ranger"), kind + " genuine continue eligibility")
		_check(is_instance_valid(focus), kind + " focus present")
		if kind == "corrupt":
			_check(not status.text.is_empty(), "corrupt save feedback visible")
		var buttons: Array = []
		var rects: Array[Rect2] = []
		for button: Button in [start, resume, menu.get_node("WizardArchiveButton"), menu.get_node("ExitButton")]:
			var bounds := button.get_global_rect()
			_check(Rect2(0, 0, 1280, 720).encloses(bounds), kind + " button inside viewport " + String(button.name))
			for existing: Rect2 in rects:
				_check(not existing.intersects(bounds), kind + " button bounds do not overlap")
			rects.append(bounds)
			buttons.append({"name":String(button.name),"text":button.text,"rect":_rect(bounds),"disabled":button.disabled,"focused":button.has_focus(),"focus_next":String(button.focus_next),"focus_previous":String(button.focus_previous)})
		var status_bounds := status.get_global_rect()
		_check(Rect2(0,0,1280,720).encloses(status_bounds), kind + " status inside viewport")
		observations.append({"state":kind,"buttons":buttons,"initial_focus":String(focus.name) if is_instance_valid(focus) else "","status":status.text,"status_rect":_rect(status_bounds),"status_lines":status.get_line_count(),"status_visible_lines":status.get_visible_line_count(),"tagline":menu.get_node("Tagline").text})
		await _capture(kind)
		if kind == "resume_ranger":
			# Open the real destructive-action confirmation, never accept it.
			start.pressed.emit()
			await create_timer(0.65).timeout
			_check(menu.get_node_or_null("SystemDialog") != null, "real new-game confirmation exists")
			await _capture("resume_new_game_confirm")
		var after := FileAccess.get_sha256(fixture) if FileAccess.file_exists(fixture) else ""
		_check(before == after, kind + " save not modified by menu or opening confirmation")
		current_scene = null
		menu.free()
		await process_frame
	if FileAccess.file_exists(fixture):
		DirAccess.remove_absolute(fixture)
	save.shared.path = ""
	var report := FileAccess.open(output.path_join("observations.json"), FileAccess.WRITE)
	if report == null:
		quit(1)
		return
	report.store_string(JSON.stringify({"scope":"native menu baseline; isolated fixture only","observations":observations,"failures":failures},"\t"))
	report.close()
	if failures.is_empty():
		print("Q05_MENU_CAPTURE_PASS")
	quit(0 if failures.is_empty() else 1)
