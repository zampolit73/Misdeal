extends GutTest
const HUB := preload("res://scenes/dev/qa_hub.tscn")
const SAVE := preload("res://scripts/core/run_save_service.gd")
const MEMORY := preload("res://scripts/memory/memory_profile.gd")
const ARCHIVE := preload("res://scripts/core/wizard_archive.gd")
const LIVING_PROFILE := preload("res://scripts/battle/living_arena_profile.gd")

func after_each() -> void:
	get_tree().paused=false
	var session:=get_tree().root.get_node_or_null("QAHubSession")
	if session!=null: session.free()

func test_complete_catalog_search_archive_and_current_travel() -> void:
	var hub:=HUB.instantiate()
	add_child_autofree(hub)
	await hub.initialized
	await get_tree().process_frame
	var entries: Array=hub.get_entries()
	var live_cards := {}
	var fixed_court := {}
	var ids := {}
	var batch02 := false
	var batch03 := false
	var batch03_locations := 0
	var batch03_outcomes := 0
	for entry in entries:
		assert_false(ids.has(entry.id),entry.id)
		ids[entry.id]=true
		assert_true(ResourceLoader.exists(entry.scene,"PackedScene"),entry.scene)
		if entry.has("card_id") and entry.id=="card:"+str(entry.card_id):
			live_cards[entry.card_id]=true
		if entry.has("court133"):
			fixed_court[entry.id]=true
			assert_eq(entry.card_id,"court_of_the_mute")
			assert_eq(entry.prep,"card")
		if entry.scene.ends_with("travel_batch02_playtest.tscn"): batch02=true
		if entry.scene.ends_with("travel_batch03_playtest.tscn"): batch03=true
		if entry.get("batch") == 3:
			batch03_locations += 1
			batch03_outcomes += int(entry.case_count)
	var actual_ids: Array=live_cards.keys()
	var expected_ids: Array=RunState.CARD_PATHS.keys()
	actual_ids.sort()
	expected_ids.sort()
	assert_eq(actual_ids,expected_ids,"Canonical Act I cards exactly match the registry")
	var fixed_ids: Array=fixed_court.keys()
	fixed_ids.sort()
	assert_eq(fixed_ids,["court133:negative","court133:positive"],"Fixed Court routes are distinct from canonical authored cards")
	assert_true(batch02)
	assert_true(batch03)
	assert_eq(batch03_locations, 10)
	assert_eq(batch03_outcomes, 72)
	for entry in hub.get_visible_entries(): assert_ne(entry.group,"АРХИВ")
	hub._open_act("АКТ I")
	hub._show_group("TRAVEL")
	var act1_travel: Array = hub.get_visible_entries()
	assert_gt(act1_travel.size(),20)
	for entry in act1_travel: assert_eq(entry.act,"I")
	hub._open_act("АКТ II")
	assert_eq(hub.get_visible_entries().size(),24)
	var film_count := 0
	for entry in hub.get_visible_entries(): film_count+=entry.variants.size()
	assert_eq(film_count,63)
	hub._open_act("ВСЕ АКТЫ")
	hub.get_node("Search").text="candle_seller"
	hub._show_group("ВСЁ")
	assert_eq(hub.get_visible_entries().size(),2)
	var matching_card := false
	for entry in hub.get_visible_entries():
		if entry.get("card_id","")=="candle_seller": matching_card=true
	assert_true(matching_card)
	hub.get_node("Search").text="no_matching_scene_123"
	hub._show_group("ВСЁ")
	assert_true(hub.get_node("DetailPanel/LaunchButton").disabled)
	hub.get_node("Categories/LivingArenas").pressed.emit()
	assert_eq(hub.get_node("Search").text, "")
	var living_previews: Array[String] = []
	for entry in hub.get_visible_entries():
		living_previews.append(entry.living_profile)
	assert_eq(living_previews, LIVING_PROFILE.ALL_PROFILES)
	assert_false(hub.get_node("DetailPanel/LaunchButton").disabled)
	hub.get_node("Search").text=""
	hub._show_group("АРХИВ")
	assert_gt(hub.get_visible_entries().size(),50)
	await get_tree().process_frame

