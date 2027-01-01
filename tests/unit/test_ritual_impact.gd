extends GutTest
const STAGE := preload("res://scripts/battle/bone_ritual_stage.gd")

class Clock extends Control:
	var combat_elapsed := 0.0
	var encounter := {"encounter_id": "death_wager"}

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


func _relay_pair(hp: float) -> Array[BattleUnit]:
	source.visual_role = "ranger"
	source.position = Vector2(596, 420)
	source.hp = hp
	var knight: BattleUnit = autofree(BattleUnit.new())
	knight.visual_role = "knight"
	knight.position = Vector2(604, 333)
	knight.body_radius = 22
	var other: BattleUnit = autofree(BattleUnit.new())
	other.visual_role = "bone_thrall"
	other.team = 1
	other.position = Vector2(628, 393)
	other.attack_range = 50
	other.attack_cooldown = 0.1
	other.target = source
	enemy.position = Vector2(629, 356)
	enemy.target = source
	stage.routes[enemy] = STAGE.WAGER_ROUTES[0]
	stage.routes[other] = STAGE.WAGER_ROUTES[1]
	stage._strike(enemy, source)
	stage._contact(enemy, source, 8.0)
	stage.last_time = 0.1
	return [knight, other]


func test_wager_second_thrall_closes_on_the_damage_tick_without_changing_targets() -> void:
	var pair := _relay_pair(8.0)
	var knight := pair[0]
	var other := pair[1]
	stage.attacks[enemy].at = 2.0
	var previous := Vector2(651, 466)
	stage.drawn_front[other] = previous
	stage.drawn_front[enemy] = Vector2(623, 372)
	for tick in range(9):
		stage.last_time = 2.05 + tick / 60.0
		if tick == 6:
			source.alive = false
		if tick == 8:
			other.target = knight
			stage.battle.combat_elapsed = stage.last_time
			stage._strike(other, knight)
			other.attack_cooldown = 0.9
		stage.offsets = {source: Vector2(-7, 20), knight: Vector2(-30, -3),
				enemy: Vector2(-6, 16), other: Vector2(23, 73)}
		stage._guide_front([knight, enemy, other], 1.0 / 60.0)
		var foot := stage.display_point(other)
		assert_lte(foot.distance_to(previous), 14.001)
		assert_eq(other.target, knight if tick == 8 else source)
		previous = foot
	assert_lt(previous.distance_to(stage.display_point(knight)), 68.0)
	assert_eq(other.position, Vector2(628, 393))
	assert_eq(knight.position, Vector2(604, 333))
	assert_almost_eq(other.attack_cooldown, 0.9, 0.0001)


func test_wager_relay_needs_a_wounded_ranger_and_a_nearby_knight() -> void:
	var pair := _relay_pair(9.0)
	var knight := pair[0]
	var other := pair[1]
	var normal := {knight: knight.position, enemy: enemy.position, other: other.position}
	var goals := normal.duplicate()
	stage._relay_steps([enemy, other], knight, goals)
	assert_eq(goals, normal)
	source.hp = 8
	stage._strike(enemy, source)
	stage._contact(enemy, source, 8.0)
	knight.position.x -= 150
	stage._relay_steps([enemy, other], knight, goals)
	assert_eq(goals, normal)
	knight.position.x += 150
	stage._relay_steps([other, enemy], knight, goals)
	assert_ne(goals[other], normal[other])
	assert_eq(goals[knight], normal[knight])


func test_wager_relay_releases_after_recovery_or_a_new_attack() -> void:
	var pair := _relay_pair(8.0)
	var knight := pair[0]
	var other := pair[1]
	var goals := {knight: knight.position, enemy: enemy.position, other: other.position}
	var normal := goals.duplicate()
	stage.last_time = 0.43
	stage._relay_steps([enemy, other], knight, goals)
	assert_eq(goals, normal)
	stage.last_time = 0.1
	stage._strike(enemy, knight)
	stage._relay_steps([enemy, other], knight, goals)
	assert_eq(goals, normal)


func _supporting_archer() -> BattleUnit:
	var archer: BattleUnit = autofree(BattleUnit.new())
	archer.visual_role = "bone_archer"
	archer.team = 1
	archer.target = source
	archer.position = Vector2(800, 400)
	archer.minimum_range = 100
	archer.attack_range = 240
	archer.attack_cooldown = 0.05
	return archer


func _pending_pair() -> Array[BattleUnit]:
	var pair := _relay_pair(16.0)
	stage.attacks.clear()
	enemy.attack_range = 50
	enemy.damage = 8
	enemy.attack_cooldown = 0.05
	pair[1].attack_cooldown = 0.07
	source.body_radius = 22
	source.position = Vector2(600, 420)
	stage.offsets[source] = Vector2(-10, 26)
	return pair


func test_wager_close_pair_prepares_in_either_order_and_respects_hit_recovery() -> void:
	var pair := _pending_pair()
	var knight := pair[0]
	var lower := pair[1]
	var archer := _supporting_archer()
	var goals := {archer: archer.position, knight: knight.position, enemy: enemy.position, lower: lower.position}
	var rest := goals.duplicate()
	stage._relay_steps([lower, enemy], knight, goals)
	assert_eq(stage.leading_thrall, enemy)
	assert_gt(goals[enemy].y, goals[lower].y)
	var swapped := rest.duplicate()
	stage._relay_steps([enemy, lower], knight, swapped)
	assert_eq(swapped, goals)
	lower.frame_state = "hit"
	goals = rest.duplicate()
	stage._relay_steps([lower, enemy], knight, goals)
	assert_null(stage.leading_thrall)
	assert_eq(goals, rest)
	lower.frame_state = "idle"
	lower.attack_cooldown = 0.35
	stage._relay_steps([enemy, lower], knight, goals)
	assert_eq(goals, rest)


