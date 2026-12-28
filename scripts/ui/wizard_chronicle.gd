extends Control

const UI := preload("res://scripts/ui/wizard_reliquary.gd")
const CHARTER := preload("res://scripts/core/run_charter.gd")
const RELIC_ART := preload("res://scripts/ui/artifact_art_catalog.gd")
const PLATE := preload("res://assets/pixel/ui/wizard_chronicle_v2/chronicle_plate.webp")
const MAP := preload("res://assets/pixel/ui/chronicle_path/path.webp")
const PATH := preload("res://scripts/ui/chronicle_path.gd")
const CARDS := PATH.CARDS
const DEFEAT_INK := UI.VISUAL.DEFEAT
const PAGE_SIZE := 2
const RELIC_SLOTS := 3

var _records: Array[Dictionary] = []
var _rows: Array[Button] = []
var _relics: Array[Button] = []
var _relic_ids: Array[String] = []
var _relic_textures: Dictionary = {}
var _relic_page := 0
var _relic_prev: Button
var _relic_next: Button
var _tip: Panel
var _tip_title: Label
var _tip_body: Label
var _tip_owner: Button
var _path := PATH.new()
var _page := 0
var _previous: Button
var _next: Button
var _page_label: Label
var _details: Control
var _hero: Label
var _outcome: Label
var _date: Label
var _summary: Label
var _loot_label: Label
var _style: Label
var _oath: Label
var _wagers: Label
var _last_deal: Label
var _empty: Label
var _error: Panel
var _notice: Label


func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	position.y = 166
	size = MAP.get_size()
	UI.picture(self, MAP, Rect2(Vector2.ZERO, size))
	UI.put(self, _path, Rect2(Vector2.ZERO, size))
	_details = Control.new()
	_details.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(_details)
	var skip := UI.hotspot(_details, Rect2(64, 99, 1152, 284), "Показать итог сразу")
	skip.focus_mode = FOCUS_NONE
	skip.pressed.connect(_path.finish)
	_build_rows()
	_build_details()
	_build_relics()
	_empty = UI.caption(self, Rect2(419, 15, 442, 38), "Здесь появятся завершённые забеги.", 21, UI.COPY)
	_error = UI.VISUAL.plaque(self, Rect2(361, 106, 558, 47))
	_notice = UI.caption(_error, Rect2(10, 5, 538, 37), "", 17, UI.GOLD)
	move_child(_tip, -1)
	visibility_changed.connect(_hide_tip)


func set_history(history: Dictionary, error_message: String) -> void:
	_records.clear()
	for record: Dictionary in history.values():
		_records.append(_display_record(record))
	_records.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.date > b.date)
	_notice.text = error_message
	_error.visible = not error_message.is_empty()
	_show_page(0)


# Keep Act I history intact for achievements and older profiles.
func _display_record(record: Dictionary) -> Dictionary:
	var road = record.get("act2")
	if not road is Dictionary or not (road.get("cards") is int or road.get("cards") is float):
		return record
	if not road.get("finished") is bool or not road.get("won") is bool or not road.get("date") is String:
		return record
	if not road.get("last_deal") is bool or not road.get("relics") is Array or not road.get("ending") is String:
		return record
	if road.cards < 0 or road.cards > 12 or road.cards != int(road.cards):
		return record
	var summary := "Южная дорога · пройдено карт %d из 12" % int(road.cards)
	if road.won:
		summary = "Гарт побеждён. Решите судьбу зерна."
		if road.finished:
			match road.ending:
				"city": summary = "Зерно отправлено в город"
				"villages": summary = "Зерно возвращено деревням"
				"divide": summary = "Зерно разделено по ведомости"
				_: return record
	var view := record.duplicate()
	view.merge({"card": int(road.cards) + 1, "date": road.date, "won": road.won,
		"relics": road.relics, "last_deal": road.last_deal, "road_summary": summary}, true)
	return view


func first_record() -> Button:
	return _rows[0] if not _records.is_empty() else null


func _build_rows() -> void:
	var group := ButtonGroup.new()
	for i in PAGE_SIZE:
		var button := UI.hotspot(_details, Rect2(28, 398 + 50 * i, 338, 48), "")
		button.toggle_mode = true
		button.button_group = group
		UI.caption(button, Rect2(10, 0, 52, 48), "", 21, UI.GOLD).name = "Card"
		UI.caption(button, Rect2(62, 1, 118, 25), "", 17, UI.COPY).name = "Hero"
		UI.caption(button, Rect2(175, 1, 151, 25), "", 17, UI.GOLD).name = "Outcome"
		var date := UI.caption(button, Rect2(62, 23, 264, 22), "", 15, UI.COPY)
		date.name = "Date"
		date.clip_text = true
		button.pressed.connect(_select.bind(i))
		_rows.append(button)
	_previous = _page_button(Rect2(40, 499, 72, 39), "‹", "Предыдущая страница", -1)
	_page_label = UI.caption(_details, Rect2(112, 498, 164, 39), "", 19, UI.GOLD)
	_next = _page_button(Rect2(276, 499, 72, 39), "›", "Следующая страница", 1)


