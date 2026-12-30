extends Node
## Presentation for the existing event buttons. Costs and restrictions come from their scene adapters.

const UI := preload("res://scripts/ui/misdeal_ui_kit.gd")
const UNIFIED := preload("res://scripts/ui/unified_card_skin.gd")
const SKIN := preload("res://scripts/ui/event_choice_skin.gd")
const PHYSICAL := preload("res://scripts/ui/physical_card_skin.gd")
const READER := preload("res://scenes/table/card_lore_inspect.tscn")
const SELECTED_INK := Color("f0dfc1")
const BONE := Color("e1d0b8")
const INK := UNIFIED.GOLD
const MUTED := Color("c5b3a4")
const ROMAN := ["I", "II", "III", "IV"]
const BACKDROP_GRADE := Color(0.91, 0.86, 0.83)
const ROW_BOUNDS := Rect2(96, 169, 1088, SKIN.HEIGHT)

var ledger_pilot := false
var printed_pilot := true
var _cards: Array[Button] = []
var _actions: Array[Button] = []
var _pending: Button
var _hint: Label
var _footer: Panel
var _result: Label
var _reader_button: Button
var _reader_parts: Array[String] = []
var _finished := false
var _hovered: Button
var _active_reader: Control


# Both acts share the same live event readout, not a second set of labels.
static func run_stats(state: Node, extra_conditions := "") -> PackedStringArray:
	var gold := "ЗОЛОТО: %d" % state.gold
	var party := "ОТРЯД: %d/3   |   РАЗВИТИЕ: %d   |   ДОП.: %s   |   РЕЛИКВИИ: %d" % [
		state.get_party_size(), state.hero_upgrade_ids.size(), state.get_extra_upgrade_progress_text(), state.artifact_ids.size()
	]
	var conditions: String = state.get_run_condition_text()
	if not extra_conditions.is_empty():
		conditions += (" • " if not conditions.is_empty() else "") + extra_conditions
	if not conditions.is_empty():
		party += "   |   " + conditions
	return PackedStringArray([gold, party])


func track(buttons: Array[Button]) -> void:
	for button in buttons:
		button.pressed.connect(_remember.bind(button))


func build(surface: Control, row: HBoxContainer, title: Label, quote: Label, description: Label,
		result: Label, stats: Array[Label], cards: Array[Button]) -> void:
	_result = result
	_plate(surface, "EventStats", Rect2(96, 17, 1088, 33), true)
	SKIN.header_print(_plate(surface, "EventHeader", Rect2(96, 46, 1088, 119)))
	for index in stats.size():
		var bounds := Rect2(123, 21, 1034, 24)
		if stats.size() == 2:
			bounds = Rect2(123, 21, 150, 24) if index == 0 else Rect2(281, 21, 876, 24)
		_style_label(stats[index], bounds, 13, BONE, false)
		stats[index].text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		stats[index].tooltip_text = stats[index].text
		stats[index].mouse_filter = Control.MOUSE_FILTER_PASS
	_style_label(title, Rect2(123, 52, 858, 37), 30, Color("#ffdf9f"), false)
	title.add_theme_font_override("font", SKIN.EVENT_TITLE)
	for point in range(30, 17, -1):
		title.add_theme_font_size_override("font_size", point)
		if SKIN.EVENT_TITLE.get_string_size(title.text, HORIZONTAL_ALIGNMENT_LEFT, -1, point).x <= title.size.x:
			break
	_style_label(quote, Rect2(123, 91, 1034, 22), 18, Color("#f3c588"), false)
	quote.add_theme_font_override("font", SKIN.EVENT_VOICE)
	_style_label(description, Rect2(123, 113, 1034, 45), 17, BONE, true)
	description.add_theme_font_override("font", SKIN.EVENT_STORY)
	quote.max_lines_visible = 1
	quote.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	description.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	_reader_parts = [quote.text, description.text]
	_reader_button = _small_button(surface, "Читать полностью", Rect2(997, 122, 160, 28))
	_reader_button.pressed.connect(_open_reader.bind(title.text))
	_reader_button.hide()
	if description.get_line_count() > 2 or quote.get_theme_font("font").get_string_size(
			quote.text, HORIZONTAL_ALIGNMENT_LEFT, -1, quote.get_theme_font_size("font_size")).x > quote.size.x:
		description.size.x = 867
		_reader_button.show()
	description.max_lines_visible = 2

	for button in cards:
		if button.visible:
			_cards.append(button)
	var width := 260 if _cards.size() == 4 else 312
	var expansion := 0
	for index in _cards.size():
		var button := _cards[index]
		var overflow := _build_card(button, index, width)
		if printed_pilot:
			expansion = maxi(expansion, _required_copy_expansion(button, width))
		elif overflow:
			expansion = SKIN.COPY_EXPANSION
	if expansion > 0:
		for button in _cards:
			_enlarge_copy(button, width, expansion)
	for button in _cards:
		if printed_pilot:
			SKIN.ink_copy(button)
		PHYSICAL.prepare_motion(button)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 14)
	row.z_index = 3
	_place(row, ROW_BOUNDS)

	_footer = _plate(surface, "EventContext", Rect2(96, 641, 1088, 58), true)
	_hint = _label(_footer, "Hint", "", Rect2(27, 6, 1034, 46), 14, BONE, true)
	_style_label(result, Rect2(123, 647, 1034, 46), 15, BONE, true)
	result.hide()
	_update_hint()
	_wire_focus()


