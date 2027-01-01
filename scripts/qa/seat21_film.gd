extends "res://scripts/qa/act_one_film.gd"
## Study only. Render a second viewpoint of the same world on the same tick.
## The production camera, keyboard input, receipts and Travel remain live.

func _frame() -> void:
	if OS.get_environment("CHECK_ONLY")=="1":
		await tree.process_frame
	else:
		await RenderingServer.frame_post_draw


func start() -> void:
	await tree.process_frame
	var id := OS.get_environment("STORY")
	var live := id in LIVE.EVENTS
	if not live or LIVE.EVENTS.size()!=24: return fail("incomplete Act I inventory")
	var slot := int({"whispering_well":1,"lost_purse":1,"blood_ledger":0,
		"banner_seamstress":0,"broken_crown":1,"echo_crypt":1,"last_signal":1}.get(id,0))
	var lifting := OS.get_environment("CARRY_STUDY")=="true" and id in ["black_altar","whispering_well"]
	if OS.has_environment("CARRY_SLOT"):
		if not lifting: return fail("wrong carry fixture")
		slot = int(OS.get_environment("CARRY_SLOT"))
		if slot<0 or slot>(3 if id=="black_altar" else 2): return fail("invalid carry slot")
	if OS.has_environment("GRIP_SLOT"):
		if id not in ["borrowed_boots","candle_seller","curse_forge"]: return fail("wrong grip fixture")
		slot = int(OS.get_environment("GRIP_SLOT"))
		if slot<1 or slot>(2 if id=="borrowed_boots" else 3): return fail("invalid grip slot")
		print("GRIP_SLOT ",id," ",slot)
	if id=="unsent_letters" and OS.has_environment("LETTER_CHOICE"):
		slot = int(OS.get_environment("LETTER_CHOICE"))
		if slot<0 or slot>2: return fail("invalid letter slot")
	# Slots 1..3 use the other cards. Case 4 replays the same wager
	# with a winning RNG seed through the ordinary keyboard path.
	var dice_case := int(OS.get_environment("DICE_CASE")) if id=="debtor_bones" else 0
	if dice_case<0 or dice_case>4: return fail("invalid dice fixture")
	if dice_case>0: slot = dice_case%4
	print("STORY ",id," live=",live)
	RunState.reset_run()
	seed(781)
	RunState.choose_protagonist("ranger" if id=="jack" else "knight")
	RunState.gold = 100
	if id in ["gravedigger_shop","candle_seller","curse_forge"]:
		RunState.recruit_companion("ranger","Study")
		RunState.recruit_companion("mage","Study")
	if lifting and id=="black_altar" and slot==3:
		RunState.recruit_companion("mage","Study")
	if id=="last_signal": RunState.activate_wizard_debt()
	if id=="bone_tax": RunState.record_castle_fact(RunState.CASTLE_FACT_RATIONS,"false_weights")
	if id=="wizard_tithe": RunState.set_event_outcome("debtor_bones","safe")
	RunState.current_offer_ids.assign([id,"moon_seal" if id=="ash_rest" else "ash_rest"])
	tree.change_scene_to_file("res://scenes/table/table.tscn")
	await tree.scene_changed
	var table := tree.current_scene
	get_viewport().warp_mouse(Vector2(24,407))
	for i in 50:
		await tree.process_frame
		if i>15 and table.can_open_table_modal(): break
	if not table.can_open_table_modal(): return fail("table locked")
	var stage := table.get_node_or_null("DealerHall")
	if stage==null: return fail("3D table requires a display")
	var camera: Camera3D = stage.camera
	var pose := camera.global_transform
	var lens := camera.fov
	var button: Button = table.offer_buttons[0]
	if button.get_meta("card_id","") != id: return fail("missing offer")
	button.pressed.emit()
	var event: Node
	for i in 100:
		await _frame()
		event = table.get_node_or_null("TableEncounter")
		if event!=null: break
	if event==null: return fail("no event "+id)
	var notice := tree.root.get_node_or_null("AchievementNotice")
	var cards: Array = event.choice_view._cards
	var warnings := 0
	if cards.size() not in [3,4]: return fail("unexpected choice count")
	print("TITLE ",event.get_node("Title").text if id=="whispering_well" else event.title_label.text)
	for b: Button in cards:
		print("OPTION ",b.disabled," ",b.accessibility_description.replace("\n"," / "))
	if slot>=cards.size() or cards[slot].disabled: return fail("disabled fixture")
	var close := SubViewport.new()
	close.size = Vector2i(1440,810)
	close.world_3d = camera.get_world_3d()
	close.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(close)
	var macro := Camera3D.new()
	macro.cull_mask = camera.cull_mask
	macro.environment = camera.environment
	close.add_child(macro)
	# Same world and clock, framed from the crown through both wrists.
	macro.position = Vector3(0,3.40,4.85)
	macro.look_at(Vector3(0,2.61,-1.5))
	macro.fov = 37.8
	macro.current = true
	var chair := stage.get_node("DealersStall") as MeshInstance3D
	if chair.mesh.get_surface_count()!=1: return fail("seat material count")
	var tri := chair.mesh.get_faces().size()/3
	if tri>7400 or chair.mesh.get_aabb().end.y>4.60: return fail("chair envelope")
	print("THRONE_TRI ",tri," ",chair.mesh.get_aabb())
	var studies: Array[SubViewport] = []
	var current := OS.get_environment("TAKE")=="after"
	var strain := FileAccess.open(out.path_join("seat.tsv"),FileAccess.WRITE)
	if not OS.get_environment("TAKE").is_empty():
		var sounds = load("res://scripts/qa/keeper_creak.gd")
		for road in [false,true]:
			var wood: AudioStreamWAV = sounds._render(road)
			if wood.save_to_wav(out.path_join("road.wav" if road else "castle.wav"))!=OK: return fail("audio")
	if not OS.get_environment("TAKE").is_empty():
		for road in [false,true]:
			var sample := inspect_seat(stage,road)
			var seat := sample.get_child(0) as MeshInstance3D
			var box := seat.mesh.get_aabb()
			print("SEAT_FIT ",seat.name," ",box," triangles=",seat.mesh.get_faces().size()/3)
			if not chair.mesh.get_aabb().is_equal_approx(box): return fail("seat dimensions")
			if seat.mesh.get_surface_count()!=1: return fail("chair material count")
			var inserts := 0
			for code: Vector2 in seat.mesh.surface_get_arrays(0)[Mesh.ARRAY_TEX_UV2]:
				if is_equal_approx(code.x,4.0): inserts+=1
			print("STONE_VERTICES ",seat.name," ",inserts)
			if current != (inserts==0): return fail("stone material")
			if seat.mesh.get_faces().size()>7400*3: return fail("geometry budget")
			studies.append(sample)
	var begin := 0
	var props := stage.get_node("RitualProps")
	if OS.get_environment("WIZARD_PAIR")!="a":
		if props.grip.TASKS.size()!=LIVE.EVENTS.size(): return fail("unexpected grip inventory")
		for story_id in LIVE.EVENTS:
			if not props.grip.TASKS.has(story_id) or props.grip.TASKS[story_id].size()!=2: return fail("missing hand pair")
	var actor = stage.body_study
	if not actor.event_arms.WEIGHT.has(id): return fail("missing weight transfer")
	var path := FileAccess.open(out.path_join("motion.tsv"),FileAccess.WRITE)
	var balance := FileAccess.open(out.path_join("balance.tsv"),FileAccess.WRITE)
	# Measure the rendered clothing via bind weights, not a nearby pivot.
	var samples: Array = []
	for spec in [["Mantlet",Vector3(-.79,1.71,.44)],["Mantlet",Vector3(.79,1.71,.44)],
			["Cowl",Vector3(-.43,1.95,.67)],["Cowl",Vector3(.43,1.95,.67)],
			["Cowl",Vector3(.10,2.60,.60)],["Mantlet",Vector3(.683,1.274,.99)]]:
		var part: MeshInstance3D = actor.rig.get_node(spec[0])
		var links := nearest(part,actor.rig,spec[1])
		if links.is_empty(): return fail("no skin weights")
		samples.append(links)
	var outline := FileAccess.open(out.path_join("silhouette.tsv"),FileAccess.WRITE)
	var board := get_viewport()
	var capture := OS.get_environment("CHECK_ONLY")!="1"
	var last := 159
	var lifting_samples := 0
	var grip_gap := 0.0
	var folds := FileAccess.open(out.path_join("folds.tsv"),FileAccess.WRITE)
	var sleeves := FileAccess.open(out.path_join("sleeves.tsv"),FileAccess.WRITE)
	var peaks := Vector2.ZERO
	var travel := Vector2.ZERO
	if actor.sleeves.size()!=2: return fail("missing velvet")
	print("FRAMES ",begin," ",last)
	for i in range(last+1):
		var film := capture and i>=begin
		if film: close.render_target_update_mode = SubViewport.UPDATE_ONCE
		if film and i<120:
			var study := studies[0 if i<60 else 1]
			var detail := study.get_child(1) as Camera3D
			var u := smoothstep(0.0,1.0,float(i%60)/59.0)
			detail.position=Vector3(lerpf(-1.97,-0.49,u),3.51,-1.31)
			detail.look_at(Vector3(-1.03,3.045,-3.72))
			detail.fov=27.2
			study.render_target_update_mode=SubViewport.UPDATE_ONCE
		if i==130:
			for shot in studies:
				var cam := shot.get_child(1) as Camera3D
				cam.position=Vector3(0,3.26,1.30)
				cam.look_at(Vector3(0,2.652,-3.76))
				cam.fov=21.2
				shot.render_target_update_mode=SubViewport.UPDATE_ONCE
		await _frame()
		if film:
			var creak = stage.get("_seat_creak")
			if creak.clip!=null and not FileAccess.file_exists(out.path_join("wood.wav")):
				print("WOOD_START ",i," ",creak.gain_db)
				creak.clip.save_to_wav(out.path_join("wood.wav"))
			var point: Vector4 = stage._chair_finish.get_shader_parameter("back_load")
			strain.store_line("%d %.7f %.7f %.7f %.7f %.7f"%[i,chair.rotation.x,chair.rotation.z,point.x,point.y,point.z])
		if film and i<120:
			var snap := studies[0 if i<60 else 1]
			if snap.get_texture().get_image().save_jpg(out.path_join("detail%03d.jpg"%i),.97)!=OK: return fail("seat detail")
		if live and (not camera.global_transform.is_equal_approx(pose) or not is_equal_approx(camera.fov,lens)):
			return fail("camera drift")
		if film:
			if i==134:
				for sample in studies:
					var key := "%s.png" % sample.get_child(0).name
					if sample.get_texture().get_image().save_png(out.path_join(key))!=OK: return fail(key)
					sample.queue_free()
				if close.get_texture().get_image().save_png(out.path_join("close.png"))!=OK: return fail("portrait")
			if board.get_texture().get_image().save_jpg(out.path_join("play%03d.jpg"%(i-begin)),.97)!=OK: return fail("wide output")
			if close.get_texture().get_image().save_jpg(out.path_join("near%03d.jpg"%(i-begin)),.97)!=OK: return fail("close output")
		var rig: Skeleton3D = stage.body_study.rig
		# Measure the load sent to each velvet panel and the local hand
		# orientation. Neither the camera nor the game clock is touched.
		var cloth_row := PackedStringArray([str(i)])
		for h in 2:
			var panel: ShaderMaterial = actor.sleeves[h]
			var load_pair: Vector2 = panel.get_shader_parameter("sleeve_load")
			var motion: Vector3 = panel.get_shader_parameter("velvet_motion")
			if not motion.is_finite(): return fail("invalid inertia")
			travel[h] = maxf(travel[h],Vector2(motion.x,motion.y).length())
			var wrist_q := rig.get_bone_pose_rotation(actor.wrists[h])
			if not load_pair.is_finite() or not wrist_q.is_normalized(): return fail("invalid wrist pose")
			if load_pair.x<0. or load_pair.x>1.001 or absf(load_pair.y)>.631: return fail("sleeve bounds")
			if not load_pair.is_equal_approx(actor.event_arms.sleeve_load[h]): return fail("stale sleeve")
			peaks = peaks.max(load_pair.abs())
			cloth_row.append("%.6f %.6f %.6f %.6f %.6f %.6f"%[load_pair.x,load_pair.y,wrist_q.x,wrist_q.y,wrist_q.z,wrist_q.w])
		sleeves.store_line(" ".join(cloth_row))
		var fabric := PackedStringArray([str(i)])
		for v: Vector3 in [actor.drape.sling,actor.drape.delta_bind[8],actor.drape.delta_bind[23],
				actor.drape.delta_bind[11],actor.drape.delta_bind[26],actor.drape.delta_bind[14],actor.drape.delta_bind[29]]:
			if not v.is_finite(): return fail("invalid fold")
			fabric.append("%.6f %.6f %.6f"%[v.x,v.y,v.z])
		folds.store_line(" ".join(fabric))
		var screen := PackedStringArray([str(i)])
		for wrist in actor.wrists:
			project(screen,rig,camera,rig.get_bone_global_pose(wrist).origin)
		for sample in samples:
			var vertex := Vector3.ZERO
			for data in sample:
				vertex += (rig.get_bone_global_pose(data[0])*data[1])*data[2]
			project(screen,rig,camera,vertex)
		outline.store_line(" ".join(screen))
		var row := PackedStringArray([str(i)])
		for h in 2:
			for joint: int in [stage.body_study.elbows[h],stage.body_study.wrists[h]]:
				var pos := rig.to_global(rig.get_bone_global_pose(joint).origin)
				if not pos.is_finite(): return fail("non-finite pose")
				row.append("%.5f %.5f %.5f"%[pos.x,pos.y,pos.z])
			for finger in 5:
				var pad: Vector3 = props.grip.pad(h,finger)
				if not pad.is_finite(): return fail("non-finite contact")
				row.append("%.5f %.5f %.5f"%[pad.x,pad.y,pad.z])
		for h in 2:
			var shoulder := rig.get_bone_parent(stage.body_study.elbows[h])
			var pivot := rig.to_global(rig.get_bone_global_pose(shoulder).origin)
			if not pivot.is_finite(): return fail("non-finite shoulder")
			row.append("%.6f %.6f %.6f"%[pivot.x,pivot.y,pivot.z])
		path.store_line(" ".join(row))
		if lifting and props.after>=2.45 and props.after<=(2.88 if id=="whispering_well" else 2.82):
			# Sample the final pose, after both Tarot and the elbow solve.
			var well := id=="whispering_well"
			if well or props.rescue:
				var model: Node3D = props.scenery if well else props.rite.altar
				for hand in 2:
					var side := hand*2.0-1.0
					var local := Vector3(side*1.64,.29,0.) if well else Vector3(side*1.762,.35,.12)
					var anchor := model.position+model.basis.orthonormalized()*local
					grip_gap = maxf(grip_gap,props.grip.pad(hand).distance_to(anchor))
					lifting_samples += 1
		var pose_row := PackedStringArray([str(i)])
		for bone: int in [actor.chest,actor.head,rig.get_bone_parent(actor.elbows[0]),rig.get_bone_parent(actor.elbows[1])]:
			var point := rig.get_bone_pose_position(bone)
			var orient := rig.get_bone_pose_rotation(bone)
			if not point.is_finite() or not orient.is_finite(): return fail("non-finite body")
			pose_row.append("%.6f %.6f %.6f %.6f %.6f %.6f %.6f"%[point.x,point.y,point.z,orient.x,orient.y,orient.z,orient.w])
		balance.store_line(" ".join(pose_row))
		if id=="borrowed_boots" and i>=112 and props.footwear.scene.visible:
			return fail("boots still in card lane")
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
		if i==76:
			if not cards[slot].has_focus(): return fail("focus")
			seed(718 if dice_case==4 else 715)
			var key := InputEventKey.new()
			key.keycode = KEY_ENTER
			key.pressed = true
			get_viewport().push_input(key,true)
			var up := key.duplicate() as InputEventKey
			up.pressed = false
			get_viewport().push_input(up,true)
	path.close()
	strain.close()
	balance.close()
	outline.close()
	sleeves.close()
	folds.close()
	print("SLEEVE_LOAD ",peaks)
	print("SLEEVE_MOTION ",travel)
	if travel.x<.01: return fail("left lining")
	if travel.y<.01: return fail("right lining")
	if peaks.x<.35 or peaks.y<.04: return fail("stationary sleeve")
	close.queue_free()
	if lifting:
		print("LIFT ",lifting_samples," ",grip_gap)
		if grip_gap>.001: return fail("lost handle")
		if id=="whispering_well" or props.rescue:
			if lifting_samples<18: return fail("missing lift")
		elif slot!=3: return fail("unexpected altar path")
	if live:
		var deal := stage.get_node("KeeperDeal")
		var full := (1<<cards.size())-1
		var rest := full^(1<<slot)
		print("CONTACT ",deal.rolled_out," ",deal.pressed_mask," ",deal.rolled_in," ",deal.contact_error," ",props.contact)
		if deal.rolled_out!=full or deal.rolled_in!=rest or deal.pressed_mask!=rest or deal.collected!=rest or deal.chosen!=slot or deal.contact_error>0.012 or deal.press_error>9.0: return fail("deal")
		if lifting and id=="black_altar" and slot==3:
			# Walking past the altar offers neither blood nor coins.
			if props.rescue or props.rite.branch!=3 or props.contact!=0.: return fail("unexpected offering")
		elif props.contact<=0.0:
			return fail("missing prop contact")
		if OS.get_environment("WIZARD_PAIR")!="a" and not check_contact(id,props): return fail("attachment "+id)
		for n in cards.size():
			if cards[n].get_node("TablePrint").visible!=(n==slot): return fail("kept wrong print")
	if RunState.has_active_card() or RunState.cards_resolved!=1 or not (event._resolved if id=="whispering_well" else event.resolved): return fail("resolve")
	if not event.continue_button.visible or event.continue_button.disabled: return fail("continue")
	if id=="debtor_bones":
		var action: String = props.cabinet.outcome
		print("DICE_ACTION ",action)
		if slot==0 and action!=("gamble_success" if dice_case==4 else "gamble_failure"):
			return fail("wrong roll")
	print("RESULT ",id," ",slot," ",RunState.gold," ",RunState.party_roles," ",RunState.get_event_outcome(id)," ",RunState.party_hp_bonus," ",RunState.party_damage_bonus," ",RunState.artifact_ids," ",RunState.has_jack_companion()," ",RunState.wizard_debt_active)
	print("RECEIPT ",event.result_label.text.replace("\n"," / "))
	print("TRAVEL ",not event.travel_context.is_empty())
	event.continue_button.pressed.emit()
	for i in 440:
		await _frame()
		# SceneTransition waits for real frame_post_draw notifications.
		# The verification pass has no movie, but must still present its fades.
		if not capture and i%8==0:
			RenderingServer.force_draw(true,1.0/24.0)
		if not is_instance_valid(event) and tree.current_scene!=null:
			if tree.current_scene.scene_file_path!="res://scenes/table/table.tscn": return fail("return route")
			print("RETURN ",tree.current_scene.scene_file_path)
			if warnings>0: return fail("overflow")
			print("STORY_PASS ",id)
			tree.quit()
			return
	fail("did not return")


