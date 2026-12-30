extends "res://scripts/table/table_scenery.gd"
const STAGE := preload("res://scripts/qa/table_3d_stage.gd")
const SAVE := preload("res://scripts/core/run_save_service.gd")
const TABLE := "res://scenes/table/table.tscn"
var evidence := ""

func launch() -> void:
	var session := get_parent()
	if SAVE.instance() != session.qa_save or not session.qa_save.path.begins_with(session.sandbox+"/"):
		_fail("profile isolation")
		return
	RunState.reset_run()
	if not RunState.choose_protagonist("knight"):
		_fail("knight unavailable")
		return
	evidence = OS.get_environment("MISDEAL_LIVE_TABLE_QA")
	if not evidence.is_empty():
		# Only the automated path pins the first deal.
		RunState.current_offer_ids.assign(["lost_purse","bone_patrol"])

	if get_tree().change_scene_to_file(TABLE) != OK:
		_fail("table unavailable")
	elif not evidence.is_empty():
		_check()

# SceneTransition also swaps current_scene directly after a threaded load.
func _process(delta: float) -> void:
	_elapsed += delta
	var current := get_tree().current_scene
	if current != null and (not is_instance_valid(table) or current != table) and current.scene_file_path in [TABLE, get_parent().HUB]:
		_enter_scene()

func _enter_scene() -> void:
	var scene := get_tree().current_scene
	if scene == null or scene.scene_file_path != TABLE:
		if scene != null and scene.scene_file_path == get_parent().HUB:
			queue_free()
		return
	_mount(scene as Control)

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F4 and not event.alt_pressed:
		if is_instance_valid(table) and table == get_tree().current_scene and table.can_open_table_modal():
			get_viewport().set_input_as_handled()
			enabled = not enabled
			_apply()

func _fail(reason: String) -> void:
	push_error("LIVE_TABLE_FAIL "+reason)
	get_tree().quit(1)

func _frame(id: String) -> void:
	if DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		var shot := get_viewport().get_texture().get_image()
		# Store the long castle reel without reducing its size or sample count.
		if id.begins_with("castle_") and OS.get_environment("MISDEAL_DEALER_REEL")!="1":
			if shot.save_webp(evidence.path_join(id+".webp"),false)!=OK:
				_fail("capture "+id)
		elif shot.save_png(evidence.path_join(id+".png")) != OK:
			_fail("capture "+id)

func _wait_scene(path: String) -> bool:
	for i: int in range(1200):
		if DisplayServer.get_name() == "headless":
			OS.delay_msec(3)
		await get_tree().process_frame
		var scene := get_tree().current_scene
		if scene != null and scene.scene_file_path == path and not SceneTransition._busy:
			if path != TABLE or (table == scene and scene.can_open_table_modal()):
				return true
	return false

# A controlled lighting study, independent of the profile. Hide the live HUD
# and offers so the study cannot represent an invented campaign checkpoint.
func _study_castle(stage: Node, preview := false) -> void:
	var before := RunState.current_offer_ids.duplicate()
	var count := RunState.cards_resolved
	var saved_clock: float = stage.clock
	var saved_night: float = stage.night_clock
	# Split the two reels between the CI runs. In canvas_items stretch
	# the logical width is identical at both window sizes.
	var sample_size := 1 if preview or OS.get_environment("MISDEAL_DEALER_REEL") == "1" else 48
	var air := stage.hall.get_node_or_null("WindowLight") as MeshInstance3D
	if air==null or air.mesh==null or air.mesh.get_surface_count()!=1 or not air.is_visible_in_tree():
		_fail("missing gallery light batch")
		return
	var courtyard := stage.get_node_or_null("CastleWatch") as MeshInstance3D
	if courtyard==null or courtyard.mesh==null or courtyard.mesh.get_surface_count()!=1 or not courtyard.is_visible_in_tree():
		_fail("missing courtyard or split draw surface")
		return
	var exterior := courtyard.material_override as ShaderMaterial
	if exterior==null:
		_fail("missing courtyard shader")
		return
	var scatter := air.material_override as ShaderMaterial
	var tiles := stage.hall.material_override as ShaderMaterial
	if scatter==null or tiles==null:
		_fail("missing gallery shaders")
		return
	# Guard the source of the heraldry independently of the cloth pose.
	var banner := tiles.get_shader_parameter("standard_map") as Texture2D
	if banner == null or banner != exterior.get_shader_parameter("standard_map") or stage.approved_art == null:
		_fail("missing shared D416 standard")
		return
	var reference: Image = stage.approved_art.get_region(Rect2i(1106,65,88,108))
	var sample := banner.get_image()
	if sample == null or sample.get_size() != reference.get_size():
		_fail("wrong D416 standard dimensions")
		return
	sample.clear_mipmaps()
	sample.convert(Image.FORMAT_RGBA8)
	reference.convert(Image.FORMAT_RGBA8)
	if sample.get_data() != reference.get_data():
		_fail("standard differs from D416")
		return
	print("LIVE_STANDARD_PASS D416 88x108")
	var contacts := tiles.get_shader_parameter("contact_atlas") as Texture2D
	if contacts==null or contacts.get_width()!=2048 or contacts.get_height()!=608:
		_fail("missing gallery contact bake")
		return
	print("LIVE_CONTACT_PASS 2048x608")
	# Exercise the live spring independently of settled gallery stills.
	for hz: int in [30,60,120]:
		var initial: float = stage.hall.banner_pressure(0.0,3,true)
		var current: float = stage.hall.banner_pressure(0.0,4)
		if not is_equal_approx(current,initial):
			_fail("banner snapped at phase change")
			return
		for frame_idx: int in range(1,hz+1):
			var next_load: float = stage.hall.banner_pressure(float(frame_idx)/hz,4)
			if next_load<current or next_load>1.0:
				_fail("unstable banner pressure")
				return
			current=next_load
		if absf(current-(1.0-(1.0-initial)*6.0*exp(-5.0)))>0.0001:
			_fail("banner response depends on frame rate")
			return
	print("LIVE_WIND_PASS 30 60 120")
	if stage.watch.chimneys.size()!=12:
		_fail("missing flues")
		return
	# Exercise the three lighting states at an identical time and camera.
	# Do not unlock memories in the player's profile.
	for memories: int in [0,12,24]:
		var restored := memories/24.0
		stage.hall.light(saved_night,0,Vector3.ZERO,Color(1,1,1,restored),true)
		if not is_equal_approx(float(tiles.get_shader_parameter("restored")),restored):
			_fail("missing chapel light")
			return
		await _frame("chapel_%02d" % memories)
	stage._update_castle()
	print("LIVE_GLASS_PASS 0 12 24, flues=12")
	var thresholds := [0,0,0,1,1,1,2,2,2,3,3,3,4]
	var districts := [0,0,0,0,1,1,1,1,1,2,2,2,2]
	var probe := STAGE.Vigil.new()
	for total: int in range(13):
		if probe.city_at(total,total==12,0.0,false)!=float(districts[total]):
			probe.free()
			_fail("city restore %d"%total)
			return
		if total in [4,9]:
			var city_origin := float(districts[total]-1)
			for city_tick: int in range(4):
				var value := probe.city_at(total,false,city_tick*1.2,city_tick!=2)
				if not is_equal_approx(value,city_origin+0.5*mini(city_tick,2)):
					probe.free()
					_fail("city transition %d"%total)
					return
	probe.free()
	print("LIVE_DISTRICTS_PASS I-XIII and both returns")
	for resolved: int in range(13):
		if STAGE.Vigil.phase_for(resolved,resolved==12) != thresholds[resolved]:
			_fail("castle thresholds")
			return
	for phase: int in range(5):
		stage.preview_phase = STAGE.Vigil.phase_for(phase*3,phase==4)
		stage.night_clock = 1.60+phase*2.0
		for i: int in range(sample_size):
			stage._process(1.0/24.0)
			if i==0 or i==sample_size-1:
				var transit := STAGE.Vigil.cloud_transit(stage.night_clock,phase)
				for surface: ShaderMaterial in [tiles,exterior]:
					if not is_equal_approx(float(surface.get_shader_parameter("overcast")),transit):
						_fail("cloud light detached from sky")
						return
				if not is_equal_approx(stage.body_study.vigil,smoothstep(0.0,4.0,phase)):
					_fail("vigil pose out of phase")
					return
				for surface: ShaderMaterial in [scatter,tiles,exterior]:
					if surface.get_shader_parameter("night")!=float(phase) or not is_equal_approx(float(surface.get_shader_parameter("hours")),stage.night_clock):
						_fail("gallery clock or phase")
						return
			await _frame("castle_%d_%02d" % [phase,i])
	if sample_size==1 and OS.get_environment("MISDEAL_DEALER_REEL")=="1":
		await _watch_details(stage)
	stage.preview_phase = -1
	stage.night_clock = saved_night
	stage.hall.banner_pressure(saved_night,STAGE.Vigil.phase_for(count,RunState.is_boss_due()),true)
	stage.clock = saved_clock
	stage._process(0.0)
	if sample_size==48:
		# Sample long waits at their native speed. Only skip the dead time
		# between gestures. No input events or gameplay timers are driven.
		var old_focus: int = stage.inspected
		stage.inspected = -1
		var actor = stage.body_study
		actor.say("")
		for take: int in range(3):
			var start: float = [5.19,8.93,12.71][take]
			actor.act(0.0,true,false)
			actor.act(start,false,false)
			for tick: int in range(64 if take==2 else 40):
				stage._process(1.0/24.0)
				await _frame("idle_%d_%02d" % [take,tick])
		stage.inspected = old_focus
		actor.act(0.5,true,false)
		stage.night_clock = saved_night
		stage.clock = saved_clock
		stage._process(0.0)
		print("LIVE_IDLE_PASS 144 frames")
	if RunState.current_offer_ids!=before or RunState.cards_resolved!=count:
		_fail("castle study changed the deal")
		return
	print("LIVE_VIGIL_PASS sky, hall, posture at all five phases")
	print("LIVE_WINDOW_LIGHT_PASS one air surface and synchronized flagstones")
	print("LIVE_CASTLE_PASS 13 positions, 5 phases, ",sample_size," frames per phase")

