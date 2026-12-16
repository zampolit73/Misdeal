extends SceneTree
## Independently replay both versions. Compare logical state on every tick.
const BASE := "res://scripts/dev/act2_living_paths_v15.gd"
const NEW := "res://scripts/dev/act2_crossing_v16.gd"
const FORK := "act2_broken_signpost"
const PARTIES := [["knight","ranger","mage"],["ranger","mage","knight"],["mage","knight","ranger"],
	["knight","ranger"],["knight","mage"],["ranger","mage"],["knight"],["ranger"],["mage"]]
var native := false
var size := Vector2i(1280,720)
var args := OS.get_cmdline_user_args()
var ticks := 0
var pairs := 0
var images := {}
var totals := [[0,0],[0,0],[0,0],[0,0]]
var contacts := []
var last_progress := 0

func _initialize() -> void:
	call_deferred("run")

func _process(_delta: float) -> bool:
	if last_progress and Time.get_ticks_msec()-last_progress > 45000:
		push_error("Crossing replay stalled")
		quit(1)
	return false

func pose(actor: BattleUnit, stage: Node2D) -> Dictionary:
	var sprite := actor.art_sprite
	var tex := sprite.texture
	if not images.has(tex):
		var img := tex.get_image()
		if img.is_compressed(): img.decompress()
		images[tex] = [img,Rect2(img.get_used_rect())]
	var shift: Vector2 = stage._delta_at(actor) if stage != null else Vector2.ZERO
	var draw := sprite.global_transform
	draw.origin += shift
	draw = draw.translated_local(sprite.get_rect().position)
	if sprite.flip_h:
		draw = draw.translated_local(Vector2(tex.get_width(),0))
		draw.x *= -1
	var ink: Rect2 = draw * images[tex][1]
	var bar := actor.health_bar.get_global_rect()
	bar.position += shift-Vector2(14,0)
	bar.size.x += 14
	var tag := actor.name_label.get_global_rect()
	tag.position += shift
	return {"image":images[tex][0],"rect":ink,"inv":draw.affine_inverse(),"bar":bar,"tag":tag}

func opaque(p: Dictionary, point: Vector2) -> bool:
	var uv: Vector2 = p.inv * point
	var img: Image = p.image
	return uv.x>=0 and uv.x<img.get_width() and uv.y>=0 and uv.y<img.get_height() and img.get_pixel(floori(uv.x),floori(uv.y)).a>=0.5

func overlap(p: Dictionary, rect: Rect2, other := {}) -> bool:
	var shared: Rect2 = p.rect.intersection(rect)
	if not shared.has_area(): return false
	for y in range(floori(shared.position.y),ceili(shared.end.y)):
		for x in range(floori(shared.position.x),ceili(shared.end.x)):
			var point := Vector2(x+0.5,y+0.5)
			if shared.has_point(point) and opaque(p,point) and (other.is_empty() or opaque(other,point)):
				return true
	return false

func sample(b: Control, counts: Array) -> void:
	var a: BattleUnit
	var f: BattleUnit
	for u in b.units:
		if not is_instance_valid(u) or not u.alive: continue
		if u.visual_role=="road_deserter_crossbow": a=u
		if u.visual_role=="road_spearman": f=u
	if a==null or f==null: return
	var rear := pose(a,b._ritual_stage)
	var front := pose(f,b._ritual_stage)
	counts[0] += 1
	if overlap(rear,front.rect,front): counts[1] += 1
	if overlap(rear,front.bar) or overlap(front,rear.bar): counts[2] += 1
	if overlap(front,rear.tag) or overlap(rear,front.tag): counts[3] += 1

func impact(attacker: BattleUnit, victim: BattleUnit, stage: Node2D) -> void:
	contacts.append([attacker.visual_role,victim.visual_role,attacker.position,victim.position])
	if stage==null or attacker.attack_range>=100.0: return
	var sim := attacker.position.distance_to(victim.position)
	var displayed: float = stage.display_point(attacker).distance_to(stage.display_point(victim))
	print("CONTACT ",attacker.visual_role," ",victim.visual_role," actual ",snappedf(sim,0.1)," drawn ",snappedf(displayed,0.1))

