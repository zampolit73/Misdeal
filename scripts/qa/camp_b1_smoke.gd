extends Node
## Injected by CI only. Drive the stock SceneTree and actual run checkpoint.
const SAVE := preload("res://scripts/core/run_save_service.gd")
const STOPS := preload("res://scripts/core/run_camp_stops.gd")
const DISPLAY := preload("res://scripts/table/table_presentation.gd")
var folder := OS.get_environment("CAMP_CHECK")


func _ready() -> void:
	if not folder.is_empty():
		get_tree().create_timer(90.0).timeout.connect(func(): get_tree().quit(1))
		_run.call_deferred()


func _frames(count: int) -> void:
	for i in count:
		await get_tree().process_frame


func _shot(label: String) -> void:
	await RenderingServer.frame_post_draw
	assert(get_viewport().get_texture().get_image().save_jpg(folder.path_join(label + ".jpg"), 0.94) == OK)


func _key(code: Key) -> void:
	for down in [true, false]:
		var key := InputEventKey.new()
		key.keycode = code
		key.pressed = down
		get_viewport().push_input(key, true)
		await get_tree().process_frame


func _click(point: Vector2) -> void:
	var motion := InputEventMouseMotion.new()
	motion.position = point
	get_viewport().push_input(motion, true)
	for down in [true, false]:
		var event := InputEventMouseButton.new()
		event.position = point
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = down
		get_viewport().push_input(event, true)
		await get_tree().process_frame


func _fixture(slot: int, count: int, live := true) -> Control:
	print("CAMP_FIXTURE ", slot, " party ", count, " live ", live)
	DISPLAY.remember(live)
	var save := SAVE.instance()
	save.path = ""
	seed(418)
	RunState.reset_run()
	assert(RunState.choose_protagonist("knight"))
	if count > 1:
		assert(RunState.recruit_companion("ranger", "QA"))
	if count > 2:
		assert(RunState.recruit_companion("mage", "QA"))
	for i in slot:
		RunState.get_offer_cards()
		if RunState.has_pending_wizard_wager():
			RunState.decline_pending_wizard_wager()
		if RunState.has_pending_wizard_meddling():
			RunState.apply_pending_wizard_meddling()
		var offers := RunState.get_offer_cards()
		assert(RunState.choose_card(offers[0].card_id))
		RunState.complete_active_card()
		if i + 1 < slot and not RunState.camp_stop.is_empty():
			assert(STOPS.apply(RunState, "leave" if i + 1 == 8 else "rest"))
			RunState.mark_fate_milestone_shown(i + 1)
	assert(RunState.camp_stop.slot == slot)
	RunState.gold = 65
	for role in RunState.party_roles:
		RunState.change_hero_hp(role, -0.37 * RunState.get_hero_max_hp(role))
	if slot == 4:
		RunState.camp_stop.stock.assign(["relic/ash_chalice"])
	if slot == 12:
		for i in 8:
			if RunState.add_next_extra_hero_upgrade("knight").is_empty():
				break
		RunState.record_battle_health("knight", STOPS.rite_cost(RunState) + 0.5)
	save.path = "user://b1_%d_%d_%s.json" % [slot, count, live]
	assert(save.write_slot(RunState), save.error_message)
	assert(save.apply_slot(RunState, save.read_slot(RunState)))
	assert(get_tree().change_scene_to_file("res://scenes/table/table.tscn") == OK)
	await get_tree().scene_changed
	await _frames(16)
	var table := get_tree().current_scene as Control
	assert(table.has_node("DealerHall") == live)
	assert(table.has_node("CampStop/CampDisplay") == (live and slot != 8))
	assert(not table.can_open_table_modal())
	if live and slot != 8:
		assert(not table.get_node("DealerHall/FateCircle").visible)
		assert(table.get_node("CampStop/CampRest").model.rest.size() == count)
	return table


