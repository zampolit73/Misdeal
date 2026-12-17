extends GutTest

# Real BattleUnit scene + shipped Knight Resource. No mock damage formulas.
const UNIT_SCENE := preload("res://scenes/battle/unit.tscn")
const KNIGHT: UnitData = preload("res://resources/units/knight.tres")

func _knight() -> BattleUnit:
	# Unit effects (damage text/sparks) are created as siblings of the actor.
	# Own the complete battle-test subtree, not just the original Unit node.
	var arena := Node2D.new()
	add_child_autofree(arena)
	var unit := UNIT_SCENE.instantiate() as BattleUnit
	unit.configure(KNIGHT, 0, Vector2(260, 350))
	arena.add_child(unit)
	unit.set_process(false)
	unit.set_process_input(false)
	return unit

func test_shipped_knight_stats_are_loaded_from_resource() -> void:
	var unit := _knight()
	assert_eq(unit.max_hp, 150.0)
	assert_eq(unit.hp, 150.0)
	assert_eq(unit.damage, 18.0)
	assert_eq(unit.attack_interval, 0.9)

func test_tactical_orders_accept_valid_and_reject_unknown() -> void:
	var unit := _knight()
	for order_id in ["assault", "hunt", "formation", "sacrifice", "defiance"]:
		unit.set_tactical_order(order_id)
		assert_eq(unit.tactical_order, order_id)
	unit.set_tactical_order("unknown_future_order")
	assert_eq(unit.tactical_order, "assault")

func test_damage_respects_incoming_damage_multiplier() -> void:
	var unit := _knight()
	unit.damage_taken_multiplier = 0.8
	unit.take_damage(25.0)
	assert_eq(unit.hp, 130.0)
	assert_true(unit.alive)

func test_heal_caps_at_maximum_health() -> void:
	var unit := _knight()
	unit.take_damage(40.0)
	unit.heal(100.0)
	assert_eq(unit.hp, unit.max_hp)

func test_negative_or_zero_heal_does_not_restore_health() -> void:
	var unit := _knight()
	unit.take_damage(35.0)
	unit.heal(-25.0)
	unit.heal(0.0)
	assert_eq(unit.hp, 115.0)

func test_lethal_damage_clamps_hp_and_ends_unit_life() -> void:
	var unit := _knight()
	unit.take_damage(1000.0)
	assert_eq(unit.hp, 0.0)
	assert_false(unit.alive)
	assert_false(unit.combat_started)

func test_dead_unit_cannot_receive_healing() -> void:
	var unit := _knight()
	unit.take_damage(1000.0)
	unit.heal(1000.0)
	assert_eq(unit.hp, 0.0)
	assert_false(unit.alive)

func test_start_combat_transitions_from_preparation() -> void:
	var unit := _knight()
	assert_false(unit.combat_started)
	unit.start_combat()
	assert_true(unit.combat_started)
	assert_false(unit.placement_enabled)

func test_zero_loss_hit_does_not_create_damage_readout_or_recoil() -> void:
	var unit := _knight()
	var starting_children := unit.get_parent().get_child_count()
	unit.damage_taken_multiplier = 0.0
	unit.take_damage(40.0, "bone_thrall", Vector2(220,350))
	assert_eq(unit.hp, unit.max_hp)
	assert_eq(unit.get_parent().get_child_count(), starting_children,
		"No false damage number or impact lines")
	assert_eq(unit.hit_flash_time, 0.0)
	assert_eq(unit.hit_kick_offset, Vector2.ZERO)


func test_float_readouts_use_real_values_and_preserve_actor_transform() -> void:
	var unit := _knight()
	var origin := unit.global_position
	unit.take_damage(0.25, "", Vector2.ZERO, null, true)
	unit.heal(0.25)
	var texts: Array[String] = []
	for n in get_tree().get_nodes_in_group("combat_float_readouts"):
		if n.get_parent().get_parent() == unit.get_parent():
			texts.append(n.text)
			assert_eq(n.get_theme_font_size("font_size"), 18)
			assert_true(n.get_theme_font("font").resource_path.ends_with("LiberationSerif-Bold.ttf"))
			assert_eq(n.mouse_filter, Control.MOUSE_FILTER_IGNORE)
			assert_false(n.z_as_relative)
			assert_gt(n.size.x, 0.0)
	assert_eq(texts, ["-<1", "+<1"])
	assert_eq(unit.global_position, origin)
	assert_eq(unit.hp, unit.max_hp)


