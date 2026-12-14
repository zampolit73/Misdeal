extends SceneTree
const A := preload("res://scripts/dev/travel_bridge_baseline.gd")
const B := preload("res://scripts/travel/cinematic_v5/road_v5.gd")
func _initialize() -> void:
	run.call_deferred()
func run() -> void:
	var path := OS.get_cmdline_user_args()[0]
	var party := ["knight","ranger","mage"]
	for film in ["old_safe","safe","old_all_in","all_in","greedy","untouched"]:
		var stage: Node2D = A.new() if film.begins_with("old_") else B.new()
		root.add_child(stage)
		var well := false
		if not stage.configure_scene("lost_purse",party,film.trim_prefix("old_"),false,true):
			quit(1)
			return
		stage.set_process(false)
		await process_frame
		await RenderingServer.frame_post_draw
		for i in range(54,107):
			if well and not i in [70,84,96,106,134]: continue
			stage.seek(i/24.0)
			await process_frame
			await RenderingServer.frame_post_draw
			var image := root.get_texture().get_image()
			if image.get_size()!=Vector2i(1280,720): quit(1); return
			var dest := path.path_join("%s%03d"%[film,i])
			if well or i in [75,78,84,92]: image.save_png(dest+".png")
			if not well: image.save_jpg(dest+".jpg",0.96)
		stage.free()
	print("TRAVEL_BRIDGE_AB_CAPTURE_PASS")
	quit()
