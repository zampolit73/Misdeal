extends SceneTree
## Paired presentation probes only. No runtime changes.
var out: String

func _initialize() -> void:
	call_deferred("run")

func frame(name: String) -> void:
	if DisplayServer.get_name() == "headless":
		return
	await process_frame
	await RenderingServer.frame_post_draw
	var im := root.get_texture().get_image()
	var result := im.save_png(out.path_join(name + ".png"))
	assert(result == OK)

func pair(b: Control, quay: bool, key: String) -> void:
	paused = true
	var poses := []
	for u in b.units:
		poses.append([u.global_transform, u.art_sprite.global_transform, u.art_sprite.texture, u.hp])
	var before := b.battle_backdrop.scale as Vector2
	var origin: Vector2 = b.battle_backdrop.position
	var numbers := {}
	for label in get_nodes_in_group("combat_float_readouts"):
		if label.text.begins_with("-"):
			numbers[label.get_parent()] = label.get_parent().modulate.a
	await frame(key + "_a")
	if quay:
		b.battle_backdrop.scale = Vector2.ONE * 1.065
		b.battle_backdrop.position.y -= b.battle_backdrop.size.y * 0.065
	else:
		assert(not numbers.is_empty())
		for anchor in numbers:
			anchor.modulate.a = minf(1.0, numbers[anchor] / 0.32)
			print("READOUT ", key, " ", anchor.get_node("FloatLabel").text, " ", anchor.global_position, " ", numbers[anchor], " -> ", anchor.modulate.a)
	await frame(key + "_b")
	b.battle_backdrop.scale = before
	b.battle_backdrop.position = origin
	for anchor in numbers:
		anchor.modulate.a = numbers[anchor]
	for i in poses.size():
		var u: BattleUnit = b.units[i]
		assert(poses[i] == [u.global_transform, u.art_sprite.global_transform, u.art_sprite.texture, u.hp])
	print("MATCH ", key, " ", b.combat_elapsed)
	paused = false

func run() -> void:
	out = OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute(out)
	root.size = Vector2i(1280, 720)
	var state := root.get_node("RunState")
	var catalog := preload("res://scripts/core/act2_southern_road_run.gd")
	for quay in [true, false]:
		var id := "act2_false_receipt" if quay else "act2_white_dust"
		state.reset_run()
		seed(283)
		state.choose_protagonist("knight")
		state.recruit_companion("ranger", "Scale QA")
		state.recruit_companion("mage", "Scale QA")
		state.active_card_id = id
		state.select_encounter("res://resources/encounters/" + id + ".tres" if quay else "")
		state.combat_formation_by_card[id] = 0
		var b := load("res://scenes/battle/battle.tscn").instantiate() as Control
		b.set_script(load("res://scripts/dev/act2_red_sails_battle.gd" if quay else "res://scripts/dev/act2_deck_battle.gd"))
		if not quay:
			for row in catalog.CATALOG.data:
				if row.id == id: b.road_card = row
			b.road_facts = {}
		b.isolated_encounter_review = true
		root.add_child(b)
		for i in 12: await process_frame
		assert(b.encounter.encounter_id == id)
		if quay:
			print("QUAY ", b.battle_backdrop.pivot_offset, " size ", b.battle_backdrop.size)
			await pair(b, true, "quay_prep")
		else:
			var path := OS.get_cmdline_user_args()[1]
			var im := Image.load_from_file(path)
			assert(im.get_size() == Vector2i(1280, 720))
			b.battle_backdrop.texture = ImageTexture.create_from_image(im)
		b.combat_plan_controller.start_planned_battle()
		var count := 0
		for i in 2400:
			await process_frame
			if b.battle_finished: break
			if quay and count == 0 and b.combat_elapsed >= 2.3:
				await pair(b, true, "quay_fight")
				count += 1
			if not quay and count < 2:
				for label in get_nodes_in_group("combat_float_readouts"):
					if not label.text.begins_with("-"): continue
					var alpha: float = label.get_parent().modulate.a
					if count == 0 and alpha > 0.40 and alpha <= 0.49:
						await pair(b, false, "chalk_mid")
						count += 1
						break
					if count == 1 and alpha > 0.16 and alpha <= 0.23:
						await pair(b, false, "chalk_end")
						count += 1
						break
		assert(b.battle_finished and count == (1 if quay else 2))
		b.queue_free()
		await process_frame
		await process_frame
	await root.get_node("SoundDirector").release_for_exit()
	OS.delay_msec(160)
	print("VISIBILITY_V7_OK")
	quit()
