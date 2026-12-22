extends GutTest

const ARCHIVE := preload("res://scripts/core/wizard_archive.gd")
const SAVE := preload("res://scripts/core/run_save_service.gd")
const STOPS := preload("res://scripts/core/run_camp_stops.gd")

var profile: RefCounted

func _observe(target: RefCounted, key: String) -> void:
	var saved := SAVE.new().snapshot(RunState)
	target.observe_checkpoint(saved.state, key, saved.saved_at)

func before_each() -> void:
	profile = ARCHIVE.new()
	ARCHIVE.shared = profile
	DirAccess.make_dir_recursive_absolute("res://.tmp")
	profile.open_profile("res://.tmp/archive_" + Crypto.new().generate_random_bytes(8).hex_encode() + ".json")
	RunState.reset_run()
	RunState.choose_protagonist("knight")

func after_each() -> void:
	ARCHIVE.shared = null

func test_defeat_keeps_history_and_unlocks_nothing() -> void:
	RunState.run_failed = true
	RunState.cards_resolved = 6
	_observe(profile, "defeat")
	_observe(profile, "defeat")
	assert_eq(profile.history.size(), 1)
	assert_eq(profile.history.defeat.card, 7)
	assert_false(profile.style_unlocked("knight"))
	assert_eq(profile.highest_oath(), 0)
	assert_false(RunState.choose_protagonist("knight", "blood_oath"))
	assert_false(RunState.choose_protagonist("knight", "", 1))

func test_victory_unlocks_only_played_style_and_advances_one_rank() -> void:
	RunState.boss_defeated = true
	_observe(profile, "no-real-result")
	assert_eq(profile.history.size(), 0, "A state without a successful battle result unlocks nothing")
	RunState.last_battle_won = true
	RunState.add_artifact("harvest_ring")
	_observe(profile, "victory")
	assert_true(profile.style_unlocked("knight"))
	assert_false(profile.style_unlocked("ranger"))
	assert_eq(profile.highest_oath(), 1)
	RunState.reset_run()
	assert_false(RunState.choose_protagonist("knight", "blood_oath", 2))
	assert_true(RunState.choose_protagonist("knight", "blood_oath", 1))
	RunState.boss_defeated = true
	RunState.last_battle_won = true
	_observe(profile, "first-oath")
	var restored := ARCHIVE.new()
	restored.open_profile(profile.path)
	assert_eq(restored.highest_oath(), 2)
	assert_eq(restored.history.size(), 2)
	assert_has(restored.relics, "harvest_ring")
	assert_eq(restored.history["first-oath"].style, "blood_oath")

func test_archival_collections_and_backup_recovery_are_independent_of_run_slot() -> void:
	profile.record_enemies(["bone_warden"])
	profile.record_enemies(["bone_archer", "jack"])
	assert_eq(profile.enemies.size(), 2)
	var path: String = profile.path
	var bad := FileAccess.open(path, FileAccess.WRITE)
	bad.store_string("broken")
	bad.close()
	profile.open_profile(path)
	assert_has(profile.enemies, "bone_warden")
	assert_does_not_have(profile.enemies, "bone_archer", "Backup precedes the newest write")
	assert_true(profile.error_message.contains("резервной"))
	profile.record_enemies(["skeleton"])
	var restored := ARCHIVE.new()
	restored.open_profile(path)
	assert_has(restored.enemies, "skeleton")
	assert_true(restored.error_message.is_empty())
	var inactive := ARCHIVE.new()
	inactive.record_enemies(["bone_warden"])
	_observe(inactive, "dev")
	assert_true(inactive.enemies.is_empty())
	assert_true(inactive.history.is_empty())
	assert_true(SAVE.new().prepare_new_game(false))
	assert_has(profile.enemies, "bone_warden")

