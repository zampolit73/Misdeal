extends GutTest
const ART := preload("res://scripts/ui/card_art_catalog.gd")
const UPGRADES := ["knight_iron_oath", "knight_executioner", "knight_cleaver", "ranger_arrowstorm", "ranger_longshot", "ranger_beast_trail", "mage_glass_heart", "mage_overload", "mage_wildfire"]

func after_each() -> void:
	RunState.reset_run()

func _party() -> void:
	RunState.reset_run()
	RunState.choose_protagonist("knight")
	RunState.recruit_companion("ranger", "visual regression")
	RunState.recruit_companion("mage", "visual regression")

func _open(path: String) -> Control:
	var scene := load(path).instantiate() as Control
	add_child_autofree(scene)
	return scene

func _snapshot() -> Array:
	return [RunState.gold, RunState.hero_upgrade_ids.duplicate(), RunState.artifact_ids.duplicate(), RunState.party_roles.duplicate(), RunState.cards_resolved]

func test_approved_artwork_is_unchanged_including_all_three_live_hero_sources() -> void:
	var locks: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://docs/qa/visual_polish/art-locks.json"))
	assert_gte(locks.size(),20)
	for path in locks:
		var bytes := FileAccess.get_file_as_bytes("res://" + path)
		if locks[path].base64: bytes = Marshalls.base64_to_raw(bytes.get_string_from_utf8())
		var hash := HashingContext.new()
		hash.start(HashingContext.HASH_SHA256)
		hash.update(bytes)
		assert_eq(hash.finish().hex_encode(), locks[path].sha256, path)

func test_all_nine_reward_effects_fit_both_lines_inside_actual_painted_strip() -> void:
	_party()
	RunState.active_card_id = "bone_patrol"
	var reward := _open("res://scenes/reward/reward.tscn")
	await get_tree().process_frame
	for id in UPGRADES:
		reward.call("_set_upgrade_card",0,id,RunState.get_hero_upgrade(id))
		await get_tree().process_frame
		await get_tree().process_frame
		var label := reward.get_node("Rewards/BloodCoin/QuickEffect") as Label
		assert_true(Rect2(20,254,252,58).encloses(label.get_rect()),id)
		assert_lte(label.get_line_count(),2,id)
		assert_lte(label.get_line_count() * label.get_theme_font("font").get_height(label.get_theme_font_size("font_size")),label.size.y + 0.1,id)
		assert_gte(label.get_theme_font_size("font_size"),10)
	assert_eq(reward.get_node("BackdropReadouts/Deck").text,"%02d" % RunState.remaining_card_ids.size())
	assert_eq(reward.get_node("BackdropReadouts/Context").mouse_filter,Control.MOUSE_FILTER_IGNORE)
	assert_eq(reward.get_node("WizardBackdrop").get("webp_path"),"res://assets/pixel/table/d416_clean_center/table_clean.webp")

func test_reward_full_reader_preserves_state_owns_keyboard_focus_and_blocks_choice_behind_it() -> void:
	_party()
	RunState.active_card_id = "bone_patrol"
	var reward := _open("res://scenes/reward/reward.tscn")
	await get_tree().process_frame
	var button := reward.get_node("HeroDevelopment/Option0") as Button
	button.grab_focus()
	var before := _snapshot()
	var input := InputEventKey.new()
	input.keycode = KEY_F
	input.pressed = true
	button.gui_input.emit(input)
	var reader := reward.get("_details") as Control
	assert_not_null(reader)
	assert_eq(reader.get_node("Frame/FullDescription").text,button.accessibility_description)
	assert_eq(button.tooltip_text, "")
	assert_eq(get_viewport().gui_get_focus_owner(),reader.get_node("Frame/CloseButton"))
	await get_tree().process_frame
	var bottom := InputEventKey.new()
	bottom.pressed = true
	bottom.keycode = KEY_END
	reader.call("_input", bottom)
	var bar := (reader.get_node("Frame/FullDescription") as RichTextLabel).get_v_scroll_bar()
	assert_almost_eq(bar.value,maxf(bar.min_value,bar.max_value-bar.page),0.1)
	reward.call("_on_reward_button_pressed",0)
	assert_eq(_snapshot(),before)
	reader.call("close")
	await get_tree().process_frame
	assert_eq(get_viewport().gui_get_focus_owner(),button)
	assert_eq(_snapshot(),before)