func test_wager_finisher_makes_room_then_releases_the_guard() -> void:
	var pair := _pending_pair()
	var knight := pair[0]
	var lower := pair[1]
	var archer := _supporting_archer()
	var guard: BattleUnit = autofree(BattleUnit.new())
	guard.visual_role = "crypt_guard"
	guard.position = Vector2(715, 388)
	guard.attack_cooldown = 0.5
	var front: Array[BattleUnit] = [guard, lower, enemy]
	var rest := {archer: archer.position, knight: knight.position, enemy: enemy.position, lower: lower.position, guard: guard.position}
	var goals := rest.duplicate()
	stage._relay_steps(front, knight, goals)
	stage._strike(enemy, source)
	source.alive = false
	source.hp = 0.0
	stage._contact(enemy, source, 5.0)
	lower.target = knight
	stage.battle.combat_elapsed = 0.05
	stage._strike(lower, knight)
	lower.attack_cooldown = 0.9
	stage.last_time = 0.15
	goals = rest.duplicate()
	stage._relay_steps(front, knight, goals)
	assert_gt(goals[enemy].x, goals[lower].x)
	assert_gt(goals[guard].x, guard.position.x)
	assert_eq(goals[knight], knight.position)
	assert_eq(lower.target, knight)
	guard.attack_cooldown = 0.1
	goals = rest.duplicate()
	stage._relay_steps(front, knight, goals)
	assert_eq(goals[guard], guard.position)
	stage.last_time = 0.43
	goals = rest.duplicate()
	stage._relay_steps(front, knight, goals)
	assert_eq(goals, rest)


func test_wager_lower_thrall_can_close_while_the_upper_holds_contact() -> void:
	var pair := _relay_pair(8.0)
	var knight := pair[0]
	var lower := pair[1]
	var archer := _supporting_archer()
	var goals := {archer: archer.position, knight: knight.position, enemy: enemy.position, lower: lower.position}
	stage.last_time = 0.008
	archer.attack_cooldown = 0.2
	stage._relay_steps([enemy, lower], knight, goals)
	assert_eq(goals[lower], lower.position)
	archer.attack_cooldown = 0.05
	stage._relay_steps([enemy, lower], knight, goals)
	assert_eq(goals[enemy], enemy.position)
	assert_ne(goals[lower], lower.position)
	assert_eq(lower.target, source)
	assert_eq(lower.position, Vector2(628, 393))


func test_wager_thralls_stay_on_ranger_without_a_timely_shot() -> void:
	var pair := _pending_pair()
	var knight := pair[0]
	var lower := pair[1]
	var archer := _supporting_archer()
	var rest := {archer: archer.position, knight: knight.position, enemy: enemy.position, lower: lower.position}
	var goals := rest.duplicate()
	archer.attack_cooldown = 0.2
	stage._relay_steps([enemy, lower], knight, goals)
	assert_eq(goals, rest)
	archer.attack_cooldown = lower.attack_cooldown
	archer.target = knight
	stage._relay_steps([enemy, lower], knight, goals)
	assert_eq(goals, rest)
	archer.target = source
	archer.position.x = 1100
	stage._relay_steps([enemy, lower], knight, goals)
	assert_eq(goals, rest)
	archer.position.x = 800
	stage._relay_steps([enemy, lower], knight, goals)
	assert_eq(stage.leading_thrall, enemy)
	assert_eq(archer.attack_cooldown, lower.attack_cooldown)


func _vertical_approach() -> Array[BattleUnit]:
	var knight: BattleUnit = autofree(BattleUnit.new())
	knight.visual_role = "knight"
	knight.position = Vector2(636, 314)
	knight.body_radius = 22
	source.visual_role = "ranger"
	source.position = Vector2(592, 420)
	source.hp = 8
	source.body_radius = 22
	enemy.position = Vector2(630, 362)
	enemy.target = source
	enemy.attack_range = 50
	enemy.damage = 8
	enemy.attack_cooldown = 0.07
	stage.routes[enemy] = STAGE.WAGER_ROUTES[0]
	return [knight, _supporting_archer()]


func test_wager_vertical_turn_waits_for_a_timed_shot_and_open_lane() -> void:
	var pair := _vertical_approach()
	var knight := pair[0]
	var archer := pair[1]
	var anchor := Vector2(600, 278)
	var goals := {knight: anchor, archer: archer.position, source: Vector2(605, 452), enemy: enemy.position}
	archer.attack_cooldown = 0.3
	stage._archer_handoff([enemy], knight, source, goals)
	assert_eq(goals[enemy], enemy.position)
	archer.attack_cooldown = enemy.attack_cooldown
	archer.hit_stop_time = 0.026
	stage._archer_handoff([enemy], knight, source, goals)
	assert_eq(goals[enemy], enemy.position, "An interrupted shot leaves the Thrall on the Ranger")
	archer.hit_stop_time = 0.0
	archer.attack_cooldown = 0.05
	stage._archer_handoff([enemy], knight, source, goals)
	assert_lt(goals[enemy].x, anchor.x)
	assert_gt(goals[enemy].y, anchor.y)
	assert_eq(enemy.target, source)
	assert_eq(enemy.position, Vector2(630, 362))
	goals[enemy] = enemy.position
	goals[source] = anchor + Vector2(0, 80)
	stage._archer_handoff([enemy], knight, source, goals)
	assert_eq(goals[enemy], enemy.position)
	goals[source] = Vector2(605, 452)
	enemy.frame_state = "hit"
	stage._archer_handoff([enemy], knight, source, goals)
	assert_eq(goals[enemy], enemy.position)


func test_wager_vertical_turn_needs_real_ranger_loss_and_releases_after_impact() -> void:
	var pair := _vertical_approach()
	var knight := pair[0]
	var archer := pair[1]
	var anchor := Vector2(608, 285)
	var rest := {knight: anchor, archer: archer.position, enemy: Vector2(626, 381)}
	var goals := rest.duplicate()
	stage._strike(archer, source)
	stage._contact(archer, source, 1.0)
	stage._archer_handoff([enemy], knight, null, goals)
	assert_eq(goals, rest)
	source.alive = false
	source.hp = 0.0
	stage._contact(archer, source, 8.0)
	stage._archer_handoff([enemy], knight, null, goals)
	assert_lt(goals[enemy].x, anchor.x)
	assert_eq(enemy.target, source)
	enemy.target = knight
	stage.battle.combat_elapsed = 1.0 / 30.0
	stage._strike(enemy, knight)
	enemy.attack_cooldown = 0.9
	stage.last_time = stage.battle.combat_elapsed
	stage._archer_handoff([enemy], knight, null, goals)
	assert_lt(Vector2(goals[enemy]).distance_to(anchor), 61.0)
	assert_eq(goals[knight], anchor)
	assert_eq(knight.position, Vector2(636, 314))
	stage.last_time = 0.40
	goals = rest.duplicate()
	stage._archer_handoff([enemy], knight, null, goals)
	assert_eq(goals, rest)


