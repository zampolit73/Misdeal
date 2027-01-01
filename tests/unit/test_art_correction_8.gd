extends GutTest

const ACT := preload("res://scenes/event/act_choice.tscn")
const ART := preload("res://scripts/ui/approved_event_choice_art.gd")
const CATALOG := preload("res://scripts/ui/card_art_catalog.gd")

func after_each() -> void:
	RunState.reset_run()

func _event(card: String, protagonist: String) -> Control:
	RunState.reset_run()
	RunState.choose_protagonist(protagonist)
	RunState.active_card_id = card
	RunState.gold = 200
	var view := ACT.instantiate() as Control
	add_child_autofree(view)
	return view

func _assert_context(view: Control, button: String, action_copy: String, source: Texture2D, region: Rect2) -> void:
	var target := view.get_node("Panel/Choices/" + button) as Button
	var art := target.get_node("ChoiceArt") as TextureRect
	assert_true(art.visible, button)
	assert_string_contains(String(target.get_node("Copy/Action").text).to_upper(), action_copy)
	assert_is(art.texture, AtlasTexture)
	var detail := art.texture as AtlasTexture
	if detail == null:
		return
	assert_eq(detail.region, region)
	assert_true(detail.filter_clip)
	assert_eq(detail.atlas.get_image().get_data(), source.get_image().get_data(), "Uses source from the same event")
	for i in range(3):
		assert_ne(detail.atlas, (ART.get_rattling_bridge_texture(i) as AtlasTexture).atlas)

func test_ash_rest_recruitment_uses_camp_supplies_and_horizon() -> void:
	for protagonist in ["knight", "mage"]:
		var view := _event("ash_rest", protagonist)
		var source := CATALOG.get_run_card_texture("ash_rest")
		_assert_context(view, "ChoiceA", "ПОЗВАТЬ", source, Rect2(35, 74, 384, 160))
		_assert_context(view, "ChoiceB", "ЗАБРАТЬ", source, Rect2(0, 126, 216, 90))
		_assert_context(view, "ChoiceC", "УЙТИ", source, Rect2(160, 0, 288, 120))
		assert_false(view.choice_a.disabled)
		assert_false(view.choice_b.disabled)
		assert_false(view.choice_c.disabled)
		assert_eq(RunState.gold, 200)
		assert_false(RunState.is_role_in_party("ranger"))
		view.free()

func test_prisoner_abandon_and_purse_greedy_use_own_approved_scene() -> void:
	var prisoner := _event("chained_prisoner", "ranger")
	_assert_context(prisoner, "ChoiceC", "ОСТАВИТЬ", CATALOG.get_run_card_texture("chained_prisoner"), Rect2(0, 48, 384, 160))
	assert_false(RunState.is_role_in_party("knight"))
	prisoner.free()
	var purse := _event("lost_purse", "knight")
	_assert_context(purse, "ChoiceB", "ГЛУБЖЕ", CATALOG.get_run_card_texture("lost_purse"), Rect2(0, 114, 384, 160))
	assert_false(purse.choice_b.disabled)
	assert_eq(RunState.gold, 200)
	purse.free()

func test_tithe_refusal_uses_the_actual_tipped_chalice() -> void:
	var view := _event("wizard_tithe", "mage")
	var image := Image.new()
	assert_eq(image.load_png_from_buffer(FileAccess.get_file_as_bytes(ART.TITHE_REFUSAL_PATH)), OK)
	_assert_context(view, "ChoiceC", "ОТКАЗАТЬ", ImageTexture.create_from_image(image), Rect2(256, 200, 768, 320))
	assert_false(view.choice_c.disabled)
	assert_eq(RunState.gold, 200)

func test_bridge_cells_remain_exclusive_to_the_bridge() -> void:
	for protagonist in ["knight", "ranger"]:
		var view := _event("rattling_bridge", protagonist)
		for i in range(3):
			var actual := view.get_node("Panel/Choices/Choice" + ["A", "B", "C"][i] + "/ChoiceArt").texture as AtlasTexture
			var expected := ART.get_rattling_bridge_texture(i) as AtlasTexture
			assert_not_null(actual)
			assert_eq(actual.region, expected.region)
			assert_eq(actual.atlas, expected.atlas)
		view.free()

