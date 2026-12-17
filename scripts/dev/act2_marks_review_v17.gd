extends "res://scripts/dev/act2_crossing_review_v16.gd"
## Compare identical archer resources by stable slot, not just by role.
const ROOMS := ["act2_pine_marks","act2_white_dust"]
const PILOT := "res://scripts/dev/act2_marks_v17.gd"
var slots := {}
var group_counts := {}
var clips := ""

func impact(attacker: BattleUnit,victim: BattleUnit,stage: Node2D) -> void:
	contacts.append([slots[attacker],slots[victim]])
	super.impact(attacker,victim,stage)

func snapshot(b: Control) -> PackedByteArray:
	for u in b.units:
		if is_instance_valid(u): contacts.append([slots[u],slots.get(u.target,-1)])
	return super.snapshot(b)

func measure(b: Control) -> Array:
	var units := []
	var stats := [0,0,0,0,0,0]
	var data := {}
	for unit in b.units:
		if not is_instance_valid(unit) or not unit.alive: continue
		data[unit] = pose(unit,b._ritual_stage)
		units.append(unit)
	for i in units.size():
		var a: BattleUnit = units[i]
		var x: Dictionary = data[a]
		for j in range(i+1,units.size()):
			var z: BattleUnit = units[j]
			if a.team!=z.team: continue
			var y: Dictionary = data[z]
			var hit := overlap(x,y.rect,y)
			if a.team==0:
				if hit: stats[5]+=1
				continue
			if a.visual_role!=z.visual_role:
				if hit: stats[4]+=1
				continue
			stats[0]+=1
			if hit: stats[1]+=1
			if overlap(x,y.bar) or overlap(y,x.bar): stats[2]+=1
			if overlap(x,y.tag) or overlap(y,x.tag): stats[3]+=1
	return stats

func still_ticks() -> Array:
	return [60,138,174,228,278]

func clip_ticks() -> int:
	return 300

func matches_plate(b: Control) -> bool:
	return b.battle_backdrop.texture is ImageTexture

func capture(b: Control, version: String, n: int, stream: FileAccess) -> void:
	var clock: float = b.combat_elapsed
	paused = true
	await process_frame
	await RenderingServer.frame_post_draw
	var frame := root.get_texture().get_image()
	assert(clock==b.combat_elapsed and frame.get_size()==size)
	frame.convert(Image.FORMAT_RGB8)
	if n==999 or n in still_ticks():
		var status := frame.save_png(args[0].path_join("%s_%03d.png" % [version,n]))
		assert(status==OK)
	if n!=999 and stream!=null:
		stream.store_buffer(frame.get_data())
	await process_frame
	paused = false

func configure_trial(b: Control, version: String) -> void:
	b.set_script(load(PILOT))
	b.candidate = version=="after"

func expects_stage(version: String) -> bool:
	return version=="after"

func compare(key: String, party: Array) -> void:
	var state := root.get_node("RunState")
	var catalog = load("res://scripts/core/act2_southern_road_run.gd")
	var reference := []
	for version in ["before","after"]:
		state.reset_run()
		seed(283)
		state.choose_protagonist(party[0])
		for i in range(1,party.size()): state.recruit_companion(party[i],"Scale QA")
		state.active_card_id = key
		state.select_encounter("")
		state.combat_formation_by_card[key] = 0
		var b := load("res://scenes/battle/battle.tscn").instantiate() as Control
		configure_trial(b,version)
		clips = key+"_"+version
		for row in catalog.CATALOG.data:
			if row.id==key: b.road_card = row
		b.road_facts = {}
		b.isolated_encounter_review = true
		root.add_child(b)
		for f in 12: await process_frame
		assert(b.encounter.encounter_id==key and matches_plate(b))
		assert(is_instance_valid(b._ritual_stage)==expects_stage(version))
		var stream: FileAccess
		if native:
			if size.x==1280:
				stream = FileAccess.open(args[1].path_join(clips+".rgb"),FileAccess.WRITE)
				assert(stream!=null)
			await capture(b,clips,999,stream)
		slots.clear()
		contacts.clear()
		for actor in b.units:
			slots[actor] = slots.size()
			actor.diagnostic_attack.connect(impact.bind(b._ritual_stage))
		b.combat_plan_controller.start_planned_battle()
		var n := 0
		var count := 0
		var stats := [0,0,0,0,0,0]
		for tick in 9600:
			last_progress = Time.get_ticks_msec()
			await process_frame
			var data := snapshot(b)
			if version=="before": reference.append(data)
			else:
				if tick>=reference.size() or data!=reference[tick]:
					push_error("Simulation changed at tick %d" % tick)
					quit(1)
					return
				ticks += 1
			count += 1
			if b.battle_finished: break
			if not b.combat_live: continue
			var frame_counts := measure(b)
			for i in stats.size(): stats[i]+=frame_counts[i]
			if native and n<clip_ticks():
				if b.combat_elapsed+0.0001<float(n)/60.0: continue
				assert(absf(b.combat_elapsed-float(n)/60.0)<0.0001)
				if n%2==0 and (stream!=null or n in still_ticks()):
					await capture(b,clips,n,stream)
			n += 1
		assert(b.battle_finished and count==reference.size())
		if stream!=null:
			assert(stream.get_position()==(clip_ticks()>>1)*1280*720*3)
			stream.close()
		var index := 0 if version=="before" else 1
		for i in stats.size():
			group_counts[key][i][index] += stats[i]
		print("SAMPLE ",key," ",party," ",version," ",stats," ticks ",count)
		await finish_capture()
		b.queue_free()
		await process_frame
		await process_frame
	pairs += 1

func run() -> void:
	for frame in 12: await process_frame
	native = DisplayServer.get_name()!="headless"
	if "960" in args: size = Vector2i(960,540)
	root.size = size
	for key: String in ROOMS:
		group_counts[key] = [[0,0],[0,0],[0,0],[0,0],[0,0],[0,0]]
		if native: await compare(key,PARTIES[0])
		else:
			for party in PARTIES: await compare(key,party)
		print("ROOM ",key," ",group_counts[key])
	if not native:
		for path in ["act2_marks_v17","act2_crossing_v16","act2_living_paths_v15"]:
			var menu = load("res://scenes/dev/"+path+".tscn").instantiate()
			root.add_child(menu)
			await process_frame
			for id in menu.card_ids():
				var ok: bool = menu.launch_review(id,3)
				assert(ok)
				await process_frame
				assert(menu.battle.encounter.encounter_id==id)
				if path=="act2_marks_v17": assert(is_instance_valid(menu.battle._ritual_stage))
				menu._return_to_menu()
				await process_frame
				assert(menu.menu.visible)
			menu.queue_free()
			await process_frame
	await root.get_node("SoundDirector").release_for_exit()
	OS.delay_msec(180)
	print("V17 OK ",pairs," pairs ",ticks," ticks")
	quit()

func finish_capture() -> void:
	pass