func test_exact_qa_route_id_search_selects_only_the_requested_battery() -> void:
	var hub:=HUB.instantiate()
	add_child_autofree(hub)
	await hub.initialized
	await get_tree().process_frame
	hub._open_act("АКТ I")
	hub._show_group("БОЙ")
	var search: LineEdit=hub.get_node("Search")
	for id: String in ["diversity66:battery_damage_135", "DIVERSITY66:BATTERY_DAMAGE_115", "diversity63:battery_original_b"]:
		search.text=id
		search.text_changed.emit(id)
		var rows: Array=hub.get_visible_entries()
		assert_eq(rows.size(),1,id)
		if rows.size()==1:
			assert_eq(rows[0].id,id.to_lower())
			assert_eq(hub.session.hub_selected,id.to_lower())
			assert_true(hub._detail_path.text.begins_with(id.to_lower()+"\n"))
		assert_false(hub.get_node("DetailPanel/LaunchButton").disabled,id)
	search.text="Последняя батарея"
	search.text_changed.emit(search.text)
	assert_true(hub.get_visible_entries().any(func(row: Dictionary): return row.id=="diversity66:battery_damage_135"))
	search.text="diversity66"
	search.text_changed.emit(search.text)
	assert_eq(hub.get_visible_entries().size(),2)
	await get_tree().process_frame


func test_battery_canonical_candidate_preserves_mechanics_and_stays_outside_live_deck() -> void:
	var card:=RunState.get_card("last_battery")
	assert_eq(card.card_id,"last_battery")
	assert_eq(card.tier,1)
	assert_eq(card.art_path,"res://assets/pixel/card_unification_v1/qa_battery/last_battery_candidate.webp")
	var art := preload("res://scripts/ui/card_art_catalog.gd").get_run_card_texture("last_battery")
	assert_not_null(art)
	if art!=null:
		assert_eq(art.resource_path,card.art_path)
		assert_eq(art.get_size(),Vector2(448,274))
	assert_false("last_battery" in RunState.ACT1_CARD_IDS)
	var encounter:=load(card.target_path) as EncounterData
	var baseline:=load("res://resources/encounters/qa_combat_diversity/last_battery.tres") as EncounterData
	assert_eq(encounter.encounter_id,"last_battery")
	for prop: String in ["arena_id","enemy_positions","alternate_enemy_positions","planning_hint","planning_hint_detail"]:
		assert_eq(encounter.get(prop),baseline.get(prop),prop)
	for i in range(3):
		var actual:=load(encounter.enemy_unit_paths[i]) as UnitData
		var expected:=load(baseline.enemy_unit_paths[i]) as UnitData
		assert_ne(actual.resource_path,expected.resource_path)
		for prop: Dictionary in expected.get_property_list():
			if (prop.usage & PROPERTY_USAGE_SCRIPT_VARIABLE)!=0 and prop.name!="unit_name":
				assert_eq(actual.get(prop.name),expected.get(prop.name),prop.name)
	var hub:=HUB.instantiate()
	add_child_autofree(hub)
	await hub.initialized
	await get_tree().process_frame
	var route: Dictionary={}
	for row: Dictionary in hub.get_entries():
		if row.id=="card:last_battery":route=row
	assert_false(route.is_empty())
	if not route.is_empty():
		route.variant=1
		assert_true(hub.session.prepare(route,{"roles":["knight","mage"],"gold":200}))
		assert_eq(RunState.cards_resolved,5)
		assert_eq(RunState.active_card_id,"last_battery")
		assert_eq(RunState.combat_formation_by_card["last_battery"],1)
		assert_true(SceneTransition.last_battery_active())
		assert_false(RunState.remaining_card_ids.has("last_battery"))
		assert_eq(SAVE.shared.read_slot(RunState).state.current_offer_ids,["last_battery","firing_square"])


