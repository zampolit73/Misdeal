extends "res://scripts/qa/act_one_film.gd"
## Branch-only stills. The real table and a second camera see the very same
## room on a single draw. No camera or light overrides on the player view.
const SIZE := Vector2i(1920,1080)
const TICKS := 36
const OFFERS := ["whispering_well","bone_patrol"]


func start() -> void:
	await tree.process_frame
	var cut := OS.get_environment("WIZARD_CUT")
	if cut not in ["O","A","B","C"]: return fail("unknown mantle")
	RunState.reset_run()
	seed(781)
	if not RunState.choose_protagonist("knight"): return fail("knight unavailable")
	RunState.current_offer_ids.assign(OFFERS)
	if tree.change_scene_to_file("res://scenes/table/table.tscn")!=OK: return fail("table scene")
	await tree.scene_changed
	var table := tree.current_scene
	var board := get_viewport()
	board.warp_mouse(Vector2(24,407))
	# TablePresentation mounts DealerHall on a deferred call.
	for i in range(TICKS-1):
		await tree.process_frame
	var hall := table.get_node_or_null("DealerHall")
	if hall==null or hall.body_study==null: return fail("3D dealer unavailable")
	var play: Camera3D = hall.camera

	# Keep both hands and the crown in frame. Only the diagnostic view
	# uses this lens. Reuse the production environment and culling layers.
	var close := SubViewport.new()
	close.size = SIZE
	close.world_3d = play.get_world_3d()
	close.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(close)
	var near := Camera3D.new()
	near.cull_mask = play.cull_mask
	near.environment = play.environment
	close.add_child(near)
	near.position = Vector3(0,3.40,4.85)
	near.look_at(Vector3(0,2.69,-1.5))
	near.fov = 37.8
	near.current = true

	# Another viewport copies the player projection without any CanvasLayer.
	# Capture the original UI frame as well, even where it covers the coat.
	var clean := SubViewport.new()
	clean.size = SIZE
	clean.world_3d = play.get_world_3d()
	clean.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(clean)
	var same := Camera3D.new()
	clean.add_child(same)
	same.current = true
	# After the deal, before the first idle blink. Both offers stay live.
	await tree.process_frame
	same.cull_mask = play.cull_mask
	same.environment = play.environment
	same.keep_aspect = play.keep_aspect
	same.set_perspective(play.fov,play.near,play.far)
	same.global_transform = play.global_transform
	same.h_offset = play.h_offset
	same.v_offset = play.v_offset
	clean.render_target_update_mode = SubViewport.UPDATE_ONCE
	close.render_target_update_mode = SubViewport.UPDATE_ONCE
	await RenderingServer.frame_post_draw
	if board.get_camera_3d()!=play or close.get_camera_3d()!=near: return fail("incorrect camera")
	if not table.can_open_table_modal() or hall.selected>=0: return fail("table unavailable")
	for i in OFFERS.size():
		if table.offer_buttons[i].get_meta("card_id","")!=OFFERS[i]: return fail("offer changed")
	var witness := FileAccess.open(out.path_join("pose.tsv"),FileAccess.WRITE)
	if witness==null: return fail("pose output")
	witness.store_line("table\t%s\t%d\t%.7f\t%s"%[str(OFFERS),TICKS,hall.clock,str(hall.body_study.hearth)])
	if not same.global_transform.is_equal_approx(play.global_transform): return fail("lens drift")
	for view in [board,close,clean]:
		var tag := "play" if view==board else ("near" if view==close else "clean")
		var cam: Camera3D = view.get_camera_3d()
		var capture: Image = view.get_texture().get_image()
		if capture==null or capture.get_size()!=SIZE: return fail(tag+" resolution")
		if capture.save_png(out.path_join(tag+".png"))!=OK: return fail(tag+" output")
		witness.store_line("%s\t%s\t%.4f\t%s"%[tag,str(SIZE),cam.fov,str(cam.global_transform)])
		print("CAMERA ",tag," ",cam.fov," ",cam.global_transform)

	# Compare the actual anatomical poses, not the simulated cloth bones.
	var actor = hall.body_study
	var rig: Skeleton3D = actor.rig
	var bones := [actor.chest,actor.head]
	for elbow: int in actor.elbows:
		bones.append(rig.get_bone_parent(elbow))
	for group in [actor.elbows,actor.wrists,actor.eyes,actor.digits,actor.hands.tips,actor.hands.thumbs]:
		for joint: int in group:
			bones.append(joint)
	for joint: int in bones:
		var pose := rig.global_transform*rig.get_bone_global_pose(joint)
		if not pose.is_finite(): return fail("non-finite bone")
		witness.store_line("%s\t%s"%[rig.get_bone_name(joint),str(pose)])
	for lamp: Light3D in hall.dealer_keys:
		witness.store_line("light\t%s\t%s\t%.7f"%[str(lamp.global_transform),str(lamp.light_color),lamp.light_energy])
	witness.close()
	print("MANTLE_PASS ",cut," ",hall.clock," ",bones.size()," bones")
	clean.queue_free()
	close.queue_free()
	tree.quit()