# Supersample the two windows from the same seat, without advancing the deal.
func _watch_details(stage: Node) -> void:
	var cam: Camera3D = stage.camera
	var window := SubViewport.new()
	window.size = Vector2i(768,432)
	window.world_3d = cam.get_world_3d()
	window.msaa_3d = Viewport.MSAA_4X
	window.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(window)
	var lens := Camera3D.new()
	window.add_child(lens)
	lens.global_transform = cam.global_transform
	lens.current = true
	var pixel := 2.0*cam.near*tan(deg_to_rad(cam.fov*0.5))/720.0
	for take: int in range(3):
		var offset := Vector2(-400,140) if take==2 else Vector2(390,116)
		lens.set_frustum(104.0*pixel,offset*pixel,cam.near,cam.far)
		stage.preview_phase = 2 if take==1 else 0
		for tick: int in range(24):
			stage.night_clock = float([2.45,4.36,0.34][take])+tick/12.0
			stage._update_castle()
			window.render_target_update_mode = SubViewport.UPDATE_ONCE
			await RenderingServer.frame_post_draw
			var shot := window.get_texture().get_image()
			if shot==null or shot.save_webp(evidence.path_join("watch_%d_%02d.webp"%[take,tick]),false)!=OK:
				window.queue_free()
				_fail("watch detail")
				return
	# Matched times from the seat. Only the inspection lens changes.
	window.size = Vector2i(400,480)
	for lamp_side: int in range(2):
		var lamp_offset := Vector2(-364,103) if lamp_side==0 else Vector2(343,96)
		lens.set_frustum(82.0*pixel,lamp_offset*pixel,cam.near,cam.far)
		stage.preview_phase = 0
		for lamp_tick: int in range(24):
			stage.night_clock = 1.60+lamp_tick/12.0
			stage._update_castle()
			window.render_target_update_mode = SubViewport.UPDATE_ONCE
			await RenderingServer.frame_post_draw
			var lamp_shot := window.get_texture().get_image()
			if lamp_shot==null or lamp_shot.save_webp(evidence.path_join("lantern_%d_%02d.webp"%[lamp_side,lamp_tick]),false)!=OK:
				window.queue_free()
				_fail("lantern detail")
				return
	print("LIVE_LANTERN_PASS 2 takes x 24 frames")
	window.queue_free()
	print("LIVE_WATCH_PASS 3 takes x 24 frames")


