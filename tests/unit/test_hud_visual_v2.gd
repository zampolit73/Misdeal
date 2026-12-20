extends GutTest

const TABLE := preload("res://scenes/table/table.tscn")
const BATTLE := preload("res://scenes/battle/battle.tscn")
const ROAD := preload("res://scripts/core/act2_southern_road_run.gd")
const ROAD_BATTLE := preload("res://scripts/dev/act2_deck_battle.gd")
const HUD := preload("res://scripts/ui/hud_visual_v2.gd")
const MENU := preload("res://scripts/ui/system_dialog.gd")
const SAVE := preload("res://scripts/core/run_save_service.gd")
var _old_save_path := ""


func before_each() -> void:
	_old_save_path = SAVE.instance().path
	SAVE.instance().path = ""
	RunState.reset_run()
	RunState.choose_protagonist("knight")


func after_each() -> void:
	SAVE.instance().path = _old_save_path
	RunState.reset_run()


func _table() -> Control:
	var table := TABLE.instantiate() as Control
	add_child_autofree(table)
	return table


func _battle(id: String) -> Control:
	RunState.active_card_id = id
	RunState.select_encounter("res://resources/encounters/%s.tres" % id)
	var battle := BATTLE.instantiate() as Control
	add_child_autofree(battle)
	return battle


func _plate(panel: Panel, bounds: Rect2) -> void:
	assert_eq(panel.get_rect(), bounds)
	var style := panel.get_theme_stylebox("panel") as StyleBoxTexture
	assert_not_null(style)
	assert_eq(style.texture, MENU.plate_style(MENU.SECONDARY).texture)
	assert_eq(style.texture.get_image().get_pixel(0, 0).a, 0.0)
	var chrome := panel.get_node_or_null("_MisdealChrome") as CanvasItem
	assert_true(chrome == null or not chrome.visible)


func _frame_free(panel: Panel, bounds: Rect2) -> void:
	assert_eq(panel.get_rect(), bounds)
	assert_true(panel.get_theme_stylebox("panel") is StyleBoxEmpty)
	var chrome := panel.get_node_or_null("_MisdealChrome") as CanvasItem
	assert_true(chrome == null or not chrome.visible)


func _fits(outer: Control, child: Control) -> void:
	assert_true(outer.get_global_rect().encloses(child.get_global_rect()), child.name)


func test_table_grouped_actual_metrics_and_legacy_contour_coverage() -> void:
	var table := _table()
	await get_tree().process_frame
	await get_tree().process_frame
	var panel := table.get_node("HudPanel") as Panel
	var wizard := table.get_node("WizardLinePanel") as Panel
	_plate(panel, Rect2(312, 13, 656, 54))
	_plate(wizard, Rect2(336, 66, 608, 40))
	assert_true(panel.get_rect().encloses(Rect2(326, 26, 628, 35)), "Old baked stats and finials covered")
	assert_true(wizard.get_rect().encloses(Rect2(348, 68, 584, 33)), "Old baked dialogue and finials covered")
	assert_false(table.stats_label.visible)
	for index in range(5):
		var value := panel.get_node("MetricValue%d" % index) as Label
		assert_eq(value.text, ["1/12", "0", "1/3", "0", "0"][index])
		assert_true(value.visible)
		_fits(panel, value)
		assert_true(value.get_theme_font_size("font_size") >= 21)
		_fits(panel, panel.get_node("MetricName%d" % index))
	assert_eq(wizard.get_node("Speaker").text, "ВОЛШЕБНИК")
	_fits(wizard, table.wizard_line)
	assert_almost_eq(table.offer_a_button.size, Vector2(211 if OS.get_environment("MISDEAL_CARDS51") == "0" else 185, 338), Vector2(0.01, 0.01))
	assert_almost_eq(table.offer_b_button.size, Vector2(211 if OS.get_environment("MISDEAL_CARDS51") == "0" else 185, 338), Vector2(0.01, 0.01))


