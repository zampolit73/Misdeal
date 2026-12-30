extends Node
## Branch-only paired take. Both views observe the same live dealer on the
## same tick. Never move the table camera or replace the actor's animation.
const FRAMES := 144

func _ready() -> void:
	start.call_deferred()


func fail(reason: String) -> void:
	push_error(reason)
	get_tree().quit(1)


func start() -> void:
	var tree := get_tree()
	await tree.process_frame
	var out := OS.get_environment("HOOD_OUT")
	if out.is_empty(): return fail("output folder required")
	RunState.reset_run()
	seed(781)
	RunState.choose_protagonist("knight")
	RunState.current_offer_ids.assign(["lost_purse","ash_rest"])
	tree.change_scene_to_file("res://scenes/table/table.tscn")
	await tree.scene_changed
	var table := tree.current_scene
	var board := get_viewport()
	board.warp_mouse(Vector2(24,407))
	for tick in 50:
		await tree.process_frame
		if tick>15 and table.can_open_table_modal(): break
	var stage := table.get_node_or_null("DealerHall")
	if stage==null or stage.body_study==null or not table.can_open_table_modal():
		return fail("live table not ready")
	var camera: Camera3D = stage.camera
	var rig: Skeleton3D = stage.body_study.rig
	var close := SubViewport.new()
	close.size = Vector2i(1280,720)
	close.world_3d = camera.get_world_3d()
	close.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(close)
	var macro := Camera3D.new()
	macro.cull_mask = camera.cull_mask
	macro.environment = camera.environment
	close.add_child(macro)
	macro.fov = 25.5
	macro.current = true
	var pivot := rig.to_global(Vector3(0,1.96,0.54))
	var trace := FileAccess.open(out.path_join("motion.tsv"),FileAccess.WRITE)
	var left := 0.0
	var right := 0.0
	for i in FRAMES:
		# Use the same focus cue as the two card hover signals.
		match i:
			0, 48, 109: stage._look(-1)
			19: stage._look(1)
			65: stage._look(0)
		var swing := smoothstep(32,89,i)*(1.0-smoothstep(95,142,i))
		var angle := deg_to_rad(27.0)*swing
		macro.position = pivot + Vector3(5.6*sin(angle),0.43,5.6*cos(angle))
		macro.look_at(pivot)
		close.render_target_update_mode = SubViewport.UPDATE_ONCE
		await RenderingServer.frame_post_draw
		if not camera.is_current(): return fail("production camera lost")
		var pose := rig.get_bone_global_pose(stage.body_study.head)
		left = minf(left,stage.gaze_yaw)
		right = maxf(right,stage.gaze_yaw)
		trace.store_line("%d\t%.8f\t%s\t%s\t%s\t%s" % [i,stage.gaze_yaw,pose,camera.global_transform,camera.fov,macro.global_transform])
		if i%36==0:
			print("HOOD_TAKE ",i," target=",pivot," yaw=",stage.gaze_yaw," apex=",macro.unproject_position(rig.to_global(Vector3(0,2.773,0.38))))
		if board.get_texture().get_image().save_jpg(out.path_join("play%03d.jpg"%i),0.955)!=OK:
			return fail("write table")
		if close.get_texture().get_image().save_jpg(out.path_join("near%03d.jpg"%i),0.96)!=OK:
			return fail("write portrait")
	trace.close()
	if left > -0.11 or right < 0.11: return fail("missing head turn")
	print("HOOD_PASS ",FRAMES," ",left," ",right)
	close.queue_free()
	await tree.process_frame
	tree.quit()
