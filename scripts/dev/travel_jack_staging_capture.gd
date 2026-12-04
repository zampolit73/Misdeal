extends "res://scripts/dev/travel_batch03_capture.gd"
## Matched ordinary Jack recruitment, full trio. Fixed-time diagnostic film;
## both variants use the exact same live event, real renderer and party.
const FRAME_COUNT := 199 # 0..6.6 seconds, inclusive, at 30 Hz.
const KEY_FRAMES := [30, 34, 35, 36, 39, 75, 145]

func run() -> void:
	var args := OS.get_cmdline_user_args()
	assert(args.size() == 2 and args[0].is_absolute_path())
	assert(args[1] in ["baseline", "candidate"])
	assert(OS.get_user_data_dir().begins_with("/tmp/misdeal-control-jack-"))
	_dest = args[0]
	_render = DisplayServer.get_name() != "headless"
	if not _render:
		process_frame.connect(func() -> void: RenderingServer.frame_post_draw.emit())
	DirAccess.make_dir_recursive_absolute(_dest.path_join("frames"))
	DirAccess.make_dir_recursive_absolute(_dest.path_join("keyframes"))
	_state = root.get_node("RunState")
	var save_service := load("res://scripts/core/run_save_service.gd") as Script
	var save: RefCounted = save_service.new()
	_prepare("jack", "recruited", "+jack animal", 15)
	_state.recruit_companion("knight", "QA")
	_state.recruit_companion("mage", "QA")
	assert(_state.party_roles == ["ranger","knight","mage"])
	change_scene_to_file(EVENT)
	await _wait_for(EVENT, false)
	var event := current_scene
	var choice: String = BATCH.scene_for("jack").states.recruited.choice
	var button := _button(event, "jack", choice)
	assert(button != null and not button.disabled)
	var before := _economy()
	button.pressed.emit()
	var after := _economy()
	button.pressed.emit()
	assert(_economy() == after and _check_effect("jack", "recruited", before, after))
	event.continue_button.pressed.emit()
	event.continue_button.pressed.emit()
	var view := await _wait_for("", true)
	assert(view != null and view.available and view.use_cinematic_v5 and view.context.visual_action == "recruited")
	assert(view.context.party_roles == _state.party_roles and view.context.jack_companion)
	var film: Node2D = view.rescue_v5
	assert(is_instance_valid(film) and film.available and film.scene_id == "jack" and film.action == "recruited")
	view.set_process(false)
	var stream := FileAccess.open(_dest.path_join("telemetry.jsonl"), FileAccess.WRITE)
	assert(stream != null)
	var min_gap := INF
	var frames := 0
	for i in range(FRAME_COUNT):
		var t := float(i)/30.0
		assert(_check_v5_frame(view, film, view.context, t, "jack"))
		var feet := {}
		for role: String in film.roles:
			var p: Vector2 = film.party_feet[role]
			feet[role] = [p.x,p.y]
		var dog: Vector2 = film.jack_shadow.position
		if t <= film.ARRIVAL:
			min_gap = minf(min_gap,minf(feet.knight[0]-feet.ranger[0],feet.mage[0]-feet.knight[0]))
		stream.store_line(JSON.stringify({"frame":i,"time":t,"feet":feet,"jack":[dog.x,dog.y],"dog_visible":film.jack.visible,"camera":[film.world.position.x,film.world.position.y,film.world.scale.x],"party":film.visible_roles}))
		assert(_economy() == after)
		if _render:
			await RenderingServer.frame_post_draw
			var image := root.get_texture().get_image()
			assert(image.get_size() == Vector2i(1280,720))
			assert(image.save_jpg(_dest.path_join("frames/%05d.jpg" % i), 0.91) == OK)
			if i in KEY_FRAMES:
				assert(image.save_png(_dest.path_join("keyframes/%05d.png" % i)) == OK)
			frames += 1
	stream.close()
	assert(_check_v5_frame(view,film,view.context,3.21,"jack"))
	assert(_check_v5_frame(view,film,view.context,3.22,"jack"))
	var finishes := [0]
	view.finished.connect(func(): finishes[0] += 1)
	view.elapsed = view.duration()-0.03
	view.set_process(true)
	await _wait_for(TABLE,false)
	assert(finishes[0] == 1 and _economy() == after)
	var saved: Dictionary = save.snapshot(_state)
	assert(save.validate(saved,_state) and save.apply_slot(_state,saved))
	change_scene_to_file(TABLE)
	await process_frame
	await process_frame
	assert(not root.has_node("TravelTransition") and _economy() == after)
	var result := {"variant":args[1],"mode":"native" if _render else "headless","samples":FRAME_COUNT,"native_frames":frames,"min_approach_gap":min_gap,"gold":_state.gold,"cards_resolved":_state.cards_resolved,"party":_state.party_roles,"jack":_state.has_jack_companion(),"finishes":finishes[0]}
	FileAccess.open(_dest.path_join("summary.json"),FileAccess.WRITE).store_string(JSON.stringify(result,"\t"))
	print("JACK_STAGING_%s_PASS: %s" % ["NATIVE" if _render else "HEADLESS", JSON.stringify(result)])
	quit(0)
