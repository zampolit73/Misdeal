extends CanvasLayer
## Exists only after launching the developer hub. No project autoload or player-menu changes.
const HUB := "res://scenes/dev/qa_hub.tscn"
const SAVE := preload("res://scripts/core/run_save_service.gd")
const MEMORY := preload("res://scripts/memory/memory_profile.gd")
const ARCHIVE := preload("res://scripts/core/wizard_archive.gd")
const DS3 := preload("res://scripts/ui/misdeal_ds3.gd")
var original_save: RefCounted
var original_memory: RefCounted
var original_archive: RefCounted
var qa_save: RefCounted
var qa_memory: RefCounted
var qa_archive: RefCounted
var original_state: Dictionary = {}
var original_plan_drafts: Dictionary = {}
var original_feedback: Variant = null
var had_feedback := false
var state: Node
var sandbox := ""
var last_entry: Dictionary = {}
var last_options: Dictionary = {}
# Remember the editable user settings across fixed Court entries and F9/F10.
var hub_ordinary_options: Dictionary = {}
var hub_group := "ВСЁ"
var hub_act := "ВСЕ АКТЫ"
var hub_variant: Variant = null
var navigation_rows: Array = []
var hub_query := ""
var hub_selected := ""
var navigating := false
var launch_serial := 0
var panel: HBoxContainer
var hidden_panel := false
var error_message := ""
var available := false
var armory_profile: RefCounted
var kennels_profile: RefCounted

func kennels_campaign_active() -> bool:
	return kennels_profile != null and kennels_profile.owns_profile()

func persistent_campaign_active() -> bool:
	return armory_campaign_active() or kennels_campaign_active()

func kennels_trial_matches() -> bool:
	return kennels_campaign_active() and kennels_profile.matches_battle(state)

func kennels_trial_card(card_id: String) -> RunCardData:
	return kennels_profile.card if kennels_campaign_active() and not kennels_profile.registered and card_id == kennels_profile.CARD_ID else null

func kennels_trial_art(card_id: String) -> Texture2D:
	return kennels_profile.art if kennels_campaign_active() and not kennels_profile.registered and card_id == kennels_profile.CARD_ID else null

func armory_campaign_active() -> bool:
	return armory_profile != null and armory_profile.owns_profile()

func armory_trial_matches() -> bool:
	return armory_campaign_active() and armory_profile.matches_battle(state)

func armory_trial_card(card_id: String) -> RunCardData:
	return armory_profile.card if armory_campaign_active() and not armory_profile.registered and card_id == armory_profile.CARD_ID else null

func armory_trial_art(card_id: String) -> Texture2D:
	return armory_profile.art if armory_campaign_active() and not armory_profile.registered and card_id == armory_profile.CARD_ID else null

static func ensure(owner: Node) -> Node:
	var existing := owner.get_tree().root.get_node_or_null("QAHubSession")
	if existing!=null: return existing
	var session := load("res://scripts/dev/qa_hub_session.gd").new() as CanvasLayer
	session.name="QAHubSession"
	owner.get_tree().root.add_child(session)
	return session

func _ready() -> void:
	process_mode=Node.PROCESS_MODE_ALWAYS
	layer=300
	state=get_node_or_null("/root/RunState")
	if state==null:
		state=load("res://scripts/core/run_state.gd").new()
		state.name="RunState"
		get_tree().root.add_child(state)
	for key in SAVE.FIELDS:
		var value: Variant=state.get(key)
		original_state[key]=value.duplicate(true) if value is Array or value is Dictionary else value
	original_plan_drafts = state.get_meta("battle_plan_drafts", {}).duplicate(true)
	had_feedback=state.has_meta("build_feedback")
	if had_feedback: original_feedback=state.get_meta("build_feedback")
	original_save=SAVE.shared
	original_memory=MEMORY.shared
	original_archive=ARCHIVE.instance()
	sandbox="user://qa_hub/session_%s_%s" % [OS.get_process_id(),Time.get_ticks_usec()]
	if DirAccess.make_dir_recursive_absolute(sandbox)!=OK:
		error_message="Не удалось создать отдельную папку QA-сохранений."
		return
	qa_save=SAVE.new()
	qa_memory=MEMORY.new()
	qa_archive=ARCHIVE.new()
	_use_profile(false)
	available=true
	var holder := Control.new()
	holder.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	holder.mouse_filter=Control.MOUSE_FILTER_IGNORE
	add_child(holder)
	panel=HBoxContainer.new()
	panel.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	panel.position=Vector2(-530,-42)
	panel.size=Vector2(518,32)
	holder.add_child(panel)
	for row in [["← F7",step_route.bind(-1)],["F8 →",step_route.bind(1)],["ПОВТОР · F9",replay],["В ХАБ · F10",return_to_hub]]:
		var button := Button.new()
		button.text=row[0]
		button.custom_minimum_size=Vector2(92 if row[0] in ["← F7","F8 →"] else 150,30)
		button.add_theme_font_size_override("font_size",12)
		button.tooltip_text="F7/F8 — соседняя проверка; F9 — повтор; F10 — хаб; F11 — скрыть панель."
		DS3.apply_action(button,false)
		button.pressed.connect(row[1])
		panel.add_child(button)