func test_wager_vertical_turn_leaves_other_targets_and_wrong_facing_alone() -> void:
	var pair := _vertical_approach()
	var knight := pair[0]
	var archer := pair[1]
	var goals := {knight: Vector2(608, 285), archer: archer.position, enemy: enemy.position}
	stage._strike(archer, source)
	source.alive = false
	source.hp = 0.0
	stage._contact(archer, source, 8.0)
	enemy.target = null
	stage._archer_handoff([enemy], knight, null, goals)
	assert_eq(goals[enemy], enemy.position)
	enemy.target = knight
	knight.position.x = 629
	stage._strike(enemy, knight)
	stage._archer_handoff([enemy], knight, null, goals)
	assert_eq(goals[enemy], enemy.position)
	knight.position.x = 636
	stage.last_time = 0.18
	stage._archer_handoff([enemy], knight, null, goals)
	assert_eq(goals[enemy], enemy.position, "Crossing on recovery must not reverse the contact side")
	stage._strike(enemy, knight)
	stage.last_time = 0.55
	stage._archer_handoff([enemy], knight, null, goals)
	assert_eq(goals[enemy], enemy.position)


func _pursuit_pair() -> Array[BattleUnit]:
	var pair := _relay_pair(80.0)
	var knight := pair[0]
	var lower := pair[1]
	knight.target = _supporting_archer()
	knight.move_speed = 84.0
	knight.frame_state = "walk"
	enemy.attack_range = 50
	enemy.position = knight.position + Vector2(32, 23)
	lower.position = knight.position + Vector2(1, 49)
	lower.frame_state = "idle"
	lower.attack_cooldown = 0.16
	enemy.target = knight
	lower.target = knight
	return pair


func test_wager_pursuit_opens_the_lower_lane_and_keeps_it_through_hit_stop() -> void:
	var pair := _pursuit_pair()
	var knight := pair[0]
	var lower := pair[1]
	var anchor := Vector2(436, 295)
	var rest := {knight: anchor, enemy: anchor + Vector2(65, -17), lower: anchor + Vector2(42, 74)}
	var goals := rest.duplicate()
	stage._relay_steps([enemy, lower], knight, goals)
	assert_lt(goals[lower].x, rest[lower].x)
	lower.position = knight.position + Vector2(-10, 54)
	lower.attack_cooldown = 0.02
	knight.frame_state = "hit"
	knight.hit_stop_time = 0.025
	stage._relay_steps([lower, enemy], knight, goals)
	assert_lt(goals[lower].x, anchor.x)
	stage._strike(lower, knight)
	lower.attack_cooldown = 0.9
	goals = rest.duplicate()
	stage._relay_steps([enemy, lower], knight, goals)
	assert_lt(Vector2(goals[lower]).distance_to(anchor), 63.0)
	assert_eq(goals[enemy], rest[enemy])
	assert_eq(goals[knight], anchor)
	assert_eq(lower.target, knight)
	assert_eq(lower.position, knight.position + Vector2(-10, 54))
	assert_eq(lower.attack_cooldown, 0.9)


func test_wager_pursuit_keeps_the_two_approaches_separate_then_releases() -> void:
	var pair := _pursuit_pair()
	var knight := pair[0]
	var lower := pair[1]
	var anchor := Vector2(522, 314)
	var rest := {knight: anchor, enemy: anchor + Vector2(-16, 67), lower: anchor + Vector2(-48, 86)}
	var goals := rest.duplicate()
	stage._relay_steps([enemy, lower], knight, goals)
	lower.position = knight.position + Vector2(-61, 36)
	enemy.position = knight.position + Vector2(-24, 27)
	stage._strike(lower, knight)
	stage._relay_steps([lower, enemy], knight, goals)
	assert_lt(goals[enemy].y, anchor.y)
	assert_gt(goals[lower].y, anchor.y)
	assert_gt(Vector2(goals[lower]).distance_to(goals[enemy]), 70.0)
	for actor: BattleUnit in [enemy, lower]:
		assert_lt(goals[actor].x, anchor.x)
		assert_lt(Vector2(goals[actor]).distance_to(anchor), 70.0)
	goals = rest.duplicate()
	lower.position = knight.position + Vector2(-67, 5)
	stage._relay_steps([enemy, lower], knight, goals)
	assert_eq(goals, rest)
	assert_false(stage.circling_knight)


func test_wager_pursuit_requires_a_crossing_and_stops_on_retarget_or_wrong_facing() -> void:
	var pair := _pursuit_pair()
	var knight := pair[0]
	var lower := pair[1]
	var rest := {knight: knight.position, enemy: enemy.position, lower: lower.position}
	var goals := rest.duplicate()
	lower.position.y = knight.position.y + 69.0
	stage._relay_steps([enemy, lower], knight, goals)
	assert_eq(goals, rest, "A glancing pass at the edge of reach must not start a detour")
	assert_false(stage.circling_knight)
	lower.position.y = knight.position.y + 49.0
	lower.position.x = knight.position.x + 14.0
	stage._relay_steps([enemy, lower], knight, goals)
	assert_eq(goals, rest)
	lower.position.x = knight.position.x + 1.0
	stage._relay_steps([enemy, lower], knight, goals)
	assert_true(stage.circling_knight)
	goals = rest.duplicate()
	enemy.target = source
	stage._relay_steps([enemy, lower], knight, goals)
	assert_eq(goals, rest)
	assert_false(stage.circling_knight)
	enemy.target = knight
	stage._relay_steps([enemy, lower], knight, goals)
	stage._strike(lower, knight)
	goals = rest.duplicate()
	stage._relay_steps([enemy, lower], knight, goals)
	assert_eq(goals, rest)
	assert_false(stage.circling_knight)


