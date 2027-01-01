extends GutTest
const BACKDROP := preload("res://scripts/battle/authored_backdrop.gd")
const PROFILE := preload("res://scripts/battle/living_arena_profile.gd")

func after_each() -> void:
	get_tree().paused = false
	RunState.reset_run()

func test_all_arena_profiles_and_original_pixels_survive_toggle() -> void:
	var hashes: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://docs/qa/living_arenas/source_hashes.json"))
	hashes.merge(JSON.parse_string(FileAccess.get_file_as_string("res://docs/qa/living_arenas_v2/source_hashes.json")))
	hashes.merge(JSON.parse_string(FileAccess.get_file_as_string("res://docs/qa/living_arenas_v3/source_hashes.json")))
	assert_eq(hashes.size(), 16)
	for path: String in hashes:
		var source_path := "res://"+path
		var digest := FileAccess.get_sha256(source_path)
		if path.ends_with(".b64"):
			# Git's Windows checkout converts text containers to CRLF.
			digest = FileAccess.get_file_as_string(source_path).replace("\r\n", "\n").sha256_text()
		assert_eq(digest,hashes[path],"Approved arena source is immutable: "+path)
	var node := BACKDROP.new()
	add_child_autofree(node)
	for id in BACKDROP.ARENA_PATHS:
		node.set_arena_id(id)
		assert_eq(node.material != null, PROFILE.supports(id), id)
		var bytes := node.texture.get_image().get_data()
		var original_texture := node.texture
		node.set_living_enabled(false)
		assert_null(node.material)
		node.set_living_enabled(true)
		assert_eq(node.texture, original_texture)
		assert_true(node.texture.get_image().get_data()==bytes,"Original source pixels retained")
	node.set_arena_id("threadbare_theatre", "threadbare_theatre")
	assert_eq(node.living_profile_id, "threadbare_theatre")
	assert_not_null(node.material)
	var stage := Image.new()
	assert_eq(stage.load_webp_from_buffer(FileAccess.get_file_as_bytes(BACKDROP.THEATRE_PLATE_PATH)), OK)
	var boards := node.texture
	assert_true(boards.get_image().get_data() == stage.get_data())
	assert_same(node.living_material.get_shader_parameter("source_plate"), boards)
	node.set_living_enabled(false)
	assert_same(node.texture, boards)
	node.set_living_enabled(true)
	assert_not_null(node.material)
	assert_same(node.living_material.get_shader_parameter("source_plate"), boards)
	node.set_arena_id("threadbare_theatre")
	assert_ne(node.texture, boards)
	node.set_arena_id("firing_square", "firing_square")
	assert_eq(node.living_profile_id, "firing_square")
	assert_not_null(node.material)
	var square := Image.new()
	assert_eq(square.load_webp_from_buffer(FileAccess.get_file_as_bytes(BACKDROP.FIRING_SQUARE_PLATE_PATH)), OK)
	var plaza := node.texture
	assert_true(plaza.get_image().get_data() == square.get_data())
	assert_same(node.living_material.get_shader_parameter("source_plate"), plaza)
	node.set_living_enabled(false)
	assert_same(node.texture, plaza)
	node.set_living_enabled(true)
	node.start_living_wave_two()
	assert_not_null(node.material)
	assert_same(node.living_material.get_shader_parameter("source_plate"), plaza)
	node.set_arena_id("firing_square")
	assert_ne(node.texture, plaza)
	node.set_arena_id("last_bell", "last_bell")
	assert_eq(node.living_profile_id, "last_bell")
	assert_not_null(node.material)
	var bell := Image.new()
	assert_eq(bell.load_webp_from_buffer(FileAccess.get_file_as_bytes(BACKDROP.LAST_BELL_PLATE_PATH)), OK)
	var terrace := node.texture
	assert_true(terrace.get_image().get_data() == bell.get_data())
	node.set_living_enabled(false)
	assert_same(node.texture, terrace)
	node.set_living_enabled(true)
	assert_not_null(node.material)
	node.set_arena_id("last_bell")
	assert_ne(node.texture, terrace)
	node.set_arena_id("iron_wall", "iron_wall")
	assert_eq(node.living_profile_id, "iron_wall")
	assert_not_null(node.material)
	var wall := Image.new()
	assert_eq(wall.load_webp_from_buffer(FileAccess.get_file_as_bytes(BACKDROP.IRON_WALL_PLATE_PATH)), OK)
	assert_true(node.texture.get_image().get_data() == wall.get_data())
	var paving := node.texture
	node.set_living_enabled(false)
	assert_same(node.texture, paving)
	node.set_living_enabled(true)
	assert_not_null(node.material)
	node.set_arena_id("iron_wall")
	assert_ne(node.texture, paving)
	node.set_arena_id("ossuary", "ossuary_gate")
	assert_eq(node.living_profile_id, "ossuary_gate")
	assert_not_null(node.material)
	var ossuary: Texture2D = node.texture
	var gate_v2 := Image.new()
	assert_eq(gate_v2.load_webp_from_buffer(FileAccess.get_file_as_bytes(BACKDROP.GATE_PLATE_PATH)), OK)
	assert_eq(gate_v2.get_size(), Vector2i(1280, 720))
	assert_eq(ossuary.get_image().get_data(), gate_v2.get_data())
	assert_same(node.get_node("OssuaryForegroundParapet").texture, ossuary)
	var gate_mask := PROFILE.mask_for("ossuary_gate")
	node.set_arena_id("ossuary", "death_wager")
	assert_eq(node.living_profile_id, "")
	assert_null(node.material)
	assert_ne(PROFILE.mask_for("ossuary"), gate_mask)
	assert_ne(node.texture, ossuary)
	assert_false(node.get_node("OssuaryForegroundParapet").visible)
	var wager := node.texture
	node.set_living_enabled(false)
	node.set_living_enabled(true)
	assert_null(node.material)
	assert_same(node.texture, wager)
	node.set_arena_id("ossuary", "ossuary_gate")
	assert_same(node.texture, ossuary)
	assert_true(node.get_node("OssuaryForegroundParapet").visible)
	assert_eq(node.living_profile_id, "ossuary_gate")
	assert_not_null(node.material)
	assert_eq(PROFILE.masks.size(), PROFILE.ALL_PROFILES.size())