func _build_details() -> void:
	_hero = UI.caption(_details, Rect2(485, 14, 157, 36), "", 23, UI.COPY)
	_outcome = UI.caption(_details, Rect2(641, 14, 216, 36), "", 21, UI.GOLD)
	_date = UI.caption(_details, Rect2(490, 57, 359, 33), "", 18, UI.COPY)
	_date.clip_text = true
	_summary = UI.caption(_details, Rect2(490, 72, 359, 22), "", 16, UI.COPY)
	UI.caption(_details, Rect2(393, 399, 236, 30), "Отряд", 22, UI.GOLD)
	_style = UI.caption(_details, Rect2(380, 496, 262, 22), "", 16, UI.COPY)
	_oath = UI.caption(_details, Rect2(380, 517, 262, 22), "", 16, UI.COPY)
	UI.caption(_details, Rect2(936, 399, 310, 30), "Ставки Волшебника", 21, UI.GOLD)
	_wagers = UI.caption(_details, Rect2(933, 436, 316, 32), "", 20, UI.COPY)
	_last_deal = UI.caption(_details, Rect2(935, 472, 312, 58), "", 17, UI.COPY)
	_last_deal.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART


func _build_relics() -> void:
	_loot_label = UI.caption(_details, Rect2(661, 399, 244, 30), "", 21, UI.GOLD)
	_relic_prev = _relic_arrow(650, "‹", "Предыдущие реликвии", -1)
	for i in RELIC_SLOTS:
		var button := UI.hotspot(_details, Rect2(0, 440, 65, 82), "")
		UI.VISUAL.style_button(button)
		var icon := UI.picture(button, null, Rect2(6, 6, 53, 70))
		icon.name = "Icon"
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		button.mouse_entered.connect(_show_tip.bind(button))
		button.focus_entered.connect(_show_tip.bind(button))
		button.pressed.connect(_show_tip.bind(button))
		button.mouse_exited.connect(_hide_tip.bind(button))
		button.focus_exited.connect(_hide_tip.bind(button))
		_relics.append(button)
	_relic_next = _relic_arrow(886, "›", "Следующие реликвии", 1)
	_tip = UI.VISUAL.plaque(self, Rect2(360, 102, 560, 125))
	_tip_title = UI.caption(_tip, Rect2(20, 9, 520, 32), "", 22, UI.GOLD)
	_tip_body = UI.caption(_tip, Rect2(20, 40, 520, 76), "", 17, UI.COPY)
	_tip_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_tip.hide()


func _relic_arrow(x: int, glyph: String, title: String, direction: int) -> Button:
	var button := UI.hotspot(_details, Rect2(x, 446, 32, 70), title)
	button.text = glyph
	button.add_theme_font_size_override("font_size", 30)
	button.pressed.connect(_show_relics.bind(direction))
	return button


func _show_relics(direction: int) -> void:
	_hide_tip()
	var pages := ceili(float(_relic_ids.size()) / RELIC_SLOTS)
	_relic_page = posmod(_relic_page + direction, maxi(1, pages)) if direction != 0 else 0
	_relic_prev.visible = pages > 1
	_relic_next.visible = pages > 1
	var start := _relic_page * RELIC_SLOTS
	var count := mini(RELIC_SLOTS, _relic_ids.size() - start)
	for i in RELIC_SLOTS:
		var button := _relics[i]
		button.visible = i < count
		if not button.visible:
			continue
		var id := _relic_ids[start + i]
		var item := RunState.get_artifact(id)
		button.set_meta(&"item", id)
		button.accessibility_name = "%s. %s" % [item.title, item.description]
		button.position.x = 751 + (i - (count - 1) * 0.5) * 68
		button.get_node("Icon").texture = _relic_icon(id)
		if is_visible_in_tree():
			button.modulate.a = 0.4
			button.create_tween().tween_property(button, "modulate:a", 1.0, 0.17).set_delay(i * 0.06)


func _show_tip(button: Button) -> void:
	var item := RunState.get_artifact(button.get_meta(&"item"))
	_tip_owner = button
	_tip_title.text = item.title.to_upper()
	_tip_body.text = item.description
	_tip.show()


func _hide_tip(button: Button = null) -> void:
	if button == null or button == _tip_owner:
		_tip.hide()
		_tip_owner = null


func _show_page(page: int) -> void:
	_page = page
	var total := ceili(float(_records.size()) / PAGE_SIZE)
	for index in _rows.size():
		var button := _rows[index]
		var record_index := _page * PAGE_SIZE + index
		var valid := record_index < _records.size()
		button.visible = valid
		button.disabled = not valid
		if not valid:
			continue
		var record := _records[record_index]
		var result := _result(record)
		var date := _display_date(record.date)
		var card: String = CARDS[int(record.card)]
		button.get_node("Card").text = card
		button.get_node("Outcome").text = result
		button.get_node("Date").text = date
		button.get_node("Hero").text = _hero_name(record.role)
		button.accessibility_name = "%s, карта %s, %s, %s" % [result, card, date, _hero_name(record.role)]
		if record.has("road_summary"):
			button.accessibility_name += ", " + record.road_summary
		button.tooltip_text = button.accessibility_name
	_previous.disabled = _page == 0
	_next.disabled = _page + 1 >= total
	_update_arrow(_previous)
	_update_arrow(_next)
	_page_label.text = "%d / %d" % [_page + 1, total] if total > 0 else "—"
	_details.visible = total > 0
	_empty.visible = total == 0
	if total > 0:
		_select(0)
	else:
		_hide_tip()
		_path.present({})
		_relic_ids.clear()
		_show_relics(0)


