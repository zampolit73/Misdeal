extends Control
## Archive navigation is read-only. The sanctuary never starts an oath or grants an award.
signal collection_mode_changed(active: bool)

const UI := preload("res://scripts/ui/wizard_reliquary.gd")
const CARD_SKIN := UI.CARD_SKIN
const CHARTER := preload("res://scripts/core/run_charter.gd")
const LAYOUT := preload("res://assets/pixel/ui/wizard_challenges_v2/layout_1280x720.json")
const PLATE := preload("res://assets/pixel/ui/wizard_challenges_v2/challenges_plate.webp")
const COLLECTION_PLATE := PLATE
const ASSETS := "res://assets/pixel/ui/wizard_challenges_v2/"
const ACHIEVEMENTS := preload("res://scripts/core/achievement_catalog.gd")
const STAGE := preload("res://scripts/ui/challenge_sanctuary.gd")
const Hall := STAGE.Hall
const ACHIEVEMENT_PAGE_SIZE := STAGE.CAPACITY
const STYLE_COUNT := 3

var _stage := STAGE.new()
var _archive: RefCounted
var _overview := Control.new()
var _collection := Control.new()
var _navigation: Array[Button] = []
var _open_collection: Button
var _back_to_overview: Button
var _achievement_heading: Label
var _buttons: Array[Button] = []
var _entries: Array[Dictionary] = []
var _collection_buttons: Array[Button] = []
var _collection_entries: Array[Dictionary] = []
var _achievement_previous: Button
var _achievement_next: Button
var _achievement_page_label: Label
var _count: Label
var _kind: Label
var _title: Label
var _status: Label
var _date: Label
var _condition: RichTextLabel
var _effect: RichTextLabel
var _seal: TextureRect
var _reveal: Tween
var _selected := 0
var _last_style := 0
var _last_oath := STYLE_COUNT
var _collection_selected := 0
var _achievement_page := 0
var _achievement_open_count := 0
var _total_open_count := 0
var _wins_by_oath: Dictionary = {}


func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	position.y = 166
	size = Vector2(1280, 554)
	for layer in [_stage, _overview, _collection]:
		layer.mouse_filter = MOUSE_FILTER_IGNORE
		UI.put(self, layer, Rect2(Vector2.ZERO, size))
	_collection.hide()
	_kind = UI.caption(self, Rect2(872, 43, 344, 31), "", 21, UI.GOLD)
	_seal = UI.picture(self, null, Rect2(962, 71, 164, 164))
	_seal.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_seal.pivot_offset = Vector2(82, 82)
	_title = UI.caption(self, Rect2(864, 227, 360, 62), "", 24, UI.GOLD)
	_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_title.max_lines_visible = 2
	_title.clip_text = true
	_status = UI.caption(self, Rect2(864, 286, 360, 29), "", 18, UI.GOLD)
	_date = UI.caption(self, Rect2(1027, 286, 191, 29), "", 16, UI.COPY)
	_condition = _body(Rect2(873, 325, 342, 66))
	_effect = _body(Rect2(873, 402, 342, 107))
	_effect.add_theme_color_override("default_color", UI.GOLD)


func set_archive(archive: RefCounted) -> void:
	_archive = archive
	for entry: Dictionary in archive.history.values():
		if entry.won:
			_wins_by_oath[int(entry.oath)] = true
	var counts := [0, 0, 0]
	for layout: Dictionary in LAYOUT.data.entries:
		if layout.kind == "achievement":
			continue
		var entry := _describe(layout)
		var hero: bool = layout.kind == "style"
		var texture := load(ASSETS + entry.detail_texture) as Texture2D
		if hero:
			_stage.styles.append(texture)
		else:
			_stage.oaths.append(texture)
		if entry.unlocked:
			counts[Hall.HEROES if hero else Hall.OATHS] += 1
		_add_choice(entry, hero)
		_entries.append(entry)
	for relic in archive.relics:
		if _stage.relic_icons.size() == 3:
			break
		if RunState.ARTIFACT_PATHS.has(relic):
			var icon := STAGE.RELICS.get_trimmed_reliquary_texture(relic)
			if icon != null:
				_stage.relic_icons.append(icon)
	var latest := ""
	for award in ACHIEVEMENTS.ENTRIES:
		if archive.has_achievement(award[0]):
			_achievement_open_count += 1
			var stamp: String = archive.achievements[award[0]].get("earned_at", "")
			if stamp > latest:
				latest = stamp
				_stage.latest_id = award[0]
	counts[Hall.AWARDS] = _achievement_open_count
	_total_open_count = counts[0] + counts[1] + counts[2]
	_build_navigation(counts)
	_build_collection()
	if not archive.error_message.is_empty():
		UI.VISUAL.plaque(self, Rect2(332, 514, 616, 39))
		UI.caption(self, Rect2(340, 517, 600, 31), archive.error_message, 16, UI.GOLD)
	_select(0)


