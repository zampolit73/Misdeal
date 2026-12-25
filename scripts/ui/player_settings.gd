extends Node
## Local comfort preferences are independent of run checkpoints.
const PATH := "user://misdeal_player.cfg"
const CHANNELS := {"Master":"Общая", "UI":"Интерфейс", "Combat":"Бой", "Ambience":"Окружение"}
const SCALES := [100, 110, 120]
var config := ConfigFile.new()
var defaults := {}
var percent := 100
var dialog: AcceptDialog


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
	var font := label.get_theme_font("font")
	var point := roundi(base * percent / 100.0)
	var width := -1.0 if label.autowrap_mode == TextServer.AUTOWRAP_OFF else label.size.x
	var copy := label.text.to_upper() if label.uppercase else label.text
	while point > base:
		var extent := font.get_multiline_string_size(copy, HORIZONTAL_ALIGNMENT_LEFT, width, point)
		if extent.x <= label.size.x and extent.y <= label.size.y:
			break
		point -= 1
	label.set_meta("comfort_base", base)
	label.set_meta("comfort_last", point)
	if current != point:
		label.add_theme_font_size_override("font_size", point)


func _scale_selected(index: int) -> void:
	percent = SCALES[index]
	config.set_value("view", "text", percent)
	for label in get_tree().root.find_children("*", "Label", true, false):
		_fit(weakref(label))


func mount(host: Control, at: Vector2) -> void:
	var button := Button.new()
	button.name = "SettingsButton"
	button.text = "Настройки"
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


func _open(button: Button) -> void:
	if is_instance_valid(dialog):
		return
	dialog = AcceptDialog.new()
	dialog.name = "PlayerOptions"
	dialog.title = "Настройки"
	dialog.exclusive = true
	dialog.process_mode = Node.PROCESS_MODE_ALWAYS
	dialog.ok_button_text = "Готово"
	button.add_child(dialog)
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override("separation", 14)
	dialog.add_child(rows)
	for bus in defaults:
		var row := HBoxContainer.new()
		rows.add_child(row)
		var title := Label.new()
		title.text = CHANNELS[bus]
		title.custom_minimum_size.x = 140
		row.add_child(title)
		var slider := HSlider.new()
		slider.name = bus
		slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		slider.value = _value(bus)
		row.add_child(slider)
		var amount := Label.new()
		amount.custom_minimum_size.x = 60
		amount.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		amount.text = "%d%%" % slider.value
		row.add_child(amount)
		slider.value_changed.connect(_volume.bind(bus))
		slider.value_changed.connect(func(value: float): amount.text = "%d%%" % value)
	var screen := CheckButton.new()
	screen.text = "Полный экран"
	screen.button_pressed = get_window().mode in [Window.MODE_FULLSCREEN, Window.MODE_EXCLUSIVE_FULLSCREEN]
	screen.toggled.connect(_fullscreen)
	rows.add_child(screen)
	var sizes := OptionButton.new()
	for scale_value in SCALES:
		sizes.add_item("Текст до %d%%" % scale_value)
	sizes.select(SCALES.find(percent))
	sizes.item_selected.connect(_scale_selected)
	rows.add_child(sizes)
	var note := Label.new()
	note.text = "Размер ограничен свободным местом в строке."
	rows.add_child(note)
	dialog.visibility_changed.connect(_closed.bind(button))
	dialog.popup_centered(Vector2i(500, 362))


func _closed(button: Button) -> void:
	if dialog.visible:
		return
	if config.save(PATH) != OK:
		push_warning("Player settings could not be saved")
	dialog.queue_free()
	button.grab_focus.call_deferred()
