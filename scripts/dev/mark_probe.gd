extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var args := OS.get_cmdline_user_args()
	var state := root.get_node("RunState")
	var save: Script = load("res://scripts/core/run_save_service.gd")
	var service: RefCounted = save.instance()
	service.path = "user://mark_probe.json"
	var slot: Dictionary = service.read_slot(state, args[0])
	assert(service.continue_scene(state, slot) == save.TABLE)
	change_scene_to_file(save.TABLE)
	for i in 115: await process_frame
	var table := current_scene
	var index: int = state.current_offer_ids.find(state.wizard_mark_card_id)
	assert(index == int(args[1]) and table.can_open_table_modal())
	var button: Button = table.offer_buttons[index]
	assert(button.get_node("Mark").visible and not table.offer_buttons[1-index].get_node("Mark").visible)
	var before: Dictionary = service.snapshot(state).state
	assert(state.get_wizard_memory_count("held_card_return") == 1 and state.wizard_memory_pending_event == "")
	var event := InputEventKey.new()
	event.keycode = KEY_LEFT if index == 0 else KEY_RIGHT
	event.pressed = true
	root.push_input(event)
	event.pressed = false
	root.push_input(event)
	for i in 24: await process_frame
	assert(root.gui_get_focus_owner() == button)
	var line: Label = table.wizard_line
	print("MARK ", state.current_offer_ids, " ", index, " ", line.text)
	assert(line.text.contains("+20 золота") == (args[2] == "new"))
	assert(line.text.contains("+15%") == (args[2] == "new"))
	assert(line.get_line_count() == line.get_visible_line_count())
	if DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		assert(root.get_texture().get_image().save_png(args[3]+".png")==OK)
	table._on_offer_inspect_requested(button)
	for i in 14: await process_frame
	var reader: Control = table.card_lore_inspect
	assert(reader.annotation.text.contains("+20 золота"))
	if args[2] == "new": assert(reader.annotation.text == line.text)
	reader.get_node("Scrim").gui_input.emit(_close_click())
	for i in 16: await process_frame
	assert(root.gui_get_focus_owner() == button and not table.has_table_modal())
	assert(line.text.contains("+20 золота") == (args[2] == "new"))
	assert(service.snapshot(state).state == before)
	print("MARK_PASS")
	await table.get_node("TableAudio").release_for_exit()
	await root.get_node("SoundDirector").release_for_exit()
	for i in 30: await process_frame
	quit()

func _close_click() -> InputEventMouseButton:
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	return click
