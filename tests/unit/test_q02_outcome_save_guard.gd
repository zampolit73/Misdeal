extends GutTest

const SAVE := preload("res://scripts/core/run_save_service.gd")
const MEMORY := preload("res://scripts/memory/memory_profile.gd")
const ARCHIVE := preload("res://scripts/core/wizard_archive.gd")
const CATALOG := preload("res://scripts/travel/travel_catalog.gd")
const EVENT := preload("res://scenes/event/act_choice.tscn")
const REWARD := preload("res://scenes/reward/reward.tscn")

class NavigationProbe extends Node:
	var _busy := false
	var paths: Array[String] = []
	func change_to(path: String) -> void: paths.append(path)

var service: RefCounted
var old_save: RefCounted
var old_memory: RefCounted
var old_archive: RefCounted
var original_transition: Node
var probe: NavigationProbe
var slot_path := ""
var old_travel_enabled: bool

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
	slot_path = "user://q02_outcome_save_%d.json" % Time.get_ticks_usec()
	service.path = slot_path
	old_travel_enabled = CATALOG.enabled
	CATALOG.enabled = false
	original_transition = get_tree().root.get_node("SceneTransition")
	original_transition.name = "OriginalTransitionQ02"
	probe = NavigationProbe.new()
	probe.name = "SceneTransition"
	get_tree().root.add_child(probe)

func after_each() -> void:
	if is_instance_valid(probe): probe.free()
	original_transition.name = "SceneTransition"
	CATALOG.enabled = old_travel_enabled
	for suffix in ["", ".tmp", ".bak", ".archive", ".archive.tmp", ".archive.bak"]:
		if FileAccess.file_exists(slot_path + suffix) or DirAccess.dir_exists_absolute(slot_path + suffix):
			DirAccess.remove_absolute(slot_path + suffix)
	service.path = ""
	RunState.reset_run()
	SAVE.shared = old_save
	MEMORY.shared = old_memory
	ARCHIVE.shared = old_archive

func _block_write() -> void:
	assert_eq(DirAccess.make_dir_absolute(slot_path + ".tmp"), OK)

func _unblock_write() -> void:
	assert_eq(DirAccess.remove_absolute(slot_path + ".tmp"), OK)

func _retry(scene: Control) -> Button:
	return scene.get_node_or_null("SaveRetryDialog/Panel/RetrySaveButton") as Button

func test_event_outcome_retries_save_without_repeating_effect() -> void:
	RunState.current_offer_ids.assign(["banner_seamstress", "ash_rest"])
	assert_true(service.write_slot(RunState))
	var disk_before := FileAccess.get_file_as_bytes(slot_path)
	assert_true(RunState.choose_card("banner_seamstress"))
	var scene := EVENT.instantiate()
	add_child_autofree(scene)
	_block_write()
	scene.choice_a.pressed.emit()
	assert_true(scene.resolved)
	assert_eq(RunState.party_hp_bonus, 12.0)
	assert_eq(RunState.cards_resolved, 1)
	var resolved_state: Dictionary = service.snapshot(RunState).state
	var retry := _retry(scene)
	assert_not_null(retry)
	if retry == null: return
	assert_true(scene.continue_button.disabled)
	scene.continue_button.pressed.emit()
	scene.choice_a.pressed.emit()
	retry.pressed.emit()
	assert_eq(probe.paths.size(), 0)
	assert_eq(FileAccess.get_file_as_bytes(slot_path), disk_before)
	assert_eq(service.snapshot(RunState).state, resolved_state)
	_unblock_write()
	retry.pressed.emit()
	assert_false(scene.continue_button.disabled)
	assert_eq(service.read_slot(RunState).state, resolved_state)
	scene.continue_button.pressed.emit()
	scene.continue_button.pressed.emit()
	assert_eq(probe.paths, [SAVE.TABLE])
	assert_eq(service.snapshot(RunState).state, resolved_state)
	scene.queue_free()
	await get_tree().process_frame

