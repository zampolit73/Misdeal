extends GutTest

const ACT := preload("res://scenes/event/act_choice.tscn")
const WELL := preload("res://scenes/event/whispering_well.tscn")
const SKIN := preload("res://scripts/ui/unified_card_skin.gd")
const C10 := preload("res://scripts/ui/chapel_card.gd")
const EVENT_SKIN := preload("res://scripts/ui/event_choice_skin.gd")


func after_each() -> void:
	RunState.reset_run()


func test_every_production_event_has_readable_cards_for_solo_and_trio() -> void:
	var total := 0
	for path in DirAccess.get_files_at("res://resources/cards"):
		if not path.ends_with(".tres"):
			continue
		var definition := load("res://resources/cards/" + path) as RunCardData
		if definition == null or definition.target_path not in [ACT.resource_path, WELL.resource_path]:
			continue
		total += 1
		for party_size in [1, 3]:
			_reset(definition.card_id, 100, "ranger" if definition.card_id == "jack" else "knight")
			if party_size == 3:
				for role in ["knight", "ranger", "mage"]:
					if RunState.can_recruit_companion(role):
						RunState.recruit_companion(role, "QA")
			var event := _open(WELL if definition.target_path == WELL.resource_path else ACT)
			await get_tree().process_frame
			var row := event.get_node("Choices" if definition.target_path == WELL.resource_path else "Panel/Choices") as HBoxContainer
			assert_eq(row.get_global_rect(), Rect2(96, 169, 1088, 454), definition.card_id)
			var surface := row.get_parent()
			var event_heading := surface.get_node("Title") as Label
			var speech := surface.get_node("WizardLine") as Label
			var story := surface.get_node("Description") as Label
			assert_eq(event_heading.get_theme_font("font"), EVENT_SKIN.EVENT_TITLE)
			assert_eq(speech.get_theme_font("font"), EVENT_SKIN.EVENT_VOICE)
			assert_eq(story.get_theme_font("font"), EVENT_SKIN.EVENT_STORY)
			assert_lte(EVENT_SKIN.EVENT_TITLE.get_string_size(event_heading.text, HORIZONTAL_ALIGNMENT_LEFT, -1, event_heading.get_theme_font_size("font_size")).x, event_heading.size.x)
			assert_lte(story.get_rect().end.y, row.position.y)
			assert_eq(story.get_visible_line_count(), mini(2, story.get_line_count()), definition.card_id)
			assert_eq(surface.get_node("EventHeader/NarrativePrint").mouse_filter, Control.MOUSE_FILTER_IGNORE)
			var visible_cards := 0
			var row_expansion := -1
			for card: Button in row.get_children():
				if not card.visible:
					continue
				visible_cards += 1
				var expansion := int(card.get_meta("decision_copy_expansion", 0))
				assert_between(expansion, 0, EVENT_SKIN.COPY_EXPANSION)
				if row_expansion == -1:
					row_expansion = expansion
				assert_eq(expansion, row_expansion, "One common copy layout per row")
				var art := card.get_node("ChoiceArt") as TextureRect
				assert_not_null(art.texture, definition.card_id)
				var frame := card.get_node_or_null("DecisionFrame") as TextureRect
				assert_not_null(frame, definition.card_id)
				if frame != null:
					assert_eq(frame.get_global_rect(), card.get_global_rect(), definition.card_id)
					assert_eq(frame.mouse_filter, Control.MOUSE_FILTER_IGNORE)
					assert_eq(frame.texture, EVENT_SKIN.decision_face())
					assert_eq(frame.texture, C10.CHAPEL.FACE)
					assert_null(card.get_node_or_null("DecisionWear"))
					assert_lt(frame.get_index(), art.get_index())
					var dividers := card.find_children("TitleEngraving", "TextureRect", true, false)
					assert_eq(dividers.size(), 1, definition.card_id)
					if dividers.size() == 1:
						assert_eq(dividers[0].mouse_filter, Control.MOUSE_FILTER_IGNORE)
					for heading_path in ["ActionType", "Copy/CostHeader", "Copy/EffectHeader", "Copy/RewardHeader"]:
						var heading := card.get_node_or_null(heading_path) as Label
						if heading != null:
							assert_eq(heading.get_line_count(), 1, heading.text)
							assert_eq(heading.get_visible_line_count(), 1, heading.text)
					assert_not_null(frame.get_node_or_null("PaperStock"))
					assert_true(SKIN.is_open_face(frame))
					var aperture := card.get_node("DecisionPrintedAperture") as TextureRect
					assert_true(aperture.get_rect().encloses(art.get_rect()), definition.card_id)
					assert_eq(aperture.size.x, frame.size.x)
					assert_eq(aperture.texture.atlas, C10.CHAPEL.GLASS)
					assert_lt(art.get_index(), aperture.get_index())
					assert_eq(aperture.get_child_count(), 1)
					var panel := aperture.get_node("ChapelPanel") as TextureRect
					assert_eq(panel.texture.atlas, C10.CHAPEL.GLASS)
					assert_eq(panel.mouse_filter, Control.MOUSE_FILTER_IGNORE)
					assert_almost_eq(panel.get_rect().end.y, frame.size.y, 0.01)
					assert_gte(card.get_node("ActionType").position.y, art.get_rect().end.y)
					assert_eq(aperture.mouse_filter, Control.MOUSE_FILTER_IGNORE)
					assert_true(frame.get_node("PaperCut").visible)
				assert_true(row.get_global_rect().encloses(card.get_global_rect()), definition.card_id)
				var outcome := card.get_node("Copy/Outcome") as Label
				var availability := card.get_node("Copy/Availability") as Label
				var action := card.get_node("Copy/UnifiedAction") as TextureRect
				_check_action_ink(action, not card.disabled)
				assert_lte(action.get_rect().end.y, card.size.y - 36.0, "Keep the action off the lower stonework")
				assert_eq(outcome.get_theme_font("font"), EVENT_SKIN.EVENT_STORY)
				assert_eq(availability.get_theme_font("font"), EVENT_SKIN.EVENT_VOICE)
				assert_eq(card.get_node("Copy/Action").get_theme_font("font"), EVENT_SKIN.EVENT_TITLE)
				var price := card.get_node("Copy/Cost") as Label
				assert_eq(price.get_theme_font("font"), EVENT_SKIN.EVENT_STORY if price.text == "Без платы" else EVENT_SKIN.EVENT_TITLE)
				assert_lte(outcome.get_rect().end.y, action.position.y, definition.card_id)
				if not availability.text.is_empty():
					assert_lte(outcome.get_rect().end.y, availability.position.y, definition.card_id)
				for key in ["Action", "Cost", "Outcome", "Availability"]:
					var label := card.get_node("Copy/" + key) as Label
					if not label.text.is_empty():
						var inks := [C10.TITLE, C10.GOLD, EVENT_SKIN.PAPER_INK, EVENT_SKIN.PAPER_NEGATIVE, EVENT_SKIN.PAPER_POSITIVE, EVENT_SKIN.PAPER_MUTED]
						assert_true(label.get_theme_color("font_color") in inks, "Event copy contrast: " + key)
						assert_lte(float(label.get_line_count() * (label.get_line_height() + 1)), label.size.y,
							"%s/%s/%s: %s" % [definition.card_id, card.name, key, label.text])
				if card.disabled:
					assert_false(card.get_node("Copy/Availability").text.is_empty(), definition.card_id)
					assert_eq(card.focus_mode, Control.FOCUS_NONE)
			assert_between(visible_cards, 2, 4, definition.card_id)
			event.queue_free()
			await get_tree().process_frame
	assert_eq(total, 24, "Inventory of production event screens")