func snapshot(b: Control) -> PackedByteArray:
	var state := [b.combat_elapsed,b.battle_wave_index,b.combat_live,b.battle_finished,b.battle_backdrop.living_elapsed]
	for u in b.units:
		if is_instance_valid(u):
			var target: String = u.target.visual_role if is_instance_valid(u.target) else ""
			state.append([u.team,u.visual_role,u.position,u.hp,u.alive,target,u.attack_cooldown,u.frame_state,u.art_sprite.flip_h])
	for l in get_nodes_in_group("combat_float_readouts"):
		if l.get_parent().get_parent()==b.units_layer:
			state.append([l.text,l.get_parent().global_position,l.get_parent().modulate.a])
	state.append(contacts.duplicate())
	contacts.clear()
	return var_to_bytes(state)

func capture(b: Control, version: String, n: int, stream: FileAccess) -> void:
	var clock: float = b.combat_elapsed
	paused = true
	await process_frame
	await RenderingServer.frame_post_draw
	var frame := root.get_texture().get_image()
	assert(clock==b.combat_elapsed and frame.get_size()==size)
	frame.convert(Image.FORMAT_RGB8)
	if n in [999,60,138,174,198,222]:
		var status := frame.save_png(args[0].path_join("%s_%03d.png" % [version,n]))
		assert(status==OK)
	if n!=999 and stream!=null:
		stream.store_buffer(frame.get_data())
	await process_frame
	paused = false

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
		b.set_script(load(BASE if version=="before" else NEW))
		for row in catalog.CATALOG.data:
			if row.id==key: b.road_card = row
		b.road_facts = {}
		b.isolated_encounter_review = true
		root.add_child(b)
		for f in 12: await process_frame
		assert(b.encounter.encounter_id==key and b.battle_backdrop.living_elapsed>0)
		assert(is_instance_valid(b._ritual_stage)==(key==FORK and version=="after"))
		var stream: FileAccess
		if native:
			if size.x==1280:
				stream = FileAccess.open(args[1].path_join(version+".rgb"),FileAccess.WRITE)
				assert(stream!=null)
			await capture(b,version,999,stream)
		contacts.clear()
		for actor in b.units:
			actor.diagnostic_attack.connect(impact.bind(b._ritual_stage))
		b.combat_plan_controller.start_planned_battle()
		var n := 0
		var count := 0
		var stats := [0,0,0,0]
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
			if key==FORK: sample(b,stats)
			if native and n<240:
				if b.combat_elapsed+0.0001<float(n)/60.0: continue
				assert(absf(b.combat_elapsed-float(n)/60.0)<0.0001)
				if n%2==0 and (stream!=null or n in [60,138,174,198,222]):
					await capture(b,version,n,stream)
			n += 1
		assert(b.battle_finished and count==reference.size())
		if stream!=null:
			assert(stream.get_position()==120*1280*720*3)
			stream.close()
		var index := 0 if version=="before" else 1
		for i in stats.size():
			totals[i][index] += stats[i]
		print("SAMPLE ",key," ",party," ",version," ",stats," ticks ",count)
		b.queue_free()
		await process_frame
		await process_frame
	pairs += 1

func run() -> void:
	# Settle the engine startup delta before comparing the two backdrop clocks.
	for frame in 12: await process_frame
	native = DisplayServer.get_name()!="headless"
	if "960" in args: size = Vector2i(960,540)
	root.size = size
	if native:
		await compare(FORK,PARTIES[0])
	else:
		for party in PARTIES: await compare(FORK,party)
		await compare("act2_snare_on_trail",PARTIES[0])
		var menu = load("res://scenes/dev/act2_crossing_v16.tscn").instantiate()
		root.add_child(menu)
		await process_frame
		for id in menu.card_ids():
			var ok: bool = menu.launch_review(id,3)
			assert(ok)
			await process_frame
			assert(is_instance_valid(menu.battle._ritual_stage)==(id==FORK))
			menu._return_to_menu()
			await process_frame
			assert(menu.menu.visible)
		menu.queue_free()
		await process_frame
	await root.get_node("SoundDirector").release_for_exit()
	OS.delay_msec(180)
	print("V16 OK ",pairs," pairs ",ticks," ticks [both alive, ink, HP, name] ",totals)
	quit()