func show_result(continue_button: Button = null, expanded_receipt := false) -> void:
	_finished = true
	_hint.hide()
	for button in _cards:
		PHYSICAL.reset_motion(button)
		var restriction := button.get_node("Copy/Availability") as Label
		restriction.text = "ВЫБРАНО" if button == _pending else ""
		_place(restriction, Rect2(28, 370, button.size.x - 56, 30))
		restriction.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		restriction.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		restriction.add_theme_color_override("font_color", SELECTED_INK)
		restriction.hide()
		var action := button.get_node("Copy/UnifiedAction") as TextureRect
		action.texture = UNIFIED.button_texture("pressed" if button == _pending else "disabled")
		action.get_node("Caption").text = "ВЫБРАНО" if button == _pending else "ЗАВЕРШЕНО"
		action.get_node("Caption").add_theme_color_override("font_color", (SKIN.PAPER_INK if button == _pending else SKIN.PAPER_MUTED) if printed_pilot else (UNIFIED.GOLD if button == _pending else UNIFIED.DISABLED))
		if printed_pilot:
			SKIN.action_ink(action, button != _pending, button == _pending)
			if button == _pending:
				SKIN.mark_selected(action)
		_shade_card(button, 1.16 if button == _pending else 0.8)
		button.focus_mode = Control.FOCUS_NONE
	_result.show()
	if continue_button != null:
		continue_button.show()
		UI.apply_action_button(continue_button, UI.GOLD, true)
		continue_button.z_index = 3
		_place(continue_button, Rect2(923, 649, 234, 42))
		_result.size.x = 789
		if expanded_receipt:
			# Cards end at y623. Use only the spare footer space; do not move the cards.
			_place(_footer, Rect2(96, 632, 1088, 78))
			_place(_result, Rect2(123, 638, 789, 66))
		continue_button.grab_focus()
	_fit(_result, 13)


func _remember(button: Button) -> void:
	if not _finished and not button.disabled and button.visible:
		_pending = button


