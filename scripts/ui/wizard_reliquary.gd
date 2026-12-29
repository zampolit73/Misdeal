extends Control
## Archive 4.0 B. Discovery and gameplay descriptions come from the live profile.

const VISUAL := preload("res://scripts/ui/wizard_archive_visual_v3.gd")
const ART := preload("res://scripts/ui/artifact_art_catalog.gd")
const CARD_SKIN := preload("res://scripts/class_select/class_select_card_skin.gd")
const LAYOUT := preload("res://assets/pixel/ui/wizard_archive_v21/layout_1280x720.json")
const ART_PATH := "res://assets/pixel/ui/wizard_archive_v21/"
const GOLD := VISUAL.GOLD
const COPY := VISUAL.COPY
const MUTED := VISUAL.MUTED

var _buttons: Array[Button] = []
var _ids: Array[String] = []
const CABINET := preload("res://scripts/ui/archive_cabinet.gd")
var _stage := CABINET.new()
var _title: Label
var _status: Label
var _description: RichTextLabel
var _count: Label
var _notice: Label
var _selected := -1
var _page := 0
var _page_size := 13
var _page_count := 1
var _discovered: Dictionary = {}
var _previous: Button
var _next: Button
var _page_label: Label


func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	add_child(_stage)
	_ids.assign(RunState.ARTIFACT_PATHS.keys())
	for index in _page_size:
		_buttons.append(choice(self,_stage,index))
	_page_count = ceili(float(_ids.size())/_page_size)
	_previous = _page_button(Rect2(538,660,52,44),"‹","Предыдущая страница",-1)
	_page_label = caption(self,Rect2(590,659,193,46),"",20,GOLD)
	_next = _page_button(Rect2(784,660,52,44),"›","Следующая страница",1)
	_title = heading(self)
	_status = caption(self,Rect2(928,445,230,22),"",15,MUTED)
	_description = body(self)
	_count = caption(self,Rect2(165,658,290,30),"",20,GOLD)
	_notice = caption(self,Rect2(864,657,392,50),"",15,GOLD)
	_notice.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_notice.hide()


func first_niche() -> Button:
	return _buttons[maxi(0, _selected)]


func set_collection(relics: Dictionary, error_message: String) -> void:
	_discovered = relics.duplicate()
	var found := 0
	for id in _ids:
		if relics.has(id):
			found += 1
	_stage.found = found
	_stage.total = _ids.size()
	_count.text = "Найдено %d / %d" % [found, _ids.size()]
	_notice.text = error_message
	_notice.visible = not error_message.is_empty()
	_show_page(0)



func _show_page(page: int) -> void:
	_page = clampi(page,0,_page_count-1)
	var offset := _page*_page_size
	_stage.layout(offset,mini(_page_size,_ids.size()-offset),false)
	var first_found := -1
	for index in _buttons.size():
		var niche := _buttons[index]
		niche.visible = index < _stage.points.size()
		niche.disabled = not niche.visible
		if niche.disabled:
			niche.accessibility_name = ""
			continue
		var id := _ids[offset+index]
		var known := _discovered.has(id)
		var area := _stage.hit(index)
		niche.position = area.position
		niche.size = area.size
		niche.accessibility_name = RunState.get_artifact(id).title if known else "Скрытая реликвия"
		niche.tooltip_text = niche.accessibility_name
		_stage.items.append(ART.get_trimmed_reliquary_texture(id) if known else null)
		if known and first_found == -1:
			first_found = index
	_previous.disabled = _page == 0
	_next.disabled = _page == _page_count-1
	_update_page_caption(_previous)
	_update_page_caption(_next)
	_page_label.text = "%d / %d" % [_page+1,_page_count]
	_select(maxi(0,first_found))


func _select(index: int) -> void:
	if index < 0 or index >= _stage.items.size(): return
	_selected = index
	_stage.select(index)
	if _stage.items[index] != null:
		var relic := RunState.get_artifact(_ids[_page*_page_size+index])
		_status.text = "НАЙДЕНО"
		_title.text = relic.title
		_description.text = relic.description
	else:
		_status.text = "НИША ЗАКРЫТА"
		_title.text = "Неизвестная реликвия"
		_description.text = "Найдите реликвию во время забега, чтобы открыть эту запись."
	fit_label(_title)
	_description.scroll_to_line(0)


