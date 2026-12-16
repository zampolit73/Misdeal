extends "res://scripts/dev/act1_control_run.gd"
var did_hold:=false
var did_wager:=false
var resolved_at:=0
var held:="whispering_well"

func _choose_control_offer(options:Array, fallback:Array) -> Array:
 for item in options:
  if state.has_held_card() and item[1].card_id!=held:return item
 return fallback

func _control_scene_action(s:Node,path:String)->bool:
 if path!="table":return false
 var slot:int=state.cards_resolved+1
 if slot>5:quit(1);return true
 if s.wager_root.visible and not did_wager:
  var choice:=OS.get_environment("BRANCH")
  print("WAGER ",slot," ",state.current_offer_ids," ",state.wizard_memory_pending_event," ",state.wizard_memory_pending_detail," ",s.wager_panel.get_node("Quote").text," ",state.defiance_refusal_count)
  var writer=load("res://scripts/core/run_save_service.gd").new()
  writer.path=OS.get_environment("SNAPFILE")
  assert(writer.write_slot(state))
  var b:Button=s.wager_accept_button if choice=="accept" else s.wager_refuse_button
  did_wager=_click(b,"wager_"+choice)
  if did_wager:resolved_at=total_frames
  return true
 if s.get_node_or_null("CampStop")!=null or s.has_table_modal() or not s.can_open_table_modal():return false
 if did_wager:
  if total_frames-resolved_at<50:return true
  print("READY ",slot," ",state.current_offer_ids," ",state.wizard_memory_pending_event," ",state.wizard_memory_counts," ",s.default_wizard_line," debt=",state.wizard_debt_active," order=",state.sacrifice_order_ready," defiance=",state.defiance_order_ready," after=",selected)
  quit()
  return true
 if not did_hold and held in state.current_offer_ids:
  did_hold=_click(s.hold_a_button if state.current_offer_ids[0]==held else s.hold_b_button,"hold")
  return true
 return false