func _build_card(button: Button, index: int, width: int) -> bool:
	var raw := button.text
	var parts := raw.split("\n\n", true, 1)
	var action := String(button.get_meta("event_action", parts[0])).strip_edges()
	var detail := String(button.get_meta("event_outcome", parts[1] if parts.size() > 1 else "")).strip_edges()
	var cost := String(button.get_meta("event_cost", "Без платы"))
	var restriction := String(button.get_meta("event_restriction", ""))
	var kind := String(button.get_meta("event_kind", "ВЫБОР"))
	var accent: Color = {
		"КРОВЬ": Color("efa89d"), "МОНЕТА": UNIFIED.GOLD, "РИТУАЛ": Color("d8bedc"),
		"ОТКАЗ": Color("c7cfc8"), "РИСК": Color("efbc89"),
	}.get(kind, UNIFIED.INK)
	if button.disabled:
		accent = accent.lerp(UNIFIED.MUTED, 0.65)
	var reader_copy := "%s\n%s\n%s" % [action, cost, detail]
	if kind == "РИСК" and not button.has_meta("event_cost"):
		reader_copy = action + "\n" + detail
	if ledger_pilot and button.has_meta("event_hp_projection"):
		reader_copy = "%s\n%s\n%s\n%s" % [action, cost, button.get_meta("event_hp_projection"), detail]
	if not restriction.is_empty():
		reader_copy += "\n" + restriction
	button.tooltip_text = ""
	button.accessibility_description = reader_copy
	button.text = ""
	button.custom_minimum_size = Vector2(width, SKIN.HEIGHT)
	button.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	button.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	for child in button.get_children():
		if child is CanvasItem and child.name != "ChoiceArt":
			child.hide()
	var art := button.get_node("ChoiceArt") as TextureRect
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	if art.stretch_mode != TextureRect.STRETCH_KEEP_ASPECT_CENTERED:
		art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	art.modulate = Color("d6cec8") if button.disabled else Color.WHITE
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_place(art, UNIFIED.art_rect(button.custom_minimum_size, SKIN.SPLIT))
	SKIN.mount(button, button.custom_minimum_size, printed_pilot, index)
	_shade_card(button, 0.95 if button.disabled else 1.0)
	var category := _label(button, "ActionType", "%s  /  %s" % [ROMAN[index], kind],
		Rect2(20, 8, width - 40, 34), 16, accent, false)
	category.z_index = 2
	category.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	category.add_theme_font_override("font", SKIN.serif())
	var copy := Control.new()
	copy.name = "Copy"
	copy.mouse_filter = Control.MOUSE_FILTER_IGNORE
	copy.z_index = 2
	button.add_child(copy)
	_place(copy, Rect2(Vector2.ZERO, button.custom_minimum_size))
	var title := _label(copy, "Action", action, Rect2(16, 185, width - 32, 40), 19, INK, true)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_override("font", SKIN.serif(true))
	_fit(title, 13)
	var explicit_reward := String(button.get_meta("event_reward", ""))
	# The Lost Purse has a fully authored reward/projection split. Do not
	# invent a reward or "no reward" for other event branches.
	if not explicit_reward.is_empty() or bool(button.get_meta("event_no_reward", false)):
		_build_tarot_reward_copy(button, copy, width, cost, detail, restriction)
	else:
		_build_effect_copy(button, copy, width, cost, detail, restriction)
	button.set_meta("event_action", action)
	button.set_meta("event_restriction", restriction)
	_bind(button)
	return _text_height(copy.get_node("Outcome")) > (copy.get_node("Outcome") as Label).size.y


func _cost_ink(button: Button, cost: String) -> Color:
	# A real payment, never an inferred penalty from a random outcome or prose.
	if cost == "Без платы" or cost == "Макс. HP без изменений":
		return UNIFIED.COPY
	if bool(button.get_meta("event_hp_gain_only", false)) and not cost.begins_with("−"):
		return UNIFIED.POSITIVE
	if cost.begins_with("−") or cost.ends_with(" золота") or bool(button.get_meta("event_hp_loss", false)):
		return UNIFIED.NEGATIVE
	return UNIFIED.COPY


func _caption(copy: Control, node_name: String, value: String, bounds: Rect2, color: Color) -> Label:
	var label := _label(copy, node_name, value, bounds, 13, color, false)
	label.add_theme_font_override("font", SKIN.serif(true))
	return label


