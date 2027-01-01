extends SceneTree
# Use the actual frame generator, spring, pad and mantle shadow.
# A single chest track replays the same well lift for each upholstery.
func _initialize() -> void:
	shoot.call_deferred()

func shoot() -> void:
	var camera := Camera3D.new()
	root.add_child(camera)
	camera.position=Vector3(0.69,2.895,-2.54)
	camera.look_at(Vector3(-0.531,2.506,-3.713))
	camera.fov=31.8
	camera.current=true
	var preset := Environment.new()
	preset.background_mode=Environment.BG_COLOR
	preset.background_color=Color("14131b")
	camera.environment=preset
	for cut in ["after","before"]:
		for road in [false,true]:
			var frame = load("res://"+cut+".gd").new()
			root.add_child(frame)
			frame.roadside=road
			frame._build_throne()
			# Identical raking light for the studio macro, away from the hall.
			frame._chair_finish.set_shader_parameter("incident",Vector3.ONE*2.2)
			var chair: MeshInstance3D = frame.get_child(0)
			var rig: Skeleton3D=frame.body_study.rig
			frame.add_child(rig)
			rig.add_bone("Chest")
			rig.set_bone_rest(0,Transform3D(Basis.IDENTITY,Vector3(0,0.35,0)))
			var motion := FileAccess.open("res://well.tsv",FileAccess.READ)
			var key: String = cut+("-road" if road else "-castle")
			var count := 0
			await RenderingServer.frame_post_draw
			for i in 160:
				var row := motion.get_line().split_floats(" ")
				rig.set_bone_pose_position(0,Vector3(row[1],row[2],row[3]))
				rig.set_bone_pose_rotation(0,Quaternion(row[4],row[5],row[6],row[7]).normalized())
				frame.clock=i/24.0
				if cut=="after":
					frame._seat_step(1.0/24)
					if i in [10,50,151]:
						print("STRAIN ",key," ",i," ",frame._chair_finish.get_shader_parameter("back_load")," ",chair.rotation)
				if i<14 or i>=86: continue
				await RenderingServer.frame_post_draw
				var result := root.get_texture().get_image().save_jpg(OS.get_environment("STILLS").path_join("%s%03d.jpg"%[key,count]),.975)
				assert(result==OK)
				count+=1
			assert(count==72)
			rig.free()
			frame.free()
			print("PRESSURE ",key," ",count)
	print("PRESSURE_PASS")
	quit()
