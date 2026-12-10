extends SceneTree
## Q03 caption experiment only: same real native frozen frame and sprite scale.
## Do not change BattleUnit or UnitData, the selected atlas, or authored plate.
var out := ""
var state: Node
var save: GDScript
var cases: Array = []
var failures: Array[String] = []
const FACTORS := [1.0, 1.0]
const LABELS := ["A", "B"]

func _initialize() -> void:
	call_deferred("_run")

func _check(ok: bool, message: String) -> bool:
	if not ok:
		failures.append(message)
		push_error("Q03_CAPTION_FAIL: " + message)
	return ok

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if not _check(args.size() == 1 and DisplayServer.get_name() != "headless", "native renderer and output directory required"):
		quit(1)
		return
	out = args[0]
	DirAccess.make_dir_recursive_absolute(out)
	root.size = Vector2i(1280, 720)
	state = root.get_node("RunState")
	save = load("res://scripts/core/run_save_service.gd")
	save.shared = save.new()
	load("res://scripts/memory/memory_profile.gd").shared = load("res://scripts/memory/memory_profile.gd").new()
	load("res://scripts/core/wizard_archive.gd").shared = load("res://scripts/core/wizard_archive.gd").new()
	for id in ["cursed_armory"]:
		for formation in range(1 if id == "act2_mill_channel" else 2):
			for count in [1, 3]:
				await _capture_case(id, formation, count)
	var file := FileAccess.open(out.path_join("measurements.json"), FileAccess.WRITE)
	if file == null:
		quit(1)
		return
	file.store_string(JSON.stringify({"scope":"native frozen Armory owner-aware captions; not live combat or visual approval","cases":cases,"failures":failures}, "\t"))
	file.close()
	_check(cases.size() == 4, "4 authored Armory base cases")
	_check(save.shared.path.is_empty(), "no persistent campaign slot")
	print("Q03_CAPTION_CAPTURE: ", cases.size(), " cases; ", failures.size(), " failures")
	if failures.is_empty():
		print("Q03_CAPTION_CAPTURE_PASS")
	quit(0 if failures.is_empty() else 1)