func test_wager_trailing_thrall_closes_for_impact_then_releases() -> void:
	var pair := _pursuit_pair()
	var knight := pair[0]
	var lower := pair[1]
	enemy.position = knight.position + Vector2(-64, -31)
	lower.position = knight.position + Vector2(-69, 10)
	lower.frame_state = "walk"
	lower.attack_cooldown = 0.12
	var anchor := Vector2(622, 398)
	var rest := {knight: anchor, enemy: anchor + Vector2(-71, -43), lower: anchor + Vector2(-55, 55)}
	var goals := rest.duplicate()
	stage._relay_steps([enemy, lower], knight, goals)
	assert_between(goals[lower].y, anchor.y + 34.0, rest[lower].y - 1.0)
	stage.battle.combat_elapsed = 0.24
	stage.last_time = stage.battle.combat_elapsed
	stage._strike(lower, knight)
	lower.attack_cooldown = 0.9
	lower.frame_state = "attack"
	goals = rest.duplicate()
	stage._relay_steps([lower, enemy], knight, goals)
	assert_lt(Vector2(goals[lower]).distance_to(anchor), 65.0)
	assert_gt(Vector2(goals[lower]).distance_to(goals[enemy]), 72.0)
	assert_eq(goals[knight], anchor)
	assert_eq(goals[enemy], rest[enemy])
	assert_eq(lower.position, knight.position + Vector2(-69, 10))
	assert_eq(lower.attack_cooldown, 0.9)
	assert_eq(lower.target, knight)
	# A close Guard can already have pushed this Thrall inward.
	var inside := rest.duplicate()
	inside[lower] = anchor + Vector2(-32, 72)
	stage._relay_steps([enemy, lower], knight, inside)
	assert_eq(inside[lower], anchor + Vector2(-47, 33))
	stage.last_time += 0.25
	goals = rest.duplicate()
	stage._relay_steps([enemy, lower], knight, goals)
	assert_eq(goals, rest)


func test_wager_pursuit_preserves_other_lanes_targets_and_facing() -> void:
	var pair := _pursuit_pair()
	var knight := pair[0]
	var lower := pair[1]
	var anchor := Vector2(622, 398)
	var rest := {knight: anchor, enemy: anchor + Vector2(-71, -43), lower: anchor + Vector2(-55, 55)}
	var goals := rest.duplicate()
	enemy.position = knight.position + Vector2(-64, -31)
	lower.position = knight.position + Vector2(-90, 10)
	stage._relay_steps([enemy, lower], knight, goals)
	assert_eq(goals, rest)
	lower.position.x = knight.position.x - 69
	enemy.target = source
	stage._relay_steps([enemy, lower], knight, goals)
	assert_eq(goals, rest)
	enemy.target = knight
	lower.frame_state = "hit"
	stage._relay_steps([enemy, lower], knight, goals)
	assert_eq(goals, rest)
	lower.frame_state = "walk"
	lower.position.x = knight.position.x + 1
	stage._strike(lower, knight)
	lower.position.x = knight.position.x - 69
	stage._relay_steps([enemy, lower], knight, goals)
	assert_eq(goals, rest, "Crossing after impact does not reverse the locked facing")


func test_wager_upper_thrall_finishes_before_crossing_under_the_knight() -> void:
	var pair := _pursuit_pair()
	var knight := pair[0]
	var lower := pair[1]
	var anchor := Vector2(469, 270)
	var rest := {knight: anchor, enemy: anchor + Vector2(41, 52), lower: anchor + Vector2(-71, 27)}
	var goals := rest.duplicate()
	stage._relay_steps([enemy, lower], knight, goals)
	enemy.position = knight.position + Vector2(8, 39)
	lower.position = knight.position + Vector2(-28, 61)
	stage.battle.combat_elapsed = 0.3
	stage.last_time = stage.battle.combat_elapsed
	stage._strike(enemy, knight)
	goals = rest.duplicate()
	stage._relay_steps([enemy, lower], knight, goals)
	assert_lte(goals[enemy].y, anchor.y + 44.0)
	assert_gt(goals[enemy].x, anchor.x)
	assert_eq(goals[knight], anchor)
	assert_eq(enemy.position, knight.position + Vector2(8, 39))
	enemy.position.x = knight.position.x - 20
	stage.last_time += 0.28
	stage._relay_steps([enemy, lower], knight, goals)
	assert_lt(goals[enemy].x, anchor.x)


func test_wager_near_swing_closes_then_releases_on_the_same_side() -> void:
	var pair := _pursuit_pair()
	var knight := pair[0]
	var lower := pair[1]
	var anchor := Vector2(429, 299)
	enemy.position = knight.position + Vector2(35, 23)
	lower.position = knight.position + Vector2(2, 49)
	lower.attack_cooldown = 0.03
	var rest := {knight: anchor, enemy: anchor + Vector2(72, -24), lower: anchor + Vector2(44, 68)}
	var goals := rest.duplicate()
	stage._relay_steps([enemy, lower], knight, goals)
	assert_false(stage.circling_knight)
	assert_gt(goals[lower].x, anchor.x)
	assert_lt(Vector2(goals[lower]).distance_to(anchor), 63.0)
	assert_eq(goals[enemy], rest[enemy])
	stage.battle.combat_elapsed = stage.last_time
	stage._strike(lower, knight)
	lower.frame_state = "attack"
	lower.attack_cooldown = 0.9
	lower.position = knight.position + Vector2(-2, 50)
	var contact := goals.duplicate()
	goals = rest.duplicate()
	stage._relay_steps([lower, enemy], knight, goals)
	assert_eq(goals, contact)
	assert_eq(lower.position, knight.position + Vector2(-2, 50))
	assert_eq(lower.attack_cooldown, 0.9)
	stage.last_time += 0.26
	goals = rest.duplicate()
	stage._relay_steps([enemy, lower], knight, goals)
	assert_eq(goals, rest)


func test_wager_late_crossing_uses_the_open_side_then_respects_facing() -> void:
	var pair := _pursuit_pair()
	var knight := pair[0]
	var lower := pair[1]
	var anchor := Vector2(440, 305)
	enemy.position = knight.position + Vector2(42, 20)
	lower.position = knight.position + Vector2(9.7, 46.5)
	lower.attack_cooldown = 0.133
	var rest := {knight: anchor, enemy: anchor + Vector2(66, -17), lower: anchor + Vector2(32, 78)}
	var goals := rest.duplicate()
	stage._relay_steps([enemy, lower], knight, goals)
	assert_true(stage.circling_knight)
	assert_lt(goals[lower].x, rest[lower].x)
	stage.battle.combat_elapsed = stage.last_time
	stage._strike(lower, knight)
	goals = rest.duplicate()
	stage._relay_steps([enemy, lower], knight, goals)
	assert_false(stage.circling_knight)
	assert_eq(goals, rest, "A left-facing hit cancels a predicted crossing")


