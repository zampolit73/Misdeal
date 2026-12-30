extends "res://scripts/qa/ritual_film.gd"
## Runs only as a temporary autoload in an isolated CI player directory.
## Only the opening hand and seed are fixed. Use real keyboard input, the
## production save slot, travel overlay and the main menu's continue action.
const SLOT := preload("res://scripts/core/run_save_service.gd")
const BUILD := preload("res://scripts/ui/run_build_feedback.gd")
const DICE := "debtor_bones"
const BOOK := "blood_ledger"
const BRIDGE := "rattling_bridge"
const TABLE := "res://scenes/table/table.tscn"
var sample := OS.get_environment("SAMPLE")
var fast := sample=="chain"
var baseline := OS.get_environment("EDITION") == "baseline"
var clock := 0

func _frames(count: int) -> void:
	for i in count:
		await RenderingServer.frame_post_draw
		clock += 1

func _key(code: Key) -> void:
	for down in [true,false]:
		var ev := InputEventKey.new()
		ev.keycode = code
		ev.pressed = down
		get_viewport().push_input(ev,true)

func _mark(label: String) -> void:
	print("FRAME ",label," ",clock)
	shot(label)

func _stats() -> Array:
	return [RunState.cards_resolved,RunState.gold,RunState.party_hp_bonus,RunState.party_damage_bonus,
		RunState.resolved_card_ids.duplicate(),RunState.artifact_ids.duplicate(),RunState.hero_upgrade_ids.duplicate(),
		BUILD.capture(RunState)]

func start() -> void:
	await tree.process_frame
	seed(781)
	RunState.reset_run()
	RunState.choose_protagonist("ranger" if sample == "bridge" else "knight")
	if sample in ["trio","ledger"]:
		RunState.recruit_companion("ranger","QA")
		RunState.recruit_companion("mage","QA")
		RunState.add_next_extra_hero_upgrade("ranger")
	if sample=="ledger":
		RunState.record_castle_fact(RunState.CASTLE_FACT_CONFLICT,"echo_crypt")
		RunState.add_rescue_scar("mage")
	var first := BOOK if sample=="ledger" else DICE
	if sample == "bridge": first = BRIDGE
	RunState.gold = 60
	RunState.current_offer_ids.assign([first,"ash_rest"])
	if fast:
		# A held book is naturally returned on the next non-combat offer.
		RunState.forced_combat_slots[0] = 2
		RunState.held_card_id = BOOK
		RunState.fate_hold_used = true
		RunState.held_card_return_at = 1
	tree.change_scene_to_file(TABLE)
	await tree.scene_changed
	get_viewport().warp_mouse(Vector2(24,407))
	await _one(first,1 if first==BOOK or fast else 0)
	if failed: return
	if fast:
		await _one(BOOK,0)
		if failed: return
		var paid := _stats()
		if paid[0]!=2 or paid[1]!=75-RunState.get_blood_ledger_gold_price(): return fail("double payment")
		RunState.reset_run()
		tree.change_scene_to_file("res://scenes/main/main.tscn")
		await tree.scene_changed
		await _frames(22)
		var resume := tree.current_scene.get_node("ContinueButton") as Button
		if resume.disabled: return fail("menu resume disabled")
		_mark("menu")
		resume.grab_focus()
		_key(KEY_ENTER)
		for i in 100:
			await _frames(1)
			if tree.current_scene!=null and tree.current_scene.scene_file_path==TABLE: break
		await _frames(29)
		if tree.current_scene.scene_file_path!=TABLE or paid!=_stats(): return fail("resume state")
		_mark("resumed")
		print("RESTORE_OK ",paid.slice(0,7))
	print("READBACK_PASS ",sample)
	tree.quit()

