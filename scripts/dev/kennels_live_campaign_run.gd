extends "res://scripts/dev/act1_control_run.gd"
## Real F5 flow from Main through genuine prior deals. Select Kennels only if
## actually offered on III/IV. No synthetic deck, prefix, HP, or QA resolver.
const CARD := "cursed_kennels"
const BATTLE := "res://scenes/battle/cursed_kennels/battle.tscn"
const MAIN := "res://scenes/main/main.tscn"
const TABLE := "res://scenes/table/table.tscn"
const REWARD := "res://scenes/reward/reward.tscn"
const ART := "res://assets/pixel/card_unification_v1/qa_kennels/b.webp"
var save: RefCounted
var archive: RefCounted
var target_slot := 0
var target_offer: Array = []
var target_rejected := ""
var checks := 0
var capture_dir := ""
var captured_offer := false
var captured_battle := false
var resume_reward := false
var resume_table := false
var resumed_reward := false
var resumed_table := false
var menu_clicked := false
var won := false
var formation := -1
var evidence := {}
var mounted := false
var _reward_state := {}
var _table_state := {}
var candidate_loader := false
var native_input := false
var native_presses := 0
var pointer_id := -1
var pointer_frame := -1
var pointer_started := -1
const CARRY_FIELDS := ["hero_current_hp","party_roles","gold","artifact_ids","hero_upgrade_ids","cards_resolved","resolved_card_ids","combat_formation_by_card","active_card_id","fate_choice_history","last_deal_used"]

func _ok(condition: bool, message: String) -> bool:
	checks += 1
	if not condition:
		push_error("KENNELS_LIVE_FAIL: "+message)
		quit(1)
	return condition

func _capture(name: String) -> void:
	if capture_dir.is_empty() or DisplayServer.get_name()=="headless": return
	var image := root.get_texture().get_image()
	_ok(image!=null and image.save_png(capture_dir+"/"+name+".png")==OK,"capture "+name)

func _same_carry(saved: Dictionary) -> bool:
	for key in CARRY_FIELDS:
		if state.get(key)!=saved[key]: return false
	return true

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if not _ok(args.size() in [4,5] and OS.get_user_data_dir().begins_with("/tmp/misdeal-control-"),"isolated ordinary profile"): return
	candidate_loader=preload("res://scripts/dev/qa_kennels_scene_loader.gd").enabled()
	native_input=candidate_loader and DisplayServer.get_name()=="X11"
	if args.size()==5: capture_dir=args[4]
	if native_input and not _ok(not capture_dir.is_empty() and DirAccess.dir_exists_absolute(capture_dir),"native captures directory"): return
	save=load("res://scripts/core/run_save_service.gd").instance()
	archive=load("res://scripts/core/wizard_archive.gd").instance()
	await super._run()

func _control_exit_drain_enabled() -> bool:
	return candidate_loader

func _count_native_press() -> void:
	native_presses+=1

func _click(button: Variant, kind: String, data: Dictionary = {}) -> bool:
	var actual_input: bool= native_input and (kind=="kennels_live_continue" or (kind=="deal" and data.get("chosen")==CARD) or (is_instance_valid(state) and state.active_card_id==CARD and kind in ["battle_start","battle_continue","reward","reward_receipt","last_deal_accept","defeat_end"]))
	if not actual_input:
		return super._click(button,kind,data)
	if not is_instance_valid(button) or not button is Button or not button.is_visible_in_tree() or button.disabled or total_frames-action_frame<20:
		return false
	var id: int=button.get_instance_id()
	if pointer_id>=0 and pointer_id!=id:
		var pending := instance_from_id(pointer_id) as Button
		if is_instance_valid(pending) and pending.is_visible_in_tree() and not pending.disabled:
			return false
		pointer_id=-1
	var point: Vector2=button.get_global_transform_with_canvas()*(button.size*0.5)
	if pointer_id!=id:
		pointer_id=id
		pointer_started=total_frames
		pointer_frame=total_frames
		root.warp_mouse(point)
		return false
	if total_frames-pointer_frame<3:
		return false
	var actual := root.get_mouse_position()
	if actual.distance_to(point)>1.0:
		if not _ok(total_frames-pointer_started<=90,"native pointer did not settle: "+kind):return false
		pointer_frame=total_frames
		root.warp_mouse(point)
		return false
	pointer_id=-1
	action_frame=total_frames
	var d:=data.duplicate()
	d["button"]=button.name
	d["text"]=button.text
	_log(kind,d)
	var before:=native_presses
	button.pressed.connect(_count_native_press,CONNECT_ONE_SHOT)
	var motion:=InputEventMouseMotion.new()
	motion.position=point
	root.push_input(motion,true)
	for pressed: bool in [true,false]:
		var event:=InputEventMouseButton.new()
		event.position=point
		event.button_index=MOUSE_BUTTON_LEFT
		event.pressed=pressed
		root.push_input(event,true)
	if not _ok(native_presses==before+1,"actual native button signal "+kind):
		if is_instance_valid(button) and button.pressed.is_connected(_count_native_press):
			button.pressed.disconnect(_count_native_press)
		return false
	print("KENNELS_NATIVE_PRESS ",JSON.stringify({"action":kind,"button":d.button,"index":native_presses,"point":[point.x,point.y],"actual":[actual.x,actual.y]}))
	return true

