extends Control
## Presentation adapter. No RunState calls: the caller already committed the event.
signal finished
const FILM := preload("res://scripts/travel/act2_batch1.gd")
const UI := preload("res://scripts/ui/misdeal_ui_kit.gd")

var stage: Node2D
var elapsed := 0.0
var completed := false
var paused := false
var caption := ""
var scene_title := ""
var controls: Control
var text: Label
var hold_at_end := false
var step: AudioStreamPlayer
var cue: AudioStreamPlayer
var last_step := -1

func prepare(id: String, roles: Array, choice: String, summary: String) -> bool:
	stage = FILM.new()
	add_child(stage)
	if not stage.configure_event(id,roles,choice):
		stage.free()
		stage = null
		return false
	caption = summary
	for data in preload("res://resources/act2/southern_road_deck.json").data:
		if data.id == id:
			scene_title = data.title
			break
	return true

func _ready() -> void:
	controls = Control.new()
	controls.mouse_filter = Control.MOUSE_FILTER_IGNORE
	controls.size = Vector2(1280,720)
	controls.z_index = 900
	add_child(controls)
	var strip := ColorRect.new()
	strip.position = Vector2(0,635)
	strip.size = Vector2(1280,85)
	strip.color = Color(0.04,0.027,0.018,0.88)
	strip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	controls.add_child(strip)
	text = Label.new()
	text.position = Vector2(35,645)
	text.size = Vector2(950,62)
	text.add_theme_font_size_override("font_size",20)
	text.add_theme_color_override("font_color",Color("f2dfbb"))
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text.mouse_filter = Control.MOUSE_FILTER_IGNORE
	controls.add_child(text)
	var skip := Button.new()
	skip.position = Vector2(1100,647)
	skip.size = Vector2(145,49)
	skip.text = "ДАЛЬШЕ"
	UI.apply_action_button(skip,UI.GOLD,true)
	controls.add_child(skip)
	skip.pressed.connect(_finish)
	step = _sound("stone-step.ogg",-23.0)
	cue = _sound("metal.ogg" if stage.event_id == FILM.EVENT_IDS[2] else "coins.ogg" if stage.action in ["guide","save_seed"] else "cloth-hit.ogg",-19.0)
	_update_copy()

func _sound(file: String, volume: float) -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	p.stream = AudioStreamOggVorbis.load_from_file("res://assets/audio/act1/"+file)
	p.volume_db = volume
	add_child(p)
	return p

func _update_copy() -> void:
	text.text = caption if elapsed >= FILM.EXCHANGE else "Южная дорога · " + scene_title

func _process(delta: float) -> void:
	if paused or completed or not is_instance_valid(stage) or not stage.available:
		return
	var before := elapsed
	elapsed = minf(elapsed+delta,FILM.LENGTH)
	stage.seek(elapsed)
	_update_copy()
	if before < FILM.EXCHANGE and elapsed >= FILM.EXCHANGE and cue.stream != null:
		cue.play()
	var leader: Dictionary = stage.current_frame[stage.roles[0]]
	var contact := int(leader.frame)/3
	if leader.clip == "walk" and contact != last_step:
		last_step = contact
		if step.stream != null:
			step.play()
	if elapsed >= FILM.LENGTH and not hold_at_end:
		_finish()

func set_paused(value: bool) -> void:
	paused = value
	for sound in [step,cue]:
		if is_instance_valid(sound):
			sound.stream_paused = value

func _finish() -> void:
	if completed:
		return
	completed = true
	for sound in [step,cue]:
		if is_instance_valid(sound):
			sound.stop()
	set_process(false)
	finished.emit()

func _exit_tree() -> void:
	for sound in [step,cue]:
		if is_instance_valid(sound):
			sound.stop()
			sound.stream = null
