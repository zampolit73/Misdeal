extends Control
## Native F6 review only; no actual campaign routing or persistent writes.
signal linked_event_finished

var linked_route := false
const EVENT := preload("res://scripts/event/act2_gart_bread.gd")
const CARD: RunCardData = preload("res://resources/cards/act2_bread_with_crown.tres")
const PLATE := preload("res://assets/pixel/intro/act2_gateway/gart_mill.webp")
const VIEW := preload("res://scripts/ui/event_choice_presentation.gd")
const SKIN := preload("res://scripts/ui/event_choice_skin.gd")
const UI := preload("res://scripts/ui/misdeal_ui_kit.gd")
const SAVE := preload("res://scripts/core/run_save_service.gd")
const MEMORY := preload("res://scripts/memory/memory_profile.gd")
const ARCHIVE := preload("res://scripts/core/wizard_archive.gd")
const ROLE_NAMES := {"knight":"Рыцарь","ranger":"Следопыт","mage":"Маг"}
const BONE := Color("e8d8c0")
const GOLD := Color("d8b47b")
const MUTED := Color("c5b3a4")

var state: Node
var page: Control
var stage := ""
var view: Node
var choice_buttons: Dictionary = {}
var result: Dictionary = {}
var gold_label: Label
var hp_label: Label
var result_label: Label
var continue_button: Button

func _ready() -> void:
	state = get_node_or_null("/root/RunState")
	if not safe_to_preview():
		_new_page("blocked")
		_label(page, "Откройте сцену отдельно через F6. Сохранения не изменены.", Rect2(180, 300, 920, 100), 24)
		return
	if linked_route:
		# A linked route enters with the real post-battle party. No re-seeding.
		if not state.last_battle_won or state.has_active_card() or state.party_roles.is_empty() or state.has_event_outcome(EVENT.ID):
			_new_page("blocked")
			_label(page, "Сначала завершите бой отрезка.", Rect2(180, 300, 920, 100), 24)
			return
		_show_intro()
	else:
		reset_review(2, 35, 26.0)

func safe_to_preview() -> bool:
	return state != null and not state.CARD_PATHS.has(CARD.card_id) and SAVE.instance().path.is_empty() and MEMORY.instance().path.is_empty() and ARCHIVE.instance().path.is_empty()

func reset_review(party_size: int = 2, initial_gold: int = 35, missing_hp: float = 26.0) -> bool:
	if linked_route or not safe_to_preview() or party_size < 1 or party_size > 3 or initial_gold < 0 or missing_hp < 0.0:
		return false
	state.reset_run()
	if not state.choose_protagonist("knight"):
		return false
	for i in range(1, party_size):
		if not state.recruit_companion(state.HERO_ROLES[i], "Тестовый состав: Золотая жатва."):
			return false
	state.gold = initial_gold
	for role in state.party_roles:
		state.change_hero_hp(role, -missing_hp)
	result = {}
	_show_intro()
	return true

func _new_page(value: String) -> void:
	if is_instance_valid(page):
		remove_child(page)
		page.queue_free()
	stage = value
	choice_buttons.clear()
	page = Control.new()
	add_child(page)
	page.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var background := TextureRect.new()
	background.texture = PLATE
	background.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	background.stretch_mode = TextureRect.STRETCH_SCALE
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	page.add_child(background)
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func _show_intro() -> void:
	_new_page("intro")
	_banner("АКТ II  /  ЗОЛОТАЯ ЖАТВА  ·  2 ИЗ 2" if linked_route else "АКТ II  /  ЗОЛОТАЯ ЖАТВА  ·  ПРОБНОЕ СОБЫТИЕ")
	_dialogue("ГАРТ У МЕЛЬНИЦЫ",
		"«Когда сборщики забрали посевное зерно, я вернул деревне мешки. Но хлеб всё ещё приходится делить».",
		"Женщина, получившая хлеб, прижимает его к груди. Гарт спрашивает, нужна ли доля вашему отряду.",
		"ОТВЕТИТЬ", show_choices)

