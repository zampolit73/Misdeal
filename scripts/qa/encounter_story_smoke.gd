extends SceneTree
## Run under --headless --script with a disposable user directory.
## Use the live event copy for three protagonists and both states of the road.
var failures := 0
var checked := 0
var state: Node


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	for path in ["core/run_save_service", "core/wizard_archive", "memory/memory_profile"]:
		var service := load("res://scripts/%s.gd" % path) as GDScript
		service.shared = service.new()
	state = root.get_node("RunState")
	var ritual := load("res://scripts/event/table_ritual.gd") as GDScript
	for role in ["knight", "ranger", "mage"]:
		for id in ritual.EVENTS:
			prepare(role, role == "mage")
			state.active_card_id = id
			var packed := load(state.get_active_card().target_path) as PackedScene
			var event := packed.instantiate() as Control
			root.add_child(event)
			var panel: Control = event.get_node("Panel") if event.has_node("Panel") else event
			var stats: Array[Label] = []
			for key in ["GoldLabel", "Gold", "Artifacts"]:
				if panel.has_node(key):
					stats.append(panel.get_node(key))
			# Only the clock is isolated. No camera or 3D resources are needed here.
			var clock = ritual.new()
			clock.age = 3.0
			var title := panel.get_node("Title") as Label
			var quote := panel.get_node("WizardLine") as Label
			var copy := panel.get_node("Description") as Label
			clock.present_story(panel, event.choice_view, title, quote, copy)
			await process_frame
			verify(panel, id, title.text, quote.text, copy.text, stats, 376)
			clock.after = 0.4
			await process_frame
			if panel.has_node("EncounterStory") and panel.get_node("EncounterStory").visible:
				reject(id, "receipt did not clear")
			event.free()
			clock.free()
	var road := load("res://scripts/core/act2_southern_road_run.gd") as GDScript
	var deck := (load("res://scenes/dev/act2_southern_road_deck.tscn") as PackedScene).instantiate()
	root.add_child(deck)
	for card in road.CATALOG.data:
		if card.get("options", []).is_empty():
			continue
		for busy in [false, true]:
			prepare("knight", busy)
			if busy:
				state.set_event_outcome("act2_bread_with_crown", "pay_for_family")
			deck.route.setup(4201)
			deck.route.active = card
			deck._show_card()
			await process_frame
			var stats: Array[Label] = []
			var speaker := ""
			for child in deck.screen.get_children():
				if child is Label and child.visible and child.position.y <= 21:
					stats.append(child)
				if child.get_script() == load("res://scripts/ui/event_choice_presentation.gd"):
					speaker = child._reader_parts[0]
			verify(deck.screen, card.id, card.title, speaker, card.description, stats, 165)
	deck.free()
	await process_frame
	await root.get_node("SoundDirector").release_for_exit()
	print("ENCOUNTER_STORY ", checked, " layouts, ", failures, " errors")
	quit(0 if checked >= 120 and failures == 0 else 1)


func prepare(role: String, busy: bool) -> void:
	state.reset_run()
	state.choose_protagonist(role)
	state.gold = 100 if busy else 0
	if busy:
		state.wizard_debt_active = true
		state.sacrifice_order_ready = true
		state.wizard_mark_danger_active = true
		state.defiance_order_ready = true
		for key in ["rations_hidden", "southern_march", "silenced_witness"]:
			state.castle_memory_facts[key] = true


func verify(panel: Control, id: String, title: String, quote: String, copy: String, stats: Array[Label], bottom: int) -> void:
	checked += 1
	var story = panel.get_node_or_null("EncounterStory")
	if story == null:
		return reject(id, "missing story")
	story._update(1.2)
	if panel.get_node("EventHeader").visible or story.mouse_filter != Control.MOUSE_FILTER_IGNORE:
		reject(id, "duplicate header or blocked input")
	if stats.is_empty() or story.fields.intersects(story.border) or story.fields.end.y > bottom:
		reject(id, "unsafe bounds")
	var strip := panel.get_node("EventStats") as Control
	for value in stats:
		if not strip.get_rect().encloses(value.get_rect()):
			reject(id, "stats outside strip")
		var width := value.get_theme_font("font").get_string_size(value.text, HORIZONTAL_ALIGNMENT_LEFT, -1, value.get_theme_font_size("font_size")).x
		if Rect2(value.position, Vector2(width, value.size.y)).intersects(story.border):
			reject(id, "title covers stats")
	for i in 3:
		var label: Label = [story.heading, story.voice, story.body][i]
		var source: String = [title, quote, copy][i]
		if label.visible != (not source.is_empty()) or label.text.replace("\n", " ") != source.replace("\n", " "):
			reject(id, "story changed")
		if label.visible and label.get_line_count() * label.get_line_height() > label.size.y:
			reject(id, "clipping")
	if story.voice.visible and story.voice.get_rect().intersects(story.body.get_rect()):
		reject(id, "overlapping text")
	if story.body.modulate.a < 0.98:
		reject(id, "unexpected idle dimming")


func reject(id: String, message: String) -> void:
	failures += 1
	push_error("%s: %s" % [id, message])
