extends SceneTree
# External control-run driver; no gameplay writes and no injected outcomes.
var role := "knight"
var run_seed := 29001
var policy := "baseline"
var boss_plan := "assault"
var last_boss_plan_scene := -1
const RECRUIT_CARDS := {"ash_rest": "ranger", "rattling_bridge": "ranger", "whispering_well": "mage", "black_altar": "mage", "chained_prisoner": "knight", "last_camp": "knight"}
var state: Node
var scene_key := -1
var scene_frames := 0
var total_frames := 0
var action_frame := -100
var last_travel := -1
var last_result := -1
var last_battle_start := -1
var last_progress := -1
var battles := 0
var wins := 0
var travel_count := 0
var selected := []
var battle_results := []
var last_deals := 0
var _historical_pool_prepared := false
var _control_exit_pending := false

func _initialize() -> void:
	call_deferred("_run")

func _log(kind: String, fields: Dictionary = {}) -> void:
	var data := {"kind":kind,"role":role,"seed":run_seed,"policy":policy,"boss_plan":boss_plan,"frame":total_frames}
	data.merge(fields,true)
	print("CONTROL "+JSON.stringify(data))

func _snapshot() -> Dictionary:
	# Read-only build evidence from the actual campaign, not a simulated reward.
	var build: Dictionary = {}
	for key in ["party_hp_bonus","party_damage_bonus","hero_upgrade_ids","artifact_ids","rescue_scar_roles","last_deal_hp_penalty","event_outcomes","wizard_debt_active","wizard_mark_danger_active","starting_style","oath_rank","hero_fates","wizard_wagers_accepted","wizard_memory_counts"]:
		var value: Variant = state.get(key)
		build[key] = value.duplicate(true) if value is Array or value is Dictionary else value
	var effective := {}
	for hero in state.party_roles:
		effective[hero] = state.get_effective_hero_stats(hero)
	build["effective"] = effective
	build["reckoning_profile"] = state.get_act1_reckoning_profile()
	return {"slot":state.cards_resolved,"party":state.party_roles.duplicate(),"gold":state.gold,"hp":state.hero_current_hp.duplicate(),"card":state.active_card_id,"boss":state.boss_defeated,"failed":state.run_failed,"build":build}

func _click(button: Variant, kind: String, data: Dictionary = {}) -> bool:
	if not is_instance_valid(button) or not button is Button or not button.is_visible_in_tree() or button.disabled: return false
	if total_frames-action_frame<20: return false
	action_frame=total_frames
	var d := data.duplicate()
	d["button"]=button.name
	d["text"]=button.text
	_log(kind,d)
	button.pressed.emit()
	return true

func _first(buttons: Array, kind: String, data: Dictionary = {}) -> bool:
	for b in buttons:
		if _click(b,kind,data): return true
	return false

func _finish(status: String) -> void:
	_log("summary",{"status":status,"state":_snapshot(),"battles":battles,"wins":wins,"last_deals":last_deals,"travel":travel_count,"selected":selected,"battle_results":battle_results,"reason":state.run_end_reason})
	_request_control_exit(0 if status=="ended" else 1)

# QA-only: fixed-fps headless gameplay can outrun the wall-clock mixer.
# A subclass can request a terminal drain after the last recorded action.
func _control_exit_drain_enabled() -> bool:
	return false

func _request_control_exit(code: int) -> void:
	if not _control_exit_drain_enabled():
		quit(code)
		return
	if _control_exit_pending:
		return
	_control_exit_pending = true
	# A no-offer probe may still record the current frame's ordinary deal,
	# exactly as with SceneTree.quit(); never advance the driver another frame.
	call_deferred("_drain_control_exit", code)

func _drain_control_exit(code: int) -> void:
	paused = true
	var voices := 0
	for kind in ["AudioStreamPlayer", "AudioStreamPlayer2D", "AudioStreamPlayer3D"]:
		for voice in root.find_children("*", kind, true, false):
			voice.process_mode = Node.PROCESS_MODE_ALWAYS
			voice.stop()
			voice.stream = null
			voices += 1
	var deadline := Time.get_ticks_msec() + 2000
	while Time.get_ticks_msec() < deadline:
		await process_frame
		OS.delay_msec(5)
		if DisplayServer.get_name()=="headless": RenderingServer.frame_post_draw.emit()
	print("QA_EXIT_DRAIN ", JSON.stringify({"voices": voices, "wall_ms": 2000}))
	quit(code)

func _choose_control_offer(_options: Array, default_pick: Array) -> Array:
	return default_pick

# Historical pre-5.11 diagnostics replay the 46-card pool. Ordinary F5 runs never opt in.
func _use_pre_kennels_pool() -> bool:
	return false

# Optional QA-only observer; ordinary control runs never intercept actions.
func _control_scene_action(_scene: Node, _path: String) -> bool:
	return false

