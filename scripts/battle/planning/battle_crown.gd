extends Control
## One header for both acts. The encounter and the existing planning controls
## remain authoritative for objectives, quick actions, tooltips and speed.
const SKIN := preload("res://scripts/battle/planning/battle_plan_skin.gd")
const TYPE := preload("res://scripts/ui/misdeal_typography.gd")
# The generated road encounters store a mission briefing in wizard_line.
# Keep table copy, saves and combat barks untouched. Two Uniforms already
# uses its authored line at the instant combat begins.
const PREPARATION_LINES := {
	"act2_two_uniforms": "Два мундира. А карман, похоже, один.",
	"act2_sack_under_canvas": "Ты смотри на мешок. Я присмотрю за канавой.",
	"act2_broken_signpost": "Стрелку сломали. А ты всё равно пришёл куда надо.",
	"act2_night_collectors": "Забавно. Днём у них совесть просыпается?",
	"act2_mill_channel": "Слышишь жернова? Я тоже люблю свою работу.",
	"act2_flour_on_boots": "Сапоги они вытерли. Один о другой.",
	"act2_water_gate": "Вода смоет кровь. С долгами сложнее.",
	"act2_watchtower_whistle": "Я бы дослушал. У него чудесный свист.",
	"act2_snare_on_trail": "Какой аккуратный узел. Примеришь?",
	"act2_pine_marks": "Зарубки свежие. Тебя ждали.",
	"act2_white_dust": "Вдохни поглубже. Пока можешь.",
	"act2_three_stone_knocks": "На третий стук я бы уже обернулся.",
	"act2_convoy_in_ditch": "Колёса ещё крутятся. Мы вовремя.",
	"act2_sealed_granary": "Печать цела. Какая забота о хлебе.",
	"act2_burning_hay": "Сено нынче дорого. А как красиво горит.",
	"act2_guard_change": "Одни уже устали. Другие ещё не успели.",
	"act2_signal_horn": "В такую даль и без приглашения? Сейчас исправят.",
	"act2_false_pass": "Бумага всё стерпит. А ты?",
	"act2_two_captains_yard": "Два капитана. Кто из них первым крикнет «За мной»?",
	"act2_gart_xiii": "Гарт зовёт эту дорогу своей. А кто раздавал карты?",
}
const START_ART := preload("res://assets/pixel/ui/battle_ds3_d303/fight_button_game.webp")
const INK := Color("130e0c")
const WHITE := Color("f7e4c6")
const GOLD := Color("d8ad72")
const OLD := ["TopHudPanel", "RunHudPanel", "Title", "Status", "DealLabel", "RunConditionLabel",
	"PartyLabel", "EnemyLabel", "SideObjectivePanel", "WizardCommentaryPanel", "WizardCommentary"]

var battle: Control
var ui: CanvasLayer
var _original := {}
var _live := false
var _title: Label
var _deal: Label
var _opening: Label
var _message: Label
var _tag: Label
var _prize: Label
var _body: Label
var _status: Label
var _modifiers: Label
var _field := false

func bind(scene: Control, view: CanvasLayer) -> void:
	battle = scene
	ui = view
	name = "BattleCrown"
	size = Vector2(1280, 130)
	mouse_filter = MOUSE_FILTER_IGNORE
	_title = _label("Encounter", Rect2(345, 14, 590, 43), 32, SKIN.PALE, true)
	_deal = _label("Progress", Rect2(415, 0, 450, 17), 14, GOLD)
	_opening = _label("PreparationVoice", Rect2(345, 44, 590, 26), TYPE.WIZARD_SIZE, TYPE.WIZARD_INK, false, true)
	TYPE.style_voice(_opening)
	_opening.hide()
	_message = _label("Comment", Rect2(358, 60, 564, 51), 17, WHITE, false, true)
	_message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_tag = _label("SealTitle", Rect2(84, 17, 250, 23), 17, GOLD, true)
	_prize = _label("Payout", Rect2(226, 17, 113, 23), 16, GOLD, true)
	_prize.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_body = _label("SealText", Rect2(84, 38, 255, 39), 16, WHITE)
	_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_body.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	_status = _label("FieldStatus", Rect2(23, 78, 314, 47), 14, Color("ead3b1"), false, true)
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_status.mouse_filter = MOUSE_FILTER_PASS
	_modifiers = _label("Modifiers", Rect2(948, 72, 308, 47), 14, WHITE)
	_modifiers.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_modifiers.mouse_filter = MOUSE_FILTER_PASS
	for item in [_tag, _body, _status]:
		item.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	for path in OLD:
		var item: Control = battle.get_node(path)
		_original[path] = [item.visible, item.mouse_filter]
	# The original speed selector remains the only input surface for tempo.
	var tempo: PanelContainer = battle.tempo.selector.get_node("Tempo")
	tempo.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	tempo.offset_left = -331
	tempo.offset_right = -17
	tempo.offset_top = 11
	tempo.offset_bottom = 69
	battle.tempo.selector.layer = ui.layer + 1

