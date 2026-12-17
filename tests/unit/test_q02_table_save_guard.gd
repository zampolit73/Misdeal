extends GutTest

const SAVE := preload("res://scripts/core/run_save_service.gd")
const MEMORY := preload("res://scripts/memory/memory_profile.gd")
const ARCHIVE := preload("res://scripts/core/wizard_archive.gd")
const TABLE := preload("res://scenes/table/table.tscn")
var service: RefCounted
var old_save: RefCounted
var old_memory: RefCounted
var old_archive: RefCounted
var slot_path := ""

func before_each() -> void:
	old_save = SAVE.shared
	old_memory = MEMORY.shared
	old_archive = ARCHIVE.shared
	service = SAVE.new()
	SAVE.shared = service
	MEMORY.shared = MEMORY.new()
	ARCHIVE.shared = ARCHIVE.new()
	RunState.reset_run()
	RunState.choose_protagonist("knight")
	# Use the real offer controls with a fixed, valid opening pair.
	RunState.current_offer_ids.assign(["debtor_bones", "ash_rest"])
	RunState.wizard_meddling_slots.clear()
	RunState.wizard_wager_slots.clear()
	RunState.wizard_mark_slots.clear()
	RunState.wizard_mark_card_id = "debtor_bones"
	slot_path = "user://q02_table_save_%d.json" % Time.get_ticks_usec()
	service.path = slot_path

func after_each() -> void:
	for suffix in ["", ".tmp", ".bak"]:
		if FileAccess.file_exists(slot_path + suffix) or DirAccess.dir_exists_absolute(slot_path + suffix):
			DirAccess.remove_absolute(slot_path + suffix)
	service.path = ""
	RunState.reset_run()
	SAVE.shared = old_save
	MEMORY.shared = old_memory
	ARCHIVE.shared = old_archive

func test_failed_prechoice_save_preserves_table_then_accepts_once_on_retry() -> void:
	var table := TABLE.instantiate()
	add_child_autofree(table)
	await get_tree().create_timer(1.5).timeout
	var button: Button = table.get_node("Cards/BonePatrolCard")
	assert_true(table.can_open_table_modal(), "Real Table is ready")
	assert_false(button.disabled)
	assert_eq(button.get_meta("card_id"), "debtor_bones")
	assert_true(service.write_slot(RunState), "Initial disposable checkpoint")
	var before: Dictionary = service.snapshot(RunState).state
	var disk_before: PackedByteArray = FileAccess.get_file_as_bytes(slot_path)
	var mark_reward: int = RunState.get_wizard_mark_gold_reward()
	assert_gt(mark_reward, 0)
	assert_eq(DirAccess.make_dir_absolute(slot_path + ".tmp"), OK, "Force real temp file open failure")
	seed(27182)
	var expected_rng := randi()
	seed(27182)
	button.pressed.emit()
	assert_eq(randi(), expected_rng, "Failure consumes no global RNG")
	assert_eq(service.snapshot(RunState).state, before, "All persisted fields unchanged")
	assert_eq(FileAccess.get_file_as_bytes(slot_path), disk_before)
	assert_false(RunState.has_active_card())
	assert_true(table.can_open_table_modal())
	assert_false(button.disabled)
	assert_true(table.wizard_line.text.contains("Карта не выбрана"))
	table.call("_preview_card", RunState.get_card("ash_rest"))
	assert_true(table.wizard_line.text.contains("Карта не выбрана"), "Hover must not erase error")
	table.call("_restore_wizard_line")
	assert_true(table.wizard_line.text.contains("Карта не выбрана"), "Mouse exit must not erase error")
	button.pressed.emit()
	assert_eq(service.snapshot(RunState).state, before, "Repeated failure cannot award or reject twice")
	assert_eq(DirAccess.remove_absolute(slot_path + ".tmp"), OK)
	button.pressed.emit()
	# The real handler commits synchronously before awaiting card animation.
	# Do not advance into a different scene; full campaign CI covers navigation.
	assert_eq(RunState.active_card_id, "debtor_bones")
	assert_eq(RunState.gold, before.gold + mark_reward, "Mark payment exactly once")
	assert_eq(RunState.rejected_card_ids.count("ash_rest"), before.rejected_card_ids.count("ash_rest") + 1)
	assert_true(table.selection_locked)
	assert_true(button.disabled)
	assert_eq(service.read_slot(RunState).state, before, "Pre-choice restart checkpoint remains intact")
	button.pressed.emit()
	assert_eq(RunState.gold, before.gold + mark_reward, "Double click cannot award again")
	table.queue_free()
	await get_tree().process_frame