func test_wager_second_swing_uses_clear_space_after_the_knight_passes() -> void:
	var pair := _pursuit_pair()
	var knight := pair[0]
	var lower := pair[1]
	var anchor := Vector2(483, 279)
	enemy.position = knight.position + Vector2(-14, 33)
	lower.position = knight.position + Vector2(-53, 43)
	knight.frame_state = "hit"
	lower.attack_cooldown = 0.15
	var rest := {knight: anchor, enemy: anchor + Vector2(26, 89), lower: anchor + Vector2(-51, 72)}
	var goals := rest.duplicate()
	stage._relay_steps([enemy, lower], knight, goals)
	assert_between(goals[lower].y, anchor.y + 31.0, rest[lower].y - 1.0)
	stage.battle.combat_elapsed = stage.last_time
	stage._strike(lower, knight)
	lower.attack_cooldown = 0.9
	goals = rest.duplicate()
	stage._relay_steps([lower, enemy], knight, goals)
	assert_lt(goals[lower].x, anchor.x)
	assert_lt(Vector2(goals[lower]).distance_to(anchor), 64.0)
	assert_eq(goals[knight], anchor)
	assert_eq(goals[enemy], rest[enemy])
	assert_eq(lower.target, knight)
	rest[enemy] = anchor + Vector2(-48, 62)
	goals = rest.duplicate()
	stage._relay_steps([enemy, lower], knight, goals)
	assert_eq(goals, rest, "The upper Thrall is already in the lane")
	rest[enemy] = anchor + Vector2(26, 89)
	goals = rest.duplicate()
	knight.target = enemy
	stage._relay_steps([enemy, lower], knight, goals)
	assert_eq(goals, rest)


func test_wager_moving_pair_at_reach_does_not_feint_into_a_blocked_lane() -> void:
	var pair := _pursuit_pair()
	var knight := pair[0]
	var lower := pair[1]
	var anchor := Vector2(498, 302)
	enemy.position = knight.position + Vector2(-26, 38)
	lower.position = knight.position + Vector2(-42, 58)
	lower.attack_cooldown = 0.1
	lower.frame_state = "walk"
	var rest := {knight: anchor, enemy: anchor + Vector2(18, 83), lower: anchor + Vector2(-50, 93)}
	var goals := rest.duplicate()
	stage._relay_steps([enemy, lower], knight, goals)
	assert_eq(goals, rest)
	lower.frame_state = "idle"
	stage._relay_steps([enemy, lower], knight, goals)
	assert_eq(goals, rest, "Both actors are in the same lane")
	enemy.position.x = knight.position.x - 6.0
	lower.frame_state = "walk"
	stage._relay_steps([enemy, lower], knight, goals)
	assert_eq(goals, rest, "Keep walking until the attack is ready to start")
	lower.frame_state = "idle"
	stage._relay_steps([enemy, lower], knight, goals)
	assert_lt(goals[lower].y, rest[lower].y)


func test_wager_counterattack_during_recoil_keeps_the_exit_lane_open() -> void:
	var pair := _pursuit_pair()
	var knight := pair[0]
	var lower := pair[1]
	var anchor := Vector2(722, 316)
	enemy.position = knight.position + Vector2(-13, 32)
	lower.position = knight.position + Vector2(-45, 54)
	lower.frame_state = "attack"
	lower.attack_cooldown = 0.9
	stage.battle.combat_elapsed = stage.last_time
	stage._react(source, lower, 6.0, true)
	stage._strike(lower, knight)
	var rest := {knight: anchor, enemy: anchor + Vector2(54, 22), lower: anchor + Vector2(-50, 93)}
	var goals := rest.duplicate()
	stage._relay_steps([enemy, lower], knight, goals)
	assert_eq(goals, rest, "Do not replace an active recoil with another lunge")
	assert_true(stage.responses.has(lower))
	assert_eq(stage.attacks[lower].target, knight)
	assert_eq(lower.attack_cooldown, 0.9)


func test_wager_upper_swing_eases_in_and_releases_above_the_lower_lane() -> void:
	var pair := _pursuit_pair()
	var knight := pair[0]
	var lower := pair[1]
	var anchor := Vector2(633, 398)
	enemy.position = knight.position + Vector2(-63, -30)
	lower.position = knight.position + Vector2(-67, 10)
	lower.attack_cooldown = 0.6
	enemy.attack_cooldown = 0.20
	stage._strike(enemy, knight)
	stage.last_time = 0.5
	var rest := {knight: anchor, enemy: anchor + Vector2(-70, -42), lower: anchor + Vector2(-55, 34)}
	var goals := rest.duplicate()
	stage._relay_steps([lower, enemy], knight, goals)
	assert_eq(goals, rest, "Leave room for the Knight to turn during the earlier swing")
	enemy.attack_cooldown = 0.13
	stage._relay_steps([lower, enemy], knight, goals)
	var prep := Vector2(goals[enemy]).distance_to(rest[enemy])
	assert_between(prep, 0.5, 8.0)
	stage.battle.combat_elapsed = stage.last_time
	stage._strike(enemy, knight)
	enemy.frame_state = "attack"
	enemy.attack_cooldown = 0.9
	goals = rest.duplicate()
	stage._relay_steps([enemy, lower], knight, goals)
	var shift := Vector2(goals[enemy]).distance_to(rest[enemy])
	assert_gt(shift, prep)
	assert_lte(shift, 12.001)
	assert_lt(Vector2(goals[enemy]).distance_to(anchor), 73.0)
	assert_gt(Vector2(goals[enemy]).distance_to(goals[lower]), 68.0)
	assert_eq(goals[lower], rest[lower])
	assert_eq(goals[knight], anchor)
	assert_eq(enemy.position, knight.position + Vector2(-63, -30))
	assert_eq(enemy.target, knight)
	assert_eq(enemy.attack_cooldown, 0.9)
	stage.last_time += 0.25
	goals = rest.duplicate()
	stage._relay_steps([lower, enemy], knight, goals)
	assert_eq(goals, rest)


