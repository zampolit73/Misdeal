extends Node
## Added as an autoload only in the CI checkout with a disposable user directory.
func _ready() -> void:
	if OS.get_environment("MISDEAL_F5_EVIDENCE").is_empty():
		return
	_check.call_deferred()


func _shot(label: String) -> void:
	await RenderingServer.frame_post_draw
	var target := OS.get_environment("MISDEAL_F5_EVIDENCE").path_join(label + ".png")
	assert(get_viewport().get_texture().get_image().save_png(target) == OK)


func _key() -> void:
	for down in [true, false]:
		var key := InputEventKey.new()
		key.keycode = KEY_F4
		key.pressed = down
		Input.parse_input_event(key)
		await get_tree().process_frame


func _check_counters(table: Node) -> void:
	for key in ["DeckCount", "DiscardCount"]:
		var count := table.get_node(key) as Label
		var caption := table.get_node(key + "Mask/HallCaption") as Label
		assert(caption.mouse_filter == Control.MOUSE_FILTER_IGNORE)
		assert(caption.get_theme_font("font") == count.get_theme_font("font"))
		var center := count.get_global_rect().get_center()
		assert(caption.get_global_rect().has_point(center))
		assert(absf(center.y - caption.get_global_rect().get_center().y) < 1)
		assert(count.get_theme_font_size("font_size") >= 18)
		var ink := caption.get_theme_font("font").get_string_size(caption.text, HORIZONTAL_ALIGNMENT_LEFT, -1, caption.get_theme_font_size("font_size"))
		var left := caption.get_theme_stylebox("normal").get_margin(SIDE_LEFT)
		assert(caption.horizontal_alignment == HORIZONTAL_ALIGNMENT_LEFT and left + ink.x <= 91)


# Compare the dressed waist in the current pose with the furthest point
# of the wooden rail. The dealer pivot alone cannot detect a protruding lapel.
func _check_waist(stage: Node, chair: MeshInstance3D) -> void:
	var rim := stage.get_node("TurnedRim") as MeshInstance3D
	var rail := rim.global_transform * rim.mesh.get_aabb()
	var top := stage.get_node("ApprovedArtTabletop") as MeshInstance3D
	var felt := top.global_transform * top.mesh.get_aabb()
	assert(felt.position.z > rail.position.z and felt.position.z < -2.35)
	assert((chair.global_transform * chair.mesh.get_aabb()).end.z < rail.position.z)
	var rig: Skeleton3D = stage.body_study.rig
	var nearest := -INF
	for key: String in ["Mantle","Mantlet","Cowl","ShoulderWrap"]:
		var panel := rig.get_node(key) as MeshInstance3D
		var skin := panel.skin
		var poses: Array[Transform3D] = []
		for b in skin.get_bind_count():
			var bone := skin.get_bind_bone(b)
			if skin.get_bind_name(b) != &"":
				bone = rig.find_bone(skin.get_bind_name(b))
			poses.append(rig.global_transform * rig.get_bone_global_pose(bone) * skin.get_bind_pose(b))
		for surface in panel.mesh.get_surface_count():
			var data := panel.mesh.surface_get_arrays(surface)
			var points: PackedVector3Array = data[Mesh.ARRAY_VERTEX]
			var bones: PackedInt32Array = data[Mesh.ARRAY_BONES]
			var weights: PackedFloat32Array = data[Mesh.ARRAY_WEIGHTS]
			for i in points.size():
				var p := Vector3.ZERO
				for k in range(i*4,i*4+4):
					if weights[k] > 0.0:
						p += weights[k] * (poses[bones[k]] * points[i])
				if p.y >= rail.position.y and p.y <= rail.end.y + 0.03:
					nearest = maxf(nearest,p.z)
	assert(is_finite(nearest) and nearest < rail.position.z - 0.05)
	print("WAIST_CLEARANCE ",chair.name," ",rail.position.z-nearest)


func _check_chair(stage: Node, road: bool) -> void:
	var chair := stage.get_node("RoadChair" if road else "DealersStall") as MeshInstance3D
	var box := chair.mesh.get_aabb()
	# 1.1 frame, in mesh space. Leaning on the seat only moves its transform.
	assert(box.position.distance_to(Vector3(-1.58,0.05,-4.02)) < 0.00001)
	assert(box.size.distance_to(Vector3(3.16,3.477,0.44852)) < 0.00001)
	assert(chair.mesh.get_surface_count() == 1 and chair.mesh.get_faces().size() <= 7400*3)
	assert(chair.transform.is_finite() and chair.rotation.length() < 0.025)
	assert(stage._seat_ready and not stage._seat_cloth.is_empty())
	var contact: Vector4 = stage._chair_finish.get_shader_parameter("back_load")
	assert(contact.is_finite() and contact.z >= 0.0 and contact.z <= 1.0 and contact.w == 1.0)
	for layer: ShaderMaterial in stage._seat_cloth:
		var plane: Vector4 = layer.get_shader_parameter("seat_plane")
		assert(plane.is_finite() and plane.z > 0.99)
	_check_waist(stage,chair)
	print("CHAIR_FIT ",chair.name," ",box," contact=",contact)


