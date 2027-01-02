extends Node
## Test-only autoload, installed in a disposable checkout and user directory.
## The real offer button, focus, input, receipt and return remain in charge.
var out := OS.get_environment("STORY_OUT")
var id := OS.get_environment("STORY_ID")
var variant := true
var tree: SceneTree
var road := false
var seen_travel := false
var screen: Control
var host: Control
var event: Control
var view: Node
var selected: Button
var row: HBoxContainer
var cam: Camera3D
var original: Transform3D
var reports := 0
var take_count := 0
const FIXTURES := {
	"whispering_well": [0,0,"rescue_blood",0],
	"moon_seal": [35,1,"sold",65],
	"borrowed_boots": [35,0,"repair",17],
	"act2_southern_ruts": [0,1,"wheel",0],
	"act2_grain_ledger": [5,0,"grain_provenance_documented",0],
	"act2_price_of_protection": [18,2,"pay",11],
}

func _ready() -> void:
	if not out.is_empty() and FIXTURES.has(id):
		tree = get_tree()
		play.call_deferred()

func fail(reason: String) -> void:
	push_error("STORY_FAIL %s %s" % [id,reason])
	tree.quit(1)

func key(code: Key) -> void:
	var down := InputEventKey.new()
	down.keycode = code
	down.pressed = true
	get_viewport().push_input(down,true)
	var up := down.duplicate() as InputEventKey
	up.pressed = false
	get_viewport().push_input(up,true)

func point(pos: Vector2) -> void:
	var motion := InputEventMouseMotion.new()
	motion.position = pos
	motion.global_position = pos
	motion.relative = pos - get_viewport().get_mouse_position()
	get_viewport().warp_mouse(pos)
	get_viewport().push_input(motion,true)

func play() -> void:
	await tree.process_frame
	seed(192731)
	road = id.begins_with("act2_")
	if road:
		# Same profile isolation as act2_event_choice_cards_smoke.gd.
		for service_path in ["core/run_save_service","core/wizard_archive","memory/memory_profile"]:
			var service := load("res://scripts/%s.gd" % service_path) as GDScript
			service.shared = service.new()
	RunState.reset_run()
	RunState.choose_protagonist("knight")
	RunState.gold = int(FIXTURES[id][0])
	if road:
		if id == "act2_grain_ledger":
			RunState.set_event_outcome("act2_bread_with_crown","pay_for_family")
		tree.change_scene_to_file("res://scenes/dev/act2_southern_road_deck.tscn")
	else:
		RunState.current_offer_ids.assign([id,"ash_rest"])
		tree.change_scene_to_file("res://scenes/table/table.tscn")
	await tree.scene_changed
	host = tree.current_scene
	point(Vector2(23,390))
	var offer: Button
	if road:
		var route = host.route
		route.setup(4201)
		var choices: Array = route.remaining.filter(func(data: Dictionary) -> bool: return data.id==id)
		if choices.size()!=1: return fail("missing road event")
		var data: Dictionary = choices.front()
		route.offered.append(data)
		for other in route.remaining:
			if other.id!=id and other.tier==data.tier and other.has("fight"):
				route.offered.append(other)
				break
		host._show_offers()
		for tick in 22: await tree.process_frame
		for child in host.screen.get_children():
			if child is Button and child.get_meta("card_id","")==id: offer = child
	else:
		for tick in 45:
			await tree.process_frame
			if tick>15 and host.can_open_table_modal(): break
		if not host.can_open_table_modal(): return fail("locked")
		var stage := host.get_node("DealerHall")
		cam = stage.camera
		original = cam.global_transform
		offer = host.offer_buttons[0]
	if offer==null or offer.disabled or offer.get_meta("card_id","")!=id: return fail("offer")
	print("STORY_OFFER ",id," ",offer.name)
	var dealer: Label = host.table_view.get_node("WizardLine") if road else host.get_node("WizardLine")
	if not road and not dealer.is_visible_in_tree(): return fail("missing dealer")
	var capture := get_viewport().get_texture().get_image()
	capture.save_png(out.path_join("deal.png"))
	offer.pressed.emit()
	for wait in 60:
		await RenderingServer.frame_post_draw
		if road:
			if host.phase!="card": continue
			event = host.screen
			screen = event
			row = screen.get_node("EventChoices")
			for child in screen.get_children():
				if child.get_script()==preload("res://scripts/ui/event_choice_presentation.gd"):
					view = child
		else:
			event = host.get_node_or_null("TableEncounter")
			if event==null: continue
			screen = event.get_node("Panel") if event.has_node("Panel") else event
			view = event.choice_view
			row = screen.get_node("Choices")
		break
	if event==null or view==null: return fail("binding")
	if screen.has_node("EncounterStory")!=variant: return fail("unexpected variant")
	var slot: int = FIXTURES[id][1]
	selected = view._cards[slot]
	if selected.disabled: return fail("target disabled")
	if OS.get_environment("BD_CHECK_SMALL")=="1":
		await test_details()
		return
	var enter_at := 108 if road else 136
	var duration := 144 if road else 216
	var hover_at := enter_at-40
	var hover_out := enter_at-13
	print("STORY_START ",Engine.get_frames_drawn()," ",duration," ",id," ",variant)
	for index in duration:
		if index>0: await RenderingServer.frame_post_draw
		take_count += 1
		if index in [13,34,hover_at-3,hover_at+17,enter_at-1,enter_at+8,duration-1]:
			if get_viewport().get_texture().get_image().save_png(out.path_join("moment_%03d.png" % index))!=OK: return fail("still")
		if index in [hover_at-3,hover_at+17,enter_at-1]:
			if not road and not original.is_equal_approx(cam.global_transform): return fail("camera moved")
			if not audit(index): return fail("layout")
			if index==hover_at-3:
				for b in view._cards:
					var btn := b as Button
					print("STORY_CHOICE ",btn.disabled," ",btn.get_meta("event_action","")," ",btn.get_node("Copy/Cost").text)
					if not btn.is_visible_in_tree() or not Rect2(0,0,1280,720).encloses(btn.get_global_rect()):
						return fail("card bounds")
				if not road:
					var deal := host.get_node("DealerHall/KeeperDeal")
					if deal.delivered!=(1<<view._cards.size())-1 or deal.dealt_touch!=deal.delivered: return fail("deal")
		if index==hover_at:
			point(selected.get_global_rect().get_center())
		if index==hover_out:
			point(Vector2(23,390))
		if index==enter_at:
			if not selected.has_focus(): return fail("hover focus")
			key(KEY_ENTER)
		if road and host.phase=="travel": seen_travel=true
		if index==enter_at+10 and not road and screen.has_node("EncounterStory") and screen.get_node("EncounterStory").visible:
			return fail("story survived receipt")
	print("STORY_RESULT ",id," ",RunState.get_event_outcome(id)," ",RunState.gold," ",RunState.party_roles)
	if RunState.get_event_outcome(id)!=FIXTURES[id][2] or RunState.gold!=FIXTURES[id][3]: return fail("outcome")
	if id=="whispering_well" and not RunState.party_roles.has("mage"): return fail("rescue")
	if not road:
		if RunState.has_active_card() or RunState.cards_resolved!=1: return fail("count")
		if not event.continue_button.visible or event.continue_button.disabled: return fail("receipt")
		event.continue_button.pressed.emit()
	else:
		if host.route.history.size()!=1 or not host.route.active.is_empty(): return fail("history")
	for tick in 430:
		await RenderingServer.frame_post_draw
		if road:
			if host.phase=="travel": seen_travel=true
			if host.phase!="offer": continue
		else:
			if tree.current_scene!=null and tree.current_scene.scene_file_path=="res://scenes/travel/travel_transition.tscn": seen_travel=true
			if is_instance_valid(event) or tree.current_scene==null: continue
			if tree.current_scene.scene_file_path!="res://scenes/table/table.tscn": return fail("return")
		for tail in 6: await RenderingServer.frame_post_draw
		print("STORY_RETURN ",id," travel=",seen_travel," frames=",take_count," measured=",reports)
		print("STORY_PASS ",id)
		finish.call_deferred()
		return
	fail("return timeout")

