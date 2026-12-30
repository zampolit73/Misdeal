extends SceneTree
const PRINT_PROBE := preload("res://scripts/dev/card_print_probe.gd")

## Exercise the actual F6 launcher, real card button, combat, reward, and
## Main Continue across independent Godot processes. No forced battle result.
const HUB := "res://scenes/dev/qa_hub.tscn"
const TABLE := "res://scenes/table/table.tscn"
const MAIN := "res://scenes/main/main.tscn"
var kennels_scene := "res://scenes/dev/kennels_campaign_trial/battle.tscn"
const BATTLE := "res://scenes/battle/battle.tscn"
const REWARD := "res://scenes/reward/reward.tscn"
const END := "res://scenes/run_end/run_end.tscn"
var card_id := "bone_swarm"
const APPROVED_ART_PATH := "res://assets/pixel/card_unification_v1/qa_kennels/b.webp"
const SENTINELS := ["current_run.json","memory_glass.json","wizard_archive.json"]
var state: Node
var session: Node
var save: RefCounted
var slot := 3
var variant := 0
var mode := ""
var registered := false
var checks := 0
var failures := 0
var captures := ""
var candidate_art: Texture2D
var fight_observation: Dictionary = {}

func _initialize() -> void:
	call_deferred("_run")

func _check(ok: bool, why: String) -> bool:
	checks += 1
	if not ok:
		failures += 1
		push_error("KENNELS_MANUAL_FAIL: "+why)
		quit(1)
	return ok

func _frame() -> void:
	await process_frame
	if DisplayServer.get_name() == "headless":
		RenderingServer.frame_post_draw.emit()
		# Fixed-fps headless can run tens of thousands of frames before the
		# background ResourceLoader gets CPU. Give it wall time, not game time.
		if root.get_node("SceneTransition")._busy:
			OS.delay_msec(1)

func _wait_scene(path: String, different: int = -1) -> Node:
	var deadline := Time.get_ticks_msec() + 30000
	while Time.get_ticks_msec() < deadline:
		await _frame()
		var scene := current_scene
		if is_instance_valid(scene) and scene.scene_file_path == path and scene.get_instance_id()!=different and not root.get_node("SceneTransition")._busy:
			return scene
	var actual := current_scene.scene_file_path if is_instance_valid(current_scene) else "<none>"
	_check(false,"scene timeout "+path+"; actual "+actual+"; transition busy "+str(root.get_node("SceneTransition")._busy))
	return null

func _capture(name: String) -> void:
	if captures.is_empty() or DisplayServer.get_name()=="headless":
		return
	await RenderingServer.frame_post_draw
	var texture := root.get_texture()
	if texture != null:
		var img := texture.get_image()
		_check(img.save_png(captures+"/"+mode+"_"+name+".png")==OK,"capture "+name)

func _check_player() -> bool:
	for file in SENTINELS:
		if not _check(FileAccess.get_file_as_string("user://"+file)=="PLAYER_SENTINEL:"+file,"player profile changed "+file):
			return false
	return true

