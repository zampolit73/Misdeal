extends GutTest

const BATTLE := preload("res://scenes/battle/battle.tscn")
const MENU := preload("res://scripts/ui/system_dialog.gd")
const SAVE := preload("res://scripts/core/run_save_service.gd")
var _original_path := ""
var _fault_path := ""


func before_each() -> void:
	_original_path = SAVE.instance().path
	SAVE.instance().path = ""
	RunState.reset_run()
	RunState.choose_protagonist("knight")
	RunState.active_card_id = "bone_patrol"
	RunState.select_encounter(RunState.get_card("bone_patrol").target_path)


func after_each() -> void:
	if not _fault_path.is_empty():
		for suffix in ["", ".tmp", ".bak"]:
			if FileAccess.file_exists(_fault_path + suffix) or DirAccess.dir_exists_absolute(_fault_path + suffix):
				DirAccess.remove_absolute(_fault_path + suffix)
		_fault_path = ""
	SAVE.instance().path = _original_path
	RunState.reset_run()


func _battle() -> Control:
	var battle: Control = BATTLE.instantiate()
	add_child_autofree(battle)
	return battle


func _inside_panel(battle: Control, node: Control) -> void:
	assert_true(battle.result_backdrop.get_global_rect().encloses(node.get_global_rect()), node.name)


func _live_copy(label: Label) -> void:
	assert_eq(label.get_visible_line_count(), label.get_line_count(), label.name + " all lines visible")
	var font: Font = label.get_theme_font("font")
	var point: int = label.get_theme_font_size("font_size")
	for line in label.text.split("\n"):
		assert_true(font.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, point).x <= label.size.x, label.name + " fits width")


func test_victory_groups_existing_reward_and_report_with_live_bonus_copy() -> void:
	var battle := _battle()
	assert_true(RunState.add_artifact("marked_coin"))
	battle.side_objective_id = "fast_crush"
	battle.side_objective_failed = false
	battle.combat_elapsed = 1.0
	var old_gold := RunState.gold
	battle._finish_battle(true)
	await get_tree().process_frame
	await get_tree().process_frame
	var controller: Node = battle.combat_plan_controller
	assert_true(RunState.last_battle_won)
	assert_gt(RunState.gold, old_gold)
	assert_eq(battle.result_label.text, "ПОБЕДА")
	assert_true(battle.result_subtitle.text.contains("УСЛОВИЕ ВОЛШЕБНИКА"))
	assert_true(battle.result_subtitle.text.contains("золота"))
	var page := battle.get_node("ResultOverlay/VictoryJourney") as Control
	assert_eq(page.size, Vector2(1280, 720))
	assert_false(battle.result_backdrop.visible)
	var copy: Array[String] = []
	for child in page.get_children():
		if child is Label:
			_live_copy(child)
			copy.append(child.text)
			assert_true(page.get_global_rect().encloses(child.get_global_rect()))
	assert_has(copy, battle.encounter.title)
	assert_string_contains(" ".join(copy), "УСЛОВИЕ ВОЛШЕБНИКА")
	assert_eq(battle.continue_button.text, "ВЫБРАТЬ УЛУЧШЕНИЕ")
	for action in [controller.review_button, battle.continue_button]:
		assert_true(page.get_global_rect().encloses(action.get_global_rect()))
	assert_true(battle.continue_button.visible)
	assert_true(controller.review_button.visible)
	assert_false(battle.last_deal_accept_button.visible)
	assert_false(battle.last_deal_refuse_button.visible)
	assert_true(battle.continue_button.get_global_rect().end.x < controller.review_button.get_global_rect().position.x)
	var style: StyleBoxTexture = battle.continue_button.get_theme_stylebox("normal")
	assert_eq(style.texture, MENU.plate_style(MENU.PRIMARY).texture)
	assert_eq(style.texture.get_image().get_pixel(0, 0).a, 0.0)
	assert_true(battle.continue_button.pressed.is_connected(battle._on_continue_pressed))
	var chrome := battle.result_backdrop.get_node_or_null("_MisdealChrome") as Control
	assert_true(chrome == null or not chrome.is_visible_in_tree())
	var gold := RunState.gold
	controller.review_button.pressed.emit()
	assert_not_null(controller.review_dialog)
	controller.review_dialog.close_button.pressed.emit()
	assert_eq(RunState.gold, gold)
	assert_true(controller.review_button.has_focus())
	battle._finish_battle(true)
	assert_eq(RunState.gold, gold, "Repeated result cannot award gold again")


