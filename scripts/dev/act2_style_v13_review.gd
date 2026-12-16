extends SceneTree
## Isolated Southern Road presentation review. No progression or player save writes.

var out: String
var plates: Dictionary
var streams: Dictionary
const ROOT := "res://docs/qa/arena_scale_pass/v13/"

func load_plate(path: String) -> ImageTexture:
	var img := Image.new()
	var err := img.load_webp_from_buffer(FileAccess.get_file_as_bytes(ROOT + path + ".webp"))
	assert(err == OK and img.get_size() == Vector2i(1280,720))
	return ImageTexture.create_from_image(img)

func sample_pair(b: Control) -> void:
	var clock: float = b.combat_elapsed
	var poses := []
	for u in b.units:
		if is_instance_valid(u): poses.append([u, u.global_transform, u.hp, u.alive])
	paused = true
	for v in ["main", "v13"]:
		b.battle_backdrop.texture = plates[v]
		await process_frame
		await RenderingServer.frame_post_draw
		var frame := root.get_texture().get_image()
		frame.convert(Image.FORMAT_RGB8)
		assert(frame.get_size() == Vector2i(1280,720))
		streams[v].store_buffer(frame.get_data())
		assert(b.combat_elapsed == clock)
		for pose in poses:
			var u: BattleUnit = pose[0]
			assert(pose == [u, u.global_transform, u.hp, u.alive])
	paused = false


func _initialize() -> void:
	call_deferred("run")

func actor(layer: Image, u: BattleUnit) -> void:
	var center = Vector2i((u.global_position + Vector2(0, 36)).round())
	var radius = maxf(22.0, u.body_radius * 1.05)
	for x in range(-45, 46):
		for y in range(-14, 15):
			var d = Vector2(x, y / 0.30).length()
			if d > radius + 10: continue
			var c = Color(0, 0, 0, 0.21)
			if d < radius + 4: c.a = 0.526
			if d < radius * 0.66: c.a = 0.64
			if abs(d - radius) < 1.0: c = c.blend(Color(0.20, 0.58, 1, 0.73) if u.team == 0 else Color(0.95, 0.20, 0.16, 0.73))
			var p = center + Vector2i(x, y)
			layer.set_pixelv(p, layer.get_pixelv(p).blend(c))
	var s: Sprite2D = u.art_sprite
	var im = s.texture.get_image()
	im.convert(Image.FORMAT_RGBA8)
	if s.flip_h: im.flip_x()
	var r = s.get_rect()
	var bounds = (s.global_transform * r).intersection(Rect2(0, 0, 1280, 720))
	var inv = s.global_transform.affine_inverse()
	for y in range(floori(bounds.position.y), ceili(bounds.end.y)):
		for x in range(floori(bounds.position.x), ceili(bounds.end.x)):
			var v = inv * Vector2(x + 0.5, y + 0.5)
			if not r.has_point(v): continue
			var c = im.get_pixelv(Vector2i((v - r.position) / r.size * Vector2(im.get_size())))
			if c.a > 0.0: layer.set_pixel(x, y, layer.get_pixel(x, y).blend(c))
	print(u.visual_role, " ", s.global_position, " angle ", s.global_rotation)

func snapshot(b: Control, key: String, phase: String) -> void:
	# Diagnostic layer uses live transforms and poses with simplified floor markers.
	paused = true
	var formation: Array = b.units.filter(func(u): return is_instance_valid(u) and u.alive)
	formation.sort_custom(func(p, q): return p.global_position.y < q.global_position.y)
	var layer := Image.create_empty(1280, 720, false, Image.FORMAT_RGBA8)
	var poses := []
	for u in formation:
		actor(layer, u)
		poses.append([u.global_transform, u.art_sprite.global_transform, u.art_sprite.texture, u.hp])
	var error := layer.save_png(out.path_join(key + "_" + phase + ".png"))
	assert(error == OK)
	var alternatives := plates
	for version in alternatives:
		b.battle_backdrop.texture = alternatives[version]
		if DisplayServer.get_name() != "headless":
			await process_frame
			await RenderingServer.frame_post_draw
			var frame := root.get_texture().get_image()
			var saved := frame.save_png(out.path_join("%s_%s_%s.png" % [key, phase, version]))
			assert(saved == OK)
		for i in formation.size():
			var u: BattleUnit = formation[i]
			assert(poses[i] == [u.global_transform,u.art_sprite.global_transform,u.art_sprite.texture,u.hp])
	print("MATCH ", key, " ", phase, " ", b.combat_elapsed, " ", formation.size(), " actors ", alternatives.keys())
	# Keep the new plate throughout the battle after the comparison.
	paused = false

