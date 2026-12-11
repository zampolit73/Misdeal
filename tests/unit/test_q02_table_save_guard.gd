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