func audit(index: int) -> bool:
	reports+=1
	print("STORY_STATE ",index," ",row.get_global_rect()," ",view._hovered==selected)
	if not variant: return true
	var story := screen.get_node("EncounterStory")
	if story.body.get_rect().end.y > (165 if road else 360): return false
	if story.voice.visible and story.voice.get_rect().intersects(story.body.get_rect()): return false
	if view._hovered == selected: return story.body.modulate.a > 0.72 and story.body.modulate.a < 0.85
	return story.body.modulate.a > 0.98

func test_details() -> void:
	var original_gold: int = RunState.gold
	for tick in (48 if road else 76): await RenderingServer.frame_post_draw
	if not audit(0): return fail("reflow")
	var photo := get_viewport().get_texture().get_image()
	print("SMALL_VIEW ",photo.get_size())
	if photo.save_png(out.path_join("small.png"))!=OK: return fail("small")
	selected.grab_focus()
	await tree.process_frame
	key(KEY_F)
	for tick in 5: await RenderingServer.frame_post_draw
	if not is_instance_valid(view._active_reader): return fail("details")
	if get_viewport().get_texture().get_image().save_png(out.path_join("details.png"))!=OK: return fail("inspect")
	key(KEY_ESCAPE)
	for tick in 5: await RenderingServer.frame_post_draw
	if is_instance_valid(view._active_reader) or not selected.has_focus(): return fail("inspect return")
	if RunState.gold!=original_gold or RunState.has_event_outcome(id): return fail("inspect changed event")
	print("STORY_READ_PASS ",id)
	finish.call_deferred()

func finish() -> void:
	await SoundDirector.release_for_exit()
	var scene := tree.current_scene
	tree.current_scene = null
	if is_instance_valid(scene): scene.queue_free()
	for tick in 16: await tree.process_frame
	OS.delay_msec(160)
	await tree.process_frame
	tree.quit()
