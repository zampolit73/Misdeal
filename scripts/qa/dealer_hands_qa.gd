extends Node
## Disposable autoload in the pinned engine. The production camera and
## the player's save are never used for inspection or timing control.
var out := OS.get_environment("MISDEAL_HANDS_TEST")

func _ready() -> void:
	if not out.is_empty() and OS.get_user_data_dir().begins_with("/tmp/misdeal-hands-"):
		_run.call_deferred()
		get_tree().create_timer(50.0).timeout.connect(func(): get_tree().quit(2))

var quick := OS.get_environment("MISDEAL_PREVIEW_TAKE")
var metrics: FileAccess
var last_sample := 0
var last_take := ""

func _shot(take: String, i: int) -> void:
	if metrics == null:
		metrics = FileAccess.open(out.path_join("frames.jsonl"),FileAccess.WRITE)
	var stamp := Time.get_ticks_usec()
	var cam := get_viewport().get_camera_3d()
	metrics.store_line(JSON.stringify({
		"take":take,"frame":i,
		"interval_us":stamp-last_sample if last_take==take else 0,
		"camera":str(cam.global_transform) if cam else "",
		"fov":cam.fov if cam else 0.0,
		"draws":RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME),
		"primitives":RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME),
		"texture_bytes":RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TEXTURE_MEM_USED),
		"video_bytes":RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_VIDEO_MEM_USED)
	}))
	last_take = take
	last_sample = stamp
	var image := get_viewport().get_texture().get_image()
	assert(image.save_jpg(out.path_join("%s_%03d.jpg"%[take,i]),0.967)==OK)

func _run() -> void:
	for i in 16:
		await RenderingServer.frame_post_draw
	RunState.reset_run()
	assert(RunState.choose_protagonist("knight"))
	RunState.gold = 37
	RunState.current_offer_ids.assign(["lost_purse","graveyard_ambush"])
	assert(get_tree().change_scene_to_file("res://scenes/table/table.tscn")==OK)
	await get_tree().scene_changed
	for i in 38:
		await RenderingServer.frame_post_draw
	var table := get_tree().current_scene
	var stage := table.get_node("DealerHall")
	var actor: Node = stage.body_study
	var rig: Skeleton3D = actor.rig
	var original: Camera3D = stage.camera
	var viewport := get_viewport()
	var saved := viewport.canvas_cull_mask
	var lens := Camera3D.new()
	stage.add_child(lens)
	lens.fov = 34.0
	var wrist: Array[Vector3] = []
	for i in 2:
		var joint := rig.get_bone_global_pose(actor.wrists[i])
		wrist.append(rig.to_global(joint.origin))
		print("WRIST ",i," ",wrist[i]," ",rig.global_transform)
	var fingers = actor.hands
	assert(fingers.middle.size()==8 and fingers.tips.size()==8 and fingers.thumbs.size()==2)
	for j in 8:
		assert(rig.get_bone_parent(fingers.tips[j])==fingers.middle[j])
		assert(rig.get_bone_parent(fingers.middle[j])==actor.digits[j])
	var offers: Array = RunState.current_offer_ids.duplicate()
	for take: String in ["table","drum","stone","lift","candle","return","medium"]:
		if quick!="" and quick!=take:
			continue
		var hand := 1 if take=="stone" or take=="candle" else 0
		var side := float(hand*2-1)
		var target := wrist[hand]+Vector3(side*0.023,-0.035,0.708)
		var closeup := take!="table" and take!="return"
		if closeup:
			lens.make_current()
			viewport.canvas_cull_mask = 0
		else:
			original.make_current()
			viewport.canvas_cull_mask = saved
		var frames := 72 if closeup else 36
		var peak := 0.0
		var curl := 0.0
		var height := 9.0
		for i in frames:
			var u := smoothstep(0.0,1.0,float(i)/(frames-1))
			if take=="drum" or take=="stone" or take=="candle" or take=="medium":
				stage.inspected = -1
				stage.hovered = -1
				actor._line_age = 99.0
				actor.idle_age = (8.5 if hand==1 else 4.94)+i/24.0
			if take=="table":
				stage.inspected = 0 if i<25 else -1
			if take=="lift" and i==9:
				stage.selected = 1
				stage.gesture_age = 0.0
			if take=="lift" and i==43:
				stage.selected = -1
			var offset := Vector3(-0.62+1.14*u,1.56-0.52*u,1.49-0.16*u)
			if take=="stone":
				offset = Vector3(-0.56+0.84*u,1.72-0.19*u,0.88-0.27*u)
				target = wrist[hand]+Vector3(0.0,0.018,0.765)
			elif take=="lift":
				offset = Vector3(-1.52+1.03*u,0.84+0.55*u,1.84)
				target = wrist[hand]+Vector3(0.12,0.145,0.62)
			elif take=="candle":
				offset = Vector3(-1.79+0.91*u,0.90+0.22*u,1.92)
			if take=="medium":
				target = wrist[0]+Vector3(0.61,0.15,0.68)
				offset = Vector3(-0.74+0.74*u,2.38,2.86)
			lens.global_position = target+offset
			lens.look_at(target)
			await RenderingServer.frame_post_draw
			_shot(take,i)
			for j in 4:
				var index := hand*4+j
				var point := rig.to_global(rig.get_bone_global_pose(fingers.tips[index])*fingers.pads[index])
				height = minf(height,point.y)
				curl = maxf(curl,rig.get_bone_pose_rotation(fingers.middle[index]).get_angle())
			var actual := rig.to_global(rig.get_bone_global_pose(actor.wrists[hand]).origin)
			peak = maxf(peak,actual.distance_to(wrist[hand]))
		print("HAND_TAKE ",take," peak=",peak," curl=",curl," pad=",height)
		assert(height>=1.086)
		if take=="drum" or take=="stone":
			assert(peak<0.005 and curl>0.10)
		if take=="lift":
			assert(peak>0.12 and curl>0.25)
	if quick!="":
		assert(quick in ["table","medium","stone"] and metrics!=null)
		metrics.close()
		print("DF55_DRAFT ",quick)
		get_tree().quit()
		return
	# Sample revealed outcomes without editing the player's ledger.
	for cue: String in ["fury","smirk"]:
		actor.react_to(cue)
		viewport.canvas_cull_mask = 0
		lens.make_current()
		lens.position = wrist[1]+Vector3(-0.82,1.16,2.47)
		lens.look_at(wrist[1]+Vector3(0.0,0.0,0.70))
		for i in 50:
			await RenderingServer.frame_post_draw
			_shot(cue,i)
			for k in 8:
				var pad := rig.to_global(rig.get_bone_global_pose(fingers.tips[k])*fingers.pads[k])
				assert(pad.y>=1.086)
			if i==17:
				assert(fingers.outcome*(-1.0 if cue=="fury" else 1.0)>0.9)
	original.make_current()
	viewport.canvas_cull_mask = saved
	lens.queue_free()
	assert(viewport.get_camera_3d()==original and RunState.current_offer_ids==offers)
	assert(table.can_open_table_modal())
	await _deal()
	metrics.close()
	print("DEALER_HANDS_PASS")
	get_tree().quit()


