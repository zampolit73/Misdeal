extends SceneTree

var failures := 0
var checks := 0

func _initialize() -> void:
	call_deferred("_run")

func _check(condition: bool, label: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		push_error("UX02_FAIL: " + label)

func _wait_scene(path: String) -> bool:
	var deadline := Time.get_ticks_msec() + 15000
	while Time.get_ticks_msec() < deadline:
		if is_instance_valid(current_scene) and current_scene.scene_file_path == path:
			await create_timer(0.6).timeout
			return true
		await process_frame
	return false

func _key(code: Key) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = true
	root.push_input(event, true)
	event = InputEventKey.new()
	event.keycode = code
	root.push_input(event, true)

func _click(point: Vector2) -> void:
	for pressed: bool in [true, false]:
		var event := InputEventMouseButton.new()
		event.position = point
		event.global_position = point
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = pressed
		root.push_input(event, true)

func _save(out: String, name: String) -> void:
	await RenderingServer.frame_post_draw
	_check(root.get_texture().get_image().save_png(out.path_join(name + ".png")) == OK, "capture " + name)

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 2 or not args[0].is_absolute_path() or args[1] not in ["walk", "skip"]:
		quit(1)
		return
	DirAccess.make_dir_recursive_absolute(args[0])
	root.size = Vector2i(1280, 720)
	var state := root.get_node("RunState")
	state.call("reset_run")
	var menu := load("res://scenes/main/main.tscn").instantiate() as Control
	root.add_child(menu)
	current_scene = menu
	await create_timer(0.6).timeout
	(menu.get_node("StartButton") as Button).pressed.emit()
	if not await _wait_scene("res://scenes/intro/intro.tscn"):
		push_error("UX02_FAIL: main did not reach Intro")
		quit(1)
		return
	var intro := current_scene as Control
	var back := intro.get_node("BackButton") as Button
	var back_rect := back.get_global_rect()
	var next := intro.get_node("NextButton") as Button
	var next_rect := next.get_global_rect()
	_check(back.disabled and next.has_focus(), "first frame initial focus and disabled Back")
	if args[1] == "skip":
		_key(KEY_ESCAPE)
	else:
		_key(KEY_LEFT)
		_check(intro.get("frame_index") == 0, "cannot go before first frame")
		await _save(args[0], "frame_01")
		_click(next.get_global_rect().get_center())
		_key(KEY_RIGHT)
		await create_timer(0.5).timeout
		_check(intro.get("frame_index") == 1, "mouse advance and immediate duplicate guard")
		_click(back.get_global_rect().get_center())
		await create_timer(0.5).timeout
		_check(intro.get("frame_index") == 0 and back.disabled, "mouse Back")
		_key(KEY_RIGHT)
		await create_timer(0.5).timeout
		for index in range(1, 6):
			_check(intro.get("frame_index") == index, "ordered frame %d" % index)
			_check(next.text.begins_with("%d/6" % (index + 1)), "progress copy")
			_check(not back.disabled, "Back enabled")
			_check(Rect2(Vector2.ZERO, Vector2(1280, 720)).encloses(next.get_global_rect()), "Next safe area")
			_check(not back.get_global_rect().intersects(next.get_global_rect()), "separate hitboxes")
			_check(back.get_global_rect() == back_rect and next.get_global_rect() == next_rect, "stable navigation on page %d" % (index + 1))
			if index == 3:
				_click(Vector2((back_rect.end.x + next_rect.position.x) / 2.0, back_rect.get_center().y))
				_check(not intro.get("transitioning"), "gap is not a background click")
				_click(back_rect.get_center())
				await create_timer(0.5).timeout
				_check(intro.get("frame_index") == 2, "old Back position goes to page 3")
				_click(next_rect.get_center())
				await create_timer(0.5).timeout
				_check(intro.get("frame_index") == 3, "page 4 restored")
			await _save(args[0], "frame_%02d" % (index + 1))
			if index < 5:
				_key(KEY_RIGHT)
				await create_timer(0.5).timeout
		_check(next.text.contains("Выбрать героя"), "truthful final action")
		_click(next.get_global_rect().get_center())
	if not await _wait_scene("res://scenes/class_select/class_select.tscn"):
		push_error("UX02_FAIL: did not reach actual ClassSelect")
		quit(1)
		return
	_check(not state.call("has_chosen_protagonist"), "hero not committed by Intro")
	await _save(args[0], "class_select")
	print("UX02_RESULT: %d/%d checks, %d failures" % [checks - failures, checks, failures])
	quit(0 if failures == 0 else 1)
