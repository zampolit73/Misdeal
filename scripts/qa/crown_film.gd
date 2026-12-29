extends "res://scripts/qa/ritual_film.gd"
## Disposable production path, with the same input times and controlled reward
## in both films. No event, animation, camera or Travel methods are mocked.
const CROWN := "broken_crown"
const SLOTS := {"wear":0,"split":1,"temper":2,"returning":3,"plain":2,"owned":3,"limit":1,"company":2}

func start() -> void:
	await tree.process_frame
	var sample := OS.get_environment("SAMPLE")
	if sample=="margin":
		for k in ["plain","owned","limit","company"]:
			await _record(k,false)
			if failed: return
	else:
		await _record(sample,true)
	if failed: return
	print("CROWN_PASS")
	tree.quit()

func _record(tag: String, movie: bool) -> void:
	var slot := int(SLOTS[tag])
	RunState.reset_run()
	seed(781)
	RunState.choose_protagonist("knight")
	if tag in ["temper","company"]: RunState.set_event_outcome("blood_ledger","blood")
	if tag=="owned": RunState.add_artifact(CROWN)
	if tag=="limit":
		for i in RunState.MAX_EXTRA_HERO_UPGRADES: RunState.add_next_extra_hero_upgrade("knight")
	if tag=="company":
		RunState.recruit_companion("mage","Crown fixture")
		RunState.add_next_extra_hero_upgrade("knight")
	var cash := 100
	RunState.gold = cash
	var hp := RunState.party_hp_bonus
	var items := RunState.artifact_ids.size()
	var skills := RunState.hero_upgrade_ids.size()
	RunState.current_offer_ids.assign([CROWN,"ash_rest"])
	tree.change_scene_to_file("res://scenes/table/table.tscn")
	await tree.scene_changed
	var table := tree.current_scene
	get_viewport().warp_mouse(Vector2(24,407))
	for i in 45:
		await tree.process_frame
		if i>15 and table.can_open_table_modal(): break
	if not table.can_open_table_modal(): return fail("locked")
	var hall := table.get_node("DealerHall")
	var camera: Camera3D = hall.camera
	var pose := camera.global_transform
	var lens := camera.fov
	print("BEFORE ",tag," ",pose," ",lens)
	var button: Button = table.offer_buttons[0]
	if button.get_meta("card_id","")!=CROWN: return fail("wrong offer")
	button.pressed.emit()
	var event: Node
	var first := -1
	var frame := -1
	var chosen := 80 if movie else 32
	var full := 15
	var rest := full^(1<<slot)
	for i in 215:
		await RenderingServer.frame_post_draw
		frame = i
		if movie: shot("%s_%03d"%[tag,i])
		if event==null:
			event = table.get_node_or_null("TableEncounter")
			if event==null: continue
			first = i
		var index := i-first
		if index>0 and (hall!=table.get_node("DealerHall") or not camera.global_transform.is_equal_approx(pose) or not is_equal_approx(camera.fov,lens)): return fail("camera drift")
		var cards: Array = event.choice_view._cards
		var deal := hall.get_node("KeeperDeal")
		var props := hall.get_node("RitualProps")
		if not movie and index==14:
			var jump := InputEventAction.new()
			jump.action = &"ui_right"
			jump.pressed = true
			get_viewport().push_input(jump,true)
			jump.pressed = false
			get_viewport().push_input(jump,true)
		if index==(58 if movie else 21):
			if cards.size()!=4 or cards[slot].disabled: return fail("unavailable")
			if cards[0].disabled!=(tag=="owned") or cards[2].disabled!=(tag=="limit"): return fail("incorrect gate")
			cards[slot].grab_focus()
		if index==chosen:
			if props.crown.slot!=-1 or props.crown.has_art or not props.crown.coins.is_empty(): return fail("preview leaked")
			if not cards[slot].has_focus() or deal.delivered!=full or (movie and deal.dealt_touch!=full): return fail("deal or focus")
			shot(tag+"_open")
			for b in cards:
				var page := b.get_node("TablePrint") as Control
				if not page.is_visible_in_tree() or not Rect2(0,0,1280,720).encloses(page.get_global_rect()): return fail("tarot bounds")
				for line in page.get_children():
					if line is Label and line.get_line_count()*line.get_line_height()>line.size.y: return fail("overflow "+line.text)
			print("IN EVENT ",tag," ",i," ",camera.global_transform)
			seed(715)
			var key := InputEventKey.new()
			key.keycode = KEY_ENTER
			key.pressed = true
			get_viewport().push_input(key,true)
			var up := key.duplicate() as InputEventKey
			up.pressed = false
			get_viewport().push_input(up,true)
		if index==chosen+50:
			var cast: RefCounted = props.crown
			if cast.slot!=slot or cast.coins.size()*5!=RunState.gold-cash: return fail("payment")
			if cast.has_art!=(slot==2) or cast.token.is_visible_in_tree()!=(slot==2): return fail("seal")
			if slot==2 and cast.imprint!=RunState.get_last_hero_upgrade_id(): return fail("wrong imprint")
			if slot==1 and cast.halves[1].position.x-cast.halves[0].position.x<1.: return fail("split")
			if slot==0 and absf(cast.halves[0].position.x)>.001: return fail("join")
			if slot==3 and cast.body.position.z>-1.9: return fail("withdraw")
		if index==chosen+78:
			print("HAND ",tag," ",props.crown.samples," ",props.crown.grip_error)
			for h in 2:
				if props.crown.grip_error[h]>.055 or props.crown.samples[h]<12: return fail("grip")
			if props.crown.body.visible or props.crown.ash.ash.visible or props.crown.shadow.visible or props.crown.light.light_energy>.001: return fail("residue")
			if deal.pressed_mask!=rest or deal.collected!=rest or deal.taken_touch!=rest or deal.chosen!=slot or deal.contact_error>0.012 or deal.press_error>9.0: return fail("pickup")
			for n in 4:
				if cards[n].get_node("TablePrint").visible!=(n==slot): return fail("wrong choice")
			if props.contact<=0.: return fail("no prop contact")
			print("KEPT ",tag," ",slot," RETURNED ",deal.collected)
			break
	if event==null or not event.resolved or RunState.has_active_card() or RunState.cards_resolved!=1: return fail("resolution")
	var bonus := 15 if tag in ["temper","company"] else 0
	if RunState.gold!=cash+[0,40,bonus,0][slot]: return fail("gold")
	if not is_equal_approx(RunState.party_hp_bonus,hp): return fail("permanent health")
	if RunState.artifact_ids.size()!=items+int(slot==0) or RunState.has_artifact(CROWN)!=(slot==0 or tag=="owned"): return fail("artifact")
	if RunState.hero_upgrade_ids.size()!=skills+int(slot==2): return fail("upgrade")
	if RunState.get_event_outcome(CROWN)!=["wear","break","melt",""][slot]: return fail("history")
	if RunState.has_blood_ledger_knowledge()!=(bonus>0): return fail("ledger")
	if not event.continue_button.visible or event.continue_button.disabled or event.travel_context.is_empty(): return fail("continue")
	print("RESULT ",tag," ",RunState.gold," ",RunState.party_hp_bonus," ",RunState.hero_upgrade_ids," ",RunState.artifact_ids," ",RunState.get_event_outcome(CROWN))
	print("RECEIPT ",event.result_label.text.replace("\n"," / "))
	if not movie: return
	event.continue_button.pressed.emit()
	var saw := false
	for i in 400:
		await RenderingServer.frame_post_draw
		frame += 1
		shot("%s_%03d"%[tag,frame])
		if i==23:
			saw = tree.root.find_children("*","Node",true,false).any(func(n: Node) -> bool: return n.scene_file_path=="res://scenes/travel/travel_transition.tscn")
			if not saw: return fail("missing live travel")
		if not is_instance_valid(event):
			if not saw: return fail("travel skipped")
			for tail in 22:
				await RenderingServer.frame_post_draw
				frame += 1
				shot("%s_%03d"%[tag,frame])
			if tree.current_scene.scene_file_path!="res://scenes/table/table.tscn": return fail("return")
			print("RETURN ",tree.current_scene.scene_file_path," ",frame)
			return
	fail("route timeout")
