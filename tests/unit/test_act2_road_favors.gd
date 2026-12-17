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
