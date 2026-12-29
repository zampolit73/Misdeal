extends Control

const ARCHIVE := preload("res://scripts/core/wizard_archive.gd")
const UI := preload("res://scripts/ui/wizard_reliquary.gd")
const MOTION := preload("res://scripts/ui/bestiary_motion.gd")

var _stage := MOTION.new()


var _slots: Array[Button] = []
var _entries: Array[UnitData] = []
var _encountered: Dictionary
var _page := 0
var _page_size := 12
var _enemy_ids: Array = []
var _page_count := 1
var _selected := 0
var _previous: Button
var _next: Button
var _page_label: Label
var _count: Label
var _status: Label
var _title: Label
var _description: RichTextLabel
var _replay: Button


func _init() -> void:
	add_child(_stage)


func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	for index in _page_size:
		var button := UI.choice(self,_stage,index)
		button.gui_input.connect(_slot_key.bind(index))
		_slots.append(button)
	_entries.resize(_page_size)
	_previous = _page_button(Rect2(538,660,52,44),"‹","Предыдущая страница",-1)
	_page_label = UI.caption(self,Rect2(590,659,193,46),"",20,UI.GOLD)
	_next = _page_button(Rect2(784,660,52,44),"›","Следующая страница",1)
	_title = UI.heading(self)
	_status = UI.caption(self,Rect2(928,445,230,22),"",16,UI.GOLD)
	_description = UI.body(self)
	_count = UI.caption(self,Rect2(165,658,290,30),"",20,UI.GOLD)
	_replay = UI.hotspot(self,Rect2(925,155,235,231),"Повторить атаку")
	_replay.tooltip_text = "Повторить атаку"
	_replay.pressed.connect(_stage.replay)
	_replay.add_theme_stylebox_override("focus",_slots[0].get_theme_stylebox("focus"))


func set_collection(enemies: Dictionary, error_message: String) -> void:
	_encountered = enemies
	_enemy_ids = ARCHIVE.ENEMY_IDS.duplicate()
	for id in ARCHIVE.ARMORY_ENEMY_IDS:
		if enemies.has(id):
			_enemy_ids.append_array(ARCHIVE.ARMORY_ENEMY_IDS)
			break
	for id in ARCHIVE.KENNELS_ENEMY_IDS:
		if enemies.has(id):
			_enemy_ids.append_array(ARCHIVE.KENNELS_ENEMY_IDS)
			break
	for id in ARCHIVE.ACT2_ENEMY_IDS:
		if enemies.has(id):
			_enemy_ids.append_array(ARCHIVE.ACT2_ENEMY_IDS)
			break
	_page_count = ceili(float(_enemy_ids.size()) / _page_size)
	var found := 0
	for id in _enemy_ids:
		if enemies.has(id):
			found += 1
	_stage.found = found
	_stage.total = _enemy_ids.size()
	_count.text = "Встречено %d / %d" % [found, _enemy_ids.size()]
	if not error_message.is_empty():
		UI.caption(self, Rect2(350, 685, 580, 28), error_message, 16, UI.GOLD)
	_show_page(0)


func first_niche() -> Button:
	return _slots[_selected]



func _show_page(page: int) -> void:
	_page = clampi(page,0,_page_count-1)
	var offset := _page*_page_size
	_stage.layout(offset,mini(_page_size,_enemy_ids.size()-offset),true)
	_stage.populate(_enemy_ids,_encountered)
	var first_seen := -1
	for i in _slots.size():
		var button := _slots[i]
		_entries[i] = null
		button.visible = i < _stage.points.size()
		button.disabled = not button.visible
		if button.disabled:
			button.accessibility_name = ""
			button.tooltip_text = ""
			continue
		var area := _stage.hit(i)
		button.position = area.position
		button.size = area.size
		var id: String = _enemy_ids[offset+i]
		if _encountered.has(id):
			_entries[i] = load("res://resources/units/%s.tres" % id) as UnitData
			if first_seen < 0: first_seen = i
		button.accessibility_name = _entries[i].unit_name if _entries[i] != null else "Неизвестный противник"
		button.tooltip_text = button.accessibility_name
		_stage.items.append(_idle_portrait(_entries[i]) if _entries[i] != null else null)
	_previous.disabled = _page == 0
	_next.disabled = _page == _page_count-1
	_update_page_caption(_previous)
	_update_page_caption(_next)
	_page_label.text = "%d / %d" % [_page+1,_page_count]
	_select(maxi(0,first_seen))


