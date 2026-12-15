extends "res://scripts/dev/armory_link_audit.gd"
## Replay K through the F6 launcher. The input that reveals the panel must
## never activate the return button, even at its eventual screen position.

func _expects_link(candidate: String) -> bool:
	return candidate == "k"

func _send(mode: String, point: Vector2 = Vector2.ZERO) -> void:
	for down in [true, false]:
		var event: InputEvent
		match mode:
			"click":
				event = InputEventMouseButton.new()
				event.button_index = MOUSE_BUTTON_LEFT
				event.button_mask = MOUSE_BUTTON_MASK_LEFT if down else 0
				event.global_position = point
				event.position = point
			"touch":
				event = InputEventScreenTouch.new()
				event.index = 0
				event.position = point
			_:
				event = InputEventKey.new()
				event.keycode = KEY_F9 if mode == "restart" else KEY_SPACE
		event.pressed = down
		root.push_input(event, true)
		await _frame()

func _test_case(mode: String) -> void:
	var battle := await _open_trial("k", 0, ["knight"])
	if not is_instance_valid(battle):
		return
	var layer: CanvasLayer = battle.get_node("ResultOverlay")
	battle.combat_plan_controller.start_planned_battle()
	if mode == "defeat":
		battle._finish_battle(false)
		await _frame()
		_check(battle.battle_finished and not battle.ending and layer.visible and not state.last_battle_won, "immediate defeat")
		_check(battle.last_deal_refuse_button.is_visible_in_tree(), "defeat actions available")
		await _back()
		return

	var dt := battle.get_process_delta_time()
	for i in ceili(20.0/dt):
		await _frame()
		if battle.battle_finished:
			break
	_check(battle.battle_finished and state.last_battle_won and battle.ending and not layer.visible, "arena still visible after win")
	_check(not battle.continue_button.is_visible_in_tree(), "no active return button")
	var stamp: float = battle.combat_elapsed
	var original := battle.get_instance_id()
	var point: Vector2 = battle.continue_button.get_global_rect().get_center()
	for i in ceili(0.10/dt):
		await _frame()
	await _send(mode, point)
	if mode == "restart":
		var trial := await _wait_scene(entries["k"].scene)
		_check(is_instance_valid(trial) and trial.get_instance_id() != original and not trial.ending and trial.falls.is_empty(), "clean restart")
		for i in ceili(0.90/dt):
			await _frame()
		_check(is_instance_valid(trial) and not trial.battle_finished and not trial.result_label.is_visible_in_tree(), "no late result after restart")
		await _back()
		return
	for i in 3:
		await _frame()
	_check(is_instance_valid(battle) and current_scene == battle, mode + " stays in battle")
	if not is_instance_valid(battle) or current_scene != battle:
		return
	_check(not battle.ending and layer.visible and battle.continue_button.is_visible_in_tree(), mode + " reveals result")
	_check(battle.combat_elapsed == stamp and state.last_battle_won, "outcome and clock unchanged")
	if mode == "click":
		_check(battle.continue_button.get_global_rect().has_point(point), "first click was inside the return button")
		await _send("click", point)
		_check(is_instance_valid(await _wait_scene(HUB)), "second click returns to hub")
	else:
		await _back()

func _run() -> void:
	state = root.get_node("RunState")
	save = load("res://scripts/core/run_save_service.gd")
	change_scene_to_file(HUB)
	var hub := await _wait_scene(HUB)
	if not is_instance_valid(hub):
		quit(1)
		return
	session = hub.session
	var initial_path: String = save.shared.path
	for entry: Dictionary in hub.get_entries():
		if entry.id == "combat19:armory_k":
			entries["k"] = entry
	_check(entries.has("k"), "K route exists")
	for mode in ["space", "click", "touch", "restart", "defeat"]:
		if failures:
			break
		await _test_case(mode)
		_check(not state.has_active_card() and state.cards_resolved == 0 and save.shared.path == initial_path, "restored hub profile")
	print("ARMORY_RESULT_SMOKE ", JSON.stringify({"checks":checks, "failures":failures}))
	quit(1 if failures else 0)