func test_oaths_change_real_shop_rest_danger_and_debt_values() -> void:
	RunState.oath_rank = 1
	assert_eq(STOPS.price(RunState, "heal"), 32)
	assert_eq(RunState.get_gravedigger_shop_price(), 44)
	assert_almost_eq(STOPS.rest_fraction(RunState), 0.40, 0.01)
	RunState.oath_rank = 2
	RunState.cards_resolved = 4
	RunState.camp_stop = STOPS.open(RunState, 4)
	RunState.record_battle_health("knight", 30.0)
	assert_true(STOPS.apply(RunState, "rest"))
	assert_almost_eq(RunState.get_hero_current_hp("knight"), 30.0 + RunState.get_hero_max_hp("knight") * 0.30, 0.01)
	RunState.select_encounter("res://resources/encounters/iron_wall.tres")
	var base := RunState.get_enemy_damage_multiplier()
	RunState.oath_rank = 3
	assert_almost_eq(RunState.get_enemy_damage_multiplier(), base * 1.10, 0.01)
	RunState.select_encounter("res://resources/encounters/bone_patrol.tres")
	assert_almost_eq(RunState.get_enemy_damage_multiplier(), base, 0.01)
	RunState.oath_rank = 4
	assert_eq(RunState.get_wizard_tithe_gold_price(), 38)
	assert_true(RunState.begin_last_deal())
	assert_true(RunState.accept_last_deal())
	assert_almost_eq(RunState.last_deal_hp_penalty, 22.0, 0.01)
	RunState.oath_rank = 5
	assert_eq(STOPS.price(RunState, "heal"), 32)
	assert_almost_eq(STOPS.rest_fraction(RunState), 0.30, 0.01)
	assert_almost_eq(RunState.get_last_deal_hp_cost(), 22.0, 0.01)

func test_active_charter_persists_and_schema_two_has_classic_defaults() -> void:
	RunState.starting_style = "blood_oath"
	RunState.oath_rank = 2
	RunState.record_battle_health("knight", 37.25)
	var save := SAVE.new()
	var current := save.snapshot(RunState)
	RunState.reset_run()
	assert_true(save.apply_slot(RunState, current))
	assert_eq(RunState.oath_rank, 2)
	assert_eq(RunState.starting_style, "blood_oath")
	var old := current.duplicate(true)
	old.version = 2
	old.state.erase("starting_style")
	old.state.erase("oath_rank")
	assert_true(save.apply_slot(RunState, old))
	assert_eq(RunState.oath_rank, 0)
	assert_eq(RunState.starting_style, "")
	assert_almost_eq(RunState.get_hero_current_hp("knight"), 37.25, 0.01)

func test_starting_styles_apply_the_authored_class_tradeoffs() -> void:
	for role in RunState.HERO_ROLES:
		RunState.reset_run()
		RunState.choose_protagonist(role)
		RunState.boss_defeated = true
		RunState.last_battle_won = true
		_observe(profile, role)
		var base := RunState.get_effective_hero_stats(role)
		RunState.reset_run()
		assert_true(RunState.choose_protagonist(role, RunState.CHARTER.STYLES[role][0]))
		var alt := RunState.get_effective_hero_stats(role)
		match role:
			"knight": assert_almost_eq(alt.move_speed, base.move_speed * 0.92, 0.01)
			"ranger": assert_almost_eq(alt.attack_range, base.attack_range - 10.0, 0.01)
			"mage":
				assert_almost_eq(alt.splash_radius, base.splash_radius + 18.0, 0.01)
				assert_almost_eq(alt.damage, base.damage * 0.92, 0.01)


func test_act2_enemy_discoveries_persist_without_changing_legacy_achievements() -> void:
	var old_awards: Dictionary = profile.achievements.duplicate(true)
	var ids: Array = ARCHIVE.ACT2_ENEMY_IDS.duplicate()
	ids.append_array(["jack", "invalid_enemy", "gart"])
	profile.record_enemies(ids)
	assert_eq(profile.enemies.size(), 11)
	for id in ARCHIVE.ACT2_ENEMY_IDS:
		assert_has(profile.enemies, id)
	assert_eq(profile.achievements, old_awards)
	var restored := ARCHIVE.new()
	restored.open_profile(profile.path)
	assert_eq(restored.enemies, profile.enemies)
	assert_eq(ARCHIVE.ENEMY_IDS.size(), 26)


func test_archive_identity_preserves_authored_paths_and_explicit_act2_copies() -> void:
	var source := load("res://resources/units/royal_deserter_shield.tres") as UnitData
	assert_eq(ARCHIVE.enemy_resource_id(source), "royal_deserter_shield")
	var copy := source.duplicate() as UnitData
	assert_eq(copy.resource_path, "")
	assert_eq(ARCHIVE.enemy_resource_id(copy), "", "No role guessing")
	copy.set_meta("archive_enemy_id", "royal_deserter_shield")
	assert_eq(ARCHIVE.enemy_resource_id(copy), "royal_deserter_shield")
	copy.set_meta("archive_enemy_id", "bone_warden")
	assert_eq(ARCHIVE.enemy_resource_id(copy), "", "Only registered Act II runtime copies")
	var old := load("res://resources/units/armory_watchman.tres") as UnitData
	assert_eq(ARCHIVE.enemy_resource_id(old), "armory_watchman", "Keep distinct Act I IDs")

