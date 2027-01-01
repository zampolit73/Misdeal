extends SceneTree
const SKIN := preload("res://scripts/ui/unified_card_skin.gd")
const EVENT_SKIN := preload("res://scripts/ui/event_choice_skin.gd")
## Exercises the shared event UI on the same deck controller used by the campaign.

var failures := 0
var checks := 0
var events := 0
var choices := 0
var seen_art := {}


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	for path in ["core/run_save_service", "core/wizard_archive", "memory/memory_profile"]:
		var service := load("res://scripts/%s.gd" % path) as GDScript
		service.shared = service.new()
	var run := load("res://scripts/core/act2_southern_road_run.gd") as GDScript
	var state := root.get_node("RunState")
	var scene := load("res://scenes/dev/act2_southern_road_deck.tscn") as PackedScene
	var deck := scene.instantiate()
	root.add_child(deck)
	for event in run.CATALOG.data:
		if event.get("options", []).is_empty():
			continue
		var published := 0
		for option in event.options:
			if option.has("choice_art"):
				published += 1
		_check(published == 0 or published == event.options.size(), "all choices per event: " + event.id)
		if published == 0:
			continue
		events += 1
		choices += published
		for gold in [0, 100]:
			state.reset_run()
			state.choose_protagonist("knight")
			state.gold = gold
			deck.route.setup(4201)
			deck.route.active = event
			deck._show_card()
			await process_frame
			await process_frame
			_inspect(deck, event, gold)
		for option in event.options:
			if not option.has("requires"):
				continue
			var name := "EventChoices/%s" % option.id
			var button := deck.screen.get_node(name) as Button
			_check(button.disabled, "missing road resource or fact locks " + option.id)
			for fact in option.requires:
				deck.route.facts[fact] = true
			deck._show_card()
			button = deck.screen.get_node(name) as Button
			_check(not button.disabled, "supplied road resource or fact unlocks " + option.id)
			deck.route.facts.clear()
			deck._show_card()
		if event.id == "act2_borrowed_bed":
			_check_healing(deck)
		if event.id == "act2_grain_ledger":
			_check_ledger_discount(deck)

	# Drive keyboard confirmation through a real focused Button, then the real Travel route.
	# The opening event is in the first published packet and has one blocked choice at zero gold.
	if events > 0:
		state.reset_run()
		state.choose_protagonist("knight")
		state.gold = 0
		deck.route.setup(4201)
		deck.route.active = run.CATALOG.data[0]
		deck._show_card()
		await process_frame
		await process_frame
		var row := deck.screen.get_node("EventChoices") as HBoxContainer
		var salvage := row.get_node("wheel") as Button
		_check(salvage.has_focus(), "keyboard focus skips locked deserter option")
		_key(KEY_ENTER)
		await process_frame
		_check(deck.phase == "travel" and deck.route.facts.has("wheel"), "Enter resolves the focused choice and opens Travel")
		_key(KEY_ENTER)
		_check(deck.route.history.size() == 1 and state.gold == 0, "repeated Enter does not duplicate an effect")
		state.reset_run()
		state.choose_protagonist("knight")
		state.gold = 10
		deck.route.setup(4201)
		deck.route.active = run.CATALOG.data[0]
		deck._show_card()
		await process_frame
		await process_frame
		var guide := deck.screen.get_node("EventChoices/guide") as Button
		_click(guide.get_global_rect().get_center())
		await process_frame
		_check(deck.phase == "travel" and deck.route.facts.has("guide") and state.gold == 5,
			"mouse confirms the paid choice at its live price")
	deck.free()
	await process_frame
	await root.get_node("SoundDirector").release_for_exit()
	OS.delay_msec(160)
	await process_frame
	print("ACT II event choice cards: %d events, %d choices, %d/%d checks" % [events, choices, checks - failures, checks])
	quit(1 if failures > 0 or events == 0 else 0)

func _check_healing(deck: Control) -> void:
	var state: Node = deck.state
	state.recruit_companion("ranger", "QA")
	state.recruit_companion("mage", "QA")
	for role in state.party_roles:
		state.record_battle_health(role, state.get_hero_max_hp(role))
	state.change_hero_hp("knight", -25.0)
	state.change_hero_hp("ranger", -3.5)
	var before: Dictionary = state.hero_current_hp.duplicate()
	deck._show_card()
	var rest: Button = deck.screen.get_node("EventChoices/rest")
	var help: Button = deck.screen.get_node("EventChoices/help")
	_check(rest.get_node("Copy/Effect0").text == "+23.5 HP отряду", "paid healing capped per hero")
	_check(help.get_node("Copy/Effect0").text == "+11.5 HP отряду", "free healing capped per hero")
	_check(rest.accessibility_description.contains("Рыцарь +20") and rest.accessibility_description.contains("Следопыт +3.5") and rest.accessibility_description.contains("Маг +0"), "reader includes all three heroes")
	_check(state.hero_current_hp == before and state.gold == 100, "reading the card changes nothing")
	var result: String = deck.route.resolve_event(state, "rest")
	_check(result.contains("+23.5 HP") and state.gold == 91 and state.get_hero_current_hp("ranger") == state.get_hero_max_hp("ranger"), "actual healing matches preview")

func _check_ledger_discount(deck: Control) -> void:
	var path := "EventChoices/check"
	deck.state.gold = 5
	deck._show_card()
	var button := deck.screen.get_node(path) as Button
	_check(button.disabled and button.get_node("Copy/Cost").text == "14 золота", "ledger requires the full price without the miller's lead")
	deck.state.set_event_outcome("act2_bread_with_crown", "pay_for_family")
	deck._show_card()
	button = deck.screen.get_node(path) as Button
	_check(not button.disabled and button.get_node("Copy/Cost").text == "−5 золота · останется 0", "the miller's lead updates the live ledger price and gate")