func test_ux09_reward_feedback_survives_card_preview_and_refresh() -> void:
	RunState.cards_resolved = 1
	RunState.wizard_mark_card_id = ""
	var feedback := "Стеклянное сердце · Маг: урон 20 → 33"
	RunState.set_meta("build_feedback", feedback)
	var before: Dictionary = service.snapshot(RunState).state
	var table := TABLE.instantiate()
	add_child_autofree(table)
	await get_tree().create_timer(1.5).timeout
	assert_true(table.can_open_table_modal())
	assert_eq(table.default_wizard_line, feedback)
	assert_eq(table.wizard_line.text, feedback)
	assert_false(RunState.has_meta("build_feedback"))
	assert_string_contains(table.squad_button.tooltip_text, feedback)
	table.call("_preview_card", RunState.get_card("ash_rest"))
	assert_ne(table.wizard_line.text, feedback)
	table.call("_restore_wizard_line")
	assert_eq(table.wizard_line.text, feedback)
	assert_eq(table.wizard_line.tooltip_text, feedback)
	table.call("_refresh_table", false)
	assert_eq(table.wizard_line.text, feedback)
	assert_eq(service.snapshot(RunState).state, before, "presentation does not change saved fields")
	RunState.wizard_debt_active = true
	table.call("_refresh_table", false)
	assert_string_contains(table.wizard_line.text, "долг")
	assert_string_contains(table.squad_button.tooltip_text, feedback, "reward remains available without hiding debt")
	print("UX09_RETURN_FEEDBACK_CHECKED")

func test_hold_return_and_wizard_swap_share_one_deal_after_continue() -> void:
	# Both actions fall on X. The mandatory IX battle has already postponed the Altar.
	seed(32312)
	RunState.wizard_mark_card_id = ""
	RunState.cards_resolved = 9
	RunState.mark_fate_milestone_shown(8)
	RunState.forced_combat_slots[2] = 0
	RunState.current_offer_ids.clear()
	RunState.remaining_card_ids.erase("black_altar")
	RunState.fate_hold_used = true
	RunState.held_card_id = "black_altar"
	RunState.held_card_return_at = 9
	RunState.wizard_meddling_slots.assign([9])
	var offers := RunState.get_offer_cards()
	assert_eq(offers.size(), 2)
	assert_eq(offers[0].card_id, "black_altar")
	assert_eq(RunState.get_pending_wizard_meddling_index(), 1)
	var replacement := RunState.wizard_meddling_replacement_id
	assert_eq(RunState.wizard_memory_pending_event, "held_card_return")
	var table := TABLE.instantiate()
	add_child_autofree(table)
	await get_tree().create_timer(2.2).timeout
	assert_true(table.can_open_table_modal())
	assert_eq(RunState.current_offer_ids, ["black_altar", replacement])
	assert_eq(table.offer_buttons[1].get_meta("card_id"), replacement)
	assert_string_contains(table.default_wizard_line, "ЧЁРНЫЙ АЛТАРЬ")
	assert_string_contains(table.default_wizard_line, "подменил")
	table.call("_preview_card", RunState.get_card(replacement))
	table.call("_restore_wizard_line")
	assert_eq(table.wizard_line.text, table.default_wizard_line)
	assert_eq(RunState.wizard_memory_pending_event, "")
	assert_eq(RunState.wizard_memory_pending_detail, "")
	assert_true(service.write_slot(RunState))
	var slot: Dictionary = service.read_slot(RunState)
	table.queue_free()
	await get_tree().process_frame
	RunState.reset_run()
	assert_eq(service.continue_scene(RunState, slot), SAVE.TABLE)
	assert_eq(RunState.get_wizard_memory_count("held_card_return"), 1)
	assert_eq(RunState.consume_wizard_memory_line(), "")
	assert_false(RunState.has_pending_wizard_meddling())
	assert_eq(RunState.current_offer_ids, ["black_altar", replacement])