func _build_navigation(counts: Array) -> void:
	var titles := ["Стили героев", "Достижения", "Клятвы"]
	var icons := [_stage.styles[0], STAGE.medal("trio_xiii", true), _stage.oaths[0]]
	var totals := [_stage.styles.size(), ACHIEVEMENTS.ENTRIES.size(), _stage.oaths.size()]
	for i in titles.size():
		var count := "%d/%d" % [counts[i], totals[i]]
		var button := UI.hotspot(self, Rect2(24, 167 + i * 66, 268, 60), titles[i] + " " + count)
		var icon := UI.picture(button, icons[i], Rect2(8, 6, 48, 48))
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		UI.caption(button, Rect2(54, 3, 145, 54), titles[i], 20, UI.COPY)
		var value := UI.caption(button, Rect2(198, 3, 61, 54), count, 17, UI.GOLD)
		if i == Hall.AWARDS:
			_open_collection = button
			_achievement_heading = value
			button.pressed.connect(open_collection)
		else:
			button.pressed.connect(_go_to.bind(i))
		_navigation.append(button)
	UI.VISUAL.plaque(self, Rect2(44, 115, 228, 43))
	_count = UI.caption(self, Rect2(50, 118, 216, 37), "", 19, UI.GOLD)


func _go_to(room: int) -> void:
	var leaving := is_collection_open()
	_select(_last_style if room == Hall.HEROES else _last_oath)
	if leaving:
		collection_mode_changed.emit(false)
	_buttons[_selected].grab_focus()


func first_seal() -> Button:
	return _navigation[0]


func is_collection_open() -> bool:
	return _collection.visible


func collection_title() -> String:
	return "ДОСТИЖЕНИЯ · %d/%d" % [_achievement_open_count, ACHIEVEMENTS.ENTRIES.size()]


func open_collection() -> void:
	if is_collection_open():
		_collection_buttons[_collection_selected].grab_focus()
		return
	_overview.hide()
	_collection.show()
	_count.text = "Получено %d / %d" % [_achievement_open_count, ACHIEVEMENTS.ENTRIES.size()]
	_show_achievement_page(_achievement_page, false)
	_collection_buttons[_collection_selected].grab_focus()
	collection_mode_changed.emit(true)


func close_collection(restore_focus: bool = true) -> void:
	if not is_collection_open():
		return
	_select(_selected)
	collection_mode_changed.emit(false)
	if restore_focus:
		_open_collection.grab_focus()


func _describe(layout: Dictionary) -> Dictionary:
	var result := {"title": "", "condition": "", "effect": "", "unlocked": false, "status": "ЗАКРЫТО"}
	match String(layout.kind):
		"style":
			var role: String = layout.role
			var style: Array = CHARTER.STYLES[role]
			result.title = style[1]
			result.condition = "%s должен победить XIII." % RunState.get_hero_unit_data(role).unit_name
			result.effect = style[2]
			result.unlocked = _archive.style_unlocked(role)
			if result.unlocked:
				result.status = "ОТКРЫТО"
		"oath":
			var rank := int(layout.rank)
			result.title = CHARTER.OATHS[rank][0]
			result.effect = CHARTER.OATHS[rank][1]
			result.condition = "Одержать первую победу над XIII." if rank == 1 else (
				"Победить с клятвой «%s»." % CHARTER.OATHS[rank - 1][0])
			result.unlocked = rank <= _archive.highest_oath()
			if result.unlocked:
				result.status = "ПРОЙДЕНО" if _wins_by_oath.has(rank) else "ДОСТУПНО"
	result["detail_texture"] = layout.open_detail_texture if result.unlocked else layout.locked_detail_texture
	return result