func _build_effect_copy(button: Button, copy: Control, width: int, cost: String, detail: String, restriction: String) -> void:
	var text_width := width - 40
	var color := _cost_ink(button, cost)
	PHYSICAL.rule(copy, Rect2(21, 226, width - 42, 1))
	var cost_heading := "ЦЕНА" if color != UNIFIED.POSITIVE else "ИЗМЕНЕНИЕ HP"
	var price := cost
	var price_height := 38
	if ledger_pilot:
		cost_heading = "ОТДАЁШЬ"
		var projection := String(button.get_meta("event_hp_projection", ""))
		if not projection.is_empty():
			cost_heading = "МАКС. HP ДО НАГРАДЫ"
			price = projection
			price_height = 66
	_caption(copy, "CostHeader", cost_heading, Rect2(20, 228, text_width, 17), MUTED if color == UNIFIED.COPY else color)
	var cost_label := _label(copy, "Cost", price, Rect2(20, 246, text_width, price_height), 15, color, true)
	cost_label.add_theme_font_override("font", UNIFIED.serif(true))
	cost_label.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	_fit(cost_label, 13)
	var cost_height := maxi(20, _text_height(cost_label))
	cost_label.size.y = cost_height
	var header_y := 246 + cost_height + 3
	PHYSICAL.rule(copy, Rect2(21, header_y - 2, width - 42, 1))
	var header_color := Color("efbc89") if String(button.get_meta("event_kind", "")) == "РИСК" else MUTED
	var effect_heading := ("ПОЛУЧАЕШЬ" if not button.disabled else "УСЛОВИЕ") if ledger_pilot else "ПОСЛЕДСТВИЯ"
	_caption(copy, "EffectHeader", effect_heading, Rect2(20, header_y, text_width, 17), header_color)
	var availability := _label(copy, "Availability", restriction, Rect2(20, 365, text_width, 36), 15 if printed_pilot else 14, UNIFIED.NEGATIVE, true)
	availability.add_theme_font_override("font", UNIFIED.serif())
	availability.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	_fit(availability, 12)
	var end_y := 402
	if not restriction.is_empty():
		var restriction_height := maxi(18, _text_height(availability))
		availability.position.y = 402 - restriction_height
		availability.size.y = restriction_height
		end_y = int(availability.position.y) - 4
	var outcome_y := header_y + 18
	# Act II can supply typed numeric effects independently of narrative copy.
	# Keep the complete original text in the reader, print only real live values.
	var rows: Array = button.get_meta("event_effect_rows", [])
	for index in rows.size():
		var effect: Dictionary = rows[index]
		var value: String = effect.text
		var effect_label := _label(copy, "Effect%d" % index, value, Rect2(20, outcome_y, text_width, 22), 15, effect.ink, true)
		effect_label.add_theme_font_override("font", SKIN.serif(true))
		_fit(effect_label, 13)
		outcome_y += maxi(20, _text_height(effect_label))
	var body_detail := String(button.get_meta("event_body", detail))
	# Use the full safe paper width for prose rather than shortening the art.
	# Keep the cost, rules, restriction and action at their authored insets.
	var body_margin := 12 if printed_pilot else 20
	var body := _label(copy, "Outcome", body_detail, Rect2(body_margin, outcome_y, width - body_margin * 2, maxi(20, end_y - outcome_y)), 15 if width == 260 else 16, UNIFIED.COPY, true)
	body.add_theme_font_override("font", UNIFIED.serif())
	body.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	_fit(body, 13)
	_action_plate(button, copy, width)


# Typed reward and HP preview from the Lost Purse adapter. No duplicate gold
# copy in the consequence section and no guessed rewards in other events.
func _build_tarot_reward_copy(button: Button, copy: Control, width: int, cost: String, detail: String, restriction: String) -> void:
	var reward := String(button.get_meta("event_reward", ""))
	var has_reward := not reward.is_empty()
	var projection := String(button.get_meta("event_hp_projection", ""))
	var paid_in_hp := bool(button.get_meta("event_hp_loss", false))
	var text_x := 61 if has_reward else 20
	_caption(copy, "RewardHeader", "НАГРАДА" if has_reward else "ИСХОД", Rect2(text_x, 229, width - text_x - 18, 18), UNIFIED.GOLD if has_reward else MUTED)
	var reward_value := _label(copy, "Reward", reward if has_reward else "Нет награды", Rect2(text_x, 247, width - text_x - 18, 23), 17, UNIFIED.GOLD if has_reward else UNIFIED.COPY, false)
	reward_value.add_theme_font_override("font", SKIN.serif(true))
	if has_reward:
		PHYSICAL.seal(copy, Rect2(23, 236, 31, 31), String(button.get_meta("event_reward_kind", "")))
	PHYSICAL.rule(copy, Rect2(21, 226, width - 42, 1))
	PHYSICAL.rule(copy, Rect2(21, 272, width - 42, 1))
	var cost_x := 61 if paid_in_hp else 20
	var cost_color := _cost_ink(button, cost)
	_caption(copy, "CostHeader", "ЦЕНА", Rect2(cost_x, 275, width - cost_x - 18, 17), UNIFIED.NEGATIVE if paid_in_hp else MUTED)
	var cost_label := _label(copy, "Cost", cost, Rect2(cost_x, 292, width - cost_x - 19, 37), 15, cost_color, true)
	cost_label.add_theme_font_override("font", SKIN.serif())
	cost_label.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	_fit(cost_label, 13)
	if paid_in_hp:
		PHYSICAL.seal(copy, Rect2(23, 282, 31, 31), "blood")
	var body_text := projection if has_reward else detail
	PHYSICAL.rule(copy, Rect2(21, 332, width - 42, 1))
	var body := _label(copy, "Outcome", body_text, Rect2(20, 336, width - 40, 65 if restriction.is_empty() else 40), 15, UNIFIED.COPY, true)
	body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	body.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	body.add_theme_font_override("font", SKIN.serif())
	_fit(body, 13)
	var availability := _label(copy, "Availability", restriction, Rect2(20, 377, width - 40, 24), 15 if printed_pilot else 13, UNIFIED.NEGATIVE, true)
	availability.add_theme_font_override("font", SKIN.serif())
	_fit(availability, 12)
	_action_plate(button, copy, width)


