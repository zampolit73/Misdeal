extends "res://scripts/dev/act1_control_run.gd"

const WELL := "whispering_well"
const ALTAR := "black_altar"
var held_at := 0
var returned_at := 0
var watched := -1
var swap_slot := 0
var last_pair := []
var captured := false
var stopping := false

func _choose_control_offer(options: Array, fallback: Array) -> Array:
	if state.has_held_card():
		for item in options:
			if item[1].card_id!=ALTAR:return item
	for item in options:
		if item[1].card_id==WELL or (item[1].card_id==ALTAR and held_at>0 and not state.has_held_card()): return item
	return fallback

func _stop(reason: String) -> bool:
	if not stopping:
		stopping = true
		print("ROUTE ",run_seed," ",reason," ",held_at," ",returned_at," ",swap_slot," ",state.event_outcomes," ",selected)
		quit(0)
	return true

func _control_scene_action(s: Node, path: String) -> bool:
	if stopping: return true
	if path=="act_choice" and state.active_card_id==ALTAR and not s.resolved:
		if s.leave_button.visible:
			_click(s.leave_button,"altar_leave")
			return true
	if path!="table":return false
	var slot: int=state.cards_resolved+1
	if slot!=watched:
		watched=slot
		if state.has_pending_wizard_meddling() and state.wizard_memory_pending_event=="held_card_return" and pair_has_altar() and not captured:
			var slot_save:RefCounted=load("res://scripts/core/run_save_service.gd").new()
			slot_save.path=OS.get_environment("SNAPFILE")
			assert(not slot_save.path.is_empty() and slot_save.write_slot(state))
			print("SAVED ",slot_save.path)
			captured=true
		print("DRAW ",slot," ",state.current_offer_ids," ",state.wizard_meddling_slots," ",state.wizard_meddling_original_id," -> ",state.wizard_meddling_replacement_id," due ",state.held_card_return_at)
		if state.has_pending_wizard_meddling(): swap_slot=slot
	if s.get_node_or_null("CampStop")!=null or s.has_table_modal() or s.wager_root.visible or not s.can_open_table_modal():return false
	var pair:Array=state.current_offer_ids.duplicate()
	if pair!=last_pair:
		print("READY ",slot," ",pair," held ",state.held_card_id," pending ",state.wizard_memory_pending_event," line ",s.default_wizard_line)
		last_pair=pair
	if not selected.has(WELL) and slot>=4 and not pair.has(WELL):return _stop("miss-well")
	if slot>8 and held_at==0:return _stop("miss-altar")
	if pair.has(ALTAR) and selected.has(WELL):
		if held_at==0:
			var btn:Button=s.hold_a_button if pair[0]==ALTAR else s.hold_b_button
			if _click(btn,"hold_altar"):held_at=slot
			return true
		if slot>held_at and not state.has_held_card(): returned_at=slot
	if selected.has(ALTAR):return _stop("finished")
	if slot>=12:return _stop("late")
	return false

func pair_has_altar()->bool:
	return ALTAR in state.current_offer_ids
