extends "res://scripts/dev/act2_southern_road_deck_smoke.gd"
func _run() -> void:
	var host=load(SCENE).instantiate()
	root.add_child(host)
	for layout in 4:
		seed(713)
		var count=1 if layout==3 else 3
		assert(host.start_review(count,713))
		for card in RUN.CATALOG.data:
			if card.id=="act2_white_dust":host.route.active=card
		host._show_card()
		await process_frame
		host.start_battle()
		await process_frame
		var b=host.battle
		var d=b.combat_plan_controller
		if count==3:
			b.units[0].position=Vector2(440,415 if layout==1 else 345)
			b.units[1].position=Vector2(300 if layout==2 else 440,345 if layout==1 else 415)
			b.units[2].position=Vector2(220,375)
		for frame in 10:await process_frame
		var archer=b.paired_partner
		var guard=b.paired_melee
		var shown=b.role_notice.text
		var hits={}
		var single=false
		assert(guard.visual_role=="road_deserter_crossbow" and archer.visual_role=="road_deserter_crossbow")
		for a in [archer,guard]:
			a.diagnostic_attack.connect(func(source,t):
				var key="left" if source==guard else "right"
				if not hits.has(key):hits[key]=t.display_name)
		print("DUST PRE ",layout," ",shown," ",d.ui.field_hint.text," ",archer.position," ",guard.position)
		d.start_planned_battle()
		for frame in 8000:
			await process_frame
			if b.battle_finished:break
			if b.role_notice.visible and b.role_notice.text.begins_with("Арбалетчик → "):single=true
		print("DUST END ",layout," ",hits," single=",single," ",b.battle_finished," ",b.role_notice.visible)
		assert(b.battle_finished and not b.role_notice.visible)
		host.battle=null
		host._show_start()
		await process_frame
	host.queue_free()
	await process_frame
	await root.get_node("SoundDirector").release_for_exit()
	OS.delay_msec(250)
	print("DUST COMPLETE")
	quit()