func test_released_court_plate_and_legacy_comparison_remain_distinct() -> void:
	var node := BACKDROP.new()
	add_child_autofree(node)
	node.set_arena_id("court_of_the_mute", "court_of_the_mute")
	var released := node.texture
	assert_not_null(node.material)
	node.set_court_qa_legacy_art(true)
	assert_ne(node.texture, released)
	assert_null(node.material, "The released painting's mask is not applied to the legacy image")
	node.set_court_qa_legacy_art(false)
	assert_same(node.texture, released)
	assert_not_null(node.material)

func test_masks_exclude_pier_floor_and_theatre_floor() -> void:
	for id in PROFILE.ALL_PROFILES:
		var mask := PROFILE.mask_for(id).get_image()
		var source := Image.new()
		source.load_png_from_buffer(FileAccess.get_file_as_bytes("res://assets/pixel/battle/living_masks/"+id+".png"))
		assert_true(mask.get_data()==source.get_data(),"Image import preserves all four data channels")
		for y in range(89,135):
			for x in range(320):
				if id == "black_crossing": assert_eq(mask.get_pixel(x,y).r,0.0,"Water never reaches pier")
		if id == "threadbare_theatre":
			for y in range(110,145):
				for x in range(70,285): assert_eq(mask.get_pixel(x,y).r,0.0,"Stage remains fixed")
		if id in PROFILE.V2_ARENAS:
			var floor := mask.get_region(Rect2i(0, 94, 320, 86))
			assert_true(_is_zero(floor.get_data()), id+" full lower band is empty")
		if id in PROFILE.V3_ARENAS:
			var start_row := PROFILE.V3_FLOOR_Y / 4 - 1
			var floor := mask.get_region(Rect2i(0, start_row, 320, 180-start_row))
			assert_true(_is_zero(floor.get_data()), id+" includes a clear row before the protected band")
			assert_true(mask.get_data() == PROFILE.build_mask(id).get_data(), id+" shipped mask matches its profile")

