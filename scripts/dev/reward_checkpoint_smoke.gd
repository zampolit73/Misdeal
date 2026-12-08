extends SceneTree
## Explicit post-victory fixtures, not natural pressure or native input evidence.
## Exercises mounted Reward, actual pause buttons, Main Continue and Table.
var checks := 0
var state: Node
var save: RefCounted
var menu: Node
var transition: Node
var mode: String
var route: String
var exact: bool
var save_script: GDScript

func _initialize() -> void:
	call_deferred("_run")

func _check(ok: bool, reason: String) -> bool:
	checks += 1
	if not ok:
		push_error("REWARD_CHECKPOINT_FAIL: " + reason)
		quit(1)
	return ok

func _ready_scene(path: String, phase: String = "") -> bool:
	for i in 8000:
		await process_frame
		OS.delay_msec(1)
		if DisplayServer.get_name()=="headless": RenderingServer.frame_post_draw.emit()
		if current_scene != null and current_scene.scene_file_path == path and not transition._busy:
			if phase.is_empty() or current_scene.reward_mode==phase:
				if path!=save_script.REWARD or not current_scene.reward_input_locked:
					if path!=save_script.TABLE or menu.safe_scene()==path:
						return true
	return _check(false,"timeout "+path+" "+phase)

func _receipt(data: Dictionary) -> Dictionary:
	var rng := {}
	if data.has("qa_act1_rng"):
		for key in ["campaign","reward","combat"]:
			rng[key]=str(data.qa_act1_rng.states[key])
	return {"phase":data.phase,"scene":data.scene,"state":data.state,"rng":rng}

func _saved_choice(phase: String) -> Dictionary:
	var data: Dictionary=save.read_slot(state)
	if not _check(not data.is_empty() and data.scene==save_script.REWARD and data.phase==phase,"canonical phase on disk "+phase):
		return {}
	if not _check(data.state==save.snapshot(state).state,"whole state/offer cache on disk"):
		return {}
	if not _check(data.has("qa_act1_rng")==exact,"unchanged live vs QA schema"):
		return {}
	if exact and not _check(_receipt(data).rng==_receipt(save.snapshot(state)).rng,"all three exact gameplay RNG states"):
		return {}
	if phase in ["major_upgrade","bonus_upgrade"]:
		var cached: Array=data.state.current_major_upgrade_offer_ids if phase=="major_upgrade" else data.state.current_bonus_upgrade_offer_ids
		if not _check(not cached.is_empty() and current_scene.option_ids.filter(func(id): return not id.is_empty())==cached,"exact cached upgrade order"):
			return {}
	if phase=="death_wager" and not _check("artifact:"+data.state.pending_wager_artifact_id in current_scene.option_ids,"cached wager artifact"):
		return {}
	return data

func _main_continue(phase: String, pause_save: bool = false) -> bool:
	if pause_save:
		menu.open_menu()
		var button: Button=menu.menu.get_node("PausePanel/SaveButton")
		if not _check(paused and not button.disabled,"real Pause Save available"): return false
		button.pressed.emit()
		if not _check(menu.status.text=="Сохранено.","real Pause Save succeeds"): return false
		menu.menu.get_node("PausePanel/MainMenuButton").pressed.emit()
		var confirm: Button=menu.menu.get_node("SystemDialog/Panel/ReturnButton")
		confirm.pressed.emit()
	else:
		transition.change_to("res://scenes/main/main.tscn")
	if not await _ready_scene("res://scenes/main/main.tscn"): return false
	var button: Button=current_scene.get_node("ContinueButton")
	if not _check(not button.disabled,"real Main Continue available"): return false
	button.pressed.emit()
	return await _ready_scene(save_script.REWARD,phase)