# Off-axis detail from the seat, preserving the same 216 x 472 design-pixel
# field of view. Two extra QA angles inspect the trim, wax and shelf supports.
func _cabinet_detail(cam: Camera3D) -> void:
	var window := SubViewport.new()
	window.size = Vector2i(864,1888)
	window.world_3d = cam.get_world_3d()
	window.msaa_3d = Viewport.MSAA_4X
	window.render_target_update_mode = SubViewport.UPDATE_ONCE
	add_child(window)
	var lens := Camera3D.new()
	window.add_child(lens)
	lens.global_transform = cam.global_transform
	lens.current = true
	var pixel := 2.0*cam.near*tan(deg_to_rad(cam.fov*0.5))/720.0
	lens.set_frustum(472.0*pixel,Vector2(-532,124)*pixel,cam.near,cam.far)
	await RenderingServer.frame_post_draw
	var shot := window.get_texture().get_image()
	if shot == null or shot.get_size() != Vector2i(864,1888) or shot.save_webp(evidence.path_join("cabinet_detail.webp"),false) != OK:
		window.queue_free()
		_fail("cabinet detail")
		return
	# Keep the game camera, clock, hover state and viewport untouched.
	var aim := Vector3(-7.407,2.44,-4.23)
	for index: int in range(2):
		var angle := 0.975 if index==0 else 0.52
		var radius := 9.83
		lens.global_position = aim+Vector3(radius*sin(angle),0.46-0.23*index,radius*cos(angle))
		lens.look_at(aim)
		lens.rotate_object_local(Vector3.BACK,-radius*sin(angle)*0.019)
		lens.set_perspective(rad_to_deg(2.0*atan(768.0/(radius*256.0))),cam.near,cam.far)
		window.render_target_update_mode = SubViewport.UPDATE_ONCE
		await RenderingServer.frame_post_draw
		shot = window.get_texture().get_image()
		if shot==null or shot.save_webp(evidence.path_join("cabinet_angle_%d.webp"%index),false)!=OK:
			window.queue_free()
			_fail("cabinet angle")
			return
	# Three close studies of the display bindings, still lit by the room.
	window.size = Vector2i(1320,1080)
	var distance := 4.0
	lens.set_perspective(rad_to_deg(2.0*atan(540.0/(distance*815.0))),cam.near,cam.far)
	for archive: bool in [false,true]:
		var y := 1.79 if archive else 2.98
		var target := Vector3(-7.42,y,-3.545-0.29*y-(0.295 if archive else 0.025))
		for view: int in range(3):
			var yaw: float = [1.14,0.78,2.24][view]
			# The reverse sightline crosses the rear arcade. Clip it before the shelf.
			lens.near = distance-0.75 if view==2 else cam.near
			lens.global_position = target+Vector3(distance*sin(yaw),0.1333*distance,distance*cos(yaw))
			lens.look_at(target)
			lens.rotate_object_local(Vector3.BACK,-0.208)
			window.render_target_update_mode = SubViewport.UPDATE_ONCE
			await RenderingServer.frame_post_draw
			shot = window.get_texture().get_image()
			var filename := "folio_archive" if archive else "folio_squad"
			filename += "_pages.webp" if view==2 else ("_oblique.webp" if view==1 else ".webp")
			if shot==null or shot.get_size()!=window.size:
				window.queue_free()
				_fail(filename)
				return
			var path := evidence.path_join(filename)
			if shot.save_webp(path,false)!=OK:
				window.queue_free()
				_fail(filename)
				return
	# Off-axis studies of the two aisles. Keep the seat, elapsed time,
	# projection centre of the game viewport and hit rectangles untouched.
	window.size = Vector2i(1230,1440)
	lens.global_transform = cam.global_transform
	for east: bool in [false,true]:
		lens.set_frustum(480.0*pixel,Vector2(435 if east else -435,120)*pixel,cam.near,cam.far)
		window.render_target_update_mode = SubViewport.UPDATE_ONCE
		await RenderingServer.frame_post_draw
		shot = window.get_texture().get_image()
		var file := "gallery_east.webp" if east else "gallery_west.webp"
		if shot==null or shot.get_size()!=window.size or shot.save_webp(evidence.path_join(file),false)!=OK:
			window.queue_free()
			_fail(file)
			return
	window.size = Vector2i(896,1344)
	lens.global_transform = cam.global_transform
	for east: bool in [false,true]:
		lens.set_frustum(224.0*pixel,Vector2(261 if east else -261,164)*pixel,cam.near,cam.far)
		window.render_target_update_mode = SubViewport.UPDATE_ONCE
		await RenderingServer.frame_post_draw
		shot = window.get_texture().get_image()
		var file := "banner_east.webp" if east else "banner_west.webp"
		if shot==null or shot.get_size()!=window.size or shot.save_webp(evidence.path_join(file),false)!=OK:
			window.queue_free()
			_fail(file)
			return
	print("LIVE_BANNER_PASS west east 896x1344")
	# Resolve the upper stitching at eight samples per seat pixel.
	window.size = Vector2i(1152,896)
	lens.set_frustum(112.0*pixel,Vector2(-261,213)*pixel,cam.near,cam.far)
	window.render_target_update_mode = SubViewport.UPDATE_ONCE
	await RenderingServer.frame_post_draw
	shot = window.get_texture().get_image()
	if shot==null or shot.get_size()!=window.size or shot.save_webp(evidence.path_join("banner_stitch.webp"),false)!=OK:
		window.queue_free()
		_fail("banner_stitch.webp")
		return
	print("LIVE_STITCH_PASS 1152x896")
	# Capture the paired capitals and their junction with the new wall.
	window.size = Vector2i(1216,1088)
	for east: bool in [false,true]:
		lens.set_frustum(272.0*pixel,Vector2(309 if east else -309,201)*pixel,cam.near,cam.far)
		window.render_target_update_mode = SubViewport.UPDATE_ONCE
		await RenderingServer.frame_post_draw
		shot = window.get_texture().get_image()
		var file := "masonry_east.webp" if east else "masonry_west.webp"
		if shot==null or shot.get_size()!=window.size or shot.save_webp(evidence.path_join(file),false)!=OK:
			window.queue_free()
			_fail(file)
			return
	print("LIVE_MASONRY_PASS west east 1216x1088")
	# Inspect the live trays and turned edge without moving the player camera.
	window.size = Vector2i(1280,800)
	for index: int in range(3):
		var side := -1.0 if index==0 else 1.0
		var target := Vector3(side*STAGE.Joinery.PILE_X,1.19,STAGE.Joinery.PILE_Z)
		var offset := Vector3(side*0.41,1.41,1.94)
		var file := "tray_draw.webp" if index==0 else "tray_discard.webp"
		if index==2:
			file = "turned_rim.webp"
			target = Vector3(0.72,0.995,4.17)
			offset = Vector3(-0.68,0.754,1.86)
		lens.global_position = target+offset
		lens.look_at(target)
		lens.set_perspective(24.0 if index!=2 else 29.0,cam.near,cam.far)
		window.render_target_update_mode = SubViewport.UPDATE_ONCE
		await RenderingServer.frame_post_draw
		shot = window.get_texture().get_image()
		if shot==null or shot.get_size()!=window.size or shot.save_webp(evidence.path_join(file),false)!=OK:
			window.queue_free()
			_fail(file)
			return
	print("LIVE_JOINERY_PASS 1280x800 draw, discard and rim")
	print("LIVE_GALLERY_PASS 1230x1440 west and east")
	print("LIVE_FOLIOS_PASS 1320x1080 Squad and Archive at three angles")
	window.queue_free()
	print("LIVE_CABINET_DETAIL_PASS 864x1888 seat and two inspection angles")