func _is_zero(bytes: PackedByteArray) -> bool:
	var zero := PackedByteArray()
	zero.resize(bytes.size())
	return bytes == zero

func test_kennels_chains_follow_orders_and_distinguish_cancellation_from_launch() -> void:
	RunState.reset_run()
	RunState.choose_protagonist("knight")
	RunState.active_card_id = "cursed_kennels"
	RunState.select_encounter("res://resources/encounters/cursed_kennels.tres")
	var battle := load("res://scenes/battle/cursed_kennels/battle.tscn").instantiate() as Control
	add_child_autofree(battle)
	var yard: TextureRect = battle.battle_backdrop
	var iron: ShaderMaterial = yard.living_material
	var tactics: Node2D = battle.kennels_tactics
	assert_true(iron.get_shader_parameter("gate_chains"))
	for unit: BattleUnit in battle.units:
		unit.combat_started = true
		unit.position = Vector2(435 if unit.team == 0 else 660, 420)
	tactics.start()
	tactics.advance(0.01)
	tactics.advance(tactics.WARNING_SECONDS * 0.5)
	battle._sync_kennel_chains(0.01)
	assert_eq(iron.get_shader_parameter("tension"), Vector2(0.5, 0))
	yard.set_living_paused(true)
	battle._sync_kennel_chains(0.4)
	assert_eq(iron.get_shader_parameter("tension"), Vector2(0.5, 0))
	yard.set_living_paused(false)
	tactics.stop()
	battle._sync_kennel_chains(0.4)
	assert_eq(iron.get_shader_parameter("tension"), Vector2.ZERO)
	assert_eq(iron.get_shader_parameter("released_at"), Vector2(-10, -10))
	assert_eq(tactics.cancellations, 1)
	tactics.start()
	tactics.advance(0.01)
	yard.advance_living(0.5)
	tactics.advance(tactics.WARNING_SECONDS)
	battle._sync_kennel_chains(0.01)
	assert_eq(tactics.launches, 1)
	yard.advance_living(0.25)
	battle._sync_kennel_chains(0.01)
	assert_eq(iron.get_shader_parameter("released_at"), Vector2(-10, 0.5), "One kick for hound two")
	yard.set_living_enabled(false)
	battle._sync_kennel_chains(0.01)
	assert_null(yard.material)
	yard.set_living_enabled(true)
	battle._sync_kennel_chains(0.01)
	assert_eq(iron.get_shader_parameter("released_at"), Vector2(-10, -10))
	yard.finish_living_arena()
	yard.advance_living(1.0)
	battle._sync_kennel_chains(1.0)
	assert_eq(yard.living_elapsed, 0.75)
	tactics.stop()


func test_gallows_wind_is_per_volley_and_respects_the_battle_clock() -> void:
	var node := BACKDROP.new()
	add_child_autofree(node)
	node.set_arena_id("gallows")
	assert_same(node.living_material.shader, BACKDROP.LIVING_SHADER)
	node.set_arena_id("gallows", "gallows_volley")
	var wind := node.living_material
	assert_same(wind.shader, BACKDROP.GALLOWS_WIND)
	node.advance_living(0.5)
	node.on_gallows_shot(null, null)
	node.advance_living(0.1)
	node.on_gallows_shot(null, null)
	assert_eq(wind.get_shader_parameter("volley_at"), 0.5, "The second arrow cannot reset the gust")
	node.advance_living(1.2)
	node.set_living_paused(true)
	node.on_gallows_shot(null, null)
	assert_eq(wind.get_shader_parameter("volley_at"), 0.5)
	node.set_living_paused(false)
	node.on_gallows_shot(null, null)
	assert_almost_eq(float(wind.get_shader_parameter("volley_at")), 1.8, 0.0001)
	node.set_living_enabled(false)
	node.on_gallows_shot(null, null)
	assert_null(node.material)
	node.set_living_enabled(true)
	assert_lt(float(wind.get_shader_parameter("volley_at")), 0.0)
	node.finish_living_arena()
	node.on_gallows_shot(null, null)
	assert_lt(float(wind.get_shader_parameter("volley_at")), 0.0)
	node.set_arena_id("gallows")
	assert_same(node.living_material.shader, BACKDROP.LIVING_SHADER)


