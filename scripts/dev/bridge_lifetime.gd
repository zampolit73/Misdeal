extends SceneTree
func _initialize():
	main.call_deferred()
func main():
	var state=root.get_node("RunState")
	var mode=OS.get_cmdline_user_args()[1]
	for i in (3 if mode.ends_with("3") else 1):
		seed(17128)
		state.reset_run()
		state.choose_protagonist("knight")
		state.get_offer_cards()
		if mode.begins_with("table"):
			change_scene_to_file("res://scenes/table/table.tscn")
		if mode.begins_with("event"):
			state.choose_card("rattling_bridge")
			change_scene_to_file("res://scenes/event/act_choice.tscn")
		if mode.begins_with("battle"):
			state.recruit_companion("ranger","qa")
			state.current_offer_ids.assign(["bone_swarm","graveyard_ambush"])
			state.choose_card("bone_swarm")
			change_scene_to_file("res://scenes/battle/battle.tscn")
		if mode.begins_with("travel"):
			var ctx=load("res://scripts/travel/travel_catalog.gd").context_for("rattling_bridge","recruit",["knight","ranger"],"test",false,{"recruitment":true,"visual_action":"recruit"})
			var view=load("res://scenes/travel/travel_transition.tscn").instantiate()
			view.context=ctx
			view.use_cinematic_v5=true
			root.add_child(view)
			current_scene=view
		for t in (165 if mode.begins_with("travel") else (105 if "live" in mode else 45)):
			await process_frame
			if t==20 and "live" in mode:
				current_scene.combat_plan_controller.start_planned_battle()
			if t==20 and mode.begins_with("event"):
				current_scene.choice_a.pressed.emit()
			if t in [0,1,2,4,10,15,19,20,25,35,44,80,104,164]:
				print("POINT ",i," ",t," ",(RefCounted.new().get_instance_id()>>24)&0x7fffffffff)
		unload_current_scene()
		for t in 35:
			await process_frame
			OS.delay_msec(5)
		print("MARK ",i," ",Performance.get_monitor(Performance.OBJECT_COUNT)," ",Performance.get_monitor(Performance.OBJECT_NODE_COUNT))
	OS.delay_msec(240)
	quit()