func test_laboratory_pressure_tracks_cast_only_and_freezes_with_battle() -> void:
	RunState.reset_run()
	RunState.choose_protagonist("knight")
	RunState.active_card_id = "defiled_laboratory"
	RunState.select_encounter("res://resources/encounters/defiled_laboratory.tres")
	var battle := load("res://scenes/battle/battle.tscn").instantiate() as Control
	add_child_autofree(battle)
	var view: TextureRect = battle.battle_backdrop
	var tank := view.material as ShaderMaterial
	var hazard: LaboratoryHazardController = battle.laboratory_hazards_controller
	assert_gt(view.process_priority, hazard.process_priority)
	assert_eq(tank.get_shader_parameter("reaction"), view.LAB_IDLE)
	hazard.start_hazards()
	hazard._on_minion_died(hazard.homunculi[0])
	view.advance_living(0.1)
	assert_eq(tank.get_shader_parameter("reaction"), view.LAB_IDLE, "Homunculus spills never open the valve")
	hazard.advance_battle(hazard.COOLDOWN_SECONDS)
	hazard.advance_battle(hazard.WARNING_SECONDS / 2.0)
	view.advance_living(0.1)
	assert_eq(tank.get_shader_parameter("reaction"), Vector2(0.5, -1.0))
	view.set_living_paused(true)
	var frozen: float = view.living_elapsed
	hazard.advance_battle(hazard.WARNING_SECONDS / 2.0)
	view.advance_living(0.1)
	assert_eq(view.living_elapsed, frozen)
	assert_eq(tank.get_shader_parameter("reaction"), Vector2(0.5, -1.0))
	view.set_living_paused(false)
	assert_eq(tank.get_shader_parameter("reaction"), Vector2.ZERO, "Release on the actual cast frame")
	hazard.advance_battle(0.25)
	view.advance_living(0.1)
	assert_eq(tank.get_shader_parameter("reaction"), Vector2(0.0, 0.25))
	hazard.advance_battle(hazard.COOLDOWN_SECONDS)
	hazard.advance_battle(hazard.WARNING_SECONDS * 0.75)
	view.advance_living(0.1)
	assert_gt(tank.get_shader_parameter("reaction").x, 0.7)
	hazard.alchemist.alive = false
	hazard.advance_battle(hazard.WARNING_SECONDS)
	view.advance_living(0.1)
	assert_eq(tank.get_shader_parameter("reaction"), view.LAB_IDLE, "No release when interrupted")
	assert_true(hazard.zones.is_empty())
	hazard.stop_hazards()
	view.finish_living_arena()
	assert_false(view.is_processing())
	assert_eq(tank.get_shader_parameter("reaction"), view.LAB_IDLE)