func test_gallows_stacked_archers_keep_both_faces_clear() -> void:
	RunState.reset_run()
	RunState.choose_protagonist("ranger")
	RunState.active_card_id = "gallows_volley"
	RunState.select_encounter("res://resources/encounters/gallows_volley.tres")
	RunState.combat_formation_by_card["gallows_volley"] = 0
	var battle := load("res://scenes/battle/battle.tscn").instantiate() as Control
	add_child_autofree(battle)
	var archers: Array[BattleUnit] = []
	for unit: BattleUnit in battle.units:
		if unit.visual_role == "bone_archer":
			archers.append(unit)
			assert_true(unit.diagnostic_attack.is_connected(battle.battle_backdrop.on_gallows_shot))
	assert_eq(archers.size(), 2)
	# Reproduce the standard and alternate 60 Hz captures at sample 307.
	for gap in [Vector2(2, 52), Vector2(48, 45)]:
		archers[0].position = Vector2(870, 453)
		archers[1].position = archers[0].position + gap
		battle._layout_unit_captions()
		var face := Rect2(849, 391, 37, 34)
		var bar := archers[1].health_bar.get_global_rect()
		assert_gt(bar.position.x - 15.0, face.end.x, "Clear the skull including the badge")
		assert_true(archers[1]._health_leader.visible)
		var start := archers[1].global_position + archers[1]._health_leader.points[0]
		assert_false(face.has_point(start))
	archers[1].position.x += 150.0
	battle._layout_unit_captions()
	assert_eq(archers[1].health_bar.position, archers[1].health_bar_anchor)
	assert_false(archers[1]._health_leader.visible)


func test_delta_pause_finish_and_disable_are_safe() -> void:
	var node := BACKDROP.new()
	add_child_autofree(node)
	node.set_arena_id("black_crossing")
	node.set_process(false)
	for i in range(120): node.advance_living(1.0/120.0)
	assert_almost_eq(node.living_elapsed,1.0,0.00001)
	var material: Material = node.material
	node.set_living_paused(true)
	node.advance_living(2.0)
	assert_almost_eq(node.living_elapsed,1.0,0.00001)
	node.set_living_paused(false)
	node.set_process(false)
	node.advance_living(0.5)
	assert_almost_eq(node.living_elapsed,1.5,0.00001)
	node.set_living_enabled(false)
	node.advance_living(2.0)
	assert_almost_eq(node.living_elapsed,1.5,0.00001)
	node.set_living_enabled(true)
	assert_eq(node.material,material)
	get_tree().paused = true
	var before := node.living_elapsed
	await get_tree().create_timer(0.05,true).timeout
	assert_eq(node.living_elapsed,before)
	get_tree().paused = false
	node.finish_living_arena()
	node.advance_living(1.0)
	assert_eq(node.living_elapsed,before)
	node.set_living_enabled(false)
	node.set_living_enabled(true)
	assert_false(node.is_processing(),"Finished battle cannot resume ambience")