func _select(index: int) -> void:
	if index < 0 or index >= _stage.actors.size(): return
	_selected = index
	_stage.select(index)
	var data := _entries[index]
	_replay.visible = data != null
	_replay.disabled = data == null
	if data == null:
		_status.text = "НЕ ВСТРЕЧЕН"
		_title.text = "Неизвестный противник"
		_description.text = "Встретьте противника в бою, чтобы открыть запись."
	else:
		_status.text = "%d HP   ·   %s урона" % [int(data.max_hp),String.num(data.damage,1).trim_suffix(".0").replace(".",",")]
		_title.text = data.unit_name
		_description.text = _combat_features(data)
	UI.fit_label(_title)
	_description.scroll_to_line(0)


func _idle_portrait(data: UnitData) -> Texture2D:
	var id := data.resource_path.get_file().get_basename()
	var pose: Dictionary = MOTION.POSES.data[id]
	var still := AtlasTexture.new()
	still.atlas = _stage.atlas_for(id)
	still.region = Rect2(0,0,pose.w,pose.h)
	return still


func _combat_features(data: UnitData) -> String:
	match data.resource_path.get_file().get_basename():
		"road_field_medic":
			return "Лечит раненых союзников рядом, но не себя. Цель для «Охоты»."
		"road_trapper":
			return "Силок замедляет первого героя в зоне после подготовки. Обойдите её."
		"road_banner":
			return "Ускоряет атаки союзников рядом. Устраните знаменосца, чтобы снять усиление."
	if data.resource_path.get_file().get_basename() == "gart":
		return "Командир Южной дороги. Широкий удар поражает соседние цели. При %d%% здоровья Гарт впадает в ярость." % roundi(data.enrage_threshold * 100.0)
	if data.is_boss:
		return "Противник XIII. Тяжёлые удары поражают область вокруг цели."
	var features := PackedStringArray()
	if data.resource_path.get_file().get_basename() == "armory_plate":
		features.append("Замах 110°: предупреждение 1,1 с. После удара получает на 25% больше урона в течение 1,6 с.")
	var id := data.resource_path.get_file().get_basename()
	if id == "kennels_hound":
		features.append("По команде псаря бросается по заранее отмеченной линии. Первый живой герой или Джек на пути принимает удар.")
	elif id == "kennels_handler":
		features.append("Направляет поочерёдные рывки гончих. Его гибель отменяет особые рывки.")
	features.append("Атакует с расстояния." if data.attack_range >= 120.0 else "Вступает в ближний бой.")
	if data.support_heal_amount > 0.0:
		features.append("Лечит раненых союзников.")
	if data.splash_radius > 0.0:
		features.append("Способен задеть несколько целей.")
	return "\n".join(features)


func _page_button(area: Rect2, glyph: String, title: String, direction: int) -> Button:
	var button := UI.hotspot(self, area, title)
	UI.VISUAL.style_button(button)
	UI.caption(button, Rect2(Vector2.ZERO, area.size), glyph, 30, UI.GOLD).name = "Arrow"
	button.pressed.connect(_step_page.bind(direction))
	button.focus_entered.connect(_update_page_caption.bind(button))
	button.focus_exited.connect(_update_page_caption.bind(button))
	button.mouse_entered.connect(_update_page_caption.bind(button))
	button.mouse_exited.connect(_update_page_caption.bind(button))
	return button


func _update_page_caption(button: Button) -> void:
	var caption := button.get_node("Arrow") as Label
	if button.disabled:
		caption.modulate.a = 0.31
	else:
		caption.modulate = Color.WHITE if button.has_focus() or button.is_hovered() else Color(0.85, 0.85, 0.85)


func _step_page(direction: int) -> void:
	var page := clampi(_page + direction, 0, _page_count - 1)
	if page != _page:
		_show_page(page)
		_slots[_selected].grab_focus()


func _slot_key(event: InputEvent, index: int) -> void:
	if not event is InputEventKey or not event.pressed: return
	if event.keycode in [KEY_LEFT,KEY_RIGHT]:
		accept_event()
		var target := posmod(_page*_page_size+index+(-1 if event.keycode==KEY_LEFT else 1),_enemy_ids.size())
		var page := floori(float(target)/_page_size)
		if page!=_page: _show_page(page)
		_select(target%_page_size)
		_slots[_selected].grab_focus()
	elif event.keycode in [KEY_ENTER,KEY_SPACE] and index==_selected:
		accept_event()
		if not event.echo: _stage.replay()


func _unhandled_key_input(event: InputEvent) -> void:
	if not is_visible_in_tree() or not event is InputEventKey or not event.pressed or event.echo:
		return
	if event.keycode == KEY_PAGEUP or event.keycode == KEY_PAGEDOWN:
		get_viewport().set_input_as_handled()
		_step_page(-1 if event.keycode == KEY_PAGEUP else 1)