func test_approved_lab_is_encounter_local_and_qa_rollback_keeps_real_battle_state() -> void:
	var catalog := load("res://scripts/dev/qa_hub_catalog.gd") as Script
	var routes: Array = catalog.entries()
	var matches := routes.filter(func(row): return row.id == "art8:lab_arena")
	assert_eq(matches.size(), 1)
	assert_eq(matches[0].post, "lab_arena_art")
	var live_routes := routes.filter(func(row): return row.id == "card:defiled_laboratory")
	assert_eq(live_routes.size(), 1)
	assert_false(live_routes[0].has("post"), "Normal route uses the approved plate without a QA node")
	RunState.reset_run()
	RunState.choose_protagonist("knight")
	RunState.recruit_companion("ranger", "QA")
	RunState.active_card_id = "defiled_laboratory"
	RunState.select_encounter("res://resources/encounters/defiled_laboratory.tres")
	var battle := load("res://scenes/battle/battle.tscn").instantiate() as Control
	add_child_autofree(battle)
	var backdrop: TextureRect = battle.battle_backdrop
	var approved: Texture2D = backdrop.texture
	assert_eq(battle.encounter.arena_id, "crypt")
	assert_not_null(approved)
	assert_eq(backdrop.living_profile_id, "")
	var tank := backdrop.material as ShaderMaterial
	assert_not_null(tank)
	assert_eq(tank.shader, preload("res://shaders/laboratory_v2.gdshader"))
	assert_eq(tank.get_shader_parameter("source_plate"), approved)
	backdrop.set_living_enabled(false)
	assert_null(backdrop.material)
	assert_eq(backdrop.texture, approved)
	backdrop.set_living_enabled(true)
	assert_eq(backdrop.material, tank)
	var expected_image := Image.new()
	assert_eq(expected_image.load_webp_from_buffer(FileAccess.get_file_as_bytes(backdrop.LABORATORY_PLATE_PATH)), OK)
	assert_true(approved.get_image().get_data() == expected_image.get_data(), "Unmodified Laboratory pixels")
	# Encounter-specific backgrounds must not leak into the default crypt.
	var shared := load("res://scripts/battle/authored_backdrop.gd").new() as TextureRect
	add_child_autofree(shared)
	for pair in [["crypt_guard", shared.CRYPT_GUARD_PLATE_PATH], ["bone_patrol", shared.PATROL_PLATE_PATH]]:
		shared.set_arena_id("crypt", pair[0])
		assert_eq(shared.living_profile_id, "")
		if pair[0] == "bone_patrol":
			var watch := shared.material as ShaderMaterial
			assert_not_null(watch)
			if watch != null:
				assert_eq(watch.shader, preload("res://shaders/patrol_watch.gdshader"))
				assert_eq(watch.get_shader_parameter("source_plate"), shared.texture)
				assert_eq(watch.get_shader_parameter("signal_start"), -1.0)
			shared.set_living_enabled(false)
			assert_null(shared.material)
			shared.set_living_enabled(true)
			assert_eq(shared.material, watch)
		else:
			var seal := shared.material as ShaderMaterial
			assert_not_null(seal)
			if seal != null:
				assert_eq(seal.shader, preload("res://shaders/crypt_seal.gdshader"))
				assert_eq(seal.get_shader_parameter("source_plate"), shared.texture)
				assert_lt(float(seal.get_shader_parameter("strike_at")), 0.0)
			shared.set_living_enabled(false)
			assert_null(shared.material)
			shared.set_living_enabled(true)
			assert_eq(shared.material, seal)
		var local_image := Image.new()
		assert_eq(local_image.load_webp_from_buffer(FileAccess.get_file_as_bytes(pair[1])), OK)
		assert_eq(local_image.get_size(), Vector2i(1280, 720))
		assert_true(shared.texture.get_image().get_data() == local_image.get_data(), "Encounter plate pixels match")
		shared.set_arena_id("crypt", "cursed_kennels")
		assert_true(shared.texture.get_image().get_data() != local_image.get_data(), "Shared crypt clears encounter art")
		assert_eq(shared.living_profile_id, "crypt")
		var fallback := shared.material as ShaderMaterial
		assert_not_null(fallback)
		if fallback != null:
			assert_eq(fallback.shader, preload("res://shaders/living_arena.gdshader"))
		assert_true(shared.texture.get_image().get_data() != approved.get_image().get_data(), "Shared crypt excludes the Laboratory")
	var positions: Array = battle.units.map(func(unit): return unit.global_position)
	var hp: Array = battle.units.map(func(unit): return unit.hp)
	var enabled: bool = backdrop.living_enabled
	backdrop.set_living_paused(true)
	backdrop.living_finished = true
	var preview := load("res://scripts/dev/lab_arena_art_preview.gd").new() as Node
	add_child_autofree(preview)
	assert_true(preview.setup(battle))
	assert_true(preview.showing_candidate)
	assert_true(backdrop.living_paused)
	assert_true(backdrop.living_finished)
	assert_eq(backdrop.texture.get_size(), Vector2(1280, 720))
	assert_eq(backdrop.texture, approved)
	assert_eq(backdrop.material.shader, tank.shader)
	preview.set_candidate(false)
	assert_eq(backdrop.texture, preview.original)
	assert_true(backdrop.texture.get_image().get_data() == shared.texture.get_image().get_data(), "F6 restores the shared crypt pixels")
	assert_eq(backdrop.living_profile_id, "crypt")
	assert_eq(backdrop.living_enabled, enabled)
	assert_true(backdrop.living_paused)
	assert_true(backdrop.living_finished)
	assert_false(backdrop.is_processing())
	preview.set_candidate(true)
	assert_eq(backdrop.texture, approved)
	assert_true(backdrop.living_paused)
	assert_true(backdrop.living_finished)
	assert_eq(backdrop.living_profile_id, "")
	assert_eq(backdrop.material.shader, tank.shader)
	assert_false(backdrop.is_processing())
	assert_eq(battle.encounter.arena_id, "crypt")
	assert_eq(battle.units.map(func(unit): return unit.global_position), positions)
	assert_eq(battle.units.map(func(unit): return unit.hp), hp)
	assert_eq(RunState.active_card_id, "defiled_laboratory")