func test_normal_loot_retries_save_before_navigation_without_double_gold() -> void:
	RunState.current_offer_ids.assign(["bone_patrol", "ash_rest"])
	assert_true(RunState.choose_card("bone_patrol"))
	RunState.last_battle_won = true
	RunState.claimed_upgrade_tiers.append(0)
	assert_true(service.write_slot(RunState, SAVE.REWARD))
	var disk_before := FileAccess.get_file_as_bytes(slot_path)
	var gold_before: int = RunState.gold
	var reward := REWARD.instantiate()
	add_child_autofree(reward)
	assert_eq(reward.reward_mode, "normal_loot")
	_block_write()
	reward.reward_buttons[0].pressed.emit()
	assert_true(reward.reward_completed)
	assert_eq(RunState.gold, gold_before + 25)
	assert_eq(RunState.cards_resolved, 1)
	var resolved_state: Dictionary = service.snapshot(RunState).state
	var retry := _retry(reward)
	assert_not_null(retry)
	if retry == null: return
	reward.reward_buttons[0].pressed.emit()
	retry.pressed.emit()
	assert_eq(FileAccess.get_file_as_bytes(slot_path), disk_before)
	assert_eq(service.snapshot(RunState).state, resolved_state)
	assert_eq(probe.paths.size(), 0)
	_unblock_write()
	retry.pressed.emit()
	assert_eq(service.read_slot(RunState).state, resolved_state)
	await get_tree().create_timer(0.55).timeout
	assert_eq(probe.paths, [SAVE.TABLE])
	assert_eq(service.snapshot(RunState).state, resolved_state)
	reward.queue_free()
	await get_tree().process_frame

func test_well_refusal_survives_retry_and_continue_without_travel() -> void:
	RunState.current_offer_ids.assign(["whispering_well", "moon_seal"])
	assert_true(service.write_slot(RunState))
	var original := FileAccess.get_file_as_bytes(slot_path)
	assert_true(RunState.choose_card("whispering_well"))
	var well := preload("res://scenes/event/whispering_well.tscn").instantiate()
	add_child_autofree(well)
	_block_write()
	well.leave_button.pressed.emit()
	var retry := _retry(well)
	assert_not_null(retry)
	if retry == null: return
	well.leave_button.pressed.emit()
	well.continue_button.pressed.emit()
	assert_true(probe.paths.is_empty())
	assert_eq(FileAccess.get_file_as_bytes(slot_path), original)
	_unblock_write()
	retry.pressed.emit()
	well.continue_button.pressed.emit()
	well.continue_button.pressed.emit()
	assert_eq(probe.paths, [SAVE.TABLE])
	var slot: Dictionary = service.read_slot(RunState)
	RunState.reset_run()
	assert_eq(service.continue_scene(RunState, slot), SAVE.TABLE)
	assert_eq(RunState.cards_resolved, 1)
	assert_eq(RunState.get_companion_fate("mage"), RunState.FATE_LOST)
	assert_eq(RunState.get_event_outcome("whispering_well"), "leave_lost")
	assert_eq(RunState.get_wizard_memory_count("companion_lost"), 1)
	assert_true(RunState.consume_wizard_memory_line().contains("держался за край"))
	assert_eq(RunState.consume_wizard_memory_line(), "")

