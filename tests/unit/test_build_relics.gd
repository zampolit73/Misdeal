extends GutTest

const BUILD := preload("res://scripts/ui/run_build_feedback.gd")
const STOPS := preload("res://scripts/core/run_camp_stops.gd")
const SAVE := preload("res://scripts/core/run_save_service.gd")
const UNIT := preload("res://scenes/battle/unit.tscn")

var _arena: Node2D

func before_each() -> void:
	# BattleUnit spawns sibling effects. Give each case its own combat parent.
	_arena = Node2D.new()
	add_child_autofree(_arena)
	RunState.reset_run()
	RunState.choose_protagonist("knight")


func _unit(role: String, team: int, point: Vector2) -> BattleUnit:
	var actor := UNIT.instantiate() as BattleUnit
	actor.configure(load("res://resources/units/%s.tres" % role), team, point)
	if team == 0:
		actor.relic_effects = RunState.get_relic_effects(role)
		actor.can_receive_relic_cover = RunState.has_artifact("shieldbond")
	_arena.add_child(actor)
	actor.start_combat()
	return actor


func test_catalog_loads_unique_relics_and_retains_effects_in_save() -> void:
	assert_eq(RunState.ARTIFACT_PATHS.size(), 25)
	for id in RunState.ARTIFACT_PATHS:
		var artifact := RunState.get_artifact(id)
		assert_not_null(artifact)
		assert_eq(artifact.artifact_id, id)
	assert_true(RunState.add_artifact("sanguine_whetstone"))
	assert_false(RunState.add_artifact("sanguine_whetstone"))
	var save := SAVE.new()
	var saved := save.snapshot(RunState)
	assert_true(RunState.remove_artifact("sanguine_whetstone"))
	assert_false(RunState.get_relic_effects("knight").has("wounded_damage"))
	assert_true(save.apply_slot(RunState, saved))
	assert_true(RunState.get_relic_effects("knight").has("wounded_damage"))


func test_wounded_strike_and_first_personal_kill_use_real_damage_pipeline() -> void:
	RunState.add_artifact("sanguine_whetstone")
	RunState.add_artifact("harvest_ring")
	var knight := _unit("knight", 0, Vector2(300, 325))
	var target := _unit("bone_archer", 1, Vector2(330, 325))
	knight.hp = 30.0
	knight.target = target
	var before := target.hp
	knight._attack_target()
	assert_almost_eq(before - target.hp, knight.damage * 1.16, 0.01)
	target.take_damage(target.hp, "knight", knight.position, knight)
	assert_almost_eq(knight.hp, 42.0, 0.01)
	var second := _unit("bone_archer", 1, Vector2(335, 325))
	second.take_damage(second.hp, "knight", knight.position, knight)
	assert_almost_eq(knight.hp, 42.0, 0.01)


func test_guard_can_combine_with_knight_cover_and_is_once_per_wave() -> void:
	RunState.recruit_companion("ranger", "QA")
	RunState.add_artifact("mourning_knot")
	RunState.add_artifact("shieldbond")
	var knight := _unit("knight", 0, Vector2(300, 325))
	knight.set_tactical_order("formation")
	var ranger := _unit("ranger", 0, Vector2(330, 325))
	ranger.hp = 25.0
	ranger.take_damage(10.0)
	assert_almost_eq(ranger.hp, 25.0 - 10.0 * 0.65 * 0.88, 0.01)
	var remaining := ranger.hp
	ranger.take_damage(10.0)
	assert_almost_eq(ranger.hp, remaining - 10.0 * 0.88, 0.01)
	knight.set_tactical_order("assault")
	ranger.start_combat()
	remaining = ranger.hp
	ranger.take_damage(10.0)
	assert_almost_eq(ranger.hp, remaining - 10.0 * 0.65, 0.01)


