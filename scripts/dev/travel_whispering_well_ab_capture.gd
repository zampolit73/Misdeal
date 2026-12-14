extends SceneTree
## Native 1280x720 A/B frame capture for the isolated Travel experiment.
const PREVIEW := preload("res://scenes/dev/travel_whispering_well_ab_preview.tscn")
const TIMES := [0.65, 1.15, 2.50, 3.22, 3.55, 4.18, 5.12, 6.20]
const CONTACT_TIMES := [0.65, 2.50, 3.55, 5.12]
var destination := ""

func _initialize() -> void:
	call_deferred("run")


func run() -> void:
	var args := OS.get_cmdline_user_args()
	destination = args[0] if not args.is_empty() else OS.get_user_data_dir().path_join("travel_well_ab")
	DirAccess.make_dir_recursive_absolute(destination)
	var preview := PREVIEW.instantiate()
	root.add_child(preview)
	await process_frame
	if not preview.ready_for_review:
		push_error("Travel Well A/B preview did not initialize.")
		quit(1)
		return
	preview.set_process(false)
	await process_frame
	await RenderingServer.frame_post_draw
	await process_frame
	await RenderingServer.frame_post_draw
	for variant in ["A", "B"]:
		preview.set_variant(variant)
		for time in TIMES:
			preview.sample(time)
			await process_frame
			await RenderingServer.frame_post_draw
			var frame := root.get_texture().get_image()
			if frame.get_size() != Vector2i(1280, 720):
				push_error("Unexpected capture size: %s" % frame.get_size())
				quit(1)
				return
			var name := "%s_%03d.png" % [variant, roundi(time * 100.0)]
			assert(frame.save_png(destination.path_join(name)) == OK, "Could not save " + name)
	_build_contact_sheet()
	var manifest := {
		"scene": "whispering_well",
		"outcome": "rescue_gold",
		"party": ["knight", "ranger", "mage"],
		"resolution": [1280, 720],
		"times_seconds": TIMES,
		"A": "Current production Road V5 film and camera.",
		"B": "Same film and authored timing with a held close camera and low-ground mist.",
		"production_integrated": false
	}
	var file := FileAccess.open(destination.path_join("manifest.json"), FileAccess.WRITE)
	file.store_string(JSON.stringify(manifest, "  "))
	preview.queue_free()
	await process_frame
	await process_frame
	print("TRAVEL_WELL_AB_CAPTURE_PASS: 16 native frames; 1280x720; identical authored action and actor timeline.")
	quit()


func _build_contact_sheet() -> void:
	var sheet := Image.create(1280, CONTACT_TIMES.size() * 360, false, Image.FORMAT_RGBA8)
	for row in CONTACT_TIMES.size():
		var time: float = float(CONTACT_TIMES[row])
		for column in 2:
			var variant := "A" if column == 0 else "B"
			var name := "%s_%03d.png" % [variant, roundi(time * 100.0)]
			var frame := Image.load_from_file(destination.path_join(name))
			assert(frame != null and frame.get_size() == Vector2i(1280, 720), "Missing contact frame " + name)
			frame.resize(640, 360, Image.INTERPOLATE_LANCZOS)
			sheet.blit_rect(frame, Rect2i(0, 0, 640, 360), Vector2i(column * 640, row * 360))
	assert(sheet.save_png(destination.path_join("comparison_contact.png")) == OK)