func test_ordinary_well_visit_does_not_claim_the_mages_fate_elsewhere() -> void:
	var bridge := preload("res://scripts/core/act2_gateway_handoff.gd")
	for fate in ["lost", "joined"]:
		RunState.reset_run()
		RunState.choose_protagonist("knight")
		if fate == "lost":
			RunState.lose_companion("mage", "QA")
		else:
			RunState.recruit_companion("mage", "QA")
		RunState.current_offer_ids.assign(["whispering_well", "moon_seal"])
		assert_true(RunState.choose_card("whispering_well"))
		var well := preload("res://scenes/event/whispering_well.tscn").instantiate()
		add_child_autofree(well)
		well.leave_button.pressed.emit()
		var slot: Dictionary = service.read_slot(RunState)
		assert_eq(slot.state.event_outcomes.get("whispering_well"), "leave")
		assert_eq(bridge._well(slot.state, RunState), "")
		slot.state.event_outcomes.erase("whispering_well")
		assert_eq(bridge._well(slot.state, RunState), "leave_lost" if fate == "lost" else "rescue")
		well.queue_free()
		await get_tree().process_frame

func test_altar_memory_survives_continue_and_a_later_empty_well() -> void:
	for action in ["rescue_blood", "rescue_gold", "abandon_loot"]:
		RunState.reset_run()
		RunState.choose_protagonist("knight")
		RunState.gold = 50
		RunState.current_offer_ids.assign(["black_altar", "ash_rest"])
		assert_true(RunState.choose_card("black_altar"))
		var altar := EVENT.instantiate()
		add_child_autofree(altar)
		var choice: Button = {"rescue_blood": altar.choice_a, "rescue_gold": altar.choice_b, "abandon_loot": altar.choice_c}[action]
		choice.pressed.emit()
		var slot: Dictionary = service.read_slot(RunState)
		RunState.reset_run()
		assert_eq(service.continue_scene(RunState, slot), SAVE.TABLE)
		assert_eq(RunState.get_event_outcome("black_altar"), action)
		assert_eq(RunState.gold, {"rescue_blood": 50, "rescue_gold": 15, "abandon_loot": 90}[action])
		assert_eq(RunState.has_rescue_scar("mage"), action == "rescue_blood")
		var line := RunState.consume_wizard_memory_line()
		assert_true(line.contains({"rescue_blood": "Круг", "rescue_gold": "Тридцать пять", "abandon_loot": "Сорок"}[action]))
		assert_false(line.contains("колодц"))
		assert_eq(RunState.consume_wizard_memory_line(), "")
		if action == "rescue_blood":
			assert_eq(service.continue_scene(RunState, slot), SAVE.TABLE)
			RunState.event_outcomes.erase("black_altar")
			assert_eq(RunState.consume_wizard_memory_line(), line)
			assert_eq(service.continue_scene(RunState, slot), SAVE.TABLE)
			assert_eq(RunState.consume_wizard_memory_line(), line)
		# Isolate an ordinary visit and a pending mark refusal from the Altar memory.
		RunState.wizard_mark_slots.clear()
		if action == "abandon_loot":
			RunState.wizard_mark_card_id = "moon_seal"
		RunState.current_offer_ids.assign(["whispering_well", "moon_seal"])
		assert_true(RunState.choose_card("whispering_well"))
		var well := preload("res://scenes/event/whispering_well.tscn").instantiate()
		add_child_autofree(well)
		well.leave_button.pressed.emit()
		var results: Dictionary = service.read_slot(RunState).state.event_outcomes
		assert_eq(results.get("black_altar"), action)
		assert_eq(results.get("whispering_well"), "leave")
		assert_eq(preload("res://scripts/core/act2_gateway_handoff.gd")._well(service.read_slot(RunState).state, RunState), "")
		if action == "abandon_loot":
			assert_eq(RunState.wizard_memory_pending_event, "wizard_mark_decline")
			assert_false(RunState.consume_wizard_memory_line().is_empty())
		assert_eq(RunState.consume_wizard_memory_line(), "")
		altar.queue_free()
		well.queue_free()
		await get_tree().process_frame