func _check_action_ink(plate: TextureRect, enabled: bool) -> void:
	var caption := plate.get_node("Caption") as Label
	assert_eq(plate.mouse_filter, Control.MOUSE_FILTER_IGNORE)
	assert_eq(caption.mouse_filter, Control.MOUSE_FILTER_IGNORE)
	assert_eq(caption.get_visible_line_count(), 1)
	assert_lte(caption.get_theme_font("font").get_string_size(caption.text, HORIZONTAL_ALIGNMENT_CENTER, -1,
		caption.get_theme_font_size("font_size")).x, plate.size.x - 12.0)
	if enabled:
		assert_true(caption.get_theme_color("font_color") in [C10.TITLE, C10.GOLD])
		assert_ne(plate.texture, SKIN.button_texture("disabled"))
	else:
		assert_eq(caption.get_theme_color("font_color"), C10.MUTED)
		assert_eq(plate.texture, SKIN.button_texture("disabled"))


func test_well_coin_restriction_focus_hover_and_single_recruitment() -> void:
	_reset("whispering_well", 24)
	var event := _open(WELL)
	await get_tree().process_frame
	var blood := _card(event, "Choices/AcceptGift")
	var coin := _card(event, "Choices/PayCoin")
	var leave := _card(event, "Choices/Leave")
	assert_eq(_text(blood, "Cost"), "−12 макс. HP")
	assert_string_contains(_text(blood, "Outcome"), "Шёпот под кожей")
	assert_eq(_text(coin, "Cost"), "−25 золота")
	assert_eq(_text(coin, "Availability"), "Недостаточно золота")
	assert_eq(blood.get_node(blood.focus_neighbor_right), leave)
	coin.mouse_entered.emit()
	assert_eq(event.get_node("EventContext/Hint").text, "Недостаточно золота")
	coin.pressed.emit()
	assert_eq(RunState.gold, 24)
	assert_false(RunState.is_role_in_party("mage"))
	event.queue_free()
	await get_tree().process_frame
	_reset("whispering_well", 25)
	event = _open(WELL)
	coin = _card(event, "Choices/PayCoin")
	coin.pressed.emit()
	coin.pressed.emit()
	assert_eq(RunState.gold, 0)
	assert_true(RunState.is_role_in_party("mage"))
	assert_eq(_text(coin, "Availability"), "ВЫБРАНО")
	var picked := coin.get_node("Copy/UnifiedAction") as TextureRect
	var other := event.get_node("Choices/Leave/Copy/UnifiedAction") as TextureRect
	assert_eq(picked.get_node("Caption").text, "ВЫБРАНО")
	assert_eq(other.get_node("Caption").text, "ЗАВЕРШЕНО")
	assert_eq(picked.texture, SKIN.button_texture("pressed"))
	assert_ne(picked.texture, other.texture)
	assert_eq(picked.mouse_filter, Control.MOUSE_FILTER_IGNORE)
	_check_action_ink(picked, true)
	_check_action_ink(event.get_node("Choices/Leave/Copy/UnifiedAction"), false)
	assert_string_contains(event.get_node("Result").text, "Теперь он идёт с вами")


