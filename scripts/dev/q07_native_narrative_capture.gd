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
		push_error("Q07_NARRATIVE_FAIL: " + message)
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

func _check_results() -> void:
	# Independent expected text and all existing eight authored facts.
	var expected := {
		"road_cleared":"Перекрёсток открыт",
		"village_rations":"Деревенский паёк возвращён",
		"mill_recovered_sacks":"Мешки у мельницы отбиты",
		"quiet_road":"Сигнал дозорного сорван",
		"grain_kept":"Зерно у обоза сохранено",
		"grain_reserved":"Запас зерна в амбаре сохранён",
		"horn_stopped":"Сигнал сорван, резерв ослаблен",
		"genuine_seal":"Подлинная печать у отряда"
	}
	var missed := {
		"village_rations":"Паёк не удалось вернуть",
		"quiet_road":"Сигнал не удалось сорвать",
		"grain_kept":"Носильщик не перехвачен вовремя",
		"horn_stopped":"Сигнал не удалось сорвать"
	}
	var covered := 0
	for data: Dictionary in host.RUN.CATALOG.data:
		if not data.has("fight") or not data.fight.has("flag"):
			continue
		var flag: String = data.fight.flag
		covered += 1
		for objective in ([true, false] if data.fight.has("target") else [true]):
			state.reset_run()
			state.choose_protagonist("knight")
			host.route.setup(713)
			host.route.active = data
			var gold: int = state.gold
			var rng_state: int = host.route.rng.state
			var summary: String = host.route.resolve_fight(state, true, objective)
			_check(summary.ends_with(expected[flag] if objective else missed[flag]), data.id + " truthful text")
			_check(state.gold - gold == int(data.fight.reward), data.id + " exact reward")
			_check(host.route.facts.has(flag) == objective, data.id + " original fact rule")
			_check(state.get_event_outcome(data.id) == (flag if objective else "victory"), data.id + " original outcome")
			_check(host.route.history.size() == 1 and host.route.history[0].result == summary, data.id + " journal text")
			_check(host.route.rng.state == rng_state, data.id + " unchanged RNG")
	_check(covered == 8, "all eight authored flag encounters")

func _offer_case(objective: bool) -> void:
	if not _fresh():
		return
	# At slot II the preceding event is a fixture; resolution itself is real.
	var first: Dictionary = host.route.offered[0]
	host.route.choose(first.id)
	host.route._complete("Предыдущая карта разрешена")
	var card := _card("act2_night_collectors")
	host.route.remaining.erase(card)
	host.route.active = card
	host.last_message = host.route.resolve_fight(state, true, objective)
	host._show_offers()
	await create_timer(0.5).timeout
	var line := host.table_view.get_node("WizardLine") as Label
	_check(line.text == host.last_message, "offer shows actual consequence")
	await _fit(line, "offer consequence")
	await _save("offer_success" if objective else "offer_missed", {"text":line.text,"objective":objective})
	host._show_journal()
	await process_frame
	var journal: Control = host.screen.get_node_or_null("JourneyJournal")
	if _check(journal != null, "actual Fate journal opens"):
		journal._show_history_detail(1)
		await process_frame
		_check(journal.detail_body.text == host.last_message, "journal preserves exact consequence")
		await _save("journal_success" if objective else "journal_missed", {"text":journal.detail_body.text,"objective":objective})

func _ending_case(proof: bool, transport: bool) -> void:
	if not _fresh():
		return
	host.route.boss_won = true
	host.route.facts = {}
	if proof:
		host.route.facts["grain_proof"] = true
	if transport:
		host.route.facts["transport"] = true
	var before: Dictionary = host.route.facts.duplicate(true)
	host._show_ending()
	await process_frame
	var divide := host.screen.find_child("DivideGrainButton", true, false) as Button
	var status := host.screen.find_child("GrainRequirements", true, false) as Label
	if not _check(divide != null and status != null, "actual ending controls"):
		return
	var expected := "Ведомость: %s  ·  Транспорт: %s" % ["есть" if proof else "нет", "есть" if transport else "нет"]
	_check(status.text == expected and divide.disabled == not (proof and transport), "accurate visible prerequisite state")
	await _fit(status, "ending requirements")
	await _save("ending_%d%d" % [int(proof), int(transport)], {"text":status.text,"enabled":not divide.disabled})
	_check(host.route.facts == before and host.route.ending.is_empty(), "view does not grant conditions")
	if proof and transport:
		divide.pressed.emit()
		_check(host.phase == "done" and host.route.ending == "divide" and state.get_event_outcome("act2_gate_grain") == "divide", "actual enabled choice commits existing ending")
	else:
		_check(not host.choose_ending("divide") and host.route.ending.is_empty(), "missing facts prevent divide")
		_check(host.choose_ending("city") and host.route.ending == "city", "ordinary ending remains available")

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
	_check_results()
	await _offer_case(true)
	await _offer_case(false)
	await _ending_case(false, false)
	await _ending_case(true, false)
	await _ending_case(false, true)
	await _ending_case(true, true)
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
		print("Q07_NARRATIVE_CAPTURE_PASS")
	quit(0 if failures.is_empty() else 1)
