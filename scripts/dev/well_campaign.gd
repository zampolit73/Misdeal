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
	print("WELL_FAIL ",mode," ",frame," ",stage_id," ",msg)
	quit(1)

func inspect_view(view: Node) -> void:
	var film: Node2D = view.road_v5
	if not is_instance_valid(film): return
	travel_count += 1
	if travel_count==1:
		print("FIRST_DRAW ",Engine.get_frames_drawn())
		if film.action!=mode: fail("wrong action"); return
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
		if not sprite.is_visible_in_tree(): continue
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
	var pet := directory.ends_with("trio")

	var hero := "ranger" if pet else ("knight" if mode!="gift_upgrade" else "mage")
	var compact := pet
	var size := Vector2i(960,540) if compact else Vector2i(1280,720)
	root.size=size
	state=root.get_node("RunState")
	for i in 1000:
		seed(17121+i)
		state.reset_run()
		if not state.choose_protagonist(hero): fail("hero"); return
		if state.forced_combat_slots[0]!=1: continue
		state.get_offer_cards()
		if "whispering_well" in state.current_offer_ids:
			print("SEED ",17121+i," ",state.current_offer_ids)
			break
	if not "whispering_well" in state.current_offer_ids: fail("deal"); return
	state.gold=50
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
					var n: int = state.current_offer_ids.find("whispering_well")
					stage_id="event"
					scene.offer_buttons[n].pressed.emit()
			"event":
				if location=="whispering_well" and wait_ticks>37:
					stage_id="result"
					var gold: int = state.gold
					var hp: float = state.party_hp_bonus
					var prior: int = state.artifact_ids.size()
					var upgrades: int = state.hero_upgrade_ids.size()
					var choices := {"rescue_blood":scene.accept_button,"leave_lost":scene.leave_button,"pay_upgrade":scene.pay_button,"pay_relic":scene.pay_button,"rescue_gold":scene.pay_button,"gift_upgrade":scene.accept_button}
					var button: Button = choices[mode]
					if button.disabled: fail("choice disabled"); return
					button.pressed.emit()
					print("RESULT ",scene.result_label.text," gold=",state.gold-gold," hp=",state.party_hp_bonus-hp)
					if not scene._resolved or scene._save_pending: fail("choice or save"); return
					if state.gold-gold!=(-25 if mode in ["pay_relic","pay_upgrade","rescue_gold"] else 0): fail("gold"); return
					if state.party_hp_bonus-hp!=(-15.0 if mode=="gift_upgrade" else 0.0): fail("hp"); return
					if state.artifact_ids.size()!=prior+int(mode=="pay_relic"): fail("artifact count"); return
					if state.hero_upgrade_ids.size()!=upgrades+int(mode in ["pay_upgrade","gift_upgrade"]): fail("upgrade count"); return
					if mode.begins_with("rescue_") and not state.is_role_in_party("mage"): fail("mage missing"); return
					if not state.whispering_well_resolved: fail("well not resolved"); return
					print("SCAR ",state.rescue_scar_roles," penalty=",state.get_total_rescue_scar_hp_penalty())
					if state.has_rescue_scar("mage")!=(mode=="rescue_blood") or state.get_total_rescue_scar_hp_penalty()!=(12.0 if mode=="rescue_blood" else 0.0): fail("scar"); return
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
					if not state.whispering_well_resolved or not "whispering_well" in state.resolved_card_ids: fail("return outcome"); return
					if mode=="leave_lost" and (state.get_companion_fate("mage")!="lost" or state.is_role_in_party("mage") or state.can_recruit_companion("mage")): fail("lost Mage"); return
					if state.has_rescue_scar("mage")!=(mode=="rescue_blood"): fail("return scar"); return
					print("WELL_PASS ",mode)
					await cleanup()
					return
	fail("timeout")