func _finish() -> void:
	if not _check_player():
		return
	print("KENNELS_MANUAL_PASS ",JSON.stringify({"mode":mode,"registered":registered,"fight":fight_observation,"slot":slot,"variant":variant,"checks":checks,"failures":failures,"hp":state.hero_current_hp,"last_deal_used":state.last_deal_used,"resolved":state.cards_resolved}))
	quit(0 if failures==0 else 1)

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if not _check((OS.get_user_data_dir().begins_with("/tmp/misdeal-kennels55-") or OS.get_user_data_dir().begins_with("/tmp/misdeal-kennels510-")) and args.size() in [3,4],"isolated test path and arguments"):
		return
	registered=args[0].begins_with("registered_")
	mode=args[0].trim_prefix("registered_") if registered else args[0]
	if registered:
		card_id="cursed_kennels"
		kennels_scene="res://scenes/battle/cursed_kennels/battle.tscn"
	slot=int(args[1])
	variant=int(args[2])
	if args.size()==4: captures=args[3]
	for name in SENTINELS:
		var p: String = "user://"+name
		if not FileAccess.file_exists(p):
			var f := FileAccess.open(p,FileAccess.WRITE)
			f.store_string("PLAYER_SENTINEL:"+name)
			f.close()
	if not _check_player(): return
	state=root.get_node("RunState")
	var catalog: Script=load("res://scripts/ui/card_art_catalog.gd")
	if not _check(state.get_card("bone_swarm").title=="КОСТЯНОЙ РОЙ" and not state.CARD_PATHS.has("qa_diversity_cursed_kennels") and state.ACT1_CARD_IDS.count("bone_swarm")==1 and state.ACT1_CARD_IDS.size()==46 and not state.ACT1_CARD_IDS.has("cursed_kennels"),"ordinary card and unchanged registration before QA"):
		return
	if registered:
		if not _check(state.cards_resolved==0 and not state.is_card_eligible(card_id),"not eligible at I"): return
		state.cards_resolved=1
		if not _check(not state.is_card_eligible(card_id),"not eligible at II"): return
		state.cards_resolved=2
		if not _check(state.is_card_eligible(card_id),"eligible from III"): return
		state.cards_resolved=0
	change_scene_to_file(HUB)
	var hub := await _wait_scene(HUB)
	if hub==null: return
	for i in range(100):
		await _frame()
		if is_instance_valid(hub.get("session")): break
	session=hub.get("session")
	if not _check(is_instance_valid(session) and session.available,"F6 startup"):
		return
	var resume := mode.begins_with("resume_")
	var id := "card:cursed_kennels" if registered and mode=="direct" else ("diversity510:kennels_registered_" if registered else "diversity55:kennels_campaign_")+str(slot)+("_resume" if resume else "")
	var entry: Dictionary={}
	for row: Dictionary in hub.get_entries():
		if row.id==id:
			entry=row.duplicate(true)
			break
	if not _check(not entry.is_empty(),"catalog route "+id): return
	entry.variant=variant
	if not _check(session.launch_entry(entry,{"roles":["knight"],"gold":20,"recruitment":true,"upgrades":false,"seed":713}),"launch route "+session.error_message):
		return
	if registered and mode=="direct":
		var direct_battle := await _wait_scene(kennels_scene)
		if direct_battle==null: return
		if not _check(direct_battle.campaign_kennels and direct_battle.pair_art_ready and direct_battle.kennels_tactics.hounds.size()==2 and state.active_card_id==card_id and not session.kennels_campaign_active(),"canonical F6 direct card scene"): return
		session.return_to_hub()
		if await _wait_scene(HUB)==null: return
		_finish()
		return
	if not _check(session.kennels_campaign_active() and session.kennels_profile.save.path.begins_with("user://qa_hub/kennels_registered_v1/slot_" if registered else "user://qa_hub/kennels_campaign_v1/slot_"),"dedicated QA services"):
		return
	save=session.kennels_profile.save
	candidate_art=session.kennels_profile.art
	if registered:
		if not _check(state.get_card(card_id).resource_path=="res://resources/cards/cursed_kennels.tres" and state.get_card(card_id).target_path=="res://resources/encounters/cursed_kennels.tres" and session.kennels_trial_card("bone_swarm")==null and session.kennels_trial_art("bone_swarm")==null and state.get_card("bone_swarm").title=="КОСТЯНОЙ РОЙ","real registered card, no historical alias"): return
	var approved_art := load(APPROVED_ART_PATH) as Texture2D
	if not _check(approved_art!=null and approved_art.get_size()==Vector2(448,274) and state.get_card(card_id).art_path==APPROVED_ART_PATH and candidate_art==approved_art,"exact approved B card resource and texture"):return
	if not _check(state.get_card(card_id).title=="КАРАУЛЬНАЯ ПСАРНЯ" and catalog.get_run_card_texture(card_id)==session.kennels_profile.art,"candidate resource and texture only inside QA"):
		return
	var b: Node
	var offer_table: Node
	if resume:
		var menu := await _wait_scene(MAIN)
		if menu==null: return
		var button := menu.get_node_or_null("ContinueButton") as Button
		if not _check(button!=null and not button.disabled and menu.start_button.text=="В QA HUB","real Continue enabled; no new F5 run"): return
		button.pressed.emit()
		if mode=="resume_table":
			var table := await _wait_scene(TABLE)
			if table==null: return
			if not _check(state.cards_resolved==slot and state.resolved_card_ids.count(card_id)==1 and not state.has_active_card(),"post-reward checkpoint resumed once"): return
			await _capture("continued_table")
			session.return_to_hub()
			if await _wait_scene(HUB)==null: return
			if not _check(state.get_card("bone_swarm").title=="КОСТЯНОЙ РОЙ" and catalog.get_run_card_texture("bone_swarm")!=candidate_art and session.kennels_trial_art("bone_swarm")==null and not root.get_node("SceneTransition").qa_kennels_trial_active() and not root.get_node("SceneTransition").cursed_armory_active(),"normal identity restored on F10"): return
			_finish()
			return
		if mode=="resume_reward":
			var resumed_reward := await _wait_scene(REWARD)
			if resumed_reward==null: return
			if not _check(state.has_active_card() and state.active_card_id==card_id and state.last_battle_won and state.cards_resolved==slot-1,"victory reward checkpoint survived process restart"): return
			await _claim_reward(resumed_reward)
			return
		if mode=="resume_offer":
			offer_table=await _wait_scene(TABLE)
		else:
			b=await _wait_scene(kennels_scene)
	else:
		offer_table=await _wait_scene(TABLE)
	if not resume or mode=="resume_offer":
		var table := offer_table
		if table==null: return
		var card_button: Button
		for i in range(3000):
			await _frame()
			if not table.can_open_table_modal(): continue
			for button: Button in table.offer_buttons:
				if button.is_visible_in_tree() and not button.disabled and button.get_meta("card_id","")==card_id:
					card_button=button
					break
			if is_instance_valid(card_button): break
		if not _check(is_instance_valid(card_button),"real selectable card button"): return
		var other_button: Button
		if registered:
			for button: Button in table.offer_buttons:
				if button.is_visible_in_tree() and not button.disabled and button.get_meta("card_id","")=="bone_shepherd":
					other_button=button
					break
			if not _check(is_instance_valid(other_button) and state.current_offer_ids==[card_id,"bone_shepherd"],"two real independently selectable cards"): return
			if mode=="reject":
				other_button.pressed.emit()
				var ordinary_battle := await _wait_scene(BATTLE)
				if ordinary_battle==null: return
				if not _check(ordinary_battle.encounter.encounter_id=="bone_shepherd" and state.active_card_id=="bone_shepherd" and state.rejected_card_ids.count(card_id)==1 and not state.remaining_card_ids.has(card_id) and not root.get_node("SceneTransition").cursed_kennels_active(),"ordinary alternative routes normally; Kennels rejected exactly once"): return
				_finish()
				return
		if not _check(card_button.get_node("Title").text=="КАРАУЛЬНАЯ ПСАРНЯ" and PRINT_PROBE.matches(table, card_button, session.kennels_profile.art, "cursed_kennels"),"actual table title and candidate illustration"): return
		var description: Label = card_button.get_node("Description")
		var copy_font := description.get_theme_font("font")
		var copy_size := description.get_theme_font_size("font_size")
		if not _check(description.text == state.get_card(card_id).card_text and copy_font.get_multiline_string_size(description.text,HORIZONTAL_ALIGNMENT_CENTER,description.size.x,copy_size).y <= description.size.y,"whole compact card description fits: "+str(copy_font.get_multiline_string_size(description.text,HORIZONTAL_ALIGNMENT_CENTER,description.size.x,copy_size))+" / "+str(description.size)): return
		if not _check(state.cards_resolved==slot-1 and state.combat_formation_by_card[card_id]==variant%2 and state.get_hero_current_hp("knight")==(1.0 if variant>=2 else state.get_hero_max_hp("knight")),"initial fixture and formation"): return
		await _capture("table")
		if not await _inspect_offer(table,card_button):return
		if mode in ["offer","resume_offer"]:
			var checkpoint: Dictionary=save.read_slot(state)
			if not _check(not checkpoint.is_empty() and checkpoint.scene==TABLE and checkpoint.state.current_offer_ids==([card_id,"bone_shepherd"] if registered else [card_id]) and checkpoint.state.cards_resolved==slot-1 and not state.has_active_card(),"unselected offer checkpoint intact"):return
			_finish()
			return
		card_button.pressed.emit()
		b=await _wait_scene(kennels_scene)
	if b==null: return
	if not _check((b.campaign_kennels if registered else b.campaign_trial) and not b.isolated_encounter_review and b.pair_art_ready and b.living_courtyard and b.lunging and not b.individual_rest and b.enemy_formation_variant==variant%2 and state.active_card_id==card_id and (not b.deal_label.text.contains("QA") if registered else b.deal_label.text.ends_with(" · QA")),"actual living B encounter and selected formation"): return
	if not _check(b.encounter.encounter_id==(card_id if registered else "qa_diversity_cursed_kennels") and b.kennels_tactics.hounds.size()==2 and is_instance_valid(b.kennels_tactics.handler) and (root.get_node("SceneTransition").cursed_kennels_active() and not root.get_node("SceneTransition").qa_kennels_trial_active() if registered else root.get_node("SceneTransition").qa_kennels_trial_active()),"real three-role Kennels and routing"): return
	if registered:
		if not _check(state.active_rejected_card_id=="bone_shepherd" and state.rejected_card_ids.count("bone_shepherd")==1 and not state.remaining_card_ids.has(card_id),"selected Kennels, alternative rejected once"): return
		if not _check(b.encounter.enemy_unit_paths==PackedStringArray(["res://resources/units/kennels_hound.tres","res://resources/units/kennels_hound.tres","res://resources/units/kennels_handler.tres"]),"registered roster resources"): return
		for hound: BattleUnit in b.kennels_tactics.hounds:
			if not _check(is_equal_approx(hound.max_hp,93.0*state.get_enemy_hp_multiplier()) and hound.unit_data.max_hp==93.0 and hound.qa_contact_frames!=null and is_equal_approx(hound.health_bar.max_value,hound.max_hp),"registered +50% hound HP, bar and original cels"): return
		var handler: BattleUnit=b.kennels_tactics.handler
		if not _check(handler.unit_data.max_hp==74.0 and is_equal_approx(handler.max_hp,74.0*state.get_enemy_hp_multiplier()) and handler.qa_command_texture!=null,"unchanged handler HP and command cel"): return
		if not _check(load("res://resources/units/bone_raider.tres").max_hp==62.0 and load("res://resources/units/bone_bailiff.tres").max_hp==74.0,"historical shared resources unchanged"): return
	if mode=="resume_loss":
		if not _check(b.battle_finished and state.last_deal_pending and b.last_deal_accept_button.visible and b.battle_backdrop.living_finished and not b.kennels_tactics.running,"saved defeat restored"): return
		await _capture("last_deal")
		var old_id := b.get_instance_id()
		b.last_deal_accept_button.pressed.emit()
		b=await _wait_scene(kennels_scene,old_id)
		if b==null: return
		var data: Dictionary=save.read_slot(state)
		if not _check(state.last_deal_used and not state.last_deal_pending and state.last_deal_hp_penalty==15.0 and data.scene==BATTLE and data.state.active_card_id==card_id and data.state.combat_formation_by_card[card_id]==variant%2 and not b.battle_finished,"real paid same-card retry saved"):
			return
		_finish()
		return
	if mode=="resume_retry":
		if not _check(state.last_deal_used and not state.last_deal_pending and state.last_deal_hp_penalty==15.0 and not b.battle_finished,"paid retry survived process restart"): return
	var hint: Label = b.combat_plan_controller.ui.board_hint
	if not _check(hint.text == b.encounter.planning_hint and hint.text.contains("ЛИНИЯ РЫВКА") and hint.tooltip_text.contains("Первый живой герой") and hint.tooltip_text.contains("гибель псаря"),"actual planning hint explains line interception and handler"): return
	var font := hint.get_theme_font("font")
	if not _check(font.get_string_size(hint.text,HORIZONTAL_ALIGNMENT_LEFT,-1,hint.get_theme_font_size("font_size")).x <= hint.size.x,"hint fits narrow planning header"): return
	await _capture("battle_prep")
	var begin: Button=b.combat_plan_controller.ui.start_button
	if not _check(begin.is_visible_in_tree() and not begin.disabled,"real combat start enabled"): return
	begin.pressed.emit()
	for i in range(20000):
		await _frame()
		if b.battle_finished: break
	if not _check(b.battle_finished and b.combat_elapsed>0,"natural battle resolved"): return
	if registered:
		var tactics: Node = b.kennels_tactics
		fight_observation={"warnings":tactics.warnings,"launches":tactics.launches,"contacts":tactics.contacts,"intercepts":tactics.intercepts,"lunge_hits":tactics.lunge_hits,"lunge_damage":tactics.lunge_damage,"seconds":b.combat_elapsed,"won":state.last_battle_won}
		if not _check(tactics.contacts<=tactics.launches and tactics.launches<=tactics.warnings and tactics.lunge_hits<=tactics.contacts and tactics.intercepts<=tactics.contacts,"registered fixed-lunge event ledger"): return
		if not _check(session.kennels_profile.archive.enemies.has("kennels_hound") and session.kennels_profile.archive.enemies.has("kennels_handler") and not session.kennels_profile.archive.enemies.has("bone_raider") and not session.kennels_profile.archive.enemies.has("bone_bailiff"),"two new distinct enemy records, no historic role alias"): return
		var bestiary := load("res://scripts/ui/wizard_bestiary.gd").new() as Control
		var hound_portrait: Texture2D = bestiary._idle_portrait(load("res://resources/units/kennels_hound.tres"))
		var handler_portrait: Texture2D = bestiary._idle_portrait(load("res://resources/units/kennels_handler.tres"))
		var portrait_ok := hound_portrait!=null and handler_portrait!=null and hound_portrait!=handler_portrait
		bestiary.free()
		if not _check(portrait_ok,"new bestiary portraits from original candidate atlases"): return
	if mode=="loss":
		var data: Dictionary=save.read_slot(state)
		if not _check(not state.last_battle_won and state.last_deal_pending and b.last_deal_accept_button.visible and data.scene==BATTLE and data.state.last_deal_pending,"actual defeat and validated Last Deal save"): return
		await _capture("loss")
		_finish()
		return
	if mode=="resume_retry":
		if not _check(not state.last_deal_pending and state.last_deal_used and not b.last_deal_accept_button.visible,"paid retry resolves, no second deal"): return
		if not state.last_battle_won:
			if not _check(state.run_failed,"second loss ends run"): return
			b.last_deal_refuse_button.pressed.emit()
			var end := await _wait_scene(END)
			if end==null: return
			for i in range(120):
				await _frame()
				if not end._new_run.disabled: break
			if not _check(end._new_run.text=="В QA HUB" and not end._new_run.disabled,"terminal action returns to QA rather than starting Act II or a new run"): return
			end._new_run.pressed.emit()
			if await _wait_scene(HUB)==null: return
			if not _check(not session.kennels_campaign_active(),"terminal return released dedicated profile"): return
			_finish()
			return
	if not _check(state.last_battle_won and b.continue_button.visible,"actual victory"): return
	b.continue_button.pressed.emit()
	var reward := await _wait_scene(REWARD)
	if reward==null: return
	if not _check(save.read_slot(state).scene==REWARD,"validated reward checkpoint"): return
	await _capture("reward")
	if mode=="win_reward":
		_finish()
		return
	await _claim_reward(reward)

