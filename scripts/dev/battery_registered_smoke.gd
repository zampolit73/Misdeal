extends "res://scripts/dev/armory_manual_trial_smoke.gd"
## Real table selection, canonical battle, Main Continue, reward, and rejection.
## Synthetic VI/VII entry only; no live deck injection or player files.
const BATTERY := "res://scenes/battle/last_battery/battle.tscn"
const ENCOUNTER := "res://resources/encounters/last_battery.tres"
const ROUTE := "diversity610:battery_registered_table"
const CARD_ART := "res://assets/pixel/card_unification_v1/qa_battery/last_battery_candidate.webp"

# Native proof runs the same exact staged route, with real viewport dispatch
# instead of emitted gameplay button signals. No additional game-state seam.
var native := false
var capture_dir := ""
var native_presses := 0
var native_hazard := {"warnings":0,"resolves":0}
var native_capture_names: Array[String] = []

func _native_pressed() -> void:
	native_presses += 1

func _press(button: Button, action: String) -> bool:
	if not native:
		button.pressed.emit()
		return true
	# Card hover can move the button. Wait for the actual pointer to be
	# inside the current transformed rect before delivering the click.
	for attempt in range(8):
		if not is_instance_valid(button) or not button.is_visible_in_tree() or button.disabled:
			return _check(false, "native button unavailable: "+action)
		var point := button.get_global_transform_with_canvas() * (button.size*0.5)
		root.warp_mouse(point)
		for frame in range(3):
			await _frame()
		if not is_instance_valid(button) or not button.is_visible_in_tree() or button.disabled:
			return _check(false, "native button changed: "+action)
		var current_point := button.get_global_transform_with_canvas() * (button.size*0.5)
		if root.get_mouse_position().distance_to(current_point)>1.0:
			continue
		var actual := root.get_mouse_position()
		var before := native_presses
		button.pressed.connect(_native_pressed, CONNECT_ONE_SHOT)
		var motion := InputEventMouseMotion.new()
		motion.position=current_point
		root.push_input(motion,true)
		for pressed: bool in [true,false]:
			var event := InputEventMouseButton.new()
			event.position=current_point
			event.button_index=MOUSE_BUTTON_LEFT
			event.pressed=pressed
			root.push_input(event,true)
		if native_presses!=before+1:
			if is_instance_valid(button) and button.pressed.is_connected(_native_pressed):
				button.pressed.disconnect(_native_pressed)
			return _check(false, "native button signal not dispatched: "+action)
		print("BATTERY_CANONICAL_NATIVE ",JSON.stringify({"kind":"press","action":action,"index":native_presses,"point":[current_point.x,current_point.y],"actual":[actual.x,actual.y]}))
		return true
	return _check(false, "native pointer did not settle: "+action)

func _capture_native(name: String) -> bool:
	if not native or name in native_capture_names:
		return true
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	if image==null or image.get_size()!=Vector2i(1280,720) or image.save_png(capture_dir+"/"+name+".png")!=OK:
		return _check(false,"native frame unavailable: "+name)
	native_capture_names.append(name)
	print("BATTERY_CANONICAL_NATIVE ",JSON.stringify({"kind":"capture","name":name,"renderer":DisplayServer.get_name(),"width":1280,"height":720}))
	return true

