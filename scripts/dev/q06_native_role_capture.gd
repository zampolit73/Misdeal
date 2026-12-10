extends SceneTree
## Bounded native evidence: real archive plus actual shared Act II combat.
## No player profile, no new art, no forced victory. Trap/heal inputs are controlled.

var output := ""
var failures: Array[String] = []
var observations: Array[Dictionary] = []
var state: Node
var archive: GDScript


func _initialize() -> void:
	call_deferred("_run")


func _check(ok: bool, message: String) -> bool:
	if not ok:
		failures.append(message)
		push_error("Q06_ROLE_FAIL: " + message)
	return ok


func _save(name: String, record: Dictionary) -> void:
	await process_frame
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	if _check(image != null and image.get_size() == Vector2i(1280, 720), name + " native size"):
		_check(image.save_png(output.path_join(name + ".png")) == OK, name + " saved")
	record["frame"] = name
	observations.append(record)


func _archive_frames() -> void:
	var profile: RefCounted = archive.new()
	archive.shared = profile
	for id in archive.ACT2_ENEMY_IDS:
		profile.enemies[id] = true
	var screen := (load("res://scenes/archive/wizard_archive.tscn") as PackedScene).instantiate() as Control
	screen.opens_over_table = true
	root.add_child(screen)
	current_scene = screen
	await process_frame
	if not _check(screen._tabs.size() >= 2, "archive tabs"):
		screen.free()
		return
	screen._tabs[1].pressed.emit()
	var bestiary: Control = screen._bestiary
	var expected := {"road_field_medic":"не себя", "road_trapper":"Силок", "road_banner":"снять усиление"}
	for id in expected:
		var index: int = bestiary._enemy_ids.find(id)
		if not _check(index >= 0, id + " in collection"):
			continue
		bestiary._show_page(floori(float(index) / bestiary._page_size))
		bestiary._slots[index % bestiary._page_size].pressed.emit()
		await process_frame
		var copy: RichTextLabel = bestiary._description
		_check(copy.text.contains(expected[id]), id + " role copy")
		_check(copy.get_content_height() <= copy.size.y, id + " text fits")
		_check(bestiary._portrait.texture != null, id + " approved art")
		await _save("archive_" + id, {"description":copy.text,"content_height":copy.get_content_height(),"available_height":copy.size.y})
	current_scene = null
	screen.free()
	archive.shared = archive.new()
	await process_frame


func _role(battle: Control, role: String) -> BattleUnit:
	for actor: BattleUnit in battle.units:
		if actor.team == 1 and actor.alive and actor.visual_role == role:
			return actor
	return null


func _battle_frames(card_id: String, role: String) -> void:
	seed(713)
	var host := (load("res://scenes/dev/act2_southern_road_deck.tscn") as PackedScene).instantiate() as Control
	root.add_child(host)
	current_scene = host
	await process_frame
	if not _check(host.start_review(3, 713), card_id + " actual host"):
		host.free()
		return
	var card: Dictionary = {}
	for entry: Dictionary in host.RUN.CATALOG.data:
		if entry.id == card_id:
			card = entry
			break
	if not _check(not card.is_empty(), card_id + " authored card"):
		host.free()
		return
	host.route.active = card
	host._show_card()
	host.start_battle()
	await create_timer(0.4).timeout
	var battle: Control = host.battle
	if not _check(is_instance_valid(battle), card_id + " actual battle"):
		host.free()
		return
	var actor := _role(battle, role)
	if not _check(actor != null and actor.uses_polished_enemy_art, role + " actual approved sprite"):
		host.free()
		return
	await _save(role + "_ready", {"encounter":card_id,"role":role,"notice":battle.role_notice.text,"controlled":false})
	var heal: Array[float] = [0.0]
	if role == "road_field_medic":
		actor.diagnostic_heal.connect(func(_s: BattleUnit, _target: BattleUnit, amount: float): heal[0] += amount)
	battle.combat_plan_controller.ui.start_button.pressed.emit()
	var deadline := Time.get_ticks_msec() + 15000
	var controlled := false
	var observed := false
	while is_instance_valid(battle) and not battle.battle_finished and Time.get_ticks_msec() < deadline:
		if battle.combat_live and is_instance_valid(actor) and actor.alive:
			if role == "road_trapper":
				if battle.trap_hits > 0:
					observed = true
				elif battle.combat_elapsed >= 2.2 and not controlled:
					for hero: BattleUnit in battle.units:
						if hero.team == 0 and hero.alive and hero.visual_role != "jack":
							hero.position = battle.TRAP_CENTER
							controlled = true
							break
			elif role == "road_banner":
				observed = not battle.banner_intervals.is_empty()
			elif role == "road_field_medic":
				observed = heal[0] > 0.0
				if not observed and not controlled and battle.combat_elapsed >= 1.0:
					for ally: BattleUnit in battle.units:
						if ally.team == 1 and ally.alive and ally != actor:
							ally.position = actor.position + Vector2(-60, 0)
							ally.hp = maxf(1.0, ally.max_hp - actor.support_heal_amount - 5.0)
							ally.health_bar.value = ally.hp
							actor.support_cooldown = 0.0
							controlled = true
							break
			if observed:
				await _save(role + "_effect", {"encounter":card_id,"role":role,"notice":battle.role_notice.text,"controlled":controlled,"heal":heal[0],"trap_hits":battle.trap_hits,"banner_peak":battle.banner_peak})
				break
		await process_frame
	_check(observed, role + " actual effect occurred")
	current_scene = null
	for child in host.find_children("*", "AudioStreamPlayer", true, false):
		child.stop()
		child.stream = null
	host.free()
	await process_frame
	await process_frame


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 1 or DisplayServer.get_name() == "headless":
		quit(1)
		return
	output = args[0]
	root.size = Vector2i(1280, 720)
	Engine.time_scale = 1.0
	state = root.get_node("RunState")
	archive = load("res://scripts/core/wizard_archive.gd")
	var save: GDScript = load("res://scripts/core/run_save_service.gd")
	var memory: GDScript = load("res://scripts/memory/memory_profile.gd")
	save.shared = save.new()
	memory.shared = memory.new()
	await _archive_frames()
	await _battle_frames("act2_sealed_granary", "road_field_medic")
	await _battle_frames("act2_snare_on_trail", "road_trapper")
	await _battle_frames("act2_guard_change", "road_banner")
	_check(save.shared.path.is_empty() and memory.shared.path.is_empty() and archive.shared.path.is_empty(), "isolated profiles")
	var file := FileAccess.open(output.path_join("observations.json"), FileAccess.WRITE)
	if file == null:
		quit(1)
		return
	file.store_string(JSON.stringify({"failures":failures,"observations":observations}, "\t"))
	file.close()
	if failures.is_empty():
		print("Q06_ROLE_CAPTURE_PASS")
	quit(0 if failures.is_empty() else 1)
