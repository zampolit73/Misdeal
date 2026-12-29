extends SceneTree
## Headless runtime route coverage; no screenshots or visual approval claimed.
const HUB := "res://scenes/dev/qa_hub.tscn"
var SAVE: GDScript
var MEMORY: GDScript
var ARCHIVE: GDScript
var checks := 0
var failures := 0

func _initialize() -> void:
	_run.call_deferred()

func _check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("QA Hub: "+message)

func _wait_hub() -> Node:
	for i in range(120):
		await process_frame
		if is_instance_valid(current_scene) and current_scene.scene_file_path==HUB and is_instance_valid(current_scene.session):
			return current_scene
	return null

func _open(session: Node, entry: Dictionary, options: Dictionary) -> Node:
	if not _check_launch(session,entry,options): return null
	for i in range(10):
		await process_frame
		if is_instance_valid(current_scene) and current_scene.scene_file_path==entry.scene:
			await process_frame
			await process_frame
			return current_scene
	_check(false,"scene did not mount: "+entry.id)
	return null

func _check_launch(session: Node, entry: Dictionary, options: Dictionary) -> bool:
	var ok: bool = session.launch_entry(entry,options)
	_check(ok, "launch "+entry.id+": "+session.error_message)
	return ok

func _back(session: Node) -> Node:
	session.return_to_hub()
	var hub := await _wait_hub()
	_check(is_instance_valid(hub),"return from "+session.last_entry.id)
	_check(not paused and SAVE.shared==session.qa_save and MEMORY.shared==session.qa_memory and ARCHIVE.shared==session.qa_archive,"isolated services restored")
	return hub