func _return_check(table: Control, label: String) -> void:
	assert(RunState.camp_stop.is_empty())
	assert(SAVE.instance().read_slot(RunState).state.camp_stop.is_empty())
	await _frames(4)
	await _shot(label + "_result")
	await _frames(24)
	assert(not table.has_node("CampStop"))
	assert(table.get_node("DealerHall/FateCircle").visible)
	assert(table.get_node("DealerHall/FateCircle").process_mode != PROCESS_MODE_DISABLED)
	assert(table.get_node("HudPanel").visible and table.cards_root.visible)
	# Let the card deal and any automatic milestone reader finish before
	# replacing this scene with the next fixture.
	await _frames(24)
	if is_instance_valid(table.fate_spread_overlay):
		await _shot(label + "_milestone")
		table.fate_spread_overlay.close()
		await _frames(10)
	assert(table.offer_buttons[0].is_visible_in_tree())
	assert(not RunState.current_offer_ids.is_empty())
	await _shot(label + "_return")
	print("CAMP_RETURN ", label)


func _run() -> void:
	await _frames(4)
	var table := await _fixture(4, 3)
	var ui := table.get_node("CampStop/CampRest")
	var pause := get_tree().root.get_node("RunMenu")
	pause.open_menu()
	var clock: float = ui.clock
	await _frames(3)
	assert(get_tree().paused and clock == ui.clock)
	pause.close_menu()
	await _frames(2)
	await _shot("IV")
	await _key(KEY_F4)
	assert(table.has_node("DealerHall"))
	var hp := RunState.get_hero_current_hp("knight")
	var cost := STOPS.rite_cost(RunState)
	var save := SAVE.instance()
	var original_path: String = save.path
	save.path = "user://broken.json"
	var broken := FileAccess.open(save.path, FileAccess.WRITE)
	broken.store_string("{}")
	broken.close()
	await _click(Vector2(1058, 548))
	assert(not ui.message.text.is_empty() and ui.sealed < 0.0)
	assert(RunState.camp_stop.slot == 4 and RunState.get_hero_current_hp("knight") == hp)
	assert(not RunState.has_artifact("ash_chalice"))
	save.path = original_path
	await _click(Vector2(1058, 548))
	ui.stamp.pressed.emit()
	assert(RunState.has_artifact("ash_chalice") and RunState.get_hero_current_hp("knight") == hp - cost)
	assert(ui.message.text.is_empty())
	await _return_check(table, "rite")
	table = await _fixture(12, 1)
	ui = table.get_node("CampStop/CampRest")
	assert(ui.action_buttons[1].disabled and ui.action_buttons[2].disabled)
	await _shot("XII")
	hp = RunState.get_hero_current_hp("knight")
	ui.action_buttons[0].grab_focus()
	await _key(KEY_ENTER)
	assert(RunState.get_hero_current_hp("knight") > hp)
	await _return_check(table, "rest")
	if folder.ends_with("960x540"):
		table = await _fixture(4, 2)
		ui = table.get_node("CampStop/CampRest")
		ui.action_buttons[0].grab_focus()
		await _key(KEY_RIGHT)
		assert(ui.current == 1)
		var pupil: int = ui.pupil
		await _key(KEY_DOWN)
		assert(ui.pupil != pupil)
		var id := RunState.get_next_extra_hero_upgrade_id(ui.model.training[ui.pupil].role)
		await _shot("duo")
		await _click(Vector2(640, 370))
		assert(RunState.has_hero_upgrade(id))
		await _return_check(table, "upgrade")
		table = await _fixture(8, 1)
		assert(table.get_node("CampStop")._merchant != null)
		await _shot("VIII")
		table = await _fixture(4, 1, false)
		assert(table.get_node("CampStop/CampRest").get_script() == load("res://scripts/table/camp_rest_view.gd"))
		await _shot("printed")
	# The disposable autoload bypasses the main menu's normal quit path.
	await SoundDirector.release_for_exit()
	get_tree().unload_current_scene()
	await _frames(6)
	print("CAMP_PASS ", folder)
	get_tree().quit()
