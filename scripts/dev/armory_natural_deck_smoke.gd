extends SceneTree
const PRINT_PROBE := preload("res://scripts/dev/card_print_probe.gd")

## 4.13: real deal-policy cohort; model-only prior resolutions are not combat evidence.
## Separate normal-profile route uses a naturally generated III offer, real Table,
## selected battle, real combat and reward. No F6 overrides or injected card IDs.
const CARD := "cursed_armory"
const ENCOUNTER := "res://resources/encounters/cursed_armory.tres"
const FORGE := "res://scenes/battle/cursed_armory/battle.tscn"
const TABLE := "res://scenes/table/table.tscn"
const REWARD := "res://scenes/reward/reward.tscn"
const SAVE_PATH := "res://scripts/core/run_save_service.gd"
const MEMORY_PATH := "res://scripts/memory/memory_profile.gd"
const ARCHIVE_PATH := "res://scripts/core/wizard_archive.gd"
const SEEDS := 96
var state: Node
var save: RefCounted
var checks := 0
var captures := ""

func _initialize() -> void:
	call_deferred("_run")

func _ok(condition: bool, message: String) -> bool:
	checks += 1
	if not condition:
		push_error("ARMORY_DECK_FAIL: "+message)
		quit(1)
	return condition

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if not _ok(OS.get_user_data_dir().begins_with("/tmp/misdeal-armory-deck-") and args.size() in [1,2],"isolated test path and arguments"):
		return
	state = root.get_node("RunState")
	save = load(SAVE_PATH).instance()
	if not _ok(state.ACT1_CARD_IDS.count(CARD)==1 and state.ACT1_CARD_IDS.has("bone_swarm") and state.get_card(CARD).target_path==ENCOUNTER,"independent live deck entry"):
		return
	if args.size()==2: captures=args[1]
	match args[0]:
		"cohort": _cohort()
		"normal": await _normal()
		_: _ok(false,"unknown mode")

func _new_run(role: String, run_seed: int) -> bool:
	seed(run_seed)
	state.reset_run()
	return state.choose_protagonist(role)

func _settle_offer() -> Array:
	# Observe the pre-intervention real offer, then resolve normal wizard choices.
	state.get_offer_cards()
	var raw: Array = state.current_offer_ids.duplicate()
	if state.has_pending_wizard_meddling():
		state.apply_pending_wizard_meddling()
	state.get_offer_cards()
	if state.has_pending_wizard_wager():
		state.decline_pending_wizard_wager()
	state.get_offer_cards()
	return raw

func _simulate_resolution(id: String) -> bool:
	# Deliberately model-only. Used to sample deals, not to claim prior win rates.
	if not state.choose_card(id): return false
	state.last_battle_won = state.get_active_card().resolution_type == "combat"
	state.complete_active_card()
	state.camp_stop.clear()
	return true

func _legacy_snapshot() -> bool:
	if not _new_run("knight",117): return false
	# Same v3 save shape and deck as before 4.13: no migration or injection.
	state.remaining_card_ids.erase(CARD)
	state.get_offer_cards()
	var data: Dictionary = save.snapshot(state,TABLE)
	if not _ok(save.validate(data,state),"pre-4.13 v3 checkpoint validates"): return false
	if not _new_run("ranger",118): return false
	if not _ok(save.apply_slot(state,data) and state.remaining_card_ids==data.state.remaining_card_ids and state.current_offer_ids==data.state.current_offer_ids and not state.remaining_card_ids.has(CARD),"older deck and offer restored verbatim"): return false
	save.loading=false
	save.resume_phase=""
	return true