# QA-only details. Render the actual skinned model in the existing hall,
# with the same lights and pose. Do not advance the focus reel or change saves.
func _details(stage: Node, scope := "capture") -> void:
	if DisplayServer.get_name() == "headless":
		return
	var layers: Array[CanvasItem] = []
	for child in table.get_children():
		if child is CanvasItem and child.visible:
			layers.append(child)
			child.hide()
	var cam: Camera3D = stage.camera
	var saved := cam.transform
	var fov := cam.fov
	stage.set_process(false)
	if scope!="dealer":
		await _study_castle(stage,scope in ["hall","watch"])
		if scope!="watch" and OS.get_environment("MISDEAL_DEALER_REEL") == "1":
			await _cabinet_detail(cam)
	if scope not in ["hall","watch"]:
		await _dealer_details(stage,cam)
		if scope=="capture" and OS.get_environment("MISDEAL_DEALER_REEL")=="1":
			await _acting_sheet(stage,cam)
			await _sleeve_release(stage,cam)
	cam.transform = saved
	cam.fov = fov
	stage.set_process(true)
	for layer in layers:
		layer.show()

# Diagnostic only. Use a fixed pose and the real actor after all paired
# shots. Never trigger a game event or mutate the campaign to get a cue.
func _acting_sheet(stage: Node,cam: Camera3D) -> void:
	var actor = stage.body_study
	cam.position = Vector3(-0.23,3.57,2.70)
	cam.look_at(Vector3(0.0,3.56,-2.19))
	cam.fov = 19.5
	actor.say("")
	for cue: String in actor.EXPRESSION_KEYS:
		actor.respond(0.0)
		actor.act(4.0,true,false)
		actor.react_to(cue)
		for tick in range(12):
			actor.act(1.0/24.0,true,false)
		actor.aim(0.0,0.0)
		actor.pose(3.10,-1,0.0)
		if not actor.expression.is_finite() or not actor.mouth_pose.is_finite():
			_fail("invalid facial pose "+cue)
			return
		await _frame("cue_"+cue)
	actor.set_viseme(0.75,1.0)
	actor.act(0.5,true,false)
	if actor.voice.distance_to(Vector2(0.75,1.0))>0.01:
		_fail("recorded viseme input")
		return
	actor.set_viseme(-1.0,0.0)
	actor.act(0.5,true,false)
	if actor.voice.length()>0.01:
		_fail("release to text")
		return
	print("LIVE_EXPRESSIONS_PASS count=",actor.EXPRESSION_KEYS.size())


# Paired diagnostic only. Freeze the rig for each pair and toggle just
# the added sleeve displacement. No campaign choice is consumed.
func _sleeve_release(stage: Node,cam: Camera3D) -> void:
	var actor = stage.body_study
	if actor.sleeves.size()!=2:
		_fail("missing sleeve material")
		return
	var arm := actor.sleeves[1] as ShaderMaterial
	cam.position = Vector3(1.93,3.29,1.31)
	cam.look_at(Vector3(2.64,1.71,-1.09))
	cam.fov = 34.0
	var peak := 0.0
	var tail := 0.0
	for tick in range(46):
		var phase := clampf(tick/30.0,0.0,1.0)
		actor.pose(8.0+tick/24.0,0,sin(PI*phase),phase)
		stage._update_contact()
		var state: Vector3 = arm.get_shader_parameter("velvet_motion")
		tail = Vector2(state.x,state.y).length()
		peak = maxf(peak,tail)
		for enabled_layer: int in [0,1]:
			arm.set_shader_parameter("velvet_motion",Vector3(state.x,state.y,float(enabled_layer)))
			await RenderingServer.frame_post_draw
			var frame := get_viewport().get_texture().get_image()
			var name := "velvet_%d_%02d.webp" % [enabled_layer,tick]
			if frame==null or frame.save_webp(evidence.path_join(name),true,0.96)!=OK:
				_fail("capture "+name)
				return
	if not is_finite(peak) or peak<0.003 or peak>0.063 or tail>0.008:
		_fail("sleeve release %.5f %.5f" % [peak,tail])
		return
	print("LIVE_SLEEVE_PASS pairs=46 peak=",peak," tail=",tail)
	stage._process(0.0)

func _measure_table() -> void:
	# A rendered, unpaused table with UI. Do not charge file encoding
	# to the frame interval. These counters include the room and cards.
	await RenderingServer.frame_post_draw
	var timings: Array[float] = []
	var last := Time.get_ticks_usec()
	for frame in range(16):
		await RenderingServer.frame_post_draw
		var now := Time.get_ticks_usec()
		timings.append((now-last)/1000.0)
		last = now
	timings.sort()
	print("LIVE_TABLE_COST n=16 median_ms=",(timings[7]+timings[8])*0.5,
		" max_ms=",timings[15]," draws=",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),
		" primitives=",Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME),
		" video_bytes=",Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED),
		" texture_bytes=",Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED))