func test_wager_upper_diagonal_step_respects_the_partner_and_recoil() -> void:
	var pair := _pursuit_pair()
	var knight := pair[0]
	var lower := pair[1]
	var anchor := Vector2(585, 427)
	enemy.position = knight.position + Vector2(-53, -43)
	lower.position = knight.position + Vector2(-73, -20)
	enemy.frame_state = "walk"
	enemy.attack_cooldown = 0.02
	stage._strike(enemy, knight)
	stage.last_time = 0.5
	var rest := {knight: anchor, enemy: anchor + Vector2(-51, -66), lower: anchor + Vector2(-93, 17)}
	var goals := rest.duplicate()
	stage._relay_steps([enemy, lower], knight, goals)
	assert_lt(Vector2(goals[enemy]).distance_to(anchor), 74.0)
	assert_gt(goals[enemy].x, rest[enemy].x)
	assert_gt(goals[enemy].y, rest[enemy].y)
	assert_eq(goals[lower], rest[lower])
	rest[lower] = anchor + Vector2(-59, -24)
	goals = rest.duplicate()
	stage._relay_steps([lower, enemy], knight, goals)
	assert_eq(goals, rest, "The partner is already in the path")
	rest[lower] = anchor + Vector2(-93, 17)
	goals = rest.duplicate()
	stage.battle.combat_elapsed = stage.last_time
	stage._react(source, enemy, 6.0, true)
	stage._relay_steps([enemy, lower], knight, goals)
	assert_eq(goals, rest)
	assert_true(stage.responses.has(enemy))


func test_wager_upper_approach_keeps_facing_and_existing_contacts() -> void:
	var pair := _pursuit_pair()
	var knight := pair[0]
	var lower := pair[1]
	var anchor := Vector2(626, 399)
	enemy.position = knight.position + Vector2(-64, -30)
	lower.position = knight.position + Vector2(-70, 10)
	lower.attack_cooldown = 0.6
	var rest := {knight: anchor, enemy: anchor + Vector2(-71, -42), lower: anchor + Vector2(-55, 33)}
	var goals := rest.duplicate()
	stage._relay_steps([enemy, lower], knight, goals)
	assert_eq(goals, rest, "Recovery from the previous target still owns the pose")
	stage._strike(enemy, knight)
	stage.last_time = 0.5
	rest[enemy] = anchor + Vector2(-54, -39)
	goals = rest.duplicate()
	stage._relay_steps([enemy, lower], knight, goals)
	assert_eq(goals, rest)
	rest[enemy] = anchor + Vector2(-71, -42)
	goals = rest.duplicate()
	lower.target = source
	stage._relay_steps([enemy, lower], knight, goals)
	assert_eq(goals, rest)
	lower.target = knight
	enemy.position.x = knight.position.x + 4.0
	stage.battle.combat_elapsed = stage.last_time
	stage._strike(enemy, knight)
	enemy.position.x = knight.position.x - 64.0
	stage._relay_steps([enemy, lower], knight, goals)
	assert_eq(goals, rest, "Do not reverse the locked attack")


func test_wager_ranger_yields_before_a_crossing_and_returns_to_the_same_foot() -> void:
	source.visual_role = "ranger"
	source.position = Vector2(460, 330)
	enemy.position = Vector2(470, 350)
	for rate in [30, 60, 120]:
		var dt := 1.0 / float(rate)
		for frame in range(rate / 5):
			stage.offsets[source] = Vector2.ZERO
			stage._yield_to_front(source, [enemy], dt)
			if frame == 0:
				assert_almost_eq(stage.display_point(source).x, 460.0 - 270.0 * dt, 0.001)
		assert_eq(stage.display_point(source), Vector2(432, 330))
		for frame in range(rate / 2):
			stage.offsets[source] = Vector2.ZERO
			stage._yield_to_front(source, [], dt)
			if frame == 0:
				assert_almost_eq(stage.display_point(source).x, 432.0 + 120.0 * dt, 0.001)
		assert_eq(stage.display_point(source), source.position)
	assert_eq(source.position, Vector2(460, 330))
	assert_eq(enemy.position, Vector2(470, 350))


func test_wager_shield_needs_more_room_than_a_passing_thrall() -> void:
	source.visual_role = "ranger"
	source.position = Vector2(460, 330)
	enemy.position = Vector2(506, 342)
	stage.offsets[source] = Vector2.ZERO
	stage._yield_to_front(source, [enemy], 1.0 / 30.0)
	assert_eq(stage.display_point(source), source.position)
	enemy.visual_role = "crypt_guard"
	stage._yield_to_front(source, [enemy], 1.0 / 30.0)
	assert_eq(stage.display_point(source), Vector2(452, 330))


func test_wager_ranger_ignores_a_distant_or_rear_crossing_and_respects_the_edge() -> void:
	source.visual_role = "ranger"
	source.position = Vector2(90, 330)
	stage.offsets[source] = Vector2.ZERO
	for delta in [Vector2(2, -25), Vector2(10, 105), Vector2(66, 8), Vector2(-58, 16)]:
		enemy.position = source.position + delta
		stage._yield_to_front(source, [enemy], 1.0 / 30.0)
		assert_eq(stage.display_point(source), source.position)
	enemy.position = source.position + Vector2(1, 12)
	stage._yield_to_front(source, [enemy], 1.0 / 30.0)
	assert_eq(stage.display_point(source), Vector2(82, 330))
	source.position.x = 83.0
	stage.offsets[source] = Vector2.ZERO
	stage._yield_to_front(source, [enemy], 1.0 / 120.0)
	assert_eq(stage.display_point(source), Vector2(82, 330))


func test_wager_recoil_and_recovery_share_one_draw_step() -> void:
	for rate in [30, 60, 120]:
		stage.drawn_front.clear()
		stage.routes[enemy] = Vector2.ZERO
		var dt := 1.0 / float(rate)
		var previous := enemy.position
		for shift in [42.0, -38.0, -22.0, 0.0, 0.0, 0.0]:
			stage.offsets[enemy] = Vector2(shift, 0)
			stage._guide_front([enemy], dt)
			var foot := stage.display_point(enemy)
			assert_lte(foot.distance_to(previous), 840.0 * dt + 0.001)
			previous = foot
		assert_eq(previous, enemy.position)
		assert_eq(enemy.position, Vector2.ZERO)


