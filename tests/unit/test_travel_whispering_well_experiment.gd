extends GutTest

const CURRENT := preload("res://scripts/travel/cinematic_v5/road_v5.gd")
const EXPERIMENT := preload("res://scripts/dev/travel_whispering_well_experiment.gd")
const PREVIEW := preload("res://scenes/dev/travel_whispering_well_ab_preview.tscn")
const SAVE := preload("res://scripts/core/run_save_service.gd")
const PARTY := ["knight", "ranger", "mage"]


func test_experiment_preserves_original_art_and_authored_actor_timeline() -> void:
	var before: Dictionary = SAVE.new().snapshot(RunState).state
	var current := CURRENT.new()
	var candidate := EXPERIMENT.new()
	add_child_autofree(current)
	add_child_autofree(candidate)
	assert_true(current.configure_scene("whispering_well", PARTY, "rescue_gold", false, true))
	assert_true(candidate.configure_scene("whispering_well", PARTY, "rescue_gold", false, true))
	assert_true(candidate.well_recovery_preview)
	assert_eq(candidate.well_mage_poses.size(), 6)
	assert_eq(current.plate.texture.get_image().get_data(), candidate.plate.texture.get_image().get_data())
	assert_eq(current.foreground.texture.get_image().get_data(), candidate.foreground.texture.get_image().get_data())
	assert_eq(current.well_rim.texture.get_image().get_data(), candidate.well_rim.texture.get_image().get_data())
	assert_not_null(candidate.experiment_mist)
	for time in [0.0, 0.65, 1.15, 2.50, 3.22, 3.55, 4.18, 5.12, 6.20, 6.60]:
		current.seek(time)
		candidate.seek(time)
		assert_eq(candidate.party_feet, current.party_feet, "Actor ground positions stay identical at %.2f" % time)
		assert_eq(candidate.current_frame, current.current_frame, "Authored poses stay identical at %.2f" % time)
		assert_eq(candidate.visible_roles, current.visible_roles, "Handoff visibility stays identical at %.2f" % time)
		assert_eq((candidate.experiment_mist.material as ShaderMaterial).get_shader_parameter("elapsed"), time)
		if time >= 2.50 and time <= 4.18:
			assert_gt(candidate.world.transform.x.length(), current.world.transform.x.length() + 0.02)
	assert_eq(SAVE.new().snapshot(RunState).state, before, "Travel preview cannot mutate RunState")


func test_ab_preview_switches_variant_without_resetting_shared_clock() -> void:
	var preview := PREVIEW.instantiate()
	add_child_autofree(preview)
	assert_true(preview.ready_for_review)
	preview.sample(3.55)
	preview.set_variant("B")
	assert_eq(preview.active_variant, "B")
	assert_eq(preview.clock, 3.55)
	assert_false(preview.baseline.visible)
	assert_true(preview.experiment.visible)
	preview.set_variant("A")
	assert_eq(preview.clock, 3.55)
	assert_true(preview.baseline.visible)
	assert_false(preview.experiment.visible)
