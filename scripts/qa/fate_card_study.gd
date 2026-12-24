extends Node
## Disposable, isolated Godot film. Never used as a gameplay autoload.
var out := OS.get_environment("CARD_OUT")
var take := OS.get_environment("CARD_TAKE")

func _ready() -> void:
	if not out.is_empty() and OS.get_user_data_dir().begins_with("/tmp/misdeal-card-"):
		_run.call_deferred()

func _run() -> void:
	for i in 16:
		await RenderingServer.frame_post_draw
	RunState.reset_run()
	assert(RunState.choose_protagonist("knight"))
	RunState.wizard_wager_slots.clear()
	RunState.wizard_meddling_slots.clear()
	var profile := OS.get_environment("CARD_PROFILE")
	var last := "echo_crypt" if profile.ends_with("B") else "cursed_armory"
	for id: String in ["whispering_well","moon_seal","bone_patrol","ash_rest","rattling_bridge","bone_crush","black_altar","chained_prisoner","iron_wall","last_bell","bone_tax",last]:
		RunState.active_card_id = id
		RunState.last_battle_won = true
		RunState.complete_active_card()
		RunState.camp_stop.clear()
	RunState.fate_spread_last_milestone_shown = 12
	RunState.current_offer_ids.assign(["bone_warden"])
	assert(get_tree().change_scene_to_file("res://scenes/table/table.tscn")==OK)
	await get_tree().scene_changed
	for i in 36:
		await RenderingServer.frame_post_draw
	var stage := get_tree().current_scene.get_node("DealerHall")
	var ring := stage.get_node("FateCircle")
	assert(ring.count==12)
	assert(RunState.resolved_card_ids[11]==last)
	if profile.begins_with("new"):
		assert(ring.get("_haunted")==profile.ends_with("C"))
		for id: String in ["wizard_tithe","bone_tax","curse_forge","cursed_armory","cursed_kennels","echo_crypt","death_wager"]:
			var data := RunState.get_card(id)
			assert(ring.call("_uses_haunt",id,data.type_label)==(id not in ["echo_crypt","death_wager"]))
		print("FATE_PROFILE_PASS ",last)
	var actor: Node = stage.body_study
	var rig: Skeleton3D = actor.rig
	var original: Camera3D = stage.camera
	var view := get_viewport()
	var rim: Mesh = stage.get_node("TurnedRim").mesh
	assert(is_equal_approx(rim.get_aabb().size.x,8.736))
	var history := RunState.fate_choice_history.duplicate(true)
	if take == "close":
		var lens := Camera3D.new()
		stage.add_child(lens)
		view.canvas_cull_mask = 0
		lens.fov = 35.0
		lens.position = Vector3(-0.84,3.04,0.72)
		lens.look_at(Vector3(-1.58,1.43,-1.47))
		lens.make_current()
	ring.age = -0.39
	ring.waiting = false
	var touches := 0
	var file := FileAccess.open(out.path_join(take+".jsonl"),FileAccess.WRITE)
	for i in 108:
		await RenderingServer.frame_post_draw
		var cam := view.get_camera_3d()
		var piece: Sprite3D = ring.cards[11]
		var centre := cam.unproject_position(piece.global_position)
		file.store_line(JSON.stringify([i,ring.age,str(cam.global_transform),cam.fov,centre.x,centre.y,str(piece.transform),str(ring.cards[12].transform)]))
		var image := view.get_texture().get_image()
		assert(image.save_jpg(out.path_join("%s_%03d.jpg"%[take,i]),0.985)==OK)
		if ring.age>=0.07 and ring.age<0.18:
			var wrist := rig.to_global(rig.get_bone_global_pose(actor.wrists[0]).origin)
			var corner := piece.to_global(Vector3(0.455,0.685,0.0))
			assert(corner.distance_to(wrist+Vector3(0.14696,0.01156,0.669))<0.004)
			touches+=1
		if take == "game":
			assert(cam==original)
	file.close()
	assert(touches>=2 and actor.hands.grip==0.0 and actor.hands.hush==0.0)
	assert(stage.get_node("TurnedRim").mesh==rim and stage.camera==original)
	assert(history==RunState.fate_choice_history)
	print("CARD_STUDY_PASS ", take, " contacts=",touches," title=",ring.captions)
	get_tree().quit()
