extends SceneTree
## F6 review only. The route deals the cards. Wins are simulated for this visual test.
const ROAD := "res://scenes/dev/act2_southern_road_deck.tscn"
const PROFILE := preload("res://scripts/memory/memory_profile.gd")
const LOGIC := preload("res://scripts/memory/road_chapters.gd")
const OUT := "/tmp/road-loom/"
var road: Control
var viewer: Control
var record := false
var frame := 0
var compact := false
var state: Node

func _initialize() -> void:
	var directory := OS.get_environment("XDG_DATA_HOME").simplify_path()
	if not directory.is_absolute_path() or not directory.contains("loom-review") or not OS.get_user_data_dir().begins_with(directory + "/"):
		quit(2)
		return
	DirAccess.make_dir_recursive_absolute(OUT)
	compact = "--compact" in OS.get_cmdline_user_args()
	create_timer(75.0).timeout.connect(func(): quit(3))
	call_deferred("_run")

func _frames(n: int) -> void:
	for j in n:
		await process_frame
		await RenderingServer.frame_post_draw
		if record and not compact:
			var snap := root.get_texture().get_image()
			assert(snap.save_jpg(OUT + "take%04d.jpg" % frame,0.969)==OK)
			frame += 1

func _mark(tag: String) -> void:
	var prefix := "small" if compact else "native"
	print("LOOM_FRAME ",frame," ",tag)
	assert(root.get_texture().get_image().save_png(OUT+prefix+"_"+tag+".png")==OK)

func _key(code: Key) -> void:
	for down in [true,false]:
		var key := InputEventKey.new()
		key.pressed = down
		key.keycode = code
		root.push_input(key,true)

func _click(button: Button) -> void:
	assert(button.visible and not button.disabled)
	var at := button.get_global_rect().get_center()
	var hover := InputEventMouseMotion.new()
	hover.position = at
	hover.global_position = at
	root.push_input(hover,true)
	await _frames(2)
	for down in [true,false]:
		var click := InputEventMouseButton.new()
		click.button_index = MOUSE_BUTTON_LEFT
		click.position = at
		click.global_position = at
		click.pressed = down
		root.push_input(click,true)
	await _frames(2)

func _fingerprint() -> Array:
	return [road.route.offered.duplicate(true),road.route.history.duplicate(true),road.route.facts.duplicate(true),road.route.rng.state,state.event_outcomes.duplicate(true),state.gold,PROFILE.instance().unlocked.duplicate()]

func _advance() -> void:
	var route: RefCounted = road.route
	var offers: Array = route.deal()
	var card: Dictionary = offers.front()
	for item in offers:
		if item.id in ["act2_bread_with_crown","act2_grain_ledger","act2_carters_in_ditch"]:
			card = item
	assert(route.choose(card.id))
	if card.has("fight"):
		assert(not route.resolve_fight(state,true,true).is_empty())
	else:
		var selection: String = {"act2_bread_with_crown":"pay_for_family","act2_grain_ledger":"check","act2_carters_in_ditch":"hire"}.get(card.id,"")
		if selection.is_empty():
			for choice in route.options(state):
				if choice.enabled and not choice.has("relic"):
					selection=choice.id
					break
		assert(not route.resolve_event(state,selection).is_empty())
	print("ROAD_STEP ",route.history.size()," ",card.id," ",state.get_event_outcome(card.id))

func _run() -> void:
	PROFILE.shared = PROFILE.new()
	var save: RefCounted = load("res://scripts/core/run_save_service.gd").instance()
	save.path = ""
	road = load(ROAD).instantiate() as Control
	root.add_child(road)
	current_scene = road
	await _frames(4)
	state = root.get_node("RunState")
	assert(road.start_review(3,2))
	await _frames(24)
	assert(road._safe() and PROFILE.instance().path.is_empty())
	assert(LOGIC.chapters(state,road.route)[0].note == "У мельницы")
	for n in [1,4,8,12]:
		while road.route.history.size() < n:
			_advance()
		road._show_offers()
		await _frames(25)
		var snap := _fingerprint()
		var source := road.table_view.get_node("MemoryWindow") as Button
		if n == 1 or n == 12:
			record = true
			await _frames(21 if n==1 else 10)
			_mark("table%d"%n)
		if n == 1 or n == 8: _key(KEY_M)
		else: await _click(source)
		await _frames(8)
		viewer = road._table_modal
		assert(is_instance_valid(viewer))
		assert(viewer.pages.size()==LOGIC.reached(n))
		assert(viewer.selected==viewer.pages.size()-1)
		assert(viewer.pages[0].note=="Мельник стал свидетелем")
		assert(viewer.pages[0].fact.contains("5 золотых"))
		for i in 4:
			assert(viewer.actions["tab%d"%i].disabled==(i>=viewer.pages.size()))
		for page in viewer.pages:
			assert(viewer._wrap(page.text,23,495).size()<=4)
		if n == 1:
			await _frames(35)
			_mark("early")
			viewer.show_story(3)
			assert(not viewer.detail)
			await _click(viewer.actions.pin0)
			await _frames(25)
			assert(viewer.phase==1.0 and viewer.selected==0)
			_mark("bread")
			await _frames(62)
			_key(KEY_ESCAPE)
			await _frames(26)
			assert(viewer.phase==0.0 and viewer.selected==0)
			_mark("back")
			await _frames(9)
		elif n == 4:
			_key(KEY_LEFT)
			await _frames(3)
			assert(viewer.selected==0)
			await _click(viewer.actions.glass)
			await _frames(15)
			assert(is_instance_valid(viewer.castle))
			_mark("castle")
			_key(KEY_ESCAPE)
			await _frames(6)
			assert(not is_instance_valid(viewer.castle) and viewer.stage.visible)
			assert(root.gui_get_focus_owner()==viewer.actions.glass)
		elif n == 8:
			await _click(viewer.actions.tab1)
			await _frames(24)
			assert(viewer.detail and viewer.selected==1 and viewer.pages[1].fact.contains("5 золотых"))
			_key(KEY_RIGHT)
			await _frames(20)
			assert(viewer.detail and viewer.selected==2)
			await _click(viewer.actions.toggle)
			await _frames(20)
			assert(not viewer.detail and viewer.selected==2)
		else:
			_mark("road")
			await _frames(19)
			for i in [1,2,3]:
				await _click(viewer.actions["spot%d"%i])
				await _frames(26)
				assert(viewer.selected==i and viewer.phase==1.0)
				_mark("detail%d"%i)
				await _frames(55)
				if i==1: await _click(viewer.actions.back)
				else: _key(KEY_ESCAPE)
				await _frames(20)
				assert(not viewer.detail and viewer.phase==0.0 and viewer.selected==i)
				await _frames(6)
			_mark("overview")
			await _frames(24)
		if n == 12: await _click(viewer.actions.table)
		else: _key(KEY_ESCAPE)
		await _frames(6)
		assert(not road.has_table_modal() and road.phase=="offer")
		assert(root.gui_get_focus_owner()==source)
		assert(_fingerprint()==snap)
		await _frames(12 if n==1 else 23)
		record = false
		print("LOOM_RETURN ",n," unchanged offers, history, facts, RNG, flags, gold, glass and focus")
	road.queue_free()
	await _frames(6)
	print("LOOM_PASS ",root.size," ",frame)
	quit()
