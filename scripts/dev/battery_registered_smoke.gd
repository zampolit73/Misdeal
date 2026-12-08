extends "res://scripts/dev/armory_manual_trial_smoke.gd"
## Real table selection, canonical battle, Main Continue, reward, and rejection.
## Synthetic VI/VII entry only; no live deck injection or player files.
const BATTERY := "res://scenes/battle/last_battery/battle.tscn"
const ENCOUNTER := "res://resources/encounters/last_battery.tres"
const ROUTE := "diversity610:battery_registered_table"
const CARD_ART := "res://assets/pixel/card_unification_v1/qa_battery/last_battery_candidate.webp"

func _continue_to(path: String) -> Node:
	change_scene_to_file(MAIN)
	var menu := await _wait_scene(MAIN)
	if menu==null: return null
	var button := menu.get_node_or_null("ContinueButton") as Button
	if not _check(is_instance_valid(button) and not button.disabled,"real Main Continue"): return null
	button.pressed.emit()
	return await _wait_scene(path)

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if not _check(OS.get_user_data_dir().begins_with("/tmp/misdeal-battery610-") and args.size()==2,"disposable profile and case args"):return
	mode=args[0]
	variant=int(args[1])
	slot=6+(variant>>1)
	card_id="last_battery"
	if not _check(mode in ["win","reject","loss"] and variant in [0,1,2,3],"declared case"):return
	for name in SENTINELS:
		var file := FileAccess.open("user://"+name,FileAccess.WRITE)
		file.store_string("PLAYER_SENTINEL:"+name)
		file.close()
	state=root.get_node("RunState")
	var transition:=root.get_node("SceneTransition")
	if not _check(not card_id in state.ACT1_CARD_IDS and not transition.last_battery_active() and not state.is_card_eligible(card_id),"staged outside live deck and early slots"):return
	change_scene_to_file(HUB)
	var hub:=await _wait_scene(HUB)
	if hub==null:return
	for frame in range(100):
		await _frame()
		if is_instance_valid(hub.session):break
	session=hub.session
	if not _check(is_instance_valid(session) and session.available,"isolated hub"):return
	hub._open_act("АКТ I")
	hub._show_group("БОЙ")
	var search: LineEdit=hub.get_node("Search")
	search.text=ROUTE
	search.text_changed.emit(search.text)
	if not _check(hub.get_visible_entries().size()==1 and hub.get_visible_entries()[0].id==ROUTE,"exact route search"):return
	hub._apply_control_values({"roles":["knight","ranger","mage"],"gold":200,"upgrades":false,"recruitment":true})
	hub._variant.select(variant)
	search.text_submitted.emit(ROUTE)
	var table:=await _wait_scene(TABLE)
	if table==null:return
	save=load("res://scripts/core/run_save_service.gd").shared
	if not _check(save.path.begins_with("user://qa_hub/") and state.cards_resolved==slot-1 and state.current_offer_ids==[card_id,"firing_square"] and state.is_card_eligible(card_id),"canonical offered card and isolated slot"):return
	if mode=="loss":
		for role: String in state.party_roles: state.hero_current_hp[role]=1.0
		if not _check(save.write_slot(state,TABLE),"explicit 1HP stress checkpoint"):return
	var checkpoint: Dictionary=save.read_slot(state)
	if not _check(not checkpoint.is_empty() and checkpoint.scene==TABLE,"real preselection checkpoint"):return
	table=await _continue_to(TABLE)
	if table==null:return
	var selected: Button
	for i in range(3000):
		await _frame()
		if not table.can_open_table_modal():continue
		for button: Button in table.offer_buttons:
			if not button.disabled and button.is_visible_in_tree() and button.get_meta("card_id","")== (card_id if mode!="reject" else "firing_square"):
				selected=button
				break
		if is_instance_valid(selected):break
	if not _check(is_instance_valid(selected),"real offer button after Continue"):return
	if mode!="reject":
		var art := selected.get_node("Art").texture as Texture2D
		if not _check(selected.get_node("Title").text=="ПОСЛЕДНЯЯ БАТАРЕЯ" and art!=null and art.resource_path==CARD_ART and art.get_size()==Vector2(448,274),"real card copy and exact dedicated candidate art"):return
	selected.pressed.emit()
	var b:=await _wait_scene(BATTERY if mode!="reject" else BATTLE)
	if b==null:return
	if mode=="reject":
		if not _check(state.active_card_id=="firing_square" and not transition.last_battery_active() and state.rejected_card_ids.count(card_id)==1 and not state.remaining_card_ids.has(card_id),"ordinary alternative unchanged; candidate rejected once"):return
		session.return_to_hub()
		if await _wait_scene(HUB)==null:return
		_finish()
		return
	if not _check(transition.last_battery_active() and b.registered_battery and not b.battery_campaign_trial and not b.isolated_encounter_review and b.original_art_ready and not b.deal_label.text.contains("QA"),"canonical battle mode and exact art"):return
	if not _check(b.encounter.encounter_id==card_id and b.enemy_formation_variant==variant%2 and b.diversity_hazard._battery_damage_multiplier()==1.35 and state.selected_encounter_path==ENCOUNTER,"canonical encounter and actual multiplier"):return
	if not _check(b.encounter.enemy_unit_paths==PackedStringArray(["res://resources/units/battery_operator.tres","res://resources/units/battery_sentry.tres","res://resources/units/battery_sentry.tres"]),"independent unit resources"):return
	checkpoint=save.read_slot(state)
	# Ordinary campaigns persist the pre-choice Table until outcome, not the editable combat scene.
	if not _check(not checkpoint.is_empty() and checkpoint.scene==TABLE and checkpoint.state.current_offer_ids.has(card_id),"normal preselection save remains before the first outcome"):return
	b.combat_plan_controller.ui.start_button.pressed.emit()
	for i in range(20000):
		await _frame()
		if b.battle_finished:break
	if mode=="loss":
		checkpoint=save.read_slot(state)
		if not _check(b.battle_finished and not state.last_battle_won and state.last_deal_pending and checkpoint.scene==BATTLE and checkpoint.state.active_card_id==card_id,"actual loss and Last Deal checkpoint"):return
		b=await _continue_to(BATTERY)
		if b==null:return
		if not _check(b.registered_battery and b.original_art_ready and b.enemy_formation_variant==variant%2 and state.last_deal_pending,"real Continue preserves canonical loss and formation"):return
		_finish()
		return
	if not _check(b.battle_finished and state.last_battle_won and b.continue_button.visible and not b.diversity_hazard.running and b.diversity_hazard.resolves==b.diversity_hazard.visual_discharges,"actual natural victory and stopped hazard"):return
	var archive: RefCounted=load("res://scripts/core/wizard_archive.gd").shared
	if not _check(archive.enemies.has("battery_operator") and archive.enemies.has("battery_sentry"),"distinct archive identity"):return
	b.continue_button.pressed.emit()
	var reward:=await _wait_scene(REWARD)
	if reward==null:return
	checkpoint=save.read_slot(state)
	if not _check(not checkpoint.is_empty() and checkpoint.scene==REWARD,"actual reward checkpoint"):return
	reward=await _continue_to(REWARD)
	if reward==null:return
	if not _check(state.active_card_id==card_id and state.last_battle_won and state.cards_resolved==slot-1,"resumed reward identity"):return
	await _claim_reward(reward)

func _finish() -> void:
	if not _check_player():return
	print("BATTERY610_REGISTERED_RESULT ",JSON.stringify({"mode":mode,"slot":slot,"variant":variant,"checks":checks,"failures":failures,"resolved":state.cards_resolved,"last_deal_pending":state.last_deal_pending}))
	call_deferred("_drain_registered_exit")

func _drain_registered_exit() -> void:
	# QA-only post-receipt cleanup; report remaining engine warnings, never suppress them.
	paused=true
	for kind in ["AudioStreamPlayer","AudioStreamPlayer2D","AudioStreamPlayer3D"]:
		for voice in root.find_children("*",kind,true,false):
			voice.process_mode=Node.PROCESS_MODE_ALWAYS
			voice.stop()
			voice.stream=null
	unload_current_scene()
	if is_instance_valid(session):session.queue_free()
	session=null
	save=null
	var deadline:=Time.get_ticks_msec()+2000
	while Time.get_ticks_msec()<deadline:
		await process_frame
		OS.delay_msec(5)
		if DisplayServer.get_name()=="headless":RenderingServer.frame_post_draw.emit()
	quit(0 if failures==0 else 1)