func _process(_delta: float) -> void:
	if panel!=null:
		var scene := get_tree().current_scene
		panel.visible = not hidden_panel and scene != null and scene.scene_file_path != HUB
		if panel.visible:
			panel.get_child(0).disabled = not _can_step(-1)
			panel.get_child(1).disabled = not _can_step(1)
		if panel.visible and scene.has_method("qa_toolbar_visible"):
			panel.visible = scene.qa_toolbar_visible()
		# Battle surfaces own their full viewport, including preparation,
		# classic controls, order editor and result. F7–F11 still work.
		if panel.visible:
			for node in get_tree().get_nodes_in_group("qa_toolbar_blocker"):
				if node is Control and node.is_visible_in_tree() and (node == scene or scene.is_ancestor_of(node)):
					panel.hide()
					break

func _can_step(direction: int) -> bool:
	for i in range(navigation_rows.size()):
		if navigation_rows[i].id==last_entry.get("id",""):
			return i+direction>=0 and i+direction<navigation_rows.size()
	return false

func _input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo: return
	match event.keycode:
		KEY_F7, KEY_F8:
			if get_tree().current_scene != null and get_tree().current_scene.scene_file_path != HUB:
				get_viewport().set_input_as_handled()
				step_route(-1 if event.keycode==KEY_F7 else 1)
		KEY_F10:
			get_viewport().set_input_as_handled()
			return_to_hub()
		KEY_F9:
			get_viewport().set_input_as_handled()
			replay()
		KEY_F11:
			get_viewport().set_input_as_handled()
			hidden_panel=not hidden_panel

func _use_profile(isolated: bool) -> void:
	armory_profile = null
	kennels_profile = null
	# F6 Act II tools historically require empty paths. Use dedicated QA
	# objects in either mode, never the previously bound player services.
	SAVE.shared = qa_save
	MEMORY.shared = qa_memory
	ARCHIVE.shared = qa_archive
	qa_save.path = "" if isolated else sandbox+"/current_run.json"
	qa_memory.path = "" if isolated else sandbox+"/memory_glass.json"
	qa_archive.path = "" if isolated else sandbox+"/wizard_archive.json"
	var notice := get_tree().root.get_node_or_null("AchievementNotice")
	if notice != null:
		notice.bind_archive(qa_archive)