func test_grimoire_reaches_a_secondary_target_only_on_first_spell() -> void:
	RunState.recruit_companion("mage", "QA")
	RunState.add_artifact("ash_grimoire")
	var mage := _unit("mage", 0, Vector2(300, 325))
	var primary := _unit("bone_archer", 1, Vector2(355, 325))
	var distant := _unit("bone_archer", 1, Vector2(365 + mage.splash_radius, 325))
	mage.target = primary
	var before := distant.hp
	mage._attack_target()
	assert_lt(distant.hp, before)
	before = distant.hp
	mage._attack_target()
	assert_almost_eq(distant.hp, before, 0.01)


func test_scar_seal_offered_only_when_its_bonus_applies() -> void:
	var stock := STOPS.open(RunState, 8)
	assert_does_not_have(stock.stock, "relic/scar_seal")
	RunState.rescue_scar_roles.assign(["mage", "ranger"])
	assert_has(STOPS.open(RunState, 8).stock, "relic/scar_seal")
	assert_eq(STOPS.price(RunState, "relic/scar_seal"), 75)
	var before := BUILD.capture(RunState)
	RunState.add_artifact("scar_seal")
	var after := BUILD.capture(RunState)
	assert_almost_eq(after.knight.damage, before.knight.damage * 1.16, 0.01)
	assert_string_contains(BUILD.changes(before, after), "урон")


func test_ranger_fletching_only_amplifies_hunt_against_support_or_archers() -> void:
	RunState.recruit_companion("ranger", "QA")
	RunState.add_artifact("hollow_fletching")
	var ranger := _unit("ranger", 0, Vector2(300, 325))
	var healer := _unit("grave_bellkeeper", 1, Vector2(420, 325))
	var guard := _unit("crypt_guard", 1, Vector2(450, 325))
	ranger.set_tactical_order("hunt")
	assert_almost_eq(ranger._get_relic_strike_damage(healer), ranger.damage * 1.17, 0.01)
	assert_almost_eq(ranger._get_relic_strike_damage(guard), ranger.damage, 0.01)
	ranger.set_tactical_order("assault")
	assert_almost_eq(ranger._get_relic_strike_damage(healer), ranger.damage, 0.01)


func test_expansion_pool_context_roles_and_round_trip() -> void:
	var pool := RunState.get_available_artifact_ids()
	assert_has(pool, "vanguard_spurs")
	assert_has(pool, "hermit_medallion")
	assert_does_not_have(pool, "watchful_eye")
	assert_does_not_have(pool, "oath_banner")
	RunState.recruit_companion("ranger", "QA")
	RunState.recruit_companion("mage", "QA")
	pool = RunState.get_available_artifact_ids()
	assert_has(pool, "watchful_eye")
	assert_has(pool, "ash_chalice")
	assert_has(pool, "oath_banner")
	assert_does_not_have(pool, "hermit_medallion")
	RunState.cards_resolved = 9
	assert_does_not_have(RunState.get_available_artifact_ids(), "usurer_key")
	RunState.cards_resolved = 12
	assert_does_not_have(RunState.get_available_artifact_ids(), "pilgrim_flask")
	RunState.cards_resolved = 0
	for id: String in RunState.ARTIFACT_PATHS:
		assert_true(RunState.add_artifact(id))
		assert_false(RunState.add_artifact(id))
	assert_false(RunState.get_relic_effects("mage").has("execution_damage"))
	assert_true(RunState.get_relic_effects("mage").has("kill_splash_radius"))
	var save := SAVE.new()
	var saved := save.snapshot(RunState)
	RunState.reset_run()
	assert_true(save.apply_slot(RunState, saved))
	assert_eq(RunState.artifact_ids.size(), 25)
	assert_eq(RunState.get_relic_effects("ranger").get("long_range_damage").artifact_id, "watchful_eye")