func _inspect_offer(table: Node, card_button: Button) -> bool:
	# Exercise the real RMB handler and reader, not a duplicated mock card.
	var before: Array=state.current_offer_ids.duplicate()
	var click := InputEventMouseButton.new()
	click.button_index=MOUSE_BUTTON_RIGHT
	click.pressed=true
	card_button.call("_gui_input",click)
	for i in range(35): await _frame()
	var reader: Control=table.card_lore_inspect
	if not _check(is_instance_valid(reader) and table.has_table_modal(),"RMB opens actual table reader"):return false
	if not _check(reader.lore_art.texture==card_button.get_node("Art").texture and reader.lore_title.text==state.get_card(card_id).title and reader.lore_body.text==state.get_card(card_id).card_text and reader.lore_kind.text=="БОЙ • РЫВОК","reader uses exact approved B and card copy"):return false
	await _capture("reader")
	reader.frame.get_node("CloseButton").pressed.emit()
	for i in range(10): await _frame()
	return _check(not table.has_table_modal() and not is_instance_valid(table.card_lore_inspect) and table.can_open_table_modal() and state.current_offer_ids==before and not state.has_active_card() and not card_button.disabled,"close reader restores offer without resolving")

func _claim_reward(reward: Node) -> void:
	for i in range(20000):
		await _frame()
		var scene := current_scene
		if scene==null: continue
		if scene.scene_file_path==TABLE and not root.has_node("TravelTransition") and not root.get_node("SceneTransition")._busy:
			var data: Dictionary=save.read_slot(state)
			if not _check(state.cards_resolved==slot and state.resolved_card_ids.count(card_id)==1 and data.scene==TABLE and data.state.cards_resolved==slot,"real reward resolved original slot once"): return
			if registered:
				if not _check(data.state.fate_choice_history[slot-1]=={"chosen":card_id,"rejected":"bone_shepherd"} and data.state.combat_formation_by_card[card_id]==variant%2,"independent saved Fate history and formation"): return
			await _capture("table_after")
			_finish()
			return
		if scene!=reward or reward.reward_input_locked or reward.reward_completed: continue
		var option: Button
		if is_instance_valid(reward._development):
			option=reward._development.get_node_or_null("Option0") as Button
		else:
			option=reward.reward_buttons[0]
		if is_instance_valid(option) and option.is_visible_in_tree() and not option.disabled:
			option.pressed.emit()
	_check(false,"reward continuation timeout")