func prepare(entry: Dictionary, options: Dictionary) -> bool:
	error_message=""
	if not available: return false
	_use_profile(bool(entry.get("isolated", false)))
	if entry.has("kennels_campaign_slot"):
		kennels_profile = load("res://scripts/dev/kennels_campaign_profile.gd").new()
		if not kennels_profile.prepare(state,entry,options):
			error_message = kennels_profile.error
			_use_profile(false)
			return false
		var notice := get_tree().root.get_node_or_null("AchievementNotice")
		if notice != null:
			notice.bind_archive(kennels_profile.archive)
		return true
	if entry.has("armory_campaign_slot"):
		armory_profile = load("res://scripts/dev/armory_campaign_profile.gd").new()
		if not armory_profile.prepare(state,entry,options):
			error_message = armory_profile.error
			_use_profile(false)
			return false
		var notice := get_tree().root.get_node_or_null("AchievementNotice")
		if notice != null:
			notice.bind_archive(armory_profile.archive)
		return true
	qa_save.loading=false
	qa_save.resume_phase=""
	qa_save.last_written_campaign.clear()
	# Isolated legacy launchers may maintain their own RunState fixture.
	# Always clear stale active cards before entering a different check.
	var prep: String=entry.get("prep","")
	if prep=="relic_catalog":
		# Only the sandbox profile is populated; never open the player collection.
		for id: String in state.ARTIFACT_PATHS:
			qa_archive.relics[id]=true
		return true
	if prep.is_empty():
		if bool(entry.get("isolated",false)): state.reset_run()
		return true
	# Preparing a fresh fixture must not inherit a previous QA v4 slot.
	# Preserve the slot only for unprepared routes (main menu / Continue).
	if qa_save.path == sandbox+"/current_run.json":
		for suffix in ["", ".bak", ".tmp"]:
			var file: String = qa_save.path+suffix
			if FileAccess.file_exists(file) and DirAccess.remove_absolute(file)!=OK:
				error_message="Не удалось очистить контрольное QA-сохранение."
				return false
	var roles: Array=options.get("roles",["knight","ranger","mage"])
	state.reset_run()
	if roles.is_empty() or not state.choose_protagonist(roles[0]): return false
	for role in roles.slice(1): state.recruit_companion(role,"QA Hub")
	if not bool(options.get("recruitment",true)):
		for role in ["knight","ranger","mage"]:
			if role not in roles: state.lose_companion(role,"QA Hub: вариант без найма")
	state.gold=int(options.get("gold",200))
	if bool(options.get("upgrades",false)):
		for role in roles:
			var id: String=state.get_next_available_hero_upgrade_id(role)
			if not id.is_empty(): state.add_hero_upgrade(id)
	state.wizard_wager_slots.clear()
	state.wizard_mark_slots.clear()
	state.wizard_meddling_slots.clear()
	state.fate_spread_last_milestone_shown=12
	if prep=="graveyard":
		state.select_encounter("res://resources/encounters/graveyard_ambush.tres")
		state.active_card_id="graveyard_ambush"
	if prep=="gateway":
		return _prepare_gateway()
	if prep.begins_with("reward_"):
		state.active_card_id="bone_patrol"
		state.last_battle_won=true
		if prep in ["reward_loot", "reward_elite", "reward_wager"]:
			state.claimed_upgrade_tiers.assign([0,1,2])
		if prep=="reward_elite":
			state.active_card_id="crypt_guard"
			if state.party_roles.has("knight") and state.get_party_size() > 1:
				state.add_artifact("shieldbond")
		if prep=="reward_wager":
			state.active_card_id="death_wager"
			if state.party_roles.has("mage"):
				state.add_artifact("ash_grimoire")
				state.pending_wager_artifact_id="ash_chalice"
			elif state.party_roles.has("ranger"):
				state.add_artifact("blind_quiver")
				state.pending_wager_artifact_id="watchful_eye"
			else:
				state.pending_wager_artifact_id="vanguard_spurs"
	if prep.begins_with("fate"):
		state.cards_resolved=4 if prep=="fate4" else 12
		state.resolved_card_ids.assign(state.ACT1_CARD_IDS.slice(0,state.cards_resolved))
	if prep.begins_with("end_"):
		state.cards_resolved=12
		state.boss_defeated=prep=="end_win"
		state.run_failed=prep=="end_loss"
		state.run_end_reason="Проверка итогового экрана в QA Hub."
	if prep in ["battery_registered_table","battery_registered_card"]:
		# Explicit synthetic checkpoint, not a natural route; never touch player files.
		var variant:=int(entry.get("variant",0))
		if variant not in [0,1,2,3] or not OS.is_debug_build(): return false
		var history := ["lost_purse","bone_patrol","candle_seller","ash_rest","graveyard_ambush","bone_crush"]
		state.cards_resolved=5+(variant>>1)
		for previous: String in history.slice(0,state.cards_resolved):
			state.remaining_card_ids.erase(previous)
			state.resolved_card_ids.append(previous)
			state.fate_choice_history.append({"chosen":previous,"rejected":""})
		state.remaining_card_ids.append("last_battery")
		state.current_offer_ids.assign(["last_battery","firing_square"])
		state.combat_formation_by_card["last_battery"]=variant%2
		if not qa_save.write_slot(state,SAVE.TABLE): return false
		return state.choose_card("last_battery") if prep=="battery_registered_card" else true
	if prep=="card":
		var id: String=entry.card_id
		var card: Resource=state.get_card(id)
		state.cards_resolved=12 if id=="bone_warden" else (2 if id in ["cursed_armory","cursed_kennels"] else int(card.tier)*4)
		state.current_offer_ids.assign([id,"whispering_well" if id=="bone_patrol" else "bone_patrol"])
		if not state.choose_card(id):
			error_message="Карта недоступна при этом составе. Для Джека нужен Следопыт."
			return false
		if id == "echo_crypt":
			# Pre-entry QA-only history; never resolve an action or pick a relic.
			var variant := str(entry.get("variant", "relic_forced"))
			if variant in ["relic_kept", "empty_kept"]:
				state.set_event_outcome("moon_seal", "kept")
			if variant in ["empty_plain", "empty_kept"]:
				state.artifact_ids.assign(state.ARTIFACT_PATHS.keys())
	return true