func _select(index: int) -> void:
	var number := _page * PAGE_SIZE + index
	if number < 0 or number >= _records.size():
		return
	_rows[index].set_pressed_no_signal(true)
	for row in _rows:
		UI.VISUAL.style_button(row, row == _rows[index])
	var record := _records[number]
	_path.present(record)
	_hero.text = _hero_name(record.role)
	_outcome.text = _result(record).to_upper()
	_summary.text = record.get("road_summary", "")
	var active: bool = record.has("road_summary") and not record.act2.finished
	_outcome.add_theme_color_override("font_color", UI.GOLD if record.won or active else DEFEAT_INK)
	_date.text = "Карта %s  ·  %s" % [CARDS[int(record.card)], _display_date(record.date)]
	_date.position.y = 57 if _summary.text.is_empty() else 51
	_date.size.y = 33 if _summary.text.is_empty() else 22
	_relic_ids.clear()
	for id in record.relics:
		if RunState.ARTIFACT_PATHS.has(id) and not _relic_ids.has(id):
			_relic_ids.append(id)
	_loot_label.text = "Реликвии (%d)" % _relic_ids.size()
	_show_relics(0)
	_style.text = "Классический стиль" if record.style.is_empty() else CHARTER.STYLES[record.role][1]
	_oath.text = CHARTER.OATHS[int(record.oath)][0]
	_wagers.text = "—"
	var echo: Variant = record.get("echo")
	if echo is Dictionary and (echo.get("accepted") is int or echo.get("accepted") is float) \
			and (echo.get("declined") is int or echo.get("declined") is float):
		var act := "Акт I  ·  " if record.has("road_summary") else ""
		_wagers.text = act + "Принято %d  ·  Отказов %d" % [echo.accepted, echo.declined]
	_wagers.add_theme_font_size_override("font_size", 17 if record.has("road_summary") else 20)
	_last_deal.text = "Последняя сделка: %s" % ("использована" if record.last_deal else "не использована")


func _result(record: Dictionary) -> String:
	if record.has("road_summary"):
		if not record.act2.finished:
			return "II · У ворот" if record.won else "II · В пути"
		return "II · Победа" if record.won else "II · Поражение"
	if not record.won:
		return "Поражение"
	return "Победа" if int(record.card) == 13 else "Итог не указан"


func _display_date(raw: String) -> String:
	var parts := raw.split("T", false, 1)
	if parts.size() == 2 and parts[0].length() == 10:
		var date := parts[0].split("-")
		if date.size() == 3:
			return "%s.%s.%s  %s" % [date[2], date[1], date[0], parts[1].left(5)]
	return raw if not raw.is_empty() else "Дата не записана"


func _hero_name(role: String) -> String:
	return RunState.get_hero_unit_data(role).unit_name


func _relic_icon(id: String) -> Texture2D:
	if not _relic_textures.has(id):
		var source := RELIC_ART.get_reliquary_texture(id)
		if source != null:
			var image := source.get_image()
			_relic_textures[id] = ImageTexture.create_from_image(image.get_region(image.get_used_rect()))
	return _relic_textures.get(id) as Texture2D


func _page_button(area: Rect2, glyph: String, title: String, direction: int) -> Button:
	var button := UI.hotspot(_details, area, title)
	UI.VISUAL.style_button(button)
	UI.caption(button, Rect2(Vector2.ZERO, area.size), glyph, 30, UI.GOLD).name = "Arrow"
	button.pressed.connect(_step_page.bind(direction))
	button.focus_entered.connect(_update_arrow.bind(button))
	button.focus_exited.connect(_update_arrow.bind(button))
	button.mouse_entered.connect(_update_arrow.bind(button))
	button.mouse_exited.connect(_update_arrow.bind(button))
	return button


func _update_arrow(button: Button) -> void:
	var label := button.get_node("Arrow") as Label
	label.modulate.a = 0.30 if button.disabled else (1.0 if button.has_focus() or button.is_hovered() else 0.75)


func _step_page(direction: int) -> void:
	var total := ceili(float(_records.size()) / PAGE_SIZE)
	var next_page := _page + direction
	if next_page >= 0 and next_page < total:
		_show_page(next_page)
		_rows[0].grab_focus()


func _unhandled_key_input(event: InputEvent) -> void:
	if not is_visible_in_tree() or not event is InputEventKey or not event.pressed or event.echo:
		return
	if event.keycode == KEY_PAGEUP or event.keycode == KEY_PAGEDOWN:
		get_viewport().set_input_as_handled()
		_step_page(-1 if event.keycode == KEY_PAGEUP else 1)