func _dealer_details(stage: Node,cam: Camera3D) -> void:
	cam.position = Vector3(-0.66,3.57,2.70)
	cam.look_at(Vector3(0.0,3.46,-2.19))
	cam.fov = 32.5
	await _frame("08_portrait")
	if OS.get_environment("MISDEAL_DEALER_REEL") == "1":
		# Inspect pupil, lid corners and strand filtering at the same frozen pose.
		cam.look_at(Vector3(0.0,3.64,-2.19))
		cam.fov = 15.5
		await _frame("dealer_expression")
	cam.position = Vector3(1.93,3.29,1.31)
	cam.look_at(Vector3(2.84,1.57,-1.09))
	cam.fov = 32.5
	await _frame("09_signet")
	if OS.get_environment("MISDEAL_DEALER_REEL") == "1":
		# Two in-engine inspection shots, driven at the same fixed tick
		# as the table. Do not start a choice or alter any RunState fields.
		var old_time: float = stage.clock
		var old_focus: int = stage.inspected
		# Replay the printed line in the inspection take without changing the
		# parent label or consuming memory. Check the long idle separately.
		var actor = stage.body_study
		actor.say("")
		actor.act(0.0,true,false)
		actor.act(5.78,false,false)
		actor.pose(old_time+5.78,-1,0.0)
		var tap: Quaternion = actor.rig.get_bone_pose_rotation(actor.digits[1])
		var bend: Quaternion = actor.rig.get_bone_pose_rotation(actor.hands.tips[1])
		actor.act(7.95,false,false)
		actor.pose(old_time+13.73,-1,0.0)
		var rest_turn: Quaternion = actor.rig.get_bone_pose_rotation(actor.digits[1])
		var rest_tip: Quaternion = actor.rig.get_bone_pose_rotation(actor.hands.tips[1])
		if actor.window_glance<0.85 or tap.angle_to(rest_turn)<0.1 or bend.angle_to(rest_tip)<0.055:
			_fail("missing long idle")
			return
		actor.act(4.35,false,false)
		if actor.scrutiny<0.95:
			_fail("missing appraisal during long pause")
			return
		actor.act(1.0,true,false)
		if actor.scrutiny>0.01 or absf(actor.fixation)>0.0001:
			_fail("idle appraisal held during input")
			return
		print("LIVE_APPRAISAL_PASS")
		actor.respond(1.0)
		actor.act(0.4,true,true)
		if actor.mood<=0.8 or actor.suspicion<=0.8:
			_fail("reaction envelope")
			return
		actor.respond(-1.0)
		actor.act(0.4,true,false)
		if actor.mood>=-0.8:
			_fail("victory response")
			return
		actor.respond(0.0)
		actor.act(0.5,true,false)
		actor.say(table.wizard_line.text)
		var articulation := 0.0
		stage.clock = 3.10
		for frame: int in range(96):
			stage.inspected = 0 if frame < 42 else (1 if frame < 74 else -1)
			stage._process(1.0/24.0)
			if frame < 32:
				var slide := smoothstep(0.0,39.0,float(frame)+4.0)
				cam.position = Vector3(1.58+0.93*slide,3.32-0.20*slide,1.35)
				cam.look_at(Vector3(2.84,1.55,-1.09))
				cam.fov = 33.5
			else:
				var arc := smoothstep(-8.0,71.0,float(frame-32))
				var angle := lerpf(-0.27,0.22,arc)
				var distance := lerpf(5.41,4.59,arc)
				cam.position = Vector3(sin(angle)*distance,3.63-0.26*arc,cos(angle)*distance-2.19)
				cam.look_at(Vector3(0,3.43+0.10*arc,-2.19))
				cam.fov = 33.0
			articulation = maxf(articulation,actor.voice.x)
			await _frame("study_%03d" % frame)
		if articulation<0.39:
			_fail("missing speech")
			return
		print("LIVE_ACTING_PASS voice=",articulation)
		actor.say("")
		actor.act(0.5,true,false)
		# Drive only the display rig. Both 1.24 s discards are sampled
		# at a fixed angle so lip and beard motion can be compared.
		var dealer = stage.body_study
		var bundles := dealer.rig.get_node_or_null("ChinBundles") as MeshInstance3D
		var chin_end := 144*20
		var whisker_end := chin_end+192*30
		var tip_count := 20*7
		var vertex_count := whisker_end+369*18+tip_count*12*2
		var triangle_count := 13872+tip_count*11*2
		if bundles == null or bundles.mesh.surface_get_array_len(0)!=vertex_count or bundles.mesh.surface_get_array_index_len(0)!=triangle_count*3:
			_fail("chin geometry")
			return
		var groom := bundles.mesh.surface_get_arrays(0)
		for vertex: int in range(chin_end,vertex_count):
			var joint: int = dealer.head if vertex<whisker_end else dealer.beard
			if groom[Mesh.ARRAY_BONES][vertex*4]!=joint or groom[Mesh.ARRAY_WEIGHTS][vertex*4]<0.999:
				_fail("side lock binding")
				return
		cam.position = Vector3(-0.23,3.57,2.70)
		cam.look_at(Vector3(0.0,3.54,-2.19))
		cam.fov = 18.0
		for pick: int in range(2):
			for sample: int in range(31):
				var progress := sample/30.0
				var intensity := sin(PI*progress)
				var turn := (0.12 if pick==1 else -0.12)*intensity
				dealer.aim(turn,0.034*intensity)
				dealer.pose(3.1+1.24*progress,pick,intensity,progress)
				var pull: Vector3 = dealer.mouth_pose
				if (sample==5 and pull.z<0.8) or (sample==15 and pull[pick]<=pull[1-pick]) or (sample==30 and pull.length()>0.001):
					_fail("lip timing")
					return
				# Keep the native texels around the mouth. The full head
				# is already available in dealer_expression and study_*.
				await RenderingServer.frame_post_draw
				var face := get_viewport().get_texture().get_image()
				var roi := Rect2i(392,326,496,272)
				if face==null or not Rect2i(Vector2i.ZERO,face.get_size()).encloses(roi):
					_fail("mouth framing")
					return
				var path := evidence.path_join("mouth_%02d.webp" % (pick*31+sample))
				if face.get_region(roi).save_webp(path,false)!=OK:
					_fail("mouth capture")
					return
				# Inspect the lid margins at rest, compression and peak turn.
				if sample in [0,5,15]:
					var eye_path := evidence.path_join("eyes_%02d.webp" % (pick*31+sample))
					if face.get_region(Rect2i(392,206,496,120)).save_webp(eye_path,false)!=OK:
						_fail("eye capture")
						return
				# Optional close-up study. Keep extra image encoding out of
				# the timed campaign smoke and sample the same rendered pose.
				if OS.get_environment("MISDEAL_CHEEK_REEL") == "1":
					var portrait_path := evidence.path_join("cheek_%02d.webp" % (pick*31+sample))
					if face.get_region(Rect2i(392,106,496,220)).save_webp(portrait_path,true,0.83)!=OK:
						_fail("cheek capture")
						return
		print("LIVE_MOUTH_PASS 62 samples, 144 chin, 192 whiskers, 369 beard roots, paired press and release")
		stage.inspected = old_focus
		stage.clock = old_time
		stage._process(0.0)
		print("LIVE_DEALER_STUDY_PASS 96")

func _click(window: Button) -> void:
	var pt := window.get_global_rect().get_center()
	for down: bool in [true,false]:
		var click := InputEventMouseButton.new()
		click.button_index = MOUSE_BUTTON_LEFT
		click.position = pt
		click.global_position = pt
		click.pressed = down
		get_viewport().push_input(click,true)

# The smaller automated run records the actual focus change from the
# seated camera. Keep the additional viewport out of manual sessions.
func _binding_reel() -> bool:
	var stage := table.get_node("DealerHall") as STAGE
	var cam: Camera3D = stage.camera
	var detail := SubViewport.new()
	detail.size = Vector2i(504,840)
	detail.world_3d = cam.get_world_3d()
	detail.msaa_3d = Viewport.MSAA_2X
	detail.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(detail)
	var lens := Camera3D.new()
	detail.add_child(lens)
	lens.current = true
	var pixel := 2.0*cam.near*tan(deg_to_rad(cam.fov*0.5))/720.0
	lens.set_frustum(240.0*pixel,Vector2(-542,142)*pixel,cam.near,cam.far)
	var memory := table.get_node("MemoryTable/MemoryWindow") as Button
	var initial := [table.squad_button.get_rect(),table.archive_button.get_rect()]
	var ok := true
	for k: int in range(54):
		if k==5:
			table.squad_button.grab_focus()
		elif k==21:
			table.archive_button.grab_focus()
		elif k==39:
			memory.grab_focus()
		lens.global_transform = cam.global_transform
		await RenderingServer.frame_post_draw
		var state := stage.memory_glass.emphasis
		if (k==17 and (state.x<0.99 or state.y>0.01)) or (k==35 and (state.x>0.01 or state.y<0.99)) or (k==52 and (state.x>0.01 or state.y>0.01)):
			ok = false
			break
		if table.squad_button.get_rect()!=initial[0] or table.archive_button.get_rect()!=initial[1]:
			ok = false
			break
		var shot := detail.get_texture().get_image()
		# Keep all 54 native frames lossless without pushing the campaign
		# evidence ZIP over the download budget.
		if shot==null or shot.save_webp(evidence.path_join("binding_%02d.webp"%k),false)!=OK:
			ok = false
			break
	detail.queue_free()
	if ok:
		print("LIVE_BINDINGS_PASS 54 focus frames, fixed targets and return")
	return ok