func _label(key: String, bounds: Rect2, point: int, color: Color, bold := false, italic := false) -> Label:
	var item := Label.new()
	item.name = key
	item.position = bounds.position
	item.size = bounds.size
	item.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	item.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	item.add_theme_font_override("font", SKIN.serif(bold, italic))
	item.add_theme_font_size_override("font_size", point)
	item.add_theme_color_override("font_color", color)
	item.add_theme_color_override("font_outline_color", Color("070507de"))
	item.add_theme_constant_override("outline_size", 3)
	item.mouse_filter = MOUSE_FILTER_IGNORE
	item.clip_text = true
	add_child(item)
	return item

func layout_field() -> void:
	for index in ui.quick_buttons.size():
		var item: Button = ui.quick_buttons.values()[index]
		item.position = Vector2(343 + 107 * index, 92)
		item.size = Vector2(103, 35)
		item.add_theme_font_size_override("font_size", 16)
	ui.open_plan_button.position = Vector2(773, 92)
	ui.open_plan_button.size = Vector2(157, 35)
	ui.open_plan_button.add_theme_font_size_override("font_size", 16)
	ui.restore_button.position = Vector2(936, 92)
	ui.restore_button.size = Vector2(138, 35)
	ui.field_hint.position = Vector2(343, 61)
	ui.field_hint.size = Vector2(588, 28)
	ui.field_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ui.field_hint.add_theme_font_override("font", SKIN.serif(false, true))
	ui.field_hint.add_theme_font_size_override("font_size", 16)

func place_launch(field: bool) -> void:
	_field = field
	var start: Button = ui.start_button
	start.text = "НАЧАТЬ ВОЛНУ II" if battle.wave_intermission else "НАЧАТЬ БОЙ"
	if not field:
		start.position = ui.preparation.position + Vector2(1007, 0)
		start.size = Vector2(202, 33)
		SKIN.action(start, ui.panel_font, true)
		start.add_theme_font_size_override("font_size", 18)
		return
	start.position = Vector2(1012, 8)
	start.size = Vector2(250, 67)
	start.add_theme_font_override("font", SKIN.serif(true))
	start.add_theme_font_size_override("font_size", 20)
	start.mouse_default_cursor_shape = CURSOR_POINTING_HAND
	for state in ["normal", "hover", "pressed", "disabled"]:
		var shade := Color.WHITE
		match state:
			"hover": shade = Color(1.3, 1.18, 1.06)
			"pressed": shade = Color(0.74, 0.68, 0.63)
			"disabled": shade = Color(0.53, 0.5, 0.5)
		var plate := SKIN.textured(START_ART, 16, shade)
		start.add_theme_stylebox_override(state, plate)

func display(active: bool, live: bool) -> void:
	_live = live
	for path in OLD:
		var item: Control = battle.get_node(path)
		if active:
			item.hide()
			item.mouse_filter = MOUSE_FILTER_IGNORE
		else:
			item.visible = _original[path][0]
			item.mouse_filter = _original[path][1]
			if path == "RunConditionLabel" and battle.combat_started:
				item.hide()
			if path.begins_with("WizardCommentary"):
				item.visible = battle.wave_intermission and not battle.wizard_commentary_label.text.is_empty()
	_message.visible = live
	queue_redraw()

func finish() -> void:
	# The result scene owns its own backdrop and actions.
	hide()

func _fit(label: Label, value: String, point: int, lines := 1) -> void:
	if label.text == value and label.get_meta("point", 0) == point and label.get_meta("bounds", Vector2.ZERO) == label.size:
		return
	label.text = value
	label.set_meta("point", point)
	label.set_meta("bounds", label.size)
	label.tooltip_text = value
	var font := label.get_theme_font("font")
	while point > 12:
		var extent := font.get_multiline_string_size(value, HORIZONTAL_ALIGNMENT_LEFT, label.size.x, point)
		if lines == 1:
			if font.get_string_size(value, HORIZONTAL_ALIGNMENT_LEFT, -1, point).x < label.size.x - 2:
				break
		elif extent.y <= label.size.y and extent.y <= lines * ceilf(font.get_height(point)):
			break
		point -= 1
	label.add_theme_font_size_override("font_size", point)

func _preparation_line() -> String:
	if _live or not _field:
		return ""
	var data: Resource = battle.encounter
	if battle.wave_intermission:
		return data.wave_intermission_wizard_line
	if data.encounter_id == "act2_two_uniforms" or data.wizard_line == data.card_text:
		return PREPARATION_LINES.get(data.encounter_id, "")
	return data.wizard_line