func _assert_export(view: Control, index: int, card: String, action: String) -> void:
	var node := view.get_node("Panel/Choices/Choice" + ["A","B","C"][index] + "/ChoiceArt") as TextureRect
	var path := ART.CONTEXT_EXPORT_ROOT.path_join(card).path_join(action + ".webp")
	var expected := Image.new()
	assert_eq(expected.load_webp_from_buffer(FileAccess.get_file_as_bytes(path)), OK, path)
	assert_not_null(node.texture)
	assert_true(node.visible)
	assert_eq(node.texture.get_size(), Vector2(384,160), card + "/" + action)
	assert_eq(node.texture.get_image().get_data(), expected.get_data(), "Exact contextual detail: " + card + "/" + action)


func test_moon_and_debtor_contextual_details_preserve_risk_and_never_draw_rng() -> void:
	var moon := _event("moon_seal", "knight")
	for i in 3:
		_assert_export(moon, i, "moon_seal", ["keep","sell","burn"][i])
	assert_string_contains(moon.choice_a.get_node("Copy/Action").text.to_upper(), "СОХРАНИТЬ")
	assert_string_contains(moon.choice_c.get_node("Copy/Action").text.to_upper(), "СЖЕЧЬ")
	assert_eq(RunState.gold, 200)
	moon.free()

	var dice := _event("debtor_bones", "mage")
	assert_eq(dice.choice_art_a.texture, ART.get_action_texture("dice"), "Keep neutral approved dice, not a success outcome")
	_assert_export(dice, 1, "debtor_bones", "safe")
	_assert_export(dice, 2, "debtor_bones", "break")
	assert_string_contains(dice.choice_c.get_node("Copy/Action").text.to_upper(), "РАЗБИТЬ")
	assert_eq(RunState.gold, 200)
	var save := preload("res://scripts/core/run_save_service.gd").new()
	var before: Dictionary = save.snapshot(RunState).state
	seed(713)
	var expected := randi()
	seed(713)
	dice._apply_approved_choice_art()
	assert_eq(randi(), expected, "Preview must not resolve the 50/50 roll")
	assert_eq(save.snapshot(RunState).state, before)