func test_local_battle_reaction_obeys_pause_finish_and_restart() -> void:
	var node := BACKDROP.new()
	add_child_autofree(node)
	node.set_arena_id("iron_wall", "iron_wall")
	node.cue_living_reaction(&"start")
	node.advance_living(0.23)
	assert_eq(node.living_material.get_shader_parameter("reaction_strength"), 0.0)
	node.cue_living_reaction(&"wave")
	node.advance_living(0.23)
	assert_eq(node.living_material.get_shader_parameter("reaction_strength"), 1.0)
	node.set_living_paused(true)
	node.advance_living(2.0)
	assert_eq(node.living_material.get_shader_parameter("reaction_strength"), 1.0)
	node.set_living_paused(false)
	node.advance_living(2.0)
	assert_eq(node.living_material.get_shader_parameter("reaction_strength"), 0.0)
	node.set_arena_id("court_of_the_mute", "court_of_the_mute")
	node.finish_living_arena(true)
	node.advance_living(2.0)
	assert_eq(node.living_material.get_shader_parameter("reaction_strength"), 1.0)
	node.set_arena_id("court_of_the_mute", "court_of_the_mute")
	node.finish_living_arena(false)
	assert_eq(node.living_material.get_shader_parameter("reaction_strength"), 0.0)


func test_warden_phase_uses_the_local_clock_and_real_enrage_hook() -> void:
	RunState.reset_run()
	RunState.choose_protagonist("knight")
	RunState.select_encounter("res://resources/encounters/bone_warden.tres")
	var battle := load("res://scenes/battle/battle.tscn").instantiate() as Control
	add_child_autofree(battle)
	var node: TextureRect = battle.battle_backdrop
	var seated := node.texture.get_image()
	var phase: ShaderMaterial = node.living_material
	battle.warden_intro.skip()
	var cleared := node.texture.get_image()
	seated.convert(Image.FORMAT_RGBA8)
	cleared.convert(Image.FORMAT_RGBA8)
	var floor := Rect2i(0, 337, 1280, 383)
	assert_true(seated.get_region(floor).get_data() == cleared.get_region(floor).get_data(),
		"The throne edit preserves the authored floor pixels")
	assert_eq(node.living_material, phase)
	node.set_process(false)
	var before: int = battle.units.size()
	for unit: BattleUnit in battle.units.duplicate():
		if unit.is_boss:
			unit.take_damage(unit.max_hp * 0.51)
			assert_true(unit.enraged)
			break
	assert_true(battle.boss_reinforcements_spawned)
	assert_gt(battle.units.size(), before)
	node.advance_living(0.6)
	assert_almost_eq(float(phase.get_shader_parameter("phase_strength")), 0.5, 0.001)
	get_tree().paused = true
	node.advance_living(0.6)
	assert_almost_eq(float(phase.get_shader_parameter("phase_strength")), 0.5, 0.001)
	get_tree().paused = false
	node.advance_living(0.6)
	assert_eq(float(phase.get_shader_parameter("phase_strength")), 1.0)
	node.finish_living_arena()
	node.set_living_phase_two(false)
	node.advance_living(2.0)
	assert_eq(float(phase.get_shader_parameter("phase_strength")), 1.0)
	node.set_arena_id("warden", "bone_warden")
	assert_eq(node.living_phase_mix, 0.0)
	assert_false(node.living_finished)

func test_reopen_switch_and_visual_randomness_are_isolated() -> void:
	seed(147)
	var expected := randf()
	seed(147)
	for i in range(12):
		var node := BACKDROP.new()
		add_child(node)
		for id in PROFILE.ALL_PROFILES:
			node.set_arena_id(PROFILE.arena_for(id), PROFILE.encounter_for(id))
			node.advance_living(10.0)
			node.set_living_enabled(false)
			node.set_living_enabled(true)
		node.free()
	assert_eq(randf(),expected,"Atmosphere must never consume combat RNG")
	assert_eq(PROFILE.masks.size(),PROFILE.ALL_PROFILES.size(),"Bounded shared mask cache")

