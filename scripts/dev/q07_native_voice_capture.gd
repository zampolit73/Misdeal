extends SceneTree
## Real production host in isolated F6 mode. Battle outcome/final fact fixtures
## intentionally controlled; no claim of a natural full campaign.

var failures: Array[String] = []
var observations: Array[Dictionary] = []
var output := ""
var state: Node
var host: Control
var checks := 0

func _initialize() -> void:
	call_deferred("_run")

func _check(ok: bool, message: String) -> bool:
	checks += 1
	if not ok:
		failures.append(message)
		push_error("Q07_VOICE_FAIL: " + message)
	return ok

func _save(name: String, details: Dictionary) -> void:
	await process_frame
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	if _check(image != null and image.get_size() == Vector2i(1280, 720), name + " native size"):
		_check(image.save_png(output.path_join(name + ".png")) == OK, name + " saved")
	details["frame"] = name
	observations.append(details)

func _fresh() -> bool:
	host._show_start()
	return _check(host.start_review(3, 713), "real isolated host setup")

func _card(id: String) -> Dictionary:
	for data: Dictionary in host.RUN.CATALOG.data:
		if data.id == id:
			return data
	return {}

func _fit(label: Label, message: String) -> void:
	await process_frame
	_check(label.get_line_count() <= label.get_visible_line_count(), message + " fully visible")

func _chapters() -> void:
	if not _fresh():
		return
	var anchors := {
		1: "«Смотри: Гарт раздаёт хлеб у мельницы. Пока дорога в город открыта.»",
		5: "«Люди Гарта открыли переправу. Теперь даже рыбаки платят. Вот тебе и сделка.»",
		9: "«С ярмарки уходят семьи. Гарт держит обоз и возчиков у заставы. Ставки растут.»",
		13: "«Гарт хочет гарантий для деревень. Ты требуешь отпустить людей. Последняя карта.»",
	}
	for slot in range(1, 14):
		await process_frame
		var line := host.table_view.get_node("WizardLine") as Label
		var speaker := host.table_view.get_node("WizardLinePanel/Speaker") as Label
		var chapter := anchors.has(slot)
		_check(speaker.text == ("ВОЛШЕБНИК" if chapter else "ИТОГ"), "correct speaker at slot %d" % slot)
		_check(line.text == (anchors[slot] if chapter else host.last_message), "exact copy at slot %d" % slot)
		await _fit(line, "slot %d copy" % slot)
		if chapter and slot > 1:
			_check(line.tooltip_text == "Предыдущая карта: " + host.last_message, "previous result retained at chapter %d" % slot)
		var before: Dictionary = {"history":host.route.history.duplicate(true), "facts":host.route.facts.duplicate(true), "gold":state.gold, "rng":host.route.rng.state, "offers":host.route.offered.duplicate(true)}
		if chapter or slot == 3:
			await _save("slot_%02d" % slot, {"slot":slot,"speaker":speaker.text,"text":line.text,"previous":host.last_message,"size":line.get_theme_font_size("font_size")})
		_check(before.history == host.route.history and before.facts == host.route.facts and before.gold == state.gold and before.rng == host.route.rng.state and before.offers == host.route.offered, "view preserves route at slot %d" % slot)
		if slot == 13:
			_check(host.route.offered.size() == 1 and host.route.offered[0].id == host.RUN.BOSS_ID, "boss still after XII")
			break
		var data: Dictionary = host.route.offered[0]
		_check(host.route.choose(data.id), "real dealer accepts selected card")
		var summary := ""
		if data.has("fight"):
			summary = host.route.resolve_fight(state, true, true)
		else:
			for option in host.route.options(state):
				if option.enabled:
					summary = host.route.resolve_event(state, option.id)
					break
		if not _check(not summary.is_empty(), "existing result resolved %s" % data.id):
			return
		host.last_message = summary
		host._show_offers()

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 1 or DisplayServer.get_name() == "headless":
		quit(1)
		return
	output = args[0]
	root.size = Vector2i(1280, 720)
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
	await _chapters()
	_check(save.shared.path.is_empty() and memory.shared.path.is_empty() and archive.shared.path.is_empty(), "isolated profiles")
	var file := FileAccess.open(output.path_join("observations.json"), FileAccess.WRITE)
	if file == null:
		quit(1)
		return
	file.store_string(JSON.stringify({"checks":checks,"failures":failures,"observations":observations}, "\t"))
	file.close()
	current_scene = null
	for child in host.find_children("*", "AudioStreamPlayer", true, false):
		child.stop()
		child.stream = null
	host.free()
	await process_frame
	if failures.is_empty():
		print("Q07_VOICE_CAPTURE_PASS")
	quit(0 if failures.is_empty() else 1)
