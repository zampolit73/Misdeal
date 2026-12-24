extends Node
var folder := OS.get_environment("WINDOW_OUT")
func _ready() -> void:
	if not folder.is_empty() and OS.get_user_data_dir().begins_with("/tmp/misdeal-film-"):
		_run.call_deferred()

func _run() -> void:
	for i in 16:
		await RenderingServer.frame_post_draw
	RunState.reset_run()
	assert(RunState.choose_protagonist("knight"))
	RunState.gold = 37
	var take := OS.get_environment("WINDOW_CITY")
	var count := int(take.substr(3))
	RunState.wizard_wager_slots.clear()
	RunState.wizard_meddling_slots.clear()
	var ids := ["whispering_well","moon_seal","bone_patrol","ash_rest","rattling_bridge","bone_crush","black_altar","chained_prisoner","iron_wall","last_bell","bone_tax","echo_crypt"]
	for slot in count:
		var id: String = ids[slot]
		if slot==count-1 and count in [4,9]:
			var old := preload("res://scripts/table/journey_thread.gd").snapshot(RunState,1,count,id)
			old.art = load(RunState.get_card(id).art_path)
			old.session = RunState.get_meta("battle_plan_drafts",{})
			RunState.set_meta("ux21_selected",old)
		RunState.active_card_id = id
		RunState.last_battle_won = true
		RunState.complete_active_card()
		RunState.camp_stop.clear()
	RunState.fate_spread_last_milestone_shown = count
	assert(RunState.cards_resolved==count)
	RunState.current_offer_ids.assign(["lost_purse","graveyard_ambush"])
	if count==12:
		RunState.current_offer_ids.assign(["bone_warden"])
	assert(get_tree().change_scene_to_file("res://scenes/table/table.tscn")==OK)
	await get_tree().scene_changed
	for i in 2:
		await RenderingServer.frame_post_draw
	var table := get_tree().current_scene
	var stage := table.get_node("DealerHall")
	var actor: Node = stage.body_study
	var rig: Skeleton3D = actor.rig
	var original: Camera3D = stage.camera
	var viewport := get_viewport()
	var rim: Mesh = stage.get_node("TurnedRim").mesh
	assert(is_equal_approx(rim.get_aabb().size.x,8.736))
	var views: Array[SubViewport] = []
	var lenses: Array[Camera3D] = []
	for side: float in [-1.0,1.0]:
		var window := SubViewport.new()
		window.size = Vector2i(540,756)
		window.world_3d = original.get_world_3d()
		window.msaa_3d = Viewport.MSAA_4X
		window.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		add_child(window)
		var lens := Camera3D.new()
		window.add_child(lens)
		lens.current = true
		lens.global_transform = original.global_transform
		var pixel := 2.0*original.near*tan(deg_to_rad(original.fov*0.5))/720.0
		lens.set_frustum(234.0*pixel,Vector2(397*side,178)*pixel,original.near,original.far)
		views.append(window)
		lenses.append(lens)
	var samples := []
	var file := FileAccess.open(folder.path_join("view.jsonl"),FileAccess.WRITE)
	for j in 111:
		await RenderingServer.frame_post_draw
		if j<3:
			continue
		var i := j-3
		if take.begins_with("new"):
			samples.append(stage.watch.finish.get_shader_parameter("district_id"))
		assert(stage.camera==original and viewport.get_camera_3d()==original and stage.get_node("TurnedRim").mesh==rim)
		file.store_line(JSON.stringify([i,str(original.global_transform),original.fov,str(actor.global_transform),str(rig.get_bone_global_pose(actor.head)),str(rig.get_bone_global_pose(actor.wrists[0])),str(rig.get_bone_global_pose(actor.wrists[1])),str(stage.get_node("TurnedRim").global_transform)]))
		assert(viewport.get_texture().get_image().save_jpg(folder.path_join("seat_%03d.jpg"%i),0.976)==OK)
		for k in 2:
			assert(views[k].get_texture().get_image().save_jpg(folder.path_join("window%d_%03d.jpg"%[k,i]),0.984)==OK)
	file.close()
	if take.begins_with("new"):
		print("DISTRICTS ",count," ",samples[0]," ",samples[23]," ",samples[-1])
		assert(samples[-1]==(2.0 if count>=9 else 1.0))
		if count in [4,9]:
			assert(samples[0]<samples[23] and samples[23]<samples[-1])
		else:
			assert(samples[0]==2.0)
		assert(stage.watch.chimneys.size()==12)
	print("CITY_PASS ",OS.get_environment("WINDOW_CITY"))
	get_tree().quit()