func test_echo_only_after_terminal_save_and_never_from_same_uid() -> void:
	assert_true(RunState.remembered_opening().is_empty())
	RunState.active_card_id = "bone_patrol"
	RunState.wizard_wagers_declined = 2
	RunState.set_event_outcome("jack","recruited")
	_observe(profile,"echo")
	assert_true(profile.recent_deals("").is_empty())
	RunState.run_failed = true
	_observe(profile,"echo")
	_observe(profile,"echo")
	profile.open_profile(profile.path)
	assert_true(profile.recent_deals("echo").is_empty())
	RunState.reset_run()
	assert_eq(RunState.previous_deals().size(),1)
	assert_true(RunState.previous_deals()[0].echo.jack)
	assert_true(RunState.remembered_opening().contains(RunState.get_card("bone_patrol").title))
	assert_true(RunState.remembered_wager().contains("дважды"))
	RunState.wizard_wagers_accepted = 1
	assert_true(RunState.remembered_wager().is_empty())
	profile.history.echo.erase("echo")
	assert_true(RunState.remembered_opening().contains("№1"))
	assert_true(RunState.previous_deals()[0].echo.is_empty())

func test_jack_candle_price_requires_living_bond_and_applies_oath_once() -> void:
	RunState.set_event_outcome("jack","recruited")
	assert_eq(RunState.candle_price(),25)
	RunState.recruit_companion("ranger","QA")
	assert_eq(RunState.candle_price(),20)
	RunState.oath_rank = 1
	assert_eq(RunState.candle_price(),25)
	RunState.set_event_outcome("jack","token")
	assert_eq(RunState.candle_price(),32)

func test_road_favors_are_proven_repeatable_previews_and_single_payments() -> void:
	var road := preload("res://scripts/core/act2_southern_road_run.gd").new()
	road.setup(713)
	road.road_favors_enabled = true
	for row in [["act2_salt_for_flour","food","mill_repaired",3],["act2_carters_in_ditch","hire","carter_helped",4],["act2_last_lodging","rest","shelter_open",3]]:
		road.active = road.remaining.filter(func(c): return c.id==row[0]).front()
		var original := road.active.duplicate(true)
		var base: Dictionary = road.options(RunState).filter(func(o):return o.id==row[1]).front()
		road.facts[row[2]] = true
		var offer: Dictionary = road.options(RunState).filter(func(o):return o.id==row[1]).front()
		assert_eq(offer.gold, int(base.gold)+int(row[3]))
		assert_eq(road.active,original)
		RunState.gold = -int(offer.gold)
		assert_false(road.resolve_event(RunState,row[1]).is_empty())
		assert_eq(RunState.gold,0)
		assert_true(road.active.is_empty())
		assert_true(road.resolve_event(RunState,row[1]).is_empty())
		assert_eq(RunState.gold,0)

func test_road_alarm_requires_a_played_tower_and_cannot_stack_on_restore() -> void:
	var road := preload("res://scripts/core/act2_southern_road_run.gd").new()
	road.setup(713)
	road.road_favors_enabled = true
	road.active = road.remaining.filter(func(c):return c.id=="act2_false_pass").front()
	assert_false(road.combat_card().has("alerted"))
	road.history.append({"id":"act2_watchtower_whistle"})
	assert_true(road.combat_card().alerted)
	assert_false(road.active.has("alerted"))
	road.facts.quiet_road = true
	assert_false(road.combat_card().has("alerted"))
	road.active = road.remaining.filter(func(c):return c.id=="act2_signal_horn").front()
	assert_eq(int(road.combat_card().fight.time),10)
	assert_eq(int(road.combat_card().fight.time),10)
	assert_eq(int(road.active.fight.time),8)
	road.active = road.BOSS
	road.facts.horn_stopped = true
	assert_true(road.combat_card().late_escort)
	road.facts.deserters_left = true
	assert_false(road.combat_card().has("late_escort"))
	assert_false(road.BOSS.has("late_escort"))
