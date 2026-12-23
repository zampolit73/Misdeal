extends Node
## CI-only autoload. Each take starts in an isolated, disposable profile.
const THREAD := preload("res://scripts/table/journey_thread.gd")
const IDS := ["whispering_well", "moon_seal", "bone_patrol", "ash_rest",
	"rattling_bridge", "bone_crush", "black_altar", "chained_prisoner",
	"iron_wall", "last_bell", "bone_tax", "echo_crypt"]
const REJECTED := ["false_weights", "grave_bell", "jack", "debtor_bones", "candle_seller",
	"bone_shepherd", "bone_swarm", "gallows_volley", "last_camp", "wizard_tithe", "faceless_card", "curse_forge"]
var peaks := {}
var first_castle_mesh: Mesh
var first_rim: Mesh
var blackout := false
var wick_heights := {}
var out := OS.get_environment("MISDEAL_FATE_TEST")

func _ready() -> void:
	if not out.is_empty() and OS.get_user_data_dir().begins_with("/tmp/misdeal-fate-"):
		_test.call_deferred()
		get_tree().create_timer(108.0).timeout.connect(func(): get_tree().quit(2))

func _frames(n: int, movie := "") -> void:
	for i in n:
		await RenderingServer.frame_post_draw
		if movie.begins_with("zoom") or movie=="pulse":
			var ring := get_tree().current_scene.get_node("DealerHall/FateCircle")
			if ring.count > 0 and ring.age >= 0.0:
				assert(ring.cards[ring.count-1].position.y >= ring.TABLE_Y-0.001)
			var value: float = ring.ritual.strength
			peaks[movie] = maxf(value,peaks.get(movie,0.0))
			if movie=="zoom12" and ring.ritual.state.w>0.998:
				assert(ring.ritual.light.light_energy<0.001)
				assert(not ring.ritual.flames[0].visible)
				blackout = true
		if not movie.is_empty():
			var image := get_viewport().get_texture().get_image()
			assert(image.save_jpg(out.path_join("%s_%03d.jpg" % [movie, i]), 0.91) == OK)

func _snap(label: String) -> void:
	await RenderingServer.frame_post_draw
	assert(get_viewport().get_texture().get_image().save_png(out.path_join(label+".png")) == OK)
	print("CAPTURE ", label)

func _key(key: Key) -> void:
	for pressed in [true, false]:
		var e := InputEventKey.new()
		e.keycode = key
		e.physical_keycode = key
		e.pressed = pressed
		Input.parse_input_event(e)
		await get_tree().process_frame

