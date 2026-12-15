extends SceneTree
const A := preload("res://scripts/dev/travel_bridge_baseline.gd")
const B := preload("res://scripts/travel/cinematic_v5/road_v5.gd")
const VIS := preload("res://scripts/travel/travel_actor_visuals.gd")
func _initialize() -> void:
	run.call_deferred()

func extent(node: Sprite2D) -> Rect2:
	var image := VIS.logical_image(node.texture)
	var local := Rect2(image.get_used_rect())
	local.position -= Vector2(image.get_size())*0.5
	return node.get_global_transform()*local

func run() -> void:
	var path := OS.get_cmdline_user_args()[0]
	var log_file := FileAccess.open(path.path_join("positions.csv"),FileAccess.WRITE)
	log_file.store_line("variant,case,frame,name,x,y,w,h,z")
	for film: String in ["A","B"]:
		var stage: Node2D = A.new() if film=="A" else B.new()
		root.add_child(stage)
		stage.set_process(false)
		for variant in 5:
			var party: Array = [["knight","ranger","mage"],["ranger","mage","knight"],["mage","knight","ranger"],["knight","ranger"],["ranger"]][variant]
			var action: String = ["careful","rush_failure","rush_success","careful","rush_failure"][variant]
			if not stage.configure_scene("rattling_bridge",party,action,true):
				quit(1)
				return
			await process_frame
			await RenderingServer.frame_post_draw
			for i in 159:
				stage.seek(i/24.0)
				for role in party+["jack"]:
					var node: Sprite2D = stage.jack if role=="jack" else stage.actors[role]
					var rect := extent(node)
					log_file.store_line("%s,%d,%d,%s,%.2f,%.2f,%.2f,%.2f,%d"%[film,variant,i,role,rect.position.x,rect.position.y,rect.size.x,rect.size.y,node.z_index])
				var still := i in [0,27,49,80,105,130,150,158]
				if variant>=2 and not still: continue
				await process_frame
				await RenderingServer.frame_post_draw
				var image := root.get_texture().get_image()
				if image.get_size()!=Vector2i(1280,720): quit(1); return
				var dest := path.path_join("%s%d_%03d"%[film,variant,i])
				if still: image.save_jpg(dest+".jpg",0.99)
				elif variant<2: image.save_jpg(dest+".jpg",0.95)
		stage.free()
	root.content_scale_size = Vector2i(1280,720)
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	root.size = Vector2i(960,540)
	await process_frame
	await RenderingServer.frame_post_draw
	var compact := B.new()
	root.add_child(compact)
	if not compact.configure_scene("rattling_bridge",["knight","ranger","mage"],"careful",true): quit(1); return
	compact.set_process(false)
	for i in [0,28,56,84,112,140,158]:
		compact.seek(i/24.0)
		await process_frame
		await RenderingServer.frame_post_draw
		var sample := root.get_texture().get_image()
		if sample.get_size()!=Vector2i(960,540): quit(1); return
		sample.save_png(path.path_join("compact%03d.png"%i))
	compact.free()
	log_file.close()
	print("TRAVEL_BRIDGE_AB_CAPTURE_PASS")
	quit()
