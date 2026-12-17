extends "res://scripts/dev/act1_control_run.gd"
var held:=""
var tried:=false
func _choose_control_offer(options:Array, fallback:Array) -> Array:
 for item in options:
  if state.has_held_card() and item[1].card_id!=held:return item
 return fallback

func _control_scene_action(s:Node,path:String)->bool:
 if path!="table":return false
 var slot:int=state.cards_resolved
 if not tried:
  tried=true
  print("PLAN ",run_seed," ",state.forced_combat_slots," ",state.wizard_meddling_slots," ",state.wizard_wager_slots," ",state.wizard_mark_slots," ",state.current_offer_ids)
  if state.forced_combat_slots[0]!=1 or state.wizard_wager_slots[0]!=3 or state.wizard_mark_slots[0]!=2:
   quit()
   return true
 if slot>2:quit(1);return true
 if s.get_node_or_null("CampStop")!=null or s.has_table_modal() or not s.can_open_table_modal():return false
 if slot==0 and held.is_empty():
  var k:=int(OS.get_environment("HOLD_INDEX"))
  held=state.current_offer_ids[k]
  return _click(s.hold_a_button if k==0 else s.hold_b_button,"hold")
 if slot==2:
  var index:int=state.current_offer_ids.find(state.wizard_mark_card_id)
  print("FOUND ",run_seed," ",held," ",state.current_offer_ids," ",index," ",s.default_wizard_line," ",state.wizard_memory_pending_event," ",selected)
  var writer=load("res://scripts/core/run_save_service.gd").new()
  writer.path=OS.get_environment("SNAPFILE")
  assert(writer.write_slot(state))
  var b:Button=s.offer_buttons[index]
  b.grab_focus()
  print("FOCUS ",s.wizard_line.text)
  s._on_offer_button_mouse_entered(b)
  print("HOVER ",s.wizard_line.text)
  quit()
  return true
 return false
