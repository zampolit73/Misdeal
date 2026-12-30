extends GutTest

const RUN := preload("res://scripts/core/act2_southern_road_run.gd")
const SAVE := preload("res://scripts/core/act2_campaign_save.gd")
var road: RefCounted

func before_each() -> void:
	RunState.reset_run()
	RunState.choose_protagonist("knight")
	road=RUN.new()
	road.setup(713)
	road.road_favors_enabled=true
	RunState.gold=100

func _card(id: String) -> void:
	for card: Dictionary in RUN.CATALOG.data:
		if card.id==id:
			road.offered.assign([card])
			assert_true(road.choose(id))
			return
	fail_test("missing card "+id)

func _option(id: String) -> Dictionary:
	for entry: Dictionary in road.options(RunState):
		if entry.id==id:
			return entry
	return {}

func test_real_prior_choices_unlock_three_bounded_later_favors() -> void:
	for item in [
		["act2_silent_millstone","restore","act2_salt_for_flour","food",6,3,"mill_repaired"],
		["act2_borrowed_bed","help","act2_carters_in_ditch","hire",10,6,"carter_helped"],
		["act2_hunter_shelter","shelter","act2_last_lodging","rest",7,4,"shelter_open"],
	]:
		road.setup(713)
		RunState.gold=100
		_card(item[0])
		assert_false(road.resolve_event(RunState,item[1]).is_empty())
		assert_true(road.facts.has(item[6]))
		_card(item[2])
		var original: Dictionary = road.active.duplicate(true)
		RunState.gold=int(item[5])
		road.road_favors_enabled=false
		assert_eq(_option(item[3]).gold, -float(item[4]))
		assert_false(_option(item[3]).enabled)
		road.road_favors_enabled=true
		var option := _option(item[3])
		assert_eq(option.gold,-int(item[5]))
		assert_true(option.enabled)
		assert_eq(option.road_saving,int(item[4])-int(item[5]))
		assert_eq(road.active,original,"projection never mutates catalog")
		assert_eq(RunState.gold,int(item[5]))
		var result: String = road.resolve_event(RunState,item[3])
		assert_string_contains(result,option.road_favor)
		assert_eq(RunState.gold,0)
		assert_eq(road.history.size(),2)
		assert_eq(road.resolve_event(RunState,item[3]),"")
		assert_eq(RunState.gold,0)

func test_no_favor_without_prior_fact_and_other_options_unchanged() -> void:
	_card("act2_salt_for_flour")
	var original: Array = road.options(RunState)
	assert_eq(_option("food").gold, -6.0)
	assert_false(_option("food").has("road_favor"))
	road.facts["mill_repaired"]=true
	assert_eq(_option("gear"),original[1])
	assert_eq(_option("pass"),original[2])
	RunState.gold=2
	assert_false(_option("food").enabled)
	assert_eq(road.resolve_event(RunState,"food"),"")
	assert_eq(RunState.gold,2)

func test_contractor_unlocks_bridge_after_restore_without_review_favors(choice = use_parameters(["tools", "supplies", "pass"])) -> void:
	road.road_favors_enabled = false
	if choice == "supplies":
		_card("act2_horseshoe_on_door")
		assert_false(road.resolve_event(RunState, "iron").is_empty())
	_card("act2_marked_contractor")
	assert_eq(_option("supplies").enabled, choice == "supplies")
	var gold_before := RunState.gold
	assert_false(road.resolve_event(RunState, choice).is_empty())
	var balance := gold_before - (8 if choice == "tools" else 0)
	assert_eq(RunState.gold, balance)
	var snapshot := SAVE.route_snapshot(road)
	road = RUN.new()
	SAVE.restore_route(road, snapshot)
	_card("act2_rope_under_bridge")
	assert_eq(_option("crew").enabled, choice != "pass")
	var result: String = road.resolve_event(RunState, "crew")
	assert_eq(result.is_empty(), choice == "pass")
	assert_eq(road.facts.has("bridge_repaired"), choice != "pass")
	assert_eq(RunState.gold, balance, "crew does not charge a second time")

func test_consecutive_fights_recover_less_and_preserve_the_floor_on_continue() -> void:
	var maximum: float = RunState.get_hero_max_hp("knight")
	_card("act2_horseshoe_on_door")
	assert_false(road.resolve_event(RunState, "iron").is_empty())
	_card("act2_two_uniforms")
	assert_eq(road.victory_heal_fraction(RunState, road.active), 0.25)
	assert_false(road.resolve_fight(RunState, true, false).is_empty())
	_card("act2_broken_signpost")
	var snapshot := SAVE.route_snapshot(road)
	road = RUN.new()
	SAVE.restore_route(road, snapshot)
	var rate: float = road.victory_heal_fraction(RunState, road.active)
	assert_eq(rate, 0.05)
	assert_eq(SAVE.route_snapshot(road), snapshot)
	for pair in [[0.0, 0.45], [0.01, 0.45], [0.65, 0.70], [0.99, 1.0]]:
		RunState.record_battle_health("knight", pair[0] * maximum)
		RunState.heal_party_after_victory(rate)
		assert_almost_eq(RunState.get_hero_current_hp("knight"), pair[1] * maximum, 0.001)
	assert_false(road.resolve_fight(RunState, true, false).is_empty())
	_card("act2_night_collectors")
	assert_eq(road.victory_heal_fraction(RunState, road.active), 0.05)
	assert_eq(road.victory_heal_fraction(RunState, RUN.BOSS), 0.25)