func test_shop_uses_real_offer_art_and_resolved_states_match_a_real_purchase() -> void:
	_party()
	RunState.gold = 100
	RunState.active_card_id = "gravedigger_shop"
	var shop := _open("res://scenes/event/act_choice.tscn")
	var button := shop.get_node("Panel/Choices/ChoiceA") as Button
	var id := String(button.get_meta("choice_upgrade_id",""))
	assert_false(id.is_empty())
	assert_true(button.get_node("ChoiceArt").texture.get_image().get_data() == ART.get_upgrade_texture(id).get_image().get_data())
	var price := RunState.get_gravedigger_shop_price()
	var before := _snapshot()
	button.pressed.emit()
	assert_eq(RunState.gold,100-price)
	assert_true(RunState.has_hero_upgrade(id))
	assert_eq(button.get_node("Copy/Availability").text,"ВЫБРАНО")
	for name in ["ChoiceA","ChoiceB","ChoiceC"]:
		var offer := shop.get_node("Panel/Choices/"+name) as Button
		assert_true(offer.disabled)
		assert_false(offer.get_node("Copy/Availability").text.contains("ДОСТУПНО"))
	var after := _snapshot()
	shop.get("choice_view").show_result(shop.get_node("Panel/ContinueButton"))
	assert_eq(_snapshot(),after)
	assert_ne(before,after)
	var backdrop := shop.get_node("FeatureSceneArt") as TextureRect
	assert_true(backdrop.visible)
	assert_not_null(backdrop.texture)

func test_resolved_story_choices_do_not_advertise_available_actions() -> void:
	_party()
	RunState.active_card_id = "moon_seal"
	var event := _open("res://scenes/event/act_choice.tscn")
	event.get_node("Panel/Choices/ChoiceA").pressed.emit()
	assert_eq(event.get_node("Panel/Choices/ChoiceA/Copy/Availability").text, "ВЫБРАНО")
	for name in ["ChoiceB", "ChoiceC", "LeaveButton"]:
		var card := event.get_node("Panel/Choices/" + name) as Button
		assert_true(card.disabled)
		assert_eq(card.get_node("Copy/Availability").text, "")
	assert_true(event.get_node("Panel/ContinueButton").visible)

func test_full_run_summary_scrolls_inside_its_panel_and_leaves_new_run_clear() -> void:
	_party()
	for id in UPGRADES: RunState.add_hero_upgrade(id)
	for id in ["dead_mans_shield","cracked_focus","broken_crown","blind_quiver"]: RunState.add_artifact(id)
	var before := _snapshot()
	var ending := _open("res://scenes/run_end/run_end.tscn")
	await get_tree().create_timer(0.8).timeout
	var scroll := ending.get_node("SummaryScroll") as ScrollContainer
	var label := scroll.get_node("Summary") as Label
	assert_gt(label.size.y,scroll.size.y)
	assert_true(Rect2(633, 509, 618, 50).encloses(scroll.get_global_rect()))
	assert_false(scroll.get_global_rect().intersects((ending.get_node("NewRunButton") as Control).get_global_rect()))
	for id in UPGRADES: assert_true(label.text.contains(RunState.get_hero_upgrade(id).title))
	scroll.scroll_vertical = 100000
	await get_tree().process_frame
	assert_gt(scroll.scroll_vertical,0)
	assert_true(ending.get_node("Details/LastDeal/Copy").text.contains("Последняя сделка"))
	assert_eq(_snapshot(),before)