func _capture_case(id: String, formation: int, count: int) -> void:
	seed(731207 + formation * 10 + count)
	state.reset_run()
	state.choose_protagonist("knight")
	if count == 3:
		state.recruit_companion("ranger", "Q03 visual QA")
		state.recruit_companion("mage", "Q03 visual QA")
	state.combat_formation_by_card[id] = formation
	var battle: Control
	if id == "act2_mill_channel":
		var catalog: Array = load("res://resources/act2/southern_road_deck.json").data
		var card: Dictionary = {}
		for row in catalog:
			if row.id == id:
				card = row
		if not _check(not card.is_empty(), id + " card exists"): return
		battle = load("res://scenes/battle/battle.tscn").instantiate()
		battle.set_script(load("res://scripts/dev/act2_deck_battle.gd"))
		battle.road_card = card
		battle.road_facts = {}
		battle.isolated_encounter_review = true
	else:
		state.active_card_id = id
		state.cards_resolved = 2
		state.select_encounter("res://resources/encounters/%s.tres" % id)
		battle = load("res://scenes/battle/%s/battle.tscn" % id).instantiate()
	root.add_child(battle)
	current_scene = battle
	await create_timer(0.65).timeout
	if not _check(is_instance_valid(battle) and current_scene == battle, id + " real scene mounted"): return
	var tag := "%s_f%d_p%d" % [id, formation, count]
	if not _check(battle.encounter.encounter_id == id and battle.enemy_formation_variant == formation, tag + " exact route and formation"):
		battle.free()
		return
	if not _check(battle.units.size() == count + battle.encounter.enemy_unit_paths.size(), tag + " full roster"):
		battle.free()
		return
	# Use the existing classic preparation view, not an invented UI mock.
	if is_instance_valid(battle.combat_plan_controller):
		battle.combat_plan_controller.return_to_hub()
	await create_timer(0.35).timeout
	var rows: Array = []
	for actor in battle.units:
		var sprite: Sprite2D = actor.art_sprite
		var rim: Sprite2D = actor.rim_sprite
		if not _check(sprite.texture != null, tag + " actor texture"): continue
		var image: Image = sprite.texture.get_image()
		if not _check(image != null and not image.is_empty(), tag + " actor pixels"): continue
		var used := image.get_used_rect()
		var local_rect := sprite.get_rect()
		# Actual visible pixels, not the transparent cell dimensions.
		var sx := local_rect.size.x / image.get_width()
		var sy := local_rect.size.y / image.get_height()
		var left := image.get_width() - used.end.x if sprite.flip_h else used.position.x
		var ink := Rect2(local_rect.position + Vector2(left * sx, used.position.y * sy), Vector2(used.size.x * sx, used.size.y * sy))
		var contact := Vector2(0, 36.0)
		if actor.sprite_frames != null:
			contact = sprite.position + Vector2(0, (local_rect.position.y + actor.get_animation_sole_y()) * sprite.scale.y)
		rows.append({"actor":actor,"sprite":sprite,"rim":rim,"scale":sprite.scale,"position":sprite.position,
			"rim_scale":rim.scale,"rim_position":rim.position,"pivot":contact,"ink":ink,
			"origin":actor.position,"hp":actor.hp,"max_hp":actor.max_hp})
	if not _check(rows.size() == battle.units.size(), tag + " measurable full roster"):
		battle.free()
		return
	# Freeze this very instance: same frame, transforms, lighting, camera,
	# health, formation and HUD. Only joined caption placement varies.
	battle.process_mode = Node.PROCESS_MODE_DISABLED
	var baseline: Dictionary = save.shared.snapshot(state).state
	var result := {"id":id,"formation":formation,"party":count,"scene":battle.scene_file_path,"backdrop":battle.battle_backdrop.texture.resource_path,"variants":[]}
	for index in range(FACTORS.size()):
		var factor: float = FACTORS[index]
		battle.qa_caption_owner_aware = index == 1
		battle._layout_unit_captions()
		var actors: Array = []
		var ink_rects: Array[Rect2] = []
		var bars: Array[Rect2] = []
		var captions: Array[Rect2] = []
		for row in rows:
			var actor: Node2D = row.actor
			var sprite: Sprite2D = row.sprite
			var rim: Sprite2D = row.rim
			var pivot: Vector2 = row.pivot
			sprite.scale = row.scale * factor
			sprite.position = pivot + (row.position - pivot) * factor
			rim.scale = row.rim_scale * factor
			rim.position = pivot + (row.rim_position - pivot) * factor
			var ink: Rect2 = sprite.get_global_transform_with_canvas() * row.ink
			var bar: Rect2 = actor.health_bar.get_global_rect()
			ink_rects.append(ink)
			bars.append(bar)
			captions.append(bar)
			var name_rect: Rect2 = actor.name_label.get_global_rect()
			if actor.name_label.is_visible_in_tree():
				captions.append(name_rect)
			actors.append({"role":actor.visual_role,"team":actor.team,"ink":[ink.position.x,ink.position.y,ink.size.x,ink.size.y],
				"hp_rect":[bar.position.x,bar.position.y,bar.size.x,bar.size.y],"own_hp_overlap":ink.intersects(bar), "name_rect":[name_rect.position.x,name_rect.position.y,name_rect.size.x,name_rect.size.y], "name_visible":actor.name_label.is_visible_in_tree(), "leader_displacement":actor.health_bar.position.distance_to(actor.health_bar_anchor), "hp_bottom_to_ink_top":ink.position.y-bar.end.y})
			_check(actor.position == row.origin and actor.hp == row.hp and actor.max_hp == row.max_hp, tag + " unchanged actor state")
		var body_pairs := 0
		var bar_body_pairs := 0
		for i in range(ink_rects.size()):
			for j in range(ink_rects.size()):
				if i < j and ink_rects[i].intersects(ink_rects[j]): body_pairs += 1
				if ink_rects[i].intersects(bars[j]): bar_body_pairs += 1
		var caption_body_pairs := 0
		var caption_pairs := 0
		for i in range(captions.size()):
			for ink in ink_rects:
				if captions[i].intersects(ink): caption_body_pairs += 1
			for j in range(i+1,captions.size()):
				if captions[i].intersects(captions[j]): caption_pairs += 1
		await process_frame
		await RenderingServer.frame_post_draw
		var png: Image = root.get_texture().get_image()
		var name := "%s_%s.png" % [tag, LABELS[index]]
		_check(png.get_size() == Vector2i(1280, 720), name + " native size")
		_check(png.save_png(out.path_join(name)) == OK, name + " saved")
		_check(save.shared.snapshot(state).state == baseline, name + " unchanged persisted state")
		result.variants.append({"variant":LABELS[index],"factor":factor,"file":name,"actors":actors,"body_aabb_pairs":body_pairs,"hp_body_aabb_pairs":bar_body_pairs,"caption_body_aabb_pairs":caption_body_pairs,"caption_pairs":caption_pairs})
	# New gate: repeated identical input must reuse exactly the same layout.
	var before: Array = []
	for actor in battle.units:
		before.append([actor.health_bar.get_global_rect(), actor.name_label.get_global_rect()])
	battle._gap_caption_cache.clear()
	var hits_before: int = battle.qa_caption_cache_hits
	var misses_before: int = battle.qa_caption_cache_misses
	var cold_start := Time.get_ticks_usec()
	battle._layout_unit_captions()
	var cold_us := Time.get_ticks_usec() - cold_start
	var warm_start := Time.get_ticks_usec()
	for repeat in range(60):
		battle._layout_unit_captions()
	var warm_us := Time.get_ticks_usec() - warm_start
	var hits: int = battle.qa_caption_cache_hits - hits_before
	var misses: int = battle.qa_caption_cache_misses - misses_before
	_check(hits == 180 and misses == 3, tag + " exact-input reuse for three enemies")
	for i in range(battle.units.size()):
		var actor: BattleUnit = battle.units[i]
		_check(before[i] == [actor.health_bar.get_global_rect(), actor.name_label.get_global_rect()], tag + " cached layout identical")
	# Actual idle frames (not a fight): report any layout shifts.
	battle.process_mode = Node.PROCESS_MODE_INHERIT
	var shifts := 0
	for sample in range(12):
		await create_timer(0.1).timeout
		for i in range(battle.units.size()):
			var actor: BattleUnit = battle.units[i]
			if before[i] != [actor.health_bar.get_global_rect(), actor.name_label.get_global_rect()]:
				shifts += 1
	battle.process_mode = Node.PROCESS_MODE_DISABLED
	result["cache_probe"] = {"cold_us":cold_us,"warm_total_us":warm_us,"warm_iterations":60,"hits":hits,"misses":misses,"idle_rect_shifts":shifts,"idle_samples":12}
	_check(save.shared.snapshot(state).state == baseline, tag + " preparation probe leaves state unchanged")
	cases.append(result)
	current_scene = null
	battle.free()
	await process_frame
