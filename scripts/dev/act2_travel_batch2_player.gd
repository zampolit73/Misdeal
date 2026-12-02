extends Control
## Presentation only. The full F6 deck resolves the event before preparing this player.
signal finished
const FILM := preload("res://scripts/travel/act2_batch2_motion.gd")
const STORY := preload("res://resources/act2/southern_road_deck.json")

var stage: Node2D
var elapsed := 0.0
var completed := false
var caption := ""
var scene_title := ""
var text: Label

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
	var chrome := preload("res://scripts/travel/travel_chrome.gd").build(controls, "ЮЖНАЯ ДОРОГА", "", "", _finish)
	text = chrome.caption
	chrome.skip.name = "Continue"
	_update_copy()

func _update_copy() -> void:
	text.text = caption if elapsed >= FILM.IN_END else "Южная дорога · " + scene_title

func _process(delta: float) -> void:
	if completed or not is_instance_valid(stage) or not stage.available:
		return
	elapsed = minf(elapsed + delta, FILM.FILM_END)
	stage.seek(elapsed)
	_update_copy()
	if elapsed >= FILM.FILM_END:
		_finish()

func _finish() -> void:
	if completed:
		return
	completed = true
	set_process(false)
	finished.emit()

func _input(event: InputEvent) -> void:
	if not completed and event is InputEventKey and event.pressed and not event.echo and event.keycode in [KEY_SPACE, KEY_ENTER, KEY_KP_ENTER, KEY_ESCAPE]:
		get_viewport().set_input_as_handled()
		_finish()