func _check_hall(table: Node) -> void:
	var voice := table.get_node("WizardLine") as Label
	assert(voice.position.y > 284 and voice.get_rect().end.y < 329)
	assert(table.get_node("HudPanel").get_theme_stylebox("panel") is StyleBoxEmpty)
	for i in range(1, 5):
		var icon := table.get_node("HudPanel/HallDecor/Icon%d" % i) as TextureRect
		assert(icon.is_visible_in_tree() and icon.texture != null and not icon.tooltip_text.is_empty())
		assert(icon.get_global_rect().position.x > 850)
	assert(table.get_node("HudPanel/MetricValue0").get_global_rect().end.x < 300)


func _check_hall_sizes(table: Node) -> void:
	var window := get_window()
	var original := window.size
	window.size = Vector2i(960, 540)
	await get_tree().process_frame
	await get_tree().process_frame
	_check_hall(table)
	await _shot("Misdeal_Table_D_960")
	var card := table.get_node("Cards/BonePatrolCard") as Button
	var lift := card.get_node("TableCardLift")
	lift.pose(1, Vector2(-1, -1))
	await get_tree().create_timer(0.27).timeout
	var voice := table.get_node("WizardLine") as Label
	assert(voice.get_rect().end.y < table.get_node("FateSpreadButton").position.y)
	await _shot("Misdeal_Table_D_Lift")
	lift.reset()
	window.size = original
	await get_tree().process_frame
	await get_tree().process_frame
	_check_hall(table)


# A regular fight carries the same grade on both tables. The full stakes
# now appear on the reading sheet while the offer itself shows diamonds.
func _check_offer_risk(table: Node) -> void:
	var card: Button = table.offer_buttons[1]
	var footer := card.get_node("Hint") as Label
	var grade: int = table._risk(RunState.get_card("bone_patrol"))
	assert(footer.text == "РИСК %d/3 · РАЗВИТИЕ" % grade)
	if OS.get_environment("MISDEAL_CARDS51") == "0":
		assert(footer.is_visible_in_tree() and footer.has_theme_stylebox_override("normal"))
		return
	const CHAPEL := preload("res://scripts/table/chapel_face.gd")
	var seal := card.get_node("PrintedFooterSeal") as TextureRect
	assert(grade in [1, 2, 3] and not footer.is_visible_in_tree())
	assert(seal.is_visible_in_tree() and seal.texture == CHAPEL.SEALS[grade])
	var sheet := table.get_node("ChapelReader/Reading1") as TextureRect
	for over in [true, false]:
		var motion := InputEventMouseMotion.new()
		motion.position = card.get_global_rect().get_center() if over else Vector2(640, 160)
		motion.global_position = motion.position
		get_viewport().push_input(motion, true)
		await get_tree().create_timer(0.24).timeout
		assert(sheet.is_visible_in_tree() == over)
		if over:
			var rank := sheet.get_node("Rank") as Label
			assert(rank.is_visible_in_tree() and rank.text.contains("Риск %d/3" % grade))
			assert(rank.get_line_count() == rank.get_visible_line_count())
			var reward := sheet.get_node("Terms/Award0") as Label
			assert(reward.is_visible_in_tree() and reward.text == "Развитие")
			assert(sheet.get_node("Terms/Icon0").texture == preload("res://assets/ui/table_hud_d/upgrades.png"))
			assert(sheet.mouse_filter == Control.MOUSE_FILTER_IGNORE)
	print("F5_CHAPEL_RISK_PASS ", "3D" if table.has_node("DealerHall") else "2D")