func _add_choice(entry: Dictionary, hero: bool) -> void:
	var index := _buttons.size()
	var slot := index if hero else index - STYLE_COUNT
	var area: Rect2
	if hero:
		area = Rect2(STAGE.STYLE_X[slot] - 77, 110, 154, 382)
	else:
		var extent: Vector2 = Vector2.ONE * STAGE.DIAMETERS[slot]
		area = Rect2(STAGE.STEPS[slot] - extent * 0.5, extent)
	var button := _choice(_overview, area)
	button.accessibility_name = entry.title + " · " + entry.status.to_lower()
	button.tooltip_text = button.accessibility_name
	button.pressed.connect(_select.bind(index))
	if hero:
		UI.VISUAL.plaque(button, Rect2(9, 339, 136, 40))
		UI.caption(button, Rect2(9, 339, 136, 40), RunState.get_hero_unit_data(STAGE.ROLES[slot]).unit_name, 19, UI.GOLD)
	_buttons.append(button)


func _choice(parent: Control, area: Rect2) -> Button:
	var button := UI.hotspot(parent, area, "")
	var frame := StyleBoxFlat.new()
	frame.draw_center = false
	frame.set_border_width_all(2)
	frame.border_color = UI.GOLD
	frame.set_corner_radius_all(10)
	button.add_theme_stylebox_override("focus", frame)
	frame = frame.duplicate()
	frame.border_color = Color(UI.GOLD, 0.65)
	button.add_theme_stylebox_override("hover", frame)
	return button


func _build_collection() -> void:
	_back_to_overview = UI.hotspot(_collection, Rect2(53, 362, 213, 42), "Назад [Esc]")
	UI.VISUAL.style_button(_back_to_overview)
	UI.caption(_back_to_overview, Rect2(0, 0, 213, 42), "‹  Назад [Esc]", 17, UI.GOLD)
	_back_to_overview.pressed.connect(close_collection)
	for slot in ACHIEVEMENT_PAGE_SIZE:
		var button := _choice(_collection, Rect2(STAGE.center(slot) - Vector2(52, 52), Vector2(104, 104)))
		button.pressed.connect(_select_collection.bind(slot))
		_collection_buttons.append(button)
	_achievement_previous = _page_button(Rect2(445, 468, 59, 47), "‹", "Предыдущая страница", -1)
	UI.VISUAL.plaque(_collection, Rect2(506, 468, 136, 47))
	_achievement_page_label = UI.caption(_collection, Rect2(506, 468, 136, 47), "", 20, UI.GOLD)
	_achievement_next = _page_button(Rect2(644, 468, 59, 47), "›", "Следующая страница", 1)


func _select(index: int) -> void:
	_selected = index
	var hero := index < STYLE_COUNT
	if hero:
		_last_style = index
	else:
		_last_oath = index
	_collection.hide()
	_overview.show()
	for i in _buttons.size():
		_buttons[i].visible = (i < STYLE_COUNT) == hero
	_count.text = "Открыто %d / %d" % [_total_open_count, _entries.size() + ACHIEVEMENTS.ENTRIES.size()]
	var room := Hall.HEROES if hero else Hall.OATHS
	var entry := _entries[index]
	_kind.text = "СТИЛЬ ГЕРОЯ" if hero else "КЛЯТВА"
	_render_detail(entry, room, index if hero else index - STYLE_COUNT, load(ASSETS + entry.detail_texture))


func _select_collection(index: int) -> void:
	if not is_collection_open() or index < 0 or index >= _collection_entries.size():
		return
	_collection_selected = index
	var entry := _collection_entries[index]
	_kind.text = "ДОСТИЖЕНИЕ"
	_render_detail(entry, Hall.AWARDS, index, _stage.medals[index])


func _render_detail(entry: Dictionary, room: int, slot: int, texture: Texture2D) -> void:
	for i in _navigation.size():
		UI.VISUAL.style_button(_navigation[i], i == room)
	_stage.present(room, slot, entry.get("id", ""), entry.unlocked)
	_seal.texture = texture
	if _reveal != null:
		_reveal.kill()
	_seal.scale = Vector2.ONE * 0.76
	_seal.modulate.a = 0.0
	_reveal = create_tween()
	if room == Hall.AWARDS and entry.unlocked:
		_reveal.tween_interval(0.52)
	_reveal.tween_property(_seal, "modulate:a", 1.0, 0.12)
	_reveal.parallel().tween_property(_seal, "scale", Vector2.ONE, 0.24).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_title.text = entry.title.to_upper()
	_date.text = entry.get("date", "")
	_status.position.x = 864 if _date.text.is_empty() else 866
	_status.size.x = 360 if _date.text.is_empty() else 165
	_status.text = entry.status
	_status.add_theme_color_override("font_color", UI.GOLD if entry.unlocked else UI.VISUAL.DEFEAT)
	_condition.text = entry.condition
	_condition.scroll_to_line(0)
	_effect.text = entry.effect
	_effect.scroll_to_line(0)


