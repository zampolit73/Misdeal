extends SceneTree
## Real isolated preview: actual Godot atlas/controls and optional native screenshots.
const PREVIEW := "res://scenes/dev/armory_plate_animation_preview.tscn"
const ARMORER_PREVIEW := "res://scenes/dev/armory_armorer_animation_preview.tscn"
const WATCHMAN_PREVIEW := "res://scenes/dev/armory_watchman_animation_preview.tscn"
const BATTERY_OPERATOR_PREVIEW := "res://scenes/dev/battery_operator_animation_preview.tscn"
const BATTERY_SENTRY_PREVIEW := "res://scenes/dev/battery_sentry_animation_preview.tscn"
const CATALOG := preload("res://scripts/dev/qa_hub_catalog.gd")
const LIBRARY := preload("res://scripts/battle/unit_animation_library.gd")
var checks := 0
var prefix := "ARMORY_PLATE"

func _initialize() -> void:
	_run.call_deferred()

func _require(ok: bool, reason: String) -> bool:
	checks += 1
	if not ok:
		push_error(prefix + "_SMOKE_FAIL: " + reason)
		quit(1)
	return ok

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var armorer := "armorer" in args
	var watchman := "watchman" in args
	var operator := "battery_operator" in args
	var sentry := "battery_sentry" in args
	prefix = "BATTERY_SENTRY" if sentry else ("BATTERY_OPERATOR" if operator else ("ARMORY_WATCHMAN" if watchman else ("ARMORY_ARMORER" if armorer else "ARMORY_PLATE")))
	var path := BATTERY_SENTRY_PREVIEW if sentry else (BATTERY_OPERATOR_PREVIEW if operator else (WATCHMAN_PREVIEW if watchman else (ARMORER_PREVIEW if armorer else PREVIEW)))
	var route_id := "diversity62:battery_sentry_a" if sentry else ("diversity61:battery_operator_a" if operator else ("diversity41:armory_watchman_b" if watchman else ("diversity40:armory_armorer_b" if armorer else "diversity39:armory_plate_b")))
	var destination := ""
	for arg in args:
		if arg not in ["armorer", "watchman", "battery_operator", "battery_sentry"]:
			destination = arg
	if not destination.is_empty():
		if not _require(DisplayServer.get_name() != "headless" and DirAccess.make_dir_recursive_absolute(destination) == OK, "real native output directory"):
			return
	var found := false
	for entry: Dictionary in CATALOG.entries():
		if entry.id == route_id:
			found = entry.scene == path and entry.isolated and entry.group == "АНИМАЦИИ"
	if not _require(found, "F6 isolated route"):
		return
	var preview := (load(path) as PackedScene).instantiate()
	root.add_child(preview)
	await process_frame
	if not _require(preview.frames != null and preview.sprites.size() == 4, "strict atlas and four actual sprites"):
		return
	var expected_scale: float = preview.SENTRY_SCALE if sentry else (preview.OPERATOR_SCALE if operator else (preview.WATCHMAN_SCALE if watchman else (preview.ARMORER_SCALE if armorer else preview.PLATE_SCALE)))
	for i in range(4):
		var sprite: AnimatedSprite2D = preview.sprites[i]
		if not _require(sprite.scale.is_equal_approx(Vector2.ONE * expected_scale * (3.0 if i % 2 == 0 else 1.0)), "exact stand-in display scale"):
			return
	for row in range(5):
		var state: String = preview.STATES[row]
		var count: int = preview.COUNTS[row]
		preview.play_state(row)
		if not _require(preview.frames.get_frame_count(state) == count and preview.frames.get_animation_loop(state) == (row < 2) and is_equal_approx(preview.frames.get_animation_speed(state), preview.FPS[row]), "count, cadence and loop " + state):
			return
		preview.step_frame(-preview.sprites[0].frame)
		for col in range(count):
			var painted: Array[Rect2] = []
			for i in range(4):
				var sprite: AnimatedSprite2D = preview.sprites[i]
				if not _require(sprite.animation == state and sprite.frame == col and sprite.flip_h == (i < 2) and not sprite.is_playing(), "exact paused cel / facing"):
					return
				var tile: AtlasTexture = preview.frames.get_frame_texture(state, col)
				if not _require(tile.region.size == Vector2(preview.CELL) and tile.filter_clip and sprite.texture_filter == CanvasItem.TEXTURE_FILTER_NEAREST, "wide cell and nearest image"):
					return
				var region: Rect2i = Rect2i(tile.region)
				var bounds := tile.atlas.get_image().get_region(region).get_used_rect()
				var ground: float = preview.gallery_ground(i)
				var actual_ground: float = sprite.position.y + (bounds.end.y - 0.5 - preview.CELL.y / 2.0) * sprite.scale.y
				if not _require(is_equal_approx(actual_ground, ground), "exact sole / ground alignment"):
					return
				var left: float = preview.CELL.x - bounds.end.x if sprite.flip_h else bounds.position.x
				var offset := Vector2(left, bounds.position.y) - Vector2(preview.CELL) / 2.0
				var box := Rect2(sprite.position + offset * sprite.scale, Vector2(bounds.size) * sprite.scale)
				if not _require(Rect2(36, 76, 1208, 502).encloses(box), "no cropping or header collision"):
					return
				for previous: Rect2 in painted:
					if not _require(not box.intersects(previous), "no facing/scale overlap"):
						return
				painted.append(box)
			if not destination.is_empty():
				await RenderingServer.frame_post_draw
				var image := root.get_texture().get_image()
				if not _require(image != null and image.get_size() == Vector2i(1280,720), "real framebuffer"):
					return
				if not _require(image.save_png(destination.path_join("%s_%02d.png" % [state,col])) == OK, "native PNG"):
					return
			preview.step_frame(1)
		preview.toggle_pause()
		if not _require(preview.sprites[0].is_playing(), "resume playback"):
			return
		# Normal cadence playback at the fixed 60 Hz test timebase; no
		# synthetic frame selection. All poses should actually be visited.
		preview.play_state(row)
		var visited := {}
		var saw_wrap := false
		var last := 0
		var ticks := ceili(float(count) / float(preview.FPS[row]) * 60.0) + 10
		for tick in range(ticks):
			await process_frame
			var actor: AnimatedSprite2D = preview.sprites[0]
			visited[actor.frame] = true
			saw_wrap = saw_wrap or actor.frame < last
			last = actor.frame
			for sprite: AnimatedSprite2D in preview.sprites:
				if not _require(sprite.frame == actor.frame and sprite.animation == state, "continuous synchronized facing / scale"):
					return
		if not _require(visited.size() == count and saw_wrap == (row < 2), "natural playback reaches all cels / correct wrap"):
			return
		if row >= 2 and not _require(preview.sprites[0].frame == count - 1 and not preview.sprites[0].is_playing(), "one-shot stops on last cel"):
			return
	if not _require(LIBRARY.get_frames(preview.candidate_role()) == null, "candidate not registered in live role cache"):
		return
	if not destination.is_empty():
		print(prefix + "_NATIVE_GALLERY_PASS: 25 actual 1280x720 frames")
	print(prefix + "_SMOKE_PASS: ", checks, " checks; 25 cels / 5 states / 4 sprites / continuous play + controls")
	preview.queue_free()
	await process_frame
	quit(0)
