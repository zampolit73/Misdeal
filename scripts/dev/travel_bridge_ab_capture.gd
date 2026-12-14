extends SceneTree
const ROAD := preload("res://scripts/travel/cinematic_v5/road_v5.gd")
const BASE := preload("res://shaders/qa_ravine_before.gdshader")
func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	root.content_scale_size = Vector2i(1280,720)
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	root.size = Vector2i(960,540)
	await process_frame
	await RenderingServer.frame_post_draw
	var destination := OS.get_cmdline_user_args()[0]
	for film: String in ["A","B"]:
		var stage := ROAD.new()
		root.add_child(stage)
		if not stage.configure_scene("rattling_bridge",["ranger"],"rush_failure",true):
			quit(1)
			return
		stage.set_process(false)
		if film=="A":
			stage.plate.material.shader = BASE
			stage.plate.material.set_shader_parameter("scene_kind",2)
		await process_frame
		await RenderingServer.frame_post_draw
		for i in 159:
			stage.seek(i/24.0)
			await process_frame
			await RenderingServer.frame_post_draw
			var image := root.get_texture().get_image()
			if image.get_size()!=Vector2i(960,540): quit(1); return
			var dest := destination.path_join("%s%03d"%[film,i])
			if i in [0,31,61,99,126,158]: image.save_png(dest+".png")
			image.save_jpg(dest+".jpg",0.97)
		for i in [0,14,37,61,92,115,138,158,37]:
			stage.seek(i/24.0)
			stage.world.transform = Transform2D.IDENTITY
			for node in stage.world.get_children():
				if node is CanvasItem: node.visible = node==stage.plate
			await process_frame
			await RenderingServer.frame_post_draw
			var dest := destination.path_join("fixed_%s%03d.png"%[film,i])
			var snap := root.get_texture().get_image()
			if FileAccess.file_exists(dest):
				var again := Image.load_from_file(dest)
				again.convert(snap.get_format())
				if again.get_data()!=snap.get_data(): quit(1); return
			else:
				snap.save_png(dest)
		stage.free()
	var bench := ROAD.new()
	root.add_child(bench)
	if not bench.configure_scene("rattling_bridge",["ranger"],"rush_failure",true):
		quit(1)
		return
	var treatment: Shader = (bench.plate.material as ShaderMaterial).shader
	bench.set_process(false)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	for variant: String in ["A","B","B","A"]:
		bench.plate.material.shader = BASE if variant=="A" else treatment
		bench.plate.material.set_shader_parameter("scene_kind",2)
		var times: Array[float] = []
		for i in range(-10,80):
			var start := Time.get_ticks_usec()
			bench.seek(maxi(i,0)/12.0)
			await process_frame
			await RenderingServer.frame_post_draw
			if i>=0: times.append((Time.get_ticks_usec()-start)/1000.0)
		times.sort()
		print("FRAME_MS ",variant," median ",(times[39]+times[40])*0.5," p95 ",times[75])
	bench.free()
	print("TRAVEL_BRIDGE_AB_CAPTURE_PASS")
	quit()
