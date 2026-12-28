extends SceneTree
func _initialize() -> void:
	call_deferred("test")

func shot(win: Window, id: String) -> void:
	await process_frame
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	win.get_texture().get_image().save_png("/tmp/pics/settings_" + id + ".png")

func test() -> void:
	var prefs = root.get_node("RunState/PlayerSettings")
	var btn := Button.new()
	root.add_child(btn)
	for small in [false, true]:
		if small:
			root.size = Vector2i(960, 540)
			paused = true
			await process_frame
		prefs._open(btn)
		var win: Window = prefs.dialog
		var panel := win.get_node("SettingsPlate") as Panel
		var sample: Label = panel.get_node("TextSample")
		var swap: Button = panel.get_node("SwapSample")
		var note: Label = panel.get_node("SampleSize")
		await process_frame
		if small:
			assert(panel.get_node("Scale120").button_pressed)
			assert(sample.get_theme_font_size("font_size") == 22)
		for i in range(4):
			var opt: Button = panel.get_node("Scale%d" % prefs.SCALES[i]) if i < 3 else swap
			opt.button_pressed = true
			opt.pressed.emit()
			await shot(win, str(int(small)) + "_" + str(i))
			if i == 3:
				root.get_texture().get_image().save_png("/tmp/pics/settings_full%d.png" % int(small))
			var point := sample.get_theme_font_size("font_size")
			print("FONT ", point, " ", note.text, " ", win.size)
			assert(point == [18,20,22,20][i])
			assert(sample.get_theme_font("font").get_string_size(sample.text, HORIZONTAL_ALIGNMENT_LEFT, -1, point).x <= sample.size.x)
			assert(note.text.contains("ширин") == (i == 3))
			assert(swap.position.y + swap.size.y <= panel.get_node("Done").position.y)
		swap.button_pressed = false
		swap.pressed.emit()
		assert(sample.get_theme_font_size("font_size") == 22)
		panel.get_node("Done").pressed.emit()
		await process_frame
		await process_frame
		var saved := ConfigFile.new()
		assert(saved.load(prefs.PATH) == OK and saved.get_value("view", "text") == 120)
		assert(not is_instance_valid(prefs.dialog))
	paused = false
	print("SETTINGS_OK")
	quit()
