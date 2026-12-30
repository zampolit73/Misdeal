extends "res://scripts/qa/ritual_film.gd"
## CI only. A separate player profile per take. Drive the live table,
## keyboard, event and return rather than directly calling the prop.
const SHOTS := {
	"gravedigger_shop": ["knight","ranger","mage","leave"],
	"candle_seller": ["knight","ranger","mage","leave"],
	"curse_forge": ["dead_mans_shield","blind_quiver","cracked_focus","leave"],
	"bone_tax": ["gold","blood","scar","force"],
	"false_weights": ["fair","silence","passed"],
	"debtor_bones": ["gamble_success","gamble_failure","safe","break","leave"],
	"wizard_tithe": ["gold","blood","refuse"],
	"unsent_letters": ["release","read","passed"],
	"last_signal": ["truth","salvage","passed"],
}
var fast := false
var story := ""
var digest := HashingContext.new()

func start() -> void:
	await tree.process_frame
	fast = OS.get_environment("QUICK")=="1"
	story = OS.get_environment("STORY")
	var take := OS.get_environment("TAKE").to_int()
	if not SHOTS.has(story) or take<0 or take>=SHOTS[story].size(): return fail("unknown shot")
	await _record(take,SHOTS[story][take])
	if failed: return
	print("NINE_PASS ",story," ",take)
	tree.quit()

func _roll(tag: String) -> void:
	# Choose a reproducible RNG seed. Let the event itself roll once.
	for i in range(715,800):
		seed(i)
		if not tag.begins_with("gamble_") or (randf()<.5)==(tag=="gamble_success"):
			seed(i)
			return
	fail("seed")

func _reading_gap(event: Node, camera: Camera3D, show: RefCounted) -> float:
	# Compare the projected, visible meshes and the description in the
	# same UI coordinates even when the hall uses a smaller viewport.
	var surface: Node = event.get_node("Panel") if event.has_node("Panel") else event
	var label := surface.get_node("Description") as Label
	var canvas_h := label.get_viewport_rect().size.y
	var scale_y := canvas_h/camera.get_viewport().get_visible_rect().size.y
	var top := canvas_h
	var count_visible := 0
	for piece: MeshInstance3D in show.ash.faces:
		if not piece.is_visible_in_tree(): continue
		count_visible += 1
		var box := piece.get_aabb()
		var pose := piece.global_transform
		for i in 8:
			var world := pose*box.get_endpoint(i)
			top = minf(top, camera.unproject_position(world).y*scale_y)
	if count_visible==0: return -1.
	return top-label.get_global_rect().end.y

