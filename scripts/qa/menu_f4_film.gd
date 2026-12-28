extends Node

const OUT := "/tmp/menu/"
var tree: SceneTree

func _ready() -> void:
	tree = get_tree()
	get_tree().create_timer(26.0).timeout.connect(func(): tree.quit(1))
	call_deferred("_film")

func _key() -> void:
	for down in [true, false]:
		var key := InputEventKey.new()
		key.keycode = KEY_F4
		key.pressed = down
		Input.parse_input_event(key)
	Input.flush_buffered_events()

func _film() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	var root := tree.root
	for frame in 12:
		await tree.process_frame
	var menu := tree.current_scene
	var button := menu.get_node("TableViewButton") as Button
	var view = menu.get_node("TablePresentation")
	assert(menu.scene_file_path == "res://scenes/main/main.tscn")
	for i in range(216):
		if i == 72 or i == 144:
			_key()
		await RenderingServer.frame_post_draw
		var img := root.get_texture().get_image()
		if i % 24 == 0:
			var space := button.size.x
			var measured := button.get_theme_font("font").get_string_size(button.text, HORIZONTAL_ALIGNMENT_LEFT, -1, button.get_theme_font_size("font_size")).x
			print("MENU_FRAME ", i, " 3D=", view.enabled, " ", button.text, " glyphs=", measured, " area=", button.get_global_rect(), " time=", Time.get_ticks_msec())
			assert(button.get_global_rect() == Rect2(1092, 22, 164, 38) and measured < space)
			assert(view.enabled == (i < 72 or i >= 144))
			assert(menu.has_node("DealerHall") == view.enabled)
			assert(button.text.ends_with("2D  ·  F4" if view.enabled else "3D  ·  F4"))
			assert(view.preferred() == view.enabled)
			for card in ["ContinueButton","StartButton","WizardArchiveButton","ExitButton","Tagline","SettingsButton"]:
				assert(menu.get_node(card).is_visible_in_tree())
			img.save_png(OUT + "stage%03d.png" % i)
		img.save_jpg(OUT + "%03d.jpg" % i, 0.96)
		await tree.process_frame
	root.size = Vector2i(960, 540)
	for i in 6:
		await tree.process_frame
	for n in [0, 1, 2]:
		if n:
			for down in [true, false]:
				var mouse := InputEventMouseButton.new()
				mouse.position = button.get_global_rect().get_center()
				mouse.global_position = mouse.position
				mouse.button_index = MOUSE_BUTTON_LEFT
				mouse.pressed = down
				root.push_input(mouse, true)
				await tree.process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(OUT + "small%d.png" % n)
		print("CLICK ", n, " ", button.text, " 3D=", view.enabled)
		assert(view.enabled == (n != 1))
		await tree.process_frame
	print("MENU_PASS")
	tree.quit()
