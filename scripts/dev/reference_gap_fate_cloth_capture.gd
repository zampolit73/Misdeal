extends SceneTree
# Controlled progression states, real production overlay. No player save.
var failures: Array[String] = []
var observations: Array[Dictionary] = []
var checks := 0
var out := ""
var state: Node
var host: Control
const OVERLAY = "res://scenes/table/fate_spread_overlay.tscn"
const SOURCE = "res://assets/pixel/table/fate_spread/fate_spread_exact.webp"
const SHA = "e7cffa1b6b99cf7cda454881214023d08554f32b5eebb19556b97f70f75ddef4"
const IDS: Array[String] = ["moon_seal","whispering_well","bone_patrol","bone_tax","ash_rest","grave_crossfire","gravedigger_shop","crypt_guard","lost_purse","echo_crypt","black_altar","curse_forge"]
const REJECTED: Array[String] = ["graveyard_ambush","gallows_volley","last_camp","rattling_bridge"]

func _initialize() -> void:
	call_deferred("_run")

func _check(ok: bool, what: String) -> void:
	checks += 1
	if not ok:
		failures.append(what)
		push_error("Q07_NARRATIVE_FAIL: " + what)

func _signature(spread: Control) -> Array:
	var rows: Array = [spread.subtitle.text,spread.counts_label.text,spread.phase_label.text,spread.held_status.text,spread.discard_status.text,spread.corrected_sixth_roman.visible,spread.boss_panel.visible,spread.boss_title.text]
	for panel: Panel in spread.slot_panels:
		rows.append([panel.visible,panel.position,panel.rotation,panel.get_node("Roman").text,panel.get_node("CardTitle").text])
	return rows

func _capture(spread: Control, act: int, n: int) -> void:
	var signature := _signature(spread)
	for variant in ["A","B"]:
		spread.set_reference_texture_repair(variant == "B")
		await process_frame
		await RenderingServer.frame_post_draw
		_check(_signature(spread) == signature, "data and geometry unchanged")
		_check(spread.corrected_sixth_roman.visible == (n < 5), "VI handoff")
		_check(spread.boss_panel.visible == (n == 12), "XIII handoff")
		_check(spread.get_node("Frame/HeaderMask").color.a == 1.0, "opaque header")
		if variant == "B":
			_check(is_instance_valid(spread._header_repair) and spread._header_repair.visible and spread.reference_cleanup.texture_repair, "actual repair mounted")
		if n in [0,4,5,8,12]:
			var name := "act%d_%02d_%s" % [act,n,variant]
			var img := root.get_texture().get_image()
			_check(img != null and img.get_size() == Vector2i(1280,720), "native frame")
			_check(img.save_png(out.path_join(name+".png")) == OK, name)
			observations.append({"frame":name,"act":act,"progress":n,"variant":variant,"counts":spread.counts_label.text,"held":spread.held_status.text,"discard":spread.discard_status.text})

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 1 or DisplayServer.get_name() == "headless":
		quit(1)
		return
	out = args[0]
	root.size = Vector2i(1280,720)
	state = root.get_node("RunState")
	var save: GDScript = load("res://scripts/core/run_save_service.gd")
	var memory: GDScript = load("res://scripts/memory/memory_profile.gd")
	var archive: GDScript = load("res://scripts/core/wizard_archive.gd")
	save.shared = save.new()
	memory.shared = memory.new()
	archive.shared = archive.new()
	_check(FileAccess.get_sha256(SOURCE) == SHA,"exact approved bitmap")
	state.reset_run()
	state.choose_protagonist("knight")
	for id in IDS:
		_check(state.get_card(id) != null,"actual Act I card " + id)
	var spread: Control = (load(OVERLAY) as PackedScene).instantiate()
	root.add_child(spread)
	await create_timer(0.85).timeout
	for n in range(13):
		state.cards_resolved = n
		state.resolved_card_ids = IDS.slice(0,n)
		state.rejected_card_ids = REJECTED.slice(0,mini(n,4))
		state.held_card_id = "borrowed_boots" if n >= 4 and n < 12 else ""
		spread.refresh()
		await _capture(spread,1,n)
	spread.free()
	state.reset_run()
	host = (load("res://scenes/dev/act2_southern_road_deck.tscn") as PackedScene).instantiate() as Control
	root.add_child(host)
	current_scene = host
	await process_frame
	var records: Array[Dictionary] = []
	for data: Dictionary in host.RUN.CATALOG.data:
		if data.get("options",[]).is_empty(): continue
		state.reset_run()
		state.choose_protagonist("knight")
		state.gold = 100
		host.route.setup(713)
		host.route.active = data
		for option: Dictionary in data.options:
			for flag in option.get("requires",[]):
				host.route.facts[flag] = true
			var result: String = host.route.resolve_event(state,option.id)
			if not result.is_empty() and host.route.history.size() == 1:
				records.append(host.route.history[0].duplicate(true))
				break
		if records.size() >= 12: break
	_check(records.size() == 12,"actual road result records")
	if records.size() != 12:
		quit(1)
		return
	host._show_start()
	_check(host.start_review(3,713),"isolated Act II host")
	host.route.history.clear()
	host.route.history.append_array(records)
	host.route.boss_won = false
	host._show_journal()
	await create_timer(0.85).timeout
	spread = host.screen.get_node_or_null("JourneyJournal")
	if spread == null:
		quit(1)
		return
	for n in range(13):
		spread.road_view.history = records.slice(0,n)
		spread.refresh()
		await _capture(spread,2,n)
	_check(save.shared.path.is_empty() and memory.shared.path.is_empty() and archive.shared.path.is_empty(),"isolated profiles")
	_check(FileAccess.get_sha256(SOURCE) == SHA,"source remains exact")
	var f := FileAccess.open(out.path_join("observations.json"),FileAccess.WRITE)
	f.store_string(JSON.stringify({"checks":checks,"failures":failures,"observations":observations}))
	f.close()
	print("Q07_NARRATIVE_CAPTURE_PASS" if failures.is_empty() else "Q07_NARRATIVE_FAIL")
	quit(0 if failures.is_empty() else 1)
