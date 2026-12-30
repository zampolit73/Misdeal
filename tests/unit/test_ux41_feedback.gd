extends GutTest

const HEALTH := preload("res://scripts/ui/health_display.gd")
const ROUTER := preload("res://scripts/core/scene_router.gd")
const CATALOG := preload("res://scripts/travel/travel_catalog.gd")
const CHROME := preload("res://scripts/travel/travel_chrome.gd")


func test_display_suppresses_only_roundoff_and_preserves_positive_hp() -> void:
	assert_eq(HEALTH.points(180.0 * 1.1), 198)
	assert_eq(HEALTH.points(198.0), 198)
	assert_eq(HEALTH.points(197.99999999), 198)
	assert_eq(HEALTH.points(198.00001), 199)
	assert_eq(HEALTH.points(164.5), 165)
	assert_eq(HEALTH.points(0.0000000001), 1)
	assert_eq(HEALTH.points(0.0), 0)
	assert_eq(HEALTH.points(-1.0), 0)


func test_travel_hint_uses_the_actual_route_without_recording_a_view() -> void:
	var enabled: bool = CATALOG.enabled
	var capture: bool = CHROME.full_capture
	var context := {"resolved_card_id":"lost_purse", "outcome_id":"passed", "visual_action":"safe"}
	var original := context.duplicate(true)
	CATALOG.enabled = true
	CHROME.full_capture = true
	assert_false(ROUTER.shows_travel({}))
	assert_true(ROUTER.shows_travel(context))
	CATALOG.enabled = false
	assert_false(ROUTER.shows_travel(context))
	assert_eq(context, original)
	CATALOG.enabled = enabled
	CHROME.full_capture = capture