func test_well_without_recruitment_shows_random_relic_and_preserves_party_on_exit() -> void:
	_reset("whispering_well", 25, "mage")
	var event := _open(WELL)
	assert_string_contains(_text(_card(event, "Choices/PayCoin"), "Outcome"), "случайную реликвию")
	var leave := _card(event, "Choices/Leave")
	assert_eq(_text(leave, "Outcome"), "Уйти без награды.")
	leave.pressed.emit()
	assert_true(RunState.is_role_in_party("mage"))
	assert_eq(RunState.gold, 25)


func test_tax_uses_live_discount_and_rescue_scar() -> void:
	_reset("bone_tax", 20, "mage")
	RunState.record_castle_fact(RunState.CASTLE_FACT_RATIONS, "false_weights")
	RunState.add_rescue_scar("knight")
	var event := _open(ACT)
	var gold := _card(event, "Panel/Choices/ChoiceA")
	var scar := _card(event, "Panel/Choices/ChoiceB")
	assert_eq(_text(gold, "Cost"), "−20 золота")
	assert_false(gold.disabled)
	assert_eq(_text(scar, "Cost"), "Без платы")
	assert_string_contains(_text(scar, "Outcome"), "при спасении рыцаря")
	scar.pressed.emit()
	assert_eq(RunState.gold, 20)
	assert_eq(_text(scar, "Availability"), "ВЫБРАНО")