# Keep the scene tolerances used by the dedicated playback tests.
func check_contact(id: String, props: Node) -> bool:
	var limit := .055
	var gap := 0.0
	match id:
		"whispering_well":
			print("WELL_SAMPLES ",props.carry_samples," ",props.crank_samples," ",props.carry_error," ",props.crank_error)
			gap = maxf(props.carry_error,props.crank_error)
			if props.carry_samples<12 or props.crank_samples<20: return false
		"lost_purse":
			gap = maxf(props.purse.error.x,props.purse.error.y)
			limit = .06
		"black_altar":
			gap = props.rite.hand_error
			limit = .065
		"chained_prisoner":
			gap = props.irons.grip_error
			limit = .085
			if props.irons.key_error>.042: return false
		"last_camp":
			gap = maxf(props.hearth.grip_error.x,props.hearth.grip_error.y)
			limit = .065
		_:
			var keys := ["lunar","crypt","faceless","ledger","crown","embers","bond","span","banner","footwear"]
			var index := LIVE.ACT_ONE.IDS.find(id)
			if index<0: return false
			var action: RefCounted = props.get(keys[index] if index<keys.size() else "cabinet")
			gap = maxf(action.grip_error[0],action.grip_error[1])
			print("CONTACT_SAMPLES ",action.samples)
			if mini(action.samples[0],action.samples[1])<=0: return false
			if id=="blood_ledger" and (action.trace_error>.003 or action.trace_samples<7): return false
	print("ANCHOR ",id," ",gap," limit=",limit)
	return is_finite(gap) and gap<=limit