func test_resumed_wager_bonus_retries_without_second_upgrade() -> void:
	RunState.current_offer_ids.assign(["death_wager", "ash_rest"])
	assert_true(RunState.choose_card("death_wager"))
	RunState.last_battle_won = true
	if RunState.is_major_upgrade_due_for_active_card():
		assert_true(RunState.claim_major_upgrade(RunState.get_major_upgrade_offer_ids()[0]))
	var options := RunState.get_bonus_upgrade_offer_ids()
	assert_true(service.write_slot(RunState, SAVE.REWARD, "bonus_upgrade"))
	var pending: Dictionary = service.read_slot(RunState)
	assert_eq(service.continue_scene(RunState, pending), SAVE.REWARD)
	var reward := REWARD.instantiate()
	add_child_autofree(reward)
	assert_eq(reward.reward_mode, "bonus_upgrade")
	assert_eq(reward.option_ids[0], options[0])
	var button: Button = reward._development.get_node("Option0")
	_block_write()
	button.pressed.emit()
	button.pressed.emit()
	await get_tree().create_timer(0.3).timeout
	var retry := _retry(reward)
	assert_not_null(retry)
	if retry == null: return
	retry.pressed.emit()
	assert_eq(service.read_slot(RunState), pending)
	assert_true(probe.paths.is_empty())
	assert_eq(RunState.extra_hero_upgrade_ids, [options[0]])
	_unblock_write()
	retry.pressed.emit()
	await get_tree().create_timer(0.4).timeout
	assert_eq(probe.paths, [SAVE.TABLE])
	assert_eq(service.read_slot(RunState, slot_path + ".bak"), pending)
	assert_eq(service.continue_scene(RunState, service.read_slot(RunState)), SAVE.TABLE)
	assert_eq(RunState.extra_hero_upgrade_ids, [options[0]])
	assert_eq(RunState.hero_upgrade_ids.count(options[0]), 1)
	assert_eq(RunState.resolved_card_ids.count("death_wager"), 1)
	assert_eq(RunState.gold, pending.state.gold)
	reward.queue_free()
	await get_tree().process_frame

func _resume_relic_wager() -> Control:
	RunState.recruit_companion("mage", "QA")
	assert_has(RunState.get_available_artifact_ids(), "ash_chalice")
	ARCHIVE.shared.open_profile(slot_path + ".archive")
	RunState.current_offer_ids.assign(["death_wager", "ash_rest"])
	assert_true(RunState.choose_card("death_wager"))
	RunState.last_battle_won = true
	if RunState.is_major_upgrade_due_for_active_card():
		assert_true(RunState.claim_major_upgrade(RunState.get_major_upgrade_offer_ids()[0]))
	RunState.pending_wager_artifact_id = "ash_chalice"
	assert_true(service.write_slot(RunState, SAVE.REWARD, "death_wager"))
	assert_eq(service.continue_scene(RunState, service.read_slot(RunState)), SAVE.REWARD)
	var reward := REWARD.instantiate()
	add_child_autofree(reward)
	assert_eq(reward.reward_mode, "death_wager")
	assert_eq(reward.option_ids[1], "artifact:ash_chalice")
	return reward

func _check_relic_reload() -> void:
	var saved: Dictionary = service.read_slot(RunState)
	assert_eq(saved.scene, SAVE.TABLE)
	assert_eq(saved.state.artifact_ids, ["ash_chalice"])
	assert_eq(saved.state.resolved_card_ids.count("death_wager"), 1)
	assert_eq(saved.state.pending_wager_artifact_id, "")
	for visit in 2:
		ARCHIVE.shared = ARCHIVE.new()
		ARCHIVE.shared.open_profile(slot_path + ".archive")
		assert_eq(service.continue_scene(RunState, saved), SAVE.TABLE)
		assert_eq(RunState.artifact_ids, ["ash_chalice"])
		assert_eq(RunState.cards_resolved, 1)
		assert_eq(ARCHIVE.shared.relics, {"ash_chalice": true})
		assert_true(ARCHIVE.shared.history.is_empty())
		var disk := ARCHIVE.new()
		disk.open_profile(slot_path + ".archive")
		assert_eq(disk.relics, {"ash_chalice": true})
		assert_eq(disk.error_message, "")

