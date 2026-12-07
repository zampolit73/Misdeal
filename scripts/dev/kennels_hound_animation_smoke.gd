extends SceneTree
## Actual Godot atlas, QA catalog and animated preview; no framebuffer claim.
const PREVIEW := "res://scenes/dev/kennels_hound_animation_preview.tscn"
const HANDLER_PREVIEW := "res://scenes/dev/kennels_handler_animation_preview.tscn"
const CATALOG := preload("res://scripts/dev/qa_hub_catalog.gd")

func _initialize() -> void:
	_run.call_deferred()

func _require(ok: bool, reason: String) -> bool:
	if not ok:
		push_error("KENNELS_HOUND_SMOKE_FAIL: " + reason)
		quit(1)
	return ok

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var handler := "handler" in args
	var path := HANDLER_PREVIEW if handler else PREVIEW
	var route_id := "diversity33:kennels_handler_b" if handler else "diversity32:kennels_hound_b"
	var role := "qa_kennels_handler_b" if handler else "qa_kennels_hound_b"
	var destination := ""
	for arg in args:
		if arg != "handler":
			destination = arg
	if not destination.is_empty():
		if not _require(DisplayServer.get_name() != "headless" and DirAccess.make_dir_recursive_absolute(destination) == OK, "real native output directory"):
			return
	var route_found := false
	for entry: Dictionary in CATALOG.entries():
		if entry.id == route_id:
			route_found = entry.scene == path and entry.isolated and entry.group == "АНИМАЦИИ"
	if not _require(route_found, "isolated F6 route"):
		return
	var preview := (load(path) as PackedScene).instantiate()
	root.add_child(preview)
	await process_frame
	if not _require(preview.frames != null and preview.sprites.size() == 4, "strict atlas and four sprites"):
		return
	for state_index in range(5):
		preview.play_state(state_index)
		var name: String = preview.STATES[state_index]
		var count: int = preview.COUNTS[state_index]
		if not _require(preview.frames.get_frame_count(name) == count and preview.frames.get_animation_loop(name) == (state_index < 2), "clip count and loop " + name):
			return
		await process_frame
		preview.step_frame(1)
		for cel in range(count):
			for i in range(4):
				var actor: AnimatedSprite2D = preview.sprites[i]
				if not _require(actor.animation == name and actor.frame == preview.sprites[0].frame and actor.flip_h == (i >= 2) and not actor.is_playing(), "same exact cel, both facings and pause"):
					return
			if not destination.is_empty():
				await RenderingServer.frame_post_draw
				var image := root.get_texture().get_image()
				if not _require(image != null and image.get_size() == Vector2i(1280,720), "exact native framebuffer"):
					return
				if not _require(image.save_png(destination.path_join("%s_%02d.png" % [name, preview.sprites[0].frame])) == OK, "save native frame"):
					return
			preview.step_frame(1)
		preview.toggle_pause()
		if not _require(preview.sprites[0].is_playing(), "resume"):
			return
	# The candidate must never register in the shared runtime library.
	var lib := preload("res://scripts/battle/unit_animation_library.gd")
	if not _require(lib.get_frames(role) == null, "no live role registration"):
		return
	if not destination.is_empty():
		print("KENNELS_HANDLER_NATIVE_GALLERY_PASS: 25 native 1280x720 gallery frames, not combat or motion acceptance" if handler else "KENNELS_HOUND_NATIVE_GALLERY_PASS: 25 native 1280x720 gallery frames, not combat or motion acceptance")
	print(("KENNELS_HANDLER_SMOKE_PASS" if handler else "KENNELS_HOUND_SMOKE_PASS") + ": 5 states / 25 distinct strict cels / 4 actual sprites / step, pause, resume / isolated F6 route")
	preview.queue_free()
	await process_frame
	quit(0)