func _check() -> void:
	await get_tree().create_timer(1.1).timeout
	var menu := get_tree().current_scene
	assert(menu.has_node("DealerHall") and not menu.get_node("ApprovedSplash").visible)
	await _shot("Misdeal_Menu_3D")
	await _settings(menu, "Menu")
	menu.get_node("TableViewButton").pressed.emit()
	assert(not menu.has_node("DealerHall") and menu.get_node("ApprovedSplash").visible)
	assert(get_tree().reload_current_scene() == OK)
	await get_tree().scene_changed
	await get_tree().create_timer(1.1).timeout
	menu = get_tree().current_scene
	assert(not menu.has_node("DealerHall") and menu.get_node("ApprovedSplash").visible)
	await _shot("Misdeal_Menu_2D")
	await _key()
	assert(menu.has_node("DealerHall"))
	print("F5_MENU_PASS")
	RunState.reset_run()
	assert(RunState.choose_protagonist("knight"))
	RunState.current_offer_ids.assign(["lost_purse", "bone_patrol"])
	assert(get_tree().change_scene_to_file("res://scenes/table/table.tscn") == OK)
	await get_tree().scene_changed
	var table := get_tree().current_scene
	for i in range(180):
		if table.can_open_table_modal() and table.has_node("DealerHall"):
			break
		await get_tree().process_frame
	assert(table.has_node("DealerHall") and table.can_open_table_modal())
	var ids := RunState.current_offer_ids.duplicate()
	_check_counters(table)
	_check_hall(table)
	await _shot("Misdeal_Table_3D")
	await _check_offer_risk(table)
	var pause := get_tree().root.get_node("RunMenu")
	pause.open_menu()
	await get_tree().process_frame
	await _settings(pause.menu, "Pause")
	pause.close_menu()
	await get_tree().process_frame
	await _check_hall_sizes(table)
	_check_chair(table.get_node("DealerHall"),false)
	await _key()
	assert(not table.has_node("DealerHall") and table.get_node("Background").visible)
	assert(not table.has_node("DeckCountMask/HallCaption"))
	assert(not table.has_node("HudPanel/HallDecor") and table.get_node("HudPanel/MetricName4").visible)
	assert(table.get_node("HudPanel/MetricName0").size.y == table.get_node("HudPanel/MetricName1").size.y)
	await _shot("Misdeal_Table_2D")
	await _check_offer_risk(table)
	await _key()
	assert(table.has_node("DealerHall") and table.has_node("DeckCountMask/HallCaption"))
	assert(ids == RunState.current_offer_ids and table.can_open_table_modal())
	_check_counters(table)
	_check_hall(table)
	# The next scene frees the deal. History must outlive both table views.
	var purse: Button = table.offer_buttons[0]
	var live: Texture2D = purse.get_node("Art").texture
	const JOURNEY := preload("res://scripts/table/journey_thread.gd")
	var record := JOURNEY.snapshot(RunState, 1, 1, "lost_purse")
	var layers := purse.get_child_count()
	JOURNEY.enter(RunState, purse, record)
	assert(purse.get_child_count() == layers and not purse.has_node("OpeningIllustration"))
	assert(purse.get_node("Art").texture == live)
	var archived: Texture2D = RunState.get_meta(JOURNEY.KEY).art
	RunState.remove_meta(JOURNEY.KEY)
	assert(archived != null and not archived is ViewportTexture)
	assert(archived == (live.get_meta(&"journey_source") if live is ViewportTexture else live))
	await _ux_encounters()
	assert(archived.get_size() == Vector2(448, 274))
	await _road()
	print("F5_TABLE_PASS")
	get_tree().quit()


