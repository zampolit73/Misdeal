extends Node
## Local comfort preferences are independent of run checkpoints.
const PATH := "user://misdeal_player.cfg"
const CHANNELS := {"Master":"Общая", "UI":"Интерфейс", "Combat":"Бой", "Ambience":"Окружение"}
const SCALES := [100, 110, 120]
var config := ConfigFile.new()
var defaults := {}
var percent := 100
const PLATES := preload("res://scripts/ui/system_dialog.gd")
const TYPE := preload("res://scripts/ui/misdeal_typography.gd")
const GOLD := Color("f1ca89")
const BONE := Color("eed9b7")
var dialog: Window


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	if FileAccess.file_exists(PATH) and config.load(PATH) != OK:
		config.clear()
	for bus in CHANNELS:
		var index := AudioServer.get_bus_index(bus)
		if index < 0:
			continue
		defaults[bus] = AudioServer.get_bus_volume_db(index)
		if config.has_section_key("audio", bus):
			_volume(_value(bus), bus)
	var saved: Variant = config.get_value("view", "text", 100)
	if saved in SCALES:
		percent = int(saved)
	if config.has_section_key("view", "fullscreen"):
		_fullscreen(config.get_value("view", "fullscreen") == true)
	get_tree().node_added.connect(_added)


func _value(bus: String) -> float:
	var value: Variant = config.get_value("audio", bus, 100)
	return clampf(float(value), 0, 100) if value is float or value is int else 100.0


func _volume(value: float, bus: String) -> void:
	var index := AudioServer.get_bus_index(bus)
	if index < 0:
		return
	AudioServer.set_bus_mute(index, value <= 0)
	AudioServer.set_bus_volume_db(index, float(defaults[bus]) + linear_to_db(maxf(value, 0.01) / 100.0))
	config.set_value("audio", bus, value)


func _fullscreen(enabled: bool) -> void:
	if DisplayServer.get_name() == "headless":
		return
	get_window().mode = Window.MODE_FULLSCREEN if enabled else Window.MODE_WINDOWED
	config.set_value("view", "fullscreen", enabled)


func _added(node: Node) -> void:
	if percent != 100 and node is Label:
		_fit.call_deferred(weakref(node))


func _fit(ref: WeakRef) -> void:
	var label := ref.get_ref() as Label
	if not is_instance_valid(label) or not label.is_inside_tree() or label.get_viewport() != get_viewport():
		return
	if label.label_settings != null or label.get_parent() is Container:
		return
	var current := label.get_theme_font_size("font_size")
	if current != label.get_meta("comfort_last", current):
		label.remove_meta("comfort_base")
	var base := int(label.get_meta("comfort_base", current))
	if base < 11 or base > 25 or label.text.is_empty():
		return
	var point := _fitted_size(label, base, percent)
	label.set_meta("comfort_base", base)
	label.set_meta("comfort_last", point)
	if current != point:
		label.add_theme_font_size_override("font_size", point)


static func _fitted_size(label: Label, base: int, scale_percent: int) -> int:
	var font := label.get_theme_font("font")
	var point := roundi(base * scale_percent / 100.0)
	var width := -1.0 if label.autowrap_mode == TextServer.AUTOWRAP_OFF else label.size.x
	var copy := label.text.to_upper() if label.uppercase else label.text
	while point > base:
		var extent := font.get_multiline_string_size(copy, HORIZONTAL_ALIGNMENT_LEFT, width, point)
		if extent.x <= label.size.x and extent.y <= label.size.y:
			break
		point -= 1
	return point


func _refresh_sample(sample: Label, note: Label, swap: Button) -> void:
	sample.text = "Победите Звонаря до того, как погибнет первый скелет." if swap.button_pressed else "Звонарь должен пасть первым."
	var actual := _fitted_size(sample, 18, percent)
	sample.add_theme_font_size_override("font_size", actual)
	note.text = "Текст карты  ·  %d пикс." % actual
	if actual < roundi(18.0 * percent / 100.0):
		note.text += "  ·  Ограничено шириной строки"
	swap.text = "Короткий пример" if swap.button_pressed else "Длинный пример"


func _scale_selected(index: int) -> void:
	percent = SCALES[index]
	config.set_value("view", "text", percent)
	for label in get_tree().root.find_children("*", "Label", true, false):
		_fit(weakref(label))


