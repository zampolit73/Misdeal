extends SceneTree

var checks := 0
var failures := 0

func _initialize() -> void:
	call_deferred("_run")

func _check(condition: bool, description: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		push_error("UX04_FAIL: " + description)

func _capture(out: String, name: String) -> void:
	await RenderingServer.frame_post_draw
	_check(root.get_texture().get_image().save_png(out.path_join(name + ".png")) == OK, "capture " + name)

func _wait_scene(path: String) -> bool:
	var deadline := Time.get_ticks_msec() + 15000
	while Time.get_ticks_msec() < deadline:
		if is_instance_valid(current_scene) and current_scene.scene_file_path == path:
			await create_timer(1.1).timeout
			return true
		await process_frame
	return false

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 1 or not args[0].is_absolute_path():
		quit(1)
		return
	var out := args[0]
	DirAccess.make_dir_recursive_absolute(out)
	root.size = Vector2i(1280, 720)
	var state := root.get_node("RunState")
	state.call("reset_run")
	var select := load("res://scenes/class_select/class_select.tscn").instantiate() as Control
	root.add_child(select)
	current_scene = select
	await create_timer(0.6).timeout
	(select.get_node("Frame/Cards/Mage") as Button).pressed.emit()
	(select.get_node("Frame/ConfirmButton") as Button).pressed.emit()
	if not await _wait_scene("res://scenes/table/table.tscn"):
		push_error("UX04_FAIL: no Table")
		quit(1)
		return
	var table := current_scene as Control
	await create_timer(1.0).timeout
	var line := table.get_node("WizardLine") as Label
	var card_a := table.get_node("Cards/BonePatrolCard") as Button
	var card_b := table.get_node("Cards/GraveyardCard") as Button
	var hold_a := table.get_node("Cards/HoldAButton") as Button
	var hold_b := table.get_node("Cards/HoldBButton") as Button
	var offer_ids: Array = state.get("current_offer_ids").duplicate()
	var before: Array = state.get("rejected_card_ids").duplicate()
	_check(offer_ids.size() == 2 and state.get("cards_resolved") == 0, "actual first offer")
	_check(state.get("party_roles") == ["mage"], "solo Mage")
	_check(table.get("default_wizard_line") == "Одну карту проживёшь. Другую я сброшу. ПКМ — подробности.", "first instructions")
	_check(line.text == table.get("default_wizard_line"), "visible first instructions")
	_check(line.get_visible_line_count() == line.get_line_count(), "first line fits")
	_check(hold_a.tooltip_text.contains("выбрать другую") and hold_b.tooltip_text == hold_a.tooltip_text, "hold guidance")
	var spread_tip := (table.get_node("FateSpreadButton") as Button).tooltip_text
	_check(spread_tip.contains("0 / 12") and spread_tip.contains("XIII") and spread_tip.contains("R  ·  Открыть расклад"), "Fate guidance")
	_check((table.get_node("SquadButton") as Button).tooltip_text.contains("здоровье"), "Squad guidance")
	_check((table.get_node("ArchiveGrimoire") as Button).tooltip_text.contains("записи партий"), "Archive guidance")
	_check((table.get_node("MemoryTable/MemoryWindow") as Button).tooltip_text.contains("фрагменты"), "Memory guidance")
	await _capture(out, "first_deal")
	card_a.emit_signal("inspect_requested")
	await create_timer(0.45).timeout
	_check(table.call("has_table_modal"), "actual read-only card reader")
	_check(state.get("current_offer_ids") == offer_ids and state.get("rejected_card_ids") == before and state.get("active_card_id") == "", "inspection does not choose")
	await _capture(out, "reader")
	table.call("close_table_modal")
	await create_timer(0.45).timeout
	_check(not table.call("has_table_modal"), "reader closes")
	_check(line.text == table.get("default_wizard_line"), "instructions restored")
	hold_a.pressed.emit()
	await create_timer(1.0).timeout
	_check(state.get("held_card_id") == offer_ids[0] and state.get("fate_hold_used"), "real hold")
	_check(state.get("current_offer_ids") == offer_ids and state.get("rejected_card_ids") == before and state.get("active_card_id") == "", "hold does not choose")
	var held = state.call("get_card", offer_ids[0])
	var consequence := "Выбирай другую" if held.resolution_type == "combat" else "Обязательный бой придётся переждать"
	_check(line.text.contains("через две раздачи") and line.text.contains(consequence) and line.text == table.get("default_wizard_line"), "held guidance replaces first instructions")
	_check(line.get_visible_line_count() == line.get_line_count(), "held line fits")
	_check(hold_a.disabled and not hold_b.visible, "hold once")
	await _capture(out, "held")
	card_b.mouse_entered.emit()
	card_b.mouse_exited.emit()
	_check(line.text == table.get("default_wizard_line"), "held guidance restored after preview")
	var chosen = state.call("get_card", offer_ids[1])
	var target: String = "res://scenes/battle/battle.tscn" if chosen.resolution_type == "combat" else chosen.target_path
	card_b.pressed.emit()
	if not await _wait_scene(target):
		push_error("UX04_FAIL: no actual chosen scene")
		quit(1)
		return
	_check(state.get("active_card_id") == offer_ids[1] and state.get("held_card_id") == offer_ids[0], "choose other, preserve held card")
	_check(not state.get("rejected_card_ids").has(offer_ids[0]), "held card not discarded")
	await _capture(out, "chosen_scene")
	# Leave frame_post_draw before releasing the last card touch and scene audio.
	await process_frame
	current_scene.process_mode = Node.PROCESS_MODE_DISABLED
	var voices: Array[AudioStreamPlayer] = []
	voices.assign(current_scene.find_children("*", "AudioStreamPlayer", true, false))
	await root.get_node("SoundDirector").release_for_exit(voices)
	unload_current_scene()
	await process_frame
	await process_frame
	print("UX04_RESULT: %d/%d checks, %d failures" % [checks - failures, checks, failures])
	quit(0 if failures == 0 else 1)