func test_echo_crypt_shows_actual_memory_and_exhaustion_branches_without_grant() -> void:
	var save := preload("res://scripts/core/run_save_service.gd").new()
	for remembered in [false, true]:
		for exhausted in [false, true]:
			RunState.reset_run()
			RunState.choose_protagonist("knight")
			RunState.active_card_id = "echo_crypt"
			RunState.gold = 200
			if remembered:
				RunState.set_event_outcome("moon_seal","kept")
			if exhausted:
				RunState.artifact_ids.assign(RunState.ARTIFACT_PATHS.keys())
			assert_eq(RunState.get_available_artifact_ids().is_empty(), exhausted)
			var before: Dictionary = save.snapshot(RunState).state
			var view := ACT.instantiate() as Control
			add_child_autofree(view)
			var suffix := "_kept" if remembered else "_plain"
			var opening := "empty" + suffix if exhausted else ("relic_kept" if remembered else "relic_forced")
			_assert_export(view, 0, "echo_crypt", opening)
			_assert_export(view, 1, "echo_crypt", "gold" + suffix)
			_assert_export(view, 2, "echo_crypt", "listen" + suffix)
			assert_eq(save.snapshot(RunState).state, before, "Opening preview never grants anything")
			seed(723)
			var expected := randi()
			seed(723)
			view._apply_approved_choice_art()
			assert_eq(randi(), expected, "Unknown relic remains unknown")
			view.free()


func test_crown_break_uses_fragments_and_melt_respects_actual_skill_or_disabled_state() -> void:
	var relics := preload("res://scripts/ui/artifact_art_catalog.gd")
	for exhausted in [false,true]:
		RunState.reset_run()
		RunState.choose_protagonist("knight")
		RunState.active_card_id = "broken_crown"
		RunState.gold = 200
		if exhausted:
			for i in 3:
				var gained := RunState.add_next_extra_hero_upgrade("knight")
				assert_false(gained.is_empty())
		var offers := RunState.hero_upgrade_ids.duplicate()
		var view := ACT.instantiate() as Control
		add_child_autofree(view)
		assert_eq(view.choice_art_a.texture, relics.get_texture("broken_crown"))
		_assert_export(view, 1, "broken_crown", "break")
		assert_eq(view.choice_c.disabled, exhausted)
		if exhausted:
			_assert_export(view, 2, "broken_crown", "melt")
		else:
			var id := String(view.choice_c.get_meta("choice_upgrade_id"))
			assert_false(id.is_empty())
			assert_eq(view.choice_art_c.texture, CATALOG.get_upgrade_texture(id))
		assert_eq(RunState.hero_upgrade_ids, offers)
		assert_eq(RunState.gold, 200)
		view.free()


func test_missing_contextual_export_falls_back_to_same_event_and_recovers() -> void:
	var event_id := "moon_seal"
	var action := "burn"
	var path := ART.CONTEXT_EXPORT_ROOT.path_join(event_id).path_join(action + ".webp")
	var selected := ART.get_contextual_action_texture(event_id, action)
	assert_not_null(selected)
	ART._context_export_cache[path] = null
	var fallback := ART.get_contextual_action_texture(event_id, action)
	ART._context_export_cache[path] = selected
	assert_eq(fallback, CATALOG.get_run_card_texture(event_id))
	assert_eq(ART.get_contextual_action_texture(event_id, action), selected)


