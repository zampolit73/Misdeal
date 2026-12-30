extends GutTest

# Authored Bone Warden Resource drives enrage thresholds and multipliers.
const UNIT := preload("res://scenes/battle/unit.tscn")
const WARDEN := preload("res://resources/units/bone_warden.tres")
const GART := preload("res://resources/units/gart.tres")
const KNIGHT := preload("res://resources/units/knight.tres")

var arena: Node2D

func before_each() -> void:
	arena = Node2D.new()
	add_child_autofree(arena)

func _spawn_warden() -> BattleUnit:
	var boss := UNIT.instantiate() as BattleUnit
	boss.configure(WARDEN, 1, Vector2(450, 320))
	arena.add_child(boss)
	boss.set_process(false)
	return boss

func test_bone_warden_stays_calm_above_half_hp() -> void:
	var boss := _spawn_warden()
	assert_true(boss.is_boss)
	assert_eq(boss.max_hp, 700.0)
	boss.take_damage(349.0)
	assert_false(boss.enraged)
	assert_eq(boss.hp, 351.0)
	assert_eq(boss.damage, 24.0)

func test_bone_warden_enrages_exactly_at_half_health() -> void:
	var boss := _spawn_warden()
	boss.take_damage(350.0)
	assert_true(boss.enraged)
	assert_almost_eq(boss.damage, 24.0 * 1.25, 0.001)
	assert_almost_eq(boss.attack_interval, 1.0 * 0.68, 0.001)
	assert_almost_eq(boss.move_speed, 60.0 * 1.3, 0.001)

func test_enrage_multipliers_apply_only_once_across_extra_hits() -> void:
	var boss := _spawn_warden()
	boss.take_damage(350.0)
	var damage_after_first := boss.damage
	var cadence_after_first := boss.attack_interval
	boss.take_damage(50.0)
	assert_true(boss.enraged)
	assert_eq(boss.damage, damage_after_first)
	assert_eq(boss.attack_interval, cadence_after_first)

func test_lethal_blow_does_not_activate_boss_enrage() -> void:
	var boss := _spawn_warden()
	boss.take_damage(1000.0)
	assert_false(boss.alive)
	assert_false(boss.enraged)
	assert_eq(boss.hp, 0.0)

func test_non_boss_with_configured_threshold_never_enrages() -> void:
	var hero := UNIT.instantiate() as BattleUnit
	hero.configure(KNIGHT, 0, Vector2(150, 320))
	arena.add_child(hero)
	hero.set_process(false)
	hero.enrage_threshold = 0.5
	hero.enrage_damage_multiplier = 3.0
	var base_damage := hero.damage
	hero.take_damage(hero.max_hp * 0.7)
	assert_false(hero.enraged)
	assert_eq(hero.damage, base_damage)

func _spawn_gart() -> BattleUnit:
	var gart := UNIT.instantiate() as BattleUnit
	gart.configure(GART, 1, Vector2(450, 320))
	arena.add_child(gart)
	gart.set_process(false)
	return gart

func test_gart_enrages_at_half_hp_without_giant_boss_presentation() -> void:
	var gart := _spawn_gart()
	assert_false(gart.is_boss)
	assert_true(gart.has_enrage_phase)
	assert_true(gart.uses_polished_enemy_art)
	assert_almost_eq(gart.art_sprite.scale.x, BattleUnit.ENEMY_DISPLAY_SCALE, 0.001)
	assert_eq(gart.health_bar.size.x, 88.0)
	var notch := gart.health_bar.get_node_or_null("PhaseThreshold") as Line2D
	assert_not_null(notch)
	assert_almost_eq(notch.points[0].x, gart.health_bar.size.x * gart.enrage_threshold, 0.001)
	assert_true(notch.visible)
	assert_eq(gart.max_hp, 390.0)
	assert_eq(gart.damage, 24.0)
	gart.take_damage(gart.max_hp * 0.5 - 1.0)
	assert_false(gart.enraged)
	gart.take_damage(1.0)
	assert_true(gart.enraged)
	assert_false(notch.visible)
	assert_almost_eq(gart.damage, 24.0 * 1.25, 0.001)
	assert_almost_eq(gart.attack_interval, 0.82, 0.001)
	assert_almost_eq(gart.move_speed, 78.0 * 1.15, 0.001)
	gart.take_damage(20.0)
	assert_almost_eq(gart.damage, 24.0 * 1.25, 0.001)
	assert_almost_eq(gart.attack_interval, 0.82, 0.001)

func test_gart_lethal_hit_does_not_start_phase() -> void:
	var gart := _spawn_gart()
	gart.take_damage(gart.max_hp)
	assert_false(gart.alive)
	assert_false(gart.enraged)

func _spawn_knight_at(position: Vector2, team: int = 0) -> BattleUnit:
	var knight := UNIT.instantiate() as BattleUnit
	knight.configure(KNIGHT, team, position)
	arena.add_child(knight)
	knight.set_process(false)
	return knight

