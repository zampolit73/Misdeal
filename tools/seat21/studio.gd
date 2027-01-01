extends SceneTree
func _initialize() -> void:
	shoot.call_deferred()

func shoot() -> void:
	var camera := Camera3D.new()
	root.add_child(camera)
	camera.current=true
	var preset := Environment.new()
	preset.background_mode=Environment.BG_COLOR
	preset.background_color=Color("14131b")
	camera.environment=preset
	for road in [false,true]:
		var frame=preload("res://seat.gd").new()
		root.add_child(frame)
		var seat=frame._seat_mesh(road)
		frame.add_child(seat)
		for i in 4:
			camera.position=[Vector3(0,3.26,1.30),Vector3(-1.97,3.51,-1.31),Vector3(-0.49,3.51,-1.31),Vector3(-2.7,3.75,-2.91)][i]
			camera.look_at([Vector3(0,2.652,-3.76),Vector3(-1.03,3.045,-3.72),Vector3(-1.03,3.045,-3.72),Vector3(-1.372,3.283,-3.716)][i])
			camera.fov=[21.2,27.2,27.2,27.2][i]
			await RenderingServer.frame_post_draw
			var result := root.get_texture().get_image().save_png(OS.get_environment("STILLS").path_join("%s%d.png"%[seat.name,i]))
			assert(result==OK)
		frame.free()
	print("TURNING_PASS")
	quit()