func _action_plate(button: Button, copy: Control, width: int) -> void:
	var plate := UNIFIED.action(copy, Rect2(22, 407, width - 44, 36), "НЕДОСТУПНО" if button.disabled else "ВЫБРАТЬ", 16)
	plate.texture = UNIFIED.button_texture("disabled" if button.disabled else "idle")
	if button.disabled:
		plate.get_node("Caption").add_theme_color_override("font_color", UNIFIED.DISABLED)


func _shade_card(button: Button, brightness: float, raised: bool = false) -> void:
	PHYSICAL.shade(button.get_node("DecisionFrame"), brightness, raised)


# Only borrow illustration space when the preferred printed body actually
# needs it. One common amount keeps every choice in a row aligned.
func _required_copy_expansion(button: Button, width: int) -> int:
	var body := button.get_node("Copy/Outcome") as Label
	if body.text.is_empty():
		return 0
	var current := body.get_theme_font_size("font_size")
	var preferred := 15 if width == 260 else 16
	body.add_theme_font_size_override("font_size", preferred)
	var missing := maxi(0, _text_height(body) - ceili(body.size.y))
	body.add_theme_font_size_override("font_size", current)
	return mini(SKIN.COPY_EXPANSION, ceili(float(missing) / 8.0) * 8)


func _enlarge_copy(button: Button, width: int, expansion: int) -> void:
	var art := button.get_node("ChoiceArt") as TextureRect
	art.size.y -= expansion
	var aperture := button.get_node_or_null("DecisionPrintedAperture") as TextureRect
	if aperture != null:
		aperture.size = art.size
	var copy := button.get_node("Copy") as Control
	# Preserve spacing of every header, rule, seal and value; keep the
	# restriction and printed action fixed along the lower edge.
	for child in copy.get_children():
		if child is Control and child.name not in ["Availability", "UnifiedAction"]:
			child.position.y -= expansion
	var body := copy.get_node("Outcome") as Label
	body.size.y += expansion
	button.set_meta("decision_copy_expansion", expansion)
	body.add_theme_font_size_override("font_size", 15 if width == 260 else 16)
	_fit(body, 12)


func _bind(button: Button) -> void:
	_actions.append(button)
	button.mouse_entered.connect(_enter.bind(button))
	button.mouse_exited.connect(_exit.bind(button))
	button.focus_entered.connect(_focus_changed.bind(button))
	button.focus_exited.connect(_focus_changed.bind(button))
	if button in _cards:
		button.button_down.connect(_lift.bind(button, true))
		button.button_up.connect(_lift.bind(button, false))
		button.gui_input.connect(_tarot_pointer.bind(button))


func _enter(button: Button) -> void:
	if _finished or is_instance_valid(_active_reader):
		return
	_hovered = button
	# Enter and F must target the same decision as the visible prompt.
	if not button.disabled and button.is_visible_in_tree():
		button.grab_focus()
	_update_hint()
	_lift(button, button.is_pressed())


func _exit(button: Button) -> void:
	if _hovered == button:
		_hovered = null
	_update_hint()
	_lift(button, false)


func _lift(button: Button, held: bool) -> void:
	if _finished or button.disabled or button not in _cards:
		return
	_refresh_frame(button, held)
	button.set_meta("tarot_held", held)
	var raised := (_hovered == button or button.has_focus()) and not held
	PHYSICAL.animate(button, raised, held, _tarot_tilt(button) if _hovered == button and raised else Vector2.ZERO)


func _tarot_tilt(button: Button) -> Vector2:
	return UNIFIED.pointer_tilt(button)


