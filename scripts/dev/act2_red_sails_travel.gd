extends Control
## Reuses the project's original HD side actors and their authored walk cycle.

signal finished
const ACTORS := preload("res://scripts/travel/travel_actor_visuals.gd")
const DURATION := 4.0
const UI := preload("res://scripts/ui/misdeal_ui_kit.gd")
const MOTION := preload("res://scripts/travel/travel_v3_motion.gd")
const WALK_DISTANCE := 470.0

var plate: Texture2D
var party: Array[String] = []
var caption := ""
var actors: Array[AnimatedSprite2D] = []
var elapsed := 0.0
var completed := false

func _ready() -> void:
	var backdrop := TextureRect.new()
	backdrop.texture = plate
	backdrop.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(backdrop)
	for role in party:
		var frames := ACTORS.side_frames(role)
		if frames == null or not frames.has_animation("walk"):
			continue
		if role == "ranger":
			frames = ACTORS.without_ranger_floor_marker(frames)
		var actor := AnimatedSprite2D.new()
		actor.sprite_frames = frames
		actor.animation = "walk"
		actor.texture_filter = ACTORS.frame_filter(frames)
		actor.scale = Vector2.ONE * (82.0 / maxf(1.0, MOTION.walk_height(frames)))
		var soles: Array[float] = []
		for pose in frames.get_frame_count("walk"):
			var cel := ACTORS.logical_image(frames.get_frame_texture("walk", pose))
			soles.append(float(cel.get_used_rect().end.y))
		actor.set_meta("soles", soles)
		add_child(actor)
		actors.append(actor)
	_update_walk()
	var ink := Label.new()
	ink.text = caption
	ink.position = Vector2(45, 644)
	ink.add_theme_font_size_override("font_size", 22)
	ink.add_theme_color_override("font_color", Color("f4dfbf"))
	ink.add_theme_color_override("font_shadow_color", Color("1c1310"))
	ink.add_theme_constant_override("shadow_offset_y", 2)
	add_child(ink)
	var skip := Button.new()
	skip.text = "ДАЛЬШЕ"
	skip.position = Vector2(1090, 633)
	skip.size = Vector2(145, 52)
	add_child(skip)
	UI.apply_action_button(skip, UI.GOLD, true)
	skip.pressed.connect(_finish)

func _process(delta: float) -> void:
	elapsed = minf(elapsed + delta, DURATION)
	_update_walk()
	if elapsed >= DURATION:
		_finish()

func _update_walk() -> void:
	var distance := WALK_DISTANCE * elapsed / DURATION
	for index in actors.size():
		var actor := actors[index]
		var count := actor.sprite_frames.get_frame_count("walk")
		actor.frame = floori(distance / 16.0) % maxi(1, count)
		var foot := Vector2(270.0 - 78.0 * index + distance, 583.0 + index * 6.0)
		var sole: float = actor.get_meta("soles")[actor.frame]
		actor.position = foot - Vector2(0.0, (sole - 48.0) * actor.scale.y)

func _finish() -> void:
	if completed:
		return
	completed = true
	set_process(false)
	finished.emit()
