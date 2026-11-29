extends Control
## F6-only: real production Fate Spread scene, an alternative window material.
## No RunState writes, save access, fake card nodes or changes to game routes.
const SPREAD := preload("res://scenes/table/fate_spread_overlay.tscn")
const WINDOW_SHADER := preload("res://shaders/act2_fate_roadside_window.gdshader")
const WINDOW_MATTE := preload("res://assets/pixel/table/act2_roadside/fate_window_matte.svg")
const ROADSIDE := preload("res://assets/pixel/table/act2_roadside/roadside_background.webp")

var roadside_enabled := true
var _spread: Control
var _window: TextureRect
var _material: ShaderMaterial
var _legend: Label

func _ready() -> void:
	_material = ShaderMaterial.new()
	_material.shader = WINDOW_SHADER
	_material.set_shader_parameter("window_matte", WINDOW_MATTE)
	_material.set_shader_parameter("roadside", ROADSIDE)

	_legend = Label.new()
	_legend.name = "ReviewLegend"
	_legend.position = Vector2(10, 696)
	_legend.z_index = 4095
	_legend.add_theme_font_size_override("font_size", 14)
	_legend.add_theme_color_override("font_color", Color("f4e2bd"))
	_legend.add_theme_color_override("font_outline_color", Color("171315"))
	_legend.add_theme_constant_override("outline_size", 5)
	_legend.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_open_spread()
	add_child(_legend)
	_refresh()

func _open_spread() -> void:
	if is_instance_valid(_spread) and not _spread.is_queued_for_deletion():
		return
	_spread = SPREAD.instantiate() as Control
	add_child(_spread)
	move_child(_spread, 0)
	_window = _spread.get_node("Frame/ApprovedBackdrop") as TextureRect
	_spread.connect("closed", _on_spread_closed)
	_refresh()

func _on_spread_closed() -> void:
	_spread = null
	_window = null
	_refresh()

func set_roadside_enabled(value: bool) -> void:
	roadside_enabled = value
	_refresh()

func _refresh() -> void:
	if is_instance_valid(_window):
		_window.material = _material if roadside_enabled else null
	if is_instance_valid(_legend):
		_legend.text = "F6 · %s  |  C сравнить I / II   R закрыть/открыть   H скрыть   |  Карты I акта: проверка фона" % ("Южная дорога" if roadside_enabled else "Замок")

func _input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	match event.keycode:
		KEY_C: set_roadside_enabled(not roadside_enabled)
		KEY_H: _legend.visible = not _legend.visible
		KEY_R:
			if is_instance_valid(_spread):
				return # Production overlay handles R and its own close animation.
			_open_spread()
		_: return
	get_viewport().set_input_as_handled()
