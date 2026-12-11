extends "res://scripts/dev/act1_control_run.gd"
## Short native player journey, reusing real campaign choices and outcomes.
## Button signals, not simulated hardware pointer input.
var output := ""
var captures: Array[String] = []
var capture_failed := false
var returned := false

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 5 or not args[4].is_absolute_path() or DisplayServer.get_name() == "headless":
		push_error("UX_CYCLE_FAIL: requires graphical Godot and output argument")
		quit(2)
		return
	output = args[4]
	DirAccess.make_dir_recursive_absolute(output)
	root.size = Vector2i(1280, 720)
	await super._run()

func _capture_frame(name: String) -> void:
	if name in captures:
		return
	# Observe the last rendered viewport, never a mock-up.
	var image := root.get_texture().get_image()
	if image == null or image.get_width() != 1280 or image.get_height() != 720 or image.save_png(output.path_join(name + ".png")) != OK:
		capture_failed = true
		push_error("UX_CYCLE_FAIL: capture " + name)
		return
	captures.append(name)
	_log("native_frame", {"name": name})

func _click(button: Variant, kind: String, data: Dictionary = {}) -> bool:
	if not is_instance_valid(button) or not button is Button or not button.is_visible_in_tree() or button.disabled or total_frames - action_frame < 20:
		return false
	match kind:
		"new_game": _capture_frame("01_menu")
		"intro_skip": _capture_frame("02_intro")
		"confirm_hero": _capture_frame("03_hero")
		"deal": _capture_frame("04_table")
		"event_choice", "well_choice": _capture_frame("05_event")
		"event_continue", "well_continue": _capture_frame("06_event_receipt")
		"battle_start": _capture_frame("07_planning")
		"battle_continue": _capture_frame("09_victory")
		"reward": _capture_frame("10_reward_" + str(data.get("mode", "unknown")))
		"reward_receipt": _capture_frame("11_relic_receipt")
	return super._click(button, kind, data)

func _control_scene_action(scene: Node, path: String) -> bool:
	if path == "battle" and scene.combat_live and not scene.battle_finished and scene.combat_elapsed > 0.5:
		_capture_frame("08_combat")
	if path == "table" and wins > 0 and scene.can_open_table_modal():
		# Stop before another choice: real victory already recorded, reward
		# resolved, next deal enabled. No artificial HP, gold or offer writes.
		if not returned:
			returned = true
			_capture_frame("12_return")
			var save := load("res://scripts/core/run_save_service.gd").instance()
			var disk: Dictionary = save.read_slot(state)
			var same := not disk.is_empty() and disk.state.cards_resolved == state.cards_resolved and disk.state.gold == state.gold and disk.state.hero_upgrade_ids == state.hero_upgrade_ids and disk.state.artifact_ids == state.artifact_ids
			var expected := ["01_menu", "02_intro", "03_hero", "04_table", "07_planning", "08_combat", "09_victory", "12_return"]
			var complete := not capture_failed and same and state.active_card_id.is_empty() and not state.run_failed and wins == 1
			for name in expected:
				complete = complete and name in captures
			complete = complete and captures.any(func(name): return name.begins_with("10_reward_"))
			_log("ux_cycle", {"complete": complete, "frames": captures, "save_matches": same, "wins": wins, "state": _snapshot()})
			print("UX_CYCLE_RESULT: " + ("PASS" if complete else "FAIL"))
			quit(0 if complete else 1)
		return true
	if total_frames > 18000:
		push_error("UX_CYCLE_FAIL: bounded first victory not reached")
		quit(1)
		return true
	return false
