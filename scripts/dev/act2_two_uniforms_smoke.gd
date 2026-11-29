extends SceneTree
## godot --headless --path . --script res://scripts/dev/act2_two_uniforms_smoke.gd
var passed := 0
var failed := 0

func _initialize() -> void:
	call_deferred("_run")

func check(ok: bool, message: String) -> void:
	if ok:
		passed += 1
	else:
		failed += 1
		push_error("ACT2_TWO_UNIFORMS " + message)

func _run() -> void:
	var state := root.get_node("RunState")
	var saved_cards: Array = state.ACT1_CARD_IDS.duplicate()
	var services := [
		load("res://scripts/core/run_save_service.gd").instance(),
		load("res://scripts/core/wizard_archive.gd").instance(),
		load("res://scripts/memory/memory_profile.gd").instance()
	]
	for service in services:
		check(service.path.is_empty(), "persistent path must be empty")
		if not service.path.is_empty():
			quit(1)
			return
	var lib := load("res://scripts/battle/unit_animation_library.gd")
	for role in ["royal_deserter_shield","road_deserter_crossbow"]:
		var frames: SpriteFrames = lib.get_frames(role)
		check(frames != null and lib.is_polished_enemy_frames(role,frames), role + " actual authored library")
		if frames == null:
			quit(1)
			return
		for animation in {"idle":4,"walk":6,"attack":6,"hit":3,"death":6}:
			var counts := {"idle":4,"walk":6,"attack":6,"hit":3,"death":6}
			check(frames.get_frame_count(animation) == counts[animation], role + " " + animation)
			for i in range(frames.get_frame_count(animation)):
				var texture := frames.get_frame_texture(animation,i) as AtlasTexture
				check(texture != null and texture.region.size == Vector2(96,96), role + " cell size")
	var scene := load("res://scenes/dev/act2_two_uniforms_preview.tscn") as PackedScene
	check(scene != null,"F6 scene loads")
	if scene == null:
		quit(1)
		return
	var screen: Control = scene.instantiate()
	root.add_child(screen)
	await process_frame
	var card: RunCardData = load("res://resources/cards/act2_two_uniforms.tres")
	var catalog := load("res://scripts/ui/card_art_catalog.gd")
	var art: Texture2D = catalog.get_run_card_texture(card.card_id)
	check(not state.CARD_PATHS.has(card.card_id), "approved art is not an Act I card")
	check(card.art_path.ends_with("act2_two_uniforms_approved_option3.webp.b64"), "selected source path")
	check(art != null and art.get_size() == Vector2(448,274), "approved art decodes at native size")
	var source := Marshalls.base64_to_raw(FileAccess.get_file_as_string(card.art_path).strip_edges())
	var digest := HashingContext.new()
	digest.start(HashingContext.HASH_SHA256)
	digest.update(source)
	check(digest.finish().hex_encode() == "1d107ff527f5877e1392f14c13e2033e98f362bc1366a98da3b53bb59b363435", "exact selected WebP bytes")
	check(screen.card_preview.has_node("DS3CardFrame"), "native production card skin")
	check(screen.card_preview.get_node("Art").texture == art, "visible art uses production catalog")
	check(screen.card_preview.get_node("Title").text == card.title and screen.card_preview.get_node("Type").text == card.type_label, "actual card data")
	# Native engine simulation at 4x, solo and three-hero party. All six
	# combinations must load/return, but two run their actual combat to result.
	Engine.time_scale = 4.0
	var outcomes: Array[bool] = []
	for spec in [[1,0],[2,0],[3,0],[1,1],[2,1],[3,1]]:
		var ok: bool = screen.launch_review(spec[0],spec[1])
		check(ok,"launch %s" % [spec])
		if not ok:
			break
		await process_frame
		var battle: Control = screen.review_battle
		check(battle.encounter.encounter_id == "act2_two_uniforms","real encounter")
		check(battle.enemy_formation_variant == spec[1],"formation deterministic")
		check(battle.battle_backdrop.arena_id == "act2_golden_harvest","native arena")
		check(battle.battle_backdrop.texture != null,"arena texture")
		check(battle.units.size() == spec[0]+2,"native roster")
		check(is_instance_valid(battle.combat_plan_controller),"production planning")
		check(not state.has_active_card() and state.ACT1_CARD_IDS == saved_cards,"Act I deck untouched")
		for actor in battle.units:
			check(actor.sprite_frames != null,"native sprite frames")
		if spec == [1,0] or spec == [3,1]:
			battle.combat_plan_controller.start_planned_battle()
			var deadline := Time.get_ticks_msec()+45000
			while not battle.battle_finished and Time.get_ticks_msec() < deadline:
				await process_frame
			check(battle.battle_finished,"real combat completed %s" % [spec])
			if not battle.battle_finished:
				break
			outcomes.append(state.last_battle_won)
		else:
			# Result routing check for each shape, without claiming simulated fights.
			battle._finish_battle(spec[0] > 1)
		# Give the audio mixer real time to drain the just-finished voices.
		await create_timer(0.35, true, false, true).timeout
		check(not state.last_deal_pending and not state.run_failed,"no Last Deal or defeat routing")
		if state.last_battle_won:
			check(battle.continue_button.visible and battle.continue_button.text == "К ОБЗОРУ","isolated victory")
			battle._on_continue_pressed()
		else:
			check(battle.last_deal_refuse_button.visible and not battle.last_deal_accept_button.visible,"isolated defeat")
			battle._on_last_deal_refuse_pressed()
		await process_frame
		await process_frame
		check(screen.review_battle == null and screen.menu.visible,"back to F6 menu")
		for service in services:
			check(service.path.is_empty(),"still no persistence")
	Engine.time_scale = 1.0
	check(outcomes.size() == 2,"two natural combat results")
	print("ACT2_TWO_UNIFORMS_SMOKE: %d passed, %d failed; natural outcomes %s." % [passed,failed,outcomes])
	screen.queue_free()
	await process_frame
	await create_timer(0.5, true, false, true).timeout
	quit(1 if failed else 0)