func mount(host: Control, at: Vector2) -> void:
	var button := Button.new()
	button.name = "SettingsButton"
	button.text = "Настройки"
	button.add_theme_font_override("font", TYPE.face(true, true))
	button.position = at
	button.size = Vector2(164, 38)
	button.add_theme_font_size_override("font_size", 17)
	button.add_theme_color_override("font_color", Color("f0d5a4"))
	for state in ["normal", "hover", "pressed", "focus"]:
		var frame := StyleBoxFlat.new()
		frame.bg_color = Color("150f0ce6") if state == "normal" else Color("392417")
		frame.border_color = Color("926338") if state == "normal" else Color("e5bb7e")
		frame.set_border_width_all(1)
		frame.set_corner_radius_all(4)
		button.add_theme_stylebox_override(state, frame)
	host.add_child(button)
	var first := host.get_node_or_null("PausePanel/ResumeButton") as Button
	if first == null:
		first = host.get_node_or_null("StartButton") as Button
	if first != null:
		var previous := first.get_node_or_null(first.focus_previous) as Button
		if previous != null:
			previous.focus_next = previous.get_path_to(button)
			button.focus_previous = button.get_path_to(previous)
		first.focus_previous = first.get_path_to(button)
		button.focus_next = button.get_path_to(first)
	button.pressed.connect(_open.bind(button))