func test_grave_bell_selected_b_is_encounter_local_and_qa_variants_preserve_combat() -> void:
	var catalog := load("res://scripts/dev/qa_hub_catalog.gd") as Script
	var rows: Array = catalog.entries()
	var preview_rows := rows.filter(func(row): return row.id == "art84:grave_bell_arena")
	assert_eq(preview_rows.size(), 1)
	assert_eq(preview_rows[0].post, "grave_bell_arena_art")
	assert_eq(preview_rows[0].variants.map(func(row): return row.value), ["b", "c", "a"])
	var ordinary := rows.filter(func(row): return row.id == "card:grave_bell")
	assert_eq(ordinary.size(), 1)
	assert_false(ordinary[0].has("post"))

	RunState.reset_run()
	RunState.choose_protagonist("knight")
	RunState.recruit_companion("ranger", "QA")
	RunState.recruit_companion("mage", "QA")
	RunState.active_card_id = "grave_bell"
	RunState.select_encounter("res://resources/encounters/grave_bell.tres")
	var battle := load("res://scenes/battle/battle.tscn").instantiate() as Control
	add_child_autofree(battle)
	var backdrop: TextureRect = battle.battle_backdrop
	assert_eq(battle.encounter.arena_id, "graveyard")
	var approved_b := Image.new()
	assert_eq(approved_b.load_webp_from_buffer(FileAccess.get_file_as_bytes("res://assets/pixel/battle/arenas/grave_bell_v21.webp")), OK)
	assert_true(backdrop.texture.get_image().get_data() == approved_b.get_data(), "Normal Grave Bell battle uses the exact V2.1 paving export")
	assert_true(backdrop.living_profile_id.is_empty(), "B must not inherit the original graveyard mask")
	assert_null(backdrop.material, "The moving bell is a separate layer")
	assert_not_null(backdrop.grave_bell)
	var bronze := Image.new()
	assert_eq(bronze.load_webp_from_buffer(FileAccess.get_file_as_bytes("res://assets/pixel/battle/arenas/qa_art_correction_84/grave_bell_b.webp")), OK)
	if is_instance_valid(backdrop.grave_bell):
		assert_true(backdrop.grave_bell._casting.get_image().get_data() == bronze.get_data(), "Bell still samples the original bronze")
		assert_false(backdrop.grave_bell.is_processing(), "Bell rests until the first effective heal")

	var shared := load("res://scripts/battle/authored_backdrop.gd").new() as TextureRect
	add_child_autofree(shared)
	shared.set_arena_id("graveyard")
	var original_a: Texture2D = shared.texture
	assert_eq(shared.living_profile_id, "graveyard")
	assert_not_null(shared.material)

	var save: RefCounted = load("res://scripts/core/run_save_service.gd").new()
	var before: Dictionary = save.snapshot(RunState).state
	var positions: Array = battle.units.map(func(unit): return unit.global_position)
	var hp: Array = battle.units.map(func(unit): return unit.hp)
	var bounds: Rect2 = battle._get_combat_bounds()
	var objective: String = battle.side_objective_id
	var preview := load("res://scripts/dev/grave_bell_arena_art_preview.gd").new() as Node
	add_child_autofree(preview)
	backdrop.set_living_paused(true)
	backdrop.living_finished = true
	assert_true(preview.setup(battle, "c"))
	assert_eq(preview.current_variant, "c")
	assert_null(backdrop.grave_bell)
	for variant in ["b", "c", "a", "b", "a"]:
		assert_true(preview.set_variant(variant))
		assert_eq(is_instance_valid(backdrop.grave_bell), variant == "b", "Only B mounts the bell")
		assert_eq(backdrop.texture.get_size(), Vector2(1280, 720))
		assert_eq(backdrop.living_profile_id, "graveyard" if variant == "a" else "")
		assert_eq(backdrop.material != null, variant == "a")
		assert_true(backdrop.living_paused)
		assert_true(backdrop.living_finished)
		assert_false(backdrop.is_processing())
		if variant == "a":
			assert_true(backdrop.texture.get_image().get_data() == original_a.get_image().get_data(), "Variant A restores the shared graveyard")
		else:
			var expected := Image.new()
			assert_eq(expected.load_webp_from_buffer(FileAccess.get_file_as_bytes(preview.PLATES[variant])), OK)
			assert_true(backdrop.texture.get_image().get_data() == expected.get_data(), "Exact source pixels for variant " + variant)
	assert_false(preview.set_variant("unrecognized"))
	assert_eq(preview.current_variant, "a")
	assert_eq(battle.units.map(func(unit): return unit.global_position), positions)
	assert_eq(battle.units.map(func(unit): return unit.hp), hp)
	assert_eq(battle._get_combat_bounds(), bounds)
	assert_eq(battle.side_objective_id, objective)
	assert_eq(save.snapshot(RunState).state, before)

	# Ambush uses the V2 floor and the original lighting after leaving the pasture.
	shared.set_arena_id("graveyard", "bone_shepherd")
	assert_null(shared.material)
	assert_true(shared.living_profile_id.is_empty())
	var pasture: Texture2D = shared.texture
	shared.set_arena_id("graveyard", "graveyard_ambush")
	assert_ne(shared.texture, pasture)
	var ambush := Image.new()
	assert_eq(ambush.load_webp_from_buffer(FileAccess.get_file_as_bytes(shared.AMBUSH_PLATE_PATH)), OK)
	assert_true(shared.texture.get_image().get_data() == ambush.get_data(), "Ambush loads its own paving")
	assert_true(ambush.get_data() != original_a.get_image().get_data(), "Ambush paving differs from the shared graveyard")
	var sky := Rect2i(0, 0, 1280, 315)
	assert_true(ambush.get_region(sky).get_data() == original_a.get_image().get_region(sky).get_data(), "Ambush keeps the original skyline")
	assert_eq(shared.living_profile_id, "graveyard")
	assert_not_null(shared.material)
	# The Grave Bell exception is encounter-local; Last Bell remains its own arena.
	shared.set_arena_id("graveyard", "grave_bell")
	assert_true(shared.texture.get_image().get_data() == approved_b.get_data(), "Returning to Grave Bell restores V2.1")
	assert_true(shared.living_profile_id.is_empty())
	assert_null(shared.material)
	shared.set_arena_id("last_bell")
	assert_null(shared.grave_bell)
	assert_eq(shared.arena_id, "last_bell")
	assert_true(shared.texture.get_image().get_data() != approved_b.get_data(), "Last Bell has a distinct backdrop")
	# Candidate C remains a distinct reversible QA alternative.
	assert_true(preview.candidates.b.get_image().get_data() != preview.candidates.c.get_image().get_data(), "B and C remain visually distinct")