func test_table_command_row_fits_shortcut_and_both_hold_states() -> void:
	var table := _table()
	await get_tree().process_frame
	await get_tree().process_frame
	var spread := table.get_node("FateSpreadButton") as Button
	var shortcut := spread.get_node("ShortcutKey") as Label
	assert_eq(shortcut.text, "R")
	assert_eq(shortcut.mouse_filter, Control.MOUSE_FILTER_IGNORE)
	_fits(spread, shortcut)
	for path in ["Cards/HoldAButton", "Cards/HoldBButton"]:
		var hold := table.get_node(path) as Button
		assert_eq(hold.position.y, spread.position.y)
		assert_eq(hold.size.y, spread.size.y)
		assert_false(hold.get_rect().intersects(spread.get_rect()))
		assert_eq(hold.get_theme_font("font"), spread.get_theme_font("font"))
		var room := hold.size.x - hold.get_theme_stylebox("normal").get_minimum_size().x
		for caption in ["Удержать", "Удержано"]:
			var extent := hold.get_theme_font("font").get_string_size(caption, HORIZONTAL_ALIGNMENT_CENTER, -1, hold.get_theme_font_size("font_size"))
			assert_lte(extent.x, room, caption)
			assert_lte(extent.y, hold.size.y, caption)


func test_table_live_conditions_reflow_without_moving_dialogue_and_full_copy() -> void:
	var table := _table()
	var panel := table.get_node("HudPanel") as Panel
	var wizard := table.get_node("WizardLinePanel") as Panel
	var wizard_bounds := wizard.get_rect()
	RunState.cards_resolved = 7
	RunState.gold = 135
	RunState.wizard_debt_active = true
	RunState.wizard_mark_danger_active = true
	RunState.sacrifice_order_ready = true
	RunState.defiance_order_ready = true
	RunState.held_card_id = "bone_patrol"
	RunState.oath_rank = 1
	HUD.refresh_table_stats(table)
	var conditions := panel.get_node("RunConditions") as Label
	var full: String = RunState.get_run_condition_text()
	assert_eq(conditions.text, full)
	assert_eq(conditions.tooltip_text, full)
	assert_true(conditions.visible)
	assert_eq(panel.get_node("MetricValue0").text, "8/12")
	assert_eq(panel.get_node("MetricValue1").text, "135")
	assert_eq(wizard.get_rect(), wizard_bounds)
	assert_true(panel.get_rect().end.y <= wizard.position.y + 1)
	var long_line := "Волшебник запомнит каждый из твоих поступков, каждую сделку и каждого оставленного спутника. ".repeat(4)
	table._set_wizard_line(long_line)
	await get_tree().process_frame
	await get_tree().process_frame
	assert_eq(table.wizard_line.text, long_line)
	assert_eq(table.wizard_line.tooltip_text, long_line)
	assert_lte(table.wizard_line.get_visible_line_count(), 2)
	_fits(wizard, table.wizard_line)
	_fits(panel, conditions)
	RunState.cards_resolved = 12
	HUD.refresh_table_stats(table)
	assert_eq(panel.get_node("MetricValue0").text, RunState.get_progress_text())