func show_choices() -> void:
	if stage != "intro" or not safe_to_preview() or state.has_event_outcome(EVENT.ID):
		return
	_new_page("choices")
	var scrim := ColorRect.new()
	scrim.color = Color(0.025, 0.014, 0.012, 0.66)
	scrim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	page.add_child(scrim)
	scrim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var row := HBoxContainer.new()
	page.add_child(row)
	var title := _label(page, CARD.title, Rect2(), 30)
	var quote := _label(page, "Волшебник: " + CARD.wizard_line, Rect2(), 15)
	var desc := _label(page, "Гарт предлагает вам хлеб из возвращённого зерна. Семья ждёт у мельницы.", Rect2(), 15)
	gold_label = _label(page, "", Rect2(), 16)
	hp_label = _label(page, "", Rect2(), 16)
	_refresh_stats()
	result_label = _label(page, "", Rect2(), 15)
	continue_button = Button.new()
	continue_button.text = "ДАЛЬШЕ"
	page.add_child(continue_button)
	continue_button.hide()
	continue_button.pressed.connect(show_consequence)

	var healing: Dictionary = EVENT.healing_preview(state)
	var total := 0.0
	for role in healing:
		total += healing[role]
	var ration_copy := "До +%d HP каждому герою. В этом отряде суммарно +%s HP." % [int(EVENT.RATION_HP), _number(total)]
	var take := _choice(row, EVENT.TAKE, "ВЗЯТЬ ХЛЕБ ОТРЯДУ", "Без платы", ration_copy, "ПАЁК", Rect2(437,250,370,220))
	var family := _choice(row, EVENT.FAMILY, "ОПЛАТИТЬ ХЛЕБ СЕМЬЕ", "−%d золота" % EVENT.FAMILY_GOLD,
		"Хозяйка запомнит помощь и назовёт, у кого спросить о происхождении зерна.", "МОНЕТА", Rect2(685,157,475,280))
	var buttons: Array[Button] = [take, family]
	view = VIEW.new()
	page.add_child(view)
	# Track selection before the actual callbacks, exactly like the production event adapter.
	view.track(buttons)
	take.pressed.connect(resolve_choice.bind(EVENT.TAKE))
	family.pressed.connect(resolve_choice.bind(EVENT.FAMILY))
	var stats: Array[Label] = [gold_label,hp_label]
	view.build(page,row,title,quote,desc,result_label,stats,buttons)

func _choice(row: HBoxContainer, id: String, action: String, cost: String, outcome: String, kind: String, crop: Rect2) -> Button:
	var button := Button.new()
	button.name = "TakeRation" if id == EVENT.TAKE else "PayFamily"
	button.text = action + "\n\n" + outcome
	button.set_meta("event_action", action)
	button.set_meta("event_cost", cost)
	button.set_meta("event_outcome", outcome)
	button.set_meta("event_kind", kind)
	button.disabled = not EVENT.available(state, id)
	if button.disabled:
		button.set_meta("event_restriction", "Недостаточно золота.")
	var art := TextureRect.new()
	art.name = "ChoiceArt"
	var original_crop := AtlasTexture.new()
	original_crop.atlas = PLATE
	original_crop.region = crop
	art.texture = original_crop
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button.add_child(art)
	row.add_child(button)
	choice_buttons[id] = button
	return button

func resolve_choice(choice: String) -> bool:
	if stage != "choices" or not safe_to_preview():
		return false
	var resolved: Dictionary = EVENT.resolve(state, choice)
	if resolved.is_empty():
		return false
	result = resolved
	stage = "result"
	_refresh_stats()
	var copy := ""
	if choice == EVENT.TAKE:
		var lines: PackedStringArray = []
		for role in result.healed:
			lines.append("%s +%s HP" % [ROLE_NAMES.get(role,role), _number(result.healed[role])])
		copy = "Гарт отдаёт паёк. " + " · ".join(lines)
	else:
		copy = "−%d золота. Хлеб остался семье; появилась зацепка о зерне." % EVENT.FAMILY_GOLD
	result_label.text = copy
	for button in choice_buttons.values():
		button.disabled = true
	view.show_result(continue_button)
	return true