func _configure_random() -> bool:
	return true

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size()>=1: role=args[0]
	if args.size()>=2: run_seed=int(args[1])
	if args.size()>=3: policy=args[2]
	if args.size()>=4: boss_plan=args[3]
	if policy not in ["baseline", "recruit"] or boss_plan not in ["assault", "staged"]:
		push_error("Unknown driver policy: "+policy)
		quit(2)
		return
	if not OS.get_user_data_dir().begins_with("/tmp/misdeal-control-"):
		push_error("Control run requires isolated user-data dir: "+OS.get_user_data_dir())
		quit(2)
		return
	state=root.get_node("RunState")
	load("res://scripts/core/run_save_service.gd").instance().path="user://current_run.json"
	load("res://scripts/memory/memory_profile.gd").instance().open_profile("user://memory_glass.json")
	load("res://scripts/core/wizard_archive.gd").instance().open_profile("user://wizard_archive.json")
	seed(run_seed)
	if not _configure_random():
		quit(2)
		return
	_log("begin",{"user_data":OS.get_user_data_dir(),"rules":"Recruit policy prioritizes naturally offered eligible companion encounters, gold rescue if possible; otherwise existing baseline choices. Both use default plans, decline wager, accept Last Deal if offered."})
	change_scene_to_file("res://scenes/main/main.tscn")
	while total_frames<500000:
		await process_frame
		if _control_exit_pending:
			return
		total_frames+=1
		# Match the existing release QA observer in headless mode.
		if DisplayServer.get_name()=="headless": RenderingServer.frame_post_draw.emit()
		var s := current_scene
		if s==null: continue
		var id: int = s.get_instance_id()
		if id!=scene_key:
			scene_key=id
			scene_frames=0
			_log("scene",{"path":s.scene_file_path,"state":_snapshot()})
		scene_frames+=1
		var travel := root.get_node_or_null("TravelTransition")
		if is_instance_valid(travel):
			if travel.get_instance_id()!=last_travel:
				last_travel=travel.get_instance_id()
				travel_count+=1
				_log("travel",{"context":travel.context,"duration":travel.duration(),"v5":is_instance_valid(travel.road_v5) or is_instance_valid(travel.rescue_v5) or is_instance_valid(travel.forge_v5) or is_instance_valid(travel.merchant_v5) or is_instance_valid(travel.camp_v5) or is_instance_valid(travel.relic_v5) or is_instance_valid(travel.ritual_v5) or is_instance_valid(travel.final_v5)})
			continue
		if scene_frames<25 or root.get_node("SceneTransition")._busy: continue
		var path := s.scene_file_path.get_file().get_basename()
		if path == "class_select" and _use_pre_kennels_pool() and not _historical_pool_prepared:
			if not state.current_offer_ids.is_empty() or state.cards_resolved != 0 or state.has_chosen_protagonist() or state.remaining_card_ids.count("cursed_kennels") != 1:
				push_error("CONTROL: cannot replay historical pool before the first deal")
				quit(1)
				return
			state.remaining_card_ids.erase("cursed_kennels")
			_historical_pool_prepared = true
			_log("historical_pool", {"ids":state.remaining_card_ids.duplicate(),"count":state.remaining_card_ids.size()})
		if _control_scene_action(s, path): continue
		match path:
			"main": _click(s.start_button,"new_game")
			"intro":
				if not s.transitioning: _click(s.skip_button,"intro_skip")
			"class_select":
				if s.selected_role!=role: _click(s.card_buttons[role],"hero")
				else: _click(s.confirm_button,"confirm_hero")
			"table":
				if state.cards_resolved!=last_progress:
					last_progress=state.cards_resolved
					_log("checkpoint",_snapshot())
				var camp := s.get_node_or_null("CampStop")
				if scene_frames in [400,1500,5000]:
					_log("table_debug",{"camp":state.camp_stop,"node":camp!=null,"locked":s.selection_locked,"deal":s.deal_in_progress,"wager":s.wager_root.visible,"meddling":state.has_pending_wizard_meddling(),"pending_wager":state.has_pending_wizard_wager(),"modal":s.has_table_modal(),"paused":paused,"offers":s.offer_buttons.map(func(b):return [b.visible,b.is_visible_in_tree(),b.disabled,str(b.get_meta("card_id",""))]),"save_error":load("res://scripts/core/run_save_service.gd").instance().error_message})
				if camp!=null:
					if not _first(camp._action_buttons,"camp",_snapshot()) and is_instance_valid(camp._merchant):
						_click(camp._merchant._leave,"merchant_leave",_snapshot())
				elif s.has_table_modal():
					var modal: Node = s._table_modal
					_click(modal.get_node_or_null("Frame/Close"),"milestone_close",{"slot":state.cards_resolved})
				elif s.wager_root.visible:
					_click(s.wager_refuse_button,"wager_refuse",_snapshot())
				elif s.can_open_table_modal():
					var options: Array = []
					for b in s.offer_buttons:
						if b.is_visible_in_tree() and not b.disabled:
							var card_id := str(b.get_meta("card_id",""))
							var card: Resource = state.get_card(card_id)
							if card!=null: options.append([b,card])
					if not options.is_empty():
						var pick: Array = options[0]
						for option in options:
							if option[1].resolution_type!="combat": pick=option;break
						if policy=="recruit":
							for option in options:
								var candidate: String = RECRUIT_CARDS.get(option[1].card_id, "")
								if not candidate.is_empty() and state.can_recruit_companion(candidate):
									pick=option
									break
						pick = _choose_control_offer(options, pick)
						var offers := []
						for option in options: offers.append(option[1].card_id)
						if _click(pick[0],"deal",{"slot":state.cards_resolved+1,"offered":offers,"chosen":pick[1].card_id,"state":_snapshot()}):
							selected.append(pick[1].card_id)
			"act_choice":
				if s.resolved: _click(s.continue_button,"event_continue",_snapshot())
				else:
					var choices: Array = [s.choice_a,s.choice_b,s.choice_c,s.leave_button]
					var cardid: String = state.active_card_id
					var recruits := RECRUIT_CARDS if policy=="recruit" else {"black_altar":"mage","last_camp":"knight","chained_prisoner":"knight","rattling_bridge":"ranger"}
					if recruits.has(cardid) and state.can_recruit_companion(recruits[cardid]):
						if policy=="baseline" and role=="knight": choices=[s.choice_c,s.leave_button,s.choice_a,s.choice_b]
						else: choices=[s.choice_b,s.choice_a,s.choice_c,s.leave_button] if cardid in ["black_altar","last_camp"] else [s.choice_a,s.choice_b,s.choice_c,s.leave_button]
					_first(choices,"event_choice",_snapshot())
			"whispering_well":
				var choices: Array = [s.pay_button,s.accept_button,s.leave_button]
				if policy=="baseline" and role=="knight" and state.can_recruit_companion("mage"): choices=[s.leave_button]
				_first(choices,"well_choice",_snapshot())
			"prototype_card": _click(s.continue_button,"prototype_continue",_snapshot())
			"battle":
				if s.warden_intro!=null: pass # let the intro play, no forced state
				elif s.battle_finished:
					if last_result!=id:
						last_result=id
						var d := _snapshot()
						d["won"]=state.last_battle_won
						d["seconds"]=s.combat_elapsed
						d["encounter"]=s.encounter.encounter_id
						d["units"]=[]
						for u in s.units:
							if u.team==0: d.units.append({"role":u.visual_role,"hp":u.hp,"alive":u.alive})
						battle_results.append(d)
						_log("battle_result",d)
						if state.last_battle_won: wins+=1
					if state.last_battle_won:
						_click(s.continue_button,"battle_continue")
					elif state.last_deal_pending:
						if _click(s.last_deal_accept_button,"last_deal_accept",_snapshot()): last_deals+=1
					else:
						_click(s.last_deal_refuse_button,"defeat_end",_snapshot())
				elif s.wave_intermission or not s.combat_started:
					var driver: Node = s.combat_plan_controller
					if driver!=null:
						if s.encounter.encounter_id == "bone_warden" and last_boss_plan_scene != id and driver.ui.start_button.is_visible_in_tree() and not driver.ui.start_button.disabled:
							last_boss_plan_scene = id
							if boss_plan == "staged":
								load("res://scripts/battle/planning/battle_plan_presets.gd").apply(driver.plans, boss_plan)
							_log("boss_plan", {"plan":boss_plan, "state":_snapshot()})
						if _click(driver.ui.start_button,"battle_start",{"encounter":s.encounter.encounter_id,"wave":s.wave_intermission,"state":_snapshot()}):
							if not s.wave_intermission and id!=last_battle_start: battles+=1;last_battle_start=id
						elif driver.ui.field.visible:
							_click(driver.ui.open_plan_button,"open_plan")
					elif _click(s.fight_button,"classic_fight",_snapshot()):
						if id!=last_battle_start: battles+=1;last_battle_start=id
			"reward":
				if is_instance_valid(s._relic_receipt):
					_click(s._relic_receipt._continue,"reward_receipt",_snapshot())
				elif not s.reward_input_locked and not s.reward_completed:
					if is_instance_valid(s._elite_trophy):
						_click(s._elite_trophy._confirm,"reward",{"mode":s.reward_mode,"id":s.option_ids[s._elite_trophy._selected],"state":_snapshot()})
					else:
						for i in s.reward_buttons.size():
							if i>=s.option_ids.size() or str(s.option_ids[i]).is_empty(): continue
							var btn: Variant = s.reward_buttons[i]
							if is_instance_valid(s._development): btn=s._development.get_node_or_null("Option%d"%i)
							elif is_instance_valid(s._death_wager): btn=s._death_wager._buttons[i] if i<s._death_wager._buttons.size() else null
							if _click(btn,"reward",{"mode":s.reward_mode,"id":s.option_ids[i],"state":_snapshot()}): break
			"run_end":
				if state.is_run_complete():
					_finish("ended")
					return
				_finish("invalid_end")
				return
		if scene_frames>80000:
			_log("timeout",{"scene":s.scene_file_path,"state":_snapshot()})
			_finish("timeout")
			return
	_finish("total_timeout")