func test_battle_solo_header_exact_guidance_and_actual_modifiers() -> void:
	RunState.cards_resolved = 1
	var battle := _battle("grave_crossfire")
	await get_tree().process_frame
	await get_tree().process_frame
	_frame_free(battle.top_hud_panel, Rect2(20, 6, 910, 123))
	_frame_free(battle.run_hud_panel, Rect2(930, 42, 330, 94))
	assert_eq(battle.title_label.text, battle.encounter.title.to_upper())
	assert_false(battle.status_label.text.begins_with(battle.encounter.title.to_upper() + " — "))
	assert_true(battle.status_label.text.contains("два лучника") or battle.status_label.text.contains("Два лучника"))
	assert_eq(battle.deal_label.text, "КАРТА 2/12")
	var modifiers: Label = battle.run_condition_label
	assert_eq(modifiers.get_node("ModifierName0").text, "СОЛО")
	assert_eq(modifiers.get_node("ModifierValue0").text, "HP ×2.2 · УРОН ×1.9 · АТАКИ ×1.25")
	assert_eq(modifiers.get_node("ModifierName1").text, "ВРАГИ")
	assert_eq(modifiers.get_node("ModifierValue1").text, "HP −18% · УРОН −20%")
	assert_eq(modifiers.tooltip_text, battle._build_battle_condition_text())
	assert_false(modifiers.get_node("MoreModifiers").visible)
	_fits(battle.top_hud_panel, battle.title_label)
	_fits(battle.top_hud_panel, battle.status_label)
	_fits(battle.run_hud_panel, modifiers)
	for node in ["ModifierName0", "ModifierValue0", "ModifierName1", "ModifierValue1"]:
		_fits(modifiers, modifiers.get_node(node))
	assert_false(battle.top_hud_panel.get_node("DS3PaintedBanner").visible)
	assert_false(battle.run_hud_panel.get_node("DS3PaintedMedallion").visible)
	assert_eq(battle.arena_visual.get_rect(), Rect2(20, 96, 1240, 478))
	assert_eq(battle.bottom_hud_panel.position, Vector2(251, 575))
	battle._hide_preparation_hud()
	assert_false(modifiers.get_node("ModifierValue0").is_visible_in_tree())
	_frame_free(battle.run_hud_panel, Rect2(930, 42, 330, 43))
	assert_true(battle.run_hud_panel.get_node("ProgressRule").visible)
	var shade: TextureRect = battle.get_node("BattleHeaderShade")
	assert_eq(shade.get_rect(), Rect2(0, 0, 1280, 236))
	assert_eq(shade.mouse_filter, Control.MOUSE_FILTER_IGNORE)
	assert_gt(shade.texture.gradient.sample(0.0).a, 0.8)
	assert_eq(shade.texture.gradient.sample(1.0).a, 0.0)
	assert_lt(shade.get_index(), battle.top_hud_panel.get_index())
	assert_eq(battle.title_label.horizontal_alignment, HORIZONTAL_ALIGNMENT_CENTER)
	assert_eq(battle.title_label.get_rect().get_center().x, 640.0)
	assert_eq(battle.deal_label.get_rect().get_center().x, 640.0)
	assert_false(battle.has_node("PartyCaptionPlate"))


func test_duo_and_trio_modifier_data_and_long_battle_status() -> void:
	RunState.recruit_companion("ranger", "HUD test")
	RunState.wizard_debt_active = true
	RunState.wizard_mark_danger_active = true
	var battle := _battle("iron_wall")
	var modifiers: Label = battle.run_condition_label
	assert_eq(modifiers.get_node("ModifierName0").text, "ДУО")
	assert_eq(modifiers.get_node("ModifierValue0").text, "HP +50% · УРОН +45%")
	assert_true(modifiers.get_node("MoreModifiers").visible)
	assert_true(modifiers.tooltip_text.contains("ДОЛГ • ВРАГИ +25%"))
	assert_true(modifiers.tooltip_text.contains("ПЕЧАТЬ • ВРАГИ +15%"))
	_fits(modifiers, modifiers.get_node("MoreModifiers"))
	var message := "ПОГРЕБАЛЬНАЯ ПРОЦЕССИЯ — жрец готовит «Последний обряд». Пока он жив, павший гробоносец может подняться ещё раз. Прервите ритуал!"
	battle._set_status(message)
	await get_tree().process_frame
	await get_tree().process_frame
	assert_eq(battle.status_label.text, message)
	assert_lte(battle.status_label.get_visible_line_count(), 3)
	_fits(battle.top_hud_panel, battle.status_label)
	# Presentation only: feed the genuine trio format using live RunState.
	RunState.recruit_companion("mage", "HUD test")
	var full: String = battle._build_battle_condition_text()
	HUD.present_modifiers(battle, full)
	assert_eq(modifiers.get_node("ModifierName0").text, "ОТРЯД 3/3")
	assert_eq(modifiers.get_node("ModifierValue0").text, "HP +20% · УРОН +20%")
	assert_true(modifiers.get_node("ModifierName1").visible)
	assert_eq(modifiers.get_node("ModifierValue1").text, "100% (БАЗОВОЕ)")
	assert_eq(modifiers.tooltip_text, full)