func test_echo_displays_both_tradeoffs_and_specific_restrictions() -> void:
	_reset("unsent_letters", 100)
	RunState.defiance_order_ready = true
	var event := _open(ACT)
	var mail := _card(event, "Panel/Choices/ChoiceA")
	assert_eq(_text(mail, "Cost"), "−10 золота")
	assert_eq(_text(mail, "Availability"), "«Неповиновение» уже подготовлено")
	_reset("last_signal", 100)
	RunState.activate_wizard_debt()
	event = _open(ACT)
	var truth := _card(event, "Panel/Choices/ChoiceA")
	assert_string_contains(_text(truth, "Outcome"), "двойная награда будет потеряна")
	truth.pressed.emit()
	truth.pressed.emit()
	assert_false(RunState.wizard_debt_active)
	assert_eq(RunState.gold, 80)
	_reset("banner_seamstress", 100)
	event = _open(ACT)
	var bandages := _card(event, "Panel/Choices/ChoiceA")
	assert_string_contains(_text(bandages, "Outcome"), "+26,4 макс. HP")
	assert_string_contains(_text(bandages, "Outcome"), "−0,5 урона")
	assert_string_contains(_text(bandages, "Outcome"), "до конца забега")
	var before := RunState.get_hero_max_hp("knight")
	bandages.pressed.emit()
	assert_almost_eq(RunState.get_hero_max_hp("knight"), before + 26.4, 0.001)


func test_well_gift_shows_exact_glass_heart_cost_and_commits_it() -> void:
	_reset("whispering_well", 25, "mage")
	var event := _open(WELL)
	var gift := _card(event, "Choices/AcceptGift")
	assert_eq(_text(gift, "Cost"), "−110 макс. HP")
	assert_string_contains(_text(gift, "Outcome"), "Маг: 176 → 66")
	assert_string_contains(_text(gift, "Outcome"), "СТЕКЛЯННОЕ СЕРДЦЕ")
	assert_string_contains(_text(gift, "Outcome"), "Урон ×1,65")
	assert_almost_eq(RunState.get_hero_max_hp("mage"), 176.0, 0.001)
	assert_eq(RunState.hero_upgrade_ids.size(), 0)
	gift.pressed.emit()
	assert_almost_eq(RunState.get_hero_max_hp("mage"), 66.0, 0.001)
	assert_true(RunState.has_hero_upgrade("mage_glass_heart"))


func test_altar_cost_matches_actual_max_hp_for_each_party_size() -> void:
	for count in [1, 2, 3]:
		_reset("black_altar", 100, "mage")
		if count >= 2:
			RunState.recruit_companion("knight", "QA")
			RunState.add_rescue_scar("knight")
		if count == 3:
			RunState.recruit_companion("ranger", "QA")
		var projected := RunState.preview_max_hp_changes(-20.0, "mage_glass_heart")
		var event := _open(ACT)
		var blood := _card(event, "Panel/Choices/ChoiceC")
		assert_false(blood.disabled)
		assert_eq(_text(blood, "Cost"), "−121 макс. HP" if count == 1 else "Макс. HP по героям")
		assert_string_contains(_text(blood, "Outcome"), "Маг:")
		if count >= 2:
			assert_string_contains(_text(blood, "Outcome"), "Рыцарь:")
		if count == 3:
			assert_string_contains(_text(blood, "Outcome"), "Следопыт:")
		blood.pressed.emit()
		for role in projected:
			assert_almost_eq(RunState.get_hero_max_hp(role), float(projected[role].after), 0.001, role)
		event.queue_free()


