extends GutTest

# RunState is instantiated independently to avoid mutating the player's run.
const STATE := preload("res://scripts/core/run_state.gd")

func _state() -> Node:
	var state := STATE.new() as Node
	add_child_autofree(state)
	state.call("reset_run")
	assert_true(state.call("choose_protagonist", "knight"))
	return state

func test_solo_party_scales_both_hero_and_enemy_pressure() -> void:
	var state := _state()
	assert_eq(state.call("get_party_size"), 1)
	assert_eq(state.call("get_party_hp_multiplier"), 2.2)
	assert_eq(state.call("get_party_damage_multiplier"), 1.9)
	assert_eq(state.call("get_enemy_hp_multiplier"), 0.82)
	assert_eq(state.call("get_enemy_base_damage_multiplier"), 0.80)
	assert_eq(state.get_party_attack_interval_multiplier(), 0.8)
	assert_eq(state.get_party_move_speed_multiplier(), 1.1)

func test_duo_party_uses_intermediate_scaling() -> void:
	var state := _state()
	assert_true(state.call("recruit_companion", "ranger", "GUT test-only companion"))
	assert_eq(state.call("get_party_size"), 2)
	assert_eq(state.call("get_party_hp_multiplier"), 1.5)
	assert_eq(state.call("get_party_damage_multiplier"), 1.45)
	assert_eq(state.call("get_enemy_hp_multiplier"), 0.92)
	assert_eq(state.call("get_enemy_base_damage_multiplier"), 0.90)

func test_trio_uses_authored_enemy_baseline_with_hero_compensation() -> void:
	var state := _state()
	assert_true(state.call("recruit_companion", "ranger", "test"))
	assert_true(state.call("recruit_companion", "mage", "test"))
	assert_eq(state.call("get_party_size"), 3)
	assert_eq(state.call("get_party_hp_multiplier"), 1.2)
	assert_eq(state.call("get_party_damage_multiplier"), 1.2)
	assert_eq(state.call("get_enemy_hp_multiplier"), 1.0)
	assert_eq(state.call("get_enemy_base_damage_multiplier"), 1.0)

func test_protagonist_cannot_be_recruited_twice() -> void:
	var state := _state()
	assert_false(state.call("can_recruit_companion", "knight"))
	assert_false(state.call("recruit_companion", "knight", "impossible"))
	assert_eq(state.call("get_party_size"), 1)

func test_joined_companion_cannot_be_recruited_twice() -> void:
	var state := _state()
	assert_true(state.call("recruit_companion", "mage", "accepted"))
	assert_false(state.call("recruit_companion", "mage", "duplicate"))
	assert_eq(state.call("get_party_size"), 2)


func test_recruitment_preserves_absolute_wounds_and_new_hero_enters_full() -> void:
	var state := _state()
	state.record_battle_health("knight", 73.0)
	assert_true(state.add_hero_upgrade("knight_iron_oath"))
	var solo: Dictionary = state.get_effective_hero_stats("knight")
	assert_true(state.recruit_companion("ranger", "test"))
	var duo: Dictionary = state.get_effective_hero_stats("knight")
	assert_eq(state.get_hero_current_hp("knight"), 73.0)
	assert_eq(state.get_hero_current_hp("ranger"), 135.0)
	assert_almost_eq(duo.hp, solo.hp / 2.2 * 1.5, 0.001)
	assert_almost_eq(duo.damage, solo.damage / 1.9 * 1.45, 0.001)
	assert_eq(state.get_party_group_bonus_text(), "HP +50% • УРОН +45%")
	assert_true(state.recruit_companion("mage", "test"))
	assert_eq(state.get_hero_current_hp("knight"), 73.0)
	assert_eq(state.get_hero_current_hp("ranger"), 108.0) # clamped, not healed
	assert_eq(state.get_hero_current_hp("mage"), 96.0)
	assert_eq(state.get_party_group_bonus_text(), "HP +20% • УРОН +20%")
	assert_string_contains(state.get_party_strength_text(), "ВРАГИ: 100%")


func test_existing_absolute_hp_is_not_refilled_by_new_capacity() -> void:
	var state := _state()
	assert_true(state.recruit_companion("ranger", "test"))
	# Old duo save held a wounded Knight and full Ranger at the old cap.
	state.hero_current_hp = {"knight": 102.5, "ranger": 108.0}
	state.clamp_party_health()
	assert_eq(state.get_hero_current_hp("knight"), 102.5)
	assert_eq(state.get_hero_max_hp("knight"), 225.0)
	assert_eq(state.get_hero_current_hp("ranger"), 108.0)
	assert_eq(state.get_hero_max_hp("ranger"), 135.0)
