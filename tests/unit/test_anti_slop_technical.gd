extends GutTest

const EVENT := preload("res://scenes/event/act_choice.tscn")

func after_each() -> void:
	RunState.reset_run()

func test_event_reader_preserves_copy_and_never_pays_for_inspection() -> void:
	RunState.reset_run()
	RunState.choose_protagonist("knight")
	RunState.gold = 100
	RunState.active_card_id = "blood_ledger"
	var event := EVENT.instantiate()
	add_child_autofree(event)
	await get_tree().process_frame
	var card := event.get_node("Panel/Choices/ChoiceA") as Button
	var view: Node = null
	for child in event.get_children():
		if child.has_method("_open_reader") and child.has_method("_build_card"):
			view = child
	assert_not_null(view)
	assert_eq(card.tooltip_text, "")
	assert_false(card.accessibility_description.is_empty())
	var before := RunState.gold
	var key := InputEventKey.new()
	key.keycode = KEY_F
	key.pressed = true
	card.gui_input.emit(key)
	assert_not_null(view._active_reader)
	if not is_instance_valid(view._active_reader):
		return
	var body: RichTextLabel = view._active_reader.lore_body
	assert_eq(body.text, card.accessibility_description.trim_prefix(String(card.get_meta("event_action")) + "\n"))
	assert_eq(RunState.gold, before)
	assert_false(RunState.has_event_outcome("blood_ledger"))
	view._active_reader.close()
	await get_tree().process_frame
	assert_null(view._active_reader)
	assert_eq(RunState.gold, before)

func test_achievement_toast_waits_for_modal_and_preserves_remaining_time() -> void:
	var notice := preload("res://scripts/ui/achievement_notice.gd").new()
	add_child_autofree(notice)
	var blocker := ColorRect.new()
	add_child_autofree(blocker)
	blocker.add_to_group("achievement_notice_blocker")
	notice.enqueue(["first_victory"])
	assert_false(notice._panel.visible)
	assert_eq(notice._queue.size(),1)
	blocker.hide()
	notice._process(0.0)
	assert_true(notice._panel.visible)
	assert_eq(notice._queue.size(),0)
	assert_false(notice._timer.is_stopped())
	blocker.show()
	notice._process(0.0)
	assert_false(notice._panel.visible)
	assert_true(notice._timer.paused)
	blocker.hide()
	notice._process(0.0)
	assert_true(notice._panel.visible)
	assert_false(notice._timer.paused)