func test_wager_relic_retries_before_receipt_and_archive() -> void:
	var reward := _resume_relic_wager()
	var pending: Dictionary = service.read_slot(RunState)
	_block_write()
	var choice: Button = reward._death_wager._buttons[1]
	choice.pressed.emit()
	choice.pressed.emit()
	await get_tree().create_timer(0.32).timeout
	var retry := _retry(reward)
	assert_not_null(retry)
	if retry == null: return
	retry.pressed.emit()
	assert_eq(service.read_slot(RunState), pending)
	assert_eq(RunState.artifact_ids, ["ash_chalice"])
	assert_true(ARCHIVE.shared.relics.is_empty())
	assert_null(reward._relic_receipt)
	assert_true(probe.paths.is_empty())
	_unblock_write()
	retry.pressed.emit()
	await get_tree().process_frame
	assert_eq(service.read_slot(RunState, slot_path + ".bak"), pending)
	assert_eq(service.read_slot(RunState).state.gold, pending.state.gold)
	assert_true(probe.paths.is_empty())
	var archive := ARCHIVE.new()
	archive.open_profile(slot_path + ".archive")
	assert_eq(archive.relics, {"ash_chalice": true})
	var receipt = reward._relic_receipt
	assert_not_null(receipt)
	if receipt == null: return
	assert_eq(receipt._panel.get_node("RelicTitle").text, RunState.get_artifact("ash_chalice").title)
	receipt._continue.pressed.emit()
	receipt._continue.pressed.emit()
	await get_tree().process_frame
	assert_eq(probe.paths, [SAVE.TABLE])
	_check_relic_reload()

func test_continue_recovers_relic_if_only_archive_write_failed() -> void:
	var reward := _resume_relic_wager()
	var blocked := slot_path + ".archive.tmp"
	assert_eq(DirAccess.make_dir_absolute(blocked), OK)
	reward._death_wager._buttons[1].pressed.emit()
	await get_tree().create_timer(0.32).timeout
	assert_not_null(reward._relic_receipt)
	assert_eq(service.read_slot(RunState).scene, SAVE.TABLE)
	assert_false(ARCHIVE.shared.error_message.is_empty())
	var disk := ARCHIVE.new()
	disk.open_profile(slot_path + ".archive")
	assert_true(disk.relics.is_empty())
	assert_eq(DirAccess.remove_absolute(blocked), OK)
	# Simulate closing before dismissing the receipt. Discard in-memory discoveries.
	reward.queue_free()
	await get_tree().process_frame
	assert_true(probe.paths.is_empty())
	_check_relic_reload()

func test_elite_resume_with_empty_pool_only_awards_gold_once() -> void:
	RunState.current_offer_ids.assign(["crypt_guard", "ash_rest"])
	assert_true(RunState.choose_card("crypt_guard"))
	RunState.last_battle_won = true
	RunState.claimed_upgrade_tiers.assign([0, 1, 2])
	for id in RunState.get_available_artifact_ids():
		assert_true(RunState.add_artifact(id))
	assert_true(RunState.get_available_artifact_ids().is_empty())
	var gold_before := RunState.gold
	var owned := RunState.artifact_ids.duplicate()
	assert_true(service.write_slot(RunState, SAVE.REWARD, "elite_artifact", "dead_mans_shield"))
	assert_eq(service.continue_scene(RunState, service.read_slot(RunState)), SAVE.REWARD)
	var reward := REWARD.instantiate()
	add_child_autofree(reward)
	assert_eq(reward.elite_preview_id(), "elite_gold")
	assert_eq(reward._elite_trophy._cards.size(), 1)
	assert_eq(RunState.gold, gold_before)
	reward._elite_trophy._confirm.pressed.emit()
	reward._elite_trophy._confirm.pressed.emit()
	await get_tree().create_timer(0.6).timeout
	assert_eq(probe.paths, [SAVE.TABLE])
	var slot: Dictionary = service.read_slot(RunState)
	assert_false(slot.has("elite_preview"))
	assert_eq(slot.state.gold, gold_before + 50)
	assert_eq(slot.state.artifact_ids, owned)
	assert_eq(slot.state.resolved_card_ids.count("crypt_guard"), 1)
	reward.queue_free()
	await get_tree().process_frame