func test_identical_real_battle_results_with_fx_on_and_off() -> void:
	var encounters := DirAccess.get_files_at("res://resources/encounters")
	var tested_arenas := {}
	var tested_encounters := {}
	var act2_unprofiled: Array[String] = []
	for file: String in encounters:
		if not file.ends_with(".tres"): continue
		var encounter := load("res://resources/encounters/"+file) as EncounterData
		# This directory also holds mechanics resources for Last Rite and Whistle.
		if encounter == null: continue
		var profile_id := PROFILE.for_encounter(encounter.arena_id, encounter.encounter_id)
		# Southern Road has its own arena pipeline and no Act I Living
		# Arenas profile. Keep that contract explicit and never silently
		# skip an unprofiled Act I encounter.
		if encounter.arena_id == BACKDROP.ARENA_GOLDEN_HARVEST:
			assert_eq(profile_id, "", encounter.encounter_id + " does not use Act I FX")
			act2_unprofiled.append(encounter.encounter_id)
		else:
			assert_false(profile_id.is_empty(), encounter.encounter_id)
		# These encounters use static encounter-local
		# art overrides. Keep their legacy arena classification for routing,
		# but do not require the original painting's mismatched motion mask.
		if encounter.encounter_id in [BACKDROP.PATROL_ENCOUNTER, BACKDROP.CRYPT_GUARD_ENCOUNTER, BACKDROP.LABORATORY_ENCOUNTER, BACKDROP.GRAVE_BELL_ENCOUNTER, BACKDROP.FUNERAL_PROCESSION_ENCOUNTER, BACKDROP.WAGER_ENCOUNTER, BACKDROP.SHEPHERD_ENCOUNTER]:
			profile_id = ""
		var baseline: Array = await _battle_result(encounter, profile_id, false)
		var animated: Array = await _battle_result(encounter, profile_id, true)
		assert_eq(animated,baseline,encounter.encounter_id+" same fixed-step real combat")
		var original_art: Array = await _battle_result(encounter, profile_id, true, false)
		assert_eq(animated,original_art,encounter.encounter_id+" same combat and damage ticks with original/D420 art")
		if encounter.arena_id != BACKDROP.ARENA_GOLDEN_HARVEST:
			assert_false(tested_encounters.has(encounter.encounter_id), "Unique Act I encounter: "+encounter.encounter_id)
			tested_encounters[encounter.encounter_id] = encounter.arena_id
			tested_arenas[encounter.arena_id] = true
	assert_eq(tested_arenas.size(), 16)
	# Pin the exact registered cohort; a missing encounter cannot be hidden by
	# adding a different one, and special canonical routes stay covered separately.
	var expected_encounters := {
		"black_crossing": "black_crossing",
		"black_lantern_road": "black_lantern_road",
		"bone_crush": "bone_crush",
		"bone_patrol": "crypt",
		"bone_ritual": "bone_ritual",
		"bone_shepherd": "graveyard",
		"bone_swarm": "bone_swarm",
		"bone_warden": "warden",
		"court_of_the_mute": "court_of_the_mute",
		"crypt_guard": "crypt",
		"cursed_armory": "iron_wall",
		"cursed_kennels": "crypt",
		"death_wager": "ossuary",
		"defiled_laboratory": "crypt",
		"firing_square": "firing_square",
		"funeral_procession": "graveyard",
		"gallows_volley": "gallows",
		"grave_bell": "graveyard",
		"grave_crossfire": "grave_crossfire",
		"graveyard_ambush": "graveyard",
		"iron_wall": "iron_wall",
		"last_bell": "last_bell",
		"ossuary_gate": "ossuary",
		"threadbare_theatre": "threadbare_theatre",
	}
	assert_eq(tested_encounters.size(), expected_encounters.size(), "All 24 registered Act I encounters")
	for encounter_id: String in expected_encounters:
		assert_eq(tested_encounters.get(encounter_id, ""), expected_encounters[encounter_id], encounter_id + " base arena")
	assert_eq(tested_encounters.get("cursed_armory", ""), "iron_wall", "Canonical base arena route; dedicated forge is covered by Armory integration")
	assert_eq(tested_encounters.get("cursed_kennels", ""), "crypt", "Registered Kennels base route; dedicated courtyard has its own integration")
	act2_unprofiled.sort()
	assert_eq(act2_unprofiled, ["act2_closing_market", "act2_false_receipt", "act2_two_uniforms"])