func _deal() -> void:
	RunState.reset_run()
	assert(RunState.choose_protagonist("knight"))
	RunState.wizard_wager_slots.clear()
	RunState.wizard_meddling_slots.clear()
	for id: String in ["whispering_well","moon_seal","bone_patrol","ash_rest","rattling_bridge","bone_crush","black_altar","chained_prisoner","iron_wall","last_bell","bone_tax","echo_crypt"]:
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
	var actor: Node = stage.body_study
	var rig: Skeleton3D = actor.rig
	var lens := Camera3D.new()
	stage.add_child(lens)
	var original: Camera3D = stage.camera
	var view := get_viewport()
	var mask := view.canvas_cull_mask
	var rim: Mesh = stage.get_node("TurnedRim").mesh
	assert(is_equal_approx(rim.get_aabb().size.x,8.736))
	var history := RunState.fate_choice_history.duplicate(true)
	for take: String in ["grip","deal"]:
		ring.age = -0.39
		ring.waiting = false
		if take=="grip":
			view.canvas_cull_mask = 0
			lens.make_current()
			lens.fov = 32
			lens.position = Vector3(-1.02,1.89,1.18)
			lens.look_at(Vector3(-2.19,1.37,-0.99))
		else:
			view.canvas_cull_mask = mask
			original.make_current()
		var touches := 0
		for i in 58:
			await RenderingServer.frame_post_draw
			_shot(take,i)
			if ring.age>=0.07 and ring.age<0.18:
				var wrist := rig.to_global(rig.get_bone_global_pose(actor.wrists[0]).origin)
				var corner: Vector3 = ring.cards[11].to_global(Vector3(0.455,0.685,0.0))
				assert(corner.distance_to(wrist+Vector3(0.14696,0.01156,0.669))<0.004)
				touches+=1
			if ring.age>0.64 and ring.age<0.91:
				assert(actor.hands.hush>0.98)
		assert(touches>=2 and actor.hands.grip==0.0 and actor.hands.hush==0.0)
		assert(stage.get_node("TurnedRim").mesh==rim and stage.camera==original)
		assert(history==RunState.fate_choice_history)
		print("GRIP_PASS ",take," contacts=",touches)
	lens.queue_free()