# The same disposable F5 profile. A controlled victory enters the production
# gateway. All subsequent choices and reloads use the live campaign slot.
func _road() -> void:
	var save = preload("res://scripts/core/run_save_service.gd").instance()
	RunState.reset_run()
	assert(RunState.choose_protagonist("ranger"))
	RunState.recruit_companion("knight", "QA joined")
	RunState.gold = 88
	for id in ["whispering_well", "moon_seal", "bone_patrol", "graveyard_ambush", "ash_rest",
			"rattling_bridge", "lost_purse", "bone_crush", "black_altar", "chained_prisoner",
			"iron_wall", "last_bell", "bone_warden"]:
		RunState.active_card_id = id
		RunState.last_battle_won = true
		RunState.complete_active_card()
		RunState.camp_stop.clear()
	assert(not save.path.is_empty() and save.write_slot(RunState))
	var source: Dictionary = save.read_slot(RunState)
	assert(source.finished and save.continue_scene(RunState, source) == save.CAMPAIGN)
	assert(get_tree().change_scene_to_file(save.CAMPAIGN) == OK)
	await get_tree().scene_changed
	var campaign := get_tree().current_scene
	campaign.route_seed = 713
	campaign.comic.step(4)
	await get_tree().process_frame
	assert(campaign.continue_to_road())
	var deck: Control = campaign.deck
	await get_tree().create_timer(0.96).timeout
	var initial: Dictionary = save.read_slot(RunState)
	assert(initial.version == 4 and initial.source == source)
	var view: Node = deck.road_view
	var dealer: Node3D = view.stage
	var table: Control = deck.table_view
	assert(dealer.visible and dealer.body_study != null and dealer.costume_surfaces == 10)
	assert(dealer.has_node("RoadChair") and dealer.has_node("ApprovedArtTabletop"))
	_check_chair(dealer,true)
	assert(not dealer.has_node("Scriptorium") and not dealer.has_node("CastleWatch"))
	assert(dealer.fittings_3d.shown == Vector2i(deck.route.remaining.size()-2,0))
	assert(table.get_node("HudPanel/MetricValue0").text == "1/12")
	_check_counters(table)
	assert(dealer.has_node("RoadFolios"))
	var glass := table.get_node("MemoryWindow") as Button
	var mount := glass.get_global_rect()
	assert(mount.position.is_equal_approx(Vector2(1075,81)))
	assert(mount.size.is_equal_approx(Vector2(253,236)*0.755))
	assert(table.get_viewport_rect().encloses(mount))
	var conditions := table.get_node("HudPanel/RunConditions") as Label
	if conditions.visible:
		assert(conditions.get_global_rect().end.x + 11.5 <= mount.position.x)
	var toast := get_node("/root/AchievementNotice").find_child("AchievementToast",true,false) as Control
	if toast != null and toast.is_visible_in_tree():
		assert(toast.get_global_rect().end.y < table.get_node("WizardLine").position.y)
		await _shot("Misdeal_Road_Notice")
	# Let the control profile's queued unlocks finish before capturing the view.
	var speed := Engine.time_scale
	Engine.time_scale = 5.0
	for i in range(100):
		if toast == null or not toast.is_visible_in_tree():
			break
		await get_tree().process_frame
	Engine.time_scale = speed
	get_viewport().gui_release_focus()
	await get_tree().create_timer(0.6).timeout
	assert(view.slot == 1 and view.country.chapter == 0)
	assert(view.country.pavilion.rotor.visible and view.country._curtain.size() >= 4)
	await _shot("Misdeal_Road_3D")
	await _key()
	assert(not dealer.visible and table.get_node("Background").visible and deck._offer_paint.visible)
	assert(not table.has_node("HudPanel/HallDecor"))
	assert(glass.scale == Vector2.ONE and table.get_node("SquadButton").modulate.a == 1.0)
	var frozen: float = view.country.hours
	var paused_traffic: float = view.country.traffic.age
	await _shot("Misdeal_Road_2D")
	assert(paused_traffic == view.country.traffic.age)
	assert(frozen == view.country.hours and not view._landscape.visible)
	await _key()
	assert(dealer.visible and view.stage == dealer and not deck._offer_paint.visible)
	assert(save.read_slot(RunState) == initial)
	var first: Button = deck.screen.get_node("Offer_" + deck.route.offered[0].id)
	get_window().size = Vector2i(960,540)
	first.get_node("PhysicalCardLift").pose(1,Vector2(-1,-1))
	await get_tree().create_timer(0.3).timeout
	assert(table.get_node("WizardLine").get_rect().end.y < table.get_node("FateSpreadButton").position.y)
	await _shot("Misdeal_Road_Lift_960")
	get_window().size = Vector2i(1280,720)
	await get_tree().process_frame
	await get_tree().process_frame
	# A real pointer on the projected left binding must open its native action.
	var squad := table.get_node("SquadButton") as Button
	var pointer := InputEventMouseMotion.new()
	pointer.position = squad.get_global_rect().get_center()
	get_viewport().push_input(pointer, true)
	await get_tree().process_frame
	for down in [true,false]:
		var press := InputEventMouseButton.new()
		press.position = pointer.position
		press.button_index = MOUSE_BUTTON_LEFT
		press.pressed = down
		get_viewport().push_input(press, true)
		await get_tree().process_frame
	await _key()
	assert(deck.has_table_modal() and dealer.visible and save.read_slot(RunState) == initial)
	deck.close_table_modal()
	await get_tree().create_timer(0.5).timeout
	first.pressed.emit()
	await get_tree().create_timer(0.52).timeout
	assert(deck.phase == "card" and dealer.visible and view.stage == dealer)
	await _shot("Misdeal_Road_Event")
	var options: Array = deck.route.options(RunState).filter(func(o): return o.enabled)
	assert(not options.is_empty() and deck.choose_event(options[0].id))
	if deck.phase == "travel":
		assert(not dealer.visible)
		for film in deck.screen.get_children():
			if film.has_method("_finish"):
				film._finish()
	await get_tree().create_timer(0.9).timeout
	assert(deck.phase == "offer" and dealer.visible and deck.route.history.size() == 1)
	var fights: Array = deck.route.offered.filter(func(c): return c.has("fight"))
	assert(not fights.is_empty() and deck.choose_card(fights[0].id))
	await get_tree().create_timer(0.20).timeout
	await _shot("Misdeal_Road_Fight")
	deck.start_battle()
	assert(deck.phase == "battle" and not dealer.visible)
	deck.battle._finish_battle(true)
	deck.battle.continue_button.pressed.emit()
	await get_tree().create_timer(1.0).timeout
	assert(deck.phase == "offer" and dealer.visible and deck.route.history.size() == 2)
	var won: Dictionary = save.read_slot(RunState)
	assert(won.source == source and won.phase == "offer")
	# Continue through the actual 3D menu. A direct scene replacement misses
	# the frame when both WorldEnvironment nodes are still in the tree.
	assert(save.continue_scene(RunState,won) == save.CAMPAIGN)
	assert(get_tree().change_scene_to_file("res://scenes/main/main.tscn") == OK)
	await get_tree().scene_changed
	await get_tree().create_timer(1.1).timeout
	var menu := get_tree().current_scene
	assert(menu.has_node("DealerHall") and not menu.get_node("ContinueButton").disabled)
	menu.get_node("ContinueButton").pressed.emit()
	for i in range(360):
		if get_tree().current_scene.scene_file_path == save.CAMPAIGN and not SceneTransition._busy:
			break
		await get_tree().process_frame
	assert(get_tree().current_scene.scene_file_path == save.CAMPAIGN and not SceneTransition._busy)
	await get_tree().create_timer(0.95).timeout
	deck = get_tree().current_scene.deck
	var road_env: Environment = deck.road_view.stage.get_world_3d().environment
	assert(road_env == deck.road_view.stage.table_environment)
	assert(road_env.background_mode == Environment.BG_CANVAS and road_env.background_canvas_max_layer == -1)
	assert(deck.road_view.stage.visible and deck.table_view.get_node("HudPanel/MetricValue0").text == "3/12")
	assert(deck.road_view.stage.fittings_3d.shown.y == 2)
	assert(save.read_slot(RunState) == won)
	await _shot("Misdeal_Road_Resume")
	assert(deck.road_view.slot == 3 and deck.road_view.country.chapter == 0)
	await _road_stops(deck)
	await _road_portrait(deck)
	assert(save.read_slot(RunState) == won)
	get_tree().unload_current_scene()
	for i in 5:
		await get_tree().process_frame
	Node.print_orphan_nodes()
	print("F5_ROAD_PASS landing, F4, lift, squad, event, controlled win, resume, daylight")


