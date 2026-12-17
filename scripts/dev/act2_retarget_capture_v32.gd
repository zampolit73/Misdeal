extends "res://scripts/dev/act2_retarget_review_v32.gd"

# Render through the killing blow, including frames after battle_finished.
var current: Control
var frame_number := 0
var recording := false

func configure_trial(b: Control, version: String) -> void:
	super.configure_trial(b, version)
	current = b
	frame_number = 0
	recording = false

func snapshot(b: Control) -> PackedByteArray:
	if b.combat_elapsed >= 3.70: recording = true
	return super.snapshot(b)

func strike(attacker: BattleUnit, victim: BattleUnit, amount: float, stage: Node2D) -> void:
	super.strike(attacker, victim, amount, stage)
	if attacker.visual_role == "knight":
		print("BLOW ", version_index, " ", frame_number, " ", current.combat_elapsed, " ", stage.display_point(attacker), " ", stage.display_point(victim))

func save_frame() -> void:
	if not recording or not is_instance_valid(current): return
	if version_index == 1 and current.battle_finished and not current.get_node("ResultOverlay").visible:
		for actor: BattleUnit in current.units:
			if is_instance_valid(actor):
				assert(not actor.name_label.is_visible_in_tree() and not actor.health_bar.is_visible_in_tree())
	var image := root.get_texture().get_image()
	assert(image.get_size() == size)
	image.convert(Image.FORMAT_RGB8)
	var output := FileAccess.open(args[0].path_join("%d.rgb" % version_index), FileAccess.READ_WRITE)
	assert(output != null)
	output.seek_end()
	output.store_buffer(image.get_data())
	output.close()
	frame_number += 1

func finish_capture() -> void:
	for i in 36:
		await process_frame
		var shown: bool = current.get_node("ResultOverlay").visible
		if i == 0 or i == 14 or i == 35:
			print("RESULT ", version_index, " ", i, " ", shown)
			assert(shown == (version_index == 0 or i == 35))
	recording = false
	print("FRAMES ", version_index, " ", frame_number)

func run() -> void:
	for frame in 12: await process_frame
	assert(DisplayServer.get_name() != "headless")
	root.size = size
	injured = true
	var key := "act2_sack_under_canvas"
	group_counts[key] = [[0,0],[0,0],[0,0],[0,0],[0,0],[0,0]]
	RenderingServer.frame_post_draw.connect(save_frame)
	await compare(key, PARTIES[0])
	RenderingServer.frame_post_draw.disconnect(save_frame)
	current = null
	history.clear()
	previous.clear()
	slots.clear()
	images.clear()
	await root.get_node("SoundDirector").release_for_exit()
	# Let delayed death sounds and scene timers expire before shutting down.
	for i in 180: await process_frame
	OS.delay_msec(180)
	print("CAPTURE OK ", ticks)
	quit()