func test_usurer_key_expiry_at_eighth_resolution_preserves_merchant_stock() -> void:
	RunState.cards_resolved = 7
	assert_has(RunState.get_available_artifact_ids(), "usurer_key")
	RunState.cards_resolved = 8
	# Completion builds VIII stock before assigning camp_stop; the normal
	# reward/event pool must already exclude the key for card IX.
	assert_has(RunState.get_available_artifact_ids(true), "usurer_key")
	assert_does_not_have(RunState.get_available_artifact_ids(), "usurer_key")
	var offered := false
	for gold in range(RunState.ARTIFACT_PATHS.size()):
		RunState.gold = gold
		var stop := STOPS.open(RunState, STOPS.SHOP_SLOT)
		if stop.stock.has("relic/usurer_key"):
			offered = true
			RunState.camp_stop = stop
			break
	assert_true(offered, "Key remains eligible in authored merchant stock")
	RunState.gold = 200
	assert_true(STOPS.apply(RunState, "relic/usurer_key"))
	assert_eq(STOPS.price(RunState, "relic/iron_rosary"), 40)
	assert_true(STOPS.apply(RunState, "leave"))
	assert_true(RunState.has_artifact("usurer_key"), "Owned relic is never deleted")
	RunState.remove_artifact("usurer_key")
	assert_does_not_have(RunState.get_available_artifact_ids(), "usurer_key")
	RunState.cards_resolved = 9
	assert_does_not_have(RunState.get_available_artifact_ids(true), "usurer_key")


func test_knight_spurs_and_execution_threshold() -> void:
	var knight := _unit("knight", 0, Vector2(300, 325))
	var guard := _unit("crypt_guard", 1, Vector2(330, 325))
	knight.set_tactical_order("assault")
	var assault_speed := knight._get_current_move_speed()
	RunState.add_artifact("vanguard_spurs")
	RunState.add_artifact("executioner_blade")
	knight.relic_effects = RunState.get_relic_effects("knight")
	assert_almost_eq(knight._get_current_move_speed(), assault_speed * 1.18, 0.01)
	knight.set_tactical_order("formation")
	assert_almost_eq(knight._get_current_move_speed(), knight.move_speed, 0.01)
	assert_almost_eq(knight._get_relic_strike_damage(guard), knight.damage, 0.01)
	guard.hp = guard.max_hp * 0.35
	assert_almost_eq(knight._get_relic_strike_damage(guard), knight.damage * 1.18, 0.01)


func test_ranger_distance_and_elite_multipliers_compose() -> void:
	RunState.recruit_companion("ranger", "QA")
	RunState.add_artifact("watchful_eye")
	RunState.add_artifact("hunter_charm")
	var ranger := _unit("ranger", 0, Vector2(300, 325))
	var archer := _unit("bone_archer", 1, Vector2(459, 325))
	assert_almost_eq(ranger._get_relic_strike_damage(archer), ranger.damage, 0.01)
	archer.position.x = 460
	assert_almost_eq(ranger._get_relic_strike_damage(archer), ranger.damage * 1.12, 0.01)
	var guard := _unit("crypt_sentinel", 1, Vector2(460, 325))
	assert_almost_eq(ranger._get_relic_strike_damage(guard), ranger.damage * 1.12 * 1.15, 0.01)
	var boss := _unit("gart", 1, Vector2(420, 325))
	assert_almost_eq(ranger._get_relic_strike_damage(boss), ranger.damage * 1.15, 0.01)


func test_mage_isolation_and_chalice_charge_use_actual_splash() -> void:
	RunState.recruit_companion("mage", "QA")
	RunState.add_artifact("eclipse_shard")
	RunState.add_artifact("ash_chalice")
	var mage := _unit("mage", 0, Vector2(300, 325))
	var primary := _unit("crypt_guard", 1, Vector2(355, 325))
	var distant := _unit("crypt_guard", 1, Vector2(365 + mage.splash_radius, 325))
	assert_almost_eq(mage._get_relic_strike_damage(primary), mage.damage * 1.16, 0.01)
	mage.target = primary
	var before := distant.hp
	mage._attack_target()
	assert_eq(distant.hp, before)
	var sacrifice := _unit("bone_archer", 1, Vector2(700, 325))
	sacrifice.take_damage(sacrifice.hp, "mage", mage.position, mage)
	assert_true(mage._relic_ash_ready)
	before = primary.hp
	mage._attack_target()
	assert_almost_eq(before - primary.hp, mage.damage, 0.01, "Expanded radius prevents isolation bonus")
	assert_lt(distant.hp, distant.max_hp)
	assert_false(mage._relic_ash_ready)
	before = distant.hp
	mage._attack_target()
	assert_eq(distant.hp, before)
	mage._claim_relic_kill()
	mage.start_combat()
	assert_false(mage._relic_ash_ready)


