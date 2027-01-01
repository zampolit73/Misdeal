extends Control
const PROFILE := preload("res://scripts/memory/memory_profile.gd")
const VIEWER := preload("res://scripts/memory/memory_viewer.gd")
const NAVIGATION := preload("res://scripts/table/table_navigation_v5.gd")
const GLASS := preload("res://assets/story/a1v2/approved_vitrazh_memory.png")
const REGIONS := preload("res://assets/story/a1v2/regions.png")
const LIGHT := preload("res://scripts/memory/memory_light.gdshader")
const MEMORY_HINT := "Память: найденные фрагменты прошлого · M"
var viewer: Control
var button: Button
var _glass: TextureRect
var _light := ShaderMaterial.new()
var _profile := PROFILE.instance()
var _displayed_count := -1
var _displayed_pending := 0
var _pulse: Tween

func _ready() -> void:
	name = "MemoryTable"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	button = Button.new()
	button.name = "MemoryWindow"
	button.pressed.connect(open_viewer)
	add_child(button)
	NAVIGATION.apply(button, "memory")
	button.tooltip_text = MEMORY_HINT
	_glass = button.get_node("GlassLight")
	_mount_miniature()
	_refresh_progress()
	# Narrow architectural glints, confined to background beside the hood.
	for x in [310,950]:
		var aperture := Control.new()
		aperture.position = Vector2(x,140)
		aperture.size = Vector2(14,105)
		aperture.clip_contents = true
		aperture.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(aperture)
		var strip := TextureRect.new()
		strip.position = Vector2(0 if x == 310 else -236,-50)
		strip.size = Vector2(250,312.4)
		strip.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		strip.texture = GLASS
		var strength: float = 0.08 + 0.22*_profile.unlocked.size()/24.0
		strip.modulate = Color(0.3,0.3,0.3,strength)
		strip.mouse_filter = Control.MOUSE_FILTER_IGNORE
		aperture.add_child(strip)


func _mount_miniature() -> void:
	# Coordinates follow the painted opening in the 322 x 260 table prop.
	# Leave its stone trim, focus highlight and live caption uncovered.
	var inset := Rect2(72, 8, 195, 182)
	var unit := _glass.size / _glass.texture.get_size()
	_light.shader = LIGHT
	_light.set_shader_parameter("regions", ImageTexture.create_from_image(REGIONS.get_image()))
	_light.set_shader_parameter("miniature", true)
	_light.set_shader_parameter("aperture", _glass.texture)
	_glass.position = inset.position * unit
	_glass.size = inset.size * unit
	_glass.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_glass.texture = GLASS
	_glass.material = _light


func _process(_delta: float) -> void:
	if _displayed_count != _profile.unlocked.size() or _displayed_pending != _profile.pending:
		_refresh_progress()


func _refresh_progress() -> void:
	_displayed_count = _profile.unlocked.size()
	_displayed_pending = _profile.pending
	var mask := 0
	for id in _profile.unlocked:
		mask |= 1 << (int(id.trim_prefix("SG")) - 1)
	_light.set_shader_parameter("unlocked_mask", mask)
	var caption := NAVIGATION.LAYOUT.data.objects.memory.label as String
	var label := button.get_node("Caption") as Label
	label.text = caption.replace("{found}", str(_displayed_count))
	button.accessibility_name = label.text
	if _pulse != null:
		_pulse.kill()
	_glass.modulate = Color.WHITE
	button.tooltip_text = MEMORY_HINT
	if _profile.pending > 0:
		button.tooltip_text = "Открыто новое воспоминание"
		_pulse = create_tween()
		_pulse.tween_property(_glass, "modulate", Color(1.30, 1.15, 1.0), 0.13)
		_pulse.tween_property(_glass, "modulate", Color.WHITE, 0.69)


func open_viewer() -> void:
	var table := get_parent()
	if not table.can_open_table_modal():
		return
	var reader := VIEWER.new()
	reader.set_meta("from_table", true)
	# The table may be replaced between discovering a pane and opening it.
	# Consume only the live notification, never touch the saved collection.
	if _profile.pending > 0 and not _profile.unlocked.is_empty():
		reader.initial_fragment_id = _profile.unlocked.back()
		reader.discoveries.assign(_profile.unlocked.slice(maxi(0,_profile.unlocked.size()-_profile.pending)))
		_profile.pending = 0
		_refresh_progress()
	viewer = reader
	table.mount_table_modal(viewer, button)
	_zoom_from_table(reader.art)


func _zoom_from_table(art: Control) -> void:
	# The full-screen modal owns input immediately, including Escape during
	# the transition. Closing the modal also cancels its tween.
	var frame := art.get_parent() as Control
	var start := frame.get_global_transform().affine_inverse() * _glass.get_global_rect()
	var finish := art.position
	art.position = start.position
	art.scale = start.size / art.size
	viewer.modulate.a = 0.0
	var zoom := viewer.create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
	zoom.tween_property(viewer, "modulate:a", 1.0, 0.34)
	zoom.tween_property(art, "position", finish, 0.40).set_ease(Tween.EASE_OUT)
	zoom.tween_property(art, "scale", Vector2.ONE, 0.40).set_ease(Tween.EASE_OUT)


func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_M:
		open_viewer()
		get_viewport().set_input_as_handled()