func _choose(index: int) -> bool:
	var screen := current_scene
	var button: Button=screen.reward_buttons[index]
	if is_instance_valid(screen._development):
		button=screen._development.get_node("Option%d"%index)
	elif is_instance_valid(screen._death_wager):
		button=screen._death_wager._buttons[index]
	elif is_instance_valid(screen._elite_trophy):
		button=screen._elite_trophy._confirm
	if not _check(is_instance_valid(button) and not button.disabled and button.is_visible_in_tree(),"actual reward choice enabled"):
		return false
	button.pressed.emit()
	return true

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if not _check(args.size()==3 and args[0] in ["major_upgrade","normal_loot","elite_artifact","death_wager","bonus_upgrade"] and args[1] in ["direct","immediate","legacy","auto","pause","cold_write","cold_read"] and args[2] in ["exact","ordinary"],"arguments"): return
	mode=args[0];route=args[1];exact=args[2]=="exact"
	if not _check(OS.get_user_data_dir().begins_with("/tmp/misdeal-control-") if exact else OS.get_user_data_dir().begins_with("/tmp/misdeal-ordinary-"),"isolated profile"): return
	state=root.get_node("RunState")
	save_script=load("res://scripts/core/run_save_service.gd")
	save=save_script.instance()
	save.path="user://reward_checkpoint.json"
	load("res://scripts/memory/memory_profile.gd").instance().open_profile("user://memory_glass.json")
	load("res://scripts/core/wizard_archive.gd").instance().open_profile("user://wizard_archive.json")
	transition=root.get_node("SceneTransition")
	await process_frame
	menu=root.get_node("RunMenu")
	seed(29801)
	if exact and not _check(state.enable_qa_act1_random(29801),"activate isolated RNG"): return
	if not _check(state.act1_random.enabled()==exact,"expected RNG scope"): return
	if route=="cold_read":
		var existing: Dictionary=save.read_slot(state)
		if not _check(not existing.is_empty() and existing.phase==mode,"cold process reads persisted phase"): return
		if not await _main_continue(mode): return
		if not _check(_receipt(save.read_slot(state))==_receipt(existing),"cold process exact checkpoint"): return
	else:
		if not await _mount_fixture(): return
	var chosen := _saved_choice(mode)
	if chosen.is_empty(): return
	var options: Array=current_scene.option_ids.duplicate()
	var receipt := _receipt(chosen)
	if route=="cold_write":
		# Exit via real Main; the same isolated disk profile is mounted by
		# a separate OS process, not a second in-memory service instance.
		transition.change_to("res://scenes/main/main.tscn")
		if not await _ready_scene("res://scenes/main/main.tscn"): return
		print("REWARD_COLD_WRITE "+JSON.stringify({"mode":mode,"exact":exact,"checks":checks,"options":options,"choice":receipt}))
		quit(0)
		return
	# The true timer may pass while the screen sits idle; stable disk state
	# must not change due solely to saved_at or a phase-less signature.
	if route=="auto":
		for i in 75:
			await process_frame
			OS.delay_msec(1)
			RenderingServer.frame_post_draw.emit()
		if not _check(_receipt(save.read_slot(state))==receipt,"stable periodic autosave"): return
	if route in ["auto","pause","legacy","immediate"]:
		if not await _main_continue(mode,route=="pause"): return
		if not _check(current_scene.option_ids==options,"exact visible choices after Continue"): return
		var restored := _saved_choice(mode)
		if restored.is_empty(): return
		if not _check(_receipt(restored)==receipt,"exact post-Continue checkpoint"): return
	# Follow the real choices through the next table. Replaying major goes to
	# ordinary loot; relic confirmation opens the existing receipt.
	if not _choose(0): return
	if mode=="major_upgrade":
		if not await _ready_scene(save_script.REWARD,"normal_loot"): return
		if _saved_choice("normal_loot").is_empty(): return
		if not _choose(0): return
	for i in 8000:
		await process_frame
		OS.delay_msec(1)
		RenderingServer.frame_post_draw.emit()
		if current_scene!=null and current_scene.scene_file_path==save_script.REWARD and is_instance_valid(current_scene._relic_receipt):
			var button: Button=current_scene._relic_receipt._continue
			if not button.disabled and button.is_visible_in_tree(): button.pressed.emit()
		if current_scene!=null and current_scene.scene_file_path==save_script.TABLE and menu.safe_scene()==save_script.TABLE and not transition._busy: break
	if not _check(current_scene.scene_file_path==save_script.TABLE and menu.safe_scene()==save_script.TABLE,"real resolved Table"): return
	# Observe the actual periodic writer, not a manual save. A full wall-clock
	# audio tail also allows the real 0.62s table deal sound to finish before
	# removing the scene (fixed-fps simulation alone does not advance the mixer).
	var wait_until := Time.get_ticks_msec()+800
	while Time.get_ticks_msec()<wait_until:
		await process_frame
		OS.delay_msec(5)
		RenderingServer.frame_post_draw.emit()
	var final: Dictionary=save.read_slot(state)
	if not _check(final.scene==save_script.TABLE and final.state.active_card_id.is_empty() and final.state.cards_resolved==1,"resolved checkpoint"): return
	if not _check(not final.state.current_offer_ids.is_empty() and final.state==save.snapshot(state).state,"periodic autosave of real next deal"): return
	if exact and not _check(_receipt(final).rng==_receipt(save.snapshot(state)).rng,"periodic next deal RNG exact"): return
	if not _check(final.has("qa_act1_rng")==exact,"final schema isolation"): return
	transition.change_to("res://scenes/main/main.tscn")
	if not await _ready_scene("res://scenes/main/main.tscn"): return
	for i in 60:
		await process_frame
		RenderingServer.frame_post_draw.emit()
	print("REWARD_CHECKPOINT_PASS "+JSON.stringify({"mode":mode,"route":route,"exact":exact,"checks":checks,"options":options,"choice":receipt,"final":_receipt(final)}))
	quit(0)

