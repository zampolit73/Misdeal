extends Node2D
## F6-only A/B viewer. Both variants replay the same authored V5 rescue.
const CURRENT := preload("res://scripts/travel/cinematic_v5/road_v5.gd")
const EXPERIMENT := preload("res://scripts/dev/travel_whispering_well_experiment.gd")
const CHROME := preload("res://scripts/travel/travel_chrome.gd")
const DURATION := 6.6
const SCENE_ID := "whispering_well"
const ACTION := "rescue_gold"
const PARTY := ["knight", "ranger", "mage"]
const TITLE := "Шепчущий колодец"
const NARRATION := "Монеты исчезают. Колодец отпускает мага."

var baseline: Node2D
var experiment: Node2D
var active_variant := "A"
var clock := 0.0
var paused := false
var finished := false
var ready_for_review := false
var chrome_layer: CanvasLayer
var fade_layer: CanvasLayer
var toolbar_layer: CanvasLayer
var fade: ColorRect
var a_button: Button
var b_button: Button
var play_button: Button
var time_label: Label


func _ready() -> void:
	baseline = CURRENT.new()
	baseline.name = "CurrentTravelV5"
	add_child(baseline)
	experiment = EXPERIMENT.new()
	experiment.name = "TravelExperiment01"
	add_child(experiment)
	var current_ok: bool = baseline.configure_scene(SCENE_ID, PARTY, ACTION, false, true)
	var experiment_ok: bool = experiment.configure_scene(SCENE_ID, PARTY, ACTION, false, true)
	if not current_ok or not experiment_ok:
		push_error("Travel Well A/B preview could not configure both films.")
		return
	ready_for_review = true
	_build_fade()
	_build_chrome()
	_build_toolbar()
	set_variant("A")
	sample(0.0)


func _build_fade() -> void:
	fade_layer = CanvasLayer.new()
	fade_layer.layer = 90
	add_child(fade_layer)
	fade = ColorRect.new()
	fade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fade.color = Color.BLACK
	fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fade_layer.add_child(fade)


func _build_chrome() -> void:
	chrome_layer = CanvasLayer.new()
	chrome_layer.layer = 100
	add_child(chrome_layer)
	CHROME.build(chrome_layer, TITLE, NARRATION, "", _finish)


func _build_toolbar() -> void:
	toolbar_layer = CanvasLayer.new()
	toolbar_layer.layer = 210
	add_child(toolbar_layer)
	var panel := ColorRect.new()
	panel.position = Vector2(360.0, 12.0)
	panel.size = Vector2(550.0, 54.0)
	panel.color = Color(0.018, 0.019, 0.022, 0.88)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	toolbar_layer.add_child(panel)
	a_button = _make_button("A · ТЕКУЩАЯ", Vector2(372, 22), Vector2(120, 34), func() -> void: set_variant("A"))
	b_button = _make_button("B · ЭКСПЕРИМЕНТ", Vector2(498, 22), Vector2(148, 34), func() -> void: set_variant("B"))
	play_button = _make_button("ПАУЗА", Vector2(652, 22), Vector2(78, 34), _toggle_pause)
	_make_button("СНАЧАЛА", Vector2(736, 22), Vector2(88, 34), _restart)
	time_label = Label.new()
	time_label.position = Vector2(830, 27)
	time_label.size = Vector2(72, 24)
	time_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	time_label.add_theme_color_override("font_color", Color("#ead5b5"))
	time_label.add_theme_font_size_override("font_size", 12)
	toolbar_layer.add_child(time_label)
	_update_toolbar()


func _make_button(label: String, at: Vector2, dimensions: Vector2, callback: Callable) -> Button:
	var button := Button.new()
	button.text = label
	button.position = at
	button.size = dimensions
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_font_size_override("font_size", 12)
	button.add_theme_color_override("font_color", Color("#ead5b5"))
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color("#211d19")
	normal.border_color = Color("#69583f")
	normal.set_border_width_all(1)
	normal.set_corner_radius_all(2)
	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = Color("#352a20")
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", hover)
	button.pressed.connect(callback)
	toolbar_layer.add_child(button)
	return button


func _style_variant(button: Button, selected: bool) -> void:
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#5a452e") if selected else Color("#211d19")
	style.border_color = Color("#c2a06a") if selected else Color("#69583f")
	style.set_border_width_all(1)
	style.set_corner_radius_all(2)
	button.add_theme_stylebox_override("normal", style)
	button.add_theme_stylebox_override("hover", style)
	button.add_theme_stylebox_override("pressed", style)


func set_variant(value: String) -> void:
	active_variant = "B" if value == "B" else "A"
	if is_instance_valid(baseline):
		baseline.visible = active_variant == "A"
		baseline.seek(clock)
	if is_instance_valid(experiment):
		experiment.visible = active_variant == "B"
		experiment.seek(clock)
	_update_toolbar()


func sample(time: float) -> void:
	clock = clampf(time, 0.0, DURATION)
	if is_instance_valid(baseline):
		baseline.seek(clock)
	if is_instance_valid(experiment):
		experiment.seek(clock)
	if is_instance_valid(fade):
		fade.color.a = 1.0 - smoothstep(0.0, 0.32, clock)
	if clock >= DURATION:
		finished = true
		paused = true
	_update_toolbar()


func _process(delta: float) -> void:
	if not ready_for_review or paused or finished:
		return
	sample(clock + delta)


func _toggle_pause() -> void:
	if finished:
		_restart()
		return
	paused = not paused
	_update_toolbar()


func _restart() -> void:
	clock = 0.0
	paused = false
	finished = false
	sample(0.0)


func _finish() -> void:
	finished = true
	paused = true
	sample(DURATION)


func _update_toolbar() -> void:
	if not is_instance_valid(a_button):
		return
	_style_variant(a_button, active_variant == "A")
	_style_variant(b_button, active_variant == "B")
	play_button.text = "ПУСК" if paused or finished else "ПАУЗА"
	time_label.text = "%.1f / %.1f" % [clock, DURATION]


func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	match event.keycode:
		KEY_A:
			set_variant("A")
		KEY_B:
			set_variant("B")
		KEY_SPACE, KEY_P:
			_toggle_pause()
		KEY_R:
			_restart()
		KEY_ESCAPE:
			_finish()
		KEY_H:
			toolbar_layer.visible = not toolbar_layer.visible
