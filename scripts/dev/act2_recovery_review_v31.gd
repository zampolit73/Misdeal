extends "res://scripts/dev/act2_marks_review_v17.gd"

func configure_trial(b: Control, version: String) -> void:
	history.clear()
	changed = false
	var path := "act2_recovery_v31" if version=="after" else "act2_lunge_v30"
	b.set_script(load("res://scripts/dev/"+path+".gd"))

func expects_stage(_version: String) -> bool:
	return true

func matches_plate(b: Control) -> bool:
	return b.battle_backdrop.texture == load(b._active_arena_profile().plate)

func still_ticks() -> Array:
	return [120,200,230,250,280]

func clip_ticks() -> int:
	return 0

var drift := [0,0]
var seen := [0,0]

var forced := false
var changed := false

func snapshot(b: Control) -> PackedByteArray:
	# Only the extra headless fixtures redirect a target. Both versions
	# use the same logical trigger and the same replacement hero.
	if forced and not changed and b.combat_live:
		var knight: BattleUnit
		var shield: BattleUnit
		for unit: BattleUnit in b.units:
			if not is_instance_valid(unit) or not unit.alive: continue
			if unit.visual_role=="knight": knight=unit
			if unit.visual_role=="royal_deserter_shield": shield=unit
		if knight!=null and shield!=null and is_instance_valid(shield.target) and shield.target!=knight:
			if shield.position.distance_to(shield.target.position)<102.0:
				print("REDIRECT ",clips," ",shield.target.visual_role," knight ",b.combat_elapsed)
				shield.target = knight
				changed = true
	return super.snapshot(b)

func impact(attacker: BattleUnit, victim: BattleUnit, stage: Node2D) -> void:
	super.impact(attacker,victim,stage)
	if attacker.attack_range<100.0 and not attacker.diagnostic_damage.is_connected(strike):
		attacker.diagnostic_damage.connect(strike.bind(stage),CONNECT_ONE_SHOT)

func strike(attacker: BattleUnit, victim: BattleUnit, amount: float, stage: Node2D) -> void:
	var delta: Vector2 = stage.display_point(victim)-stage.display_point(attacker)
	var a := pose(attacker,stage)
	var v := pose(victim,stage)
	if attacker.team==1:
		print("ENEMY ",attacker.visual_role," ",victim.visual_role," ",snappedf(delta.x,0.1)," ",snappedf(delta.y,0.1)," ",int(overlap(a,v.rect,v))," ",amount)
	else:
		print("STRIKE ",victim.visual_role," ",snappedf(delta.x,0.1)," ",snappedf(delta.y,0.1)," ",int(overlap(a,v.rect,v))," ",amount)

	if native and attacker.team==1:
		var stem := "%s_%d_%s_%s" % [clips,order,attacker.visual_role,victim.visual_role]
		var id := int(shots.get(stem,0))+1
		shots[stem] = id
		if id==1:
			var file := args[0].path_join("%s_%d" % [stem,id])
			var mid: Vector2 = stage.display_point(attacker)+delta*0.5
			print("BURST ",stem," ",id," ",mid)
			for n in (25 if size.x==1280 else 1):
				await RenderingServer.frame_post_draw
				var frame := root.get_texture().get_image()
				if n>0:
					var point := Vector2i(mid)-Vector2i(200,150)
					point = point.clamp(Vector2i.ZERO,size-Vector2i(400,300))
					frame = frame.get_region(Rect2i(point,Vector2i(400,300)))
				var saved := frame.save_png(file+"_%02d.png" % n)
				assert(saved==OK)

var order := 0
var shots := {}
var lines := [0,0]
var across := [0,0]
var above := [0,0]