func test_hourglass_and_rosary_reset_each_wave() -> void:
	RunState.add_artifact("cursed_hourglass")
	RunState.add_artifact("iron_rosary")
	var knight := _unit("knight", 0, Vector2(300, 325))
	var enemy := _unit("crypt_guard", 1, Vector2(335, 325))
	knight._relic_elapsed = 5.99
	assert_almost_eq(knight._get_relic_strike_damage(enemy), knight.damage * 1.10, 0.01)
	knight._relic_elapsed = 6.0
	assert_almost_eq(knight._get_relic_strike_damage(enemy), knight.damage, 0.01)
	var before := knight.hp
	knight.take_damage(10.0)
	assert_almost_eq(before - knight.hp, 8.0, 0.01)
	before = knight.hp
	knight.take_damage(10.0)
	assert_almost_eq(before - knight.hp, 10.0, 0.01)
	knight.start_combat()
	assert_eq(knight._relic_elapsed, 0.0)
	knight.hp = knight.max_hp * 0.80
	before = knight.hp
	knight.take_damage(10.0)
	assert_almost_eq(before - knight.hp, 10.0, 0.01)
	knight.hp = knight.max_hp
	before = knight.hp
	knight.take_damage(10.0)
	assert_almost_eq(before - knight.hp, 10.0, 0.01, "Wounded first hit still consumes rosary")
	knight.start_combat()
	knight.hp = knight.max_hp
	before = knight.hp
	knight.take_damage(10.0)
	assert_almost_eq(before - knight.hp, 8.0, 0.01)


func test_hermit_and_banner_reward_different_party_builds() -> void:
	var solo_damage: float = RunState.get_effective_hero_stats("knight").damage
	RunState.add_artifact("hermit_medallion")
	assert_almost_eq(float(RunState.get_effective_hero_stats("knight").damage), solo_damage * 1.12, 0.01)
	RunState.recruit_companion("ranger", "QA")
	var duo_damage: float = RunState.get_effective_hero_stats("knight").damage
	RunState.remove_artifact("hermit_medallion")
	assert_almost_eq(float(RunState.get_effective_hero_stats("knight").damage), duo_damage, 0.01)
	RunState.add_artifact("oath_banner")
	var knight := _unit("knight", 0, Vector2(300, 325))
	var enemy := _unit("crypt_guard", 1, Vector2(330, 325))
	var jack := _unit("jack", 0, Vector2(310, 325))
	assert_almost_eq(knight._get_relic_strike_damage(enemy), knight.damage, 0.01)
	var ranger := _unit("ranger", 0, Vector2(440, 325))
	assert_almost_eq(knight._get_relic_strike_damage(enemy), knight.damage * 1.08, 0.01)
	ranger.position.x = 441
	assert_almost_eq(knight._get_relic_strike_damage(enemy), knight.damage, 0.01)
	ranger.position.x = 440
	ranger.alive = false
	assert_almost_eq(knight._get_relic_strike_damage(enemy), knight.damage, 0.01)
	assert_true(jack.alive)


