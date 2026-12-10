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
		push_error("Q07_LINKS_FAIL: " + message)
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

func _resolve(id: String, option: String) -> String:
	host.route.active = _card(id)
	return host.route.resolve_event(state, option)

func _check_event_copy() -> void:
	# All annotated choices use real resolver, including dependent choices.
	var covered := 0
	for data: Dictionary in host.RUN.CATALOG.data:
		for option: Dictionary in data.get("options", []):
			if not option.has("result_copy"):
				continue
			state.reset_run()
			state.choose_protagonist("knight")
			state.gold = 100
			host.route.setup(713)
			host.route.active = data
			for flag in option.get("requires", []):
				host.route.facts[flag] = true
			var old_gold: int = state.gold
			var old_debt: int = host.route.debt
			var available: Array[Dictionary] = host.route.options(state)
			var actual := {}
			for entry in available:
				if entry.id == option.id:
					actual = entry
					break
			if not _check(not actual.is_empty() and actual.enabled, data.id + "/" + option.id + " available"):
				continue
			var summary: String = host.route.resolve_event(state, option.id)
			_check(summary.begins_with(option.result_copy), "actual result " + data.id + "/" + option.id)
			_check(state.gold - old_gold == int(actual.get("gold",0)), "exact gold")
			_check(host.route.debt - old_debt == int(actual.get("debt",0)), "exact debt")
			_check(host.route.history.size() == 1 and host.route.history[0].result == summary, "history result")
			for flag in option.get("flags", []):
				_check(host.route.facts.has(flag), "existing flag " + flag)
			_check(host.route.resolve_event(state, option.id).is_empty(), "no repeat resolution")
			covered += 1
	_check(covered == 29, "all annotated choices")
	state.reset_run()
	state.choose_protagonist("knight")
	state.gold = 100
	host.route.setup(713)
	var bought := _resolve("act2_salt_for_flour", "gear")
	_check(state.has_artifact("shieldbond") and bought.contains(state.get_artifact("shieldbond").title), "actual purchased relic named")

func _event_frame(id: String, option: String, name: String, enabled: bool) -> void:
	host.route.active = _card(id)
	host._show_card()
	await create_timer(0.4).timeout
	var button := host.screen.find_child(option, true, false) as Button
	if _check(button != null, name + " actual choice"):
		_check(button.disabled == not enabled, name + " current prerequisite")
		await _save(name, {"enabled":not button.disabled,"card":id})

func _linked_route() -> void:
	if not _fresh():
		return
	state.gold = 40
	host.route.setup(713)
	await _event_frame("act2_carters_in_ditch","fix","cart_locked",false)
	var before: Dictionary = host.route.facts.duplicate()
	_check(host.route.resolve_event(state,"fix").is_empty() and host.route.facts == before and state.gold == 40, "locked choice no mutation")
	var wager := _resolve("act2_wheel_wager","wager")
	_check(wager == "Колесо получено по ставке · +6 золота · долг +9", "wager shows actual debt")
	_check(host.route.debt == 9 and state.gold == 46 and host.route.facts.has("wheel"), "exact wager state")
	host.route.remaining.erase(_card("act2_wheel_wager"))
	host.last_message = wager
	host._show_offers()
	await create_timer(0.4).timeout
	var line := host.table_view.get_node("WizardLine") as Label
	await _fit(line,"wager summary")
	_check(line.text == wager, "actual offer debt summary")
	await _save("wager_result",{"text":line.text})
	await _event_frame("act2_carters_in_ditch","fix","cart_unlocked",true)
	var cart: String = host.route.resolve_event(state,"fix")
	_check(cart == "Подвода починена найденным колесом" and host.route.facts.has("transport") and state.gold == 46, "actual linked repair")
	_check(host.route.facts.has("wheel"), "existing persistent fact not consumed")
	_check(not host.route.facts.has("grain_proof"), "no implied proof")
	var bread := _resolve("act2_bread_with_crown","pay_for_family")
	_check(bread.contains("Найден свидетель") and not host.route.facts.has("grain_proof"), "witness not proof")
	host.route.active = _card("act2_grain_ledger")
	_check(host.route.options(state)[0].gold == -5, "actual witness discount")
	var ledger: String = host.route.resolve_event(state,"check")
	_check(ledger.begins_with("Печати сверены") and host.route.facts.has("grain_proof"), "proof after actual verification")
	# Display final conditions using real event-earned facts (controlled boss).
	host.route.boss_won = true
	host._show_ending()
	await process_frame
	var divide := host.screen.find_child("DivideGrainButton",true,false) as Button
	_check(divide != null and not divide.disabled,"both linked facts unlock existing ending")
	await _save("linked_ending",{"proof":host.route.facts.has("grain_proof"),"transport":host.route.facts.has("transport")})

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
	_check_event_copy()
	await _linked_route()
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
		print("Q07_LINKS_CAPTURE_PASS")
	quit(0 if failures.is_empty() else 1)
