extends Node
## Disposable autoload in the pinned engine. The production camera and
## the player's save are never used for inspection or timing control.
var out := OS.get_environment("MISDEAL_HANDS_TEST")

func _ready() -> void:
	if not out.is_empty() and OS.get_user_data_dir().begins_with("/tmp/misdeal-hands-"):
		_run.call_deferred()
		get_tree().create_timer(35.0).timeout.connect(func(): get_tree().quit(2))

func _shot(take: String, i: int) -> void:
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
	for take: String in ["table","drum","stone","lift","candle","return"]:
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
			if take=="drum" or take=="stone" or take=="candle":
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
	lens.queue_free()
	assert(viewport.get_camera_3d()==original and RunState.current_offer_ids==offers)
	assert(table.can_open_table_modal())
	print("DEALER_HANDS_PASS")
	get_tree().quit()
