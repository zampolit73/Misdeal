extends Node

var out := OS.get_environment("RITUAL")
var tree: SceneTree
var live := false
func _ready() -> void:
	if not out.is_empty():
		tree = get_tree()
		start.call_deferred()

func fail(reason: String) -> void:
	print("BAD ", reason)
	tree.quit(1)

func shot(tag: String) -> void:
	get_viewport().get_texture().get_image().save_webp(out.path_join(tag+".webp"),true,0.92)

func start() -> void:
	await tree.process_frame
	live = FileAccess.file_exists("res://scripts/event/table_ritual.gd")
	match OS.get_environment("SAMPLE"):
		"well": await play("whispering_well",1,35,"knight","well",true)
		"altar": await play("black_altar",0,35,"knight","altar",true)
		"purse": await play("lost_purse",1,35,"knight","purse",true)
		"captive": await play("chained_prisoner",0,35,"ranger","captive",true)
		"camp": await play("last_camp",1,100,"mage","camp",true)
		"controls":
			await play("whispering_well",0,10,"knight","blood",false)
			await play("whispering_well",2,35,"ranger","leave",false)
			await play("whispering_well",1,35,"mage","relic",false)
			await play("black_altar",2,35,"mage","party",false)
			await play("chained_prisoner",3,35,"knight","decline",false)
			await play("last_camp",3,35,"knight","proceed",false)
	print("RITUAL_PASS")
	tree.quit()

func play(id: String, slot: int, coins: int, role: String, tag: String, movie: bool) -> void:
	RunState.reset_run()
	RunState.choose_protagonist(role)
	RunState.gold = coins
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
	print("BEFORE ", tag," ",camera.global_transform)
	var button: Button = table.offer_buttons[0]
	if button.get_meta("card_id","") != id: return fail("missing offer")
	var index := 0
	var root: Node
	var start_index := -1
	var paid := false
	button.pressed.emit()
	for frame in 130:
		await RenderingServer.frame_post_draw
		if movie: shot("%s_%03d" % [tag,frame])
		if not is_instance_valid(root):
			if live:
				root = table.get_node_or_null("TableEncounter") if is_instance_valid(table) else null
			elif tree.current_scene.scene_file_path.contains("/event/") and not SceneTransition._busy:
				root = tree.current_scene
			if root == null:
				if frame > 40: return fail("event missing")
				continue
			start_index = frame
		index = frame-start_index
		var view = root.choice_view
		if index == 18:
			if id == "whispering_well" and coins<25 and not view._cards[1].disabled: return fail("poor")
			if slot == 1 and view._cards[slot].disabled: return fail("invalid gate")
			view._cards[slot].grab_focus()
		if index == 24:
			if live:
				for card in view._cards:
					for label in card.get_node("TablePrint").get_children():
						if label is Label:
							print("LABEL ",card.name," ",label.name," ",label.get_line_height()*label.get_line_count()," / ",label.size.y," ",label.get_theme_font_size("font_size"))
			shot(tag+"_open")
			if live: print("IN EVENT ", tag, " ",camera.global_transform)
			for card in view._cards:
				print("CHOICE ",card.get_global_rect()," ",card.accessibility_description)
		if index == (39 if movie else 26):
			if view._cards[slot].disabled: return fail("disabled")
			if live:
				if not view._cards[slot].has_focus(): return fail("focus")
				var key := InputEventKey.new()
				key.keycode = KEY_ENTER
				key.pressed = true
				get_viewport().push_input(key,true)
				var lift := key.duplicate() as InputEventKey
				lift.pressed = false
				get_viewport().push_input(lift,true)
			else:
				view._cards[slot].pressed.emit()
			paid = true
		if index == (65 if movie else 40):
			if not paid or RunState.has_active_card() or RunState.cards_resolved != 1: return fail("resolve")
			print("RESULT ",tag," ", RunState.gold," ",RunState.party_roles," ",RunState.get_event_outcome(id)," travel ",not root.travel_context.is_empty())
			shot(tag+"_result")
			if not root.continue_button.visible or root.continue_button.disabled: return fail("continue")
			break
	if not paid: return fail("no action")
	if not live: return
	if coins < 25 and id == "whispering_well" and not root.pay_button.disabled: return fail("gate")
	if movie:
		if tag=="well" and (RunState.gold!=10 or not RunState.party_roles.has("mage")): return fail("gold rescue")
		root.continue_button.pressed.emit()
		for i in 270:
			await RenderingServer.frame_post_draw
			if i==15: shot("travel")
			if not is_instance_valid(root):
				await tree.create_timer(0.9).timeout
				shot("returned")
				print("RETURN ",tree.current_scene.scene_file_path)
				break
		if is_instance_valid(root): return fail("travel still open")
	if tag=="blood" and RunState.get_event_outcome(id)!="rescue_blood": return fail("scar")
	if tag=="leave" and RunState.get_event_outcome(id)!="leave_lost": return fail("lost")