func _choose_control_offer(options: Array, default_pick: Array) -> Array:
	var position: int=state.cards_resolved+1
	for option in options:
		if option[1].card_id!=CARD: continue
		if position<3:
			_ok(false,"Kennels cannot appear on I/II")
			return default_pick
		if position not in [3,4]: return default_pick
		if not captured_offer:
			captured_offer=true
			if not _ok(not root.has_node("QAHubSession") and state.remaining_card_ids.count(CARD)==1 and state.current_offer_ids.has(CARD),"actual natural live offer"): return default_pick
			if not _ok(option[0].get_node("Title").text=="КАРАУЛЬНАЯ ПСАРНЯ" and option[0].get_node("Art").texture==load(ART),"exact approved B on ordinary Table"): return default_pick
			_capture("01_table")
		return option
	return default_pick

func _log(kind: String, fields: Dictionary = {}) -> void:
	super._log(kind,fields)
	if kind=="deal" and fields.get("chosen")==CARD:
		target_slot=int(fields.slot)
		target_offer=fields.offered.duplicate()
		evidence["pre_choice"]=fields.state
		for id in target_offer:
			if id!=CARD: target_rejected=id
		_ok(target_slot in [3,4] and selected.size()==target_slot-1,"genuine completed prefix from Main")
	if target_slot==0 or not is_instance_valid(state) or state.active_card_id!=CARD: return
	if kind=="battle_start":
		var battle := current_scene
		if not _ok(battle.scene_file_path==BATTLE and root.get_node("SceneTransition").cursed_kennels_active() and not root.get_node("SceneTransition").qa_kennels_trial_active(),"canonical ordinary Battle not a QA mount"): return
		if not _ok(battle.campaign_kennels and not battle.campaign_trial and battle.pair_art_ready and battle.living_courtyard and battle.battle_backdrop.living_enabled and battle.encounter.encounter_id==CARD,"registered B art and encounter active"): return
		if not _ok(battle.kennels_tactics.hounds.size()==2 and is_instance_valid(battle.kennels_tactics.handler) and battle.encounter.enemy_unit_paths==PackedStringArray(["res://resources/units/kennels_hound.tres","res://resources/units/kennels_hound.tres","res://resources/units/kennels_handler.tres"]),"exact distinct 2+1 roster"): return
		for hound: BattleUnit in battle.kennels_tactics.hounds:
			if not _ok(hound.unit_data.max_hp==93.0 and is_equal_approx(hound.max_hp,93.0*state.get_enemy_hp_multiplier()) and is_equal_approx(hound.hp,hound.max_hp) and is_equal_approx(hound.health_bar.max_value,hound.max_hp) and hound.qa_contact_frames!=null,"registered hound HP, bar, actual contact cels"): return
		var handler: BattleUnit=battle.kennels_tactics.handler
		if not _ok(handler.unit_data.max_hp==74.0 and is_equal_approx(handler.max_hp,74.0*state.get_enemy_hp_multiplier()),"handler unchanged"): return
		if formation<0: formation=battle.enemy_formation_variant
		if not _ok(formation==battle.enemy_formation_variant,"retry retains formation"): return
		var actual := {}
		for actor in battle.units:
			if actor.team==0 and actor.visual_role in state.party_roles:
				actual[actor.visual_role]=actor.hp
		if not _ok(actual.size()==state.party_roles.size(),"all carried humans mounted"): return
		for hero in state.party_roles:
			if not _ok(actual.has(hero) and is_equal_approx(actual[hero],state.hero_current_hp[hero]),"actual carried human HP mounted for "+hero): return
		if not mounted: evidence["mounted_hp"]=actual
		mounted=true
		if not captured_battle:
			captured_battle=true
			_capture("02_battle")
	if kind=="battle_result":
		var battle := current_scene
		if not _ok(mounted and battle.combat_elapsed>0 and archive.enemies.has("kennels_hound") and archive.enemies.has("kennels_handler"),"real battle and distinct archive entries"): return
		var tactics: Node=battle.kennels_tactics
		var row := {"won":fields.won,"seconds":fields.seconds,"humans":fields.units,"warnings":tactics.warnings,"launches":tactics.launches,"contacts":tactics.contacts,"intercepts":tactics.intercepts,"lunge_hits":tactics.lunge_hits,"lunge_damage":tactics.lunge_damage}
		if not _ok(tactics.contacts<=tactics.launches and tactics.launches<=tactics.warnings and tactics.lunge_hits<=tactics.contacts,"sequential lunge ledger"): return
		if not evidence.has("attempts"): evidence["attempts"]=[]
		evidence.attempts.append(row)
		won=fields.won
		_capture("03_result")

