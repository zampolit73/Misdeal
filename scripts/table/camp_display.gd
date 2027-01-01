extends Node
## Presentation for one stop in the existing hall. The panel applies the action
## and commits the save before starting the receipt animation.
signal closed(summary: String)

const VIEW := preload("res://scripts/table/camp_on_table.gd")
const QUOTES := preload("res://scripts/table/embers_data.gd")
const RELIEF := preload("res://scripts/table/camp_relief.gd")
const TYPE := preload("res://scripts/ui/misdeal_typography.gd")

var view := VIEW.new()
var pieces := RELIEF.new()
var _hall: Node3D
var _hidden: Array[Node] = []
var _paused_nodes := {}
var _age := 0.0
var _since := -1.0
var _lean := 0.0
var _seat: Transform3D


func install(panel: Control, hall: Node3D, title: String) -> Control:
	name = "CampDisplay"
	_hall = hall
	process_priority = 15 # Run after the seated camera and dealer.
	var table := panel.get_parent()
	for child in table.get_children():
		if child is CanvasItem and child != panel and child.visible:
			_hidden.append(child)
			child.hide()
	for child in hall.get_children():
		if child is Node2D or child.name == "FateCircle":
			if child.visible:
				_hidden.append(child)
				child.hide()
			_paused_nodes[child] = child.process_mode
			child.process_mode = Node.PROCESS_MODE_DISABLED
	panel.add_child(view)
	view.build(title, QUOTES.quote(), TYPE.face(), TYPE.face(true))
	view.modulate.a = 0.0
	hall.add_child(pieces)
	pieces.build()
	return view


func confirm(summary: String) -> void:
	view.receipt = summary
	_since = 0.0
	if _hall.body_study != null:
		_hall.body_study.react_to("respect")


func _input(event: InputEvent) -> void:
	# An extra press can shorten the receipt, never commit another choice.
	if _since < 0.35 or _since >= 1.55:
		return
	if event.is_action_pressed("ui_accept") or (event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed):
		_since = 1.55
		get_viewport().set_input_as_handled()


func _process(dt: float) -> void:
	_age += dt
	if _since >= 0.0:
		_since += dt
	var exit_t := smoothstep(1.55, 2.48, _since)
	var reveal := smoothstep(0.12, 1.38, _age) * (1.0 - exit_t)
	var heat := view.heat
	pieces.update_scene(_age, heat, reveal, _since)
	_lean = lerpf(_lean, heat.z - heat.x, 1.0 - exp(-dt * 4.1))
	# The parent computes the native seated transform anew each frame.
	var lens: Camera3D = _hall.camera
	_seat = lens.transform
	var blend := smoothstep(0.12, 1.42, _age) * (1.0 - exit_t)
	var target := Transform3D(Basis.IDENTITY, Vector3(0.075 * _lean, 4.01, 7.79))
	target = target.looking_at(Vector3(0.09 * _lean, 1.35, -0.40))
	lens.transform = _seat.interpolate_with(target, blend)
	view.modulate.a = smoothstep(0.06, 0.43, _age) * (1.0 - smoothstep(1.52, 2.13, _since))
	if _since >= 2.5:
		_finish()


func _finish() -> void:
	set_process(false)
	_hall.camera.transform = _seat
	pieces.hide()
	pieces.queue_free()
	view.hide()
	for child in _hidden:
		if is_instance_valid(child):
			child.show()
	for child in _paused_nodes:
		if is_instance_valid(child):
			child.process_mode = _paused_nodes[child]
	closed.emit(view.receipt)
