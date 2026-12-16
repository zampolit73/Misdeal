extends SceneTree
var state: Node
var save: RefCounted
var out: String
var mode: String
var route: String
var finishes := 0
var tables := 0
var transition: Node
const TABLE := "res://scenes/table/table.tscn"

func _initialize() -> void:
	run.call_deferred()

func shot(label: String) -> void:
	if DisplayServer.get_name()=="headless": return
	var img := root.get_texture().get_image()
	assert(img.save_png(out.path_join("%s-%s-%s.png"%[mode,route,label]))==OK)

func verify(data: Dictionary) -> void:
	assert(data.scene == TABLE)
	assert(data.state.whispering_well_resolved and data.state.cards_resolved==1)
	assert(data.state.resolved_card_ids.count("whispering_well")==1)
	assert(data.state.event_outcomes.get("whispering_well","")==mode)
	assert(data.state.gold==(25 if mode=="rescue_gold" else 50))
	assert(("mage" in data.state.rescue_scar_roles)==(mode=="rescue_blood"))
	var wanted := "lost" if mode=="leave_lost" else ("protagonist" if mode=="leave" else "joined")
	assert(data.state.hero_fates.mage==wanted)
	assert(("mage" in data.state.party_roles)==(wanted!="lost"))
	var bridge: Script = load("res://scripts/core/act2_gateway_handoff.gd")
	assert(bridge._well(data.state,state)==("" if mode=="leave" else mode))

func run() -> void:
	var args := OS.get_cmdline_user_args()
	out=args[0]
	mode=args[1]
	route=args[2]
	if DisplayServer.get_name()=="headless":
		process_frame.connect(func() -> void: RenderingServer.frame_post_draw.emit())
	state=root.get_node("RunState")
	transition=root.get_node("SceneTransition")
	save=load("res://scripts/core/run_save_service.gd").instance()
	save.path="user://well-return-test.json"
	var resume := route.begins_with("resume")
	var restored_offers: Array = []
	if resume:
		var data: Dictionary=save.read_slot(state)
		verify(data)
		restored_offers=data.state.current_offer_ids.duplicate()
		assert(restored_offers.is_empty()==(route=="resume_result"))
		assert(change_scene_to_file("res://scenes/main/main.tscn")==OK)
	else:
		seed(17127)
		state.reset_run()
		assert(state.choose_protagonist("mage" if mode=="leave" else "knight"))
		state.gold=50
		state.get_offer_cards()
		assert("whispering_well" in state.current_offer_ids)
		assert(change_scene_to_file(TABLE)==OK)
	var phase := "menu" if resume else "start"
	var active := ""
	var ticks := 0
	var started := false
	for i in 640:
		await process_frame
		if DisplayServer.get_name()!="headless": await RenderingServer.frame_post_draw
		if current_scene==null: continue
		var film := root.get_node_or_null("TravelTransition")
		var scene := current_scene
		var here := "travel" if film!=null else scene.scene_file_path.get_file().get_basename()
		if here!=active:
			ticks=0
			active=here
			if here=="table" and phase=="return": tables+=1
			print("AT ",i," ",here," ",phase)
		ticks+=1
		if resume: assert(film==null)
		if transition._busy: continue
		match phase:
			"menu":
				if ticks>=22:
					var button:Button=scene.get_node("ContinueButton")
					assert(not button.disabled)
					phase="return"
					button.pressed.emit()
			"start":
				if ticks>=42 and scene.can_open_table_modal():
					phase="event"
					scene.offer_buttons[state.current_offer_ids.find("whispering_well")].pressed.emit()
			"event":
				if here=="whispering_well" and ticks>=28:
					var button:Button=scene.leave_button
					if mode=="rescue_gold": button=scene.pay_button
					if mode=="rescue_blood": button=scene.accept_button
					assert(not button.disabled)
					button.pressed.emit()
					button.pressed.emit()
					assert(scene._resolved and not scene._save_pending)
					var checkpoint:Dictionary=save.read_slot(state)
					verify(checkpoint)
					assert(checkpoint.state.current_offer_ids.is_empty())
					if route=="watch":
						assert(DirAccess.copy_absolute(save.path,"user://result.json")==OK)
					phase="result"
					ticks=0
			"result":
				if ticks>=20:
					phase="return"
					scene.continue_button.pressed.emit()
					scene.continue_button.pressed.emit()
			"return":
				if here=="travel":
					if not started:
						assert(film.road_v5.action==mode)
						assert(film.context.outcome_id==mode)
						started=true
						film.finished.connect(func(): finishes+=1)
					if film.elapsed>=3.41 and film.elapsed<3.46 and not film.done:
						shot("mid")
						if route=="esc":
							var key:=InputEventKey.new()
							key.pressed=true
							key.keycode=KEY_ESCAPE
							root.push_input(key,true)
							root.push_input(key,true)
							assert(film.done)
						elif route=="button":
							film.skip_button.pressed.emit()
							film.skip_button.pressed.emit()
							assert(film.done)
				elif here=="table" and ticks>=52:
					assert(not paused and not transition._veil.visible and scene.can_open_table_modal())
					assert(finishes==(0 if resume else 1) and tables==1)
					assert(scene.offer_buttons[0].visible and not scene.offer_buttons[0].disabled)
					assert(root.get_node("RunMenu").menu==null)
					var disk: Dictionary=save.read_slot(state)
					verify(disk)
					assert(not state.current_offer_ids.is_empty() and disk.state.current_offer_ids==state.current_offer_ids)
					if route=="resume_table": assert(restored_offers==state.current_offer_ids)
					var line:String=scene.default_wizard_line
					var words: String={"leave_lost":"держался за край","rescue_gold":"монет. Сколько","rescue_blood":"Шёпот, кажется","leave":""}[mode]
					if not words.is_empty():
						assert(line.contains(words)==(route!="resume_table"))
					assert(state.wizard_memory_pending_event.is_empty())
					shot("table")
					print("WELL_RETURN_PASS ",mode," ",route," ",state.current_offer_ids," ",line)
					await scene.get_node("TableAudio").release_for_exit()
					quit()
					return
	push_error("timeout "+mode+" "+phase)
	quit(1)