func test_act2_screenshot_encounters_fit_real_progress_and_wave_copy() -> void:
	for id in ["act2_pine_marks", "act2_white_dust", "act2_three_stone_knocks", "act2_snare_on_trail", "act2_watchtower_whistle"]:
		RunState.reset_run()
		RunState.choose_protagonist("ranger")
		RunState.recruit_companion("knight", "HUD test")
		RunState.recruit_companion("mage", "HUD test")
		var battle := BATTLE.instantiate() as Control
		battle.set_script(ROAD_BATTLE)
		for card: Dictionary in ROAD.CATALOG.data:
			if card.id == id:
				battle.road_card = card
				break
		battle.road_facts = {}
		battle.isolated_encounter_review = true
		battle.campaign_result_callback = func(_won): pass
		add_child_autofree(battle)
		await get_tree().process_frame
		assert_eq(battle.title_label.text, String(battle.road_card.title).to_upper())
		assert_eq(battle.deal_label.text, "АКТ II · ЮЖНАЯ ДОРОГА")
		_assert_single_line(battle.deal_label)
		_assert_single_line(battle.title_label)
		_assert_single_line(battle.enemy_label)
		_fits(battle.top_hud_panel, battle.deal_label)
		_fits(battle.run_hud_panel, battle.enemy_label)
		battle._hide_preparation_hud()
		_frame_free(battle.run_hud_panel, Rect2(930, 42, 330, 43))
		assert_false(battle.run_hud_panel.get_rect().intersects(battle.wizard_commentary_panel.get_rect()))
		assert_false(battle.get_node("PartyLabel").get_rect().intersects(battle.wizard_commentary_panel.get_rect()))
		assert_false(battle.status_label.get_rect().intersects(battle.wizard_commentary_panel.get_rect()))
		if is_instance_valid(battle.role_notice):
			assert_false(battle.role_notice.get_rect().intersects(battle.wizard_commentary_panel.get_rect()))
			assert_false(battle.role_notice.get_rect().intersects(battle.status_label.get_rect()))
		if is_instance_valid(battle.objective_panel):
			assert_false(battle.objective_panel.get_rect().intersects(battle.wizard_commentary_panel.get_rect()))
		if id == "act2_three_stone_knocks":
			assert_eq(battle.enemy_label.text, "ВОЛНА I / II · ДЕЗЕРТИРЫ")
			battle._begin_wave_intermission()
			assert_true(battle.wave_intermission)
			assert_eq(battle.enemy_label.text, "ВОЛНА I / II — ОТБИТА")
		else:
			assert_eq(battle.enemy_label.text, "ДЕЗЕРТИРЫ")
			battle._show_wizard_line("Ну же. Покажите мне, зачем я вас вернул.")
		await get_tree().process_frame
		_assert_single_line(battle.enemy_label)
		_fits(battle.run_hud_panel, battle.enemy_label)
		_fits(battle.wizard_commentary_panel, battle.wizard_commentary_label)
		assert_true(battle.wizard_commentary_panel.get_theme_stylebox("panel") is StyleBoxEmpty)
		assert_eq(battle.wizard_commentary_panel.get_node("Speaker").text, "ВОЛШЕБНИК")
		assert_false(battle.wizard_commentary_panel.get_node("Speaker").get_global_rect().intersects(battle.wizard_commentary_label.get_global_rect()))
		assert_false(battle.wizard_commentary_label.text.begins_with("ВОЛШЕБНИК:"))
		assert_false(battle.wizard_commentary_label.text.is_empty())
		assert_lte(battle.wizard_commentary_label.get_visible_line_count(), 2)
		battle.queue_free()
		await get_tree().process_frame


func _assert_single_line(label: Label) -> void:
	var width := label.get_theme_font("font").get_string_size(label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, label.get_theme_font_size("font_size")).x
	assert_lte(width, label.size.x, label.text)


