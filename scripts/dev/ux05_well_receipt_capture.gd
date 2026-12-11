extends SceneTree

var checks := 0
var failures := 0

func _initialize() -> void:
	call_deferred("_run")

func _check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("UX05_FAIL: " + label)

func _capture(out: String, name: String) -> void:
	await RenderingServer.frame_post_draw
	_check(root.get_texture().get_image().save_png(out.path_join(name + ".png")) == OK, "capture " + name)

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 1 or not args[0].is_absolute_path():
		quit(1)
		return
	DirAccess.make_dir_recursive_absolute(args[0])
	root.size = Vector2i(1280, 720)
	var state := root.get_node("RunState")
	state.call("reset_run")
	state.call("choose_protagonist", "knight")
	state.set("gold", 25)
	# Match existing event fixture adapters: explicit typed offer before choice.
	var offers: Array[String] = ["whispering_well"]
	state.set("current_offer_ids", offers)
	if not state.call("choose_card", "whispering_well"):
		push_error("UX05_FAIL: typed fixture choice")
		quit(1)
		return
	var well := load("res://scenes/event/whispering_well.tscn").instantiate() as Control
	root.add_child(well)
	current_scene = well
	await create_timer(0.6).timeout
	var proceed := well.get_node("ContinueButton") as Button
	var pay := well.get_node("Choices/PayCoin") as Button
	_check(not proceed.visible and not pay.disabled, "before choice")
	await _capture(args[0], "before")
	pay.pressed.emit()
	pay.pressed.emit()
	await create_timer(2.0).timeout
	_check(current_scene == well, "receipt remains until explicit Continue")
	_check(state.get("gold") == 0 and state.get("party_roles").has("mage"), "one payment, actual companion")
	_check(state.get("cards_resolved") == 1 and state.get("active_card_id") == "", "resolved before Continue")
	_check(proceed.visible and not proceed.disabled and proceed.has_focus(), "Continue available and focused")
	var result := well.get_node("Result") as Label
	_check(result.visible and result.text.contains("Теперь он идёт с вами"), "real result")
	print("UX05_RECEIPT_LAYOUT: lines=%d visible=%d font=%d rect=%s" % [result.get_line_count(), result.get_visible_line_count(), result.get_theme_font_size("font_size"), result.get_global_rect()])
	_check(result.get_visible_line_count() == result.get_line_count(), "result fits")
	_check(result.get_global_rect().end.y <= 710 and result.get_global_rect().position.y >= 623, "receipt stays in safe footer")
	_check(result.get_theme_font_size("font_size") >= 13, "receipt readable font floor")
	_check(not result.get_global_rect().intersects(proceed.get_global_rect()), "no overlap")
	await _capture(args[0], "receipt")
	proceed.pressed.emit()
	proceed.pressed.emit()
	var deadline := Time.get_ticks_msec() + 20000
	while Time.get_ticks_msec() < deadline and (current_scene == well or current_scene == null or current_scene.scene_file_path != "res://scenes/table/table.tscn"):
		await process_frame
	_check(current_scene != null and current_scene.scene_file_path == "res://scenes/table/table.tscn", "actual Table after Travel")
	_check(state.get("gold") == 0 and state.get("cards_resolved") == 1, "Continue navigation only")
	if current_scene != null and current_scene.scene_file_path == "res://scenes/table/table.tscn":
		await create_timer(1.0).timeout
		await _capture(args[0], "table")
	print("UX05_RESULT: %d/%d checks, %d failures" % [checks - failures, checks, failures])
	quit(0 if failures == 0 else 1)