func test_session_isolates_save_memory_and_restores_original_state_and_services() -> void:
	var previous_save: RefCounted=SAVE.shared
	var previous_memory: RefCounted=MEMORY.shared
	var previous_archive: RefCounted=ARCHIVE.instance()
	var before: Dictionary=SAVE.new().snapshot(RunState).state
	var hub:=HUB.instantiate()
	add_child_autofree(hub)
	await hub.initialized
	await get_tree().process_frame
	var session: Node=get_tree().root.get_node("QAHubSession")
	assert_true(session.available)
	assert_ne(SAVE.shared,previous_save)
	assert_ne(MEMORY.shared,previous_memory)
	assert_ne(ARCHIVE.shared,previous_archive)
	assert_true(ARCHIVE.shared.path.begins_with("user://qa_hub/"))
	assert_true(SAVE.shared.path.begins_with("user://qa_hub/"))
	assert_true(MEMORY.shared.path.begins_with("user://qa_hub/"))
	var card: Dictionary={}
	for entry in hub.get_entries():
		if entry.get("card_id")=="candle_seller": card=entry
	assert_true(session.prepare(card,{"roles":["mage"],"gold":17,"upgrades":true,"recruitment":false}))
	assert_eq(RunState.party_roles,["mage"])
	assert_eq(RunState.gold,17)
	assert_eq(RunState.active_card_id,"candle_seller")
	assert_eq(RunState.get_role_upgrade_count("mage"),1)
	assert_false(RunState.can_recruit_companion("ranger"))
	var archive_before: Dictionary = previous_archive.relics.duplicate(true)
	var relic_catalog: Dictionary = {}
	for entry in hub.get_entries():
		if entry.id == "screen:archive_relics_full": relic_catalog = entry
	assert_false(relic_catalog.is_empty())
	assert_true(session.prepare(relic_catalog, {}))
	assert_eq(ARCHIVE.shared.relics.size(), 25)
	assert_eq(previous_archive.relics, archive_before)
	var fixtures := {}
	for entry in hub.get_entries():
		if entry.get("prep", "") in ["reward_elite", "reward_wager"]:
			fixtures[entry.prep] = entry
	assert_eq(fixtures.size(), 2)
	assert_true(session.prepare(fixtures.reward_elite, {"roles":["knight","ranger","mage"]}))
	assert_eq(RunState.active_card_id, "crypt_guard")
	assert_true(RunState.last_battle_won)
	assert_true(RunState.has_artifact("shieldbond"))
	assert_true(session.prepare(fixtures.reward_wager, {"roles":["knight","mage"]}))
	assert_eq(RunState.active_card_id, "death_wager")
	assert_eq(RunState.pending_wager_artifact_id, "ash_chalice")
	assert_true(RunState.has_artifact("ash_grimoire"))
	assert_eq(previous_archive.relics, archive_before)
	session.free()
	assert_same(SAVE.shared,previous_save)
	assert_same(MEMORY.shared,previous_memory)
	assert_same(ARCHIVE.shared,previous_archive)
	assert_eq(SAVE.new().snapshot(RunState).state,before)


func test_echo_crypt_variants_prepare_only_isolated_history_and_relic_availability() -> void:
	var before: Dictionary = SAVE.new().snapshot(RunState).state
	var hub := HUB.instantiate()
	add_child_autofree(hub)
	await hub.initialized
	await get_tree().process_frame
	var session: Node = hub.session
	hub._open_act("АКТ I")
	hub.get_node("Search").text = "art83"
	hub._show_group("СОБЫТИЯ")
	await get_tree().process_frame
	assert_eq(hub.get_visible_entries().size(), 1)
	var entry: Dictionary = hub.get_visible_entries()[0]
	assert_eq(entry.id, "card:echo_crypt")
	assert_eq(entry.variants.size(), 4)
	assert_eq(hub._variant.item_count, 4)
	assert_eq(hub._variant_label.text, "Состояние склепа (QA):")
	for variant: Dictionary in entry.variants:
		var launch := entry.duplicate(true)
		launch.variant = variant.value
		assert_true(session.prepare(launch, {"roles":["knight"],"gold":200,"upgrades":false}))
		assert_eq(RunState.active_card_id, "echo_crypt")
		assert_eq(RunState.get_event_outcome("moon_seal") == "kept", str(variant.value).ends_with("kept"))
		assert_eq(RunState.get_available_artifact_ids().is_empty(), str(variant.value).begins_with("empty"))
		assert_eq(RunState.get_event_outcome("echo_crypt"), "")
		assert_eq(RunState.gold, 200)
	session.free()
	assert_eq(SAVE.new().snapshot(RunState).state, before)
