extends SceneTree
## Isolated Southern Road presentation review. No progression or player save writes.

const PLATES := preload("res://scripts/dev/act2_style_v12_plate.gd")

var out: String
var original: Texture2D
var control: ShaderMaterial
var candidate: Texture2D

func write_frame(stream: FileAccess) -> void:
	var im := root.get_texture().get_image()
	im.convert(Image.FORMAT_RGB8)
	assert(im.get_size() == Vector2i(1280, 720))
	stream.store_buffer(im.get_data())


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
	var source := key.trim_suffix("_solo")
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
	var bg = b.battle_backdrop
	var clock: float = bg.living_elapsed
	for version in ["main","v12"]:
		PLATES.apply(bg, source, original if version == "main" else candidate, control, version == "v12")
		if DisplayServer.get_name() != "headless":
			await process_frame
			await RenderingServer.frame_post_draw
			var frame := root.get_texture().get_image()
			var saved := frame.save_png(out.path_join("%s_%s_%s.png" % [key, phase, version]))
			assert(saved == OK)
		for i in formation.size():
			var u: BattleUnit = formation[i]
			assert(poses[i] == [u.global_transform,u.art_sprite.global_transform,u.art_sprite.texture,u.hp])
	assert(bg.living_elapsed == clock)
	if phase == "prep" and key == source and DisplayServer.get_name() != "headless":
		# Fixed poses, change only the material clock at thirty samples per second.
		var film := FileAccess.open(OS.get_cmdline_user_args()[1].path_join(key + "_fx.rgb"), FileAccess.WRITE)
		for i in 90:
			bg.material.set_shader_parameter("elapsed", clock + float(i) / 30.0)
			await RenderingServer.frame_post_draw
			write_frame(film)
			await process_frame
		film.close()
		bg.material.set_shader_parameter("elapsed", clock)
		bg.set_living_enabled(false)
		await RenderingServer.frame_post_draw
		var still := root.get_texture().get_image()
		var saved := still.save_png(out.path_join(key + "_static.png"))
		assert(saved == OK)
		bg.set_living_enabled(true)
		assert(bg.living_elapsed == clock)
	print("MATCH ", key, " ", phase, " ", b.combat_elapsed, " ", formation.size(), " actors")
	# Keep the new plate throughout the battle after the comparison.
	if DisplayServer.get_name() != "headless": await process_frame
	paused = false

func run() -> void:
	out = OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute(out)
	root.size = Vector2i(1280,720)
	var state := root.get_node("RunState")
	var catalog := preload("res://scripts/core/act2_southern_road_run.gd")
	await process_frame
	for key: String in ["two_captains_yard", "gart_xiii", "gart_xiii_solo"]:
		var source := key.trim_suffix("_solo")
		var id := "act2_" + source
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
		if id == catalog.BOSS_ID: b.road_card = catalog.BOSS
		b.road_facts = {"deserters_left": true} if key.ends_with("_solo") else {}
		assert(b.road_card.id == id)
		b.isolated_encounter_review = true
		root.add_child(b)
		for n in 12: await process_frame
		assert(b.encounter.encounter_id == id and b.units.size() == 5)
		assert(b.enemy_formation_variant == 0)
		assert(b._get_combat_bounds() == Rect2(110,310,1060,132))
		assert(b.battle_backdrop.texture.resource_path.ends_with("/"+source+".webp"))
		original = b.battle_backdrop.texture
		control = b.battle_backdrop.living_material
		candidate = PLATES.load_plate(source)
		await snapshot(b, key, "prep")
		var film: FileAccess
		if DisplayServer.get_name() != "headless" and key == source:
			film = FileAccess.open(OS.get_cmdline_user_args()[1].path_join(key + "_battle.rgb"), FileAccess.WRITE)
		var clash := false
		var wave_tick := -1
		var rage_tick := -1
		var late := false
		var second := -1
		b.combat_plan_controller.start_planned_battle()
		for n in 3000:
			await process_frame
			if b.battle_finished: break
			if b.combat_live and not clash and b.combat_elapsed >= 1.27:
				await snapshot(b, key, "clash")
				clash = true
			if b.wave_intermission:
				b.combat_plan_controller.start_planned_battle()
				second = n
			if b.battle_wave_index == 2 and b.combat_live:
				if wave_tick < 0:
					wave_tick = n
					var enemies: Array = b.units.filter(func(u): return u.team == 1 and u.alive)
					assert(enemies.size() == (1 if source != key else 2))
					print("WAVE ", key, " ", enemies.map(func(u): return u.visual_role), " tick ", n)
					await snapshot(b, key, "wave")
				if rage_tick < 0 and b.units.any(func(u): return u.visual_role == "gart" and u.enraged):
					rage_tick = n
					print("RAGE ", key, " tick ", n)
				if not late and ((source == "two_captains_yard" and n == wave_tick + 112) or (rage_tick >= 0 and n == rage_tick + 10)):
					await snapshot(b, key, "late")
					late = true
			if film and second >= 0 and (n-second) % 2 == 0:
				await RenderingServer.frame_post_draw
				write_frame(film)
		if film:
			print("FRAMES ", key, " ", film.get_position() / (1280*720*3))
			film.close()
		assert(clash and wave_tick > 0 and late)
		assert(b.battle_finished)
		print("FINISHED ", key, " ", b.combat_elapsed)
		b.queue_free()
		await process_frame
		await process_frame
	await root.get_node("SoundDirector").release_for_exit()
	OS.delay_msec(160)
	await process_frame
	print("ACT2_STYLE_V12_OK")
	quit()
