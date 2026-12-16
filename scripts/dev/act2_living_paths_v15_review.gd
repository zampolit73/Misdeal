extends SceneTree
## Capture the same pose and background with and without the proposed presentation.
var sample_size := Vector2i(1280,720)
const VERSIONS := ["before", "after"]
var streams := {}
var output: String
var native := false
var last_progress := 0

func _process(_delta: float) -> bool:
	if last_progress > 0 and Time.get_ticks_msec() - last_progress > 45000:
		push_error("No progress in the paired capture for 45 seconds")
		quit(1)
	return false

func _initialize() -> void:
	call_deferred("run")

func check_edge(line: Line2D) -> void:
	var edge := line.get_node("ContrastEdge") as Line2D
	assert(edge.points == line.points and edge.visible and edge.show_behind_parent)
	assert(edge.global_transform == line.global_transform and edge.width > line.width)

func capture(b: Control, key: String, n: int, still: bool) -> void:
	var clock: float = b.combat_elapsed
	var air: float = b.battle_backdrop.living_elapsed
	var poses := []
	var labels := []
	for u in b.units:
		if is_instance_valid(u):
			poses.append([u, u.global_transform, u.art_sprite.texture, u.hp, u.alive])
	for label in get_nodes_in_group("combat_float_readouts"):
		if label.get_parent().get_parent() == b.units_layer:
			labels.append([label, label.text, label.global_position, label.size, label.get_parent().modulate.a])
	paused = true
	for version in VERSIONS:
		var enabled: bool = version == "after"
		b.set_study_visible(enabled)
		if native:
			await process_frame
			await RenderingServer.frame_post_draw
			var frame := root.get_texture().get_image()
			frame.convert(Image.FORMAT_RGB8)
			assert(frame.get_size() == sample_size)
			if still:
				var saved := frame.save_png(output.path_join("%s_%03d_%s.png" % [key,n,version]))
				assert(saved == OK)
			if n != 999 and streams.has(version): streams[version].store_buffer(frame.get_data())
		assert(b.combat_elapsed == clock and b.battle_backdrop.living_elapsed == air)
		for pose in poses:
			var u: BattleUnit = pose[0]
			assert(pose == [u, u.global_transform, u.art_sprite.texture, u.hp, u.alive])
		for entry in labels:
			var l: Label = entry[0]
			assert(entry == [l, l.text, l.global_position, l.size, l.get_parent().modulate.a])
			if enabled and key == "white_dust" and l.text.begins_with("-"):
				print("DIGIT ", n, " ", l.text, " ", l.global_position, " ", l.size, " ", entry[4], " -> ", entry[4]*l.self_modulate.a)
			elif not enabled:
				assert(l.self_modulate.a == 1.0)
	if is_instance_valid(b.trap_marker) and b.trap_marker.visible:
		check_edge(b.trap_marker.get_child(0))
	if is_instance_valid(b._snare_ring) and b._snare_ring.visible:
		check_edge(b._snare_ring)
	if is_instance_valid(b._scout_ring) and b._scout_ring.visible:
		check_edge(b._scout_ring)
		if still: print("SCOUT ", n, " ", b._scout_ring.global_position, " ", b._scout_ring.points.size())
	if still: print("PAIR ", key, " ", n, " ", clock, "s")
	# frame_post_draw runs after gameplay processing. Resume at process_frame
	# so the scene advances one full tick before the next loop iteration.
	if native: await process_frame
	paused = false

func run() -> void:
	await process_frame
	native = DisplayServer.get_name() != "headless"
	if native: output = OS.get_cmdline_user_args()[0]
	var small := "960" in OS.get_cmdline_user_args()
	if small: sample_size = Vector2i(960,540)
	root.size = sample_size
	var state := root.get_node("RunState")
	var catalog := preload("res://scripts/core/act2_southern_road_run.gd")
	var rooms := ["snare_on_trail","broken_signpost"]
	if small: rooms.append_array(["white_dust","signal_horn"])
	for key: String in rooms:
		var id := "act2_" + key
		state.reset_run()
		seed(283)
		state.choose_protagonist("knight")
		state.recruit_companion("ranger","Scale QA")
		state.recruit_companion("mage","Scale QA")
		state.active_card_id = id
		state.select_encounter("")
		state.combat_formation_by_card[id] = 0
		var b := load("res://scenes/battle/battle.tscn").instantiate() as Control
		b.set_script(load("res://scripts/dev/act2_living_paths_v15.gd"))
		for card in catalog.CATALOG.data:
			if card.id == id: b.road_card = card
		b.road_facts = {}
		b.isolated_encounter_review = true
		root.add_child(b)
		for f in 12: await process_frame
		assert(b.encounter.encounter_id == id and b.battle_backdrop.texture is ImageTexture)
		assert(b.battle_backdrop.texture.get_size() == Vector2(1280,720))
		if key in ["snare_on_trail","broken_signpost"]:
			assert(is_instance_valid(b.scenery) and b.battle_backdrop.living_elapsed > 0)
		await capture(b,key,999,true)
		if native and not small:
			for version in VERSIONS:
				var path := OS.get_cmdline_user_args()[1].path_join(key + "_" + version + ".rgb")
				streams[version] = FileAccess.open(path, FileAccess.WRITE)
				assert(streams[version] != null)
		b.combat_plan_controller.start_planned_battle()
		var n := 0
		for tick in 2400:
			last_progress = Time.get_ticks_msec()
			await process_frame
			if b.battle_finished: break
			if b.wave_intermission: b.combat_plan_controller.start_planned_battle()
			if not b.combat_live: continue
			if n < 240 and b.combat_elapsed + 0.0001 < float(n) / 60.0: continue
			if n < 240 and n % 2 == 0:
				if absf(b.combat_elapsed - float(n) / 60.0) > 0.0001:
					push_error("Capture drift at %d, clock %f" % [n, b.combat_elapsed])
					quit(1)
					return
				var still := n in [104,138,158,228] if key == "white_dust" else n in [40,78,138,210]
				if still or not small: await capture(b,key,n,still)
				if key == "snare_on_trail" and n == 78:
					assert(b.trap_armed and b.trap_marker.visible and not b.trap_consumed)
					print("ARMED ", b.trap_marker.global_position)
			n += 1
		assert(b.battle_finished and n >= 240)
		if key == "signal_horn":
			assert(b.objective_recovered and b.encounter.second_wave_unit_paths.size() == 1)
			assert(not is_instance_valid(b._scout_ring) or not b._scout_ring.is_visible_in_tree())
		if key == "snare_on_trail":
			assert(b.trap_hits == 1 and not b.trap_marker.visible)
		for v in streams:
			assert(streams[v].get_position() == 120 * 1280 * 720 * 3)
			streams[v].close()
		streams.clear()
		print("FINISHED ", key, " ", n)
		b.queue_free()
		await process_frame
		await process_frame
	await root.get_node("SoundDirector").release_for_exit()
	OS.delay_msec(180)
	print("ACT2_LIVING_V15_OK")
	quit()
