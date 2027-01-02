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
	create_timer(105.0).timeout.connect(func(): quit(3))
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
	print("BANNER_FRAME ",frame," ",tag)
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

func _hover(at: Vector2) -> void:
	var e := InputEventMouseMotion.new()
	e.position = at
	e.global_position = at
	root.push_input(e,true)

func _run() -> void:
	PROFILE.shared = PROFILE.new()
	var save: RefCounted = load("res://scripts/core/run_save_service.gd").instance()
	save.path = ""
	road = load(ROAD).instantiate() as Control
	root.add_child(road)
	current_scene = road
	await _frames(3)
	state = root.get_node("RunState")
	# F6 uses a disposable route. Attach the actual F4 presentation explicitly.
	road.road_view = road.ROAD_VIEW.new()
	road.add_child(road.road_view)
	road.road_view.enabled = false
	assert(road.start_review(3,2))
	_advance()
	road._show_offers()
	_hover(Vector2(670,222))
	await _frames(20)
	var source: Button = road.table_view.get_node("MemoryWindow")
	var revised := source.has_method("unfurl")
	var before := _fingerprint()
	record = true
	_mark("paint")
	await _frames(3 if compact else 15)
	_hover(source.get_global_rect().get_center())
	await _frames(5 if compact else 16)
	_mark("hover")
	await _click(source)
	await _frames(4)
	_mark("unroll")
	await _frames(11)
	assert(road.has_table_modal() and road._table_modal.pages.size()==1)
	_mark("map")
	await _frames(2 if compact else 12)
	_key(KEY_ESCAPE)
	await _frames(6)
	assert(not road.has_table_modal() and _fingerprint()==before)
	assert(root.gui_get_focus_owner()==source)
	_hover(Vector2(674,205))
	await _frames(3 if compact else 5)
	record = false
	_key(KEY_F4)
	await _frames(9)
	assert(road.road_view.enabled and is_instance_valid(road.road_view.stage))
	assert(source.scale.x < 1.0 and source.visible)
	print("BANNER_RIG ",source.get_global_rect())
	record = true
	_mark("pavilion")
	await _frames(3 if compact else 38)
	_hover(source.get_global_rect().get_center())
	await _frames(4 if compact else 16)
	_mark("wind")
	if revised:
		await _click(source)
	else:
		_key(KEY_M)
	await _frames(14)
	assert(road.has_table_modal())
	_mark("wide")
	await _frames(2 if compact else 15)
	_key(KEY_ESCAPE)
	await _frames(6)
	assert(not road.has_table_modal() and _fingerprint()==before)
	await _frames(2 if compact else 4)
	record = false
	_key(KEY_F4)
	await _frames(4)
	assert(source.scale==Vector2.ONE and _fingerprint()==before)
	_hover(Vector2(630,170))
	for n in [4,8,12]:
		while road.route.history.size()<n:
			_advance()
		road._show_offers()
		await _frames(20)
		source = road.table_view.get_node("MemoryWindow")
		before = _fingerprint()
		assert(source.accessibility_name.ends_with("%d/4"%LOGIC.reached(n)))
		if revised:
			record = true
			_mark("stage%d"%n)
			await _frames(2 if compact else 5)
			record = false
			_key(KEY_M)
			await _frames(12)
			assert(road.has_table_modal() and road._table_modal.pages.size()==LOGIC.reached(n))
			_key(KEY_ESCAPE)
			await _frames(3)
			assert(not road.has_table_modal() and _fingerprint()==before)
	if revised:
		_key(KEY_M)
		await _frames(1)
		_key(KEY_ESCAPE)
		await _frames(3)
		assert(not road.has_table_modal() and _fingerprint()==before)
	if revised:
		# Final deal. Record the same live input sequence on each revision.
		record = true
		_mark("open")
		_key(KEY_M)
		await _frames(15)
		viewer = road._table_modal
		assert(viewer.pages.size()==4)
		_hover(Vector2(772,518))
		await _frames(2)
		_mark("route")
		await _frames(3 if compact else 43)
		for idx in 4:
			if idx==0:
				await _click(viewer.actions.spot0)
			else:
				_key(KEY_RIGHT)
			_hover(Vector2(770,515))
			await _frames(23 if idx==0 else 14)
			assert(viewer.detail and viewer.selected==idx and viewer.phase==1.0)
			_mark("scene%d"%(idx+1))
			await _frames(2 if compact else 55)
		_key(KEY_ESCAPE)
		await _frames(17)
		assert(not viewer.detail and viewer.phase==0.0)
		_mark("return")
		_key(KEY_ESCAPE)
		await _frames(5)
		assert(not road.has_table_modal() and _fingerprint()==before)
		assert(root.gui_get_focus_owner()==source)
		record = false
		# Test all map hotspots, including the separate pin at the mill.
		_key(KEY_M)
		await _frames(14)
		viewer = road._table_modal
		for idx in [0,1,2,3,-1]:
			await _click(viewer.actions["spot%d"%idx if idx>=0 else "pin0"])
			assert(viewer.detail and viewer.selected==maxi(0,idx))
			_key(KEY_ESCAPE)
			await _frames(18)
			assert(not viewer.detail)
		_key(KEY_ESCAPE)
		await _frames(3)
		assert(not road.has_table_modal() and _fingerprint()==before)
		print("FOUR_PANELS_PASS ",root.size)
	_key(KEY_F4)
	await _frames(8)
	_mark("gate")
	await _frames(3)
	_key(KEY_F4)
	await _frames(4)
	road.queue_free()
	await _frames(6)
	print("BANNER_PASS ",root.size," ",frame," hanging=",revised)
	quit()
