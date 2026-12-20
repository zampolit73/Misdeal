extends SceneTree
## Deterministic native demonstration, recorded from the actual isolated scene.
## No synthesized intermediate frames or edits to the player's state.
const TABLE := preload("res://scenes/qa/table_3d_hall.tscn")
var table: Node3D

func _initialize() -> void:
	call_deferred("_run")

func _key(code: Key) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = true
	table.call("_unhandled_input", event)

func _mouse(index: int, button: MouseButton) -> void:
	var event := InputEventMouseButton.new()
	event.position = table.camera.unproject_position(table.cards[index].global_position)
	event.button_index = button
	event.pressed = true
	table.call("_unhandled_input", event)
	event.pressed = false
	table.call("_unhandled_input", event)

func _run() -> void:
	var out := OS.get_environment("MISDEAL_HALL_FRAMES")
	if out.is_empty() or not OS.get_environment("MISDEAL_TABLE3D_CAPTURE").is_empty():
		quit(1)
		return
	table = TABLE.instantiate()
	root.add_child(table)
	for i: int in range(12):
		await process_frame
	var native := DisplayServer.get_name() != "headless"
	for frame: int in range(192):
		match frame:
			0:
				table.orbit_goal = -0.12
			15:
				table.orbit_goal = 0.0
			24:
				_mouse(0, MOUSE_BUTTON_RIGHT)
				if table.inspected != 0 or table.inspect_copy.text != table.offers[0].card_text:
					quit(1)
					return
			70:
				_key(KEY_ESCAPE)
			78:
				_mouse(1, MOUSE_BUTTON_LEFT)
				_key(KEY_1)
				if table.selected != 1:
					quit(1)
					return
			119:
				if table.cards[0].visible:
					quit(1)
					return
				_key(KEY_R)
			137:
				_key(KEY_1)
				table.orbit_goal = 0.19
			180:
				if table.cards[1].visible or table.selected != 0:
					quit(1)
					return
				_key(KEY_R)
		await process_frame
		if native:
			await RenderingServer.frame_post_draw
			var image := root.get_texture().get_image()
			if image.save_jpg(out.path_join("frame_%03d.jpg" % frame),0.92) != OK:
				quit(1)
				return
	print("TABLE_3D_PATH_PASS ",192," native=",native)
	quit()