func _run() -> void:
	ARCHIVE = load("res://scripts/core/wizard_archive.gd")
	MEMORY = load("res://scripts/memory/memory_profile.gd")
	SAVE = load("res://scripts/core/run_save_service.gd")
	var save_before: RefCounted = SAVE.instance()
	var memory_before: RefCounted = MEMORY.instance()
	var archive_before: RefCounted = ARCHIVE.instance()
	var state := root.get_node("RunState")
	var snapshot: Dictionary=SAVE.new().snapshot(state).state
	change_scene_to_file(HUB)
	var hub := await _wait_hub()
	if not is_instance_valid(hub):
		_check(false,"hub startup")
		quit(1)
		return
	var session: Node = hub.session
	var entries: Array = hub.get_entries()
	var options := {"roles":["ranger","knight"],"gold":200,"recruitment":true,"upgrades":false,"facts":true,"seed":713}
	var offers := 0
	var cards := 0
	var battles := 0
	var films := 0
	var screens := 0
	var lookup := {}
	var navigation_only := "--navigation-only" in OS.get_cmdline_user_args()
	var act1_only := "--act1-only" in OS.get_cmdline_user_args()
	for entry: Dictionary in entries:
		lookup[entry.id] = entry
		if entry.get("prep")!="road" or navigation_only or act1_only: continue
		var variants: Array = entry.get("variants",[])
		if variants.is_empty(): variants=[{"value":null}]
		for variant: Dictionary in variants:
			var launch: Dictionary = entry.duplicate(true)
			if variant.value!=null: launch.variant=variant.value
			var fixture_options := options.duplicate()
			if entry.road_mode == "travel":
				fixture_options.gold = 0
				fixture_options.facts = false
			var deck := await _open(session,launch,fixture_options)
			if deck==null: continue
			_check(SAVE.shared.path.is_empty() and MEMORY.shared.path.is_empty() and ARCHIVE.shared.path.is_empty(),"road never writes profiles")
			match entry.road_mode:
				"offer_card":
					_check(deck.phase=="offer" and deck.route.offered[0].id==entry.road_id and deck.screen.has_node("Offer_"+entry.road_id) and deck.route.offered.size()==(1 if entry.road_id=="act2_gart_xiii" else 2),"actual offer card "+entry.road_id)
					offers+=1
				"card":
					_check(deck.phase=="card" and deck.route.active.id==entry.road_id,"live active card "+entry.road_id)
					cards+=1
				"battle":
					_check(deck.phase=="battle" and is_instance_valid(deck.battle) and deck.route.active.id==entry.road_id,"live battle "+entry.road_id)
					battles+=1
				"travel":
					_check(deck.phase=="travel","actual film "+entry.road_id+"/"+str(variant.value))
					var outcome: String = deck.state.get_event_outcome(entry.road_id)
					var expected: String = {"check":"grain_provenance_documented", "wagons":"wagons_hired", "fund":"infirmary_supplied"}.get(str(variant.value), str(variant.value)) if entry.road_id in ["act2_grain_ledger","act2_river_healer"] else str(variant.value)
					_check(outcome == expected, "committed isolated outcome "+entry.road_id+"/"+str(variant.value))
					var film_matches := false
					for child in deck.screen.get_children():
						if "stage" in child and is_instance_valid(child.stage):
							film_matches = child.stage.action == outcome and child.stage.event_id == entry.road_id
					_check(film_matches, "cinematic stage (not legacy fallback) "+entry.road_id+"/"+str(variant.value))
					films+=1
				"fate4", "fate12", "squad", "archive", "memory", "inspect":
					_check(deck.phase=="offer" and deck.has_table_modal(),"direct modal "+entry.road_mode)
					screens+=1
				"battle_win", "battle_loss":
					_check(deck.phase=="battle" and deck.battle.battle_finished,"forced battle result")
					screens+=1
				"table": _check(deck.phase=="offer","direct road table")
				"epilogue": _check(deck.phase=="epilogue","direct epilogue")
				_: _check(deck.phase=="done","direct ending "+entry.road_mode)
			hub=await _back(session)
			if not is_instance_valid(hub):
				quit(1)
				return
	if not navigation_only and not act1_only:
		_check(offers==46 and cards==46 and battles==22 and films==63, "all 46 II offers/cards, 22 battles, 63 films")
	if not navigation_only:
		# Count canonical authored cards by stable ID, not the number of QA routes that reuse a card.
		_check(lookup.has("card:bone_ritual") and lookup.has("combat22:bone_ritual") and lookup.has("combat23:bone_ritual") and lookup.has("combat24:bone_ritual") and lookup.has("combat25:bone_ritual"), "all Bone Ritual routes registered")
		var act1_cards := {}
		var court_replays := {}
		var act1_travel := 0
		var trio := {"roles":["knight","ranger","mage"],"gold":200,"upgrades":true}
		for entry: Dictionary in entries:
			if entry.act!="I" or (entry.prep!="card" and entry.group!="TRAVEL"): continue
			var launch: Dictionary = entry.duplicate(true)
			if launch.has("variants"): launch.variant=launch.variants.back().value
			var scene := await _open(session,launch,trio)
			if scene==null: continue
			if entry.id in ["card:bone_ritual", "combat22:bone_ritual", "combat23:bone_ritual", "combat24:bone_ritual", "combat25:bone_ritual"]:
				var staged: bool = scene.units_layer.has_node("RitualStage")
				_check(state.active_card_id == "bone_ritual" and staged == (entry.id != "card:bone_ritual"), "Bone Ritual stage isolation " + entry.id)
				if staged:
					_check(scene.units_layer.get_node("RitualStage").impact_enabled == (entry.id != "combat22:bone_ritual"), "Enemy contact feedback isolation " + entry.id)
				for unit: BattleUnit in scene.units:
					var expected: bool = entry.id in ["combat24:bone_ritual", "combat25:bone_ritual"] and unit.team == 0 and unit.visual_role in ["mage", "ranger"]
					_check(unit.ritual_ranged_poses == expected, "Ranged poses " + entry.id + "/" + unit.visual_role)
					var knight: bool = entry.id == "combat25:bone_ritual" and unit.team == 0 and unit.visual_role == "knight"
					_check(unit.ritual_knight_poses == knight, "Knight poses " + entry.id + "/" + unit.visual_role)
			if entry.id == "art84:grave_bell_arena":
				var preview := scene.get_node_or_null("GraveBellArenaArtPreview")
				_check(state.active_card_id == "grave_bell" and is_instance_valid(preview), "Grave Bell candidates mount in actual encounter")
				if is_instance_valid(preview):
					_check(preview.current_variant == "a" and scene.battle_backdrop.texture == preview.original, "Selected A starts original")
					var before: Dictionary = SAVE.new().snapshot(state).state
					var positions: Array = scene.units.map(func(unit): return unit.global_position)
					var key := InputEventKey.new()
					key.keycode = KEY_G
					key.pressed = true
					for variant in ["b", "c", "a"]:
						root.push_input(key)
						await process_frame
						var expected: Texture2D = preview.original if variant == "a" else preview.candidates[variant]
						_check(preview.current_variant == variant and scene.battle_backdrop.texture == expected, "Grave Bell G selects " + variant)
						_check((scene.battle_backdrop.material != null) == (variant == "a"), "Grave Bell correct mask " + variant)
						_check((scene.battle_backdrop.grave_bell != null) == (variant == "b"), "Grave Bell rig only on B")
					_check(SAVE.new().snapshot(state).state == before and scene.units.map(func(unit): return unit.global_position) == positions, "Grave Bell A/B/C keeps state and positions")
			elif entry.id == "art85:funeral_procession_arena":
				var preview := scene.get_node_or_null("FuneralProcessionArenaArtPreview")
				_check(state.active_card_id == "funeral_procession" and is_instance_valid(preview), "Funeral Procession candidates mount in actual encounter")
				if is_instance_valid(preview):
					_check(preview.current_variant == "a" and scene.battle_backdrop.texture == preview.original, "Selected A starts original")
					var rite = scene.last_rite_controller
					_check(is_instance_valid(rite) and rite.bearers.size() == 2, "Funeral Procession uses actual Last Rite controller")
					var before: Dictionary = SAVE.new().snapshot(state).state
					var positions: Array = scene.units.map(func(unit): return unit.global_position)
					var key := InputEventKey.new()
					key.keycode = KEY_G
					key.pressed = true
					for variant in ["b", "c", "a"]:
						root.push_input(key)
						await process_frame
						var expected: Texture2D = preview.original if variant == "a" else preview.candidates[variant]
						_check(preview.current_variant == variant and scene.battle_backdrop.texture == expected, "Funeral Procession G selects " + variant)
						_check((scene.battle_backdrop.material != null) == (variant == "a"), "Funeral Procession correct mask " + variant)
						_check((scene.battle_backdrop.procession != null) == (variant == "b"), "Cathedral motion only on B " + variant)
					_check(SAVE.new().snapshot(state).state == before and scene.units.map(func(unit): return unit.global_position) == positions and scene.last_rite_controller == rite, "Funeral Procession A/B/C keeps state and positions")
			elif entry.id == "art8:lab_arena":
				var preview := scene.get_node_or_null("LabArenaArtPreview")
				_check(state.active_card_id == "defiled_laboratory" and is_instance_valid(preview), "Lab candidate mounts in actual D152 battle")
				if is_instance_valid(preview):
					_check(preview.showing_candidate and scene.battle_backdrop.texture == preview.candidate, "Lab QA starts with B")
					var before: Dictionary = SAVE.new().snapshot(state).state
					var key := InputEventKey.new()
					key.keycode = KEY_G
					key.pressed = true
					root.push_input(key)
					await process_frame
					_check(not preview.showing_candidate and scene.battle_backdrop.texture == preview.original, "G restores A")
					root.push_input(key)
					await process_frame
					_check(preview.showing_candidate and scene.battle_backdrop.texture == preview.candidate, "G reopens B")
					_check(SAVE.new().snapshot(state).state == before, "Lab A/B does not mutate RunState")
			elif entry.has("court133"):
				# These two real routes deliberately re-use the ordinary Court card.
				await process_frame
				var fixture := scene.get_node_or_null("CourtRedirect133Fixture")
				_check(state.active_card_id=="court_of_the_mute" and is_instance_valid(fixture),"Court fixed replay mounted "+entry.id)
				if is_instance_valid(fixture):
					_check(fixture.case_id==entry.court133 and scene.combat_plan_controller.editable() and not scene.combat_started,"Court real fixed pre-fight "+entry.id)
				_check(not court_replays.has(entry.id),"unique fixed replay "+entry.id)
				court_replays[entry.id]=true
			elif entry.prep=="card":
				_check(state.active_card_id==entry.card_id,"Act I active card "+entry.card_id)
				if entry.card_id == "defiled_laboratory":
					_check(scene.get_node_or_null("LabArenaArtPreview") == null and scene.battle_backdrop.living_profile_id.is_empty(), "Normal lab uses static B without QA preview")
					var expected := Image.new()
					_check(expected.load_webp_from_buffer(FileAccess.get_file_as_bytes(scene.battle_backdrop.LABORATORY_PLATE_PATH)) == OK and scene.battle_backdrop.texture.get_image().get_data() == expected.get_data(), "Normal lab uses exact approved B pixels")
				if entry.card_id == "grave_bell":
					_check(scene.get_node_or_null("GraveBellArenaArtPreview") == null and scene.battle_backdrop.living_profile_id.is_empty() and scene.battle_backdrop.grave_bell != null, "Ordinary Grave Bell mounts the suspended bell without the shared graveyard mask")
					var grave_bell_expected := Image.new()
					_check(grave_bell_expected.load_webp_from_buffer(FileAccess.get_file_as_bytes(scene.battle_backdrop.GRAVE_BELL_PLATE_PATH)) == OK and scene.battle_backdrop.texture.get_image().get_data() == grave_bell_expected.get_data(), "Ordinary Grave Bell uses exact selected B pixels")
				if entry.card_id == "funeral_procession":
					_check(scene.get_node_or_null("FuneralProcessionArenaArtPreview") == null and scene.battle_backdrop.living_profile_id.is_empty() and scene.battle_backdrop.material == null and is_instance_valid(scene.battle_backdrop.procession), "Ordinary Funeral Procession uses B with local motion and no old mask")
					var funeral_expected := Image.new()
					_check(funeral_expected.load_webp_from_buffer(FileAccess.get_file_as_bytes(scene.battle_backdrop.FUNERAL_PROCESSION_PLATE_PATH)) == OK and scene.battle_backdrop.texture.get_image().get_data() == funeral_expected.get_data(), "Ordinary Funeral Procession uses exact selected B pixels")
				if entry.card_id == "echo_crypt":
					_check(launch.variant == "empty_kept" and state.get_event_outcome("moon_seal") == "kept" and state.get_available_artifact_ids().is_empty(), "Echo QA variant prepares actual isolated state")
					var art := load("res://scripts/ui/approved_event_choice_art.gd") as Script
					_check(scene.choice_art_a.texture == art.get_contextual_action_texture("echo_crypt", "empty_kept"), "Echo QA uses actual empty-kept contextual art")
				if entry.id=="card:"+str(entry.card_id):
					_check(not act1_cards.has(entry.card_id),"unique canonical Act I card "+entry.card_id)
					act1_cards[entry.card_id]=true
			elif entry.has("variants"):
				_check(scene.local_case==launch.variant and scene.view.available,"Act I exact last outcome "+entry.id)
				act1_travel+=1
			elif entry.scene.ends_with("travel_forge_v5_preview.tscn"):
				_check(is_instance_valid(scene.stage),"Act I forge preview")
				act1_travel+=1
			else:
				_check(is_instance_valid(scene.view) and scene.view.available,"Act I travel "+entry.id)
				act1_travel+=1
			hub=await _back(session)
			if not is_instance_valid(hub):
				quit(1)
				return
		var actual_ids: Array=act1_cards.keys()
		var expected_ids: Array=state.CARD_PATHS.keys()
		actual_ids.sort()
		expected_ids.sort()
		_check(actual_ids==expected_ids,"all canonical Act I cards, exact registry IDs")
		var replay_ids: Array=court_replays.keys()
		replay_ids.sort()
		_check(replay_ids==["court133:negative","court133:positive"],"both distinct Court replay routes")
		print("QA_HUB_ACT1: %d live cards, %d Travel routes, %d fixed Court replays" % [act1_cards.size(),act1_travel,court_replays.size()])
	# Actual UI selection, variants and next/replay/return.
	hub._open_act("АКТ II")
	hub._open_group("TRAVEL")
	_check(hub.get_visible_entries().size()==24,"act filter")
	hub.get_node("Search").text="act2_southern_ruts"
	hub._show_group("TRAVEL")
	_check(hub.get_visible_entries().size()==1,"search by id")
	var picker: OptionButton=hub.get_node("DetailPanel/Variant")
	picker.select(1)
	hub._launch_selected()
	await process_frame
	await process_frame
	_check(current_scene.phase=="travel" and session.last_entry.variant=="wheel","selected variant launched")
	session.replay()
	for i in range(8): await process_frame
	_check(current_scene.phase=="travel" and session.last_entry.variant=="wheel","F9 repeats exact variant")
	hub=await _back(session)
	_check(session.hub_variant=="wheel","variant restored")
	hub.get_node("Search").text=""
	hub._show_group("TRAVEL")
	hub._launch_selected()
	for i in range(8): await process_frame
	var old: String=session.last_entry.id
	var next := InputEventKey.new()
	next.keycode=KEY_F8
	next.pressed=true
	root.push_input(next)
	for i in range(12): await process_frame
	_check(session.last_entry.id!=old and current_scene.phase=="travel","next route")
	hub=await _back(session)
	# Shared direct screens and actual production handoff from QA-only victory.
	for id in ["screen:archive_achievements","screen:last_deal","screen:battle_win","screen:gateway","screen:road_landing","screen:road_last_deal","screen:table_inspect","screen:table_pause"]:
		var screen := await _open(session,lookup[id],options)
		if screen==null:continue
		if id=="screen:gateway":
			_check(is_instance_valid(screen.comic),"production gateway opens with QA snapshot")
			_check(SAVE.shared.path.begins_with(session.sandbox),"gateway writes only QA save")
		elif id=="screen:road_landing" or id=="screen:road_last_deal":
			_check(is_instance_valid(screen.deck),"live campaign deck")
			_check(SAVE.shared.read_slot(state).version==4,"valid QA campaign checkpoint")
			if id=="screen:road_last_deal":
				_check(screen.deck.phase=="battle" and screen.deck.campaign_battle_phase=="last_deal" and screen.deck.battle.last_deal_accept_button.visible,"real II Last Deal")
			else:
				_check(screen.deck.phase=="offer","direct campaign table")
		elif id in ["screen:table_inspect","screen:table_pause"]:
			for i in range(260):
				await process_frame
				if screen.has_table_modal() or paused: break
			_check(screen.has_table_modal() if id=="screen:table_inspect" else paused, "direct table modal: "+id)
		elif id=="screen:archive_achievements":
			_check(screen._challenges.is_collection_open(),"direct achievement collection")
		else: _check(screen.battle_finished,"direct result")
		hub=await _back(session)
	# A blocked adjacent fixture returns safely instead of corrupting the
	# previous open route. Knight cannot open the Ranger-only Jack event.
	var blocked: Dictionary = lookup["card:jack"]
	var start: Dictionary = lookup["card:candle_seller"]
	session.navigation_rows=[start,blocked]
	var knight := {"roles":["knight"],"gold":200}
	var current := await _open(session,start,knight)
	if is_instance_valid(current):
		session.step_route(1)
		hub=await _wait_hub()
		_check(is_instance_valid(hub) and not session.error_message.is_empty(),"blocked next returns to hub")
	session.free()
	_check(SAVE.shared==save_before and MEMORY.shared==memory_before and ARCHIVE.shared==archive_before,"original services restored")
	_check(SAVE.new().snapshot(state).state==snapshot,"original RunState restored")
	print("QA_HUB_ROUTES: %d/%d checks; %d offers, %d cards, %d battle layouts, %d film outcomes, %d direct screens" % [checks-failures,checks,offers,cards,battles,films,screens])
	# Let the audio thread release the last UI playback before engine teardown.
	# Fixed-fps frames alone do not advance the real audio mix clock.
	for i in 20:
		OS.delay_msec(10)
		await process_frame
	quit(1 if failures else 0)