func _open_merchant(gold: int = 200) -> Control:
	ARCHIVE.shared.open_profile(slot_path + ".archive")
	RunState.cards_resolved = 8
	RunState.gold = gold
	RunState.camp_stop = {
		"slot": 8,
		"stock": ["relic/usurer_key", "relic/dead_mans_shield", "upgrade/knight", "heal"],
		"sold": []
	}
	assert_true(service.write_slot(RunState))
	var panel := preload("res://scripts/table/camp_stop_panel.gd").new()
	add_child_autofree(panel)
	return panel

func _merchant_enter() -> void:
	for down in [true, false]:
		var event := InputEventKey.new()
		event.keycode = KEY_ENTER
		event.pressed = down
		get_viewport().push_input(event, true)

func test_merchant_fast_enter_does_not_buy_the_next_focused_item() -> void:
	var panel = _open_merchant()
	var shop = panel._merchant
	shop._offers["relic/usurer_key"].button.grab_focus()
	_merchant_enter()
	assert_eq(RunState.gold, 150)
	assert_true(shop._offers["relic/dead_mans_shield"].button.has_focus())
	_merchant_enter()
	assert_eq(RunState.gold, 150, "Auto-focus must not turn a double Enter into two purchases")
	assert_eq(service.read_slot(RunState).state.artifact_ids, ["usurer_key"])
	shop._offers["upgrade/knight"].button.grab_focus()
	_merchant_enter()
	assert_eq(RunState.gold, 105, "Explicit navigation allows a different purchase")
	assert_eq(RunState.extra_hero_upgrade_ids.size(), 1)

func test_merchant_failed_checkout_restores_price_then_commits_once() -> void:
	var panel = _open_merchant()
	var shop = panel._merchant
	var original: Dictionary = service.read_slot(RunState)
	var key: Button = shop._offers["relic/usurer_key"].button
	var shield: Dictionary = shop._offers["relic/dead_mans_shield"]
	_block_write()
	key.pressed.emit()
	assert_false(panel._message.text.is_empty())
	assert_eq(service.snapshot(RunState).state, original.state)
	assert_eq(service.read_slot(RunState), original)
	assert_false(key.disabled)
	assert_eq(shield.price.text, "50 ЗОЛОТА")
	assert_true(ARCHIVE.shared.relics.is_empty())
	_unblock_write()
	key.pressed.emit()
	key.pressed.emit()
	assert_eq(service.read_slot(RunState, slot_path + ".bak"), original)
	var purchase: Dictionary = service.read_slot(RunState)
	assert_eq(purchase.state.gold, 150)
	assert_eq(purchase.state.camp_stop.sold, ["relic/usurer_key"])
	assert_eq(shield.price.text, "40 ЗОЛОТА")
	assert_eq(shop._offers["upgrade/knight"].price.text, "45 ЗОЛОТА")
	assert_eq(ARCHIVE.shared.relics, {"usurer_key": true})
	panel.free()
	RunState.reset_run()
	assert_eq(service.continue_scene(RunState, purchase), SAVE.TABLE)
	assert_eq(RunState.camp_stop.stock, original.state.camp_stop.stock)
	var reopened := preload("res://scripts/table/camp_stop_panel.gd").new()
	add_child_autofree(reopened)
	assert_true(reopened._merchant._offers["relic/usurer_key"].button.disabled)
	assert_eq(reopened._merchant._offers["relic/dead_mans_shield"].price.text, "40 ЗОЛОТА")
	assert_eq(RunState.artifact_ids, ["usurer_key"])
	assert_eq(RunState.gold, 150)

