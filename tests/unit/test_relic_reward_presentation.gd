extends GutTest

const FEEDBACK := preload("res://scripts/reward/relic_reward_feedback.gd")
const RECEIPT := preload("res://scripts/reward/relic_receipt.gd")
const REWARD := preload("res://scenes/reward/reward.tscn")
const TROPHY := preload("res://scripts/reward/elite_trophy.gd")
const SAVE := preload("res://scripts/core/run_save_service.gd")
const ARCHIVE := preload("res://scripts/core/wizard_archive.gd")
const MEMORY := preload("res://scripts/memory/memory_profile.gd")

var _old_save: RefCounted
var _old_archive: RefCounted
var _old_memory: RefCounted
var _save: RefCounted
var _path: String


func before_each() -> void:
	_old_save = SAVE.shared
	_old_archive = ARCHIVE.shared
	_old_memory = MEMORY.shared
	_save = SAVE.new()
	_path = "user://qa_relic_receipt_%d.json" % Time.get_ticks_usec()
	_save.path = _path
	SAVE.shared = _save
	ARCHIVE.shared = ARCHIVE.new()
	MEMORY.shared = MEMORY.new()
	MEMORY.shared.path = ""
	RunState.reset_run()
	RunState.choose_protagonist("knight")
	RunState.recruit_companion("ranger", "QA")
	RunState.recruit_companion("mage", "QA")


func after_each() -> void:
	for suffix in ["", ".bak", ".tmp"]:
		if FileAccess.file_exists(_path + suffix):
			DirAccess.remove_absolute(_path + suffix)
	SAVE.shared = _old_save
	ARCHIVE.shared = _old_archive
	MEMORY.shared = _old_memory
	RunState.reset_run()


func _snapshot() -> Dictionary:
	return _save.snapshot(RunState).state


func test_all_25_read_only_projections_match_actual_grant_on_existing_build() -> void:
	RunState.add_hero_upgrade("knight_iron_oath")
	RunState.add_hero_upgrade("mage_wildfire")
	RunState.add_rescue_scar("mage")
	RunState.add_artifact("sanguine_whetstone")
	for id: String in RunState.ARTIFACT_PATHS:
		if RunState.has_artifact(id):
			continue
		var original := _snapshot()
		var before := FEEDBACK.capture(RunState)
		var expected := FEEDBACK.preview(RunState, id)
		assert_eq(_snapshot(), original, id + " preview must not touch the run")
		assert_false(expected.is_empty(), id)
		assert_eq(expected.description, RunState.get_artifact(id).description, id)
		assert_true(RunState.add_artifact(id))
		var actual := FEEDBACK.acquired(RunState, id, before)
		assert_eq(actual.rows, expected.rows, id)
		assert_eq(actual.headline, expected.headline, id)
		# Re-previewing an owned relic must not stack its passive again.
		assert_true(FEEDBACK.preview(RunState, id).rows.is_empty(), id)
		RunState.remove_artifact(id)


func test_contextual_links_require_actual_partner_and_flag_conflicts() -> void:
	var before := FEEDBACK.preview(RunState, "ash_chalice")
	assert_true(before.rows.is_empty(), "Conditional kill radius is not permanent")
	assert_true(before.link.is_empty())
	RunState.add_artifact("ash_grimoire")
	var with_partner := FEEDBACK.preview(RunState, "ash_chalice")
	assert_eq(with_partner.link.title, RunState.get_artifact("ash_grimoire").title)
	assert_eq(with_partner.link.label, "СВЯЗКА")
	assert_string_contains(with_partner.impact, "Срабатывает после личного убийства.")
	var eclipsed := FEEDBACK.preview(RunState, "eclipse_shard")
	assert_eq(eclipsed.link.label, "КОМПРОМИСС")
	assert_true(eclipsed.link.conflict)
	var crown := FEEDBACK.preview(RunState, "broken_crown")
	assert_eq(crown.rows.size(), 3)
	for row in crown.rows:
		assert_eq(row.direction, 2, "Both loss and gain, no all-green presentation")
		assert_string_contains(row.text, "макс. HP")
		assert_string_contains(row.text, "урон")
	RunState.reset_run()
	RunState.choose_protagonist("knight")
	var solo := FEEDBACK.preview(RunState, "hermit_medallion")
	assert_eq(solo.rows.size(), 1)
	assert_eq(solo.rows[0].direction, 1)
	assert_true(FEEDBACK.preview(RunState, "ash_chalice").rows.is_empty())
	assert_eq(FEEDBACK.preview(RunState, "ash_chalice").headline, "ГЕРОЙ НЕ В ОТРЯДЕ")


