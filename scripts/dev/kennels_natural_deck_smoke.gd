extends SceneTree
## 5.11: real deal-policy cohort; model-only resolutions are not combat evidence.
## The separate F5 driver executes all prior deals and the target battle.
const CARD := "cursed_kennels"
const ENCOUNTER := "res://resources/encounters/cursed_kennels.tres"
const TABLE := "res://scenes/table/table.tscn"
const SAVE_PATH := "res://scripts/core/run_save_service.gd"
const SEEDS := 96
var state: Node
var save: RefCounted
var checks := 0

func _initialize() -> void:
	call_deferred("_run")

func _ok(condition: bool, message: String) -> bool:
	checks += 1
	if not condition:
		push_error("KENNELS_DECK_FAIL: "+message)
		quit(1)
	return condition

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if not _ok(OS.get_user_data_dir().begins_with("/tmp/misdeal-kennels-deck-") and args.is_empty(),"isolated test path and arguments"):
		return
	state = root.get_node("RunState")
	save = load(SAVE_PATH).instance()
	if not _ok(state.ACT1_CARD_IDS.size()==47 and state.ACT1_CARD_IDS.count(CARD)==1 and state.ACT1_CARD_IDS.has("bone_swarm") and state.ACT1_CARD_IDS.count("cursed_armory")==1 and state.get_card(CARD).target_path==ENCOUNTER,"independent live deck entry"):
		return
	_cohort()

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
	# Same v3 save shape and deck as before 5.11: no migration or injection.
	state.remaining_card_ids.erase(CARD)
	state.get_offer_cards()
	var data: Dictionary = save.snapshot(state,TABLE)
	if not _ok(state.remaining_card_ids.size()==46, "pre-5.11 exact pool size"): return false
	if not _ok(save.validate(data,state),"pre-5.11 v3 checkpoint validates"): return false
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
			if not _ok(state.remaining_card_ids.count(CARD)==1 and not state.is_card_eligible(CARD),"new deck has one Kennels, gated at I"): return
			var seen := false
			var unique_ids: Dictionary = {}
			for id in state.remaining_card_ids: unique_ids[id]=true
			if not _ok(unique_ids.size()==47, "all original card identities preserved, no duplicates"): return
			var held := false
			for pos in range(12):
				var returning: bool = state.held_card_id==CARD and state.held_card_return_at<=state.cards_resolved
				var raw := _settle_offer()
				var offer: Array = state.current_offer_ids.duplicate()
				if not _ok(not offer.is_empty() and offer.size()<=2 and (offer.size()==1 or offer[0]!=offer[1]),"valid distinct offer"): return
				if pos<2:
					if not _ok(not raw.has(CARD) and not offer.has(CARD) and not state.is_card_eligible(CARD),"Kennels absent before III including Wizard replacements"): return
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
						if not _ok(state.hold_offer_card(CARD),"hold real Kennels offer"): return
						held=true
						held_count+=1
						chosen=offer[1] if offer[0]==CARD else offer[0]
					else:
						chosen=offer[1] if offer[0]==CARD else offer[0]
				if not _ok(state.choose_card(chosen),"choose actual dealt card"): return
				if chosen==CARD:
					if not _ok(state.selected_encounter_path==ENCOUNTER and root.get_node("SceneTransition").cursed_kennels_active(),"real canonical scene routing identity"): return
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
				if not _ok(state.cards_resolved==pos+1 and state.resolved_card_ids.count(CARD)<=1,"one resolved position, no duplicate Kennels"): return
				if chosen==CARD:
					var history: Dictionary=state.get_fate_choice_history_entry(pos)
					if not _ok(history.chosen==CARD,"Fate Spread uses real Kennels ID"): return
			state.get_offer_cards()
			if not _ok(state.current_offer_ids==[state.BOSS_CARD_ID],"XIII boss preserved"): return
	if not _ok(appearances>0 and appearances<SEEDS*3 and chosen_count>0 and rejected_count>0 and held_count>0 and returned_count==held_count and returns_at_intervention>0,"all Kennels natural policy paths sampled"): return
	print("KENNELS_DECK_PASS ",JSON.stringify({"mode":"cohort","runs":SEEDS*3,"checks":checks,"first_offer":first_offer,"appearances_by_role":by_role,"runs_with_offer":appearances,"chosen":chosen_count,"rejected":rejected_count,"held":held_count,"returned":returned_count,"returns_at_intervention":returns_at_intervention}))
	quit(0)
