extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func capture(tag: String) -> void:
	for i in 14: await process_frame
	var line: Label = current_scene.wizard_line
	print("VIEW ", tag, " ", line.text)
	assert(line.get_line_count() == line.get_visible_line_count())
	if DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		assert(root.get_texture().get_image().save_png(OS.get_cmdline_user_args()[3]+"-"+tag+".png")==OK)

func tap(code: Key) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = true
	root.push_input(event)
	event.pressed = false
	root.push_input(event)
	await process_frame

func run() -> void:
	var args := OS.get_cmdline_user_args()
	var state := root.get_node("RunState")
	var save: Script = load("res://scripts/core/run_save_service.gd")
	var service: RefCounted = save.instance()
	service.path = "user://hold_probe.json"
	var slot: Dictionary = service.read_slot(state, args[0])
	assert(service.continue_scene(state, slot) == save.TABLE)
	change_scene_to_file(save.TABLE)
	for i in 115: await process_frame
	var table := current_scene
	var index: int = state.current_offer_ids.find(state.wizard_mark_card_id)
	assert(index == int(args[1]) and table.can_open_table_modal())
	var button: Button = table.offer_buttons[index]
	var id: String = state.wizard_mark_card_id
	var before: Dictionary = service.snapshot(state).state
	await tap(KEY_LEFT if index == 0 else KEY_RIGHT)
	assert(table.wizard_line.text.contains("+20 золота"))
	await tap(KEY_UP)
	assert(root.gui_get_focus_owner() == (table.hold_a_button if index == 0 else table.hold_b_button))
	await capture("before")
	assert(table.wizard_line.text.contains("сниму печать") == (args[2] == "new"))
	assert(service.snapshot(state).state == before)
	await tap(KEY_ENTER)
	for i in 52: await process_frame
	assert(root.gui_get_focus_owner() == table.offer_buttons[1-index])
	assert(state.held_card_id == id and state.wizard_mark_card_id == "")
	assert(state.gold == before.gold and not state.wizard_mark_danger_active)
	assert(state.get_wizard_memory_count("wizard_mark_decline") == 1)
	assert(not button.get_node("Mark").visible)
	await capture("held")
	assert(table.wizard_line.text.contains("Печать снята") == (args[2] == "new"))
	table._restore_wizard_line()
	assert(table.wizard_line.text.contains("Печать снята") == (args[2] == "new"))
	print("HOLD_PASS")
	await table.get_node("TableAudio").release_for_exit()
	await root.get_node("SoundDirector").release_for_exit()
	for i in 30: await process_frame
	quit()
