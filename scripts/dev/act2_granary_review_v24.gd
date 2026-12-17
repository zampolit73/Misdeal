extends "res://scripts/dev/act2_marks_review_v17.gd"

func configure_trial(b: Control, version: String) -> void:
	b.set_script(load("res://scripts/dev/act2_granary_v24.gd"))
	b.joined_medic = version=="after"

func expects_stage(_version: String) -> bool:
	return false

func matches_plate(b: Control) -> bool:
	return b.battle_backdrop.texture == load(b._active_arena_profile().plate)

func still_ticks() -> Array:
	return [40,80,120,160,200]

func clip_ticks() -> int:
	return 216

# Each tick counts at most once per column. The V17 snapshot retains
# simulation anchors and clocks, while floating caption lanes may reflow.
func measure(b: Control) -> Array:
	var counts := [0,0,0,0,0,0]
	var medic: BattleUnit
	for actor: BattleUnit in b.units:
		if is_instance_valid(actor) and actor.alive and actor.visual_role=="road_field_medic":
			medic = actor
	if medic == null or not medic.name_label.is_visible_in_tree(): return counts
	var label := medic.name_label.get_global_rect()
	var bar := medic.health_bar.get_global_rect()
	bar.position.x -= 15.0
	bar.size.x += 15.0
	counts[0] = 1
	for actor: BattleUnit in b.units:
		if not is_instance_valid(actor) or not actor.alive or actor==medic: continue
		var other := pose(actor,null)
		var center := actor.global_position+Vector2(0,BattleUnit.FLOOR_CONTACT_Y)
		var radii := Vector2(maxf(22.,actor.body_radius*1.05)+1.,maxf(22.,actor.body_radius*1.05)*.30+1.)
		var closest := center.clamp(label.position,label.end)
		var touches := ((closest-center)/radii).length_squared()<=1.
		if actor.visual_role=="road_deserter_crossbow":
			counts[1] = 1
			if touches: counts[2] = 1
		if touches or overlap(other,label):
			counts[3] = 1
			if b.joined_medic: print("REMAINING ",b.combat_elapsed," ",actor.visual_role," ",label," ",other.rect)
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
		print("ROOM ",key," ",group_counts[key])
	if not native:
		for path in ["act2_granary_v24","act2_grain_v23"]:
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
	print("V24 OK ",pairs," pairs ",ticks," ticks")
	quit()