func test_hp_projection_respects_floor_without_mutating_state() -> void:
	_reset("bone_tax", 100, "mage")
	RunState.party_hp_bonus = -100.0
	var old_hp := RunState.get_hero_current_hp("mage")
	var projected := RunState.preview_max_hp_changes(-25.0, "mage_glass_heart")
	assert_almost_eq(float(projected.mage.before), 20.0, 0.001)
	assert_almost_eq(float(projected.mage.after), 20.0, 0.001)
	assert_eq(RunState.party_hp_bonus, -100.0)
	assert_eq(RunState.hero_upgrade_ids.size(), 0)
	assert_eq(RunState.get_hero_current_hp("mage"), old_hp)
	var event := _open(ACT)
	var force := _card(event, "Panel/Choices/ChoiceC")
	assert_eq(_text(force, "Cost"), "Макс. HP без изменений")
	assert_string_contains(_text(force, "Outcome"), "Маг: 20 → 20")
	force.pressed.emit()
	assert_almost_eq(RunState.get_hero_max_hp("mage"), 20.0, 0.001)


func test_random_relic_price_not_misrepresented_as_final_max_hp() -> void:
	_reset("blood_ledger", 100, "mage")
	var event := _open(ACT)
	var blood := _card(event, "Panel/Choices/ChoiceB")
	assert_eq(_text(blood, "CostHeader"), "МАКС. HP ДО НАГРАДЫ")
	assert_eq(_text(blood, "Cost"), "Маг: 176 → 121")
	assert_string_contains(_text(blood, "Outcome"), "Случайная реликвия")


func test_blood_ledger_chapel_preserves_costs_and_input() -> void:
	_reset("blood_ledger", 0, "mage")
	var event := _open(ACT)
	await get_tree().process_frame
	var blood := _card(event, "Panel/Choices/ChoiceB")
	var frame := blood.get_node("DecisionFrame") as TextureRect
	var aperture := blood.get_node("DecisionPrintedAperture") as TextureRect
	var art := blood.get_node("ChoiceArt") as TextureRect
	assert_eq(frame.texture, EVENT_SKIN.decision_face())
	assert_true(SKIN.is_open_face(frame))
	assert_true(frame.get_node("PaperCut").visible)
	assert_true(aperture.get_rect().encloses(art.get_rect()))
	assert_eq(aperture.mouse_filter, Control.MOUSE_FILTER_IGNORE)
	assert_eq(_text(blood, "Cost"), "Маг: 176 → 121")
	assert_eq((blood.get_node("Copy/Cost") as Label).get_theme_color("font_color"), EVENT_SKIN.PAPER_NEGATIVE)
	assert_string_contains(_text(blood, "Outcome"), "Случайная реликвия")
	var previous_gold := RunState.gold
	var previous_hp := RunState.get_hero_max_hp("mage")
	var lift := blood.get_node("PhysicalCardLift")
	lift.pose(1, Vector2(0.4, 0.3))
	assert_eq(lift.mode, 1)
	assert_eq(aperture.material, lift.projection)
	assert_eq(RunState.gold, previous_gold)
	assert_eq(RunState.get_hero_max_hp("mage"), previous_hp)
	lift.reset()