func _inspect(deck: Control, event: Dictionary, gold: int) -> void:
	var options: Array[Dictionary] = deck.route.options(deck.state)
	var row := deck.screen.get_node("EventChoices") as HBoxContainer
	var backdrop := deck.screen.get_node("ActiveCardArt") as TextureRect
	_check(backdrop.texture == deck._offer_art(event) and backdrop.z_index < row.z_index
		and backdrop.mouse_filter == Control.MOUSE_FILTER_IGNORE, "original event backdrop stays behind input: " + event.id)
	_check(row.get_child_count() == options.size(), "one Button per choice: " + event.id)
	var enabled: Array[Button] = []
	for option in options:
		var label: String = "%s/%s at %d gold" % [event.id, option.id, gold]
		var button := row.get_node(option.id) as Button
		var frame := button.get_node("DecisionFrame") as TextureRect
		_check(frame.texture == EVENT_SKIN.decision_face() and SKIN.is_open_face(frame) and frame.has_node("PaperStock") and (frame.get_node_or_null("PaperCut") as Control) != null and frame.get_node("PaperCut").visible, "shared Chapel decision face: " + label)
		_check(button.has_node("Copy/CostHeader") and button.has_node("Copy/EffectHeader"), "explicit cost/effect: " + label)
		var art := button.get_node("ChoiceArt") as TextureRect
		var aperture := button.get_node("DecisionPrintedAperture") as TextureRect
		_check(aperture.get_rect().encloses(art.get_rect()) and aperture.size.x == frame.size.x
			and aperture.texture.atlas == EVENT_SKIN.C10.CHAPEL.GLASS and aperture.has_node("ChapelPanel")
			and aperture.mouse_filter == Control.MOUSE_FILTER_IGNORE, "aligned noninteractive aperture: " + label)
		_check(art.texture != null and art.texture.resource_path == option.choice_art, "mapped texture: " + label)
		if gold == 100:
			_check(not seen_art.has(option.choice_art), "distinct art path: " + label)
			seen_art[option.choice_art] = true
		_check(button.disabled != option.enabled, "real rule gate: " + label)
		var cost := int(option.get("gold", 0))
		var expected_cost := "Без платы"
		if cost < 0:
			expected_cost = "−%d золота · останется %d" % [-cost, gold + cost] if option.enabled and gold + cost >= 0 else "%d золота" % -cost
		_check(button.get_node("Copy/Cost").text == expected_cost, "live cost: " + label)
		if gold + cost < 0 and option.id != "treat":
			_check(button.get_node("Copy/Availability").text == "Не хватает %d золота" % (-cost - gold), "shortfall: " + label)
		if option.has("heal"):
			_check(button.get_node("Copy/Effect0").text == "Отряд здоров", "no phantom healing at full health: " + label)
		_check(button.get_node("Copy/Action").text == option.label, "real action label: " + label)
		_check(not button.get_node("Copy/Outcome").text.is_empty(), "outcome copy: " + label)
		var typed_rows: Array = button.get_meta("event_effect_rows", [])
		for index in typed_rows.size():
			var effect := button.get_node("Copy/Effect%d" % index) as Label
			_check(effect.get_theme_font("font") == EVENT_SKIN.EVENT_TITLE, "printed numeric effect: " + label)
			_check(effect.text == typed_rows[index].text and effect.get_theme_color("font_color") == EVENT_SKIN.paper_ink(typed_rows[index].ink) and effect.get_line_count() * (effect.get_line_height() + 1) <= effect.size.y, "typed effect row: " + label)
		_check(button.get_global_rect().end.x <= 1184 and button.get_global_rect().end.y <= 641, "card within safe area: " + label)
		for part in ["Action", "Cost", "Outcome", "Availability"]:
			var copy := button.get_node("Copy/" + part) as Label
			_check(copy.text.is_empty() or copy.get_line_count() * (copy.get_line_height() + 1) <= copy.size.y, "copy fits " + part + ": " + label)
		if button.disabled:
			_check(button.focus_mode == Control.FOCUS_NONE and not button.get_node("Copy/Availability").text.is_empty(), "disabled state: " + label)
		else:
			enabled.append(button)
	if not enabled.is_empty():
		if event.id == "act2_river_healer":
			_check(row.get_node("leave").has_focus(), "healthy party defaults to leaving")
			_check(row.get_node("treat").disabled and row.get_node("treat/Copy/Availability").text == "Лечение не требуется", "no payment for a healthy party")
			if gold >= 10:
				_key(KEY_LEFT)
				_check(row.get_node("fund").has_focus(), "donation reachable by keyboard")
			return
		_check(enabled.front().has_focus(), "first available option holds focus: " + event.id)
		if enabled.size() > 1:
			_key(KEY_RIGHT)
			_check(enabled[1].has_focus(), "arrow focus movement: " + event.id)


func _key(keycode: Key) -> void:
	var key := InputEventKey.new()
	key.keycode = keycode
	key.pressed = true
	root.push_input(key)
	key.pressed = false
	root.push_input(key)

func _click(position: Vector2) -> void:
	root.notify_mouse_entered()
	var motion := InputEventMouseMotion.new()
	motion.position = position
	root.push_input(motion, true)
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.position = position
	click.pressed = true
	root.push_input(click, true)
	click.pressed = false
	root.push_input(click, true)

func _check(ok: bool, detail: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("ACT II event choice cards: " + detail)