func _take(n: int, automatic: bool) -> void:
	RunState.reset_run()
	assert(RunState.choose_protagonist("knight"))
	RunState.gold = 37
	RunState.wizard_wager_slots.clear()
	RunState.wizard_meddling_slots.clear()
	for i in n:
		RunState.active_card_id = IDS[i]
		RunState.active_rejected_card_id = REJECTED[i]
		RunState.last_battle_won = true
		RunState.complete_active_card()
		RunState.camp_stop.clear()
	RunState.fate_spread_last_milestone_shown = n - 4 if automatic else n
	RunState.current_offer_ids.assign(["lost_purse", "graveyard_ambush"] if n < 12 else ["bone_warden"])
	if automatic:
		var prior := THREAD.snapshot(RunState, 1, n, IDS[n-1])
		prior.art = null
		prior.session = RunState.get_meta("battle_plan_drafts", {})
		RunState.set_meta(THREAD.KEY, prior)
	var offers := RunState.current_offer_ids.duplicate()
	var history := RunState.fate_choice_history.duplicate(true)
	assert(get_tree().change_scene_to_file("res://scenes/table/table.tscn") == OK)
	await get_tree().scene_changed
	var table := get_tree().current_scene
	var tag := "4break" if n == 4 and automatic else str(n)
	if not table.has_node("DealerHall/FateCircle"):
		await get_tree().process_frame
	assert(table.has_node("DealerHall/FateCircle"))
	var ring := table.get_node("DealerHall/FateCircle")
	var camera: Camera3D = ring.camera
	var rim := table.get_node("DealerHall/TurnedRim") as MeshInstance3D
	if first_rim == null:
		first_rim = rim.mesh
		assert(first_rim.get_surface_count()==1)
		print("RIM_TRIANGLES ",first_rim.get_faces().size()/3)
	assert(rim.mesh==first_rim)
	assert(is_equal_approx(rim.mesh.get_aabb().size.x,8.736))
	assert(ring.leaves.size()==12)
	var first := ring.cards[0].get_node("Parchment") as MeshInstance3D
	assert(first.mesh.get_aabb().size.z>0.01)
	assert(first.mesh==ring.cards[11].get_node("Parchment").mesh)
	var owner: Control
	if not automatic:
		await _frames(48,"offer" if n==4 else "")
		assert(table.can_open_table_modal())
		owner = table.offer_buttons[0]
		owner.grab_focus()
		if n==4:
			await _touch_card(owner)
		await _snap("table"+tag)
		await _key(KEY_R)
	await _frames(96 if automatic else 54, "zoom"+tag)
	assert(is_instance_valid(table.fate_spread_overlay))
	assert(ring.camera == camera and ring.zoom == 1.0 and ring.cards.size() == 13)
	assert(ring.count == n and ring.age > 1.5)
	assert(ring.ritual.clasp.visible == (n < 12))
	assert(ring.ritual.plate.visible == (n < 12))
	assert(ring.ritual.clasp.mesh.get_aabb().size.y>0.10)
	assert(ring.ritual.plate.mesh.get_aabb().size.y>0.026)
	assert(ring.chains.strands.size()==3)
	if n<12:
		var mask: Vector3 = ring.ritual.plate.material_override.get_shader_parameter("straps")
		for lane in 3:
			assert(mask[lane]==(1.0 if n<4*(lane+1) else 0.0))
	assert(ring.ritual.finish.get_shader_parameter("ritual").x == 1.0)
	assert(ring.ritual.flames.size()==3)
	var wake: Vector4 = ring.ritual.state
	assert(wake == ring.ritual.finish.get_shader_parameter("omens"))
	assert(wake == ring.ritual.rim.get_shader_parameter("omens"))
	assert(wake == ring.ritual.patina.get_shader_parameter("omens"))
	assert(ring.ritual.flames[0].visible and ring.ritual.light.light_energy>0.0)
	wick_heights[n] = ring.ritual.flames[0].position.y
	if n==2:
		assert(wake==Vector4.ZERO)
	elif n==4:
		assert(wake.x>0.0 and wake.z==0.0)
	elif n==8:
		assert(wake.z>0.0)
	elif n==11:
		assert(wake.y>0.0 and ring.ritual.flames[0].rotation.y < -0.6)
	var fittings := ring.ritual.get_node("DeskFittings") as MeshInstance3D
	if first_castle_mesh == null:
		first_castle_mesh = fittings.mesh
	assert(first_castle_mesh == fittings.mesh)
	assert(fittings.mesh.get_surface_count()==1)
	if n == 12:
		assert(ring.ritual.strength<0.05)
		assert(blackout and wake.w==0 and wake.x==0)
	for i in 3:
		assert(ring.chains.strands[i].visible == (i >= floori(n/4.0)))
	for card in ring.cards:
		assert(card.visible and get_viewport().get_visible_rect().has_point(camera.unproject_position(card.position)))
	await _snap("open"+tag)
	if n == 11:
		await _frames(54,"pulse")
		await _survey(ring)
		await _treasures(table,true)
	if not automatic:
		await _key(KEY_LEFT)
		assert(ring.selected == n-2)
		await _key(KEY_RIGHT)
		assert(ring.selected == n-1)
	else:
		assert(table.get_node("FateSpreadButton/JourneyThread").has_meta("dealt"))
	await _key(KEY_ESCAPE)
	await _frames(23, "back"+tag)
	assert(table.can_open_table_modal() and offers == RunState.current_offer_ids)
	assert(history == RunState.fate_choice_history)
	await _snap("return"+tag)
	assert(ring.zoom == 0.0 and ring.camera == camera)
	if not automatic:
		assert(owner.has_focus())
		if n == 4:
			await _repeat(table, owner)
			await _treasures(table,false)
			await _inspect(table)


func _touch_card(owner: Control) -> void:
	var lift = owner.get_meta("table_card_lift")
	var zone := owner.get_global_rect()
	lift.pose(1,Vector2(-0.84,0.46))
	for i in 48:
		if i==35:
			lift.pose(0)
		elif i<35:
			lift.lean(Vector2(-0.84+1.66*smoothstep(0.0,34.0,i),0.46-0.63*sin(i*PI/34.0)))
		await RenderingServer.frame_post_draw
		assert(owner.get_global_rect().is_equal_approx(zone))
		assert(get_viewport().get_texture().get_image().save_jpg(out.path_join("lift_%03d.jpg" % i),0.96)==OK)
	assert(lift.mode==0 and not lift.cast_shadow.visible)
	print("OFFER_RETURN_PASS")

