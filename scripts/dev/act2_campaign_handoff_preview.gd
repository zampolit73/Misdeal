extends "res://scripts/dev/act2_gateway_completed_run.gd"
## F6 only: genuine finished checkpoint -> existing comic -> real Act II deck.
const ENTRY := preload("res://scripts/core/act2_campaign_entry.gd")
const DECK := preload("res://scenes/dev/act2_southern_road_deck.tscn")
const SAVE := preload("res://scripts/core/run_save_service.gd")
const MEMORY := preload("res://scripts/memory/memory_profile.gd")
const ARCHIVE := preload("res://scripts/core/wizard_archive.gd")
const SKIN := preload("res://scripts/ui/event_choice_skin.gd")

var route_seed := -1
var deck: Control
var continue_button: Button
var launching := false

func _ready() -> void:
	if not _entry_allowed():
		_show_error("Запустите переход отдельно через F6. Сохранение не изменено.")
		return
	var state := get_node_or_null("/root/RunState")
	if state == null:
		_show_error("RunState недоступен.")
		return
	# Read the actual completed slot even when F6 happens to have a fixture.
	var result := HANDOFF.read_completed_slot(state, checkpoint_path)
	if result.handoff.is_empty():
		_show_error(result.error)
		return
	var prepared := ENTRY.prepare(state, result.handoff.checkpoint)
	if not prepared.error.is_empty():
		_show_error(prepared.error)
		return
	handoff = prepared.handoff
	comic = COMIC.instantiate() as Control
	comic.configure_completion(handoff.presentation)
	add_child(comic)
	comic.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	if not comic.missing.is_empty():
		comic.queue_free()
		comic = null
		_show_error("Не готовы кадры перехода. Проверьте импорт проекта.")
		return
	continue_button = Button.new()
	continue_button.name = "ContinueToActII"
	continue_button.text = "НА ЮЖНУЮ ДОРОГУ"
	continue_button.position = Vector2(948, 505)
	continue_button.size = Vector2(292, 48)
	continue_button.add_theme_stylebox_override("normal", SKIN.plate_style())
	continue_button.add_theme_font_override("font", SKIN.serif())
	continue_button.add_theme_font_size_override("font_size", 19)
	continue_button.pressed.connect(continue_to_road)
	comic.stage.add_child(continue_button)
	continue_button.hide()

func _entry_allowed() -> bool:
	return _isolated()

func _configure_deck(_candidate: Control) -> void:
	pass

func _isolated() -> bool:
	return SAVE.instance().path.is_empty() and MEMORY.instance().path.is_empty() and ARCHIVE.instance().path.is_empty()

func _process(_delta: float) -> void:
	if not is_instance_valid(comic) or not is_instance_valid(continue_button):
		return
	var ready: bool = comic.frame_index == 4 and not comic.playing
	if ready != continue_button.visible:
		continue_button.visible = ready
		if ready:
			continue_button.grab_focus()

func continue_to_road() -> bool:
	if launching or is_instance_valid(deck) or not _entry_allowed() or not is_instance_valid(comic) or comic.frame_index != 4 or comic.playing:
		return false
	launching = true
	continue_button.disabled = true
	var candidate: Control = DECK.instantiate()
	_configure_deck(candidate)
	add_child(candidate)
	candidate.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	if not candidate.start_from_checkpoint(handoff.checkpoint, randi() if route_seed < 0 else route_seed):
		var reason: String = candidate.campaign_entry_error
		remove_child(candidate)
		candidate.queue_free()
		continue_button.disabled = false
		continue_button.tooltip_text = reason
		continue_button.text = "ПОВТОРИТЬ ПЕРЕХОД"
		launching = false
		return false
	deck = candidate
	remove_child(comic)
	comic.queue_free()
	comic = null
	continue_button = null
	launching = false
	return true

func _input(event: InputEvent) -> void:
	if is_instance_valid(comic):
		super._input(event)