func test_elite_preview_selection_is_read_only_then_one_claim_writes_table_checkpoint() -> void:
	RunState.add_artifact("shieldbond")
	RunState.claimed_upgrade_tiers.assign([0, 1, 2])
	RunState.active_card_id = "crypt_guard"
	RunState.last_battle_won = true
	var reward := REWARD.instantiate()
	add_child_autofree(reward)
	await get_tree().process_frame
	assert_eq(reward.reward_mode, "elite_artifact")
	var trophy = reward._elite_trophy
	var before := _snapshot()
	var index: int = reward.option_ids.find("dead_mans_shield")
	assert_gte(index, 0)
	trophy._cards[index].pressed.emit()
	assert_eq(_snapshot(), before)
	assert_string_contains(trophy._quote.text, "макс. HP")
	assert_string_contains(trophy._cards[index].accessibility_description, "СВЯЗКА")
	assert_eq(trophy._cards[index].tooltip_text, "")
	assert_eq(trophy._cards[index].get_node("Kind").text, "РЕЛИКВИЯ · РЫЦАРЬ")
	var detail := InputEventKey.new()
	detail.keycode = KEY_F
	detail.pressed = true
	trophy._cards[index].gui_input.emit(detail)
	assert_not_null(reward._details)
	assert_eq(reward._details.lore_body.text, trophy._cards[index].accessibility_description)
	trophy._confirm.pressed.emit()
	assert_eq(_snapshot(), before)
	reward._details.close()
	await get_tree().process_frame
	trophy._confirm.pressed.emit()
	trophy._confirm.pressed.emit()
	await get_tree().create_timer(0.32).timeout
	assert_true(reward.reward_completed)
	assert_true(reward.reward_input_locked)
	assert_true(RunState.has_artifact("dead_mans_shield"))
	assert_eq(RunState.artifact_ids.size(), 2)
	assert_eq(RunState.cards_resolved, 1)
	assert_not_null(reward._relic_receipt)
	if reward._relic_receipt == null:
		return
	var receipt = reward._relic_receipt
	assert_eq(receipt._art.texture, ArtifactArtCatalog.get_reliquary_texture("dead_mans_shield"))
	assert_eq(receipt._panel.get_node("RelicTitle").text, RunState.get_artifact("dead_mans_shield").title)
	assert_eq(receipt._panel.get_node("SaveStatus").text, "Прогресс сохранён.")
	var slot: Dictionary = _save.read_slot(RunState)
	assert_eq(slot.scene, SAVE.TABLE)
	assert_eq(slot.state.artifact_ids, RunState.artifact_ids)
	assert_true(slot.state.active_card_id.is_empty())
	assert_false(reward.has_meta("travel_navigation_started"), "Waits for acknowledgement")
	var committed := _snapshot()
	trophy._confirm.pressed.emit()
	assert_eq(_snapshot(), committed)
	# A standalone receipt below exercises the CTA without changing scenes.


func test_death_wager_claim_uses_same_receipt_and_conditional_values() -> void:
	RunState.add_artifact("ash_grimoire")
	RunState.pending_wager_artifact_id = "ash_chalice"
	RunState.claimed_upgrade_tiers.assign([0, 1, 2])
	RunState.active_card_id = "death_wager"
	RunState.last_battle_won = true
	var reward := REWARD.instantiate()
	add_child_autofree(reward)
	await get_tree().process_frame
	assert_eq(reward.reward_mode, "death_wager")
	assert_eq(reward.option_ids[1], "artifact:ash_chalice")
	reward._death_wager._buttons[1].grab_focus()
	assert_string_contains(reward._death_wager._quote.text, "СВЯЗКА")
	reward._death_wager._buttons[1].pressed.emit()
	await get_tree().create_timer(0.32).timeout
	assert_true(RunState.has_artifact("ash_chalice"))
	assert_eq(RunState.artifact_ids.size(), 2)
	assert_eq(RunState.cards_resolved, 1)
	assert_true(RunState.pending_wager_artifact_id.is_empty())
	assert_not_null(reward._relic_receipt)
	if reward._relic_receipt == null:
		return
	assert_eq(reward._relic_receipt._panel.get_node("ImpactHeading").text, "СРАБОТАЕТ ПО УСЛОВИЮ")
	assert_string_contains(reward._relic_receipt._panel.get_node("LinkTitle").text, "СВЯЗКА")
	assert_eq(_save.read_slot(RunState).state.artifact_ids, RunState.artifact_ids)


