extends SceneTree
## Isolated Southern Road presentation review. No progression or player save writes.

var out: String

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
	var formation: Array = b.units.duplicate()
	formation.sort_custom(func(p, q): return p.global_position.y < q.global_position.y)
	var layer := Image.create_empty(1280, 720, false, Image.FORMAT_RGBA8)
	var poses := []
	for u in formation:
		actor(layer, u)
		poses.append([u.global_transform, u.art_sprite.global_transform, u.art_sprite.texture, u.hp])
	var error := layer.save_png(out.path_join(key + "_" + phase + ".png"))
	assert(error == OK)
	var original: Texture2D = b.battle_backdrop.texture
	var alternatives := {"main": original}
	var img := Image.new()
	var path := "res://docs/qa/arena_scale_pass/v9/%s.webp" % key.trim_suffix("_alt")
	var decode := img.load_webp_from_buffer(FileAccess.get_file_as_bytes(path))
	assert(decode == OK and img.get_size() == Vector2i(1280,720))
	if key == "pine_marks":
		var old := Image.load_from_file(OS.get_cmdline_user_args()[1])
		assert(old.get_size() == img.get_size())
		alternatives["v8"] = ImageTexture.create_from_image(old)
	alternatives["v9"] = ImageTexture.create_from_image(img)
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
	for key in ["guard_change", "guard_change_alt", "false_pass", "pine_marks"]:
		var source: String = key.trim_suffix("_alt")
		var id := "act2_" + source
		var variant := 1 if key == "guard_change_alt" else 0
		state.reset_run()
		seed(283)
		state.choose_protagonist("knight")
		state.recruit_companion("ranger","Scale QA")
		state.recruit_companion("mage","Scale QA")
		state.active_card_id = id
		state.select_encounter("")
		state.combat_formation_by_card[id] = variant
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
		assert(b.encounter.encounter_id == id and b.units.size() == (6 if source == "guard_change" else 5))
		assert(b.enemy_formation_variant == variant)
		assert(b._get_combat_bounds() == Rect2(110,310,1060,132))
		assert(b.battle_backdrop.texture.resource_path.ends_with("/"+source+".webp"))
		var original: Texture2D = b.battle_backdrop.texture
		await snapshot(b, key, "prep")
		b.combat_plan_controller.start_planned_battle()
		for n in 420:
			await process_frame
			if b.combat_live and b.combat_elapsed >= 1.27: break
		print("READY ", b.combat_live, " ", b.combat_elapsed)
		assert(b.combat_live and b.combat_elapsed >= 1.27)
		b.battle_backdrop.texture = original
		await snapshot(b, key, "ready")
		for n in 240:
			await process_frame
			if b.combat_live and b.combat_elapsed >= 2.3: break
		assert(b.combat_live and b.combat_elapsed >= 2.3)
		b.battle_backdrop.texture = original
		await snapshot(b, key, "fight")
		for step in 3600:
			if b.battle_finished: break
			await process_frame
		assert(b.battle_finished)
		print("FINISHED ", key, " ", b.combat_elapsed)
		b.queue_free()
		await process_frame
		await process_frame
	await root.get_node("SoundDirector").release_for_exit()
	OS.delay_msec(160)
	await process_frame
	print("ACT2_STYLE_V9_OK")
	quit()