func _cohort() -> void:
	if not _legacy_snapshot(): return
	var first_offer := {}
	var by_role := {}
	var appearances := 0
	var chosen_count := 0
	var rejected_count := 0
	var held_count := 0
	var returned_count := 0
	var returns_at_intervention := 0
	for role in ["knight","ranger","mage"]:
		by_role[role]=0
		for run_seed in range(1,SEEDS+1):
			if not _ok(_new_run(role,run_seed),"start cohort run"): return
			if not _ok(state.remaining_card_ids.count(CARD)==1 and not state.is_card_eligible(CARD),"new deck has one Armory, gated at I"): return
			var seen := false
			var held := false
			for pos in range(12):
				var returning: bool = state.held_card_id==CARD and state.held_card_return_at<=state.cards_resolved
				var raw := _settle_offer()
				var offer: Array = state.current_offer_ids.duplicate()
				if not _ok(not offer.is_empty() and offer.size()<=2 and (offer.size()==1 or offer[0]!=offer[1]),"valid distinct offer"): return
				if pos<2:
					if not _ok(not raw.has(CARD) and not offer.has(CARD) and not state.is_card_eligible(CARD),"Armory absent before III including Wizard replacements"): return
				if returning:
					if not _ok(raw.has(CARD) and offer.has(CARD) and not state.has_held_card(),"Fate Hold returns exact card; Wizard cannot remove it"): return
					returned_count+=1
					if state.wizard_meddling_slots.has(pos): returns_at_intervention+=1
				var chosen: String=offer[(run_seed+pos)%offer.size()]
				if offer.has(CARD):
					if not seen:
						seen=true
						appearances+=1
						by_role[role]+=1
						var key := str(pos+1)
						first_offer[key]=int(first_offer.get(key,0))+1
					if held or offer.size()==1 or run_seed%3==0:
						chosen=CARD
					elif run_seed%3==2 and state.can_hold_offer_card(CARD):
						if not _ok(state.hold_offer_card(CARD),"hold real Armory offer"): return
						held=true
						held_count+=1
						chosen=offer[1] if offer[0]==CARD else offer[0]
					else:
						chosen=offer[1] if offer[0]==CARD else offer[0]
				if not _ok(state.choose_card(chosen),"choose actual dealt card"): return
				if chosen==CARD:
					if not _ok(state.selected_encounter_path==ENCOUNTER and root.get_node("SceneTransition").cursed_armory_active(),"real canonical scene routing identity"): return
					var first: int=state.get_combat_formation_variant(CARD,2)
					if not _ok(state.get_combat_formation_variant(CARD,2)==first,"same formation on retry"): return
					chosen_count+=1
				elif offer.has(CARD) and not state.is_card_held(CARD):
					if not _ok(state.active_rejected_card_id==CARD and state.rejected_card_ids.count(CARD)==1,"ordinary rejected-card identity"): return
					rejected_count+=1
				elif offer.has(CARD):
					if not _ok(not state.rejected_card_ids.has(CARD) and not state.remaining_card_ids.has(CARD),"held card neither rejected nor duplicated in deck"): return
				state.last_battle_won=state.get_active_card().resolution_type=="combat"
				state.complete_active_card()
				state.camp_stop.clear()
				if not _ok(state.cards_resolved==pos+1 and state.resolved_card_ids.count(CARD)<=1,"one resolved position, no duplicate Armory"): return
				if chosen==CARD:
					var history: Dictionary=state.get_fate_choice_history_entry(pos)
					if not _ok(history.chosen==CARD,"Fate Spread uses real Armory ID"): return
			state.get_offer_cards()
			if not _ok(state.current_offer_ids==[state.BOSS_CARD_ID],"XIII boss preserved"): return
	if not _ok(appearances>0 and chosen_count>0 and rejected_count>0 and held_count>0 and returned_count==held_count and returns_at_intervention>0,"all Armory natural policy paths sampled"): return
	print("ARMORY_DECK_PASS ",JSON.stringify({"mode":"cohort","runs":SEEDS*3,"checks":checks,"first_offer":first_offer,"appearances_by_role":by_role,"runs_with_offer":appearances,"chosen":chosen_count,"rejected":rejected_count,"held":held_count,"returned":returned_count,"returns_at_intervention":returns_at_intervention}))
	quit(0)

func _natural_offer_seed() -> int:
	var armory_offers := 0
	for run_seed in range(1,401):
		if not _new_run("knight",run_seed): return -1
		for pos in range(2):
			_settle_offer()
			if state.current_offer_ids.is_empty() or not _simulate_resolution(state.current_offer_ids[0]): return -1
		state.get_offer_cards()
		if not state.current_offer_ids.has(CARD):
			continue
		armory_offers+=1
		# The mark is ALWAYS scheduled at II or III; resolving a marked offer
		# at II leaves a legitimate pending memory line at III. The real Table
		# consumes it. Excluding both mark and memory made the old filter
		# impossible for quiet III offers. Keep the original memory intact.
		if state.current_offer_ids.size()==2 and not state.has_pending_wizard_meddling() and not state.has_pending_wizard_wager() and state.wizard_mark_card_id.is_empty() and not state.wizard_mark_danger_active:
			print("ARMORY_DECK_SEED ",JSON.stringify({"seed":run_seed,"offer":state.current_offer_ids,"memory_line":state.wizard_memory_pending_event}))
			return run_seed
	print("ARMORY_DECK_SEED_NOT_FOUND ",JSON.stringify({"searched":400,"armory_offers":armory_offers}))
	return -1

func _frame() -> void:
	await process_frame
	if DisplayServer.get_name()=="headless":
		RenderingServer.frame_post_draw.emit()
		if root.get_node("SceneTransition")._busy: OS.delay_msec(1)

func _wait_scene(path: String) -> Node:
	var deadline := Time.get_ticks_msec()+30000
	while Time.get_ticks_msec()<deadline:
		await _frame()
		if is_instance_valid(current_scene) and current_scene.scene_file_path==path and not root.get_node("SceneTransition")._busy: return current_scene
	_ok(false,"scene timeout "+path)
	return null

func _capture(name: String) -> void:
	if captures.is_empty() or DisplayServer.get_name()=="headless": return
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	_ok(image!=null and image.save_png(captures+"/"+name+".png")==OK,"capture "+name)