func _tarot_pointer(event: InputEvent, button: Button) -> void:
	if _finished:
		return
	if event is InputEventKey and is_instance_valid(_hovered) and _hovered.disabled:
		if event.is_action("ui_accept") or event.keycode == KEY_F:
			button.accept_event()
			return
	if event is InputEventMouseMotion and _hovered != button and not event.relative.is_zero_approx():
		_enter(button)
	var inspect: bool = (event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT and event.pressed) or (event is InputEventKey and event.keycode == KEY_F and event.pressed and not event.echo)
	if inspect:
		button.accept_event()
		_open_choice_reader(button)
		return
	if button.disabled or _hovered != button or bool(button.get_meta("tarot_held", false)):
		return
	if event is InputEventMouseMotion:
		PHYSICAL.animate(button, true, false, _tarot_tilt(button))


func _focus_changed(button: Button) -> void:
	if button.has_focus() and is_instance_valid(_hovered) and _hovered != button:
		var previous := _hovered
		_hovered = null
		_lift(previous, false)
	_update_hint()
	_lift(button, bool(button.get_meta("tarot_held", false)))


func _refresh_frame(button: Button, held: bool = false) -> void:
	if _finished or button.disabled or button not in _cards:
		return
	var highlighted := _hovered == button or button.has_focus()
	_shade_card(button, 0.94 if held else (1.13 if highlighted else 1.0), _hovered == button and not held)
	var plate := button.get_node("Copy/UnifiedAction") as TextureRect
	plate.texture = UNIFIED.button_texture("pressed" if held else ("hover" if highlighted else "idle"))
	if printed_pilot:
		SKIN.action_ink(plate, false, held or highlighted)


func _update_hint() -> void:
	if _finished or not is_inside_tree():
		return
	var viewport := _footer.get_viewport()
	if viewport == null:
		return
	var focus := _hovered
	if focus == null:
		focus = viewport.gui_get_focus_owner() as Button
	_hint.text = "← →  между решениями   •   Enter  выбрать   •   ПКМ / F  подробности"
	if focus not in _actions:
		return
	if focus.disabled:
		_hint.text = String(focus.get_meta("event_restriction", ""))
	else:
		_hint.text = "%s  ·  Enter — выбрать  ·  ПКМ / F — подробности" % focus.get_meta("event_action")


func _wire_focus() -> void:
	var enabled: Array[Button] = []
	for action in _actions:
		action.focus_mode = Control.FOCUS_NONE if action.disabled else Control.FOCUS_ALL
		if not action.disabled:
			enabled.append(action)
	if _reader_button.visible:
		enabled.append(_reader_button)
	for index in enabled.size():
		var current := enabled[index]
		var previous := current.get_path_to(enabled[posmod(index - 1, enabled.size())])
		var next := current.get_path_to(enabled[(index + 1) % enabled.size()])
		current.focus_neighbor_left = previous
		current.focus_neighbor_right = next
		current.focus_previous = previous
		current.focus_next = next
	if not enabled.is_empty():
		_focus_first.call_deferred(enabled.front())


func _focus_first(button: Button) -> void:
	if not _finished and is_instance_valid(button) and button.is_visible_in_tree() and not button.disabled and button.get_viewport().gui_get_focus_owner() not in _actions:
		button.grab_focus()


func _open_choice_reader(button: Button) -> void:
	if is_instance_valid(_active_reader) or _finished:
		return
	var action := String(button.get_meta("event_action", ""))
	if not button.disabled:
		button.grab_focus()
	PHYSICAL.reset_motion(button)
	_active_reader = READER.instantiate() as Control
	_footer.get_parent().add_child(_active_reader)
	# Apply before present() measures the category. Other inspections keep their own theme.
	_active_reader.lore_title.add_theme_font_override("font", SKIN.EVENT_TITLE)
	_active_reader.lore_title.add_theme_font_size_override("font_size", 26)
	_active_reader.lore_kind.add_theme_font_override("font", SKIN.EVENT_VOICE)
	_active_reader.lore_body.add_theme_font_override("normal_font", SKIN.EVENT_STORY)
	_active_reader.present(action, "РЕШЕНИЕ · " + String(button.get_meta("event_kind", "ВЫБОР")),
		button.accessibility_description.trim_prefix(action + "\n"), (button.get_node("ChoiceArt") as TextureRect).texture)
	if ledger_pilot or button.get_meta("event_kind", "") == "РИСК":
		_fit_decision_reader(_active_reader.lore_body)
	_active_reader.closed.connect(func() -> void: _active_reader = null)


