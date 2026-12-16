extends SceneTree
func _initialize() -> void:
	run.call_deferred()
func run() -> void:
	var dir := OS.get_cmdline_user_args()[0]
	var preview := (load("res://scenes/dev/travel_road_v5_preview.tscn") as PackedScene).instantiate()
	root.add_child(preview)
	preview.scene_index=1
	preview.action="gift_upgrade"
	preview.companion=true
	preview.party_index=6
	preview._replay()
	preview.paused=true
	for tick in [251,269,285,303,318,337,355,371,386,410,442,286,0]:
		preview._sample(tick/100.0)
		await process_frame
		await RenderingServer.frame_post_draw
		if not preview.stage.available or not is_instance_valid(preview.stage.well_gift):
			quit(1)
			return
		if root.get_texture().get_image().save_png(dir.path_join("frame_%d.png"%tick))!=OK:
			quit(1)
			return
	preview.free()
	await process_frame
	print("F6_GIFT_PASS")
	quit()