func test_tarot_purse_real_card_copy_and_all_outcomes() -> void:
	var cases := [
		["ChoiceA", "safe", 15, 0.0],
		["ChoiceB", "greedy", 35, -10.0],
		["ChoiceC", "all_in", 55, -25.0],
		["Leave", "untouched", 0, 0.0],
	]
	for count in [1, 3]:
		for spec in cases:
			_reset("lost_purse", 0)
			if count == 3:
				RunState.recruit_companion("ranger", "QA")
				RunState.recruit_companion("mage", "QA")
			var projected := RunState.preview_max_hp_changes(spec[3])
			var event := _open(ACT)
			await get_tree().process_frame
			var card: Button
			for child: Button in event.get_node("Panel/Choices").get_children():
				if child.visible and (child.name == spec[0] or (spec[1] == "untouched" and child.get_meta("event_action") == "ОСТАВИТЬ МЕРТВЕЦУ")):
					card = child
			assert_not_null(card, spec[1])
			if card == null:
				event.queue_free()
				continue
			var frame := card.get_node("DecisionFrame") as TextureRect
			assert_eq(frame.texture, EVENT_SKIN.decision_face())
			assert_not_null(frame.get_node_or_null("PaperStock"))
			assert_eq(_text(card, "Reward"), "+%d золота" % spec[2] if spec[2] > 0 else "Нет награды")
			if spec[3] == 0.0:
				assert_eq(_text(card, "Cost"), "Без платы")
				assert_null(card.get_node_or_null("Copy/PrintedBlood"))
			else:
				assert_not_null(card.get_node_or_null("Copy/PrintedBlood"))
				assert_eq((card.get_node("Copy/Cost") as Label).get_theme_color("font_color"), EVENT_SKIN.PAPER_NEGATIVE)
				assert_eq(_text(card, "Outcome"), String(card.get_meta("event_hp_projection")))
			if spec[1] == "untouched":
				assert_eq(card.get_node("ActionType").text, "IV  /  ОТКАЗ")
				assert_eq(_text(card, "RewardHeader"), "ИСХОД")
				assert_string_contains(_text(card, "Outcome"), "Кошелёк останется у мертвеца")
			var bounds := card.get_global_rect()
			var lift := card.get_node("PhysicalCardLift")
			card.mouse_entered.emit()
			await get_tree().create_timer(0.25).timeout
			assert_eq(card.get_global_rect(), bounds, "Stable clickable rectangle")
			assert_almost_eq(lift.elevation, 1.0, 0.01)
			assert_gt(float(lift.projection.get_shader_parameter("face_scale")), 1.0)
			assert_true(lift.cast_shadow.visible)
			assert_eq(frame.material, lift.projection)
			assert_eq(card.z_index, SKIN.PHYSICAL_Z_INDEX)
			card.button_down.emit()
			await get_tree().create_timer(0.13).timeout
			assert_almost_eq(lift.elevation, -1.0, 0.01)
			assert_lt(float(lift.projection.get_shader_parameter("height_px")), 0.0)
			card.release_focus()
			card.mouse_exited.emit()
			await get_tree().create_timer(0.25).timeout
			assert_eq(lift.mode, 0)
			assert_false(lift.cast_shadow.visible)
			assert_eq(frame.scale, Vector2.ONE)
			assert_eq(frame.position, Vector2.ZERO)
			card.pressed.emit()
			card.pressed.emit()
			assert_eq(RunState.gold, spec[2], "Exactly-once reward")
			assert_eq(RunState.get_event_outcome("lost_purse"), spec[1])
			for role in projected:
				assert_almost_eq(RunState.get_hero_max_hp(role), float(projected[role].after), 0.001)
			assert_eq(_text(card, "Availability"), "ВЫБРАНО")
			assert_eq(frame.scale, Vector2.ONE)
			event.queue_free()
			await get_tree().process_frame


func test_tarot_hp_floor_is_not_marked_as_actual_loss() -> void:
	_reset("lost_purse", 0, "mage")
	RunState.party_hp_bonus = -100.0
	var event := _open(ACT)
	var card := _card(event, "Panel/Choices/ChoiceC")
	assert_eq(_text(card,"Cost"), "Макс. HP без изменений")
	assert_eq((card.get_node("Copy/Cost") as Label).get_theme_color("font_color"), EVENT_SKIN.PAPER_INK)
	assert_null(card.get_node_or_null("Copy/PrintedBlood"))
	assert_string_contains(_text(card,"Outcome"), "Маг: 20 → 20")


func _reset(id: String, amount: int, role: String = "knight") -> void:
	RunState.reset_run()
	RunState.choose_protagonist(role)
	RunState.active_card_id = id
	RunState.gold = amount


func _open(scene: PackedScene) -> Control:
	var event := scene.instantiate() as Control
	add_child_autofree(event)
	return event


func _card(event: Control, path: String) -> Button:
	return event.get_node(path) as Button


func _text(card: Button, field: String) -> String:
	return (card.get_node("Copy/" + field) as Label).text