## Keep the full price and the reward together. Preserve the scroll controls
## for longer descriptions and never shrink past the readable size.
static func _fit_decision_reader(body: RichTextLabel) -> void:
	if body.get_content_height() <= body.size.y:
		return
	body.add_theme_constant_override("line_separation", 1)
	var point := body.get_theme_font_size("normal_font_size")
	while point > 19 and body.get_content_height() > body.size.y:
		point -= 1
		body.add_theme_font_size_override("normal_font_size", point)


func _open_reader(title: String) -> void:
	var popup := PopupPanel.new()
	popup.add_theme_stylebox_override("panel", SKIN.plate_style())
	var column := VBoxContainer.new()
	popup.add_child(column)
	column.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	column.offset_left = 18
	column.offset_top = 12
	column.offset_right = -18
	column.offset_bottom = -12
	var heading := Label.new()
	heading.text = title
	heading.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	heading.add_theme_font_override("font", SKIN.EVENT_TITLE)
	heading.add_theme_font_size_override("font_size", 24)
	UI.apply_screen_copy(heading, SELECTED_INK)
	column.add_child(heading)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	column.add_child(scroll)
	var pages := VBoxContainer.new()
	pages.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pages.add_theme_constant_override("separation", 12)
	scroll.add_child(pages)
	for index in _reader_parts.size():
		var body := Label.new()
		body.text = _reader_parts[index]
		body.visible = not body.text.is_empty()
		body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		body.add_theme_font_override("font", SKIN.EVENT_VOICE if index == 0 else SKIN.EVENT_STORY)
		body.add_theme_font_size_override("font_size", 20)
		UI.apply_screen_copy(body, SELECTED_INK)
		pages.add_child(body)
	var close := Button.new()
	close.text = "Закрыть"
	column.add_child(close)
	UI.apply_action_button(close, UI.BRONZE, false)
	close.add_theme_font_override("font", SKIN.EVENT_TITLE)
	close.pressed.connect(popup.hide)
	popup.popup_hide.connect(popup.queue_free)
	add_child(popup)
	popup.popup_centered(Vector2i(690, 276))
	close.grab_focus()


func _plate(parent: Control, node_name: String, bounds: Rect2, compact: bool = false) -> Panel:
	var panel := Panel.new()
	panel.name = node_name
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.z_index = 2
	if ledger_pilot:
		var plate := StyleBoxFlat.new()
		plate.bg_color = Color("11100feb")
		plate.border_color = Color("624937")
		plate.set_border_width_all(1)
		panel.add_theme_stylebox_override("panel", plate)
	else:
		panel.add_theme_stylebox_override("panel", SKIN.plate_style(compact))
	parent.add_child(panel)
	_place(panel, bounds)
	return panel


static func _label(parent: Control, node_name: String, value: String, bounds: Rect2,
		point: int, color: Color, wrap: bool) -> Label:
	var label := Label.new()
	label.name = node_name
	label.text = value
	parent.add_child(label)
	_style_label(label, bounds, point, color, wrap)
	label.z_index = 0
	return label


static func _style_label(label: Label, bounds: Rect2, point: int, color: Color, wrap: bool) -> void:
	label.show()
	label.modulate = Color.WHITE
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.z_index = 3
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART if wrap else TextServer.AUTOWRAP_OFF
	label.clip_text = true
	label.add_theme_font_size_override("font_size", point)
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_shadow_color", Color.TRANSPARENT)
	label.add_theme_constant_override("line_spacing", 1)
	_place(label, bounds)


static func _fit(label: Label, minimum: int) -> void:
	var point := label.get_theme_font_size("font_size")
	while point > minimum and _text_height(label) > label.size.y:
		point -= 1
		label.add_theme_font_size_override("font_size", point)


static func _text_height(label: Label) -> int:
	return label.get_line_count() * (label.get_line_height() + 1)


static func _small_button(parent: Control, copy: String, bounds: Rect2) -> Button:
	var button := Button.new()
	button.text = copy
	button.z_index = 3
	parent.add_child(button)
	UI.apply_action_button(button, UI.BRONZE, false)
	button.add_theme_font_size_override("font_size", 13)
	_place(button, bounds)
	return button


static func _place(control: Control, bounds: Rect2) -> void:
	control.set_anchors_preset(Control.PRESET_TOP_LEFT)
	control.position = bounds.position
	control.size = bounds.size