func check_lines(b: Control, side: int) -> void:
	for actor: BattleUnit in b.units:
		if not is_instance_valid(actor) or not actor.alive: continue
		var line := actor.get_node_or_null("HealthLeader") as Line2D
		if line==null or not line.is_visible_in_tree() or line.points.size()!=2: continue
		lines[side]+=1
		var shift: Vector2 = b._ritual_stage._delta_at(actor)
		var start := line.to_global(line.points[0])+shift
		var end := line.to_global(line.points[1])+shift
		var steps := maxi(1,ceili(start.distance_to(end)))
		for other: BattleUnit in b.units:
			if not is_instance_valid(other) or not other.alive or other==actor: continue
			var p := pose(other,b._ritual_stage)
			for i in range(steps+1):
				var point := start.lerp(end,float(i)/steps)
				if not p.rect.has_point(point) or not opaque(p,point): continue
				across[side]+=1
				if line.z_index>=int(b._ritual_stage.display_point(other).y): above[side]+=1
				break

var crowd := [0,0]
var column := [0,0]

var clipped := [0,0]
var low := [0,0]
var max_y := [0,0]

var history := {}

# Compare consecutive active ticks, including the first return step.
# Ignore a missing target at spawn. Log a switch separately from a hit.
func track_motion(actor: BattleUnit, b: Control, side: int) -> void:
	if actor.team!=1 or actor.attack_range>=100.0: return
	var point: Vector2 = b._ritual_stage.display_point(actor)
	var target_id := actor.target.get_instance_id() if is_instance_valid(actor.target) else 0
	var t: float = b.combat_elapsed
	var old: Dictionary = history.get(actor,{})
	var hit := -1.0
	var swap := -1.0
	var step := Vector2.ZERO
	if not old.is_empty():
		if t<=float(old.time): return
		hit = float(old.hit)
		swap = float(old.swap)
		if actor.attack_cooldown>float(old.clock)+0.001: hit=t
		if old.target!=0 and target_id!=0 and old.target!=target_id: swap=t
		step = point-Vector2(old.point)
		if t-hit<0.30 or t-swap<0.30:
			var turn := (step-Vector2(old.step)).length()
			print("MOTION ",side," ",int(t-hit<0.30)," ",int(t-swap<0.30)," ",snappedf(step.length(),0.001)," ",snappedf(turn,0.001)," ",actor.visual_role)
	history[actor] = {"point":point,"step":step,"clock":actor.attack_cooldown,"target":target_id,"time":t,"hit":hit,"swap":swap}

func measure(b: Control) -> Array:
	var counts := [0,0,0,0,0,0]
	var side := trial_side(b)
	check_lines(b,side)
	for actor: BattleUnit in b.units:
		if not is_instance_valid(actor) or not actor.alive: continue
		track_motion(actor,b,side)
		var rect: Rect2 = pose(actor,b._ritual_stage).rect
		if not Rect2(0,0,1280,720).encloses(rect): clipped[side]+=1
		if rect.end.y>720: low[side]+=1
		max_y[side]=maxi(max_y[side],ceili(rect.end.y))
	for shield: BattleUnit in b.units:
		if not is_instance_valid(shield) or not shield.alive or shield.visual_role!="royal_deserter_shield": continue
		var body := pose(shield,b._ritual_stage)
		for hero: BattleUnit in b.units:
			if not is_instance_valid(hero) or not hero.alive or hero.team!=0: continue
			var delta: Vector2 = b._ritual_stage.display_point(shield)-b._ritual_stage.display_point(hero)
			if absf(delta.x)<28.0 and absf(delta.y)<110.0: column[side]+=1
			var person := pose(hero,b._ritual_stage)
			if overlap(body,person.rect,person): crowd[side]+=1
	var heroes := []
	var medic: BattleUnit
	for unit: BattleUnit in b.units:
		if not is_instance_valid(unit) or not unit.alive or unit.team!=0: continue
		var x := pose(unit,b._ritual_stage)
		if unit.visual_role=="knight" and unit.name_label.is_visible_in_tree() and unit.health_bar.is_visible_in_tree():
			seen[side]+=1
			var center := unit.health_bar.get_global_rect().get_center().x
			if absf(unit.name_label.get_global_rect().get_center().x-center)>8.0: drift[side]+=1
		for ally: BattleUnit in heroes:
			var y := pose(ally,b._ritual_stage)
			if not overlap(x,y.rect,y): continue
			var roles := [unit.visual_role,ally.visual_role]
			if "mage" not in roles: counts[0]+=1
			elif "ranger" not in roles: counts[1]+=1
			else: counts[2]+=1
		heroes.append(unit)
	for actor: BattleUnit in b.units:
		if is_instance_valid(actor) and actor.alive and actor.visual_role=="road_field_medic":
			medic = actor
	if medic == null or not medic.name_label.is_visible_in_tree(): return counts
	var label := medic.name_label.get_global_rect()
	var bar := medic.health_bar.get_global_rect()
	label.position += b._ritual_stage._delta_at(medic)
	bar.position += b._ritual_stage._delta_at(medic)
	bar.position.x -= 15.0
	bar.size.x += 15.0
	for actor: BattleUnit in b.units:
		if not is_instance_valid(actor) or not actor.alive or actor==medic: continue
		var other := pose(actor,b._ritual_stage)
		var center := actor.global_position+Vector2(0,BattleUnit.FLOOR_CONTACT_Y)
		if is_instance_valid(b._ritual_stage): center += b._ritual_stage._delta_at(actor)
		var radii := Vector2(maxf(22.,actor.body_radius*1.05)+1.,maxf(22.,actor.body_radius*1.05)*.30+1.)
		var closest := center.clamp(label.position,label.end)
		var touches := ((closest-center)/radii).length_squared()<=1.
		if touches or overlap(other,label): counts[3] = 1
		if overlap(other,bar): counts[4] = 1
		if actor.name_label.is_visible_in_tree() and (label.intersects(other.tag) or bar.intersects(other.tag)): counts[5] = 1
		if actor.health_bar.is_visible_in_tree() and (label.intersects(other.bar) or bar.intersects(other.bar)): counts[5] = 1
	return counts

