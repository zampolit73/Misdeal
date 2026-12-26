extends Node
## Temporary clean plate and native art export. Uses the real player path, isolated profile.
var out := OS.get_environment("WELL_PLATES")

func _ready() -> void:
	if not out.is_empty():
		begin.call_deferred()

func save_tex(tex: Texture2D, id: String) -> void:
	if tex != null:
		var pixels := tex.get_image()
		if pixels != null:
			pixels.save_png(out.path_join(id+".png"))

func begin() -> void:
	await get_tree().process_frame
	RunState.reset_run()
	RunState.choose_protagonist("knight")
	RunState.gold = 35
	RunState.current_offer_ids.assign(["whispering_well","lost_purse"])
	get_tree().change_scene_to_file("res://scenes/table/table.tscn")
	await get_tree().scene_changed
	var table := get_tree().current_scene
	await get_tree().create_timer(1.7).timeout
	var stage := table.get_node("DealerHall")
	var viewport := get_viewport()
	viewport.gui_release_focus()
	viewport.warp_mouse(Vector2(15,400))
	viewport.canvas_cull_mask = 0
	stage.inspected = -1
	stage.selected = -1
	stage.lean = 0.0
	for i in 12:
		await get_tree().process_frame
	var cam: Camera3D = stage.camera
	print("WELL_PLATE ",cam.global_transform," FOV ",cam.fov)
	for i in 240:
		await RenderingServer.frame_post_draw
		var frame := viewport.get_texture().get_image()
		frame.save_webp(out.path_join("plate_%03d.webp" % i), true, 0.948)
		if i % 48 == 0:
			print("captured ", i, " at ", cam.global_transform)
	print("PLATE_PASS")
	var art = load("res://scripts/ui/approved_event_choice_art.gd")
	for i in 3:
		save_tex(art.get_whispering_well_texture(i),"option%d" % i)
	save_tex(load("res://scripts/ui/card_art_catalog.gd").get_run_card_texture("whispering_well"),"well")
	var printed = load("res://scripts/ui/tarot_printed_face.gd")
	save_tex(printed.unruled_face(),"paper")
	save_tex(printed.rank_face("СОБЫТИЕ",false,true),"decision")
	save_tex(printed.aperture(),"aperture")
	save_tex(printed.seal(),"seal")
	save_tex(printed.offer_rule(),"rule")
	save_tex(load("res://scripts/ui/tarot_card_stock.gd").back_texture(),"back")
	get_tree().quit()