func show_consequence() -> void:
	if stage != "result" or not safe_to_preview():
		return
	var context: Dictionary = EVENT.story_context(state)
	_new_page("consequence")
	_banner("ЗОЛОТАЯ ЖАТВА  /  ПОСЛЕДСТВИЕ ВЫБОРА")
	if context.family_helped:
		_dialogue("ХЛЕБ ОСТАЛСЯ СЕМЬЕ",
			"«У амбара Трёх Дворов хранят старые записи. Спросите хозяйку мельницы, откуда пришли мешки. Она вас вспомнит».",
			"Зацепка сохранена: свидетель происхождения зерна. Её можно будет использовать в истории «Хлебная ведомость».",
			"К ИТОГУ" if linked_route else "ПОВТОРИТЬ ТЕСТ", _finish_consequence)
	else:
		_dialogue("ПАЁК В ДОРОГУ",
			"«Держите. Впереди путь длиннее, чем кажется». Гарт возвращается к раздаче.",
			"Отряд восстановил здоровье. Свидетель происхождения зерна не найден; дальнейшая история остаётся открытой.",
			"К ИТОГУ" if linked_route else "ПОВТОРИТЬ ТЕСТ", _finish_consequence)

func _finish_consequence() -> void:
	if stage != "consequence" or not safe_to_preview():
		return
	if linked_route:
		stage = "completed"
		linked_event_finished.emit()
	else:
		reset_review()

func _refresh_stats() -> void:
	gold_label.text = "ЗОЛОТО  %d" % state.gold
	var values: PackedStringArray = []
	for role in state.party_roles:
		values.append("%s %s/%s HP" % [ROLE_NAMES.get(role,role),_number(state.get_hero_current_hp(role)),_number(state.get_hero_max_hp(role))])
	hp_label.text = "   ·   ".join(values)
	gold_label.tooltip_text = gold_label.text
	hp_label.tooltip_text = hp_label.text

func _number(value: float) -> String:
	return str(int(round(value))) if is_equal_approx(value,round(value)) else "%.1f" % value

func _banner(copy: String) -> void:
	var panel := _panel(page, Rect2(28, 24, 540, 44))
	_label(panel, copy, Rect2(14, 5, 512, 34), 16, GOLD)

func _dialogue(title: String, line: String, detail: String, button_text: String, action: Callable) -> void:
	var panel := _panel(page, Rect2(56, 487, 1168, 206))
	var heading := _label(panel, title, Rect2(26, 14, 1108, 36), 28, GOLD)
	heading.add_theme_font_override("font", SKIN.serif(true))
	_label(panel, line, Rect2(26, 55, 1108, 62), 21)
	_label(panel, detail, Rect2(26, 121, 790, 69), 17, MUTED)
	var next := Button.new()
	next.text = button_text
	panel.add_child(next)
	next.position = Vector2(850, 137)
	next.size = Vector2(282, 53)
	UI.apply_action_button(next, UI.GOLD, true)
	next.pressed.connect(action)
	next.grab_focus()

func _panel(parent: Control, bounds: Rect2) -> Panel:
	var panel := Panel.new()
	panel.add_theme_stylebox_override("panel", SKIN.plate_style())
	parent.add_child(panel)
	panel.position = bounds.position
	panel.size = bounds.size
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return panel

func _label(parent: Control, copy: String, bounds: Rect2, point: int, ink: Color = BONE) -> Label:
	var label := Label.new()
	label.text = copy
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_override("font", SKIN.serif())
	label.add_theme_font_size_override("font_size", point)
	label.add_theme_color_override("font_color", ink)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(label)
	label.position = bounds.position
	label.size = bounds.size
	return label
