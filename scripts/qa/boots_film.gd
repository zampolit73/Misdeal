extends "res://scripts/qa/ritual_film.gd"
## Disposable production path, with the same input times and controlled reward
## in both films. No event, animation, camera or Travel methods are mocked.
const BOOTS := "borrowed_boots"
const ANSWERS := ["repair","hobnails","passed"]
const HP := [0.,8.,0.]
const SPEED := [1.08,.96,1.]

func start() -> void:
	await tree.process_frame
	var sample := OS.get_environment("SAMPLE")
	if sample=="margin":
		for k in ANSWERS:
			await _record(k,false)
			if failed: return
	else:
		await _record(sample,true)
	if failed: return
	print("BOOTS_PASS")
	tree.quit()

func _record(tag: String, movie: bool) -> void:
	var slot := ANSWERS.find(tag)
	if slot<0: return fail("tag")
	seed(781)
	RunState.reset_run()
	RunState.choose_protagonist("knight" if movie else ["knight","mage","ranger"][slot])
	if not movie and slot==0:
		RunState.recruit_companion("mage","Boots fixture")
		RunState.recruit_companion("ranger","Boots fixture")
	var party := RunState.party_roles.duplicate()
	var damage := RunState.party_damage_bonus
	var speed := RunState.get_party_move_speed_multiplier()
	var cash := 35 if movie else (18 if slot==0 else 17)
	RunState.gold = cash
	var hp := RunState.party_hp_bonus
	var items := RunState.artifact_ids.size()
	var skills := RunState.hero_upgrade_ids.size()
	RunState.current_offer_ids.assign([BOOTS,"broken_crown"])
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
	if button.get_meta("card_id","")!=BOOTS: return fail("wrong offer")
	button.pressed.emit()
	var event: Node
	var first := -1
	var frame := -1
	var spills := 0
	var seats: Array[Vector3] = []
	var chosen := 80 if movie else 32
	var count := 3
	var full := (1<<count)-1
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
			if cards.size()!=count or cards[slot].disabled: return fail("unavailable")
			if cards[0].disabled!=(cash<18) or cards[1].disabled or cards[2].disabled: return fail("affordability")
			cards[slot].grab_focus()
		if index==chosen:
			if props.footwear.outcome!="" or props.footwear.kit.coins[0].visible: return fail("premature prop")
			if RunState.has_event_outcome(BOOTS): return fail("spoiler")
			if not event.presentation_action.is_empty() or RunState.gold!=cash: return fail("early result")
			if not cards[slot].has_focus() or deal.delivered!=full or (movie and deal.dealt_touch!=full): return fail("deal or focus")
			for pair in props.footwear.kit.pairs:
				seats.append(pair.position)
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
		if index>chosen and index<chosen+32 and tag=="repair":
			var prop: RefCounted = props.footwear
			# The old stack met the first fingertip but let the rest of the
			# hand cross the shaft. Check every pad in both shaft interiors.
			for finger in 5:
				var pad: Vector3 = prop.kit.pairs[1].to_local(prop.hands.pad(1,finger))
				for side: int in [-1,1]:
					if pad.y<1.08 and Vector2(pad.x-.344*side,pad.z+.068-.028*side).length()<.24: return fail("hand through boot %d %d %s"%[index-chosen,finger,pad])
			var falling := false
			for coin in prop.kit.coins:
				if coin.visible and coin.position.y>.13: falling = true
			if falling and prop.kit.purse.visible: spills += 1
		# At 24 Hz the last coin lands by 0.99 s. The purse closes at
		# 1.054 s, then the ash clears the card lane between 1.10 and 1.48 s.
		if index==chosen+26:
			var presentation: RefCounted = props.footwear
			if presentation.outcome!=tag or not presentation.scene.visible: return fail("wrong pose")
			if presentation.kit.purse.visible: return fail("purse left behind")
			if tag=="repair" and spills<6: return fail("no shower")
			if presentation.lowest<-.0001: return fail("sole below table")
			for piece in presentation.kit.coins:
				if piece.visible!=(tag=="repair"): return fail("coins")
			if (tag=="hobnails")!=(presentation.peak>.95): return fail("studs")
			for k in 2:
				# The tall pair starts farther back to clear the resting hand.
				# Check travel from each seat, including the unchosen pair.
				var seat: Vector3 = presentation.kit.pairs[k].position
				var travel := seat.z-seats[k].z
				var expected: float = [[.332,0.],[-.121,.268],[.168,.168]][slot][k]
				if absf(travel-expected)>.002: return fail("pair travel %s %d %f"%[tag,k,travel])
				if tag=="passed":
					if absf(seat.x)<1.5: return fail("mantle clearance")
					if presentation.kit.ties[k].scale.y>.72: return fail("loose tie")
		if index==chosen+36 or index==chosen+48:
			if props.footwear.scene.visible or props.footwear.outcome!=tag: return fail("boot in card lane")
		if index==chosen+78:
			var rite: RefCounted = props.footwear
			print("HAND ",tag," ",rite.samples," ",rite.grip_error," SOLE ",rite.lowest)
			for h in 2:
				if rite.samples[h]<15 or rite.grip_error[h]>.055: return fail("hand slip")
				if rite.shadows[h].visible: return fail("shadow")
			if rite.scene.visible or rite.ash.ash.visible or rite.kit.lamp.light_energy>.001: return fail("residue")
			if deal.pressed_mask!=rest or deal.collected!=rest or deal.taken_touch!=rest or deal.chosen!=slot or deal.contact_error>0.012 or deal.press_error>9.0: return fail("pickup")
			for n in count:
				if cards[n].get_node("TablePrint").visible!=(n==slot): return fail("wrong choice")
			if props.contact<=0.: return fail("no prop contact")
			print("KEPT ",tag," ",slot," RETURNED ",deal.collected)
			break
	if event==null or not event.resolved or RunState.has_active_card() or RunState.cards_resolved!=1: return fail("resolution")
	if RunState.get_event_outcome(BOOTS)!=tag or RunState.party_roles!=party: return fail("choice")
	if RunState.gold!=cash-(18 if slot==0 else 0) or not is_equal_approx(RunState.party_hp_bonus,hp+HP[slot]): return fail("cost")
	if not is_equal_approx(RunState.party_damage_bonus,damage): return fail("damage")
	if not is_equal_approx(RunState.get_party_move_speed_multiplier(),speed*SPEED[slot]): return fail("speed")
	if RunState.artifact_ids.size()!=items or RunState.hero_upgrade_ids.size()!=skills: return fail("award")
	if not event.continue_button.visible or event.continue_button.disabled or event.travel_context.is_empty(): return fail("continue")
	print("RESULT ",tag," ",RunState.gold," ",RunState.party_hp_bonus," ",RunState.get_party_move_speed_multiplier()," ",RunState.party_roles)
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
