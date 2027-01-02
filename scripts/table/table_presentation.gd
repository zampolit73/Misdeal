extends "res://scripts/table/table_scenery.gd"
## Local display preference, independent of run checkpoints and QA profiles.
const PREFS := "user://table_view.cfg"
var _switch: Button

func install(host: Control, is_menu: bool) -> void:
	name = "TablePresentation"
	menu_view = is_menu
	player_view = true
	host.add_child(self)
	call_deferred("_start")


func _start() -> void:
	var host := get_parent() as Control
	var expected := "res://scenes/main/main.tscn" if menu_view else "res://scenes/table/table.tscn"
	if host != get_tree().current_scene or host.scene_file_path != expected or get_tree().root.has_node("QAHubSession"):
		queue_free()
		return
	# Standalone --script capture drivers extend SceneTree and own their fixtures.
	# The stock player loop and the F5 smoke autoload use the normal SceneTree.
	if get_tree().get_script() != null:
		queue_free()
		return
	if not available():
		queue_free()
		return
	enabled = preferred()
	_mount(host)
	if menu_view:
		_switch = Button.new()
		_switch.name = "TableViewButton"
		_switch.position = Vector2(1092, 22)
		_switch.size = Vector2(164, 38)
		_switch.add_theme_font_override("font", host.get_node("Tagline").get_theme_font("font"))
		_switch.add_theme_font_size_override("font_size", 17)
		_switch.add_theme_color_override("font_color", Color("f0d5a4"))
		for state in ["normal", "hover", "pressed", "focus"]:
			var frame := StyleBoxFlat.new()
			frame.bg_color = Color("150f0ce6") if state == "normal" else Color("392417")
			frame.border_color = Color("926338") if state == "normal" else Color("e5bb7e")
			frame.set_border_width_all(1)
			frame.set_corner_radius_all(4)
			_switch.add_theme_stylebox_override(state, frame)
		_switch.pressed.connect(_toggle)
		host.add_child(_switch)
		_caption()


func _caption() -> void:
	if _switch != null:
		_switch.text = "Включить %s  ·  F4" % ("2D" if enabled else "3D")
		_switch.tooltip_text = "Сменить вид в меню и за столом. Выбор сохранится."


func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F4 and event.get_modifiers_mask() == 0:
		if is_instance_valid(table):
			get_viewport().set_input_as_handled()
			_toggle()


func _toggle() -> void:
	if table != get_tree().current_scene or SceneTransition._busy or get_tree().paused:
		return
	if table.has_node("SystemDialog") or (not menu_view and not table.can_open_table_modal()):
		return
	if enabled:
		_elapsed = table.get_node("DealerHall").night_clock
	enabled = not enabled
	_apply()
	_caption()
	remember(enabled)


static func available() -> bool:
	if DisplayServer.get_name() == "headless" or OS.get_cmdline_user_args().has("--table-2d"):
		return false
	for asset in ["body.glb", "folio_contact.bin"]:
		if not FileAccess.file_exists("res://assets/table_3d/runtime/" + asset):
			push_warning("Using 2D table, missing " + asset)
			return false
	return true


static func preferred() -> bool:
	var config := ConfigFile.new()
	if FileAccess.file_exists(PREFS) and config.load(PREFS) == OK:
		return config.get_value("table", "use_3d", true) != false
	return true


static func remember(use_3d: bool) -> void:
	var config := ConfigFile.new()
	config.set_value("table", "use_3d", use_3d)
	if config.save(PREFS) != OK:
		push_warning("Could not save table view preference")