func test_gart_axe_cleave_only_damages_heroes_near_primary_target() -> void:
	var gart := _spawn_gart()
	var target := _spawn_knight_at(Vector2(400, 320))
	var near := _spawn_knight_at(Vector2(400, 380))
	var far := _spawn_knight_at(Vector2(310, 320))
	var ally := _spawn_knight_at(Vector2(410, 330), 1)
	gart.target = target
	gart._attack_target()
	assert_almost_eq(target.hp, target.max_hp - 24.0, 0.001)
	assert_almost_eq(near.hp, near.max_hp - 24.0 * 0.45, 0.001)
	assert_eq(far.hp, far.max_hp)
	assert_eq(ally.hp, ally.max_hp)


func test_warden_duo_places_knight_in_front_independent_of_party_order() -> void:
	var battle = preload("res://scenes/battle/battle.tscn").instantiate()
	battle.encounter = load("res://resources/encounters/bone_warden.tres")
	var previous: Array[String] = RunState.party_roles.duplicate()
	for roles in [["knight", "ranger"], ["ranger", "knight"], ["mage", "knight"], ["knight", "mage"]]:
		RunState.party_roles.assign(roles)
		var positions: Array[Vector2] = battle._get_party_spawn_positions()
		var front: Vector2 = battle._project_spawn_on_floor(positions[roles.find("knight")])
		var back: Vector2 = battle._project_spawn_on_floor(positions[1 - roles.find("knight")])
		assert_gt(front.x, back.x)
		assert_gt(front.distance_to(back), WARDEN.splash_radius)
		assert_true(battle._get_placement_regions()[0].has_point(front))
		assert_true(battle._get_placement_regions()[0].has_point(back))
	RunState.party_roles.assign(["mage", "ranger"])
	assert_eq(battle._get_party_spawn_positions(), [Vector2(205, 190), Vector2(445, 350)])
	RunState.party_roles.assign(["knight"])
	assert_eq(battle._get_party_spawn_positions(), [Vector2(300, 245)])
	RunState.party_roles.assign(["knight", "ranger", "mage"])
	assert_eq(battle._get_party_spawn_positions(), [Vector2(190, 175), Vector2(340, 265), Vector2(500, 350)])
	RunState.party_roles.assign(["knight", "ranger"])
	battle.encounter = load("res://resources/encounters/iron_wall.tres")
	assert_eq(battle._get_party_spawn_positions(), [Vector2(200, 205), Vector2(435, 340)])
	RunState.party_roles.assign(previous)
	battle.free()

func test_warden_covers_rescue_scars_and_preserves_both_ranged_lanes() -> void:
	var battle = preload("res://scenes/battle/battle.tscn").instantiate()
	battle.encounter = load("res://resources/encounters/bone_warden.tres")
	var previous := RunState.party_roles.duplicate()
	var scars := RunState.rescue_scar_roles.duplicate()
	for roles in [
		["knight", "ranger", "mage"], ["knight", "mage", "ranger"],
		["ranger", "knight", "mage"], ["mage", "knight", "ranger"],
		["ranger", "mage", "knight"], ["mage", "ranger", "knight"],
	]:
		RunState.party_roles.assign(roles)
		for count in [1, 2]:
			RunState.rescue_scar_roles.assign(roles.slice(1, 1 + count))
			var slots: Array[Vector2] = battle._get_party_spawn_positions()
			var front: Vector2 = battle._project_spawn_on_floor(slots[roles.find("knight")])
			assert_true(battle._get_placement_regions()[0].has_point(front))
			var last_x := 0.0
			for i in roles.size():
				if roles[i] == "knight":
					continue
				var rear: Vector2 = battle._project_spawn_on_floor(slots[i])
				assert_true(battle._get_placement_regions()[0].has_point(rear))
				assert_gt(front.x, rear.x)
				assert_gt(rear.x, last_x)
				assert_gt(front.distance_to(rear), WARDEN.splash_radius)
				last_x = rear.x
			assert_eq(RunState.party_roles, roles)
	RunState.party_roles.assign(previous)
	RunState.rescue_scar_roles.assign(scars)
	battle.free()

func test_scarred_confessor_is_a_local_variant_of_the_bellkeeper() -> void:
	var battle = preload("res://scenes/battle/battle.tscn").instantiate()
	var scars := RunState.rescue_scar_roles.duplicate()
	var roles := RunState.party_roles.duplicate()
	RunState.party_roles.assign(["mage", "knight", "ranger"])
	RunState.rescue_scar_roles.assign(["knight", "ranger"])
	var plan: Array[Dictionary] = battle._get_boss_phase_two_reinforcements()
	var base := preload("res://resources/units/grave_bellkeeper.tres")
	var summoned: UnitData = battle._boss_reinforcement_data(plan[0])
	assert_eq(summoned.max_hp, 120.0)
	assert_eq(summoned.support_heal_amount, base.support_heal_amount)
	assert_eq(summoned.support_heal_interval, base.support_heal_interval)
	assert_eq(summoned.get_meta("archive_enemy_id"), "grave_bellkeeper")
	assert_eq(base.max_hp, 140.0)
	RunState.party_roles.assign(roles)
	RunState.rescue_scar_roles.assign(scars)
	battle.free()