func launch_entry(entry: Dictionary, options: Dictionary) -> bool:
	if navigating or not available: return false
	if not ResourceLoader.exists(str(entry.scene),"PackedScene"): return false
	if entry.has("court133"):
		var fixture: Script = load("res://scripts/dev/court_redirect133_fixture.gd")
		if not fixture.get_script_constant_map().CASES.has(str(entry.court133)):
			return false
		if hub_ordinary_options.is_empty():
			hub_ordinary_options=options.duplicate(true)
		options=fixture.fixed_options(options)
		seed(int(options.seed))
	if not prepare(entry,options): return false
	last_entry=entry.duplicate(true)
	last_options=options.duplicate(true)
	if entry.has("id"):
		hub_selected=entry.id
		hub_variant=entry.get("variant")
	get_tree().paused=false
	launch_serial += 1
	var result := get_tree().change_scene_to_file(entry.scene)
	if result != OK:
		error_message = "Не удалось открыть сцену."
		return false
	if not str(entry.get("post","")).is_empty():
		_after_launch.call_deferred(str(entry.post),launch_serial)
	return true

func _prepare_gateway() -> bool:
	# Explicit QA completion fixture, not a read of the user's completed slot.
	if not state.party_roles.has("mage"):
		state.lose_companion("mage", "QA Hub")
		state.set_event_outcome("whispering_well", "leave_lost")
	state.resolve_whispering_well()
	for id in ["whispering_well","moon_seal","bone_patrol","graveyard_ambush","ash_rest","rattling_bridge","lost_purse","bone_crush","black_altar","chained_prisoner","iron_wall","last_bell","bone_warden"]:
		state.active_card_id=id
		state.last_battle_won=true
		state.complete_active_card()
		state.camp_stop.clear()
	if not qa_save.write_slot(state):
		error_message=qa_save.error_message
		return false
	return true

func _after_launch(action: String, serial: int) -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	if action == "court_redirect133":
		await get_tree().process_frame
	var scene := get_tree().current_scene
	if serial!=launch_serial or not is_instance_valid(scene) or scene.scene_file_path != last_entry.scene:
		return
	if action == "court_redirect133":
		var fixture := load("res://scripts/dev/court_redirect133_fixture.gd").new() as Node
		fixture.name="CourtRedirect133Fixture"
		if fixture.setup(scene as Control, str(last_entry.court133)):
			scene.add_child(fixture)
		else:
			fixture.free()
			error_message="Не удалось подготовить контрольный бой Суда 13.3."
			push_warning(error_message)
			return_to_hub()
		return
	if action == "grave_bell_arena_art":
		var preview := load("res://scripts/dev/grave_bell_arena_art_preview.gd").new() as Node
		preview.name = "GraveBellArenaArtPreview"
		if preview.setup(scene, str(last_entry.get("variant", "b"))):
			scene.add_child(preview)
		else:
			preview.free()
			error_message = "Не удалось загрузить варианты оформления Могильного звона."
			push_warning(error_message)
		return
	if action == "funeral_procession_arena_art":
		var preview := load("res://scripts/dev/funeral_procession_arena_art_preview.gd").new() as Node
		preview.name = "FuneralProcessionArenaArtPreview"
		if preview.setup(scene, str(last_entry.get("variant", "b"))):
			scene.add_child(preview)
		else:
			preview.free()
			error_message = "Не удалось загрузить варианты оформления Погребальной процессии."
			push_warning(error_message)
		return
	if action == "lab_arena_art":
		var preview := load("res://scripts/dev/lab_arena_art_preview.gd").new() as Node
		preview.name = "LabArenaArtPreview"
		if preview.setup(scene):
			scene.add_child(preview)
		else:
			preview.free()
			error_message = "Не удалось загрузить кандидат оформления лаборатории."
			push_warning(error_message)
		return
	if action in ["road_landing","road_last_deal"]:
		scene.route_seed=int(last_options.get("seed",713))
		scene.comic.playing=false
		scene.comic.set_frame(4)
		if not scene.continue_to_road():
			error_message="Не удалось открыть контрольную кампанию: "+qa_save.error_message
			return
		if action=="road_landing": return
		var deck: Control=scene.deck
		if not deck.choose_card(deck.route.offered[0].id): return
		for option: Dictionary in deck.route.options(state):
			if option.enabled:
				if not deck.choose_event(option.id): return
				break
		if deck.phase=="travel": deck._show_offers()
		if deck.phase!="offer" or not deck.choose_card(deck.route.offered[0].id): return
		deck.start_battle()
		if is_instance_valid(deck.battle): deck.battle._finish_battle(false)
	elif action.begins_with("archive_"):
		var tab := int(action.trim_prefix("archive_"))
		scene._show_tab(0 if tab==5 else mini(tab,3))
		if tab==4: scene._challenges.open_collection()
		if tab==5: scene._reliquary._show_page(1)
	elif action == "loss" or action == "win":
		scene._finish_battle(action == "win")
	elif action == "pause" or action == "inspect":
		# Wait for the real table's deal animation before opening a modal.
		for i in range(240):
			if serial!=launch_serial or not is_instance_valid(scene) or scene != get_tree().current_scene or navigating: return
			if scene.can_open_table_modal(): break
			await get_tree().process_frame
		if scene != get_tree().current_scene: return
		if action == "pause":
			var run_menu := get_tree().root.get_node_or_null("RunMenu")
			if run_menu != null: run_menu.open_menu()
		else:
			for button in scene.offer_buttons:
				if button is Button and button.visible:
					scene._on_offer_inspect_requested(button)
					if scene.has_table_modal(): break

