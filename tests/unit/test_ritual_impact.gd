extends GutTest
const STAGE := preload("res://scripts/battle/bone_ritual_stage.gd")

class Clock extends Control:
	var combat_elapsed := 0.0

var stage: STAGE
var source: BattleUnit
var enemy: BattleUnit

func before_each() -> void:
	stage = autofree(STAGE.new())
	stage.battle = autofree(Clock.new())
	source = autofree(BattleUnit.new())
	source.position.x = -72.0
	enemy = autofree(BattleUnit.new())
	enemy.team = 1
	enemy.visual_role = "bone_thrall"
	stage.impact_enabled = true
	stage._strike(source, enemy)

func _sample(time: float, units: Array[BattleUnit]) -> float:
	stage.last_time = time
	for actor in units:
		stage.offsets[actor] = Vector2.ZERO
	stage._apply_reactions(units)
	return stage.display_point(enemy).x

func test_positive_hp_loss_from_party_required() -> void:
	stage._contact(source, enemy, 0.0)
	stage._contact(source, enemy, -1.0)
	stage._strike(enemy, source)
	stage._contact(enemy, source, 18.0)
	assert_true(stage.responses.is_empty())
	stage.impact_enabled = false
	stage._contact(source, enemy, 25.0)
	assert_true(stage.responses.is_empty())

func test_recoil_is_lateral_bounded_and_releases() -> void:
	stage._contact(source, enemy, 35.0)
	assert_eq(_sample(0.0, [enemy]), 0.0)
	assert_almost_eq(_sample(0.08, [enemy]), 14.0, 0.01)
	assert_eq(stage.display_point(enemy).y, 0.0)
	assert_eq(enemy.position, Vector2.ZERO)
	assert_between(_sample(0.20, [enemy]), 0.1, 13.9)
	assert_eq(_sample(0.33, [enemy]), 0.0)
	assert_true(stage.responses.is_empty())

func test_guard_braces_and_splash_is_weaker() -> void:
	enemy.visual_role = "crypt_guard"
	stage._contact(source, enemy, 35.0)
	assert_almost_eq(_sample(0.06, [enemy]), 6.0, 0.01)
	assert_eq(_sample(0.23, [enemy]), 0.0)
	enemy.visual_role = "bone_thrall"
	stage.caster = source
	stage._strike(source, source)
	stage._contact(source, enemy, 35.0)
	assert_almost_eq(_sample(0.08, [enemy]), 9.1, 0.01)

func test_second_hit_replaces_impulse_and_respects_neighbours() -> void:
	stage._contact(source, enemy, 35.0)
	var first := _sample(0.08, [enemy])
	stage.battle.combat_elapsed = 0.08
	source.position.x = 72.0
	stage._contact(source, enemy, 35.0)
	assert_eq(stage.responses.size(), 1)
	assert_eq(_sample(0.08, [enemy]), first)
	assert_almost_eq(_sample(0.16, [enemy]), -14.0, 0.01)
	var blocker: BattleUnit = autofree(BattleUnit.new())
	blocker.position.x = -57.0
	assert_almost_eq(_sample(0.16, [enemy, blocker]), -1.0, 0.01)

func test_fatal_hit_leaves_the_authored_fall_in_control() -> void:
	enemy.alive = false
	stage._contact(source, enemy, 18.0)
	assert_eq(_sample(0.08, [enemy]), 0.0)
	assert_true(stage.responses[enemy].fatal)
	assert_eq(_sample(0.4, [enemy]), 0.0)
	assert_true(stage.responses.is_empty())


func test_campaign_only_mounts_impacts_for_bone_ritual() -> void:
	var save := preload("res://scripts/core/run_save_service.gd").instance()
	var original_path: String = save.path
	save.path = ""
	for card in ["bone_ritual", "bone_patrol"]:
		RunState.reset_run()
		RunState.choose_protagonist("knight")
		RunState.active_card_id = card
		RunState.select_encounter(RunState.get_card(card).target_path)
		var scene: Control = preload("res://scenes/battle/battle.tscn").instantiate()
		add_child(scene)
		var mounted: Node = scene.units_layer.get_node_or_null("RitualStage")
		if card == "bone_ritual":
			assert_not_null(mounted)
			if mounted != null:
				assert_true(mounted.impact_enabled)
		else:
			assert_null(mounted)
		scene.free()
	RunState.reset_run()
	save.path = original_path