func test_last_deal_keeps_exact_live_hp_and_relic_prices_and_focus() -> void:
	for artifact in ["", "marked_coin"]:
		RunState.reset_run()
		RunState.choose_protagonist("knight")
		RunState.active_card_id = "bone_patrol"
		RunState.select_encounter(RunState.get_card("bone_patrol").target_path)
		if not artifact.is_empty():
			assert_true(RunState.add_artifact(artifact))
		var battle := _battle()
		battle._finish_battle(false)
		await get_tree().process_frame
		await get_tree().process_frame
		var overlay := battle.get_node("ResultOverlay")
		var detail: Label = overlay.get_node("ResultPriceDetail")
		var controller: Node = battle.combat_plan_controller
		assert_true(RunState.last_deal_pending)
		assert_eq(battle.result_backdrop.size, Vector2(744, 466))
		assert_eq(battle.result_label.text, "ПОСЛЕДНЯЯ СДЕЛКА")
		assert_true(detail.visible)
		assert_eq(battle.last_deal_price_label.text + "\n" + detail.text, RunState.get_last_deal_price_text())
		_live_copy(battle.last_deal_price_label)
		_live_copy(detail)
		for node in [battle.result_label, battle.result_subtitle, battle.last_deal_price_label, detail, battle.last_deal_accept_button, battle.last_deal_refuse_button, controller.review_button]:
			_inside_panel(battle, node)
		assert_true(battle.last_deal_accept_button.visible)
		assert_true(battle.last_deal_refuse_button.visible)
		assert_false(battle.continue_button.visible)
		assert_true(controller.review_button.has_focus(), "Read-only report owns safe initial focus")
		assert_true(battle.last_deal_accept_button.pressed.is_connected(battle._on_last_deal_accept_pressed))
		assert_true(battle.last_deal_refuse_button.pressed.is_connected(battle._on_last_deal_refuse_pressed))
		battle.queue_free()
		await get_tree().process_frame


func test_failed_deal_save_keeps_offer_and_displays_original_error() -> void:
	var battle := _battle()
	battle._finish_battle(false)
	assert_true(RunState.last_deal_pending)
	SAVE.instance().path = "res://.tmp/nonexistent_visual_v2_directory/slot.json"
	battle.last_deal_accept_button.pressed.emit()
	await get_tree().process_frame
	assert_true(RunState.last_deal_pending)
	assert_false(RunState.last_deal_used)
	assert_false(battle.last_deal_accept_button.disabled)
	assert_false(battle.last_deal_refuse_button.disabled)
	var note: Label = battle.get_node("ResultOverlay/ResultNote")
	assert_false(SAVE.instance().error_message.is_empty())
	assert_eq(note.text, SAVE.instance().error_message)
	assert_eq(note.get_theme_color("font_color"), Color("f0a299"))
	_inside_panel(battle, note)
	_live_copy(note)


func test_final_defeat_has_no_second_offer_and_classic_has_no_report() -> void:
	RunState.last_deal_used = true
	var battle := _battle()
	var controller: Node = battle.combat_plan_controller
	controller.return_to_hub()
	battle._finish_battle(false)
	await get_tree().process_frame
	await get_tree().process_frame
	assert_eq(battle.result_label.text, "ПОРАЖЕНИЕ")
	assert_eq(battle.result_backdrop.size, Vector2(680, 360))
	assert_false(battle.last_deal_accept_button.visible)
	assert_false(battle.continue_button.visible)
	assert_false(controller.review_button.visible)
	assert_true(battle.last_deal_refuse_button.visible)
	assert_eq(battle.last_deal_refuse_button.text, "ЗАВЕРШИТЬ ЗАБЕГ")
	_inside_panel(battle, battle.last_deal_refuse_button)
	assert_almost_eq(battle.last_deal_refuse_button.get_global_rect().get_center().x, battle.result_backdrop.get_global_rect().get_center().x, 0.1)
	assert_eq(battle.last_deal_price_label.text, "ПОСЛЕДНЯЯ СДЕЛКА УЖЕ ИСПОЛЬЗОВАНА")
	assert_false(RunState.last_deal_pending)


func test_restored_pending_offer_uses_same_result_and_no_charge() -> void:
	assert_true(RunState.begin_last_deal())
	var original_price := RunState.get_last_deal_price_text()
	var battle := _battle()
	await get_tree().process_frame
	await get_tree().process_frame
	assert_true(battle.battle_finished)
	assert_true(battle.last_deal_accept_button.visible)
	assert_eq(battle.result_backdrop.size, Vector2(744, 466))
	assert_true(RunState.last_deal_pending)
	assert_false(RunState.last_deal_used)
	assert_eq(battle.last_deal_price_label.text + "\n" + battle.get_node("ResultOverlay/ResultPriceDetail").text, original_price)