func _mount_fixture() -> bool:
	state.reset_run()
	if not _check(state.choose_protagonist("knight"),"fixture protagonist"): return false
	state.recruit_companion("mage","reward checkpoint fixture")
	state.change_hero_hp("mage",-43.0)
	state.gold=123
	var card_id := "bone_patrol"
	if mode=="elite_artifact": card_id="crypt_guard"
	elif mode in ["death_wager","bonus_upgrade"]: card_id="death_wager"
	state.current_offer_ids.assign([card_id,"moon_seal"])
	if not _check(state.choose_card(card_id),"fixture active card"): return false
	state.last_battle_won=true
	if mode!="major_upgrade":
		state.claimed_upgrade_tiers.append(state.get_active_card().tier)
	var initial: String=save_script.initial_reward_phase(state)
	if not _check(initial==("death_wager" if mode=="bonus_upgrade" else mode),"pure initial classification"): return false
	var before: Dictionary=save.snapshot(state)
	if not _check(save_script.initial_reward_phase(state)==initial and save.snapshot(state).state==before.state and _receipt(save.snapshot(state)).rng==_receipt(before).rng,"classification consumes no RNG/state"): return false
	# Schema 3 legacy blank phase stays accepted, including uncached first offers.
	if not _check(save.write_slot(state,save_script.REWARD,"" if route=="legacy" else initial),"victory checkpoint fixture"): return false
	if not _check(save.read_slot(state).phase==("" if route=="legacy" else initial),"immediate pre-mount phase"): return false
	menu.timer=0.0
	if route in ["immediate","legacy"]:
		if not await _main_continue(initial): return false
	else:
		transition.change_to(save_script.REWARD)
		if not await _ready_scene(save_script.REWARD,initial): return false
	var mounted := _saved_choice(initial)
	if mounted.is_empty(): return false
	if mode=="bonus_upgrade":
		if not _choose(2): return false
		if not _check(menu.safe_scene().is_empty(),"in-flight wager choice unsafe"): return false
		if not await _ready_scene(save_script.REWARD,mode): return false
	return true