func _continue_to(path: String) -> Node:
	change_scene_to_file(MAIN)
	var menu := await _wait_scene(MAIN)
	if menu==null: return null
	var button := menu.get_node_or_null("ContinueButton") as Button
	if not _check(is_instance_valid(button) and not button.disabled,"real Main Continue"): return null
	if not await _press(button,"main_continue"): return null
	return await _wait_scene(path)

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	native=DisplayServer.get_name()=="X11"
	capture_dir=OS.get_environment("MISDEAL_BATTERY_REGISTERED_CAPTURES")
	var valid_renderer := DisplayServer.get_name()=="headless" or (native and OS.get_environment("MISDEAL_BATTERY_REGISTERED_NATIVE")=="1" and OS.get_environment("MISDEAL_QA_WARM_SCENE_SCRIPTS")=="boot" and not capture_dir.is_empty() and DirAccess.dir_exists_absolute(capture_dir))
	if not _check(OS.is_debug_build() and OS.get_user_data_dir().simplify_path().begins_with("/tmp/misdeal-battery610-") and args.size()==2 and valid_renderer,"disposable profile and case args"):return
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
	if not await _capture_native("01_table"):return
	if not await _press(selected,"select_offer"):return
	var b:=await _wait_scene(BATTERY if mode!="reject" else BATTLE)
	if b==null:return
	if mode=="reject":
		if not _check(state.active_card_id=="firing_square" and not transition.last_battery_active() and state.rejected_card_ids.count(card_id)==1 and not state.remaining_card_ids.has(card_id),"ordinary alternative unchanged; candidate rejected once"):return
		if not await _capture_native("02_ordinary_prep"):return
		session.return_to_hub()
		if await _wait_scene(HUB)==null:return
		if not await _capture_native("03_hub_after"):return
		_finish()
		return
	if not _check(transition.last_battery_active() and b.registered_battery and not b.battery_campaign_trial and not b.isolated_encounter_review and b.original_art_ready and not b.deal_label.text.contains("QA"),"canonical battle mode and exact art"):return
	if not _check(b.encounter.encounter_id==card_id and b.enemy_formation_variant==variant%2 and b.diversity_hazard._battery_damage_multiplier()==1.35 and state.selected_encounter_path==ENCOUNTER,"canonical encounter and actual multiplier"):return
	if not _check(b.encounter.enemy_unit_paths==PackedStringArray(["res://resources/units/battery_operator.tres","res://resources/units/battery_sentry.tres","res://resources/units/battery_sentry.tres"]),"independent unit resources"):return
	checkpoint=save.read_slot(state)
	# Ordinary campaigns persist the pre-choice Table until outcome, not the editable combat scene.
	if not _check(not checkpoint.is_empty() and checkpoint.scene==TABLE and checkpoint.state.current_offer_ids.has(card_id),"normal preselection save remains before the first outcome"):return
	if not await _capture_native("02_preparation"):return
	if not await _press(b.combat_plan_controller.ui.start_button,"battle_start"):return
	for i in range(20000):
		await _frame()
		if native and not b.battle_finished:
			var hazard: Node=b.diversity_hazard
			if hazard.phase==hazard.WARN and hazard.remaining<hazard.WARNING_SECONDS-0.08:
				if not await _capture_native("03_warning"):return
			if hazard.phase==hazard.RECOVER and hazard.remaining<hazard.IMPACT_SECONDS-0.018:
				if not await _capture_native("04_discharge"):return
		if b.battle_finished:break
	if native:
		native_hazard={"warnings":b.diversity_hazard.warnings,"resolves":b.diversity_hazard.resolves}
	if mode=="loss":
		checkpoint=save.read_slot(state)
		if not _check(b.battle_finished and not state.last_battle_won and state.last_deal_pending and checkpoint.scene==BATTLE and checkpoint.state.active_card_id==card_id,"actual loss and Last Deal checkpoint"):return
		if not await _capture_native("05_loss"):return
		b=await _continue_to(BATTERY)
		if b==null:return
		if not _check(b.registered_battery and b.original_art_ready and b.enemy_formation_variant==variant%2 and state.last_deal_pending,"real Continue preserves canonical loss and formation"):return
		if not await _capture_native("06_loss_resumed"):return
		_finish()
		return
	if not _check(b.battle_finished and state.last_battle_won and b.continue_button.visible and not b.diversity_hazard.running and b.diversity_hazard.resolves==b.diversity_hazard.visual_discharges,"actual natural victory and stopped hazard"):return
	var archive: RefCounted=load("res://scripts/core/wizard_archive.gd").shared
	if not _check(archive.enemies.has("battery_operator") and archive.enemies.has("battery_sentry"),"distinct archive identity"):return
	if not await _capture_native("05_result"):return
	if not await _press(b.continue_button,"battle_continue"):return
	var reward:=await _wait_scene(REWARD)
	if reward==null:return
	checkpoint=save.read_slot(state)
	if not _check(not checkpoint.is_empty() and checkpoint.scene==REWARD,"actual reward checkpoint"):return
	if not await _capture_native("06_reward"):return
	reward=await _continue_to(REWARD)
	if reward==null:return
	if not _check(state.active_card_id==card_id and state.last_battle_won and state.cards_resolved==slot-1,"resumed reward identity"):return
	if not await _capture_native("07_reward_resumed"):return
	await _claim_reward(reward)

# Keep the parent reward loop's exact semantic assertion, but dispatch the
# native option through the same pointer path as every other action.
func _claim_reward(reward: Node) -> void:
	if not native:
		await super._claim_reward(reward)
		return
	for i in range(20000):
		await _frame()
		var scene := current_scene
		if scene==null: continue
		if scene.scene_file_path==TABLE and not root.has_node("TravelTransition") and not root.get_node("SceneTransition")._busy:
			var data: Dictionary=save.read_slot(state)
			if not _check(state.cards_resolved==slot and state.resolved_card_ids.count(card_id)==1 and data.scene==TABLE and data.state.cards_resolved==slot,"real reward resolved original slot once"):return
			if not await _capture_native("08_table_after"):return
			_finish()
			return
		if scene!=reward or reward.reward_input_locked or reward.reward_completed:continue
		var option: Button
		if is_instance_valid(reward._development):
			option=reward._development.get_node_or_null("Option0") as Button
		else:
			option=reward.reward_buttons[0]
		if is_instance_valid(option) and option.is_visible_in_tree() and not option.disabled:
			if not await _press(option,"reward_option"):return
	_check(false,"native reward continuation timeout")

func _finish() -> void:
	if not _check_player():return
	print("BATTERY610_REGISTERED_RESULT ",JSON.stringify({"mode":mode,"slot":slot,"variant":variant,"checks":checks,"failures":failures,"resolved":state.cards_resolved,"last_deal_pending":state.last_deal_pending}))
	if native:
		print("BATTERY_CANONICAL_NATIVE ",JSON.stringify({"kind":"summary","presses":native_presses,"captures":native_capture_names,"renderer":DisplayServer.get_name(),"hazard":native_hazard}))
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