static func choice(parent: Control, stage: Control, slot: int) -> Button:
	var button := hotspot(parent, Rect2(), "")
	var focus := StyleBoxFlat.new()
	focus.draw_center = false
	focus.border_color = Color(GOLD,0.75)
	focus.set_border_width_all(2)
	focus.set_corner_radius_all(13)
	button.add_theme_stylebox_override("focus",focus)
	button.pressed.connect(parent._select.bind(slot))
	button.mouse_entered.connect(stage.set_hover.bind(slot))
	button.mouse_exited.connect(stage.set_hover.bind(-1))
	return button


static func body(parent: Control) -> RichTextLabel:
	var label := RichTextLabel.new()
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.focus_mode = FOCUS_ALL
	label.add_theme_font_override("normal_font",CARD_SKIN.heading_font())
	label.add_theme_font_size_override("normal_font_size",17)
	label.add_theme_color_override("default_color",COPY)
	put(parent,label,Rect2(931,467,224,112))
	return label


static func heading(parent: Control) -> Label:
	var label := caption(parent,Rect2(928,399,230,48),"",20,GOLD)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.clip_text = true
	return label


static func fit_label(label: Label) -> void:
	var font := label.get_theme_font("font")
	for n in range(20,14,-1):
		var extent := font.get_multiline_string_size(label.text,HORIZONTAL_ALIGNMENT_CENTER,226,n)
		if extent.y <= label.size.y-5.0 or n == 15:
			label.add_theme_font_size_override("font_size",n)
			break


static func rect(coordinates: Array) -> Rect2:
	return Rect2(coordinates[0], coordinates[1], coordinates[2], coordinates[3])


static func asset(path: String) -> Texture2D:
	return load(ART_PATH + path) as Texture2D


static func put(parent: Control, child: Control, area: Rect2) -> void:
	child.position = area.position
	child.size = area.size
	parent.add_child(child)


static func picture(parent: Control, texture: Texture2D, area: Rect2) -> TextureRect:
	var image := TextureRect.new()
	image.texture = texture
	image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	image.mouse_filter = Control.MOUSE_FILTER_IGNORE
	put(parent, image, area)
	return image


static func caption(parent: Control, area: Rect2, value: String, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = value
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_color_override("font_color", color)
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_font_override("font", CARD_SKIN.heading_font())
	put(parent, label, area)
	return label


static func hotspot(parent: Control, area: Rect2, accessible_title: String) -> Button:
	var button := Button.new()
	button.accessibility_name = accessible_title
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	for state in ["normal", "hover", "pressed", "focus", "hover_pressed", "disabled"]:
		button.add_theme_stylebox_override(state, StyleBoxEmpty.new())
	put(parent, button, area)
	return button


func _page_button(area: Rect2, glyph: String, title: String, direction: int) -> Button:
	var button := hotspot(self, area, title)
	VISUAL.style_button(button)
	caption(button, Rect2(Vector2.ZERO, area.size), glyph, 30, GOLD).name = "Arrow"
	button.pressed.connect(_step_page.bind(direction))
	button.focus_entered.connect(_update_page_caption.bind(button))
	button.focus_exited.connect(_update_page_caption.bind(button))
	button.mouse_entered.connect(_update_page_caption.bind(button))
	button.mouse_exited.connect(_update_page_caption.bind(button))
	return button


func _update_page_caption(button: Button) -> void:
	var arrow := button.get_node("Arrow") as Label
	if button.disabled:
		arrow.modulate.a = 0.31
	else:
		arrow.modulate = Color.WHITE if button.has_focus() or button.is_hovered() else Color(0.85, 0.85, 0.85)


func _step_page(direction: int) -> void:
	var page := clampi(_page + direction, 0, _page_count - 1)
	if page != _page:
		_show_page(page)
		_buttons[_selected].grab_focus()


func _unhandled_key_input(event: InputEvent) -> void:
	if not is_visible_in_tree() or not event is InputEventKey or not event.pressed or event.echo:
		return
	if event.keycode == KEY_PAGEUP or event.keycode == KEY_PAGEDOWN:
		get_viewport().set_input_as_handled()
		_step_page(-1 if event.keycode == KEY_PAGEUP else 1)