func _survey(ring: Node) -> void:
	var lens := Camera3D.new()
	var view := get_viewport()
	var saved := view.canvas_cull_mask
	ring.add_child(lens)
	lens.fov = 34.0
	lens.make_current()
	view.canvas_cull_mask = 0
	for take in 2:
		for i in 72:
			var u := smoothstep(0.0,1.0,float(i)/71.0)
			var target := Vector3(3.46,1.54,-0.41)
			var offset := Vector3(0.09+1.33*u,1.02+0.60*u,2.35-0.41*u)
			if take==1:
				target = Vector3(-3.12+0.36*u,1.10,0.69-1.79*u)
				offset = Vector3(-0.57+0.98*u,1.68+0.34*u,1.38-0.6*u)
			lens.position = target+offset
			lens.look_at(ring.to_global(target))
			await RenderingServer.frame_post_draw
			var file := out.path_join("survey%d_%03d.jpg" % [take,i])
			assert(view.get_texture().get_image().save_jpg(file,0.966)==OK)
	view.canvas_cull_mask = saved
	ring.camera.make_current()
	lens.queue_free()
	await _frames(2)
	assert(view.get_camera_3d()==ring.camera)
	print("SURVEY_PASS")

# QA-only lens. Temporarily hide the screen canvas and leave the real camera
# processing normally. Inspection angles never ship as player controls.
func _inspect(table: Node) -> void:
	var ring := table.get_node("DealerHall/FateCircle")
	var viewer: Camera3D = ring.camera
	var lens := Camera3D.new()
	ring.add_child(lens)
	lens.fov = 34.0
	lens.make_current()
	var viewport := get_viewport()
	var mask := viewport.canvas_cull_mask
	viewport.canvas_cull_mask = 0
	var objects: Array[Node] = ring.ritual.find_children("*","MeshInstance3D",true,false)
	var triangles := 0
	for item in objects:
		triangles += item.mesh.get_faces().size()/3
	assert(objects.size()==6 and triangles>24000 and triangles<37000)
	print("RITUAL_COST meshes=",objects.size()," triangles=",triangles)
	var aims := [Vector3(-3.13,1.20,0.96),Vector3(3.57,1.52,-0.44),Vector3(3.11,1.13,1.19),Vector3(-0.32,1.01,3.53)]
	for k in aims.size():
		var target: Vector3 = aims[k]
		var height: float = [1.37,0.87,1.39,0.88][k]
		var reach: float = [1.97,2.01,1.83,1.86][k]
		for f in 48:
			var u := smoothstep(0.0,1.0,f/47.0)
			var yaw: float = lerpf(-0.5,0.28,u) + [0.27,-0.28,-0.16,0.32][k]
			lens.position = target+Vector3(sin(yaw)*reach,height+0.40*u,cos(yaw)*reach)
			lens.look_at(ring.to_global(target))
			await RenderingServer.frame_post_draw
			var frame := viewport.get_texture().get_image()
			assert(frame.save_jpg(out.path_join("craft%d_%03d.jpg" % [k,f]),0.95)==OK)
	await _carving(lens)
	viewport.canvas_cull_mask = mask
	viewer.make_current()
	lens.queue_free()
	await _frames(2)
	assert(viewport.get_camera_3d()==viewer)
	print("CRAFT_VIEW_PASS")