func step_route(direction: int) -> void:
	if navigating or navigation_rows.is_empty() or last_entry.is_empty(): return
	var index := -1
	for i in range(navigation_rows.size()):
		if navigation_rows[i].id == last_entry.id:
			index=i
			break
	if index < 0: return
	var target := index + direction
	if target < 0 or target >= navigation_rows.size(): return
	navigating=true
	if not await _settle_transition():
		navigating=false
		return
	var entry: Dictionary = navigation_rows[target].duplicate(true)
	navigating=false
	hub_selected=entry.id
	hub_variant=entry.get("variant")
	var options: Dictionary=last_options
	if last_entry.has("court133") and not entry.has("court133") and not hub_ordinary_options.is_empty():
		options=hub_ordinary_options.duplicate(true)
		hub_ordinary_options.clear()
	if not launch_entry(entry,options):
		# A blocked scenario (e.g. Jack without Ranger) may have reset the
		# test RunState. Never continue the previous scene with that fixture.
		_use_profile(false)
		launch_serial+=1
		get_tree().change_scene_to_file(HUB)

func _settle_transition() -> bool:
	var run_menu := get_tree().root.get_node_or_null("RunMenu")
	if run_menu!=null and run_menu.has_method("close_menu"): run_menu.close_menu()
	get_tree().paused=false
	# Let newly opened previews flush their deferred _ready work before removal.
	await get_tree().process_frame
	var travel := get_tree().root.get_node_or_null("TravelTransition")
	if travel!=null and travel.has_method("finish"): travel.finish()
	var deadline := Time.get_ticks_msec()+10000
	while Time.get_ticks_msec()<deadline:
		var transition := get_tree().root.get_node_or_null("SceneTransition")
		var busy: bool=transition!=null and bool(transition.get("_busy"))
		if not busy and not get_tree().root.has_node("TravelTransition"): return true
		await get_tree().process_frame
	error_message="Переход ещё не завершился. Повторите F10 через несколько секунд."
	return false

func return_to_hub() -> void:
	if navigating or (get_tree().current_scene != null and get_tree().current_scene.scene_file_path == HUB): return
	navigating=true
	if await _settle_transition():
		launch_serial+=1
		_use_profile(false)
		get_tree().change_scene_to_file(HUB)
	navigating=false

func replay() -> void:
	var scene := get_tree().current_scene
	var has_scene_replay := is_instance_valid(scene) and scene.has_method("replay_qa_battle") and not last_entry.has("court133")
	if navigating or (last_entry.is_empty() and not has_scene_replay): return
	navigating=true
	if not await _settle_transition():
		navigating=false
		return
	navigating=false
	if has_scene_replay and is_instance_valid(scene) and scene == get_tree().current_scene and scene.replay_qa_battle():
		return
	if not launch_entry(last_entry,last_options):
		_use_profile(false)
		launch_serial+=1
		get_tree().change_scene_to_file(HUB)

func _exit_tree() -> void:
	SAVE.shared=original_save
	MEMORY.shared=original_memory
	ARCHIVE.shared=original_archive
	var notice := get_tree().root.get_node_or_null("AchievementNotice") if get_tree() != null else null
	if is_instance_valid(notice) and original_archive != null: notice.bind_archive(original_archive)
	if is_instance_valid(state):
		for key in original_state: state.set(key,original_state[key])
		state.set_meta("battle_plan_drafts", original_plan_drafts)
		if had_feedback: state.set_meta("build_feedback",original_feedback)
		elif state.has_meta("build_feedback"): state.remove_meta("build_feedback")