func _layout_voice() -> void:
	var line := _preparation_line()
	if _opening.text == line:
		return
	var spoken := not line.is_empty()
	_opening.visible = spoken
	_fit(_opening, line, TYPE.WIZARD_SIZE)
	# Change the face size first. A Label retains the old minimum height
	# if its rectangle is assigned before the font override.
	_title.add_theme_font_size_override("font_size", 26 if spoken or _live else 32)
	_title.size.y = 30 if spoken else 43
	_deal.add_theme_font_size_override("font_size", 12 if spoken else 14)
	_deal.size.y = 14 if spoken else 17
	ui.field_hint.position.y = 70 if spoken else 61
	ui.field_hint.size.y = 21 if spoken else 28
	ui.field_hint.add_theme_font_override("font", SKIN.serif(false, not spoken))
	if spoken:
		_opening.modulate.a = 0.0
		_opening.create_tween().tween_property(_opening, "modulate:a", 1.0, 0.30).set_trans(Tween.TRANS_SINE)
	queue_redraw()

func update_text() -> void:
	# Fresh wave, timed objective or commentary may have just been emitted
	# by the encounter. Use their existing text without changing their timers.
	for item in [battle.side_objective_panel, battle.wizard_commentary_panel, battle.wizard_commentary_label]:
		if item.visible:
			item.hide()
	_layout_voice()
	_fit(_title, battle.title_label.text, 26 if _live or _opening.visible else 32)
	_deal.text = battle.deal_label.text
	_message.visible = _live and battle.combat_live
	_message.modulate = battle.wizard_commentary_label.modulate
	_fit(_message, battle.wizard_commentary_label.text, 17, 2)
	var enemy: String = battle.enemy_label.text
	var extra := ""
	var challenge: bool = not battle.side_objective_id.is_empty()
	if challenge:
		var panel: Panel = battle.side_objective_panel
		var head: String = panel.get_node("D307WizardHeading").text
		extra = panel.get_node("D312WizardReward").text
		_fit(_tag, head.replace("УСЛОВИЕ ВОЛШЕБНИКА", "УСЛОВИЕ"), 16)
		_fit(_body, panel.get_node("D307WizardBody").text, 16, 2)
		_tag.add_theme_color_override("font_color", Color("ff9679") if battle.side_objective_failed else GOLD)
	else:
		_fit(_tag, "ПЕРЕДЫШКА" if battle.wave_intermission else enemy, 17)
		var count := 0
		for unit in battle.units:
			if unit.team == 1 and unit.alive:
				count += 1
		if battle.wave_intermission:
			_fit(_body, "Перестройте отряд", 16, 2)
		else:
			_fit(_body, "Врагов в строю  %d" % count, 16)
	_prize.text = extra
	var status: String = battle.status_label.text
	if status == "Ставка сделана. Назад пути нет.":
		status = enemy if challenge else ""
	_fit(_status, status, 15, 3)
	_status.tooltip_text = status + ("\n" + battle.placement_hint.text if not _live else "")
	_modifiers.visible = _field and not battle.combat_started and not battle.run_condition_label.text.is_empty()
	if _modifiers.visible:
		var source: Label = battle.run_condition_label
		_modifiers.position.y = 129 if ui.restore_button.visible else 76
		_fit(_modifiers, source.text, 14, 2)
		_modifiers.tooltip_text = source.tooltip_text
	if _field:
		ui.field_hint.size.x = 588

func _draw() -> void:
	# Hanging seal and fine rules stay outside the deployment area.
	var at := Vector2(50, 41)
	for x in [37, 63]:
		for y in range(0, 28, 6):
			draw_rect(Rect2(x - 1, y, 3, 7), Color("916535"), false)
	draw_colored_polygon(PackedVector2Array([Vector2(33, 42), Vector2(33, 82), Vector2(50, 73),
		Vector2(67, 82), Vector2(67, 42)]), Color("66241b"))
	draw_circle(at, 25, INK)
	draw_arc(at, 24, 0, TAU, 48, GOLD, 2.0, true)
	draw_circle(at, 19, Color("512119"))
	draw_arc(at, 19, 0, TAU, 48, Color("9e7047"), 1.0, true)
	if battle.side_objective_id == "bell_first":
		draw_polyline(PackedVector2Array([Vector2(40,48), Vector2(43,43), Vector2(44,36),
			Vector2(47,33), Vector2(53,33), Vector2(56,36), Vector2(57,43), Vector2(60,48), Vector2(40,48)]), WHITE, 1.8, true)
		draw_circle(at + Vector2(0, -10), 1.5, GOLD)
		draw_circle(at + Vector2(0, 9), 2.0, GOLD)
	else:
		SKIN.glyph(self, "time" if battle.side_objective_id == "fast_crush" else "defense", at, 1.25, WHITE)
	if _opening.visible:
		return
	SKIN.ribbon_rule(self, Vector2(468, 58), Vector2(812, 58))
	for dir in [-1, 1]:
		for i in 3:
			var x: float = 640 + dir * (15 + 9 * i)
			SKIN.diamond(self, Vector2(x, 58), GOLD, 4 - i)
	draw_circle(Vector2(640, 58), 6, INK)
	SKIN.diamond(self, Vector2(640, 58), SKIN.PALE, 5)
