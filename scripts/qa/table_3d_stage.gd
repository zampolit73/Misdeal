extends "res://scripts/qa/table_3d_hall.gd"
## The real Table owns every card, modal, button, sound and state change.
## Only the scenery is supplied here. No input or secondary offer loop.
func _build_cards() -> void:
	pass

func _build_overlay() -> void:
	pass

func _unhandled_input(_event: InputEvent) -> void:
	pass

func _pick_card(_screen: Vector2) -> int:
	return -1

func _ready() -> void:
	preview_body = true
	preview_head = true
	preview_fabric = true
	super._ready()
	set_process_unhandled_input(false)
	var table := get_parent()
	var index := 0
	for button: Button in table.offer_buttons:
		button.mouse_entered.connect(_look.bind(index))
		button.focus_entered.connect(_look.bind(index))
		button.mouse_exited.connect(_look.bind(-1))
		button.focus_exited.connect(_look.bind(-1))
		button.pressed.connect(_react.bind(button,index))
		index += 1

func _look(index: int) -> void:
	if selected == -1:
		inspected = index

func _react(button: Button, index: int) -> void:
	# Table's signal was connected first. A rejected or unsaved choice
	# must not trigger a dismissal.
	if RunState.active_card_id == button.get_meta("card_id","") and get_parent().selection_locked:
		selected = index
		gesture_age = 0.0