# Supply a disposable real deck to the normal offer screen. Advance history
# directly after each choice, without battles, rewards or campaign commits.
func _road_stops(deck: Control) -> void:
	var view: Node = deck.road_view
	var world: Node3D = view.country
	var dealer: Node3D = view.stage
	var target := OS.get_environment("MISDEAL_F5_EVIDENCE")
	var original: int = view.slot
	var live = deck.route
	var old_speed := Engine.time_scale
	Engine.time_scale = 3.0
	var fixture := preload("res://scripts/core/act2_southern_road_run.gd").new()
	fixture.setup(713)
	deck.route = fixture
	for i in range(1,14):
		if i in [1,4,5,8,9,12,13]:
			var arrival: float = world.traffic._arrival
			var clock: float = world.traffic.age
			var elapsed: float = world.traffic.visit_time
			deck._show_offers()
			# Deals within one view and F4 must not replay a crossing.
			if i in [4,8,12]:
				assert(arrival == world.traffic._arrival and clock == world.traffic.age)
				assert(elapsed == world.traffic.visit_time)
			if i in [5,9,13]:
				assert(is_zero_approx(world.traffic.age))
				assert(is_zero_approx(world.traffic.visit_time) and is_zero_approx(world.traffic.shower))
			assert(world.traffic.mouse_filter == Control.MOUSE_FILTER_IGNORE)
			assert(world.traffic._props.size() == (2 if i in [9,12] else 4))
			assert(view.stage == dealer and view.slot == i)
			assert(world.chapter == (0 if i<=4 else (1 if i<=8 else (2 if i<=12 else 3))))
			assert(world.pavilion.harvest.visible == (i<=4))
			assert(world.finish.get_shader_parameter("stop_id") == world.chapter)
			assert(view._horizon.texture.resource_path == world.HORIZONS[world.chapter])
			assert(view._horizon.texture.get_width() >= 1600)
			assert(world.platform.get_shader_parameter("oak") == world.FLOOR)
			var boards := world.get_node("OakFloor") as MeshInstance3D
			assert(boards.is_visible_in_tree() and boards.material_override == world.platform)
			assert(is_zero_approx(boards.position.y + boards.get_aabb().end.y))
			assert(boards.global_transform.basis.is_equal_approx(Basis.IDENTITY))
			if i in [1,5,9,13]:
				await get_tree().create_timer(0.85).timeout
				get_viewport().gui_release_focus()
				await _shot("Southern_Deal_%02d" % i)
		else:
			fixture.deal()
		if i<13:
			assert(fixture.choose(fixture.offered[0].id))
			fixture._complete("Presentation fixture")
	assert(fixture.offered.size() == 1 and fixture.offered[0].id == fixture.BOSS_ID)
	Engine.time_scale = old_speed
	await _key()
	assert(not dealer.visible and not view._landscape.visible)
	var frozen: float = world.traffic.visit_time
	var lantern_angle: float = world.pavilion.lamp.rotation.z
	await get_tree().process_frame
	await get_tree().process_frame
	assert(world.traffic.visit_time == frozen)
	assert(world.pavilion.lamp.rotation.z == lantern_angle)
	await _key()
	assert(dealer.visible and view.country == world and world.chapter == 3)
	deck.route = live
	deck._show_offers()
	await get_tree().create_timer(0.8).timeout
	assert(view.slot == original and view.country.chapter == 0)
	get_viewport().gui_release_focus()
	deck.screen.hide()
	view.set_process(false)
	var before: float = world.pavilion.rotor.rotation.z
	assert(world.pavilion.lamp.has_node("SeededGlass"))
	assert(world.pavilion.get_node("ScallopedValance").position.z < -12.0)
	assert(world.pavilion.has_node("TieClasps"))
	assert(is_zero_approx(world.pavilion._freedom(194.0)))
	assert(world.pavilion._freedom(475.0) > world.pavilion._freedom(568.0))
	var initial_train: Vector2 = world.pavilion.finish.get_shader_parameter("train")
	var excursion := 0.0
	var crowd: Control = world.traffic
	assert(crowd._cels.size() == 5 and crowd._seller != null)
	assert(crowd._seller.get_size() == Vector2(333,557))
	for role in crowd._cels:
		for state in ["walk","idle"]:
			var cells: Array = crowd._cels[role][state]
			assert(cells.size() == (6 if state=="walk" else 4))
			for cel: Texture2D in cells:
				var image := cel.get_image()
				assert(image.get_size() == Vector2i(96,96) and image.get_used_rect().end.y == 93)
	print("ROAD_CAST_PASS roles=5 cels=50 support=93")
	# Keep the passing company in the harvest study regardless of import or
	# menu timing. Restore the live clock before the portrait check.
	var live_hours: float = world.hours
	world.hours = 5.0
	var start: float = world.hours
	var fields := 0.0
	var face: ShaderMaterial = dealer.body_study.face_layers.back()
	var cloak: ShaderMaterial = world._curtain.front()
	for place in 4:
		world.visit(1+4*place)
		# Use the existing offer focus while the HUD is hidden. Sample both
		# directions, then release the camera before the next location.
		for frame in 48:
			if frame in [0, 5, 18, 34]:
				dealer._look(0 if frame == 5 else (1 if frame == 18 else -1))
			world.advance(1.0/24.0)
			var sun: float = world.pavilion.finish.get_shader_parameter("sunlight")
			assert(sun>0.49 and is_equal_approx(sun,world.finish.get_shader_parameter("cloud")))
			assert(crowd.stop == place)
			assert(is_equal_approx(crowd.age,world.finish.get_shader_parameter("passage")))
			assert(is_equal_approx(crowd.visit_time,world.finish.get_shader_parameter("visit_time")))
			assert(is_equal_approx(crowd.shower,world.finish.get_shader_parameter("shower")))
			var air: Vector3 = dealer.body_study.road_air
			assert(air.is_finite() and absf(air.x)<2.5 and air.z>=0.0 and air.z<=1.0)
			assert(air.is_equal_approx(cloak.get_shader_parameter("road_air")))
			assert(air.is_equal_approx(face.get_shader_parameter("road_air")))
			assert(air.is_equal_approx(dealer.get_node("RoadFolios").paper.get_shader_parameter("air")))
			assert(world.pavilion.has_node("Shafts"))
			var crossing: Vector3 = world.platform.get_shader_parameter("crossing")
			assert(crossing.is_finite() and crossing.is_equal_approx(crowd.crossing_light()))
			assert(crossing.is_equal_approx(world.pavilion.finish.get_shader_parameter("crossing")))
			if place<2:
				assert(crossing.is_zero_approx())
			var west: Vector3 = face.get_shader_parameter("road_west")
			var east: Vector3 = face.get_shader_parameter("road_east")
			assert(west.is_finite() and west.x>0.0 and east.is_finite() and east.x>0.0)
			assert(west.is_equal_approx(cloak.get_shader_parameter("road_west")))
			assert(east.is_equal_approx(cloak.get_shader_parameter("road_east")))
			assert(is_equal_approx(world.pavilion.wetness,world.platform.get_shader_parameter("wetness")))
			assert(absf(world.pavilion.lamp.rotation.z)<0.32)
			if place!=1:
				assert(is_zero_approx(world.pavilion.wetness))
			if frame==47:
				if place==1:
					assert(west.z>west.x and world.pavilion.wetness>0.22 and world.pavilion.wetness<crowd.shower)
				elif place==2:
					assert(crowd.fair_light>0.20 and west.x>west.z)
				elif place==3:
					assert(west.z>west.x and east.x>east.z)
			if place != 1 or frame < 10:
				assert(is_zero_approx(crowd.shower))
			elif frame == 47:
				assert(crowd.shower > 0.8)
			if frame == 33:
				print("ROAD_ACTIVITY place=",place," age=",crowd.age," draws=",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
			var train: Vector2 = world.pavilion.finish.get_shader_parameter("train")
			assert(train.is_finite() and train.length() < 2.0)
			excursion = maxf(excursion,train.distance_to(initial_train))
			await RenderingServer.frame_post_draw
			var shot := get_viewport().get_texture().get_image()
			if frame in [17, 33]:
				var sign_x := -1.0 if frame == 17 else 1.0
				var eye: Vector3 = world.finish.get_shader_parameter("eye")
				assert(eye.x*sign_x > 0.17)
				var point := Vector2(640,360)
				var far_x: float = world.traffic.project_point(point,105.0).x
				var near_x: float = world.traffic.project_point(point,18.0).x
				assert((far_x-near_x)*sign_x > 7.0)
				print("ROAD_PARALLAX ",place," frame=",frame," far-near=",far_x-near_x)
			if frame == 3:
				assert(shot.save_png(target.path_join("Southern_%d.png" % place)) == OK)
				# Probe the rendered scene. Uniform values alone cannot tell
				# whether the CanvasItem actually bound the material.
				var patch := shot.get_region(Rect2i(892,179,95,60))
				patch.resize(1,1,Image.INTERPOLATE_LANCZOS)
				var luma := patch.get_pixel(0,0).get_luminance()
				if place == 0:
					fields = luma
				# A support used to bisect both landmarks in the left opening.
				# Check a small area of the rendered sail and moon, allowing for
				# wind, changing clouds and subpixel camera movement.
				if place == 1:
					var sail := shot.get_region(Rect2i(288,230,19,19))
					sail.resize(1,1,Image.INTERPOLATE_LANCZOS)
					var red := sail.get_pixel(0,0)
					assert(red.r > 0.50 and red.r > red.g + 0.18)
				if place == 3:
					assert(fields-luma>0.12)
					var moon := shot.get_region(Rect2i(294,164,19,19))
					moon.resize(1,1,Image.INTERPOLATE_LANCZOS)
					var blue := moon.get_pixel(0,0)
					assert(blue.b > 0.68 and blue.b > blue.r + 0.10)
				# The lower crown clears the canopy by a narrow margin. Sample
				# the velvet between the silhouette and the opening on both
				# sides of the centre seam in all four lighting setups.
				var pile := Color(0.0,0.0,0.0,0.0)
				for crown_x in [618, 639]:
					var cloth := shot.get_region(Rect2i(crown_x,65,15,8))
					cloth.resize(1,1,Image.INTERPOLATE_LANCZOS)
					pile += cloth.get_pixel(0,0) * 0.5
				assert(pile.r > pile.g + 0.024 and pile.b > pile.g + 0.016)
				assert(minf(pile.r,pile.b) > 0.32 * maxf(pile.r,pile.b))
				# A clamped last texel used to stretch the gate foreground
				# into vertical stripes below the last strip of road.
				if place==3:
					var ground_change := 0.0
					for x in range(9,132,3):
						ground_change += absf(shot.get_pixel(x,683).get_luminance()-shot.get_pixel(x,704).get_luminance())
					print("ROAD_FOOT_VARIATION ",ground_change)
					assert(ground_change>0.04)
			assert(shot.save_webp(target.path_join("stop_%d_%03d.webp" % [place,frame]),true,0.95) == OK)
	assert(excursion > 0.15)
	print("PAVILION_TRAIN_PASS excursion=",excursion)
	assert(absf(world.hours-start-8.0)<0.001)
	assert(absf(world.pavilion.rotor.rotation.z-before)>0.05)
	world.hours = live_hours
	world.visit(original)
	view.set_process(true)
	print("ROAD_STOPS_PASS slots=13 presentations=4 frames=192 fps=24 F4=13")


# Last capture before unloading. Reframe the live rig after a real checkpoint
# reload and exercise both offer targets at a fixed animation step.
func _road_portrait(deck: Control) -> void:
	var dealer: Node3D = deck.road_view.stage
	var cam: Camera3D = dealer.camera
	var sun: Vector3 = dealer.morning_sun
	assert(sun.is_normalized() and sun.x > 0 and sun.z < 0)
	assert(dealer.body_study.face_layers.size() > 1)
	for layer: ShaderMaterial in dealer.body_study.face_layers:
		assert(sun.is_equal_approx(layer.get_shader_parameter("sunrise")))
	deck.screen.hide()
	dealer.set_process(false)
	var target := OS.get_environment("MISDEAL_F5_EVIDENCE")
	for i in 72:
		dealer._look(-1 if i < 8 or i >= 54 else (0 if i < 31 else 1))
		dealer._process(1.0/24.0)
		cam.fov = 17.5
		cam.rotate_object_local(Vector3.RIGHT,0.239)
		await RenderingServer.frame_post_draw
		if i in [18,47]:
			# Both shoulders should see the same narrow cone as the portrait.
			# Using the seated 45-degree projection exposed the panorama edge.
			var axes: Basis = deck.road_view.country.finish.get_shader_parameter("view_axes")
			var ratio := tan(deg_to_rad(cam.fov*0.5))/tan(PI/8.0)
			assert(is_equal_approx(axes.x.length(),ratio) and is_equal_approx(axes.y.length(),ratio))
			assert(is_equal_approx(axes.z.length(),1.0))
		var img := get_viewport().get_texture().get_image()
		assert(img.save_webp(target.path_join("road_face_%03d.webp" % i),true,0.96) == OK)
	print("ROAD_PORTRAIT_PASS frames=72 fps=24")


func _point(at: Vector2) -> void:
	var motion := InputEventMouseMotion.new()
	motion.position = at
	motion.global_position = at
	get_viewport().push_input(motion, true)
	await get_tree().process_frame


func _settings(host: Control, source: String) -> void:
	var button := host.get_node("SettingsButton") as Button
	assert(button.is_visible_in_tree())
	var at := button.get_global_rect().get_center()
	await _point(at)
	for down in [true, false]:
		var click := InputEventMouseButton.new()
		click.button_index = MOUSE_BUTTON_LEFT
		click.position = at
		click.global_position = at
		click.pressed = down
		get_viewport().push_input(click, true)
		await get_tree().process_frame
	var dialog := button.get_node("PlayerOptions") as Window
	assert(dialog.visible)
	var panel := dialog.get_node("SettingsPlate")
	var master := panel.get_node("Master") as HSlider
	if source == "Menu":
		master.value = 75
		assert(is_equal_approx(AudioServer.get_bus_volume_db(0), linear_to_db(0.75)))
		panel.get_node("Scale110").button_pressed = true
		panel.get_node("Scale110").pressed.emit()
		assert(RunState.get_node("PlayerSettings").percent == 110)
	else:
		assert(master.value == 75 and panel.get_node("Scale110").button_pressed)
	await _shot("Misdeal_Options_" + source)
	if source == "Pause":
		master.value = 100
		panel.get_node("Scale100").pressed.emit()
		var escape := InputEventKey.new()
		escape.keycode = KEY_ESCAPE
		escape.pressed = true
		dialog.window_input.emit(escape)
	else:
		panel.get_node("Done").pressed.emit()
	assert(not dialog.visible)
	await get_tree().process_frame
	assert(get_tree().paused == (source == "Pause"))


func _ux_encounters() -> void:
	# Pin the encounter, never draw a replacement UI or invoke the hover handler.
	RunState.reset_run()
	assert(RunState.choose_protagonist("knight"))
	RunState.active_card_id = "grave_bell"
	RunState.select_encounter(RunState.get_card("grave_bell").target_path)
	assert(get_tree().change_scene_to_file("res://scenes/battle/battle.tscn") == OK)
	await get_tree().scene_changed
	await get_tree().create_timer(0.6).timeout
	var planner: Node = get_tree().current_scene.combat_plan_controller
	var enemy: Node2D = planner.first_wave_enemies[0]
	await _point(enemy.get_global_transform_with_canvas().origin - Vector2(0, 35))
	await _shot("Misdeal_Enemy")
	assert(is_instance_valid(planner.enemy_tip) and planner.enemy_tip.visible and planner.enemy_tip.text.contains("Урон"))
	RunState.active_card_id = "whispering_well"
	RunState.gold = 35
	assert(get_tree().change_scene_to_file("res://scenes/event/whispering_well.tscn") == OK)
	await get_tree().scene_changed
	await get_tree().create_timer(0.6).timeout
	var well := get_tree().current_scene
	await _shot("Misdeal_Recruit")
	assert(well.accept_button.accessibility_description.contains("213") and well.pay_button.accessibility_description.contains("225"))
	print("F5_UX30_PASS")
