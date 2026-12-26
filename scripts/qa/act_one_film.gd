extends Node

var out := OS.get_environment("RITUAL")
var tree: SceneTree
var failed := false

func _ready() -> void:
	if not out.is_empty():
		tree = get_tree()
		start.call_deferred()

func fail(reason: String) -> void:
	failed = true
	push_error(reason)
	tree.quit(1)

# CI only. Each story uses the normal offer, keyboard, receipt and Travel.
const SLOTS := {"echo_crypt":1,"faceless_card":2,"blood_ledger":1,"broken_crown":1,
	"banner_seamstress":1,"wizard_tithe":2,"last_signal":1}
const LIVE := preload("res://scripts/event/table_ritual.gd")

func start() -> void:
	await tree.process_frame
	var id := OS.get_environment("STORY")
	var live := id in LIVE.EVENTS
	if not live or LIVE.EVENTS.size()!=24: return fail("incomplete Act I inventory")
	var slot := int(SLOTS.get(id,0))
	print("STORY ",id," live=",live)
	RunState.reset_run()
	seed(781)
	RunState.choose_protagonist("ranger" if id=="jack" else "knight")
	RunState.gold = 100
	RunState.current_offer_ids.assign([id,"moon_seal" if id=="ash_rest" else "ash_rest"])
	tree.change_scene_to_file("res://scenes/table/table.tscn")
	await tree.scene_changed
	var table := tree.current_scene
	get_viewport().warp_mouse(Vector2(24,407))
	for i in 50:
		await tree.process_frame
		if i>15 and table.can_open_table_modal(): break
	if not table.can_open_table_modal(): return fail("table locked")
	var stage := table.get_node("DealerHall")
	var camera: Camera3D = stage.camera
	var pose := camera.global_transform
	var lens := camera.fov
	var button: Button = table.offer_buttons[0]
	if button.get_meta("card_id","") != id: return fail("missing offer")
	button.pressed.emit()
	var event: Node
	for i in 100:
		await RenderingServer.frame_post_draw
		event = table.get_node_or_null("TableEncounter")
		if event!=null: break
	if event==null: return fail("no event "+id)
	var notice := tree.root.get_node_or_null("AchievementNotice")
	var cards: Array = event.choice_view._cards
	var warnings := 0
	if cards.size() not in [3,4]: return fail("unexpected choice count")
	print("TITLE ",event.title_label.text)
	for b: Button in cards:
		print("OPTION ",b.disabled," ",b.accessibility_description.replace("\n"," / "))
	if cards[slot].disabled: return fail("disabled fixture")
	for i in 130:
		await RenderingServer.frame_post_draw
		if live and (not camera.global_transform.is_equal_approx(pose) or not is_equal_approx(camera.fov,lens)):
			return fail("camera drift")
		get_viewport().get_texture().get_image().save_webp(out.path_join("%03d.webp"%i),true,0.97)
		if notice!=null and i>=2 and notice._panel.is_visible_in_tree():
			return fail("achievement obscures the event")
		if i==46: cards[slot].grab_focus()
		if i==57 and live:
			for b: Button in cards:
				var page := b.get_node("TablePrint") as Control
				if not page.is_visible_in_tree() or not Rect2(0,0,1280,720).encloses(page.get_global_rect()): return fail("paper bounds")
				for label in page.get_children():
					if label is Label and label.get_line_count()*label.get_line_height()>label.size.y:
						print("OVERFLOW ",label.name," ",label.text)
						warnings += 1
		if i==62:
			if not cards[slot].has_focus(): return fail("focus")
			seed(715)
			var key := InputEventKey.new()
			key.keycode = KEY_ENTER
			key.pressed = true
			get_viewport().push_input(key,true)
			var up := key.duplicate() as InputEventKey
			up.pressed = false
			get_viewport().push_input(up,true)
	if live:
		var deal := stage.get_node("KeeperDeal")
		var props := stage.get_node("RitualProps")
		var full := (1<<cards.size())-1
		var rest := full^(1<<slot)
		print("CONTACT ",deal.rolled_out," ",deal.pressed_mask," ",deal.rolled_in," ",deal.contact_error," ",props.contact)
		if deal.rolled_out!=full or deal.rolled_in!=rest or deal.pressed_mask!=rest or deal.collected!=rest or deal.chosen!=slot or deal.contact_error>0.012 or deal.press_error>9.0: return fail("deal")
		if props.contact<=0.0: return fail("missing prop contact")
		for n in cards.size():
			if cards[n].get_node("TablePrint").visible!=(n==slot): return fail("kept wrong print")
	if RunState.has_active_card() or RunState.cards_resolved!=1 or not event.resolved: return fail("resolve")
	if not event.continue_button.visible or event.continue_button.disabled: return fail("continue")
	print("RESULT ",id," ",slot," ",RunState.gold," ",RunState.party_roles," ",RunState.get_event_outcome(id)," ",RunState.party_hp_bonus," ",RunState.party_damage_bonus," ",RunState.artifact_ids," ",RunState.has_jack_companion()," ",RunState.wizard_debt_active)
	print("RECEIPT ",event.result_label.text.replace("\n"," / "))
	print("TRAVEL ",not event.travel_context.is_empty())
	event.continue_button.pressed.emit()
	for i in 440:
		await RenderingServer.frame_post_draw
		if not is_instance_valid(event) and tree.current_scene!=null:
			if tree.current_scene.scene_file_path!="res://scenes/table/table.tscn": return fail("return route")
			print("RETURN ",tree.current_scene.scene_file_path)
			if warnings>0: return fail("overflow")
			print("STORY_PASS ",id)
			tree.quit()
			return
	fail("did not return")