func _record(take: int,tag: String) -> void:
	var slot := take
	var count: int = SHOTS[story].size()
	if story=="bone_tax":
		slot = [0,1,1,2][take]
		count = 3
	if story=="debtor_bones":
		slot = maxi(take-1,0)
		count = 4
	seed(781)
	RunState.reset_run()
	RunState.choose_protagonist("knight")
	if story in ["gravedigger_shop","candle_seller","curse_forge"] and tag!="leave":
		RunState.recruit_companion("ranger","Table fixture")
		RunState.recruit_companion("mage","Table fixture")
	if tag=="scar": RunState.add_rescue_scar("knight")
	if story=="last_signal" and tag!="passed": RunState.activate_wizard_debt()
	if story=="gravedigger_shop" and take<2: RunState.set_event_outcome("lost_purse",["safe","greedy"][take])
	if story=="wizard_tithe" and tag=="gold": RunState.set_event_outcome("debtor_bones","safe")
	if story=="bone_tax" and tag=="gold": RunState.record_castle_fact(RunState.CASTLE_FACT_RATIONS,"false_weights")
	var party := RunState.party_roles.duplicate()
	var cash := 60
	if tag in ["leave","blood","passed","refuse"]: cash = 0
	RunState.gold = cash
	var hp := RunState.party_hp_bonus
	var damage := RunState.party_damage_bonus
	var items := RunState.artifact_ids.size()
	var skills := RunState.hero_upgrade_ids.size()
	RunState.current_offer_ids.assign([story,"broken_crown"])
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
	if button.get_meta("card_id","")!=story: return fail("wrong offer")
	button.pressed.emit()
	var event: Node
	var first := -1
	var frame := -1
	var chosen := 32 if fast else 80
	var full := (1<<count)-1
	var rest := full^(1<<slot)
	for i in 215:
		await RenderingServer.frame_post_draw
		frame = i
		if i==0: shot("first")
		if event==null:
			event = table.get_node_or_null("TableEncounter")
			if event==null: continue
			first = i
		var index := i-first
		if index>0 and (hall!=table.get_node("DealerHall") or not camera.global_transform.is_equal_approx(pose) or not is_equal_approx(camera.fov,lens)): return fail("camera drift")
		var cards: Array = event.choice_view._cards
		var deal := hall.get_node("KeeperDeal")
		var props := hall.get_node("RitualProps")
		if fast and index==14:
			var jump := InputEventAction.new()
			jump.action = &"ui_right"
			jump.pressed = true
			get_viewport().push_input(jump,true)
			jump.pressed = false
			get_viewport().push_input(jump,true)
		if index==(21 if fast else 58):
			if cards.size()!=count or cards[slot].disabled: return fail("unavailable %s %s %s"%[story,slot,cards.size()])
			if cash==0 and story!="debtor_bones" and story!="curse_forge" and not cards[0].disabled: return fail("cost")
			if story in ["gravedigger_shop","candle_seller","curse_forge"] and tag=="leave" and (not cards[1].disabled or not cards[2].disabled): return fail("missing party")
			cards[slot].grab_focus()
		if index==chosen:
			if props.cabinet.outcome!="" or props.cabinet.payment!=0: return fail("prop spoiler")
			if RunState.has_event_outcome(story) or RunState.gold!=cash: return fail("premature choice")
			if not cards[slot].has_focus() or deal.delivered!=full or (not fast and deal.dealt_touch!=full): return fail("deal or focus")
			var gap := _reading_gap(event,camera,props.cabinet)
			print("READING_GAP ",tag," ",gap)
			if gap<1.: return fail("item covers rules")
			shot("open")
			for b in cards:
				var page := b.get_node("TablePrint") as Control
				if not page.is_visible_in_tree() or not Rect2(0,0,1280,720).encloses(page.get_global_rect()): return fail("tarot bounds")
				for line in page.get_children():
					if line is Label and line.get_line_count()*line.get_line_height()>line.size.y: return fail("OVERFLOW "+line.text)
			print("IN EVENT ",tag," ",i," ",camera.global_transform)
			_roll(tag)
			var key := InputEventKey.new()
			key.keycode = KEY_ENTER
			key.pressed = true
			get_viewport().push_input(key,true)
			var up := key.duplicate() as InputEventKey
			up.pressed = false
			get_viewport().push_input(up,true)
		if index==chosen+17: shot("impact")
		if index==chosen+27 and (story=="unsent_letters" and tag=="read" or story=="wizard_tithe" and tag=="refuse"):
			# Verify both printed faces at the peak of the gesture. The film
			# catches inverted sheets even if the reward itself was correct.
			var page: Node3D = props.cabinet.letter if tag=="read" else props.cabinet.contract
			var to_eye := page.global_position.direction_to(camera.global_position)
			var facing := page.global_basis.y.normalized().dot(to_eye)
			print("READ_FACE ",story," ",facing)
			if not page.is_visible_in_tree() or facing<.8: return fail("paper turned away")
			shot("reading")
		if index==chosen+48:
			shot("settled")
			var show: RefCounted = props.cabinet
			if not show.stage.is_visible_in_tree() or show.outcome!=tag: return fail("staging "+show.outcome+" expected "+tag)
			if show.payment!=maxi(0,cash-RunState.gold): return fail("charge")
			match story:
				"gravedigger_shop":
					for n in 3:
						if (show.scrolls[n].position.x>1.4)!=(take==n): return fail("wrong scroll")
				"candle_seller":
					for n in 3:
						if show.flames[n].visible==(take==n): return fail("wrong taper")
				"curse_forge":
					for n in 3:
						if show.relics[n].visible!=(take==n): return fail("wrong relic")
				"bone_tax":
					if show.broken!=(tag=="force") or show.pass_mark.visible!=(tag=="scar") or show.liquid.visible!=(tag=="blood"): return fail("gate")
				"false_weights":
					if (show.weight.position.x< -1.8)!=(tag=="fair"): return fail("weight")
				"debtor_bones":
					if show.cracked!=(tag=="break") or show.wager!=tag.begins_with("gamble"): return fail("dice")
				"wizard_tithe":
					if show.knots[0].visible!=(tag=="refuse"): return fail("chain")
				"unsent_letters":
					if show.letter.visible==(tag=="release"): return fail("mail")
				"last_signal":
					if show.torn!=(tag=="truth") or (show.cup.position.x>1.)!=(tag=="salvage"): return fail("beacon")
		if index==chosen+78:
			if deal.pressed_mask!=rest or deal.collected!=rest or deal.taken_touch!=rest or deal.chosen!=slot or deal.contact_error>0.012 or deal.press_error>9.0: return fail("pickup")
			for n in count:
				if cards[n].get_node("TablePrint").visible!=(n==slot): return fail("wrong choice")
			var rite: RefCounted = props.cabinet
			print("GRIP ",tag," ",rite.samples," ",rite.grip_error)
			if props.contact<=0.: return fail("missing contact")
			for h in 2:
				if rite.samples[h]<10 or rite.grip_error[h]>.055: return fail("hand slip")
			for pool in rite.shadows:
				if pool.visible: return fail("shadow")
			if rite.stage.visible or rite.ash.ash.visible or rite.lamp.light_energy>.001: return fail("residue")
			print("KEPT ",tag," ",slot," RETURNED ",deal.collected)
			break
	if event==null or not event.resolved or RunState.has_active_card() or RunState.cards_resolved!=1: return fail("resolution")
	if RunState.party_roles!=party: return fail("party")
	if not event.continue_button.visible or event.continue_button.disabled or event.travel_context.is_empty(): return fail("continue")
	var action: String = event.travel_context.get("visual_action","")
	print("RESULT ",tag," ",action," ",RunState.gold," ",RunState.party_hp_bonus-hp," ",RunState.party_damage_bonus-damage," ",RunState.party_roles," ",RunState.artifact_ids," ",RunState.hero_upgrade_ids," ",RunState.wizard_debt_active," ",RunState.defiance_order_ready)
	print("RECEIPT ",event.result_label.text.replace("\n"," / "))
	if action!=tag: return fail("action "+action+" expected "+tag)
	if story=="curse_forge" and tag!="leave" and (not RunState.has_artifact(tag) or RunState.artifact_ids.size()!=items+1): return fail("relic")
	var learned := (story in ["gravedigger_shop","candle_seller"] and tag!="leave") or tag=="force"
	if RunState.hero_upgrade_ids.size()!=skills+int(learned): return fail("lesson")
	if story=="wizard_tithe" and RunState.wizard_debt_active!=(tag=="refuse"): return fail("debt")
	if story=="unsent_letters" and RunState.defiance_order_ready!=(tag=="release"): return fail("order")
	if story=="last_signal" and RunState.wizard_debt_active!=(tag=="salvage"): return fail("signal")
	if tag=="read" and not RunState.has_castle_fact(RunState.CASTLE_FACT_MARCH): return fail("march")
	if tag=="fair" and not RunState.has_castle_fact(RunState.CASTLE_FACT_RATIONS): return fail("rations")
	if fast: return
	digest.start(HashingContext.HASH_SHA256)
	event.continue_button.pressed.emit()
	var saw := false
	for i in 400:
		await RenderingServer.frame_post_draw
		frame += 1
		if i>=8: digest.update(get_viewport().get_texture().get_image().get_data())
		if i==60: shot("road")
		if i==23:
			saw = tree.root.find_children("*","Node",true,false).any(func(n: Node) -> bool: return n.scene_file_path=="res://scenes/travel/travel_transition.tscn")
			if not saw: return fail("missing live travel")
		if not is_instance_valid(event):
			if not saw: return fail("travel skipped")
			for tail in 22:
				await RenderingServer.frame_post_draw
				frame += 1
				if tail==21: shot("return")
			if tree.current_scene.scene_file_path!="res://scenes/table/table.tscn": return fail("return")
			print("TRAVEL ",i-7," ",digest.finish().hex_encode())
			print("RETURN ",tree.current_scene.scene_file_path," ",frame)
			return
	fail("route timeout")