func test_mixed_input_hint_and_enter_follow_one_choice() -> void:
	_reset("whispering_well", 25)
	var event := _open(WELL)
	await get_tree().process_frame
	var blood := _card(event, "Choices/AcceptGift")
	var coin := _card(event, "Choices/PayCoin")
	var hint := event.get_node("EventContext/Hint") as Label
	blood.grab_focus()
	coin.mouse_entered.emit()
	assert_true(coin.has_focus(), "Enter targets the hovered choice")
	assert_string_contains(hint.text, coin.get_meta("event_action"))
	blood.grab_focus()
	assert_string_contains(hint.text, blood.get_meta("event_action"))
	var motion := InputEventMouseMotion.new()
	motion.relative = Vector2(5, 0)
	coin.gui_input.emit(motion)
	assert_true(coin.has_focus())
	for down in [true, false]:
		var key := InputEventKey.new()
		key.keycode = KEY_ENTER
		key.pressed = down
		get_viewport().push_input(key)
		await get_tree().process_frame
	assert_eq(RunState.gold, 0)
	assert_true(RunState.is_role_in_party("mage"))
	event.queue_free()

func test_blocked_hover_cannot_accept_a_different_choice() -> void:
	_reset("whispering_well", 24)
	var event := _open(WELL)
	await get_tree().process_frame
	var leave := _card(event, "Choices/Leave")
	leave.grab_focus()
	_card(event, "Choices/PayCoin").mouse_entered.emit()
	for down in [true, false]:
		var key := InputEventKey.new()
		key.keycode = KEY_ENTER
		key.pressed = down
		get_viewport().push_input(key)
		await get_tree().process_frame
	assert_true(leave.has_focus())
	assert_true(event.get_node("EventContext/Hint").visible)
	assert_eq(event.get_node("EventContext/Hint").text, "Недостаточно золота")
	event.queue_free()


func _seed_roll(wins: bool) -> void:
	for n in range(715, 800):
		seed(n)
		if (randf() < 0.5) == wins:
			seed(n)
			return
	fail_test("No matching deterministic roll")


func test_bones_print_real_risk_and_charge_only_once() -> void:
	_reset("debtor_bones", 60)
	var event := _open(ACT)
	var roll := _card(event, "Panel/Choices/ChoiceA")
	assert_eq(_text(roll, "Cost"), "Без платы")
	assert_eq(_text(roll, "Outcome").count("50%"), 2)
	assert_string_contains(_text(roll, "Outcome"), "−33 макс. HP")
	assert_string_contains(roll.accessibility_description, "330 → 297")
	assert_string_contains(roll.accessibility_description, "базовому урону")
	assert_null(event.get("presentation_roll_success"))
	assert_eq(RunState.cards_resolved, 0)
	assert_almost_eq(RunState.get_hero_max_hp("knight"), 330.0, 0.001)
	_seed_roll(false)
	roll.pressed.emit()
	roll.pressed.emit()
	assert_eq(RunState.cards_resolved, 1)
	assert_eq(RunState.gold, 60)
	assert_almost_eq(RunState.get_hero_max_hp("knight"), 297.0, 0.001)
	assert_almost_eq(RunState.party_damage_bonus, -1.0, 0.001)
	var receipt := event.get_node("Panel/Result") as Label
	assert_string_contains(receipt.text, "330 → 297")
	assert_string_contains(receipt.text, "Урон")
	assert_eq(receipt.text.count("→"), 2)


func test_wager_wins_and_capped_hp_do_not_invent_a_loss() -> void:
	for id in ["debtor_bones", "rattling_bridge"]:
		_reset(id, 60, "ranger")
		RunState.party_hp_bonus = -200.0
		var event := _open(ACT)
		var roll := _card(event, "Panel/Choices/ChoiceA")
		assert_string_contains(_text(roll, "Outcome"), "без потерь")
		assert_string_contains(roll.accessibility_description, "20 → 20")
		_seed_roll(true)
		roll.pressed.emit()
		roll.pressed.emit()
		var total := 105 if id == "debtor_bones" else 85
		assert_eq(RunState.gold, total)
		assert_eq(RunState.cards_resolved, 1)
		assert_almost_eq(RunState.party_hp_bonus, -200.0, 0.001)
		var receipt := event.get_node("Panel/Result") as Label
		assert_string_contains(receipt.text, "60 → %d" % total)
		assert_false(receipt.text.contains("Проклятие"))
		event.queue_free()


