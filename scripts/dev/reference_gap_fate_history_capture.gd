extends SceneTree
# Isolated actual production Act II event resolver and journal. No player slot.
var checks := 0
var failures: Array[String] = []
var observations: Array[Dictionary] = []
var state: Node
var host: Control
var output := ""

func _initialize() -> void:
	call_deferred("_run")

func _check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures.append(label)
		push_error("Q07_NARRATIVE_FAIL: " + label)

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 1 or DisplayServer.get_name() == "headless":
		quit(1)
		return
	output = args[0]
	root.size = Vector2i(1280,720)
	state = root.get_node("RunState")
	var save: GDScript = load("res://scripts/core/run_save_service.gd")
	var memory: GDScript = load("res://scripts/memory/memory_profile.gd")
	var archive: GDScript = load("res://scripts/core/wizard_archive.gd")
	save.shared = save.new()
	memory.shared = memory.new()
	archive.shared = archive.new()
	host = (load("res://scenes/dev/act2_southern_road_deck.tscn") as PackedScene).instantiate() as Control
	root.add_child(host)
	current_scene = host
	await process_frame
	var records: Array[Dictionary] = []
	for data: Dictionary in host.RUN.CATALOG.data:
		for option: Dictionary in data.get("options", []):
			state.reset_run()
			state.choose_protagonist("knight")
			state.gold = 100
			host.route.setup(713)
			host.route.active = data
			for flag in option.get("requires", []):
				host.route.facts[flag] = true
			var result: String = host.route.resolve_event(state, option.id)
			if not result.is_empty() and host.route.history.size() == 1:
				records.append(host.route.history[0].duplicate(true))
	records.sort_custom(func(a: Dictionary,b: Dictionary) -> bool: return String(a.result).length() > String(b.result).length())
	_check(records.size() >= 20,"real authored result coverage")
	if records.size() < 12:
		quit(1)
		return
	host._show_start()
	_check(host.start_review(3,713),"real isolated host")
	host.route.history.clear()
	for i in range(12):
		host.route.history.append(records[i])
	host.route.boss_won = false
	var before: Array = host.route.history.duplicate(true)
	host._show_journal()
	await create_timer(0.5).timeout
	var journal: Control = host.screen.get_node_or_null("JourneyJournal")
	if journal == null:
		quit(1)
		return
	for i in range(12):
		journal._show_history_detail(i)
		await process_frame
		var title: Label = journal.detail_title
		var body: Label = journal.detail_body
		var panel: Panel = journal.detail_panel
		_check(body.text == records[i].result,"exact result %d" % i)
		_check(title.get_line_count() <= title.get_visible_line_count(),"title fits %d" % i)
		_check(body.get_line_count() <= body.get_visible_line_count(),"body fits %d" % i)
		_check(Rect2(0,0,1280,720).encloses(panel.get_global_rect()),"panel in view %d" % i)
		_check(panel.mouse_filter == Control.MOUSE_FILTER_IGNORE,"noninteractive hover panel")
		if i in [0, 5, 11]:
			await RenderingServer.frame_post_draw
			var name := "history_%02d" % i
			var image := root.get_texture().get_image()
			_check(image != null and image.get_size() == Vector2i(1280,720),"native image")
			_check(image.save_png(output.path_join(name+".png")) == OK,"native save")
			observations.append({"frame":name,"title":title.text,"body":body.text,"lines":body.get_line_count(),"visible":body.get_visible_line_count(),"panel":[panel.size.x,panel.size.y]})
	_check(host.route.history == before,"no journal state mutation")
	_check(save.shared.path.is_empty() and memory.shared.path.is_empty() and archive.shared.path.is_empty(),"isolated saves")
	var f := FileAccess.open(output.path_join("observations.json"),FileAccess.WRITE)
	f.store_string(JSON.stringify({"checks":checks,"failures":failures,"observations":observations,"records":records.size()}))
	f.close()
	print("Q07_NARRATIVE_CAPTURE_PASS" if failures.is_empty() else "Q07_NARRATIVE_FAIL")
	quit(0 if failures.is_empty() else 1)