func _label(parent: Control, copy: String, rect: Rect2, point: int, ink: Color, align := HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var label := Label.new()
	label.text = copy
	label.position = rect.position
	label.size = rect.size
	label.horizontal_alignment = align
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_override("font", TYPE.face(point >= 18, point < 17))
	label.add_theme_font_size_override("font_size", point)
	label.add_theme_color_override("font_color", ink)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(label)
	return label


func _action(parent: Control, copy: String, rect: Rect2, primary := false) -> Button:
	var action := Button.new()
	action.text = copy
	action.position = rect.position
	action.size = rect.size
	action.add_theme_font_override("font", TYPE.face(true))
	action.add_theme_font_size_override("font_size", 19 if primary else 17)
	for state in ["normal", "hover", "pressed", "hover_pressed", "focus"]:
		var active: bool = state in ["pressed", "hover_pressed"]
		var skin := PLATES.plate_style(PLATES.PRIMARY if primary or active else PLATES.SECONDARY)
		if state == "focus":
			skin.draw_center = false
		if state in ["focus", "hover", "hover_pressed"]:
			skin.modulate_color = Color(1.45, 1.35, 1.2)
		action.add_theme_stylebox_override(state, skin)
		action.add_theme_color_override("font_" + state + "_color", GOLD if active else BONE)
	action.add_theme_color_override("font_color", GOLD if primary else BONE)
	parent.add_child(action)
	return action


func _section(parent: Control, y: int, caption: String) -> void:
	for x in [46, 370]:
		var rule := ColorRect.new()
		rule.color = Color("976a40")
		rule.position = Vector2(x, y + 13)
		rule.size = Vector2(184, 1)
		rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
		parent.add_child(rule)
	_label(parent, caption, Rect2(230, y, 140, 26), 17, GOLD, HORIZONTAL_ALIGNMENT_CENTER)


func _thumb(highlight: bool) -> ImageTexture:
	var pixels := Image.create_empty(25, 25, false, Image.FORMAT_RGBA8)
	for y in 25:
		for x in 25:
			var d := absi(x - 12) + absi(y - 12)
			if d > 12:
				continue
			var ink := Color("24140d")
			if d <= 10:
				ink = GOLD if x + y < 24 or highlight else Color("ad723f")
			if d <= 7:
				ink = Color("57281a")
			if d <= 4:
				ink = Color("fff3be") if highlight else Color("edaa55")
			pixels.set_pixel(x, y, ink)
	return ImageTexture.create_from_image(pixels)


func _open(button: Button) -> void:
	if is_instance_valid(dialog):
		return
	var shade := CanvasLayer.new()
	shade.layer = 115
	button.add_child(shade)
	var veil := ColorRect.new()
	veil.color = Color(0.025, 0.012, 0.008, 0.58)
	shade.add_child(veil)
	veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dialog = Window.new()
	dialog.visible = false
	dialog.name = "PlayerOptions"
	dialog.title = "Настройки"
	dialog.borderless = true
	dialog.transient = true
	dialog.exclusive = true
	dialog.process_mode = Node.PROCESS_MODE_ALWAYS
	dialog.content_scale_size = Vector2i(600, 554)
	dialog.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	var ratio := minf(1.0, minf(get_window().size.x / 624.0, get_window().size.y / 578.0))
	dialog.size = Vector2i(Vector2(600, 554) * ratio)
	button.add_child(dialog)
	var panel := Panel.new()
	panel.name = "SettingsPlate"
	var plate := PLATES.plate_style(PLATES.SECONDARY)
	plate.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_TILE
	plate.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_TILE
	panel.add_theme_stylebox_override("panel", plate)
	dialog.add_child(panel)
	panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_label(panel, "НАСТРОЙКИ", Rect2(0, 24, 600, 42), 30, GOLD, HORIZONTAL_ALIGNMENT_CENTER)
	_section(panel, 75, "ГРОМКОСТЬ")
	var thumb := _thumb(false)
	var lit := _thumb(true)
	var y := 111
	for bus in defaults:
		_label(panel, CHANNELS[bus], Rect2(46, y, 142, 36), 19, BONE)
		var slider := HSlider.new()
		slider.name = bus
		slider.accessibility_name = CHANNELS[bus]
		slider.position = Vector2(192, y)
		slider.size = Vector2(294, 36)
		slider.value = _value(bus)
		slider.add_theme_icon_override("grabber", thumb)
		slider.add_theme_icon_override("grabber_highlight", lit)
		for state in ["slider", "grabber_area", "grabber_area_highlight"]:
			var rail := StyleBoxFlat.new()
			rail.bg_color = Color("130d09") if state == "slider" else Color("ce9355")
			rail.border_color = Color("81532d")
			rail.set_border_width_all(1)
			rail.set_content_margin_all(3)
			rail.set_corner_radius_all(2)
			slider.add_theme_stylebox_override(state, rail)
		var focus := StyleBoxFlat.new()
		focus.draw_center = false
		focus.set_border_width_all(1)
		focus.border_color = GOLD
		slider.add_theme_stylebox_override("focus", focus)
		panel.add_child(slider)
		var amount := _label(panel, "%d%%" % slider.value, Rect2(488, y, 66, 36), 18, GOLD, HORIZONTAL_ALIGNMENT_RIGHT)
		slider.value_changed.connect(_volume.bind(bus))
		slider.value_changed.connect(func(value: float): amount.text = "%d%%" % value)
		y += 42
	_section(panel, 287, "ЭКРАН")
	_label(panel, "Полный экран", Rect2(46, 322, 190, 42), 19, BONE)
	var fullscreen := get_window().mode in [Window.MODE_FULLSCREEN, Window.MODE_EXCLUSIVE_FULLSCREEN]
	var screen := _action(panel, "Включён" if fullscreen else "Выключен", Rect2(352, 322, 202, 42))
	screen.name = "Fullscreen"
	screen.toggle_mode = true
	screen.button_pressed = fullscreen
	screen.toggled.connect(func(enabled: bool):
		screen.text = "Включён" if enabled else "Выключен"
		_fullscreen(enabled))
	_label(panel, "Размер текста", Rect2(46, 374, 190, 42), 19, BONE)
	var sample := _label(panel, "", Rect2(45, 426, 510, 27), 18, BONE, HORIZONTAL_ALIGNMENT_CENTER)
	sample.name = "TextSample"
	sample.clip_text = true
	var note := _label(panel, "", Rect2(45, 452, 367, 20), 15, GOLD)
	note.name = "SampleSize"
	var swap := Button.new()
	swap.name = "SwapSample"
	swap.flat = true
	swap.toggle_mode = true
	swap.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	swap.position = Vector2(414, 450)
	swap.size = Vector2(145, 23)
	swap.add_theme_font_override("font", TYPE.face(true))
	swap.add_theme_font_size_override("font_size", 15)
	for state in ["normal", "hover", "pressed", "hover_pressed"]:
		swap.add_theme_stylebox_override(state, StyleBoxEmpty.new())
		swap.add_theme_color_override("font_" + state + "_color", Color("fff3be") if "hover" in state else BONE)
	var refresh := _refresh_sample.bind(sample, note, swap)
	swap.pressed.connect(refresh)
	var sizes := ButtonGroup.new()
	for i in SCALES.size():
		var option := _action(panel, "%d%%" % SCALES[i], Rect2(244 + i * 106, 374, 98, 42))
		option.name = "Scale%d" % SCALES[i]
		option.toggle_mode = true
		option.button_group = sizes
		option.button_pressed = SCALES[i] == percent
		option.pressed.connect(_scale_selected.bind(i))
		option.pressed.connect(refresh)
	panel.add_child(swap)
	refresh.call()
	var done := _action(panel, "ГОТОВО", Rect2(188, 474, 224, 52), true)
	done.name = "Done"
	done.pressed.connect(dialog.hide)
	dialog.close_requested.connect(dialog.hide)
	dialog.window_input.connect(_escape)
	dialog.visibility_changed.connect(_closed.bind(button, shade))
	dialog.popup_centered(dialog.size)
	done.grab_focus()


func _escape(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		dialog.set_input_as_handled()
		dialog.hide()


func _closed(button: Button, shade: CanvasLayer) -> void:
	if dialog.visible:
		return
	if config.save(PATH) != OK:
		push_warning("Player settings could not be saved")
	shade.queue_free()
	dialog.queue_free()
	button.grab_focus.call_deferred()
