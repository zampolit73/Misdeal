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
	prefs.percent = 110
	prefs._open(btn)
	var win: Window = prefs.dialog
	var panel := win.get_node("SettingsPlate") as Panel
	await shot(win,"old")
	for child in panel.get_children():
		if child is Button and child.text == "ГОТОВО":
			child.position.y += 7
		if child is Label and child.text.begins_with("Текст увеличится"):
			child.hide()
	var sample: Label = prefs._label(panel, "", Rect2(44,426,512,27), 18, prefs.BONE, HORIZONTAL_ALIGNMENT_CENTER)
	var note: Label = prefs._label(panel, "", Rect2(30,452,540,20), 15, prefs.GOLD, HORIZONTAL_ALIGNMENT_CENTER)
	var measure: Label = prefs._label(btn, "", Rect2(0,0,510,27), 18, prefs.BONE)
	measure.visible = false
	measure.clip_text = true
	for i in [0,1,2,3]:
		var scale: int = prefs.SCALES[mini(i,2)]
		var opt: Button = panel.get_node("Scale%d"%scale)
		opt.button_pressed = true
		opt.pressed.emit()
		measure.text = "Звонарь должен пасть первым." if i<3 else "Победите Звонаря до того, как погибнет первый скелет."
		measure.size = Vector2(510,27)
		prefs._fit(weakref(measure))
		var actual := measure.get_theme_font_size("font_size")
		print("FONT ",scale," ",actual)
		sample.text = measure.text
		sample.add_theme_font_size_override("font_size", actual)
		note.text = "Текст карты  ·  %d пикс." % actual
		if actual < roundi(18.0 * scale / 100.0):
			note.text += "  ·  Уменьшен по ширине строки"
		await shot(win,str(i))
	print("SETTINGS_OK")
	quit()