func _achievement_entry(index: int) -> Dictionary:
	var achievement: Array = ACHIEVEMENTS.ENTRIES[index]
	var id: String = achievement[0]
	var unlocked: bool = _archive.has_achievement(id)
	var detail := ""
	var earned := ""
	if unlocked:
		var stamp: String = _archive.achievements[id].get("earned_at", "")
		var date := stamp.left(10).split("-")
		if date.size() == 3 and date[0].is_valid_int() and date[1].is_valid_int() and date[2].is_valid_int():
			earned = "%s.%s.%s" % [date[2], date[1], date[0]]
	elif id in ["all_relics", "six_relics", "all_enemies", "ten_enemies"]:
		var keys: Array = ACHIEVEMENTS.LEGACY_RELIC_IDS if id == "all_relics" else RunState.ARTIFACT_PATHS.keys()
		var found: Dictionary = _archive.relics
		if id in ["all_enemies", "ten_enemies"]:
			keys = _archive.ENEMY_IDS
			found = _archive.enemies
		var goal := 6 if id == "six_relics" else (10 if id == "ten_enemies" else keys.size())
		var count := 0
		for key in keys:
			if found.has(key):
				count += 1
		detail = "Открыто %d из %d" % [mini(count, goal), goal]
	return {"id": id, "title": achievement[1], "condition": achievement[2], "unlocked": unlocked,
		"effect": detail, "date": earned, "status": "ВЫПОЛНЕНО" if unlocked else "ЗАКРЫТО"}


func _show_achievement_page(page: int, animate := true) -> void:
	_achievement_page = page
	_collection_entries.clear()
	var textures: Array[AtlasTexture] = []
	for slot in _collection_buttons.size():
		var index := page * ACHIEVEMENT_PAGE_SIZE + slot
		var button := _collection_buttons[slot]
		button.visible = index < ACHIEVEMENTS.ENTRIES.size()
		if not button.visible:
			continue
		var entry := _achievement_entry(index)
		_collection_entries.append(entry)
		textures.append(STAGE.medal(entry.id, entry.unlocked))
		button.accessibility_name = "%s · %s" % [entry.title, entry.status.to_lower()]
		button.tooltip_text = button.accessibility_name + (" · Последнее полученное" if entry.id == _stage.latest_id else "")
	_stage.set_medals(textures, animate)
	_achievement_page_label.text = "%d / %d" % [page + 1, _achievement_page_count()]
	_achievement_previous.disabled = page == 0
	_achievement_next.disabled = page == _achievement_page_count() - 1
	for arrow in [_achievement_previous, _achievement_next]:
		arrow.get_node("Arrow").modulate.a = 0.3 if arrow.disabled else 1.0
	_select_collection(0 if animate else mini(_collection_selected, textures.size() - 1))


func _page_button(area: Rect2, glyph: String, accessible_title: String, direction: int) -> Button:
	var button := UI.hotspot(_collection, area, accessible_title)
	UI.VISUAL.style_button(button)
	UI.caption(button, Rect2(Vector2.ZERO, area.size), glyph, 30, UI.GOLD).name = "Arrow"
	button.tooltip_text = accessible_title
	button.pressed.connect(_step_achievement_page.bind(direction))
	return button


func _achievement_page_count() -> int:
	return ceili(float(ACHIEVEMENTS.ENTRIES.size()) / ACHIEVEMENT_PAGE_SIZE)


func _step_achievement_page(direction: int) -> void:
	if not is_collection_open():
		return
	var next_page := clampi(_achievement_page + direction, 0, _achievement_page_count() - 1)
	if next_page == _achievement_page:
		return
	_show_achievement_page(next_page)
	_collection_buttons[_collection_selected].grab_focus()


func _unhandled_key_input(event: InputEvent) -> void:
	if not is_visible_in_tree() or not is_collection_open() or not event is InputEventKey or not event.pressed or event.echo:
		return
	if event.keycode == KEY_PAGEUP or event.keycode == KEY_PAGEDOWN:
		get_viewport().set_input_as_handled()
		_step_achievement_page(-1 if event.keycode == KEY_PAGEUP else 1)


func _body(area: Rect2) -> RichTextLabel:
	var label := RichTextLabel.new()
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_override("normal_font", CARD_SKIN.heading_font())
	label.add_theme_font_size_override("normal_font_size", 19)
	label.add_theme_color_override("default_color", UI.COPY)
	UI.put(self, label, area)
	return label
