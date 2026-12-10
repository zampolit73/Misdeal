extends SceneTree
## Scoped F6 setup and market fixture, not a natural campaign run.
const RUN := preload("res://scripts/core/act2_southern_road_run.gd")
var checks := 0
var failures := 0

func _initialize() -> void:
	_run.call_deferred()

func _check(ok: bool, detail: String) -> bool:
	checks += 1
	if not ok:
		failures += 1
		push_error("ROAD_BUILDS_UI: " + detail)
	return ok

func _run() -> void:
	for path in ["core/run_save_service", "core/wizard_archive", "memory/memory_profile"]:
		var service := load("res://scripts/%s.gd" % path) as GDScript
		service.shared = service.new()
	var state := root.get_node("RunState")
	var deck := (load("res://scenes/dev/act2_southern_road_deck.tscn") as PackedScene).instantiate()
	root.add_child(deck)
	var roles := ["knight", "ranger", "mage"]
	for index in range(roles.size()):
		for count in range(1, 4):
			deck._show_start()
			await process_frame
			var protagonist := deck.screen.find_child("ReviewProtagonist", true, false) as OptionButton
			var toggle := deck.screen.find_child("RoadFavorsPreview", true, false) as CheckButton
			var party: OptionButton
			for node in deck.screen.find_children("*", "OptionButton", true, false):
				if node != protagonist:
					party = node as OptionButton
			var start: Button
			for node in deck.screen.find_children("*", "Button", true, false):
				if node.text == "НАЧАТЬ ЗАБЕГ":
					start = node as Button
			if not _check(protagonist != null and party != null and toggle != null and start != null, "setup controls exist"):
				quit(1)
				return
			_check(not toggle.button_pressed and protagonist.selected == 0 and party.selected == 2, "default setup unchanged")
			protagonist.select(index)
			party.select(count - 1)
			var experimental := index != 0 or count != 3
			toggle.button_pressed = experimental
			start.pressed.emit()
			await process_frame
			_check(deck.phase == "offer" and state.get_party_size() == count and roles[index] in state.party_roles, "selected hero and party count %d/%d" % [index, count])
			_check(deck.route.road_favors_enabled == experimental and deck.route.market_build_choices_enabled == experimental, "opt-in agrees with controls")
			_check(deck._safe() and state.gold == 40, "isolated start")
	deck._show_start()
	_check(deck.start_review(1, 713, true, "mage"), "solo mage fixture")
	for event in RUN.CATALOG.data:
		if event.id == "act2_salt_for_flour":
			deck.route.active = event
			break
	state.gold = 18
	deck._show_card()
	await process_frame
	await process_frame
	var row := deck.screen.get_node_or_null("EventChoices") as HBoxContainer
	if not _check(row != null and row.get_child_count() == 4, "four actual illustrated choices"):
		quit(1)
		return
	for option in deck.route.options(state):
		var button := row.get_node(option.id) as Button
		var bounds := button.get_global_rect()
		_check(bounds.position.x >= 96 and bounds.end.x <= 1184 and bounds.end.y <= 641, "card within safe area " + option.id)
		_check(button.disabled != option.enabled, "real gate " + option.id)
		_check(button.get_node("Copy/Action").text == option.label, "real label " + option.id)
		for part in ["Action", "Cost", "Outcome", "Availability"]:
			var copy := button.get_node("Copy/" + part) as Label
			_check(copy.text.is_empty() or copy.get_line_count() * (copy.get_line_height() + 1) <= copy.size.y, "copy fits " + option.id + "/" + part)
		if option.has("relic"):
			_check(button.get_node("Copy/Cost").text == "18 золота", "real relic price " + option.id)
			_check(String(button.get_meta("event_outcome")).contains(state.get_artifact(option.relic).description), "exact relic effect " + option.id)
	var alt := row.get_node("gear_alt") as Button
	alt.pressed.emit()
	await process_frame
	_check(deck.route.history.size() == 1 and state.gold == 0 and state.has_artifact("iron_rosary") and not state.has_artifact("mourning_knot"), "actual alternative button grants only chosen relic")
	_check(state.get_event_outcome("act2_salt_for_flour") == "gear" and deck.phase == "travel", "canonical gear Travel route")
	_check(not deck.choose_event("gear_alt") and state.gold == 0, "no second receipt")
	deck.free()
	await process_frame
	print("ROAD_BUILDS_UI: %d/%d checks" % [checks - failures, checks])
	if failures == 0:
		print("ROAD_BUILDS_UI_PASS")
	quit(1 if failures else 0)