func test_lethal_damage_readout_reports_actual_remaining_hp() -> void:
	var unit := _knight()
	unit.hp = 7.0
	unit.health_bar.value = unit.hp
	var losses: Array[float] = []
	unit.damage_received.connect(func(_victim: BattleUnit, loss: float) -> void: losses.append(loss))
	unit.take_damage(40.0, "", Vector2.ZERO, null, true)
	var texts: Array[String] = []
	for n in get_tree().get_nodes_in_group("combat_float_readouts"):
		if n.get_parent().get_parent() == unit.get_parent():
			texts.append(n.text)
			assert_eq(n.get_theme_font_size("font_size"), 22, "Full strike still owns impact intensity")
	assert_eq(texts, ["-7"])
	assert_eq(losses, [7.0])
	assert_eq(unit.hp, 0.0)
	assert_false(unit.alive)
	unit.take_damage(100.0)
	var count := 0
	for n in get_tree().get_nodes_in_group("combat_float_readouts"):
		if n.get_parent().get_parent() == unit.get_parent():
			count += 1
	assert_eq(count, 1, "Dead unit cannot emit another damage readout")


func test_fractional_lethal_damage_after_mitigation_is_not_overstated() -> void:
	var unit := _knight()
	unit.hp = 0.25
	unit.health_bar.value = unit.hp
	unit.damage_taken_multiplier = 0.5
	unit.take_damage(2.0, "", Vector2.ZERO, null, true)
	var texts: Array[String] = []
	for n in get_tree().get_nodes_in_group("combat_float_readouts"):
		if n.get_parent().get_parent() == unit.get_parent():
			texts.append(n.text)
	assert_eq(texts, ["-<1"])
	assert_eq(unit.hp, 0.0)
	assert_false(unit.alive)

func test_firepot_splash_uses_inclusive_distance_from_primary_target() -> void:
	var primary := _knight()
	var edge := _knight()
	var outside := _knight()
	edge.position = primary.position + Vector2(0, 72)
	outside.position = primary.position - Vector2(0, 73)
	var thrower := UNIT_SCENE.instantiate() as BattleUnit
	thrower.configure(preload("res://resources/units/road_firepot.tres"), 1, primary.position + Vector2(180, 0))
	primary.get_parent().add_child(thrower)
	thrower.set_process(false)
	thrower.target = primary
	thrower._attack_target()
	assert_almost_eq(primary.max_hp - primary.hp, 12.0, 0.001, "primary hit")
	assert_almost_eq(edge.max_hp - edge.hp, 6.6, 0.001, "55 percent at 72 px")
	assert_eq(outside.hp, outside.max_hp, "no damage at 73 px")

func test_field_medic_heals_only_nearby_allies_on_each_attempt() -> void:
	var hero := _knight()
	var medic := UNIT_SCENE.instantiate() as BattleUnit
	var shooter := UNIT_SCENE.instantiate() as BattleUnit
	medic.configure(preload("res://resources/units/road_field_medic.tres"), 1, Vector2(400, 350))
	shooter.configure(preload("res://resources/units/road_deserter_crossbow.tres"), 1, Vector2(606, 350))
	for actor: BattleUnit in [medic, shooter]:
		hero.get_parent().add_child(actor)
		actor.set_process(false)
	for actor: BattleUnit in [hero, medic, shooter]:
		actor.hp -= 20.0
	medic.support_cooldown = 0.0
	medic._process_support(0.0)
	assert_eq(shooter.hp, shooter.max_hp - 20.0, "outside at 206 px")
	assert_eq(medic.support_cooldown, 3.0, "a missed attempt also consumes the interval")
	shooter.position.x -= 1.0
	medic._process_support(2.0)
	assert_eq(shooter.hp, shooter.max_hp - 20.0, "wait for the next attempt")
	medic._process_support(1.0)
	assert_eq(shooter.hp, shooter.max_hp - 2.0, "18 HP at 205 px")
	assert_eq(medic.hp, medic.max_hp - 20.0, "no self-healing")
	assert_eq(hero.hp, hero.max_hp - 20.0, "no healing enemies")
