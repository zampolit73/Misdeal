extends GutTest
const REWARD := preload("res://scenes/reward/reward.tscn")

func before_each() -> void:
	RunState.reset_run()
	RunState.choose_protagonist("mage")

func after_each() -> void:
	RunState.reset_run()

func test_projection_matches_grant_and_does_not_mutate_build() -> void:
	var reward := REWARD.instantiate()
	for id in ["mage_glass_heart", "knight_iron_oath", "knight_executioner", "ranger_beast_trail"]:
		RunState.reset_run()
		RunState.choose_protagonist("mage")
		RunState.recruit_companion("knight", "QA")
		RunState.recruit_companion("ranger", "QA")
		RunState.party_hp_bonus = -30.0
		var role: String = RunState.get_hero_upgrade(id).target_role
		var before := RunState.get_hero_max_hp(role)
		var ids := RunState.hero_upgrade_ids.duplicate()
		var hp := RunState.hero_current_hp.duplicate(true)
		var projection: Dictionary = RunState.preview_max_hp_changes(0.0, id)[role]
		var expected := "Макс. HP: %s → %s" % [String.num(before, 1), String.num(float(projection.after), 1)]
		assert_eq(reward._development_hp_projection(id), expected)
		assert_string_contains(reward._development_effect(id), expected)
		assert_eq(RunState.hero_upgrade_ids, ids)
		assert_eq(RunState.hero_current_hp, hp)
		assert_true(RunState.add_hero_upgrade(id))
		assert_almost_eq(RunState.get_hero_max_hp(role), float(projection.after), 0.001)
		assert_eq(reward._development_hp_projection(id), "")
	reward.free()

func test_actual_development_card_and_reader_show_projection() -> void:
	RunState.party_hp_bonus = -30.0
	RunState.active_card_id = "bone_patrol"
	RunState.last_battle_won = true
	RunState.current_major_upgrade_offer_ids.assign(["mage_glass_heart", "mage_wildfire", "mage_overload"])
	var reward := REWARD.instantiate()
	add_child_autofree(reward)
	await get_tree().process_frame
	assert_eq(reward.reward_mode, "major_upgrade")
	assert_not_null(reward._development)
	if not is_instance_valid(reward._development):
		return
	var index: int = reward.option_ids.find("mage_glass_heart")
	assert_gte(index, 0)
	if index < 0:
		return
	var card := reward._development.get_node("Option%d" % index) as Button
	var expected: String = reward._development_hp_projection("mage_glass_heart")
	assert_string_contains(card.accessibility_description, expected)
	assert_string_contains(reward._development_effect("mage_glass_heart"), "−" + expected)
	var projection: Dictionary = RunState.preview_max_hp_changes(0.0, "mage_glass_heart")["mage"]
	var stat := card.get_node("Stat0") as Label
	var old_hp := card.get_node("From0") as Label
	var arrow := card.get_node("Arrow0") as Label
	var new_hp := card.get_node("To0") as Label
	assert_eq(stat.text, "Макс. HP")
	assert_eq(old_hp.text, String.num(float(projection.before), 1).trim_suffix(".0").replace(".", ","))
	assert_eq(arrow.text, "→")
	assert_eq(new_hp.text, String.num(float(projection.after), 1).trim_suffix(".0").replace(".", ","))
	assert_lt(float(projection.after), float(projection.before))
	assert_eq(new_hp.get_theme_color("font_color"), preload("res://scripts/ui/chapel_card.gd").COST)
	await get_tree().process_frame
	for line: Label in [stat, old_hp, arrow, new_hp]:
		var font := line.get_theme_font("font")
		var pt := line.get_theme_font_size("font_size")
		assert_true(line.is_visible_in_tree())
		assert_true(line.get_line_count() * font.get_height(pt) <= line.size.y + 1.0)
		assert_true(font.get_string_size(line.text, HORIZONTAL_ALIGNMENT_LEFT, -1, pt).x <= line.size.x + 1.0)
	assert_false(RunState.has_hero_upgrade("mage_glass_heart"))
	assert_eq(reward._development_hp_projection("mage_wildfire"), "")

func test_wildfire_trades_direct_damage_for_area_without_double_scaling() -> void:
	var reward := REWARD.instantiate()
	var upgrade := RunState.get_hero_upgrade("mage_wildfire")
	var base := RunState.get_effective_hero_stats("mage")
	var offer := RunState.get_effective_hero_stats("mage", 0.0, null, upgrade)
	assert_false(RunState.has_hero_upgrade("mage_wildfire"))
	assert_almost_eq(offer.damage, base.damage * 0.90, 0.001)
	assert_almost_eq(offer.damage * offer.splash_damage, base.damage * 0.702, 0.001)
	assert_eq(offer.splash_radius, 170.0)
	assert_string_contains(upgrade.description, "10%")
	assert_string_contains(reward.UPGRADE_EFFECT_CARD_COPY.mage_wildfire, "−10%")
	assert_string_contains(reward._development_effect("mage_wildfire"), "−10%")
	assert_true(RunState.add_hero_upgrade("mage_wildfire"))
	assert_eq(RunState.get_effective_hero_stats("mage"), offer)
	reward.free()
