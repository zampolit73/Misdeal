extends Node
## F6 only. The QA session owns the separate save, memory and archive.
const SESSION := preload("res://scripts/dev/qa_hub_session.gd")
const BRIDGE := preload("res://scripts/qa/table_3d_session.gd")

func _ready() -> void:
	call_deferred("_start")

func _start() -> void:
	var session := SESSION.ensure(self)
	if not session.available:
		push_error("Cannot initialize isolated QA profile")
		get_tree().quit(1)
		return
	session.hidden_panel = true
	var bridge := BRIDGE.new()
	session.add_child(bridge)
	bridge.launch()