func test_cinematic_header_fits_authored_encounter_titles_and_progress() -> void:
	var battle := _battle("bone_patrol")
	await get_tree().process_frame
	for card: Dictionary in ROAD.CATALOG.data:
		if not card.has("fight"):
			continue
		battle.title_label.text = String(card.title).to_upper()
		HUD.fit_battle_title(battle.title_label)
		_assert_single_line(battle.title_label)
		assert_false(battle.title_label.get_rect().intersects(battle.enemy_label.get_rect()), card.id)
	for path in DirAccess.get_files_at("res://resources/encounters"):
		if not path.ends_with(".tres"):
			continue
		var encounter := load("res://resources/encounters/" + path) as EncounterData
		if encounter == null:
			continue
		battle.title_label.text = encounter.title.to_upper()
		HUD.fit_battle_title(battle.title_label)
		_assert_single_line(battle.title_label)
		_fits(battle.top_hud_panel, battle.title_label)
	for progress in ["КАРТА 12/12", "КАРТА XIII", "АКТ II · ЮЖНАЯ ДОРОГА", "АКТ II · ПРОБНЫЙ БОЙ"]:
		battle.deal_label.text = progress
		HUD.fit_battle_progress(battle.deal_label)
		_assert_single_line(battle.deal_label)
		assert_false(battle.deal_label.get_rect().intersects(battle.title_label.get_rect()), progress)


func test_hall_d_keeps_live_metrics_clear_of_hood_and_restores_painted_view() -> void:
	var table := _table()
	await get_tree().process_frame
	var panel := table.get_node("HudPanel") as Panel
	var wizard := table.get_node("WizardLinePanel") as Panel
	var voice := table.get_node("WizardLine") as Label
	var offers := RunState.current_offer_ids.duplicate()
	table._set_wizard_line(HUD.FIRST_HINT)
	for cycle in 2:
		HUD.set_table_hall(table, true)
		HUD.set_table_hall(table, true)
		assert_eq(voice.text, HUD.FIRST_QUOTE)
		assert_gt(voice.position.y, table.get_node("FateSpreadButton").get_rect().end.y)
		assert_lt(voice.get_rect().end.y, 329.0)
		assert_false(wizard.get_node("Speaker").visible)
		assert_eq(panel.mouse_filter, Control.MOUSE_FILTER_IGNORE)
		for i in range(1, 5):
			var icon := panel.get_node("HallDecor/Icon%d" % i) as TextureRect
			var count := panel.get_node("MetricValue%d" % i) as Label
			assert_not_null(icon.texture)
			assert_eq(icon.tooltip_text, count.tooltip_text)
			assert_true(icon.tooltip_text.contains(HUD.METRIC_NAMES[i].capitalize()))
			assert_gt(icon.position.x, 850.0)
			assert_lte(icon.get_rect().end.x, count.position.x)
			assert_lt(count.get_rect().end.x, HUD.RESOURCE_EDGES[i] * 1.0)
			assert_false(panel.get_node("MetricName%d" % i).visible)
		RunState.gold = 135 + cycle
		RunState.cards_resolved = 9
		RunState.wizard_debt_active = true
		HUD.refresh_table_stats(table)
		assert_eq(panel.get_node("MetricValue0").text, "10/12")
		assert_eq(panel.get_node("MetricValue1").text, str(RunState.gold))
		assert_true(panel.get_node("RunConditions").visible)
		assert_eq(panel.get_node("RunConditions").tooltip_text, RunState.get_run_condition_text())
		assert_gt(panel.get_node("RunConditions").position.x, 800.0)
		HUD.set_table_hall(table, false)
		_plate(wizard, HUD.TABLE_WIZARD)
		assert_eq(voice.text, HUD.FIRST_HINT)
		assert_false(panel.has_node("HallDecor"))
		assert_true(panel.get_node("MetricName4").visible)
		assert_true(panel.get_node("MetricValue4").visible)
		assert_eq(RunState.current_offer_ids, offers)
