extends Node
## Film-only entry in a disposable user directory, derived from ritual_film.gd.
## Click the real table offer and use Enter on the first card. No replayed poses.
var out := OS.get_environment("RITUAL")
var tree: SceneTree
var tag := OS.get_environment("WELL_LAYOUT")
const id := "whispering_well"
const slot := 0
func _ready() -> void:
	if not out.is_empty() and not tag.is_empty():
		tree = get_tree()
		play.call_deferred()

func fail(reason: String) -> void:
	push_error(reason)
	tree.quit(1)

func shot(index: int) -> void:
	var image := get_viewport().get_texture().get_image()
	assert(image.save_png(out.path_join("moment_%03d.png"%index))==OK)
	print("MOMENT ",index," ", Engine.get_frames_drawn()," ", Engine.get_process_frames())

func play() -> void:
	await tree.process_frame
	seed(192731)
	RunState.reset_run()
	RunState.choose_protagonist("knight")
	RunState.gold = 0
	RunState.current_offer_ids.assign([id,"ash_rest"])
	tree.change_scene_to_file("res://scenes/table/table.tscn")
	await tree.scene_changed
	var table := tree.current_scene
	get_viewport().warp_mouse(Vector2(24,407))
	for i in 45:
		await tree.process_frame
		if i>15 and table.can_open_table_modal(): break
	if not table.can_open_table_modal(): return fail("table locked")
	var stage := table.get_node("DealerHall")
	var camera: Camera3D = stage.camera
	var pose := camera.global_transform
	var lens := camera.fov
	print("BEFORE ", tag," ",camera.global_transform)
	var button: Button = table.offer_buttons[0]
	if button.get_meta("card_id","") != id: return fail("missing offer")
	var index := 0
	var heard := {}
	var traces := Vector2i.ZERO
	var root: Node
	var start_index := -1
	var paid := false
	button.pressed.emit()
	for frame in 295:
		await RenderingServer.frame_post_draw
		if not is_instance_valid(root):
			root = table.get_node_or_null("TableEncounter") if is_instance_valid(table) else null
			if root == null:
				if frame > 40: return fail("event missing")
				continue
			start_index = frame
		index = frame-start_index
		var view = root.choice_view
		# Frame zero still belongs to the table's offer animation. The stage
		# consumes the cleared lean on its next process tick.
		if index==0:
			print("OFFER END ",tag," ",camera.global_transform)
			assert(root.has_node("WellStory")==(tag!="Base"))
		if (index>0 and not camera.global_transform.is_equal_approx(pose)) or not is_equal_approx(camera.fov,lens):
			return fail("camera drift %s %d %s" % [tag,index,camera.global_transform])
		var props := stage.get_node("RitualProps")
		if index==0:
			print("EVENT_START ",frame," ",Engine.get_frames_drawn()," ",Engine.get_process_frames())
		if index<=230:
			assert(get_viewport().get_texture().get_image().save_png("/tmp/plate%03d.png"%index)==OK)
		if index in [0,12,27,51,79,99,120,145,157,180,230]:
			shot(index)
		if index==99:
			for key in ["Title","WizardLine","Description","GoldLabel"]:
				var label := root.get_node(key) as Label
				print("TYPE ",key," ",label.get_global_rect()," ",label.text)
			if root.has_node("WellStory"): root.get_node("WellStory").report()
		if not props.scenery.scale.is_equal_approx(Vector3.ONE): return fail("well resized")
		for key in props.foley.played:
			if heard.has(key): continue
			heard[key]=true
			print("FOLEY ",index," ",key)
		if props.ground.visible and props.ground.strength>0.45:
			if props.after<0.0: traces.x += 1
			if props.after>2.35: traces.y += 1
		var deal := stage.get_node("KeeperDeal")
		var all_cards: int = (1<<view._cards.size())-1
		if index==105:
			if not view._cards[1].disabled: return fail("poor")
			var pos: Vector2 = view._cards[0].get_global_rect().get_center()
			get_viewport().warp_mouse(pos)
			var hover := InputEventMouseMotion.new()
			hover.position = pos
			hover.global_position = pos
			get_viewport().push_input(hover, true)
			view._cards[slot].grab_focus()
		if index==120:
			if deal.delivered!=all_cards or deal.dealt_touch!=all_cards: return fail("incomplete deal")
			if not camera.global_transform.is_equal_approx(pose) or not is_equal_approx(camera.fov,lens):
				return fail("camera changed")
			if stage != table.get_node("DealerHall"): return fail("replaced hall")
			for card in view._cards:
				var face := card.get_node("TablePrint") as Control
				if face.size.y<face.size.x*1.45 or not face.get_node("Rank").is_visible_in_tree():
					return fail("tarot")
				for label in face.get_children():
					if label is Label and label.get_line_count()*label.get_line_height()>label.size.y:
						return fail("overflow %s %s %s" % [tag,label.name,label.text])
				if not face.is_visible_in_tree() or not Rect2(0,0,1280,720).encloses(face.get_global_rect()):
					return fail("face bounds")
			if root.has_node("WellStory"): root.get_node("WellStory").report()
		if index==133: get_viewport().warp_mouse(Vector2(24,407))
		if index==152:
			if view._cards[slot].disabled: return fail("disabled")
			if not view._cards[slot].has_focus(): return fail("focus")
			var key := InputEventKey.new()
			key.keycode = KEY_ENTER
			key.pressed = true
			get_viewport().push_input(key,true)
			var lift := key.duplicate() as InputEventKey
			lift.pressed = false
			get_viewport().push_input(lift,true)
			paid = true
		if index==230:
			if not heard.has("pulse") or not heard.has("withdraw"): return fail("well audio")
			var rest: int = all_cards ^ (1<<slot)
			if deal.collected!=rest or deal.taken_touch!=rest: return fail("wrong pickup")
			for i in view._cards.size():
				var page := view._cards[i].get_node("TablePrint") as Control
				if page.is_visible_in_tree()!=(slot==i) or deal.leaves[i].visible==(slot==i):
					return fail("wrong face")
				var seal := deal.presses[i].get_child(0).get_node("Seal") as Label
				if i!=slot and seal.visible: return fail("returned print still prompts choice")
			print("PRESS ",tag," ",deal.pressed_mask," ",deal.press_error)
			if deal.pressed_mask!=rest or deal.press_error>9.0: return fail("pickup before contact")
			print("KEPT ",tag," ",slot," RETURNED ",deal.collected)
			print("CONTACT ",tag," ",deal.rolled_out," ",deal.rolled_in," ",deal.contact_error)
			if deal.contact_error>0.012 or deal.rolled_in!=rest or deal.rolled_out!=all_cards:
				return fail("card edge lost contact")
			print("WELL_TRACE ",traces)
			if traces.x<5 or traces.y<5: return fail("missing summon or retrieval")
			print("WELL_BLOCKING ",props.carry_samples," ",props.carry_error," ",props.crank_samples," ",props.crank_error)
			if props.carry_samples<12 or props.crank_samples<20 or props.carry_error>0.055 or props.crank_error>0.055: return fail("lost well grip")
			if props.scenery.visible or props.surface.visible or props.ground.visible or not props.ritual_complete: return fail("well not cleared")
			if props.contact<0.015: return fail("contact")
			if not paid or RunState.has_active_card() or RunState.cards_resolved != 1: return fail("resolve")
			print("RESULT ",tag," ", RunState.gold," ",RunState.party_roles," ",RunState.get_event_outcome(id)," travel ",not root.travel_context.is_empty())
			if RunState.get_event_outcome(id)!="rescue_blood" or RunState.gold!=0 or not RunState.party_roles.has("mage"): return fail("wrong ending")
			if root.travel_context.is_empty() or root.continue_button.disabled or not root.continue_button.visible: return fail("no continuation")
			if root.has_node("WellStory") and root.get_node("WellStory").visible: return fail("obsolete page")
			print("TAKE_PASS ",tag)
			root.continue_button.pressed.emit()
			for tick in 420:
				await RenderingServer.frame_post_draw
				if tick==23 and tree.root.find_children("*","Node",true,false).all(func(n: Node) -> bool: return n.scene_file_path!="res://scenes/travel/travel_transition.tscn"):
					return fail("travel missing")
				if not is_instance_valid(root):
					for tail in 6: await RenderingServer.frame_post_draw
					if tree.current_scene.scene_file_path!="res://scenes/table/table.tscn": return fail("bad return")
					print("RETURN_PASS ",tag)
					finish.call_deferred()
					return
			return fail("travel still open")
	fail("movie timeout")

func finish() -> void:
	var scene := tree.current_scene
	tree.current_scene = null
	if is_instance_valid(scene): scene.queue_free()
	for _i in 16: await tree.process_frame
	tree.quit()
