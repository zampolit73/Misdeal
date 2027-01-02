extends "res://scripts/dev/battle_hybrid_check.gd"

func _record(tag: String, frames: int, plan: Node = null) -> void:
	for i in frames:
		await RenderingServer.frame_post_draw
		if i == 0:
			print("SHOT ", tag, " ", Engine.get_frames_drawn(), " ", frames)
		var img := root.get_texture().get_image()
		_check(img.save_png("/tmp/%s%03d.png" % [tag, i]) == OK, tag)
		await process_frame
		if plan != null and i in [34,61]:
			var button: Button = plan.ui.quick_buttons.values()[1] if i == 34 else plan.ui.start_button
			var motion := InputEventMouseMotion.new()
			motion.position = button.get_global_transform_with_canvas() * (button.size * 0.5)
			root.push_input(motion, true)
		if plan != null and i == 74:
			for down in [true, false]:
				var click := InputEventMouseButton.new()
				click.button_index = MOUSE_BUTTON_LEFT
				click.position = plan.ui.start_button.get_global_rect().get_center()
				click.global_position = click.position
				click.pressed = down
				root.push_input(click, true)

func _exercise(battle: Control, _roles: Array) -> void:
	await _wait(2)
	await _record("battle", 100, battle.combat_plan_controller)
	_check(battle.combat_started, "actual button")

func _run() -> void:
	if not OS.get_user_data_dir().simplify_path().begins_with("/tmp/"):
		quit(2)
		return
	native = true
	for path in ["core/run_save_service", "core/wizard_archive", "memory/memory_profile"]:
		var service := load("res://scripts/%s.gd" % path) as GDScript
		service.shared = service.new()
	state = root.get_node("RunState")
	var route: Script = load("res://scripts/core/act2_southern_road_run.gd")
	var south := OS.get_environment("ACT") == "2"
	if south:
		for card in route.CATALOG.data:
			if card.id == "act2_watchtower_whistle":
				await _case(card.id,card)
	else:
		await _case("grave_bell")
	var motion := InputEventMouseMotion.new()
	motion.position = Vector2(33,410)
	root.push_input(motion, true)
	state.reset_run()
	state.choose_protagonist("knight")
	state.gold = 40
	for role in ["ranger","mage"]:
		state.recruit_companion(role, "Road")
	var host: Node
	if south:
		var deck: Control = load(ROAD).instantiate()
		host = deck
		root.add_child(deck)
		deck.route.setup(4201)
		for card in route.CATALOG.data:
			if card.id == "act2_southern_ruts":
				deck.route.active = card
				deck._show_card()
				await _wait(3)
				_check(deck.choose_event("guide") and deck.phase == "travel", "ruts travel " + deck.phase)
				await _record("road", 145)
	else:
		var view: CanvasLayer = load("res://scenes/travel/travel_transition.tscn").instantiate()
		host = view
		view.context = preload("res://scripts/travel/travel_catalog.gd").context_for("rattling_bridge", "careful", TRIO, state.get_card("rattling_bridge").wizard_line, false, {"visual_action":"careful","jack_companion":true})
		view.use_cinematic_v5 = true
		root.add_child(view)
		_check(view.available and view._near_bridge_caption(), "bridge")
		print("BRIDGE ", view.duration(), " ", view.context)
		await _record("road", mini(155, int(view.duration() * 24) - 3))
	for player in host.find_children("*", "AudioStreamPlayer", true, false):
		player.stop()
		player.stream = null
	host.queue_free()
	await _wait(3)
	await root.get_node("SoundDirector").release_for_exit()
	OS.delay_msec(240)
	await process_frame
	print("CAPTURE_END ", failed)
	quit(1 if failed else 0)