func test_wager_melee_keeps_room_at_the_shield_after_recoil() -> void:
	source.team = 1
	source.visual_role = "crypt_guard"
	source.position = Vector2(580, 310)
	var knight: BattleUnit = autofree(BattleUnit.new())
	knight.position = Vector2(445, 310)
	source.target = knight
	enemy.position = Vector2(514, 310)
	stage.routes[enemy] = Vector2.ZERO
	stage.offsets[source] = Vector2(-12, 0)
	stage.offsets[enemy] = Vector2(12, 0)
	stage._guide_front([source, enemy, knight], 1.0 / 60.0)
	assert_almost_eq(stage.display_point(source).x - stage.display_point(enemy).x, 76.0, 0.01)
	assert_eq(enemy.position, Vector2(514, 310))
	assert_eq(source.position, Vector2(580, 310))


func test_wager_bite_closes_the_gap_and_releases_without_moving_jack() -> void:
	source.visual_role = "jack"
	source.position = Vector2(0, 310)
	enemy.position = Vector2(116, 310)
	stage.routes[enemy] = Vector2.ZERO
	stage.offsets[enemy] = Vector2.ZERO
	stage.last_time = 0.02
	stage._guide_front([source, enemy], 1.0 / 30.0)
	assert_almost_eq(stage.display_point(enemy).x, 108.0, 0.01)
	assert_eq(stage.display_point(source), source.position)
	stage.last_time = 0.30
	stage.offsets[enemy] = Vector2.ZERO
	stage._guide_front([source, enemy], 1.0 / 30.0)
	assert_eq(stage.display_point(enemy), enemy.position)


func test_wager_guard_and_thrall_have_room_without_moving_combat_positions() -> void:
	stage.attacks.clear()
	source.team = 1
	source.visual_role = "crypt_guard"
	source.position = Vector2(663, 363)
	enemy.position = Vector2(617, 363)
	stage.routes[enemy] = Vector2.ZERO
	stage.last_time = 2.0
	for frame in 12:
		stage._advance([source, enemy], 1.0 / 60.0)
	var gap := stage.display_point(source) - stage.display_point(enemy)
	assert_between(gap.x, 79.0, 82.0)
	assert_eq(source.position, Vector2(663, 363))
	assert_eq(enemy.position, Vector2(617, 363))


func test_wager_guard_keeps_the_last_side_of_jack_and_knight_during_a_close_pass() -> void:
	var anchor := Vector2(551, 366)
	for side in [-1.0, 1.0]:
		var previous := anchor + Vector2(54.0 * side, 18.0)
		var goal := anchor + Vector2(-2.0 * side, 23.0)
		var clear := stage._guard_clearance(goal, anchor, previous, true)
		assert_eq(clear.y, goal.y)
		var braced := stage._guard_clearance(goal, anchor, previous, false)
		assert_eq(braced.y, goal.y)
		assert_almost_eq((braced.x - anchor.x) * side, 57.0, 0.01)
		assert_almost_eq((clear.x - anchor.x) * side, 78.0, 0.01)
		for distant in [Vector2(0, -35), Vector2(0, 110), Vector2(85, 18)]:
			assert_eq(stage._guard_clearance(anchor + distant, anchor, previous, true), anchor + distant)
		var crossing := anchor + Vector2(-20.0 * side, 30.0)
		var released := stage._guard_clearance(crossing, anchor, previous, true)
		assert_lt((released.x - anchor.x) * side, 0.0)
		var edge := stage._guard_clearance(anchor + Vector2(0, 75), anchor, previous, true)
		assert_between(absf(edge.x - anchor.x), 1.0, 25.0)


func test_campaign_mounts_impacts_only_on_selected_encounters() -> void:
	var save := preload("res://scripts/core/run_save_service.gd").instance()
	var original_path: String = save.path
	save.path = ""
	for card in ["bone_ritual", "bone_swarm", "ossuary_gate", "black_lantern_road", "death_wager", "bone_patrol", "bone_crush"]:
		RunState.reset_run()
		RunState.choose_protagonist("knight")
		RunState.active_card_id = card
		RunState.select_encounter(RunState.get_card(card).target_path)
		var scene: Control = preload("res://scenes/battle/battle.tscn").instantiate()
		add_child(scene)
		if card in ["bone_swarm", "bone_crush"]:
			assert_null(scene._ritual_stage)
			await scene._play_combat_intro()
		var mounted: Node = scene.units_layer.get_node_or_null("RitualStage")
		if card in ["bone_ritual", "bone_swarm", "bone_crush", "ossuary_gate", "black_lantern_road", "death_wager"]:
			assert_not_null(mounted)
			if mounted != null:
				assert_true(mounted.impact_enabled)
				if card in ["bone_swarm", "bone_crush"]:
					assert_same(mounted, scene._swarm)
					assert_true(mounted.has_reserves())
					var expected: Array = mounted.SWARM_LANES if card == "bone_swarm" else mounted.CRUSH_LANES
					assert_eq(mounted.routes.size(), expected.size())
					for route in expected:
						assert_true(route in mounted.routes.values())
				elif card == "death_wager":
					assert_eq(mounted.routes.size(), 2)
					for route in STAGE.WAGER_ROUTES:
						assert_true(route in mounted.routes.values())
					assert_true(scene._is_death_wager_encounter())
				elif card == "ossuary_gate":
					assert_eq(mounted.routes.size(), 1)
				elif card == "black_lantern_road":
					assert_eq(mounted.routes.size(), 3)
					assert_not_null(scene.black_lantern_light_controller)
		else:
			assert_null(mounted)
		scene.free()
	RunState.reset_run()
	save.path = original_path