func test_event_between_fights_restores_normal_recovery() -> void:
	_card("act2_horseshoe_on_door")
	assert_false(road.resolve_event(RunState, "iron").is_empty())
	_card("act2_two_uniforms")
	assert_false(road.resolve_fight(RunState, true, false).is_empty())
	_card("act2_salt_for_flour")
	assert_false(road.resolve_event(RunState, "pass").is_empty())
	_card("act2_night_collectors")
	assert_eq(road.victory_heal_fraction(RunState, road.active), 0.25)

func test_road_firing_lines_and_reserves_scale_without_buffing_ambushes() -> void:
	var battle := preload("res://scripts/dev/act2_deck_battle.gd").new()
	var shooter := preload("res://resources/units/road_deserter_crossbow.tres")
	for row in [
		["act2_water_gate", 2, 250.0, 1.60, 8.0],
		["act2_white_dust", 1, 295.0, 1.45, 11.0],
		["act2_pine_marks", 1, 295.0, 1.45, 11.0],
		["act2_three_stone_knocks", 2, 295.0, 1.45, 11.0],
		["act2_false_pass", 1, 250.0, 1.60, 14.0],
		["act2_signal_horn", 2, 340.0, 1.30, 14.0],
		["act2_two_captains_yard", 2, 340.0, 1.30, 14.0],
		["act2_sealed_granary", 1, 250.0, 1.60, 15.0],
		["act2_two_uniforms", 1, 250.0, 1.60, 15.0],
	]:
		road.setup(713)
		_card(row[0])
		battle.road_card = road.combat_card()
		battle.battle_wave_index = row[1]
		var local := battle._patrol_unit_data(shooter)
		assert_eq(local.attack_range, row[2], row[0])
		assert_almost_eq(local.attack_interval, row[3], 0.001, row[0])
		assert_eq(local.damage, row[4], row[0])
	assert_eq(shooter.attack_range, 250.0)
	assert_eq(shooter.attack_interval, 1.6)
	battle.free()

func test_stopping_horn_weakens_only_garts_second_wave_shooter() -> void:
	var battle := preload("res://scripts/dev/act2_deck_battle.gd").new()
	var shooter := preload("res://resources/units/road_deserter_crossbow.tres")
	road.active = RUN.BOSS
	for stopped in [true, false]:
		road.facts = {"horn_stopped": true} if stopped else {}
		battle.road_card = road.combat_card()
		for wave in [1, 2]:
			battle.battle_wave_index = wave
			var local := battle._patrol_unit_data(shooter)
			var weakened: bool = stopped and wave == 2
			assert_eq(local.max_hp, 37.0 if weakened else 57.0)
			assert_eq(local.damage, 8.0 if weakened else 10.0)
			assert_eq(local.attack_range, shooter.attack_range)
			assert_eq(local.attack_interval, shooter.attack_interval)
			assert_eq(battle._patrol_unit_data(preload("res://resources/units/gart.tres")).max_hp, 390.0)
	assert_eq(shooter.max_hp, 88.0)
	assert_false(RUN.BOSS.has("late_escort"))
	battle.free()

func test_covered_lines_scale_for_parties_without_changing_the_catalog_or_reserve() -> void:
	var battle := preload("res://scripts/dev/act2_deck_battle.gd").new()
	var shooter := preload("res://resources/units/road_deserter_crossbow.tres")
	var shield := preload("res://resources/units/royal_deserter_shield.tres")
	road.active = RUN.BOSS
	battle.road_card = road.combat_card()
	assert_eq(battle._opening_pattern(), "sc")
	for role in ["ranger", "mage"]:
		RunState.recruit_companion(role, "road balance")
		battle.battle_wave_index = 1
		assert_eq(battle._opening_pattern(), "scc")
		assert_eq(battle._patrol_unit_data(shield).max_hp, 106.25)
		var local := battle._patrol_unit_data(shooter)
		assert_eq(local.damage, 13.0)
		assert_eq(local.attack_range, 315.0)
		assert_almost_eq(local.attack_interval, 1.35, 0.001)
		battle.battle_wave_index = 2
		assert_eq(battle._patrol_unit_data(shooter).damage, 10.0)
	assert_eq(RUN.BOSS.fight.pattern, "sc")
	for row in [
		["act2_white_dust", 315.0, 1.35, 12.0],
		["act2_pine_marks", 295.0, 1.45, 11.0],
		["act2_sealed_granary", 290.0, 1.45, 17.0],
		["act2_two_uniforms", 250.0, 1.60, 15.0],
		["act2_guard_change", 290.0, 1.45, 17.0],
	]:
		road.setup(713)
		_card(row[0])
		battle.road_card = road.combat_card()
		battle.battle_wave_index = 1
		var local := battle._patrol_unit_data(shooter)
		assert_eq(local.attack_range, row[1], row[0])
		assert_almost_eq(local.attack_interval, row[2], 0.001, row[0])
		assert_eq(local.damage, row[3], row[0])
	assert_eq(shield.max_hp, 150.0)
	assert_eq(shooter.damage, 15.0)
	battle.free()
