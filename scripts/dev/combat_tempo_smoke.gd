extends SceneTree
## --fixed-fps 60, separate profile, optional native screenshots in the output folder.
var out := ""
var failed := false

func _initialize() -> void:
	_run.call_deferred()

func _check(ok: bool, label: String) -> void:
	if not ok:
		push_error("TEMPO_FAIL " + label)
		failed = true

func _click(button: Button) -> void:
	var rect := button.get_global_rect()
	_check(Rect2(0, 0, 1280, 720).encloses(rect) and rect.size.y >= 44, "touch bounds")
	for down in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.position = rect.get_center()
		event.global_position = event.position
		event.pressed = down
		root.push_input(event, true)

func _capture(id: String) -> void:
	if DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		_check(root.get_texture().get_image().save_png(out.path_join(id + ".png")) == OK, id)
		# Take all frame counts at the same boundary, before node processing.
		await process_frame

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 1 or not args[0].is_absolute_path() or not OS.get_user_data_dir().simplify_path().begins_with(args[0].path_join("profile").simplify_path() + "/"):
		quit(2)
		return
	out = args[0]
	var state := root.get_node("RunState")
	for card in ["iron_wall", "grave_crossfire"]:
		if card == "grave_crossfire" and DisplayServer.get_name() != "headless":
			root.size = Vector2i(960, 540)
			await process_frame
		state.reset_run()
		state.choose_protagonist("ranger")
		state.active_card_id = card
		state.select_encounter("res://resources/encounters/%s.tres" % card)
		state.combat_formation_by_card[card] = 0
		seed(713)
		var battle: Control = load("res://scenes/battle/battle.tscn").instantiate()
		root.add_child(battle)
		await process_frame
		var clock: Node = battle.tempo
		var ui: CanvasLayer = clock.selector
		_check(not ui.visible, "hidden during preparation")
		var expected := 0 if card == "iron_wall" else 2
		_check(clock.speed_index == expected and ui.buttons[expected].button_pressed, "session choice")
		var plan: Node = battle.combat_plan_controller
		plan.PRESETS.apply(plan.plans, "assault")
		plan.start_planned_battle()
		var seen := 0
		var switches := false
		var rest := -1
		for i in 3600:
			await process_frame
			if battle.battle_finished:
				break
			if battle.wave_intermission:
				_check(not ui.visible and not clock.active, "reset at intermission")
				if rest == -1:
					rest = i
				if i == rest + 60:
					plan.start_planned_battle()
			if not battle.combat_live:
				continue
			if battle.battle_wave_index != seen:
				seen = battle.battle_wave_index
				_check(ui.visible and clock.active and not clock.engaged, "fresh approach")
				_check(clock.speed_index == expected and clock.rate() == 1.0, "opening rate")
				await process_frame
				_click(ui.buttons[1])
				_check(clock.speed_index == 1 and clock.rate() == 1.0, "untouched closing speed")
				_click(ui.buttons[expected])
			if not clock.engaged or switches:
				continue
			switches = true
			await _capture(card + "_first")
			for index in [0, 1, 2]:
				_click(ui.buttons[index])
				_check(clock.speed_index == index and ui.buttons[index].button_pressed, "click " + str(index))
				var before: int = clock.ticks
				for frame in 40:
					await process_frame
				_check(clock.ticks - before == [26, 39, 52][index], "40-frame budget %d, got %d" % [index, clock.ticks - before])
				_check(Engine.time_scale == 1.0, "no global scaling")
				if index == 1:
					await _capture(card + "_switch")
					paused = true
					before = clock.ticks
					for frame in 10:
						await process_frame
					_check(clock.ticks == before, "pause")
					paused = false
			expected = 2
		_check(battle.battle_finished and switches, "finished " + card)
		_check(not ui.visible and not clock.active and battle.is_processing(), "released scene")
		_check(seen == (2 if card == "iron_wall" else 1), "wave count")
		battle.queue_free()
		await process_frame
		await process_frame
	await root.get_node("SoundDirector").release_for_exit()
	# In fixed-fps runs the real audio mixer can outlive a freed battle.
	var settle_until := Time.get_ticks_msec() + 400
	while Time.get_ticks_msec() < settle_until:
		await process_frame
	if not failed:
		print("TEMPO_SMOKE_PASS clicks, pause, speed budgets, waves, next battle, result")
	quit(1 if failed else 0)