func test_merchant_fast_enter_does_not_exit_after_last_affordable_item() -> void:
	var panel = _open_merchant(50)
	var shop = panel._merchant
	shop._offers["relic/usurer_key"].button.grab_focus()
	_merchant_enter()
	assert_eq(RunState.gold, 0)
	assert_true(shop._leave.has_focus())
	_merchant_enter()
	assert_false(RunState.camp_stop.is_empty())
	assert_eq(service.read_slot(RunState).state.camp_stop.sold, ["relic/usurer_key"])
	# Expire the repeat window without sleeping in the test suite.
	shop._guard_until = 0
	_merchant_enter()
	assert_true(RunState.camp_stop.is_empty())
	assert_true(service.read_slot(RunState).state.camp_stop.is_empty())
	assert_eq(RunState.cards_resolved, 8)

func test_merchant_healing_and_training_survive_retry_and_continue() -> void:
	RunState.recruit_companion("ranger", "QA")
	RunState.recruit_companion("mage", "QA")
	assert_true(RunState.add_hero_upgrade("knight_cleaver"))
	assert_true(RunState.add_hero_upgrade("knight_executioner"))
	var healed := {}
	for role in RunState.party_roles:
		var maximum := RunState.get_hero_max_hp(role)
		var hp := maximum * (0.85 if role == "ranger" else 0.3)
		RunState.record_battle_health(role, hp)
		healed[role] = minf(maximum, hp + maximum * 0.35)
	var panel = _open_merchant(70)
	var shop = panel._merchant
	var initial: Dictionary = service.read_slot(RunState)
	var heal: Button = shop._offers.heal.button
	_block_write()
	heal.pressed.emit()
	assert_eq(service.snapshot(RunState).state, initial.state)
	assert_eq(service.read_slot(RunState), initial)
	assert_false(heal.disabled)
	_unblock_write()
	heal.pressed.emit()
	heal.pressed.emit()
	await get_tree().process_frame
	assert_eq(RunState.gold, 45)
	assert_true(heal.disabled)
	assert_eq(RunState.camp_stop.sold, ["heal"])
	for role in RunState.party_roles:
		assert_almost_eq(RunState.get_hero_current_hp(role), healed[role], 0.001)
		assert_string_contains(shop.message.text, RunState.get_hero_unit_data(role).unit_name)
	assert_eq(shop.message.get_line_count(), 1)
	assert_eq(service.read_slot(RunState, slot_path + ".bak"), initial)
	var treated: Dictionary = service.read_slot(RunState)
	var training: Button = shop._offers["upgrade/knight"].button
	var old_max := RunState.get_hero_max_hp("knight")
	_block_write()
	training.pressed.emit()
	assert_eq(service.snapshot(RunState).state, treated.state)
	assert_eq(service.read_slot(RunState), treated)
	assert_true(shop.message.tooltip_text.is_empty(), "Do not show healing details on a failed purchase")
	assert_false(training.disabled)
	_unblock_write()
	training.pressed.emit()
	training.pressed.emit()
	assert_eq(service.read_slot(RunState, slot_path + ".bak"), treated)
	var trained: Dictionary = service.read_slot(RunState)
	assert_eq(trained.state.gold, 0)
	assert_eq(trained.state.hero_current_hp, treated.state.hero_current_hp)
	assert_gt(RunState.get_hero_max_hp("knight"), old_max)
	assert_eq(trained.state.extra_hero_upgrade_ids, ["knight_iron_oath"])
	assert_eq(trained.state.hero_upgrade_ids.count("knight_iron_oath"), 1)
	panel.free()
	RunState.reset_run()
	assert_eq(service.continue_scene(RunState, trained), SAVE.TABLE)
	var reopened := preload("res://scripts/table/camp_stop_panel.gd").new()
	add_child_autofree(reopened)
	assert_eq(RunState.hero_current_hp, treated.state.hero_current_hp)
	assert_eq(RunState.camp_stop.sold, ["heal", "upgrade/knight"])
	assert_true(reopened._merchant._offers.heal.button.disabled)
	assert_true(reopened._merchant._offers["upgrade/knight"].button.disabled)
	reopened._merchant._leave.pressed.emit()
	assert_true(service.read_slot(RunState).state.camp_stop.is_empty())
	assert_eq(RunState.cards_resolved, 8)