# Continuous orbital paths around the real rim. Capture the changing
# grazing reflection, the vertical apron and the candle-side return.
func _carving(lens: Camera3D) -> void:
	var ritual = lens.get_parent().ritual
	var low := Vector3.ONE*10.0
	var high := Vector3.ZERO
	for take in 3:
		for f in 72:
			var u := smoothstep(0.0,1.0,float(f)/71.0)
			var theta: float = [1.82-0.50*u,1.30+0.42*u,-0.08+0.18*u][take]
			var outward := Vector3(cos(theta),0,sin(theta))
			var focus: Vector3 = [outward*3.88+Vector3.UP*1.078,
				outward*4.324+Vector3.UP*(0.91+0.12*u),
				Vector3(3.71,1.20+0.22*u,-0.21)][take]
			var pitch: float = [1.13+0.55*u,0.12+0.47*u,0.58+1.04*u][take]
			var distance: float = [0.93-0.37*u,1.11+0.19*u,1.97-0.30*u][take]
			var pan: float = [-0.69+0.91*u,0.41-0.84*u,-1.32+0.91*u][take]
			lens.position = focus+outward.rotated(Vector3.UP,pan)*distance+Vector3.UP*pitch
			lens.look_at(lens.get_parent().to_global(focus))
			await RenderingServer.frame_post_draw
			var lamps: Vector3 = ritual.rim.get_shader_parameter("firelight")
			assert(lamps==ritual.finish.get_shader_parameter("firelight"))
			assert(lamps==ritual.patina.get_shader_parameter("firelight"))
			low = low.min(lamps)
			high = high.max(lamps)
			var frame := get_viewport().get_texture().get_image()
			assert(frame.save_jpg(out.path_join("oak%d_%03d.jpg" % [take,f]),0.968)==OK)
	for i in 3:
		assert(low[i]>0.0 and high[i]-low[i]>0.32 and high[i]<1.9)
	print("CARVING_PASS ",low," ",high)


# Same lighting and live models as F5. Only the test can move the inspection
# lens or exercise the discard tray with a synthetic counter.
func _treasures(table: Node, seal: bool) -> void:
	var stage := table.get_node("DealerHall")
	var ring := stage.get_node("FateCircle")
	var viewer: Camera3D = ring.camera
	var lens := Camera3D.new()
	ring.add_child(lens)
	lens.fov = 34.0
	lens.make_current()
	var viewport := get_viewport()
	var mask := viewport.canvas_cull_mask
	viewport.canvas_cull_mask = 0
	var counter := table.get_node("DiscardCount") as Label
	var label := counter.text
	var initial: Vector2i = stage.fittings_3d.shown
	var shots := ["reliquary"] if seal else ["draw", "well", "discard"]
	for shot: String in shots:
		var west := shot=="draw"
		if shot=="discard":
			counter.text = "12"
			await _frames(2)
			assert(stage.fittings_3d.shown.y==12)
		var total := 64 if seal else 52
		var target := Vector3(-2.415 if west else 2.415,1.196 if west else 1.155,2.28)
		if seal:
			target = Vector3(0,1.179,0.20)
		for i in total:
			var t := smoothstep(0.0,1.0,float(i)/(total-1))
			var yaw := lerpf(-0.62,0.30,t)*(1.0 if west else -1.0)
			var height := lerpf(0.674,1.74,t)
			var reach := lerpf(1.493,0.76,t)
			if seal:
				yaw = lerpf(-0.49,0.47,t)
				height = lerpf(1.16,2.42,t)
				reach = lerpf(1.97,0.74,t)
			lens.position = target+Vector3(sin(yaw)*reach,height,cos(yaw)*reach)
			lens.look_at(ring.to_global(target))
			await RenderingServer.frame_post_draw
			var image := viewport.get_texture().get_image()
			assert(image.save_jpg(out.path_join("%s_%03d.jpg" % [shot,i]),0.965)==OK)
		print("LENS_PASS ",shot," ",stage.fittings_3d.shown)
	if not seal:
		var leaves := stage.get_node("DiscardPile/Leaves") as MeshInstance3D
		var top := leaves.get_node("UpperCard/CompassLeaf") as MeshInstance3D
		var other := stage.get_node("DrawPile/Leaves/UpperCard/CompassLeaf") as MeshInstance3D
		assert(top.mesh==other.mesh and top.mesh.get_aabb().size.y>0.012)
		for count in [1,64,0]:
			counter.text = str(count)
			await _frames(2)
			assert(stage.fittings_3d.shown.y==count)
			assert(top.is_visible_in_tree()==(count>0))
			if count==0:
				assert(leaves.mesh==null)
			else:
				assert(absf(leaves.get_aabb().end.y-top.get_parent().position.y)<0.003)
				await _snap("tray"+str(count))
		print("DECK_BOUNDARY_PASS")
	counter.text = label
	viewport.canvas_cull_mask = mask
	viewer.make_current()
	lens.queue_free()
	await _frames(2)
	assert(viewport.get_camera_3d()==viewer and stage.fittings_3d.shown==initial)
	print("RELIC_PASS ",seal)


