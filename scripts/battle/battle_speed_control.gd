extends CanvasLayer
## Only the three buttons consume input. The battlefield remains clickable.
const FONT := preload("res://assets/fonts/liberation/LiberationSerif-Bold.ttf")
const LABELS := ["1×", "1,5×", "2×"]
var buttons: Array[Button] = []

func setup(selected: int, choose: Callable) -> void:
	name = "BattleSpeed"
	layer = 8
	hide()
	var panel := PanelContainer.new()
	panel.name = "Tempo"
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(panel)
	panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	panel.offset_left = -159
	panel.offset_right = 159
	panel.offset_top = -80
	panel.offset_bottom = -24
	var frame := _box("181411", "957143", 2)
	frame.set_content_margin_all(5)
	frame.shadow_size = 4
	frame.shadow_color = Color(0, 0, 0, 0.6)
	panel.add_theme_stylebox_override("panel", frame)
	var row := HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation", 3)
	panel.add_child(row)
	var title := Label.new()
	title.text = "ТЕМП"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.custom_minimum_size.x = 72
	title.add_theme_font_override("font", FONT)
	title.add_theme_font_size_override("font_size", 16)
	title.add_theme_color_override("font_color", Color("dab885"))
	row.add_child(title)
	var group := ButtonGroup.new()
	for i in LABELS.size():
		var button := Button.new()
		button.text = LABELS[i]
		button.tooltip_text = "Сближение в обычном темпе. После первой атаки — " + LABELS[i]
		button.toggle_mode = true
		button.button_group = group
		button.button_pressed = i == selected
		button.custom_minimum_size = Vector2(75, 46)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		button.add_theme_font_override("font", FONT)
		button.add_theme_font_size_override("font_size", 23)
		button.add_theme_stylebox_override("normal", _box("302822", "70563a", 1))
		button.add_theme_stylebox_override("hover", _box("49392a", "d3a861", 1))
		button.add_theme_stylebox_override("pressed", _box("d5ac6e", "f4d69b", 2))
		button.add_theme_stylebox_override("hover_pressed", _box("e2bf81", "ffe4ab", 2))
		button.add_theme_stylebox_override("focus", _box("00000000", "fff1be", 2))
		for state in ["font_color", "font_hover_color", "font_focus_color"]:
			button.add_theme_color_override(state, Color("f6e4c1"))
		for state in ["font_pressed_color", "font_hover_pressed_color"]:
			button.add_theme_color_override(state, Color("25190f"))
		button.pressed.connect(choose.bind(i))
		buttons.append(button)
		row.add_child(button)

func _box(fill: String, edge: String, width: int) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = Color(fill)
	box.border_color = Color(edge)
	box.set_border_width_all(width)
	box.set_corner_radius_all(3)
	return box