func test_usurer_key_cannot_discount_its_own_purchase_and_flask_only_buff_rest() -> void:
	RunState.gold = 200
	RunState.camp_stop = {"slot": 8, "stock": ["relic/usurer_key", "relic/iron_rosary", "heal"], "sold": []}
	assert_eq(STOPS.price(RunState, "relic/usurer_key"), 50)
	assert_true(STOPS.apply(RunState, "relic/usurer_key"))
	assert_eq(RunState.gold, 150)
	assert_eq(STOPS.price(RunState, "relic/usurer_key"), 50)
	assert_eq(STOPS.price(RunState, "relic/iron_rosary"), 40)
	assert_eq(STOPS.price(RunState, "heal"), 25)
	assert_eq(STOPS.price(RunState, "upgrade/ranger"), 45)
	assert_true(STOPS.apply(RunState, "relic/iron_rosary"))
	assert_eq(RunState.gold, 110)
	assert_false(STOPS.apply(RunState, "relic/iron_rosary"))
	RunState.oath_rank = 1
	assert_eq(STOPS.price(RunState, "relic/scar_seal"), ceili(RunState.get_merchant_price(75) * 0.8))
	RunState.oath_rank = 0
	RunState.add_artifact("pilgrim_flask")
	assert_almost_eq(STOPS.rest_fraction(RunState), 0.50, 0.01)
	RunState.oath_rank = 2
	assert_almost_eq(STOPS.rest_fraction(RunState), 0.40, 0.01)
	RunState.oath_rank = 0
	RunState.camp_stop = {"slot": 12, "stock": [], "sold": []}
	var maximum := RunState.get_hero_max_hp("knight")
	RunState.record_battle_health("knight", maximum * 0.30)
	assert_true(STOPS.apply(RunState, "rest"))
	assert_almost_eq(RunState.get_hero_current_hp("knight"), maximum * 0.80, 0.01)


func test_key_purchase_quote_uses_remaining_stock_and_never_spends_or_grants() -> void:
	RunState.gold = 200
	RunState.cards_resolved = 8
	RunState.camp_stop = {"slot": 8, "stock": ["relic/usurer_key", "relic/iron_rosary", "relic/scar_seal", "heal"], "sold": []}
	var original := RunState.camp_stop.duplicate(true)
	assert_eq(STOPS.key_purchase_quote(RunState), {"cost": 50, "saving": 25, "net": -25, "count": 2})
	assert_eq(RunState.camp_stop, original)
	assert_eq(RunState.gold, 200)
	assert_false(RunState.has_artifact("usurer_key"))
	RunState.oath_rank = 1
	var ordinary := STOPS.price(RunState, "relic/iron_rosary")
	var premium := STOPS.price(RunState, "relic/scar_seal")
	var saving := ordinary - ceili(ordinary * 0.8) + premium - ceili(premium * 0.8)
	assert_eq(STOPS.key_purchase_quote(RunState).saving, saving)
	RunState.oath_rank = 0
	assert_true(STOPS.apply(RunState, "relic/iron_rosary"))
	assert_eq(STOPS.key_purchase_quote(RunState), {"cost": 50, "saving": 15, "net": -35, "count": 1})
	assert_true(STOPS.apply(RunState, "relic/usurer_key"))
	assert_true(STOPS.key_purchase_quote(RunState).is_empty())
	assert_eq(STOPS.price(RunState, "relic/scar_seal"), 60)
	assert_true(STOPS.apply(RunState, "leave"))
	assert_true(STOPS.key_purchase_quote(RunState).is_empty())


func test_merchant_key_face_updates_and_held_relic_links_are_read_only() -> void:
	RunState.gold = 200
	RunState.cards_resolved = 8
	RunState.camp_stop = {"slot": 8, "stock": ["relic/usurer_key", "relic/iron_rosary", "relic/shieldbond", "heal"], "sold": []}
	RunState.recruit_companion("ranger", "QA")
	RunState.add_artifact("dead_mans_shield")
	var view := preload("res://scripts/table/merchant_view.gd").new()
	add_child_autofree(view)
	view.build("QA", "QA")
	await get_tree().process_frame
	var key: Dictionary = view._offers["relic/usurer_key"]
	assert_string_contains(key.description.text, "до 20")
	assert_string_contains(key.button.tooltip_text, "-30")
	assert_string_contains(view._offers["relic/shieldbond"].button.tooltip_text, "СВЯЗКА")
	assert_eq(RunState.gold, 200)
	assert_false(RunState.has_artifact("shieldbond"))
	assert_true(STOPS.apply(RunState, "relic/iron_rosary"))
	view.refresh()
	assert_string_contains(key.description.text, "до 10")
	assert_string_contains(key.button.tooltip_text, "-40")