func test_funeral_procession_selected_b_is_encounter_local_and_preserves_last_rite() -> void:
	var catalog := load("res://scripts/dev/qa_hub_catalog.gd") as Script
	var rows: Array = catalog.entries()
	var preview_rows := rows.filter(func(row): return row.id == "art85:funeral_procession_arena")
	assert_eq(preview_rows.size(), 1)
	assert_eq(preview_rows[0].post, "funeral_procession_arena_art")
	assert_eq(preview_rows[0].variants.map(func(row): return row.value), ["b", "c", "a"])
	var ordinary := rows.filter(func(row): return row.id == "card:funeral_procession")
	assert_eq(ordinary.size(), 1)
	assert_false(ordinary[0].has("post"))

	# Compare both real authored formations, retaining the actual encounter-local rite.
	for formation in [0, 1]:
		RunState.reset_run()
		RunState.choose_protagonist("knight")
		RunState.recruit_companion("ranger", "QA")
		RunState.recruit_companion("mage", "QA")
		RunState.active_card_id = "funeral_procession"
		RunState.select_encounter("res://resources/encounters/funeral_procession.tres")
		RunState.combat_formation_by_card["funeral_procession"] = formation
		var battle := load("res://scenes/battle/battle.tscn").instantiate() as Control
		add_child_autofree(battle)
		var backdrop: TextureRect = battle.battle_backdrop
		assert_eq(battle.encounter.arena_id, "graveyard")
		var production_b: Texture2D = backdrop.texture
		var expected_b := Image.new()
		assert_eq(expected_b.load_webp_from_buffer(FileAccess.get_file_as_bytes(backdrop.FUNERAL_PROCESSION_PLATE_PATH)), OK)
		assert_true(production_b.get_image().get_data() == expected_b.get_data(), "Normal battle uses exact user-selected B")
		assert_true(backdrop.living_profile_id.is_empty())
		assert_null(backdrop.material)
		var original_a: Texture2D = backdrop._get_runtime_texture("graveyard")
		assert_true(production_b.get_image().get_data() != original_a.get_image().get_data())
		var rite: LastRiteController = battle.last_rite_controller
		assert_not_null(rite)
		assert_not_null(backdrop.procession)
		assert_eq(backdrop.procession.rite, rite)
		assert_eq(rite.priest.visual_role, "funeral_priest")
		assert_eq(rite.bearers.size(), 2)
		# Controlled telegraph (not a played victory) must survive art cycling.
		rite.start_rite()
		rite.advance_battle(rite.data.initial_delay)
		assert_eq(rite.phase, rite.TELEGRAPH)
		var rite_before := [rite.phase, rite.seconds_remaining, rite.warning_count, rite.revival_spent]
		var save: RefCounted = load("res://scripts/core/run_save_service.gd").new()
		var before: Dictionary = save.snapshot(RunState).state
		var positions: Array = battle.units.map(func(unit): return unit.global_position)
		var hp: Array = battle.units.map(func(unit): return unit.hp)
		var bounds: Rect2 = battle._get_combat_bounds()
		var preview := load("res://scripts/dev/funeral_procession_arena_art_preview.gd").new() as Node
		add_child_autofree(preview)
		assert_false(preview.setup(battle, "invalid"))
		assert_eq(backdrop.texture, production_b)
		backdrop.set_living_paused(true)
		backdrop.living_finished = true
		assert_true(preview.setup(battle, "b" if formation == 0 else "c"))
		assert_eq(preview.current_variant, "b" if formation == 0 else "c")
		assert_eq(preview.candidates.b, production_b)
		for variant in ["a", "b", "c", "a"]:
			assert_true(preview.set_variant(variant))
			assert_eq(backdrop.texture.get_size(), Vector2(1280, 720))
			assert_eq(backdrop.living_profile_id, "graveyard" if variant == "a" else "")
			assert_eq(backdrop.material != null, variant == "a")
			assert_eq(backdrop.procession != null, variant == "b")
			if variant == "b":
				assert_eq(backdrop.procession.rite, rite)
				assert_false(backdrop.procession.is_processing())
			assert_true(backdrop.living_paused)
			assert_true(backdrop.living_finished)
			assert_false(backdrop.is_processing())
			if variant == "a":
				assert_eq(backdrop.texture, original_a)
			else:
				var expected := Image.new()
				assert_eq(expected.load_webp_from_buffer(FileAccess.get_file_as_bytes(preview.PLATES[variant])), OK)
				assert_true(backdrop.texture.get_image().get_data() == expected.get_data())
		assert_true(preview.candidates.b.get_image().get_data() != preview.candidates.c.get_image().get_data())
		assert_false(preview.set_variant("invalid"))
		assert_eq(preview.current_variant, "a")
		assert_eq(battle.last_rite_controller, rite)
		assert_eq([rite.phase, rite.seconds_remaining, rite.warning_count, rite.revival_spent], rite_before)
		assert_eq(battle.units.map(func(unit): return unit.global_position), positions)
		assert_eq(battle.units.map(func(unit): return unit.hp), hp)
		assert_eq(battle._get_combat_bounds(), bounds)
		assert_eq(save.snapshot(RunState).state, before)
		rite.stop_rite()
		battle.free()

	var shared := load("res://scripts/battle/authored_backdrop.gd").new() as TextureRect
	add_child_autofree(shared)
	shared.set_arena_id("graveyard")
	var shared_a: Texture2D = shared.texture
	shared.set_arena_id("graveyard", "bone_shepherd")
	assert_null(shared.material)
	assert_true(shared.living_profile_id.is_empty())
	var pasture: Texture2D = shared.texture
	shared.set_arena_id("graveyard", "graveyard_ambush")
	assert_ne(shared.texture, pasture)
	assert_ne(shared.texture, shared_a)
	assert_eq(shared.living_profile_id, "graveyard")
	assert_not_null(shared.material)
	shared.set_arena_id("graveyard")
	assert_eq(shared.texture, shared_a)
	assert_eq(shared.living_profile_id, "graveyard")
	assert_not_null(shared.material)
	shared.set_arena_id("graveyard", "grave_bell")
	var grave_bell_b: Texture2D = shared.texture
	shared.set_arena_id("graveyard", "funeral_procession")
	assert_true(shared.texture.get_image().get_data() != grave_bell_b.get_image().get_data())
	assert_true(shared.living_profile_id.is_empty())
	shared.set_arena_id("last_bell", "last_bell")
	assert_null(shared.procession)
	assert_eq(shared.arena_id, "last_bell")