func project(row: PackedStringArray, rig: Skeleton3D, view: Camera3D, point: Vector3) -> void:
	var pixel := view.unproject_position(rig.to_global(point))*Vector2(960,540)/view.get_viewport().get_visible_rect().size
	row.append("%.5f %.5f"%[pixel.x,pixel.y])


func nearest(part: MeshInstance3D, rig: Skeleton3D, p: Vector3) -> Array:
	var min_d := INF
	var links := []
	for surf in part.mesh.get_surface_count():
		var arr := part.mesh.surface_get_arrays(surf)
		var ps: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		for idx in ps.size():
			var v := ps[idx]
			var d := v.distance_to(p)
			if d>=min_d: continue
			min_d = d
			links.clear()
			for slot in range(4*idx,4*idx+4):
				var w: float = arr[Mesh.ARRAY_WEIGHTS][slot]
				if w<=0.: continue
				var k: int = arr[Mesh.ARRAY_BONES][slot]
				var b: int = part.skin.get_bind_bone(k)
				if part.skin.get_bind_name(k)!=&"": b=rig.find_bone(part.skin.get_bind_name(k))
				assert(b>=0)
				links.append([b,part.skin.get_bind_pose(k)*v,w])
	return links

# Off-screen inspection in a separate world. Share just the real geometry
# and its production material. Both seats use the very same camera.
func inspect_seat(stage: Node, road: bool) -> SubViewport:
	var view := SubViewport.new()
	view.size=Vector2i(1440,810)
	view.own_world_3d=true
	view.render_target_update_mode=SubViewport.UPDATE_DISABLED
	add_child(view)
	var seat := stage.call("_seat_mesh",road) as MeshInstance3D
	view.add_child(seat)
	var lens := Camera3D.new()
	var studio := Environment.new()
	studio.background_mode=Environment.BG_COLOR
	studio.background_color=Color("14131b")
	lens.environment=studio
	view.add_child(lens)
	lens.position=Vector3(0,3.26,1.30)
	lens.look_at(Vector3(0,2.652,-3.76))
	lens.fov=21.2
	lens.current=true
	view.render_target_update_mode=SubViewport.UPDATE_ONCE
	return view
