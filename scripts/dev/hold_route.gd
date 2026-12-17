extends "res://scripts/dev/act1_control_run.gd"
var held:=""
var at:=-1
var checked:=false
func _choose_control_offer(options:Array, fallback:Array) -> Array:
 for item in options:
  if state.has_held_card() and item[1].card_id!=held:return item
 return fallback
func _control_scene_action(s:Node,path:String)->bool:
 if path!="table" or s.get_node_or_null("CampStop")!=null or not s.can_open_table_modal():return false
 var slot:int=state.cards_resolved
 if slot>7:quit();return true
 if at<0 and not state.wizard_mark_card_id.is_empty():
  held=state.wizard_mark_card_id
  at=slot
  var index:int=state.current_offer_ids.find(held)
  var b:Button=s.hold_a_button if index==0 else s.hold_b_button
  var save=load("res://scripts/core/run_save_service.gd").new()
  save.path=OS.get_environment("SNAPFILE")
  assert(save.write_slot(state))
  b.grab_focus()
  print("BEFORE ",slot+1," ",state.current_offer_ids," ",held," ",s.wizard_line.text," ",state.gold)
  return _click(b,"seal_hold")
 if slot==at and not checked:
  checked=true
  print("HELD ",state.held_card_id," ",state.wizard_mark_card_id," ",state.defiance_refusal_count," ",state.gold," ",s.wizard_line.text)
  s._restore_wizard_line()
  print("RESTORE ",s.wizard_line.text)
 if at>=0 and slot>at and state.current_offer_ids.has(held):
  print("BACK ",slot+1," ",state.current_offer_ids," ",state.wizard_mark_card_id," ",state.get_wizard_memory_count("wizard_mark_decline")," ",state.get_wizard_memory_count("held_card_return")," ",s.default_wizard_line)
  quit()
  return true
 return false
