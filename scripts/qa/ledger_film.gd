extends "res://scripts/qa/ritual_film.gd"
## Disposable production path, with the same input times and controlled reward
## in both films. No event, animation, camera or Travel methods are mocked.
const BOOK := "blood_ledger"
const SLOTS := {"gilt":0,"ink":1,"strike":2,"latch":3,"dispute":0,"scar":1,"exhausted":1,"poor":3}

func start() -> void:
	await tree.process_frame
	var sample := OS.get_environment("SAMPLE")
	if sample=="margin":
		for k in ["dispute","scar","exhausted","poor"]:
			await _record(k,false)
			if failed: return
	else:
		await _record(sample,true)
	if failed: return
	print("LEDGER_PASS")
	tree.quit()

func _record(tag: String, movie: bool) -> void:
	var slot := int(SLOTS[tag])
	RunState.reset_run()
	seed(781)
	RunState.choose_protagonist("knight")
	if tag=="strike":
		RunState.add_next_extra_hero_upgrade("knight")
	if tag=="dispute": RunState.record_castle_fact(RunState.CASTLE_FACT_CONFLICT,"echo_crypt")
	if tag=="scar": RunState.add_rescue_scar("mage")
	if tag=="exhausted":
		for relic_id in RunState.get_available_artifact_ids(): RunState.add_artifact(relic_id)
	var last := RunState.get_last_hero_upgrade_id()
	var cash := 34 if tag=="poor" else 100
	RunState.gold = cash
	var hp := RunState.party_hp_bonus
	var items := RunState.artifact_ids.size()
	var skills := RunState.hero_upgrade_ids.size()
	RunState.current_offer_ids.assign([BOOK,"ash_rest"])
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
	if button.get_meta("card_id","")!=BOOK: return fail("wrong offer")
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
			if cards[0].disabled!=(tag=="poor") or cards[2].disabled!=(tag!="strike"): return fail("incorrect gate")
			cards[slot].grab_focus()
		if index==chosen:
			var before = props.ledger
			if before.slot!=-1 or before.has_art or before.closed>0. or before.signed_to>0. or not before.coins.is_empty(): return fail("early contract")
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
		if index==chosen+78:
			if deal.pressed_mask!=rest or deal.collected!=rest or deal.taken_touch!=rest or deal.chosen!=slot or deal.contact_error>0.012 or deal.press_error>9.0: return fail("pickup")
			for n in 4:
				if cards[n].get_node("TablePrint").visible!=(n==slot): return fail("wrong choice")
			var ledger = props.ledger
			var leave := slot==3
			var expected := ""
			if slot==0 or tag=="exhausted": expected = RunState.get_last_hero_upgrade_id()
			elif slot==1 and RunState.artifact_ids.size()>items: expected = RunState.artifact_ids.back()
			elif slot==2: expected = last
			print("LEDGER_TOUCH ",tag," ",ledger.samples," ",ledger.grip_error," nib ",ledger.trace_samples," ",ledger.trace_error," ",ledger.entry," coins ",ledger.counted," ",ledger.played.keys())
			if props.contact<=0. or ledger.samples.x<9 or ledger.samples.y<15 or ledger.grip_error.x>0.055 or ledger.grip_error.y>0.055: return fail("lost prop")
			if ledger.slot!=slot or ledger.entry!=expected or ledger.seen==leave or ledger.has_art==leave: return fail("wrong entry")
			if ledger.payment!=RunState.gold-cash or ledger.counted*5!=absi(ledger.payment) or not is_equal_approx(ledger.blood,hp-RunState.party_hp_bonus): return fail("incorrect price")
			if leave:
				if ledger.closed<0.999 or not ledger.played.has("lock") or ledger.signed_to>0. or ledger.trace_samples>0: return fail("not latched")
			elif ledger.closed>0. or ledger.trace_samples<7 or ledger.trace_error>0.003 or ledger.signed_to<0.999 or not ledger.played.has("nib"): return fail("lost nib")
			if ledger.body.visible or ledger.shadow.visible or ledger.ash.ash.visible or ledger.light.light_energy>0.: return fail("residue")
			print("KEPT ",tag," ",slot," RETURNED ",deal.collected)
			break
	if event==null or not event.resolved or RunState.has_active_card() or RunState.cards_resolved!=1: return fail("resolution")
	var price := 35 if tag=="dispute" else 40
	var cost := 10.0 if tag=="scar" else 25.0
	if RunState.gold!=cash+[-price,0,70,0][slot]: return fail("gold")
	if not is_equal_approx(RunState.party_hp_bonus,hp-(cost if slot==1 else 0.)): return fail("blood")
	if RunState.artifact_ids.size()!=items+int(slot==1 and tag!="exhausted"): return fail("relic")
	if RunState.hero_upgrade_ids.size()!=skills+int(slot==0 or tag=="exhausted")-int(slot==2): return fail("upgrade")
	if slot==2 and (last.is_empty() or RunState.hero_upgrade_ids.has(last)): return fail("wrong name")
	if RunState.get_event_outcome(BOOK)!=["gold","blood","erase",""][slot]: return fail("history")
	if not event.continue_button.visible or event.continue_button.disabled or event.travel_context.is_empty(): return fail("continue")
	print("RESULT ",tag," ",RunState.gold," ",RunState.party_hp_bonus," ",RunState.hero_upgrade_ids," ",RunState.artifact_ids," ",RunState.get_event_outcome(BOOK))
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