func _check_books() -> bool:
	var before := RunState.current_offer_ids.duplicate()
	if DisplayServer.get_name()!="headless" and OS.get_environment("MISDEAL_DEALER_REEL")=="0":
		if not await _binding_reel():
			return false
	if table.squad_button.get_rect().intersects(table.archive_button.get_rect()):
		return false
	for i: int in range(2):
		var item: Button = table.squad_button if i==0 else table.archive_button
		item.grab_focus()
		await get_tree().create_timer(0.38).timeout
		var caption := item.get_node("Caption") as Label
		if not caption.is_visible_in_tree() or not caption.is_in_group("achievement_notice_blocker"):
			return false
		var other: Button = table.archive_button if i==0 else table.squad_button
		if caption.get_global_rect().intersects(other.get_global_rect()):
			return false
		var bounds := caption.get_global_rect()
		if not Rect2(0,0,1280,720).encloses(bounds):
			return false
		if i==0 and bounds.end.y+5.0>item.get_global_rect().position.y:
			return false
		if i==1 and bounds.position.y<item.get_global_rect().end.y+5.0:
			return false
		await _frame("shelf_"+str(i))
		_click(item)
		await get_tree().process_frame
		if not table.has_table_modal() or not table.close_table_modal():
			return false
		for j: int in range(20):
			await get_tree().process_frame
			if table.can_open_table_modal() and item.has_focus():
				break
		if not table.can_open_table_modal() or not item.has_focus():
			return false
	return before==RunState.current_offer_ids

# Exercise the real navigation controller on the restored QA deal.
func _tap(code: Key) -> void:
	for down: bool in [true,false]:
		var key := InputEventKey.new()
		key.keycode = code
		key.pressed = down
		get_viewport().push_input(key,true)

func _check_memory() -> bool:
	var memory := table.get_node("MemoryTable")
	var window := memory.get_node("MemoryWindow") as Button
	var label := window.get_node("Caption") as Label
	if not table.has_node("DealerHall/MemoryReliquary") or label.text != window.accessibility_name:
		return false
	var before := label.text
	var ids := RunState.current_offer_ids.duplicate()
	window.grab_focus()
	await get_tree().create_timer(0.22).timeout
	await _frame("10_memory_focus")
	_tap(KEY_M)
	await get_tree().process_frame
	if not table.has_table_modal() or not is_instance_valid(memory.viewer):
		return false
	# The viewer fades in over 180 ms. Capture a fully readable page.
	await get_tree().create_timer(0.25).timeout
	if not is_instance_valid(memory.viewer) or memory.viewer.modulate.a < 0.99:
		return false
	await _frame("11_memory_open")
	_tap(KEY_ESCAPE)
	for i: int in range(3):
		await get_tree().process_frame
	if not table.can_open_table_modal() or not window.has_focus():
		return false
	_click(window)
	if not table.has_table_modal() or not is_instance_valid(memory.viewer):
		return false
	_tap(KEY_ESCAPE)
	for i: int in range(3):
		await get_tree().process_frame
	return table.can_open_table_modal() and window.has_focus() and label.text == before and ids == RunState.current_offer_ids

# Compare the rendered paper and cover height to the live labels without
# touching either the offer or the RNG. Repeat after a real rejection and restore.
func _check_trays(rejected: int) -> bool:
	var hall := table.get_node("DealerHall") as STAGE
	var counts := Vector2i(table.deck_count_label.text.to_int(),table.discard_count_label.text.to_int())
	if hall._hide_material==null:
		return false
	var heights: Vector2 = hall._hide_material.get_shader_parameter("pile_height")
	if hall.fittings_3d.shown != counts or counts.y != rejected:
		return false
	for i: int in range(2):
		var leaves := hall.get_node("DrawPile/Leaves" if i==0 else "DiscardPile/Leaves") as MeshInstance3D
		var cover := leaves.get_node("UpperCard") as Node3D
		if counts[i]==0:
			if leaves.mesh!=null or cover.is_visible_in_tree():
				return false
		elif not cover.is_visible_in_tree() or leaves.mesh==null or absf(leaves.get_aabb().end.y-cover.position.y)>0.003:
			return false
		var local_top := STAGE.Joinery.LINING if counts[i]==0 else leaves.get_aabb().end.y
		if not is_equal_approx(heights[i],local_top*STAGE.Joinery.TRAY_SCALE):
			return false
	print("LIVE_TRAY_SHADOW_PASS ",heights)
	print("LIVE_TRAYS_PASS ",counts)
	return true

