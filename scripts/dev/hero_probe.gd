extends SceneTree

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var state := root.get_node("RunState")
	var archive = load("res://scripts/core/wizard_archive.gd").instance()
	var args := OS.get_cmdline_user_args()
	var out := args[0]
	var pick := args[1]
	var screen = load("res://scenes/class_select/class_select.tscn")
	state.reset_run()
	var first = screen.instantiate()
	root.add_child(first)
	first._select_role(pick)
	assert(first._style_picker.is_item_disabled(1))
	assert(first._oath_picker.is_item_disabled(1))
	first.free()
	archive.history["demo"] = {"role":pick,"won":true,"oath":4}
	root.get_node("RunState/PlayerSettings").percent = 120
	var s = screen.instantiate()
	root.add_child(s)
	current_scene = s
	s._select_role(pick)
	await create_timer(0.7).timeout
	assert(not s._style_picker.is_item_disabled(1))
	s._style_picker.select(1)
	s._style_picker.item_selected.emit(1)
	s._oath_picker.select(4)
	s._oath_picker.item_selected.emit(4)
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(out+"/"+pick+"_style.png")
	s._oath_picker.select(5)
	s._oath_picker.item_selected.emit(5)
	s._show_stats()
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(out+"/"+pick+"_details.png")
	var body = s._sheet.get_node("Panel/Terms")
	print("TERMS ",body.get_rect()," ",body.get_line_count()," ",body.get_visible_line_count())
	assert(body.get_rect().end.y<=530+5)
	assert(not state.has_chosen_protagonist())
	s._sheet.cancel()
	await process_frame
	var preview = s._preview[pick]
	s._confirm_choice()
	var actual = state.get_effective_hero_stats(pick)
	for key in ["hp","damage","attack_rate","move_speed","attack_range","splash_radius"]:
		assert(is_equal_approx(preview[key],actual[key]))
	for tick in 1200:
		await process_frame
		if current_scene and current_scene.scene_file_path=="res://scenes/table/table.tscn":
			print("STATS_OK ",pick," ",actual)
			quit()
			return
	push_error("Route timeout")
	quit(1)
