extends "res://scripts/qa/ritual_film.gd"
## Disposable production path, with the same input times and controlled reward
## in both films. No event, animation, camera or Travel methods are mocked.
const BRIDGE := "rattling_bridge"
const SLOTS := {"rescue":0,"bag":1,"abandon":2,"win":0,"fall":0,"rail":1,"slow":2,"trio":0,"lost":2,"ally":1}
const PAY := {"bag":20,"win":25,"rail":15,"ally":15}
const COST := {"fall":20.,"rail":5.,"ally":5.}

func start() -> void:
	await tree.process_frame
	var sample := OS.get_environment("SAMPLE")
	if sample=="margin":
		for k in ["trio","lost","ally"]:
			await _record(k,false)
			if failed: return
	else:
		await _record(sample,true)
	if failed: return
	print("BRIDGE_PASS")
	tree.quit()

func _record(tag: String, movie: bool) -> void:
	var slot := int(SLOTS[tag])
	RunState.reset_run()
	seed(781)
	var meeting := tag in ["rescue","bag","abandon","trio"]
	RunState.choose_protagonist("knight" if meeting or tag in ["lost","ally"] else "ranger")
	if tag=="trio": RunState.recruit_companion("mage","Bridge fixture")
	if tag=="ally": RunState.recruit_companion("ranger","Bridge fixture")
	if tag=="lost": RunState.lose_companion("ranger","Bridge fixture")
	if RunState.can_recruit_companion("ranger")!=meeting: return fail("branch gate")
	var party := RunState.party_roles.duplicate()
	var fate := RunState.get_companion_fate("ranger")
	var cash := 35
	var action: String = ["recruit","loot_recruitment","abandon"][slot] if meeting else ["rush","scavenge","careful"][slot]
	RunState.gold = cash
	var hp := RunState.party_hp_bonus
	var items := RunState.artifact_ids.size()
	var skills := RunState.hero_upgrade_ids.size()
	RunState.current_offer_ids.assign([BRIDGE,"broken_crown"])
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
	if button.get_meta("card_id","")!=BRIDGE: return fail("wrong offer")
	button.pressed.emit()
	var event: Node
	var first := -1
	var frame := -1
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
			if cards.any(func(b: Button) -> bool: return b.disabled): return fail("locked option")
			cards[slot].grab_focus()
		if index==chosen:
			if not props.span.outcome.is_empty() or not props.span.coins.is_empty(): return fail("spoiler")
			if not event.presentation_action.is_empty() or RunState.gold!=cash: return fail("early result")
			if not cards[slot].has_focus() or deal.delivered!=full or (movie and deal.dealt_touch!=full): return fail("deal or focus")
			shot(tag+"_open")
			for b in cards:
				var page := b.get_node("TablePrint") as Control
				if not page.is_visible_in_tree() or not Rect2(0,0,1280,720).encloses(page.get_global_rect()): return fail("tarot bounds")
				for line in page.get_children():
					if line is Label and line.get_line_count()*line.get_line_height()>line.size.y: return fail("overflow "+line.text)
			print("IN EVENT ",tag," ",i," ",camera.global_transform)
			seed(715)
			# Only the disposable player is seeded. Exercise both real 50/50 outcomes.
			if action=="rush":
				for trial in range(700,820):
					seed(trial)
					if (randf()<.5)==(tag=="win"):
						seed(trial)
						break
			var key := InputEventKey.new()
			key.keycode = KEY_ENTER
			key.pressed = true
			get_viewport().push_input(key,true)
			var up := key.duplicate() as InputEventKey
			up.pressed = false
			get_viewport().push_input(up,true)
		if index>chosen and index<chosen+53:
			for plank: Node3D in props.span.kit.deck:
				for s: int in [-1,1]:
					if (plank.transform*Vector3(0,-.126,s*.418)).y<0.: return fail("table penetration")
		if index==chosen+49:
			var act: RefCounted = props.span
			if act.outcome!=(tag if action=="rush" else action): return fail("mismatched staging")
			if act.coins.size()*5!=int(PAY.get(tag,0)) or act.paid!=RunState.gold-cash: return fail("payout")
			for coin in act.coins:
				if not coin.visible or not is_equal_approx(coin.position.y,.027): return fail("unsettled gold")
				if absf(coin.position.x)<.6 or coin.position.z>.55: return fail("gold behind seal or Tarot")
				for other in act.coins:
					if coin!=other and coin.position.distance_to(other.position)<.284: return fail("overlapping coins")
			if action=="recruit" and not is_equal_approx(act.kit.quiver.rotation.z,PI*.5): return fail("quiver")
			if action=="loot_recruitment" and act.kit.flap.rotation.x>-1.6: return fail("bag")
			if action=="abandon" and act.kit.lights[1].light_energy>.001: return fail("abandoned bank")
			if tag=="fall" and (act.dropped<.99 or act.kit.deck[6].position.y>.25): return fail("collapse")
			if not meeting and tag!="fall" and act.crossing<.99: return fail("lantern")
		if index==chosen+78:
			var rite: RefCounted = props.span
			print("HAND ",tag," ",rite.samples," ",rite.grip_error," LINK ",rite.kit.link_error," STRAIN ",rite.strain)
			if rite.kit.link_error>.0001: return fail("chain")
			for h in 2:
				if rite.samples[h]<15 or rite.grip_error[h]>.055: return fail("hand slip")
				if rite.kit.lights[h].light_energy>.001: return fail("bank residue")
			if rite.scene.visible or rite.ash.ash.visible or rite.kit.step_light.light_energy>.001 or rite.shadow.visible or rite.marks.any(func(n: Node3D) -> bool: return n.visible): return fail("residue")
			if deal.pressed_mask!=rest or deal.collected!=rest or deal.taken_touch!=rest or deal.chosen!=slot or deal.contact_error>0.012 or deal.press_error>9.0: return fail("pickup")
			for n in count:
				if cards[n].get_node("TablePrint").visible!=(n==slot): return fail("wrong choice")
			if props.contact<=0.: return fail("no prop contact")
			print("KEPT ",tag," ",slot," RETURNED ",deal.collected)
			break
	if event==null or not event.resolved or RunState.has_active_card() or RunState.cards_resolved!=1: return fail("resolution")
	if event.presentation_action!=action or event.presentation_recruitment!=meeting: return fail("choice")
	if action=="rush" and event.presentation_roll_success!=(tag=="win"): return fail("roll")
	if RunState.gold!=cash+int(PAY.get(tag,0)) or not is_equal_approx(RunState.party_hp_bonus,hp-float(COST.get(tag,0.))): return fail("cost")
	if meeting:
		fate = RunState.FATE_JOINED if slot==0 else RunState.FATE_LOST
		if slot==0: party.append("ranger")
	if RunState.party_roles!=party or RunState.get_companion_fate("ranger")!=fate: return fail("fate")
	if not is_equal_approx(RunState.get_total_rescue_scar_hp_penalty(),8. if action=="recruit" else 0.): return fail("scar")
	if RunState.artifact_ids.size()!=items or RunState.hero_upgrade_ids.size()!=skills: return fail("award")
	if not event.continue_button.visible or event.continue_button.disabled or event.travel_context.is_empty(): return fail("continue")
	print("RESULT ",tag," ",action," ",RunState.gold," ",RunState.party_hp_bonus," ",RunState.party_roles," ",fate," ",RunState.rescue_scar_roles," ",event.presentation_roll_success)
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