# Q02: actual result controls with a real failed temp-file write. No player
# save path or simulated save success; only result completion is injected.
func _fault_checkpoint() -> PackedByteArray:
	var active := RunState.active_card_id
	RunState.active_card_id = ""
	_fault_path = "user://q02_battle_result_%d.json" % Time.get_ticks_usec()
	SAVE.instance().path = _fault_path
	assert_true(SAVE.instance().write_slot(RunState))
	var bytes := FileAccess.get_file_as_bytes(_fault_path)
	RunState.active_card_id = active
	assert_eq(DirAccess.make_dir_absolute(_fault_path + ".tmp"), OK)
	return bytes


func _retry_button(battle: Control) -> Button:
	return battle.get_node_or_null("ResultOverlay/SaveRetryDialog/Panel/RetrySaveButton") as Button


func test_q02_victory_save_retry_keeps_exact_gold_and_health() -> void:
	var battle := _battle()
	assert_true(RunState.add_artifact("marked_coin"))
	battle.side_objective_id = "fast_crush"
	battle.side_objective_failed = false
	battle.combat_elapsed = 1.0
	var bytes := _fault_checkpoint()
	var before_gold := RunState.gold
	battle._finish_battle(true)
	assert_gt(RunState.gold, before_gold)
	var result: Dictionary = SAVE.instance().snapshot(RunState, SAVE.REWARD).state
	var retry := _retry_button(battle)
	assert_not_null(retry)
	if retry == null: return
	assert_true(battle.continue_button.disabled)
	battle.continue_button.pressed.emit()
	battle._finish_battle(true)
	retry.pressed.emit()
	assert_eq(FileAccess.get_file_as_bytes(_fault_path), bytes)
	assert_eq(SAVE.instance().snapshot(RunState, SAVE.REWARD).state, result)
	assert_eq(DirAccess.remove_absolute(_fault_path + ".tmp"), OK)
	retry.pressed.emit()
	assert_false(battle.continue_button.disabled)
	assert_eq(SAVE.instance().read_slot(RunState).scene, SAVE.REWARD)
	assert_eq(SAVE.instance().read_slot(RunState).state, result)


func test_q02_last_deal_offer_retry_does_not_reroll_price() -> void:
	var battle := _battle()
	assert_true(RunState.add_artifact("marked_coin"))
	var bytes := _fault_checkpoint()
	battle._finish_battle(false)
	assert_true(RunState.last_deal_pending)
	var price := RunState.get_last_deal_price_text()
	var result: Dictionary = SAVE.instance().snapshot(RunState, SAVE.BATTLE).state
	var retry := _retry_button(battle)
	assert_not_null(retry)
	if retry == null: return
	assert_true(battle.last_deal_accept_button.disabled)
	assert_true(battle.last_deal_refuse_button.disabled)
	battle.last_deal_accept_button.pressed.emit()
	battle.last_deal_refuse_button.pressed.emit()
	retry.pressed.emit()
	assert_eq(FileAccess.get_file_as_bytes(_fault_path), bytes)
	assert_eq(SAVE.instance().snapshot(RunState, SAVE.BATTLE).state, result)
	assert_eq(DirAccess.remove_absolute(_fault_path + ".tmp"), OK)
	retry.pressed.emit()
	assert_false(battle.last_deal_accept_button.disabled)
	assert_false(battle.last_deal_refuse_button.disabled)
	assert_eq(RunState.get_last_deal_price_text(), price)
	assert_eq(SAVE.instance().read_slot(RunState).state, result)


func test_q02_final_defeat_must_persist_before_run_end() -> void:
	RunState.last_deal_used = true
	var battle := _battle()
	var bytes := _fault_checkpoint()
	battle._finish_battle(false)
	assert_true(RunState.run_failed)
	var result: Dictionary = SAVE.instance().snapshot(RunState).state
	var retry := _retry_button(battle)
	assert_not_null(retry)
	if retry == null: return
	assert_true(battle.last_deal_refuse_button.disabled)
	battle.last_deal_refuse_button.pressed.emit()
	retry.pressed.emit()
	assert_eq(FileAccess.get_file_as_bytes(_fault_path), bytes)
	assert_eq(SAVE.instance().snapshot(RunState).state, result)
	assert_eq(DirAccess.remove_absolute(_fault_path + ".tmp"), OK)
	retry.pressed.emit()
	assert_false(battle.last_deal_refuse_button.disabled)
	assert_true(SAVE.instance().read_slot(RunState).finished)
	assert_eq(SAVE.instance().read_slot(RunState).state, result)