func test_story_and_merchant_effect_paragraphs_keep_the_entire_real_modifier_visible() -> void:
	_party()
	RunState.gold = 100
	RunState.active_card_id = "blood_ledger"
	var event := _open("res://scenes/event/act_choice.tscn")
	await get_tree().process_frame
	var button := event.get_node("Panel/Choices/ChoiceA") as Button
	var id := String(button.get_meta("choice_upgrade_id",""))
	assert_false(id.is_empty())
	var detail := button.get_node("Copy/Outcome") as Label
	assert_true(detail.text.contains(RunState.get_hero_upgrade(id).description))
	assert_lte(detail.get_line_count() * detail.get_theme_font("font").get_height(detail.get_theme_font_size("font_size")),detail.size.y)
	RunState.active_card_id = "gravedigger_shop"
	var shop := _open("res://scenes/event/act_choice.tscn")
	await get_tree().process_frame
	var offer := shop.get_node("Panel/Choices/ChoiceA") as Button
	var upgrade := RunState.get_hero_upgrade(String(offer.get_meta("choice_upgrade_id","")))
	var body := offer.get_node("Copy/Outcome") as Label
	assert_true(body.text.contains(upgrade.description))
	assert_lte(body.get_line_count() * body.get_theme_font("font").get_height(body.get_theme_font_size("font_size")),body.size.y)

func test_victory_action_draws_in_front_of_its_result_scrim() -> void:
	_party()
	RunState.active_card_id = "bone_patrol"
	RunState.select_encounter("res://resources/encounters/bone_patrol.tres")
	var battle := _open("res://scenes/battle/battle.tscn")
	battle.call("_finish_battle",true)
	var button := battle.get_node("ResultOverlay/ContinueButton") as Button
	var page := battle.get_node("ResultOverlay/VictoryJourney") as Control
	assert_false(battle.get_node("ResultOverlay/ResultScrim").visible)
	assert_true(button.is_visible_in_tree() and page.is_visible_in_tree())
	assert_false(button.disabled)
	assert_true(button.get_canvas() == page.get_canvas())
	assert_gt(button.z_index, page.z_index)
	assert_true(page.get_rect().encloses(button.get_rect()), "Victory action lies within the walk")
	assert_eq(button.position - page.position, Vector2(60, 596))
	assert_lt(button.get_rect().end.x, page.position.x + 640, "Action stays clear of the party")
	assert_false(button.pressed.get_connections().is_empty())


func test_legacy_reward_panels_use_the_actual_illustrations_not_adjacent_tiles() -> void:
	var source := Image.new()
	assert_eq(source.load_webp_from_buffer(FileAccess.get_file_as_bytes(ART.UI_ATLAS_PATH)), OK)
	var expected := {
		"bonus_upgrade": Rect2i(211, 392, 174, 188),
		"empty_cache": Rect2i(405, 392, 201, 188),
	}
	for id: String in expected:
		var texture := ART.get_reward_texture(id) as AtlasTexture
		assert_not_null(texture, id)
		if texture == null:
			continue
		assert_true(texture.filter_clip, id)
		assert_eq(Rect2i(texture.region), expected[id], id)
		assert_eq(texture.get_image().get_data(), source.get_region(expected[id]).get_data(), id)


func test_exhausted_elite_reliquary_describes_gold_without_offering_a_relic() -> void:
	_party()
	RunState.active_card_id = "crypt_guard"
	RunState.last_battle_won = true
	RunState.claimed_upgrade_tiers.assign([0, 1, 2])
	RunState.artifact_ids.assign(RunState.ARTIFACT_PATHS.keys())
	var before := _snapshot()
	var reward := _open("res://scenes/reward/reward.tscn")
	await get_tree().process_frame
	assert_eq(reward.option_ids[0], "elite_gold")
	assert_true(reward.summary_label.text.contains("золото"))
	assert_false(reward.summary_label.text.contains("одну реликвию"))
	assert_eq(_snapshot(), before)