func test_bones_and_bridge_results_show_all_party_members() -> void:
	for id in ["debtor_bones", "rattling_bridge"]:
		_reset(id, 60)
		RunState.recruit_companion("ranger", "QA")
		RunState.recruit_companion("mage", "QA")
		RunState.add_next_extra_hero_upgrade("ranger")
		var event := _open(ACT)
		var roll := _card(event, "Panel/Choices/ChoiceA")
		var projection := RunState.preview_max_hp_changes(-15.0 if id == "debtor_bones" else -20.0)
		_seed_roll(false)
		roll.pressed.emit()
		var receipt := event.get_node("Panel/Result") as Label
		for role in RunState.party_roles:
			var hero := RunState.get_hero_unit_data(role).unit_name
			assert_string_contains(roll.accessibility_description, hero)
			assert_string_contains(receipt.text, hero)
			assert_almost_eq(RunState.get_hero_max_hp(role), float(projection[role].after), 0.001)
		assert_eq(receipt.text.count("→"), 6 if id == "debtor_bones" else 3)
		assert_eq(receipt.text.contains("Урон"), id == "debtor_bones")
		assert_eq(RunState.gold, 60)
		event.queue_free()


func test_bridge_first_meeting_is_still_a_rescue() -> void:
	_reset("rattling_bridge", 60)
	var event := _open(ACT)
	var help := _card(event, "Panel/Choices/ChoiceA")
	assert_false(help.accessibility_description.contains("50%"))
	help.pressed.emit()
	assert_true(RunState.is_role_in_party("ranger"))
	assert_true(RunState.has_rescue_scar("ranger"))
	assert_null(event.get("presentation_roll_success"))
	assert_eq(RunState.gold, 60)


func test_book_shows_discount_scar_and_name_before_confirming() -> void:
	_reset("blood_ledger", 35)
	RunState.recruit_companion("ranger", "QA")
	RunState.recruit_companion("mage", "QA")
	var lesson := RunState.add_next_extra_hero_upgrade("ranger")
	RunState.record_castle_fact(RunState.CASTLE_FACT_CONFLICT, "echo_crypt")
	RunState.add_rescue_scar("mage")
	var event := _open(ACT)
	var gold := _card(event, "Panel/Choices/ChoiceA")
	var blood := _card(event, "Panel/Choices/ChoiceB")
	var erase := _card(event, "Panel/Choices/ChoiceC")
	assert_false(gold.disabled)
	assert_string_contains(gold.accessibility_description, "35 золота")
	assert_string_contains(gold.accessibility_description, "отстающего героя")
	assert_false(_text(gold, "Outcome").contains("отстающего"))
	assert_string_contains(_text(blood, "Outcome"), "до награды")
	assert_string_contains(blood.accessibility_description, "уменьшает цену")
	assert_eq(_text(blood, "Cost").count("→"), 3)
	assert_string_contains(_text(erase, "Outcome"), RunState.get_hero_upgrade(lesson).title)
	assert_string_contains(_text(erase, "Outcome"), "+70")
	erase.pressed.emit()
	assert_false(RunState.hero_upgrade_ids.has(lesson))
	assert_eq(RunState.gold, 105)


func test_book_exhausted_artifacts_print_the_actual_lesson() -> void:
	_reset("blood_ledger", 0)
	for id in RunState.get_available_artifact_ids():
		RunState.add_artifact(id)
	var event := _open(ACT)
	var blood := _card(event, "Panel/Choices/ChoiceB")
	var lesson := String(blood.get_meta("choice_upgrade_id", ""))
	assert_false(lesson.is_empty())
	assert_string_contains(blood.accessibility_description, "Реликвий больше нет")
	assert_string_contains(_text(blood, "Outcome"), RunState.get_hero_upgrade(lesson).title)
	blood.pressed.emit()
	assert_true(RunState.hero_upgrade_ids.has(lesson))
	assert_almost_eq(RunState.party_hp_bonus, -25.0, 0.001)