func _normal() -> void:
	var run_seed := _natural_offer_seed()
	if not _ok(run_seed>0,"found actual III offer; two prefix resolutions model-only"): return
	if not _ok(not root.has_node("QAHubSession"),"normal route has no QA Hub session"): return
	# Script runners normally disable writes. Open ordinary profile filenames
	# ONLY after the hard temporary-user-data-directory guard in _run.
	save.path="user://current_run.json"
	var memory: RefCounted=load(MEMORY_PATH).instance()
	memory.path="user://memory_glass.json"
	var archive: RefCounted=load(ARCHIVE_PATH).instance()
	archive.path="user://wizard_archive.json"
	if not _ok(save.write_slot(state,TABLE),"normal profile table checkpoint"): return
	var offer: Array=state.current_offer_ids.duplicate()
	var alternative: String=offer[1] if offer[0]==CARD else offer[0]
	if not _ok(change_scene_to_file(TABLE)==OK,"open ordinary Table"): return
	var table := await _wait_scene(TABLE)
	if table==null: return
	var card_button: Button
	for i in range(3000):
		await _frame()
		if not table.can_open_table_modal(): continue
		for button: Button in table.offer_buttons:
			if button.is_visible_in_tree() and not button.disabled and button.get_meta("card_id","")==CARD:
				card_button=button
				break
		if is_instance_valid(card_button): break
	if not _ok(is_instance_valid(card_button) and state.current_offer_ids==offer and state.cards_resolved==2,"natural offer survived real Table"): return
	if not _ok(card_button.get_node("Title").text=="ПРОКЛЯТАЯ ОРУЖЕЙНАЯ" and PRINT_PROBE.matches(table, card_button, load("res://assets/pixel/card_unification_v1/qa_armory/a.webp"), "cursed_armory"),"approved card A, ordinary profile"): return
	await _capture("01_table")
	card_button.pressed.emit()
	var battle := await _wait_scene(FORGE)
	if battle==null: return
	if not _ok(battle.campaign_armory and not battle.campaign_trial and battle.original_art_ready and battle.directional_ready and battle.living_forge and battle.encounter.encounter_id==CARD and state.active_rejected_card_id==alternative,"ordinary battle scene, real identity and art"): return
	await _capture("02_battle")
	var start: Button=battle.combat_plan_controller.ui.start_button
	if not _ok(start.is_visible_in_tree() and not start.disabled,"ordinary battle start"): return
	start.pressed.emit()
	for i in range(20000):
		await _frame()
		if battle.battle_finished: break
	if not _ok(battle.battle_finished and battle.combat_elapsed>0 and state.last_battle_won and battle.continue_button.visible,"natural combat victory"): return
	if not _ok(archive.enemies.has("armory_plate") and archive.enemies.has("armory_armorer") and archive.enemies.has("armory_watchman"),"three distinct enemies recorded in ordinary archive"): return
	var elapsed: float = battle.combat_elapsed
	if not _ok(not battle.continue_button.is_visible_in_tree() and save.read_slot(state).scene == REWARD,"saved reward during final pose"): return
	for i in 120:
		await _frame()
		if battle.continue_button.is_visible_in_tree(): break
	if not _ok(battle.continue_button.is_visible_in_tree() and battle.combat_elapsed == elapsed,"victory revealed with simulation frozen"): return
	battle.continue_button.pressed.emit()
	var reward := await _wait_scene(REWARD)
	if reward==null: return
	if not _ok(save.read_slot(state).scene==REWARD,"normal reward checkpoint"): return
	await _capture("03_reward")
	for i in range(20000):
		await _frame()
		var scene := current_scene
		if scene==null: continue
		if scene.scene_file_path==TABLE and not root.has_node("TravelTransition") and not root.get_node("SceneTransition")._busy:
			var data: Dictionary=save.read_slot(state)
			var history: Dictionary=state.get_fate_choice_history_entry(2)
			if not _ok(not data.is_empty() and data.scene==TABLE and state.cards_resolved==3 and state.resolved_card_ids.count(CARD)==1 and history.chosen==CARD and history.rejected==alternative and not state.has_active_card() and not root.has_node("QAHubSession"),"normal reward, history and saved IV table"): return
			await _capture("04_table_after")
			print("ARMORY_DECK_PASS ",JSON.stringify({"mode":"normal","seed":run_seed,"checks":checks,"card":CARD,"rejected":alternative,"resolved":state.cards_resolved}))
			call_deferred("_close_replay")
			return
		if scene!=reward or reward.reward_input_locked or reward.reward_completed: continue
		var option: Button
		if is_instance_valid(reward._development):
			option=reward._development.get_node_or_null("Option0") as Button
		else:
			option=reward.reward_buttons[0]
		if is_instance_valid(option) and option.is_visible_in_tree() and not option.disabled: option.pressed.emit()
	_ok(false,"ordinary reward continuation timeout")


func _close_replay() -> void:
	# Do not exit with the table and its audio streams still running.
	unload_current_scene()
	for i in 20:
		OS.delay_msec(10)
		await process_frame
	quit(0)
