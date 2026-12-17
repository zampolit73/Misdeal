extends GutTest

const RUN := preload("res://scripts/core/act2_southern_road_run.gd")
var road: RefCounted

func before_each() -> void:
	RunState.reset_run()
	RunState.choose_protagonist("mage")
	RunState.gold=18
	road=RUN.new()
	road.setup(713)
	for card: Dictionary in RUN.CATALOG.data:
		if card.id=="act2_salt_for_flour":
			road.offered.assign([card])
			assert_true(road.choose(card.id))
			return

func _option(id: String) -> Dictionary:
	for entry: Dictionary in road.options(RunState):
		if entry.id==id:
			return entry
	return {}

func test_normal_market_unchanged_and_pilot_offers_two_solo_defenses() -> void:
	assert_eq(road.options(RunState).size(),3)
	assert_eq(_option("gear").relic,"shieldbond")
	road.market_build_choices_enabled=true
	assert_eq(road.options(RunState).size(),4)
	assert_eq(_option("gear").relic,"mourning_knot")
	assert_eq(_option("gear_alt").relic,"iron_rosary")
	assert_eq(_option("gear").gold, -18.0)
	assert_eq(_option("gear_alt").gold, -18.0)
	assert_eq(RunState.artifact_ids.size(),0)
	assert_eq(RunState.gold,18)
	assert_eq(road.active.options.size(),3)
	assert_string_contains(road.resolve_event(RunState,"gear_alt"),RunState.get_artifact("iron_rosary").title)
	assert_true(RunState.has_artifact("iron_rosary"))
	assert_false(RunState.has_artifact("mourning_knot"))
	assert_eq(RunState.gold,0)
	assert_eq(RunState.get_event_outcome("act2_salt_for_flour"),"gear")
	assert_eq(road.resolve_event(RunState,"gear"),"")

func test_party_cover_and_owned_relic_filter() -> void:
	assert_true(RunState.recruit_companion("knight","QA"))
	road.market_build_choices_enabled=true
	assert_eq(_option("gear").relic,"shieldbond")
	assert_eq(_option("gear_alt").relic,"mourning_knot")
	RunState.add_artifact("shieldbond")
	assert_eq(_option("gear").relic,"mourning_knot")
	assert_eq(_option("gear_alt").relic,"iron_rosary")
	RunState.gold=17
	assert_false(_option("gear").enabled)
	assert_eq(road.resolve_event(RunState,"gear"),"")
	assert_eq(RunState.gold,17)
	RunState.add_artifact("mourning_knot")
	assert_eq(_option("gear").relic,"iron_rosary")
	assert_true(_option("gear_alt").is_empty())

func test_exhausted_market_never_offers_ineligible_or_owned_gear() -> void:
	road.market_build_choices_enabled = true
	RunState.add_artifact("mourning_knot")
	RunState.add_artifact("iron_rosary")
	assert_eq(road.options(RunState).size(), 2)
	assert_true(_option("gear").is_empty())
	assert_true(_option("gear_alt").is_empty())
	assert_eq(road.resolve_event(RunState, "gear"), "")
	assert_eq(RunState.gold, 18)
	assert_true(RunState.recruit_companion("knight", "QA"))
	assert_eq(_option("gear").relic, "shieldbond")
	RunState.add_artifact("shieldbond")
	assert_eq(road.options(RunState).size(), 2)
	assert_true(_option("gear").is_empty())
	assert_eq(RunState.gold, 18)