func test_ritual_ranged_poses_preserve_contact_and_recover_without_redrawing() -> void:
	var save := preload("res://scripts/core/run_save_service.gd").instance()
	var original_path: String = save.path
	save.path = ""
	for card in ["bone_ritual", "bone_swarm", "ossuary_gate", "black_lantern_road", "death_wager", "bone_patrol", "bone_crush"]:
		RunState.reset_run()
		RunState.choose_protagonist("mage")
		RunState.recruit_companion("ranger", "Test")
		RunState.active_card_id = card
		RunState.select_encounter(RunState.get_card(card).target_path)
		var scene: Control = preload("res://scenes/battle/battle.tscn").instantiate()
		add_child(scene)
		if card in ["bone_swarm", "bone_crush"]:
			assert_null(scene._ritual_stage)
			await scene._play_combat_intro()
		var tested := 0
		for actor: BattleUnit in scene.units:
			var enabled: bool = card in ["bone_ritual", "bone_swarm", "bone_crush", "ossuary_gate", "black_lantern_road", "death_wager"] and actor.visual_role in ["mage", "ranger"]
			assert_eq(actor.ritual_ranged_poses, enabled, card + "/" + actor.visual_role)
			if not enabled:
				continue
			tested += 1
			var mage := actor.visual_role == "mage"
			var frames := actor.sprite_frames
			actor.start_combat()
			actor.target = scene.units.back()
			for i in 3:
				actor.attack_cooldown = [0.20, 0.12, 0.04][i]
				actor._readability_windup(actor.target)
				assert_eq(actor.art_sprite.texture, frames.get_frame_texture("attack", i if mage else i + 1))
			actor._play_frame_one_shot("attack")
			assert_eq(actor.art_sprite.texture, frames.get_frame_texture("attack", 2 if mage else 4))
			for i in 3:
				actor._update_frame_animation([0.03, 0.06, 0.11][i])
				var pose: int = [3, 4, 5][i] if mage else [4, 4, 5][i]
				assert_eq(actor.art_sprite.texture, frames.get_frame_texture("attack", pose))
		assert_eq(tested, 2 if card in ["bone_ritual", "bone_swarm", "bone_crush", "ossuary_gate", "black_lantern_road", "death_wager"] else 0)
		scene.free()
	RunState.reset_run()
	save.path = original_path


func test_knight_closing_pose_only_on_ready_forward_steps_and_releases_on_time() -> void:
	var save := preload("res://scripts/core/run_save_service.gd").instance()
	var original_path: String = save.path
	save.path = ""
	RunState.reset_run()
	RunState.choose_protagonist("knight")
	RunState.active_card_id = "bone_ritual"
	RunState.select_encounter(RunState.get_card("bone_ritual").target_path)
	var scene: Control = preload("res://scenes/battle/battle.tscn").instantiate()
	add_child(scene)
	var hero: BattleUnit = scene.units.front()
	var victim: BattleUnit = scene.units.back()
	assert_true(hero.ritual_knight_poses)
	hero.start_combat()
	hero.target = victim
	var reach := hero.attack_range + victim.body_radius
	var start := hero.position
	var idle := hero.sprite_frames.get_frame_texture("idle", 0)
	for side in [Vector2.RIGHT, Vector2.LEFT]:
		hero._set_facing_left(side.x < 0)
		hero.art_sprite.texture = idle
		victim.position = start + side * (reach + 18.0)
		hero.attack_cooldown = 0.3
		hero._ritual_closing_pose(side)
		assert_eq(hero.art_sprite.texture, idle)
		hero.attack_cooldown = 0.01
		hero._ritual_closing_pose(-side)
		assert_eq(hero.art_sprite.texture, idle)
		hero._ritual_closing_pose(side)
		assert_eq(hero.art_sprite.texture, hero.sprite_frames.get_frame_texture("attack", 1))
		victim.position = start + side * (reach + 8.0)
		hero._ritual_closing_pose(side)
		assert_eq(hero.art_sprite.texture, hero.sprite_frames.get_frame_texture("attack", 2))
		assert_eq(hero.position, start)
		assert_eq(hero.attack_cooldown, 0.01)
	hero._play_frame_one_shot("attack")
	for i in 3:
		hero._update_frame_animation([0.06, 0.09, 0.11][i])
		assert_eq(hero.art_sprite.texture, hero.sprite_frames.get_frame_texture("attack", 3+i))
	hero._update_frame_animation(0.06)
	assert_eq(hero.art_sprite.texture, idle)
	scene.free()
	RunState.reset_run()
	save.path = original_path

func test_lantern_foot_stays_on_same_side_of_pool_after_recoil() -> void:
	var pools: Array[Vector2] = [Vector2(850,380), Vector2(1000,380)]
	for x in [690,756,757,758,850,925,1000,1092,1093,1094]:
		enemy.position = Vector2(x, 344)
		for push in [Vector2(-150,40), Vector2(150,-40), Vector2(0,120)]:
			stage.offsets[enemy] = push
			stage._keep_lantern_contacts([enemy], pools)
			var point := stage.display_point(enemy) + BlackLanternLightController.FOOT_OFFSET
			var inside := minf(point.distance_to(pools[0]), point.distance_to(pools[1])) <= BlackLanternLightController.POOL_RADIUS
			assert_eq(inside, x >= 757 and x <= 1093)
			assert_eq(enemy.position, Vector2(x,344))

func test_lantern_edge_uses_original_position_without_rounding_drift() -> void:
	var pools: Array[Vector2] = [Vector2(854.12,377.54), Vector2(1048.56005859375,405.700012207031)]
	stage.view = Transform2D(Vector2(1.04,0),Vector2(0.34,1.44),Vector2(-149,-160))
	enemy.position = Vector2(1135.211547851562,403.471771240234)
	stage.offsets[enemy] = Vector2(-143.035095214844,14.290943145752)
	stage._keep_lantern_contacts([enemy], pools)
	assert_true(stage.display_point(enemy) == enemy.position)

func test_light_constraint_releases_between_active_phases() -> void:
	for cycle in [0.0, BlackLanternLightController.CYCLE_SECONDS]:
		for t in [0.0, 0.75, 5.15, 6.1]:
			assert_almost_eq(stage._light_constraint(t + cycle), 0.0, 0.00001)
		for t in [1.4, 2.8, 4.49]:
			assert_almost_eq(stage._light_constraint(t + cycle), 1.0, 0.00001)
		for t in [1.19, 4.715]:
			assert_almost_eq(stage._light_constraint(t + cycle), 0.5, 0.0001)
