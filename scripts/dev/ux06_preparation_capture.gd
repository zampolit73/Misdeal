extends SceneTree

var checks := 0
var failures := 0

func _initialize() -> void:
	call_deferred("_run")

func _check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("UX06_FAIL: " + label)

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
	state.call("select_encounter", "res://resources/encounters/bone_patrol.tres")
	var battle := load("res://scenes/battle/battle.tscn").instantiate() as Control
	root.add_child(battle)
	current_scene = battle
	await create_timer(0.8).timeout
	var driver: Node = battle.get("combat_plan_controller")
	if driver == null:
		push_error("UX06_FAIL: no planner")
		quit(1)
		return
	var ui = driver.ui
	ui.show_overview()
	await process_frame
	_check(ui.board_hint.text == "Измени приказ или сразу начни бой.", "default visible advice")
	_check(ui.board_hint.tooltip_text.contains("автоматически"), "autobattle explanation")
	_check(ui.start_button.tooltip_text.contains("текущим планом"), "truthful start tooltip")
	_check(ui.board_hint.get_theme_font("font").get_string_size(ui.board_hint.text, HORIZONTAL_ALIGNMENT_LEFT, -1, ui.board_hint.get_theme_font_size("font_size")).x <= 401.0, "fits even narrow ribbon")
	_check(driver.plans.knight.orders.size() == 1 and driver.plans.knight.orders[0].tactic == "assault", "default order unchanged")
	await _capture(args[0], "overview")
	ui.select_order("knight", 0)
	await process_frame
	_check(ui.detail.visible and not ui.overview.visible, "open individual order")
	await _capture(args[0], "edit")
	ui.close_detail()
	await process_frame
	_check(ui.overview.visible and ui.board_hint.text == "Измени приказ или сразу начни бой.", "return to overview")
	driver.show_setup()
	_check(ui.board_hint.text == ui.fallback_message, "reset notice wins")
	_check(not battle.get("combat_started"), "no unintended combat")
	print("UX06_RESULT: %d/%d checks, %d failures" % [checks - failures, checks, failures])
	quit(0 if failures == 0 else 1)