func _check() -> void:
	if not await _wait_scene(TABLE) or not enabled:
		_fail("initial deal")
		return
	if not table.has_node("DealerHall") or not table.get_node("DealerHall")._check_book_contact():
		_fail("hand clearance or contact")
		return
	await _frame("01_offer")
	if not _check_trays(0):
		_fail("pile geometry at 01_offer")
		return
	var suite := OS.get_environment("MISDEAL_TABLE_SUITE")
	if suite=="wizard4":
		await _performance_reel(table.get_node("DealerHall"))
		return
	if suite=="wizard3":
		await _costume_reel(table.get_node("DealerHall"))
		return
	if suite=="wizard2":
		await _wizard_reel(table.get_node("DealerHall"))
		return
	var preview := suite in ["hall","dealer","watch"]
	if preview and DisplayServer.get_name()=="headless":
		_fail("native preview required")
		return
	if not preview and suite not in ["", "campaign", "capture"]:
		_fail("invalid QA suite")
		return
	if not preview and suite != "campaign" and OS.get_environment("MISDEAL_DEALER_REEL") == "1":
		# --fixed-fps 24 in CI only. Capture every rendered frame, no interpolation.
		for frame: int in range(120):
			if frame == 12:
				table.offer_buttons[0].grab_focus()
			if frame == 55:
				table.offer_buttons[1].grab_focus()
			if frame == 96:
				table.offer_buttons[1].release_focus()
			await _frame("reel_%03d" % frame)
	var stage := table.get_node("DealerHall")
	for i: int in [0,1]:
		var offer := table.offer_buttons[i] as Button
		offer.focus_entered.emit()
		await get_tree().create_timer(0.85).timeout
		if stage.inspected != i or absf(stage.lean) < 0.5:
			_fail("dealer focus")
			return
		await _frame("07_focus_"+str(i))
		offer.focus_exited.emit()
	await get_tree().create_timer(0.65).timeout
	var old_scale: float = stage.previous_scale
	if suite != "campaign":
		var original_deal := RunState.current_offer_ids.duplicate()
		await _details(stage,suite if preview else "capture")
		if suite == "capture" or preview:
			if RunState.current_offer_ids != original_deal or not stage.is_processing():
				_fail("inspection changed the deal or left the stage paused")
				return
			if preview:
				print("LIVE_PREVIEW_PASS ",suite)
			else:
				await _measure_table()
				print("LIVE_CAPTURE_PASS")
			get_tree().current_scene.queue_free()
			_bindings.clear()
			await get_tree().process_frame
			get_tree().quit()
			return
	var ids := RunState.current_offer_ids.duplicate()
	var toggle := InputEventKey.new()
	toggle.keycode = KEY_F4
	toggle.pressed = true
	_input(toggle)
	await get_tree().process_frame
	if not is_equal_approx(get_viewport().scaling_3d_scale,old_scale):
		_fail("render scale leaked to 2D")
		return
	if enabled or not table.get_node("WizardBackdrop").visible:
		_fail("fallback")
		return
	var window := table.get_node("MemoryTable/MemoryWindow") as Button
	if window.get_rect() != Rect2(1006,0,253,192) or window.get_child(0).self_modulate.a != 1.0:
		_fail("memory fallback")
		return
	if table.squad_button.get_rect()!=Rect2(66,235,216,132) or table.archive_button.get_rect()!=Rect2(986,234,257,133):
		_fail("shelf fallback")
		return
	for control: Button in [table.squad_button,table.archive_button,window]:
		if control.get_node("Caption").is_in_group("achievement_notice_blocker"):
			_fail("3D caption blocks notices in 2D")
			return
	await _frame("02_fallback")
	_input(toggle)
	if not enabled or RunState.current_offer_ids != ids:
		_fail("switch changed offer")
		return
	var save := SAVE.instance()
	var button := table.get_node("Cards/BonePatrolCard") as Button
	button.pressed.emit()
	if RunState.active_card_id != "lost_purse" or not await _wait_scene("res://scenes/event/act_choice.tscn"):
		_fail("event entry")
		return
	var before: Dictionary = save.read_slot(RunState)
	if before.is_empty() or before.state.current_offer_ids != ids:
		_fail("pre-choice checkpoint")
		return
	var event := get_tree().current_scene
	await _frame("03_event")
	var gold_before := RunState.gold
	event.choice_a.pressed.emit()
	if RunState.gold <= gold_before or RunState.cards_resolved != 1:
		_fail("event resolution")
		return
	var after: Dictionary = save.read_slot(RunState)
	if after.is_empty() or after.state.gold != RunState.gold or after.state.cards_resolved != 1:
		_fail("post-event checkpoint")
		return
	event.continue_button.pressed.emit()
	if not await _wait_scene(TABLE) or not table.has_node("DealerHall"):
		_fail("return")
		return
	await _frame("04_return")
	if not _check_trays(1):
		_fail("pile geometry at 04_return")
		return
	print("LIVE_EVENT_PASS gold=",RunState.gold," resolved=",RunState.cards_resolved," offers=",RunState.current_offer_ids)
	if not save.apply_slot(RunState, before) or RunState.current_offer_ids != ids or RunState.gold != gold_before:
		_fail("restore")
		return
	if get_tree().change_scene_to_file(TABLE) != OK or not await _wait_scene(TABLE):
		_fail("restored table")
		return
	await _frame("05_restored")
	if not _check_trays(0):
		_fail("pile geometry at 05_restored")
		return
	if not await _check_memory():
		_fail("memory keys, pointer or focus return")
		return
	print("LIVE_MEMORY_PASS M, Escape, pointer, focus, F4")
	if not await _check_books():
		_fail("book pointer or focus return")
		return
	print("LIVE_SHELF_PASS squad and archive clicks")
	table.get_node("Cards/GraveyardCard").pressed.emit()
	if RunState.active_card_id != "bone_patrol" or not await _wait_scene("res://scenes/battle/battle.tscn"):
		_fail("battle route")
		return
	await get_tree().create_timer(0.6).timeout
	await _frame("06_battle")
	print("LIVE_TABLE_PASS restore and battle ",RunState.active_card_id)
	get_tree().current_scene.queue_free()
	_bindings.clear()
	# Let pending timers from the battle and table release their references.
	for i: int in range(48):
		await get_tree().process_frame
	get_tree().quit()

# Branch-only inspection. Real first deal, then controlled acting on its live rig.
func _wizard_reel(stage: Node) -> void:
	var actor = stage.body_study
	var cam: Camera3D = stage.camera
	var offer := RunState.current_offer_ids.duplicate()
	var log_file := FileAccess.open(evidence.path_join("performance.tsv"),FileAccess.WRITE)
	for tick in range(264):
		if tick==12:
			table.offer_buttons[0].grab_focus()
		if tick==54:
			table.offer_buttons[1].grab_focus()
		if tick==89:
			table.offer_buttons[1].release_focus()
		if tick==108:
			stage.set_process(false)
			for item in table.get_children():
				if item is CanvasItem:
					item.hide()
			actor.say("")
			actor.act(3.0,true,false)
			actor.say(table.wizard_line.text)
			actor.react_to("suspicion")
		if tick>=108:
			var t := tick-108
			if t==49:
				actor.react_to("smirk")
			if t==98:
				actor.say("")
				actor.react_to("fury")
			if t==132:
				actor.react_to("contempt")
			var u := smoothstep(0.0,154.0,float(t))
			var yaw := -0.126*sin(TAU*float(t)/149.0)
			actor.act(1.0/24.0,true,false)
			actor.aim(yaw,-0.018+0.038*sin(float(t)/13.0))
			actor.pose(3.10+float(t)/24.0,-1,0.0)
			cam.position = Vector3(lerpf(-0.84,0.72,u),3.60,2.70)
			cam.look_at(Vector3(0,3.56+0.034*u,-2.19))
			cam.fov = 25.0-4.5*u
		await RenderingServer.frame_post_draw
		var frame := get_viewport().get_texture().get_image()
		var file := "take_%03d.webp" % tick
		if frame.save_webp(evidence.path_join(file),false,0.97)!=OK:
			_fail(file)
			return
		if tick in [0,31,88,108,123,147,173,186,217,258]:
			frame.save_png(evidence.path_join("still_%03d.png" % tick))
		log_file.store_line(str(tick,"\t",cam.global_transform,"\t",cam.fov,"\t",actor.rig.get_bone_global_pose(actor.head),"\t",actor.rig.get_bone_global_pose(actor.wrists[0]),"\t",actor.rig.get_bone_global_pose(actor.wrists[1])))
		if tick%24==0:
			print("WIZARD2_FRAME ",tick)
	log_file.close()
	await _acting_sheet(stage,cam)
	if RunState.current_offer_ids!=offer:
		_fail("dealer changed offer")
		return
	print("WIZARD2_PASS ",offer)
	get_tree().current_scene.queue_free()
	_bindings.clear()
	await get_tree().process_frame
	get_tree().quit()

