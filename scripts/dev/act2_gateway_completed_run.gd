extends Control
## F6 entry for a real victorious save. No "demo" substitution, no writes.
const HANDOFF := preload("res://scripts/core/act2_gateway_handoff.gd")
const COMIC := preload("res://scenes/dev/act2_gateway_comic.tscn")
var checkpoint_path := HANDOFF.SLOT
var handoff: Dictionary = {}
var comic: Control
var error_label: Label

func _ready() -> void:
	# Prefer a real completed state if embedded in a victory review later;
	# launching F6 by itself uses the exact persisted player checkpoint.
	var state := get_node_or_null("/root/RunState")
	if state == null:
		_show_error("RunState недоступен.")
		return
	handoff = HANDOFF.from_state(state)
	if handoff.is_empty():
		var result := HANDOFF.read_completed_slot(state, checkpoint_path)
		handoff = result.handoff
		if handoff.is_empty():
			_show_error(result.error)
			return
	comic = COMIC.instantiate() as Control
	comic.configure_completion(handoff.presentation)
	add_child(comic)
	comic.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func _show_error(message: String) -> void:
	var center := CenterContainer.new()
	add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var column := VBoxContainer.new()
	column.custom_minimum_size.x = 800
	column.add_theme_constant_override("separation", 18)
	center.add_child(column)
	var title := Label.new()
	title.text = "ЗА ЮЖНЫЕ ВОРОТА"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_color_override("font_color", Color("ddbe85"))
	title.add_theme_font_size_override("font_size", 30)
	column.add_child(title)
	error_label = Label.new()
	error_label.text = message + "\n\nОткройте эту сцену после победы в I акте. Сохранение не изменено.\nДля тестовых вариантов: act2_gateway_comic.tscn (F6)."
	error_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	error_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	error_label.add_theme_font_size_override("font_size", 21)
	column.add_child(error_label)

func _input(event: InputEvent) -> void:
	# The production RunMenu also handles Escape; this isolated screen owns it.
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
		if is_instance_valid(comic):
			comic.playing = false
			comic.set_frame(4)
		get_viewport().set_input_as_handled()