func _repeat(table: Node, owner: Control) -> void:
	var start := owner.get_global_rect()
	var window := get_window()
	window.size = Vector2i(960,540)
	await _frames(3)
	for down in [true,false]:
		var press := InputEventMouseButton.new()
		press.position = table.get_node("ReadFate").get_global_rect().get_center()
		press.button_index = MOUSE_BUTTON_LEFT
		press.pressed = down
		get_viewport().push_input(press,true)
		await get_tree().process_frame
	await _frames(27)
	assert(table.has_table_modal())
	await _snap("open960")
	await _key(KEY_R)
	await _frames(19)
	assert(table.can_open_table_modal())
	await _key(KEY_F4)
	await _frames(3)
	assert(not table.has_node("DealerHall") and owner.scale.is_equal_approx(Vector2.ONE))
	await _key(KEY_R)
	await _frames(15)
	assert(table.fate_spread_overlay.has_node("Frame"))
	await _key(KEY_ESCAPE)
	await _frames(10)
	await _key(KEY_F4)
	await _frames(4)
	assert(table.has_node("DealerHall/FateCircle") and owner.get_global_rect().is_equal_approx(start))
	await _key(KEY_R)
	await _frames(4)
	await _key(KEY_ESCAPE)
	await _frames(14)
	assert(table.can_open_table_modal() and owner.has_focus())
	window.size = Vector2i(1280,720)
	await _frames(2)
	print("FATE_REPEAT_PASS")

func _road() -> void:
	var save = preload("res://scripts/core/run_save_service.gd").instance()
	RunState.reset_run()
	assert(RunState.choose_protagonist("ranger"))
	RunState.recruit_companion("knight","QA joined")
	for id in ["whispering_well", "moon_seal", "bone_patrol", "graveyard_ambush", "ash_rest",
			"rattling_bridge", "lost_purse", "bone_crush", "black_altar", "chained_prisoner",
			"iron_wall", "last_bell", "bone_warden"]:
		RunState.active_card_id = id
		RunState.last_battle_won = true
		RunState.complete_active_card()
		RunState.camp_stop.clear()
	assert(save.write_slot(RunState))
	assert(get_tree().change_scene_to_file(save.CAMPAIGN) == OK)
	await get_tree().scene_changed
	var campaign := get_tree().current_scene
	campaign.route_seed = 713
	campaign.comic.step(4)
	await get_tree().process_frame
	assert(campaign.continue_to_road())
	var deck: Control = campaign.deck
	await _frames(34,"deal")
	var stage: Node = deck.road_view.stage
	var slot: Dictionary = save.read_slot(RunState)
	var route := preload("res://scripts/core/act2_southern_road_run.gd").new()
	route.setup(713)
	for i in 12:
		route.deal()
		assert(route.choose(route.offered[0].id))
		route._complete("Путь пройден")
	deck.route = route
	deck._show_offers()
	await _frames(25)
	await _key(KEY_R)
	await _frames(25)
	var ring := stage.get_node("FateCircle")
	assert(ring.count == 12 and ring.zoom == 1.0 and deck.has_table_modal())
	assert(ring.captions[12] == "Гарт")
	var road_mesh := ring.ritual.get_node("DeskFittings") as MeshInstance3D
	assert(road_mesh.mesh!=first_castle_mesh)
	assert(stage.get_node("TurnedRim").mesh==first_rim)
	assert(ring.ritual.rim.get_shader_parameter("firelight").x>0)
	assert(not ring.ritual.plate.visible and not ring.ritual.clasp.visible)
	assert(stage.has_node("DrawPile/Leaves/UpperCard/CompassLeaf"))
	assert(road_mesh.mesh.get_aabb().position.x>3.0)
	assert(ring.ritual.flames.size()==3)
	await _snap("gart")
	await _key(KEY_R)
	await _frames(20)
	assert(not deck.has_table_modal() and stage == deck.road_view.stage)
	assert(route.history.size() == 12 and save.read_slot(RunState) == slot)
	print("FATE_ROAD_PASS")

func _test() -> void:
	await _frames(24)
	await _take(2,false)
	await _take(4, false)
	await _take(4, true)
	await _take(11, false)
	await _take(8, true)
	await _take(12, true)
	assert(wick_heights[2]==wick_heights[4] and wick_heights[4]>wick_heights[8])
	assert(wick_heights[8]>wick_heights[11] and wick_heights[11]>=wick_heights[12])
	print("TABLE_WAKE_PASS ",wick_heights," blackout=",blackout)
	assert(peaks.zoom4 < peaks.zoom8 and peaks.zoom8 < peaks.pulse and peaks.pulse>0.86)
	print("FATE_AWAKEN_PASS ",peaks)
	await _road()
	print("FATE_CAMERA_PASS")
	get_tree().quit()
