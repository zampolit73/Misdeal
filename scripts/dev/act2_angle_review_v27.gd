extends "res://scripts/dev/act2_marks_review_v17.gd"

func configure_trial(b: Control, version: String) -> void:
	var path := "act2_angle_v27" if version=="after" else "act2_clearance_v26"
	b.set_script(load("res://scripts/dev/"+path+".gd"))

func expects_stage(_version: String) -> bool:
	return true

func matches_plate(b: Control) -> bool:
	return b.battle_backdrop.texture == load(b._active_arena_profile().plate)

func still_ticks() -> Array:
	return [120,200,230,250,280]

func clip_ticks() -> int:
	return 282

var drift := [0,0]
var seen := [0,0]

func impact(attacker: BattleUnit, victim: BattleUnit, stage: Node2D) -> void:
	super.impact(attacker,victim,stage)
	if attacker.visual_role=="knight" and not attacker.diagnostic_damage.is_connected(strike):
		attacker.diagnostic_damage.connect(strike.bind(stage),CONNECT_ONE_SHOT)

func strike(attacker: BattleUnit, victim: BattleUnit, amount: float, stage: Node2D) -> void:
	var delta: Vector2 = stage.display_point(victim)-stage.display_point(attacker)
	var a := pose(attacker,stage)
	var v := pose(victim,stage)
	print("STRIKE ",victim.visual_role," ",snappedf(delta.x,0.1)," ",snappedf(delta.y,0.1)," ",int(overlap(a,v.rect,v))," ",amount)

var crowd := [0,0]
var column := [0,0]

func measure(b: Control) -> Array:
	var counts := [0,0,0,0,0,0]
	var side := 1 if "angle_enabled" in b else 0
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
		if native: await compare(key,PARTIES[0])
		else:
			for party in PARTIES: await compare(key,party)
		print("SPACE ",key," ",column," ",crowd)
		column = [0,0]
		crowd = [0,0]
		print("ROOM ",key," ",group_counts[key])
	print("CAPTION ",drift," of ",seen)
	if not native:
		for path in ["act2_angle_v27","act2_clearance_v26"]:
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
	print("V27 OK ",pairs," pairs ",ticks," ticks")
	quit()