func run() -> void:
	out = OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute(out)
	root.size = Vector2i(1280,720)
	var state := root.get_node("RunState")
	var catalog := preload("res://scripts/core/act2_southern_road_run.gd")
	var rooms := {"act2_snare_on_trail":"snare_on_trail", "act2_broken_signpost":"broken_signpost"}
	for id: String in rooms:
		var key: String = rooms[id]
		state.reset_run()
		seed(283)
		state.choose_protagonist("knight")
		state.recruit_companion("ranger","Scale QA")
		state.recruit_companion("mage","Scale QA")
		state.active_card_id = id
		state.select_encounter("")
		state.combat_formation_by_card[id] = 0
		var b := load("res://scenes/battle/battle.tscn").instantiate() as Control
		b.set_script(load("res://scripts/dev/act2_deck_battle.gd"))
		for card in catalog.CATALOG.data:
			if card.id == id:
				b.road_card = card
				break
		b.road_facts = {}
		assert(b.road_card.id == id)
		b.isolated_encounter_review = true
		root.add_child(b)
		for n in 12: await process_frame
		assert(b.encounter.encounter_id == id and b.units.size() == 5)
		assert(b._get_combat_bounds() == Rect2(110,310,1060,132))
		assert(b.battle_backdrop.texture.resource_path.ends_with("/"+key+".webp"))
		var prev := "v6" if key == "broken_signpost" else "v8"
		plates = {"main": b.battle_backdrop.texture, prev: load_plate(key + "_" + prev), "v13": load_plate(key)}
		await snapshot(b, key, "prep")
		if DisplayServer.get_name() != "headless":
			for v in ["main", "v13"]:
				var filename := OS.get_cmdline_user_args()[1].path_join(key + "_" + v + ".rgb")
				streams[v] = FileAccess.open(filename, FileAccess.WRITE)
				assert(streams[v] != null)
		b.combat_plan_controller.start_planned_battle()
		var ready := false
		var fight := false
		var n := 0
		for tick in 3600:
			await process_frame
			if b.battle_finished: break
			if not b.combat_live: continue
			if not ready and b.combat_elapsed >= 1.27:
				if key == "snare_on_trail":
					assert(b.trap_armed and not b.trap_consumed and is_instance_valid(b.trap_marker) and b.trap_marker.visible)
					print("TRAP ", b.trap_marker.global_position, " ", b.trap_armed, " ", b.trap_consumed)
				await snapshot(b, key, "ready")
				ready = true
			if not fight and b.combat_elapsed >= 2.3:
				await snapshot(b, key, "fight")
				fight = true
			if not streams.is_empty() and n < 210 and n % 2 == 0:
				await sample_pair(b)
			n += 1
		assert(ready and fight and n >= 210)
		for v in streams:
			assert(streams[v].get_position() == 105 * 1280 * 720 * 3)
			streams[v].close()
		streams.clear()
		plates.clear()
		assert(b.battle_finished)
		print("FINISHED ", key, " ", b.combat_elapsed)
		b.queue_free()
		await process_frame
		await process_frame
	await root.get_node("SoundDirector").release_for_exit()
	OS.delay_msec(160)
	await process_frame
	print("ACT2_STYLE_V13_OK")
	quit()