func test_held_return_with_mark_keeps_terms_and_focus_after_continue(mark_index = use_parameters([0, 1])) -> void:
	seed(32428)
	RunState.cards_resolved = 2
	RunState.current_offer_ids.clear()
	RunState.forced_combat_slots[0] = 1
	RunState.wizard_mark_card_id = ""
	RunState.fate_hold_used = true
	RunState.remaining_card_ids.erase("whispering_well")
	RunState.held_card_id = "whispering_well"
	RunState.held_card_return_at = 2
	var offers := RunState.get_offer_cards()
	assert_eq(offers[0].card_id, "whispering_well")
	RunState.wizard_mark_card_id = offers[mark_index].card_id
	var marked_id := RunState.wizard_mark_card_id
	var hand := RunState.current_offer_ids.duplicate()
	for restored in [false, true]:
		var table := TABLE.instantiate()
		add_child_autofree(table)
		await get_tree().create_timer(1.5).timeout
		assert_true(table.can_open_table_modal())
		var line: String = table.default_wizard_line
		assert_eq(line.contains("ШЕПЧУЩИЙ КОЛОДЕЦ"), not restored)
		if not restored:
			assert_string_contains(line, "со своей печатью" if mark_index == 0 else "соседн")
		assert_eq(RunState.wizard_memory_pending_event, "")
		assert_eq(RunState.get_wizard_memory_count("held_card_return"), 1)
		assert_eq(RunState.current_offer_ids, hand)
		assert_eq(RunState.wizard_mark_card_id, marked_id)
		var marked: Button = table.offer_buttons[mark_index]
		var other: Button = table.offer_buttons[1 - mark_index]
		assert_true(marked.get_node("Mark").visible)
		assert_false(other.get_node("Mark").visible)
		var before: Dictionary = service.snapshot(RunState).state
		marked.grab_focus()
		var terms: String = table.wizard_line.text
		assert_string_contains(terms, "+20 золота")
		assert_string_contains(terms, "+15%")
		table._on_offer_button_mouse_entered(other)
		assert_eq(table.wizard_line.text, offers[1 - mark_index].wizard_line)
		table._on_offer_button_mouse_exited(other)
		assert_eq(table.wizard_line.text, terms)
		other.grab_focus()
		assert_eq(table.wizard_line.text, line)
		table._on_offer_button_mouse_entered(marked)
		assert_eq(table.wizard_line.text, terms)
		table._on_offer_button_mouse_exited(marked)
		assert_eq(table.wizard_line.text, line)
		assert_eq(service.snapshot(RunState).state, before)
		assert_true(service.write_slot(RunState))
		var slot: Dictionary = service.read_slot(RunState)
		table.queue_free()
		await get_tree().process_frame
		if not restored:
			RunState.reset_run()
			assert_eq(service.continue_scene(RunState, slot), SAVE.TABLE)

func test_holding_mark_declines_once_and_preserves_partner(prior = use_parameters([0, 1])) -> void:
	RunState.cards_resolved = 2
	RunState.defiance_refusal_count = prior
	var marked := RunState.wizard_mark_card_id
	var partner := RunState.current_offer_ids[1]
	var gold := RunState.gold
	var table := TABLE.instantiate()
	add_child_autofree(table)
	await get_tree().create_timer(1.5).timeout
	var hold: Button = table.hold_a_button
	var before: Dictionary = service.snapshot(RunState).state
	hold.mouse_entered.emit()
	var preview: String = table.wizard_line.text
	assert_string_contains(preview, "Неповиновение" if prior == 1 else "сниму печать")
	hold.mouse_exited.emit()
	assert_eq(table.wizard_line.text, table.default_wizard_line)
	hold.grab_focus()
	assert_eq(table.wizard_line.text, preview)
	assert_eq(service.snapshot(RunState).state, before)
	hold.pressed.emit()
	hold.pressed.emit()
	await get_tree().create_timer(1.2).timeout
	assert_eq(get_viewport().gui_get_focus_owner(), table.offer_b_button)
	assert_eq(RunState.held_card_id, marked)
	assert_false(table.offer_a_button.get_node("Mark").visible)
	assert_string_contains(table.wizard_line.text, "Печать снята")
	assert_eq(table.wizard_line.text.contains("Неповиновение"), prior == 1)
	table._on_offer_button_mouse_entered(table.offer_b_button)
	table._on_offer_button_mouse_exited(table.offer_b_button)
	assert_eq(table.wizard_line.text, table.default_wizard_line)
	assert_true(service.write_slot(RunState))
	var slot: Dictionary = service.read_slot(RunState)
	table.queue_free()
	await get_tree().process_frame
	RunState.reset_run()
	assert_eq(service.continue_scene(RunState, slot), SAVE.TABLE)
	assert_eq(RunState.held_card_id, marked)
	assert_false(RunState.hold_offer_card(marked))
	assert_true(RunState.choose_card(partner))
	assert_eq(RunState.wizard_mark_card_id, "")
	assert_eq(RunState.defiance_refusal_count, 1 - prior)
	assert_eq(RunState.defiance_order_ready, prior == 1)
	assert_eq(RunState.get_wizard_memory_count("wizard_mark_decline"), 1)
	assert_eq(RunState.get_wizard_memory_count("defiance_ready"), prior)
	assert_eq(RunState.gold, gold)
	assert_false(RunState.wizard_mark_danger_active)