func _battle_result(encounter: EncounterData, profile_id: String, enabled: bool, polished := true) -> Array:
	RunState.reset_run()
	RunState.choose_protagonist("knight")
	RunState.recruit_companion("ranger","QA")
	RunState.recruit_companion("mage","QA")
	RunState.active_card_id = encounter.encounter_id
	if encounter.arena_id == "warden":
		RunState.cards_resolved = 12
	RunState.select_encounter(encounter.resource_path)
	seed(775)
	var battle := load("res://scenes/battle/battle.tscn").instantiate() as Control
	battle.use_polished_enemy_art = polished
	add_child(battle)
	if battle.warden_intro != null:
		battle.warden_intro.skip()
	assert_eq(battle.battle_backdrop.living_profile_id, profile_id, encounter.encounter_id)
	battle.process_mode = Node.PROCESS_MODE_DISABLED
	battle.battle_backdrop.set_living_enabled(enabled)
	battle.combat_started = true
	battle.combat_live = true
	for unit: BattleUnit in battle.units: unit.start_combat()
	if battle.black_crossing_surge_controller != null: battle.black_crossing_surge_controller.start_surge()
	if battle.thread_tether_controller != null: battle.thread_tether_controller.start_threads()
	var damage_timing := 0
	var last_hp := PackedInt32Array()
	for frame in range(3600):
		if battle.battle_finished: break
		if battle.wave_intermission:
			battle.process_mode = Node.PROCESS_MODE_INHERIT
			await battle._start_second_wave()
			battle.process_mode = Node.PROCESS_MODE_DISABLED
			if enabled and profile_id == "iron_wall":
				battle.battle_backdrop.advance_living(0.5)
				assert_gt(float(battle.battle_backdrop.living_material.get_shader_parameter("wave_strength")), 0.0)
		battle._process(1.0/60.0)
		battle.battle_backdrop.advance_living(1.0/60.0)
		if battle.black_crossing_surge_controller != null: battle.black_crossing_surge_controller.advance_battle(1.0/60.0)
		if battle.thread_tether_controller != null: battle.thread_tether_controller._process(1.0/60.0)
		for unit: BattleUnit in battle.units:
			if is_instance_valid(unit): unit._process(1.0/60.0)
		var hp := PackedInt32Array()
		for unit: BattleUnit in battle.units:
			hp.append(roundi(unit.hp*1000))
		if hp != last_hp:
			damage_timing = hash([damage_timing,frame,hp])
			last_hp = hp
	var result: Array = [battle.battle_finished,RunState.last_battle_won,battle.battle_wave_index,battle.boss_reinforcements_spawned,damage_timing]
	for unit: BattleUnit in battle.units:
		result.append([unit.visual_role,snappedf(unit.hp,0.001),unit.alive,unit.position.snapped(Vector2(0.01,0.01))])
	assert_true(battle.battle_finished,encounter.encounter_id+" fixed-step battle completed")
	assert_true(battle.battle_backdrop.living_finished)
	battle.free()
	await get_tree().process_frame
	return result


func test_v5_preview_is_reversible_and_never_defaults_to_campaign() -> void:
	var node := BACKDROP.new()
	add_child_autofree(node)
	for id in PROFILE.V5_PREVIEW:
		node.set_arena_id(id)
		node.set_process(false)
		assert_false(node.living_motion_v5, "Campaign uses the existing motion")
		var source := node.texture
		node.advance_living(0.5)
		var clock := node.living_elapsed
		node.set_living_motion_v5(true)
		assert_true(node.living_motion_v5)
		assert_eq(node.living_material.get_shader_parameter("motion_v5"), true)
		assert_same(node.texture, source, "The approved painting never changes")
		assert_eq(node.living_elapsed, clock)
		node.set_living_paused(true)
		node.set_living_motion_v5(false)
		node.advance_living(0.5)
		assert_false(node.living_motion_v5)
		assert_eq(node.living_elapsed, clock, "A/B preserves local time and pause")
		node.set_living_motion_v5(true)
		node.set_arena_id(id)
		assert_false(node.living_motion_v5, "A new battle resets the preview")
	node.set_arena_id("crypt")
	node.set_living_motion_v5(true)
	assert_false(node.living_motion_v5, "Unreviewed profiles stay on V4.1")