func run() -> void:
	for frame in 12: await process_frame
	native = DisplayServer.get_name()!="headless"
	if "960" in args: size = Vector2i(960,540)
	root.size = size
	for key: String in ["act2_sack_under_canvas","act2_sealed_granary"]:
		group_counts[key] = [[0,0],[0,0],[0,0],[0,0],[0,0],[0,0]]
		if native:
			for index in ([2,0] if key=="act2_sack_under_canvas" else [3,6]):
				order = index
				await compare(key,PARTIES[index])
		else:
			for party in PARTIES: await compare(key,party)
		print("EDGE ",key," ",clipped," ",low," ",max_y)
		clipped=[0,0]
		low=[0,0]
		max_y=[0,0]
		print("LINES ",key," ",lines," ",across," ",above)
		lines = [0,0]
		across = [0,0]
		above = [0,0]
		print("SPACE ",key," ",column," ",crowd)
		column = [0,0]
		crowd = [0,0]
		print("ROOM ",key," ",group_counts[key])
	print("CAPTION ",drift," of ",seen)
	if not native:
		print("STANDARD_END ",pairs," ",ticks)
		forced = true
		for key: String in ["act2_sack_under_canvas","act2_sealed_granary"]:
			group_counts[key] = [[0,0],[0,0],[0,0],[0,0],[0,0],[0,0]]
			await compare(key,PARTIES[0])
			print("FORCED_ROOM ",key," ",group_counts[key]," ",clipped," ",above)
		forced = false
		for path in ["act2_recovery_v31","act2_lunge_v30"]:
			var menu = load("res://scenes/dev/"+path+".tscn").instantiate()
			root.add_child(menu)
			await process_frame
			for id in menu.card_ids():
				var ok: bool = menu.launch_review(id,3)
				assert(ok)
				await process_frame
				assert(menu.battle.encounter.encounter_id==id)
				assert(is_instance_valid(menu.battle.grain_pass))
				menu._return_to_menu()
				await process_frame
				assert(menu.menu.visible)
			menu.queue_free()
			await process_frame
	await root.get_node("SoundDirector").release_for_exit()
	OS.delay_msec(180)
	print("V31 OK ",pairs," pairs ",ticks," ticks")
	quit()

func trial_side(b: Control) -> int:
	return 1 if "recovery_enabled" in b else 0