func test_receipt_layout_all_items_and_single_continue_even_after_save_failure() -> void:
	RunState.add_artifact("ash_grimoire")
	for id: String in RunState.ARTIFACT_PATHS:
		var data := FEEDBACK.preview(RunState, id)
		var pane := RECEIPT.new()
		add_child(pane)
		pane.build(data, 3, id != "broken_crown")
		await get_tree().process_frame
		assert_eq(pane._art.texture, ArtifactArtCatalog.get_reliquary_texture(id))
		for child in pane._panel.get_children():
			if child is Label:
				assert_lte(float(child.get_line_count() * child.get_line_height()), child.size.y + 1.0, id + " · " + child.name + " " + child.text)
				assert_gte(child.get_theme_font_size("font_size"), 11)
				assert_true(Rect2(Vector2.ZERO, pane._panel.size).encloses(child.get_rect()), id)
		if id == "broken_crown":
			assert_string_contains(pane._panel.get_node("SaveStatus").text, "Не удалось сохранить")
		var calls := [0]
		pane.continued.connect(func(): calls[0] += 1)
		pane._continue.pressed.emit()
		pane._continue.pressed.emit()
		assert_eq(calls[0], 1)
		assert_true(pane._continue.disabled)
		pane.queue_free()
		await get_tree().process_frame


func test_ux08_all_development_projections_match_actual_claim() -> void:
	RunState.add_artifact("sanguine_whetstone")
	RunState.add_rescue_scar("mage")
	for id: String in RunState.HERO_UPGRADE_PATHS:
		var upgrade := RunState.get_hero_upgrade(id)
		var role := upgrade.target_role
		var original := _snapshot()
		var projected := RunState.get_effective_hero_stats(role, 0.0, null, upgrade)
		assert_eq(_snapshot(), original, id + " read-only projection")
		assert_true(RunState.add_hero_upgrade(id), id)
		assert_eq(RunState.get_effective_hero_stats(role), projected, id + " exact combat stats")
		assert_eq(RunState.get_effective_hero_stats(role, 0.0, null, upgrade), projected, id + " no double stack")
	# Repeat solo Mage to cover the party multiplier and HP floor.
	RunState.reset_run()
	RunState.choose_protagonist("mage")
	var glass := RunState.get_hero_upgrade("mage_glass_heart")
	var solo := RunState.get_effective_hero_stats("mage", 0.0, null, glass)
	assert_true(RunState.add_hero_upgrade("mage_glass_heart"))
	assert_eq(RunState.get_effective_hero_stats("mage"), solo)
	print("UX08_DEVELOPMENT_PROJECTION_CHECKED")

func test_elite_preview_falls_back_for_legacy_or_unavailable_choices() -> void:
	RunState.claimed_upgrade_tiers.assign([0, 1, 2])
	RunState.active_card_id = "crypt_guard"
	RunState.last_battle_won = true
	RunState.add_artifact("dead_mans_shield")
	for hint in [null, "dead_mans_shield", "unknown_relic", 42]:
		var data: Dictionary = _save.snapshot(RunState, SAVE.REWARD, "elite_artifact")
		if hint != null:
			data.elite_preview = hint
		assert_eq(_save.continue_scene(RunState, data), SAVE.REWARD)
		var reward := REWARD.instantiate()
		add_child_autofree(reward)
		assert_eq(reward.elite_preview_id(), reward.option_ids[0])
		assert_ne(reward.elite_preview_id(), "dead_mans_shield")
		assert_eq(RunState.artifact_ids, ["dead_mans_shield"])
		assert_eq(RunState.cards_resolved, 0)
		reward.queue_free()
		await get_tree().process_frame
