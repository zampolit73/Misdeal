extends Control
## Isolated F6 visual review. Never accesses RunState, route or saves.
const SOURCE := preload("res://assets/pixel/class_select/d281_clean_table_hd.webp")
const BACKGROUND := preload("res://assets/pixel/table/act2_roadside/roadside_background.webp")
const MATTE := preload("res://assets/pixel/table/act2_roadside/foreground_matte.svg")
const FOREGROUND_SHADER := preload("res://shaders/act2_roadside_foreground.gdshader")
const WIND_SHADER := preload("res://shaders/act2_roadside_wind.gdshader")

# Review defaults to the approved clean plate; the shared campaign table
# supplies the exact Act I deck/discard foreground without repainting it.
var foreground_texture: Texture2D = SOURCE
var elapsed: float = 0.0
var paused: bool = false
var motion_enabled: bool = true
var muted_palette: bool = true
var layer := 0 # 0 composite; 1 original source; 2 background; 3 matte.
var _wind: ShaderMaterial
var _front_material: ShaderMaterial
var _background: TextureRect
var _front: TextureRect
var _matte_debug: TextureRect
var _legend: Label

func _ready() -> void:
	_wind = ShaderMaterial.new()
	_wind.shader = WIND_SHADER
	_front_material = ShaderMaterial.new()
	_front_material.shader = FOREGROUND_SHADER
	_front_material.set_shader_parameter("source_matte", MATTE)
	_background = _make_layer("RoadsideBackground", BACKGROUND, _wind)
	_front = _make_layer("OriginalD281Foreground", foreground_texture, _front_material)
	_matte_debug = _make_layer("MatteDiagnostic", MATTE, null)
	_matte_debug.hide()
	_legend = Label.new()
	_legend.name = "ReviewLegend"
	_legend.position = Vector2(14, 692)
	_legend.add_theme_font_size_override("font_size", 15)
	_legend.add_theme_color_override("font_color", Color("f4e2bd"))
	_legend.add_theme_color_override("font_outline_color", Color("171315"))
	_legend.add_theme_constant_override("outline_size", 5)
	_legend.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_legend)
	_refresh()

func _make_layer(node_name: String, art: Texture2D, mat: ShaderMaterial) -> TextureRect:
	var rect := TextureRect.new()
	rect.name = node_name
	rect.texture = art
	rect.material = mat
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.stretch_mode = TextureRect.STRETCH_SCALE
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rect.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	add_child(rect)
	rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	return rect

func _process(delta: float) -> void:
	if not paused:
		elapsed = fmod(elapsed + delta, 3600.0)
		_wind.set_shader_parameter("elapsed", elapsed)

func set_review_layer(value: int) -> void:
	layer = clampi(value, 0, 3)
	_refresh()

func set_motion(value: bool) -> void:
	motion_enabled = value
	_refresh()

func set_muted_palette(value: bool) -> void:
	muted_palette = value
	_refresh()

func set_paused(value: bool) -> void:
	paused = value
	_refresh()

func restart_motion() -> void:
	elapsed = 0.0
	_wind.set_shader_parameter("elapsed", 0.0)
	_refresh()

func _refresh() -> void:
	_background.visible = layer == 0 or layer == 2
	_front.visible = layer == 0 or layer == 1
	_front.material = null if layer == 1 else _front_material
	_matte_debug.visible = layer == 3
	_wind.set_shader_parameter("backdrop_offset_px", 40.0 if layer == 0 else 0.0)
	_wind.set_shader_parameter("motion_strength", 1.0 if motion_enabled else 0.0)
	_wind.set_shader_parameter("muted_palette", muted_palette)
	var states := ["ACT II · composite", "ACT I · exact source", "ACT II · background", "Source matte"]
	_legend.text = "%s   |   1/2/3/4 layers   C color %s   M wind %s   P %s   R restart   H hide" % [states[layer], "muted" if muted_palette else "original", "on" if motion_enabled else "off", "paused" if paused else "pause"]

func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	match event.keycode:
		KEY_1: set_review_layer(0)
		KEY_2: set_review_layer(1)
		KEY_3: set_review_layer(2)
		KEY_4: set_review_layer(3)
		KEY_C: set_muted_palette(not muted_palette)
		KEY_M: set_motion(not motion_enabled)
		KEY_P: set_paused(not paused)
		KEY_R: restart_motion()
		KEY_H: _legend.visible = not _legend.visible
		_: return
	get_viewport().set_input_as_handled()
