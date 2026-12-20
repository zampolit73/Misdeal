extends Node
## Added as an autoload only in the CI checkout with a disposable user directory.
func _ready() -> void:
	if OS.get_environment("MISDEAL_F5_EVIDENCE").is_empty():
		return
	_check.call_deferred()


func _shot(label: String) -> void:
	await RenderingServer.frame_post_draw
	var target := OS.get_environment("MISDEAL_F5_EVIDENCE").path_join(label + ".png")
	assert(get_viewport().get_texture().get_image().save_png(target) == OK)


func _key() -> void:
	for down in [true, false]:
		var key := InputEventKey.new()
		key.keycode = KEY_F4
		key.pressed = down
		Input.parse_input_event(key)
		await get_tree().process_frame


func _check() -> void:
	await get_tree().create_timer(1.1).timeout
	var menu := get_tree().current_scene
	assert(menu.has_node("DealerHall") and not menu.get_node("ApprovedSplash").visible)
	await _shot("Misdeal_Menu_3D")
	menu.get_node("TableViewButton").pressed.emit()
	assert(not menu.has_node("DealerHall") and menu.get_node("ApprovedSplash").visible)
	assert(get_tree().reload_current_scene() == OK)
	await get_tree().scene_changed
	await get_tree().create_timer(1.1).timeout
	menu = get_tree().current_scene
	assert(not menu.has_node("DealerHall") and menu.get_node("ApprovedSplash").visible)
	await _shot("Misdeal_Menu_2D")
	await _key()
	assert(menu.has_node("DealerHall"))
	print("F5_MENU_PASS")
	RunState.reset_run()
	assert(RunState.choose_protagonist("knight"))
	RunState.current_offer_ids.assign(["lost_purse", "bone_patrol"])
	assert(get_tree().change_scene_to_file("res://scenes/table/table.tscn") == OK)
	await get_tree().scene_changed
	var table := get_tree().current_scene
	for i in range(180):
		if table.can_open_table_modal() and table.has_node("DealerHall"):
			break
		await get_tree().process_frame
	assert(table.has_node("DealerHall") and table.can_open_table_modal())
	var ids := RunState.current_offer_ids.duplicate()
	await _shot("Misdeal_Table_3D")
	await _key()
	assert(not table.has_node("DealerHall") and table.get_node("Background").visible)
	assert(not table.has_node("DeckCountMask/HallCaption"))
	await _shot("Misdeal_Table_2D")
	await _key()
	assert(table.has_node("DealerHall") and table.has_node("DeckCountMask/HallCaption"))
	assert(ids == RunState.current_offer_ids and table.can_open_table_modal())
	print("F5_TABLE_PASS")
	get_tree().quit()
