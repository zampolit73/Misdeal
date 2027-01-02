extends Control
## Presentation only. The full F6 deck resolves the event before preparing this player.
signal finished
const CHROME := preload("res://scripts/travel/travel_chrome.gd")
const FILM := preload("res://scripts/travel/act2_batch2_motion.gd")
const STORY := preload("res://resources/act2/southern_road_deck.json")
# Presentation-only action contacts, using existing Act I scene cue palette.
const ACTION_CUES := {
	"act2_silent_millstone": {
		"restore": [[4.45, "metal", -19.0, 0.9], [4.9, "creak", -20.0, 0.92]],
		"restore_iron": [[4.45, "metal", -19.0, 0.9], [4.9, "creak", -20.0, 0.92]],
	},
	"act2_fisher_smokehouse": {
		"boat": [[4.45, "creak", -23.0, 1.03], [7.6, "creak", -19.0, 0.88]],
	},
}

var stage: Node2D
var elapsed := 0.0
var completed := false
var caption := ""
var scene_title := ""
var text: Label
var travel_continuity := true
var _footstep: AudioStreamPlayer
var _last_contact := -1
var _previous_pose := -1
var _step_cooldown := 0.0
var step_cues := 0
var travel_action_audio := true
var action_cues: Array[Dictionary] = []
var _action_index := 0
var _action_track: Array = []
var _action_voice: AudioStreamPlayer

func prepare(id: String, roles: Array, outcome: String, summary: String, film_script: GDScript = FILM) -> bool:
	stage = film_script.new()
	add_child(stage)
	if not stage.configure_event(id, roles, outcome):
		stage.free()
		stage = null
		return false
	caption = summary
	for data in STORY.data:
		if data.id == id:
			scene_title = data.title
			break
	return true

func _ready() -> void:
	var controls := Control.new()
	controls.mouse_filter = Control.MOUSE_FILTER_IGNORE
	controls.size = Vector2(1280, 720)
	controls.z_index = 900
	add_child(controls)
	var chrome := CHROME.build(controls, "ЮЖНАЯ ДОРОГА", "", "", _finish)
	text = chrome.caption
	chrome.skip.name = "Continue"
	_update_copy()
	if travel_continuity:
		_prepare_continuity()
		_update_continuity(0.0)
	if travel_action_audio:
		_prepare_action_audio()

func _prepare_continuity() -> void:
	# Only reuse the already registered travel samples on known surfaces.
	var sample := ""
	match stage.event_id:
		"act2_silent_millstone": sample = "stone-step.ogg"
		"act2_fisher_smokehouse": sample = "wood-step.ogg"
	if not sample.is_empty():
		_footstep = AudioStreamPlayer.new()
		_footstep.stream = AudioStreamOggVorbis.load_from_file("res://assets/audio/act1/" + sample)
		_footstep.volume_db = -25.0
		add_child(_footstep)

func _prepare_action_audio() -> void:
	var outcomes: Dictionary = ACTION_CUES.get(stage.event_id, {})
	_action_track = outcomes.get(stage.action, [])
	_action_index = 0
	if _action_track.is_empty():
		return
	_action_voice = AudioStreamPlayer.new()
	_action_voice.bus = "Ambience"
	_action_voice.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(_action_voice)

func _update_action_audio() -> void:
	if not is_instance_valid(_action_voice) or completed:
		return
	while _action_index < _action_track.size() and elapsed >= float(_action_track[_action_index][0]):
		var entry: Array = _action_track[_action_index]
		_action_index += 1
		# Never pile up missed contact cues after a long frame.
		if elapsed - float(entry[0]) > 0.18:
			continue
		var sample := SoundDirector.act1_sample(str(entry[1]))
		if sample == null:
			continue
		_action_voice.stream = sample
		_action_voice.volume_db = float(entry[2])
		_action_voice.pitch_scale = float(entry[3])
		_action_voice.play()
		action_cues.append({"at":elapsed,"cue":entry[1],"contact":entry[0]})

func _stop_action_audio() -> void:
	if is_instance_valid(_action_voice):
		_action_voice.stop()
		_action_voice.stream = null

func _update_continuity(delta: float) -> void:
	# Darken the whole world, not the controls. No added hold or scene movement.
	var light := minf(smoothstep(0.0, 0.24, elapsed), 1.0 - smoothstep(FILM.FILM_END - 0.26, FILM.FILM_END, elapsed))
	stage.modulate = Color(light,light,light,1.0)
	_step_cooldown = maxf(0.0, _step_cooldown - delta)
	if not is_instance_valid(_footstep) or _footstep.stream == null or stage.roles.is_empty():
		return
	var role: String = stage.roles[0]
	var pose: Dictionary = stage.current_frame.get(role,{})
	var foot: Vector2 = pose.get("foot",Vector2.ZERO)
	if pose.get("clip","") != "walk" or stage.boarded.get(role,false) or foot.x < 0.0 or foot.x > 1280.0:
		_previous_pose = -1
		_last_contact = -1
		return
	var frame: int = pose.get("frame",-1)
	if frame != _previous_pose and frame in [0,3] and frame != _last_contact and _step_cooldown <= 0.0:
		_footstep.play()
		step_cues += 1
		_last_contact = frame
		_step_cooldown = 0.16
	_previous_pose = frame

func _update_copy() -> void:
	CHROME.set_caption(text, caption if elapsed >= FILM.IN_END else "Южная дорога · " + scene_title)

func _process(delta: float) -> void:
	if completed or not is_instance_valid(stage) or not stage.available:
		return
	elapsed = minf(elapsed + delta, FILM.FILM_END)
	stage.seek(elapsed)
	if travel_continuity:
		_update_continuity(delta)
	if travel_action_audio:
		_update_action_audio()
	_update_copy()
	if elapsed >= FILM.FILM_END:
		_finish()

func _finish() -> void:
	if completed:
		return
	completed = true
	_stop_action_audio()
	if is_instance_valid(_footstep):
		_footstep.stop()
	set_process(false)
	finished.emit()

func _exit_tree() -> void:
	_stop_action_audio()
	if is_instance_valid(_footstep):
		_footstep.stop()
		_footstep.stream = null

func _input(event: InputEvent) -> void:
	if not completed and event is InputEventKey and event.pressed and not event.echo and event.keycode in [KEY_SPACE, KEY_ENTER, KEY_KP_ENTER, KEY_ESCAPE]:
		get_viewport().set_input_as_handled()
		_finish()