func test_merchant_healing_shows_only_actual_gains_near_full_health() -> void:
	RunState.recruit_companion("ranger", "QA")
	RunState.change_hero_hp("ranger", -2.5)
	var panel = _open_merchant(25)
	var shop = panel._merchant
	shop._offers.heal.button.pressed.emit()
	assert_string_contains(shop.message.text, "Следопыт +2,5 HP")
	assert_false(shop.message.text.contains("Рыцарь"))
	assert_eq(RunState.gold, 0)
	assert_eq(RunState.get_hero_current_hp("ranger"), RunState.get_hero_max_hp("ranger"))

func test_final_rite_retries_once_before_the_only_boss_offer() -> void:
	var stops := preload("res://scripts/core/run_camp_stops.gd")
	ARCHIVE.shared.open_profile(slot_path + ".archive")
	RunState.recruit_companion("ranger", "QA")
	RunState.cards_resolved = 12
	RunState.camp_stop = {"slot": 12, "stock": ["relic/blind_quiver"], "sold": []}
	var cost := stops.rite_cost(RunState)
	RunState.record_battle_health("knight", cost + 1.0)
	var ranger_hp := RunState.get_hero_current_hp("ranger")
	assert_true(service.write_slot(RunState))
	var prior: Dictionary = service.read_slot(RunState)
	var panel := preload("res://scripts/table/camp_stop_panel.gd").new()
	add_child_autofree(panel)
	watch_signals(panel)
	var rite: Button = panel._action_buttons[2]
	assert_false(rite.disabled)
	assert_string_contains(rite.accessibility_description, "Рыцарь")
	assert_string_contains(rite.accessibility_description, "−%d HP" % int(cost))
	assert_string_contains(rite.accessibility_description, "→ 1 HP")
	_block_write()
	rite.pressed.emit()
	assert_signal_not_emitted(panel, "finished")
	assert_eq(service.snapshot(RunState).state, prior.state)
	assert_eq(service.read_slot(RunState), prior)
	assert_true(ARCHIVE.shared.relics.is_empty())
	assert_false(rite.disabled)
	_unblock_write()
	rite.pressed.emit()
	rite.pressed.emit()
	assert_signal_emit_count(panel, "finished", 1)
	var message: String = get_signal_parameters(panel, "finished")[0]
	assert_string_contains(message, RunState.get_artifact("blind_quiver").title)
	assert_string_contains(message, "→ 1 HP")
	assert_eq(service.read_slot(RunState, slot_path + ".bak"), prior)
	var paid: Dictionary = service.read_slot(RunState)
	RunState.reset_run()
	assert_eq(service.continue_scene(RunState, paid), SAVE.TABLE)
	assert_eq(RunState.get_hero_current_hp("knight"), 1.0)
	assert_eq(RunState.get_hero_current_hp("ranger"), ranger_hp)
	assert_eq(RunState.artifact_ids, ["blind_quiver"])
	assert_eq(ARCHIVE.shared.relics, {"blind_quiver": true})
	assert_true(RunState.camp_stop.is_empty())
	assert_eq(RunState.cards_resolved, 12)
	assert_eq(RunState.get_offer_cards().size(), 1)
	assert_eq(RunState.current_offer_ids, [RunState.BOSS_CARD_ID])