func _control_scene_action(scene: Node, path: String) -> bool:
	if root.has_node("QAHubSession"):
		_ok(false,"no QA Hub session in ordinary flow")
		return true
	if path=="reward" and state.active_card_id==CARD:
		if not resume_reward:
			var data: Dictionary=save.read_slot(state)
			if not _ok(won and not data.is_empty() and data.scene==REWARD and data.state.active_card_id==CARD and data.state.cards_resolved==target_slot-1,"actual reward checkpoint"): return true
			_reward_state=data.state
			resume_reward=true
			menu_clicked=false
			_capture("04_reward")
			root.get_node("SceneTransition").change_to(MAIN)
			return true
		if menu_clicked and not resumed_reward:
			resumed_reward=true
			if not _ok(state.active_card_id==CARD and state.last_battle_won and state.cards_resolved==target_slot-1 and _same_carry(_reward_state),"Main Continue returns to exact reward and carried build"): return true
	if path=="main" and (resume_reward and not resumed_reward or resume_table and not resumed_table):
		if not menu_clicked and _click(scene.get_node_or_null("ContinueButton"),"kennels_live_continue",_snapshot()): menu_clicked=true
		return true
	if path=="table":
		if target_slot==0 and state.cards_resolved>=4:
			if candidate_loader and (scene_frames<180 or scene.deal_in_progress):return true
			print("KENNELS_LIVE_NO_OFFER ",JSON.stringify({"role":role,"seed":run_seed,"policy":policy,"checks":checks,"selected":selected}))
			_request_control_exit(0)
			return true
		if target_slot>0 and state.cards_resolved==target_slot:
			var data: Dictionary=save.read_slot(state)
			if not _ok(resumed_reward and not data.is_empty() and data.scene==TABLE and data.state.cards_resolved==target_slot and data.state.resolved_card_ids.count(CARD)==1 and data.state.fate_choice_history[target_slot-1]=={"chosen":CARD,"rejected":target_rejected} and not state.has_active_card() and not state.remaining_card_ids.has(CARD),"exactly one resolution and canonical Fate/save history"): return true
			if not resume_table:
				_table_state=data.state
				resume_table=true
				menu_clicked=false
				_capture("05_table_after")
				root.get_node("SceneTransition").change_to(MAIN)
				return true
			if menu_clicked:
				if not _ok(_same_carry(_table_state),"Main Continue restores exact resolved table and carried build"): return true
				resumed_table=true
				print("KENNELS_LIVE_PASS ",JSON.stringify({"role":role,"seed":run_seed,"policy":policy,"checks":checks,"slot":target_slot,"formation":formation,"offered":target_offer,"selected":selected,"evidence":evidence,"post_hp":state.hero_current_hp,"last_deal_used":state.last_deal_used,"resume_reward":resumed_reward,"resume_table":resumed_table}))
				_request_control_exit(0)
				return true
	return false

func _finish(status: String) -> void:
	# Terminal before target resolution is not an integration pass.
	super._log("summary",{"status":status,"selected":selected,"target_slot":target_slot,"state":_snapshot()})
	print("KENNELS_LIVE_EARLY_END ",JSON.stringify({"role":role,"seed":run_seed,"policy":policy,"status":status,"slot":target_slot,"selected":selected}))
	_request_control_exit(1 if target_slot>0 or status!="ended" else 0)
