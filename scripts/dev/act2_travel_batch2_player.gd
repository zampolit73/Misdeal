extends Control
## Presentation only. The full F6 deck resolves the event before preparing this player.
signal finished
const FILM := preload("res://scripts/travel/act2_batch2_motion.gd")
const STORY := preload("res://resources/act2/southern_road_deck.json")
const UI := preload("res://scripts/ui/misdeal_ui_kit.gd")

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
	# Preserve the boat/action silhouette: only the bottom 64 px are covered.
	var strip := ColorRect.new()
	strip.position = Vector2(0, 656)
	strip.size = Vector2(1280, 64)
	strip.color = Color(0.04, 0.027, 0.018, 0.88)
	strip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	strip.z_index = 900
	add_child(strip)
	text = Label.new()
	text.position = Vector2(28, 4)
	text.size = Vector2(1040, 56)
	text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text.add_theme_font_size_override("font_size", 19)
	text.add_theme_color_override("font_color", Color("f2dfbb"))
	text.mouse_filter = Control.MOUSE_FILTER_IGNORE
	strip.add_child(text)
	var skip := Button.new()
	skip.name = "Continue"
	skip.position = Vector2(1100, 8)
	skip.size = Vector2(145, 48)
	skip.text = "ДАЛЬШЕ"
	UI.apply_action_button(skip, UI.GOLD, true)
	strip.add_child(skip)
	skip.pressed.connect(_finish)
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