func test_warden_retry_returns_to_review_without_accepting_last_deal() -> void:
	RunState.cards_resolved = 12
	RunState.active_card_id = RunState.BOSS_CARD_ID
	RunState.select_encounter(RunState.get_active_card().target_path)
	assert_true(RunState.add_artifact("blind_quiver"))
	var battle := _battle()
	battle.warden_intro.skip()
	await get_tree().process_frame
	var original := _fault_checkpoint()
	battle._finish_battle(false)
	var retry := _retry_button(battle)
	assert_not_null(retry)
	if retry == null: return
	retry.pressed.emit()
	assert_true(FileAccess.get_file_as_bytes(_fault_path) == original)
	assert_eq(DirAccess.remove_absolute(_fault_path + ".tmp"), OK)
	retry.pressed.emit()
	await get_tree().process_frame
	assert_true(battle.combat_plan_controller.review_button.has_focus(), "Retry must not preselect a payment")
	var offer: Dictionary = SAVE.instance().read_slot(RunState)
	assert_eq(offer.scene, SAVE.BATTLE)
	assert_eq(offer.state.last_deal_offer_artifact_id, "blind_quiver")
	assert_true(offer.state.last_deal_pending)
	assert_eq(DirAccess.make_dir_absolute(_fault_path + ".tmp"), OK)
	battle.last_deal_accept_button.grab_focus()
	battle.last_deal_accept_button.pressed.emit()
	assert_eq(SAVE.instance().read_slot(RunState), offer)
	assert_eq(SAVE.instance().snapshot(RunState).state, offer.state)
	assert_true(battle.combat_plan_controller.review_button.has_focus(), "Failed payment must restore safe focus")
	assert_eq(DirAccess.remove_absolute(_fault_path + ".tmp"), OK)
	assert_true(RunState.accept_last_deal())
	assert_false(RunState.accept_last_deal())
	var paid: Dictionary = SAVE.instance().read_slot(RunState)
	assert_true(paid.state.last_deal_used)
	assert_false(paid.state.last_deal_pending)
	assert_true(paid.state.artifact_ids.is_empty())
	assert_eq(paid.state.active_card_id, RunState.BOSS_CARD_ID)
	assert_eq(SAVE.instance().read_slot(RunState, _fault_path + ".bak"), offer)

func test_classic_last_deal_retry_leaves_both_choices_unselected() -> void:
	var battle := _battle()
	battle.combat_plan_controller.return_to_hub()
	_fault_checkpoint()
	battle._finish_battle(false)
	assert_eq(DirAccess.remove_absolute(_fault_path + ".tmp"), OK)
	_retry_button(battle).pressed.emit()
	await get_tree().process_frame
	assert_false(battle.last_deal_accept_button.has_focus())
	assert_false(battle.last_deal_refuse_button.has_focus())
	assert_false(battle.last_deal_accept_button.disabled)
	assert_false(battle.last_deal_refuse_button.disabled)
	assert_true(RunState.last_deal_pending)

func test_repeat_victory_recovers_a_failed_write_without_repaying() -> void:
	RunState.claimed_upgrade_tiers.append(0)
	RunState.wizard_debt_active = true
	var battle := _battle()
	var disk := _fault_checkpoint()
	var before := RunState.gold
	battle._finish_battle(true)
	var retry := _retry_button(battle)
	assert_not_null(retry)
	if retry == null: return
	assert_eq(RunState.gold, before + 50)
	assert_false(RunState.wizard_debt_active)
	battle.continue_button.pressed.emit()
	battle._finish_battle(true)
	retry.pressed.emit()
	assert_eq(FileAccess.get_file_as_bytes(_fault_path), disk)
	assert_eq(DirAccess.remove_absolute(_fault_path + ".tmp"), OK)
	retry.pressed.emit()
	var saved: Dictionary = SAVE.instance().read_slot(RunState)
	assert_eq(saved.scene, SAVE.TABLE)
	assert_eq(saved.state.gold, before + 50)
	assert_eq(saved.state.cards_resolved, 1)
	assert_false(battle.continue_button.disabled)