# Branch-only study. Same physical turn and discard for both revisions.
# Keep the first shot on the play camera. All cuts after that affect QA only.
func _costume_reel(stage: Node) -> void:
	var actor = stage.body_study
	var cam: Camera3D = stage.camera
	var offer := RunState.current_offer_ids.duplicate()
	var log_file := FileAccess.open(evidence.path_join("performance.tsv"),FileAccess.WRITE)
	var cloth := FileAccess.open(evidence.path_join("cloth.tsv"),FileAccess.WRITE)
	for tick in range(336):
		if tick==12:
			table.offer_buttons[0].grab_focus()
		if tick==54:
			table.offer_buttons[1].grab_focus()
		if tick==89:
			table.offer_buttons[1].release_focus()
		if tick==96:
			stage.set_process(false)
			for item in table.get_children():
				if item is CanvasItem:
					item.hide()
			actor.say("")
			actor.act(3.0,true,false)
			actor.react_to("suspicion")
		if tick>=96:
			var t := tick-96
			var pick := 1 if t<48 else 0
			var start := 8 if t<48 else (55 if t<96 else (110 if t<168 else 182))
			var p := clampf(float(t-start)/30.0,0.0,1.0)
			var beat := maxf(0.0,sin(PI*p))
			var yaw := 0.153*(smoothstep(1.0,17.0,t)-2.0*smoothstep(39.0,63.0,t)+smoothstep(77.0,96.0,t))
			if tick>=192:
				var k := float((tick-192)%72)
				yaw = 0.15*(smoothstep(0.0,14.0,k)-2.0*smoothstep(19.0,37.0,k)+smoothstep(49.0,71.0,k))
			actor.act(1.0/24.0,true,false)
			actor.aim(yaw,0.064*beat-0.014)
			actor.pose(5.1+t/24.0,pick,beat,p)
			stage._update_contact()
			if tick<192:
				cam.position = Vector3(0,3.43,2.75)
				cam.look_at(Vector3(0,3.16,-2.19))
				cam.fov = 37.0
			elif tick<264:
				cam.position = Vector3(-1.55,4.23,2.39)
				cam.look_at(Vector3(-0.18,3.94,-2.19))
				cam.fov = 23.5
			else:
				cam.position = Vector3(2.15,3.53,1.95)
				cam.look_at(Vector3(1.15,2.70,-2.17))
				cam.fov = 24.5
		await RenderingServer.frame_post_draw
		var image := get_viewport().get_texture().get_image()
		var file := "take_%03d.webp" % tick
		if image==null or image.save_webp(evidence.path_join(file),true,0.975)!=OK:
			_fail(file)
			return
		if tick in [0,31,88,96,119,166,192,220,248,264,293,319,335]:
			image.save_png(evidence.path_join("still_%03d.png" % tick))
		var skeleton: Skeleton3D = actor.rig
		log_file.store_line(str(tick,"\t",cam.global_transform,"\t",cam.fov,"\t",skeleton.get_bone_global_pose(actor.head),"\t",skeleton.get_bone_global_pose(actor.wrists[0]),"\t",skeleton.get_bone_global_pose(actor.wrists[1])))
		cloth.store_line(str(tick,"\t",actor.hood_angles,"\t",actor.compression,"\t",actor.drape.delta_bind[11],"\t",actor.drape.delta_bind[26],"\t",actor.contact_residual))
		if tick%24==0:
			print("COSTUME_FRAME ",tick)
	log_file.close()
	cloth.close()
	if RunState.current_offer_ids!=offer:
		_fail("costume changed offer")
		return
	print("COSTUME_PASS frames=336 ",offer)
	get_tree().current_scene.queue_free()
	_bindings.clear()
	await get_tree().process_frame
	get_tree().quit()

# Paired stage IV capture. No changes to the offer, profile or player camera.
# A normal focus pass precedes isolated responses on the same live rig.
func _performance_reel(stage: Node) -> void:
	var actor = stage.body_study
	var cam: Camera3D = stage.camera
	var rig: Skeleton3D = actor.rig
	var offer := RunState.current_offer_ids.duplicate()
	var record := FileAccess.open(evidence.path_join("inputs.tsv"),FileAccess.WRITE)
	var motion := FileAccess.open(evidence.path_join("motion.tsv"),FileAccess.WRITE)
	const DT := 1.0/24.0
	var cue := "offer"
	for tick in range(492):
		if tick==12:
			table.offer_buttons[0].grab_focus()
		if tick==56:
			table.offer_buttons[1].grab_focus()
		if tick==108:
			table.offer_buttons[1].release_focus()
		if tick==144:
			stage.set_process(false)
			for item in table.get_children():
				if item is CanvasItem:
					item.hide()
			actor.say("")
			actor.respond(0.0)
			actor.act(4.0,true,false)
			stage.clock = 8.32
			stage.inspected = 1
			cue = "combat"
			cam.position = Vector3(0.0,3.43,2.75)
			cam.look_at(Vector3(0.0,3.21,-2.19))
			cam.fov = 38.5
		if tick==180:
			stage.inspected = -1
		if tick==216:
			cue = "smirk"
			actor.react_to(cue)
			cam.position = Vector3(-0.23,3.60,2.70)
			cam.look_at(Vector3(0.0,3.54,-2.19))
			cam.fov = 26.5
		if tick==276:
			cue = "victory"
			actor.respond(-1.0)
		if tick==348 or tick==420:
			cue = "contempt"
			actor.respond(1.0)
			if tick==348:
				cam.position = Vector3(1.87,3.19,1.35)
				cam.look_at(Vector3(2.84,1.55,-1.09))
				cam.fov = 36.0
			else:
				cam.position = Vector3(0.0,3.53,3.98)
				cam.look_at(Vector3(0.0,2.79,-2.19))
				cam.fov = 42.0
		if tick>=144:
			stage.clock += DT
			actor.act(DT,stage.inspected>=0,stage.inspected==1)
			stage._animate_dealer(DT)
		await RenderingServer.frame_post_draw
		var shot := get_viewport().get_texture().get_image()
		var file := "take_%03d.webp" % tick
		if shot==null or shot.save_webp(evidence.path_join(file),true,0.975)!=OK:
			_fail(file)
			return
		if tick in [0,24,71,126,162,198,231,249,289,321,368,392,445,491]:
			shot.save_png(evidence.path_join("still_%03d.png" % tick))
		record.store_line(str(tick,"\t",cam.global_transform,"\t",cam.fov,"\t",cue,"\t",stage.inspected,"\t",stage.clock,"\t",stage.gaze_yaw,"\t",stage.eye_yaw))
		motion.store_line(str(tick,"\t",rig.get_bone_global_pose(actor.head),"\t",rig.get_bone_global_pose(actor.wrists[0]),"\t",rig.get_bone_global_pose(actor.wrists[1]),"\t",actor.expression,"\t",actor.mouth_pose,"\t",actor.contact_residual))
		if tick%48==0:
			print("ACTING_FRAME ",tick)
	record.close()
	motion.close()
	if RunState.current_offer_ids!=offer or stage.selected!=-1:
		_fail("animation consumed the offer")
		return
	print("ACTING_PASS frames=492 ",offer)
	get_tree().current_scene.queue_free()
	_bindings.clear()
	await get_tree().process_frame
	get_tree().quit()