func _one(id: String, slot: int) -> void:
	var table := tree.current_scene
	for i in 104:
		await _frames(1)
		if i>18 and table.can_open_table_modal(): break
	if not table.can_open_table_modal(): return fail("table locked")
	var offer: Button = table.offer_buttons[0]
	if offer.get_meta("card_id","")!=id: return fail("offer "+str(RunState.current_offer_ids))
	var camera: Camera3D = table.get_node("DealerHall").camera
	var pose := camera.global_transform
	var lens := camera.fov
	_mark(id+"_table")
	offer.pressed.emit()
	var event: Node
	for i in 80:
		await _frames(1)
		event = table.get_node_or_null("TableEncounter")
		if event!=null: break
	if event==null: return fail("missing encounter")
	var cards: Array = event.choice_view._cards
	var pick: Button = cards[slot]
	var before := _stats()
	if fast:
		await _frames(13)
		_key(KEY_RIGHT)
		await _frames(10)
	else:
		await _frames(61)
	pick.grab_focus()
	await _frames(5 if fast else 40)
	if not pick.has_focus() or pick.disabled: return fail("unavailable")
	_mark(id+"_choice")
	print("COPY ",id," ",pick.accessibility_description.replace("\n"," / "))
	var face := pick.get_node("TablePrint/Effect") as Label
	if not baseline and id in [DICE, BRIDGE] and slot == 0:
		if face.text.count("50%") != 2: return fail("odds")
		if pick.accessibility_description.count("→") != RunState.party_roles.size(): return fail("missing hero")
		if sample == "loss" and not face.text.contains("−33 макс. HP"): return fail("unscaled HP")
	if not baseline and id == BOOK and slot == 1 and not face.text.contains("до награды"): return fail("ambiguous price")
	for b: Button in cards:
		var page := b.get_node("TablePrint") as Control
		for field in page.get_children():
			if field is Label and field.get_line_count()*field.get_line_height()>field.size.y: return fail("overflow "+field.text)
	if sample!="win" and (not fast or id==DICE):
		_key(KEY_F)
		await _frames(7)
		if not is_instance_valid(event.choice_view._active_reader): return fail("reader did not open")
		var body: RichTextLabel = event.choice_view._active_reader.lore_body
		print("READER ", body.get_content_height(), " / ", body.size.y, " px")
		if not baseline and body.get_content_height() > body.size.y: return fail("reader needs scrolling")
		_mark(id+"_read")
		await _frames(5 if fast else 57)
		_key(KEY_ESCAPE)
		await _frames(4)
		if not pick.has_focus() or is_instance_valid(event.choice_view._active_reader): return fail("lost selection")
		print("FOCUS_OK ",id," ",slot)
	if _stats()!=before or event.resolved: return fail("inspection changed run")
	if id in [DICE, BRIDGE] and slot==0:
		for n in range(715,800):
			seed(n)
			if (randf()<.5)==(sample=="win"):
				seed(n)
				break
	else:
		seed(715)
	_mark(id+"_confirm")
	_key(KEY_ENTER)
	await _frames(3)
	if not event.resolved or not event.continue_button.has_focus(): return fail("confirmation")
	if RunState.cards_resolved!=before[0]+1: return fail("count")
	var paid := _stats()
	print("PAID ",id," ",paid.slice(0,7))
	print("RECEIPT ",id," ",event.result_label.text.replace("\n"," / "))
	var result: Label = event.result_label
	if not baseline:
		if result.get_visible_line_count() < result.get_line_count(): return fail("receipt clipped")
		if sample == "loss" and not result.text.contains("330 → 297"): return fail("forecast mismatch")
		if sample == "win" and not result.text.contains("60 → 105"): return fail("missing balance")
		if sample == "trio" and result.text.count("→") != 6: return fail("incomplete receipt")
	if id == BRIDGE:
		if RunState.gold != before[1] or RunState.party_hp_bonus != before[2]-20.0 or RunState.party_damage_bonus != before[3]: return fail("bridge price")
		if not baseline and (result.text.count("→") != 1 or result.text.contains("Урон")): return fail("bridge receipt")
	if id==DICE:
		if RunState.gold!=before[1]+(15 if fast else (45 if sample=="win" else 0)): return fail("payout")
		if not fast and sample!="win" and (RunState.party_hp_bonus!=before[2]-15. or RunState.party_damage_bonus!=before[3]-1.): return fail("curse")
	if id==BOOK and slot==1 and (RunState.party_hp_bonus!=before[2]-10. or RunState.artifact_ids.size()!=1): return fail("scar price")
	if not fast:
		await _frames(21)
		_mark(id+"_act")
		await _frames(56)
		var deal := table.get_node_or_null("DealerHall/KeeperDeal")
		if deal == null or deal.get("chosen") != slot: return fail("kept wrong tarot")
	_mark(id+"_result")
	if not camera.global_transform.is_equal_approx(pose) or lens!=camera.fov: return fail("camera")
	if SLOT.instance().read_slot(RunState).is_empty(): return fail("no save")
	if not fast: await _frames(11)
	var departure := clock
	_key(KEY_ENTER)
	if fast: _key(KEY_ENTER)
	if not baseline:
		if not event.returning or not event.continue_button.disabled: return fail("result still interactive")
		if tree.root.has_node("TravelTransition"): return fail("road received confirmation input")
		print("CONFIRM_LOCKED ",id," ",clock)
	var saw_road := false
	for i in 290:
		await _frames(1)
		if i==24:
			saw_road = tree.root.find_children("*","Node",true,false).any(func(n: Node) -> bool: return n.scene_file_path=="res://scenes/travel/travel_transition.tscn")
			if not saw_road and not (baseline and fast): return fail("road missing")
		if i==38:
			_mark(id+"_road")
			if fast: _key(KEY_SPACE)
		if not is_instance_valid(event):
			if not saw_road:
				if not (baseline and fast): return fail("road skipped")
				print("BASELINE_DUPLICATE_ENTER_SKIP ",id)
			print("RETURN_FRAMES ", id, " ",clock-departure," road=",saw_road)
			await _frames(25)
			if tree.current_scene==null or tree.current_scene.scene_file_path!=TABLE or _stats()!=paid: return fail("payment changed on return")
			_mark(id+"_return")
			return
	fail("return timeout")
