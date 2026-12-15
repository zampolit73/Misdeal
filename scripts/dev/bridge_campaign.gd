extends SceneTree
const VIS := preload("res://scripts/travel/travel_actor_visuals.gd")
var directory: String
var mode: String
var frame := 0
var captures := 0
var gap := 9999.0
var reveals := 0
var showing := false
var state: Node
var stage_id := "opening"
var seen := {}
var travel_count := 0
var live_ticks := 0

func _initialize() -> void:
	run.call_deferred()

func fail(msg: String) -> void:
	print("BRIDGE_FAIL ",mode," ",frame," ",stage_id," ",msg)
	quit(1)

func inspect_view(view: Node) -> void:
	var film: Node2D = view.road_v5
	if not is_instance_valid(film): return
	travel_count += 1
	if travel_count==1:
		print("FIRST_DRAW ",Engine.get_frames_drawn())
		if film.action!=("careful" if mode=="careful" else "rush_"+mode): fail("wrong action"); return
	if travel_count==30:
		print("TEXT ",view.caption.text," / ",view.wizard.text," ",view.caption.get_rect()," ",view.skip_button.get_rect())
	if view.caption.modulate.a<0.1:
		showing=false
		return
	if not showing:
		reveals+=1
		showing=true
	var sprites: Array = film.actors.values()
	if is_instance_valid(film.jack): sprites.append(film.jack)
	if is_instance_valid(film.waiting_layer): sprites.append(film.waiting_layer)
	for sprite: Sprite2D in sprites:
		if not sprite.visible: continue
		var im := VIS.logical_image(sprite.texture)
		var bounds := Rect2(im.get_used_rect())
		bounds.position-=Vector2(im.get_size())*0.5
		var rect: Rect2 = sprite.get_global_transform()*bounds
		if rect.end.x>view.caption.position.x and rect.position.x<view.caption.get_rect().end.x:
			gap=minf(gap,view.caption.position.y-rect.end.y)

func cleanup() -> void:
	unload_current_scene()
	for tick in 80:
		await process_frame
	quit()

func run() -> void:
	var args := OS.get_cmdline_user_args()
	directory=args[0]
	mode=args[1]
	var pet := true
	var trio := mode=="trio"
	var abandon := mode in ["leave","loot"]
	var compact := mode=="careful"
	var size := Vector2i(960,540) if compact else Vector2i(1280,720)
	root.size=size
	state=root.get_node("RunState")
	for i in 1000:
		seed(17121+i)
		state.reset_run()
		if not state.choose_protagonist("ranger" if pet else "knight"): fail("hero"); return
		if state.forced_combat_slots[0]!=1: continue
		state.get_offer_cards()
		if "rattling_bridge" in state.current_offer_ids:
			print("SEED ",17121+i," ",state.current_offer_ids)
			break
	if not "rattling_bridge" in state.current_offer_ids: fail("deal"); return
	if trio or abandon or pet:
		if not state.recruit_companion("mage","QA"): fail("mage"); return
	if pet:
		state.recruit_companion("knight","QA")
		state.set_event_outcome("jack","recruited")
	if change_scene_to_file("res://scenes/table/table.tscn")!=OK: fail("table"); return
	var wait_ticks := 0
	var active := ""
	var transition := root.get_node("SceneTransition")
	for i in 620:
		await process_frame
		await RenderingServer.frame_post_draw
		if current_scene==null: continue
		var scene := current_scene
		var view := root.get_node_or_null("TravelTransition")
		var location := "travel" if view!=null else scene.scene_file_path.get_file().get_basename()
		if location!=active:
			active=location
			wait_ticks=0
			print("AT ",frame," ",location," ",state.party_roles," ",state.current_offer_ids)
		wait_ticks+=1
		if location=="travel": inspect_view(view)
		if location=="travel":
			var shot := root.get_texture().get_image()
			if shot.get_size()!=size: fail("resolution"); return
			if shot.save_jpg(directory.path_join("%s_%04d.jpg"%[mode,captures]),0.96)!=OK: fail("write"); return
			captures+=1
		frame+=1
		if transition._busy: continue
		match stage_id:
			"opening":
				if location=="table" and wait_ticks>38 and scene.can_open_table_modal():
					var n: int = state.current_offer_ids.find("rattling_bridge")
					stage_id="event"
					scene.offer_buttons[n].pressed.emit()
			"event":
				if location=="act_choice" and wait_ticks>37:
					stage_id="result"
					if mode=="careful":
						scene.choice_c.pressed.emit()
					else:
						var gold: int = state.gold
						var hp: float = state.party_hp_bonus
						seed(0 if mode=="success" else 2)
						scene.choice_a.pressed.emit()
						if mode=="success" and (state.gold!=gold+25 or state.party_hp_bonus!=hp): fail("gold"); return
						if mode=="failure" and (state.gold!=gold or state.party_hp_bonus!=hp-20): fail("hp"); return
					print("RESULT ",scene.result_label.text)
					if not scene.resolved or scene._save_pending: fail("choice or save"); return
					if not pet and not abandon:
						if not state.has_rescue_scar("ranger") or not scene.result_label.text.contains("втроём" if trio else "вдвоём"): fail("scar or count"); return
					if abandon and (state.is_role_in_party("ranger") or (mode=="leave" and not scene.result_label.text.contains("оставляете")) or (mode=="loot" and state.gold!=20)): fail("abandon"); return
					if state.cards_resolved!=1 or state.has_jack_companion()!=pet: fail("state"); return
					wait_ticks=0
			"result":
				if wait_ticks>42:
					stage_id="return"
					scene.continue_button.pressed.emit()
			"return":
				if location=="table" and wait_ticks>46 and scene.can_open_table_modal():
					if travel_count<155 or travel_count>166 or state.cards_resolved!=1: fail("movie length or extra resolution"); return
					print("MOVIE ",travel_count," gap=",gap," reveals=",reveals)
					if reveals!=1 and not directory.contains("old-"): fail("caption interrupted"); return
					if gap<0 and not directory.contains("old-"): fail("caption clearance"); return
					if mode!="success" or directory.contains("old-"):
						print("BRIDGE_PASS ",mode)
						await cleanup()
						return
					if state.get_offer_cards()[0].resolution_type!="combat": fail("combat offer"); return
					stage_id="battle"
					scene.offer_a_button.pressed.emit()
			"battle":
				if location=="battle" and wait_ticks>44 :
					var team: Array = []
					for unit in scene.units:
						if unit.team==0: team.append(unit.visual_role)
					print("BATTLE ",team," ",state.active_card_id)
					if team.count("jack")!=int(pet) or team.count("ranger")!=1 or team.size()!=state.party_roles.size()+int(pet): fail("party"); return
					stage_id="combat"
					var ui: CanvasLayer = scene.combat_plan_controller.ui
					if not ui.start_button.is_visible_in_tree() and ui.open_plan_button.is_visible_in_tree():
						ui.open_plan_button.pressed.emit()
					if not ui.start_button.is_visible_in_tree() or ui.start_button.disabled: fail("start button"); return
					ui.start_button.pressed.emit()
					if ui.start_button.is_visible_in_tree(): fail("plan still visible"); return
			"combat":
				if scene.combat_live: live_ticks+=1
				if live_ticks>=64:
					print("BRIDGE_PASS ",mode," ",captures," ",live_ticks)
					await cleanup()
					return
	fail("timeout")
