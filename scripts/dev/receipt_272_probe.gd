extends "res://scripts/dev/act2_southern_road_deck_smoke.gd"
func _run() -> void:
	var host=load(SCENE).instantiate()
	root.add_child(host)
	var state=root.get_node("RunState")
	for stamp in [8.99,9.0,9.01,8.5,8.25]:
		seed(713)
		_check(host.start_review(3,713),"boot")
		for card in RUN.CATALOG.data:
			if card.id=="act2_false_receipt":host.route.active=card
		host._show_card()
		await process_frame
		host.start_battle()
		await process_frame
		var b=host.battle
		var shield=b.units[3]
		var leader=b.units[4]
		_check(b.toll_guard==shield and b.toll_leader==leader and leader.display_name=="Главарь с книгой","leader identity")
		_check(is_instance_valid(b.book_ring) and b.book_ring.get_parent()==leader and b.book_ring.visible,"ring owner")
		_check(shield.visual_role=="royal_deserter_shield","shield")
		b.combat_plan_controller.start_planned_battle()
		for frame in 2000:
			await process_frame
			if b.combat_live and is_instance_valid(shield.target):break
		b.combat_elapsed=stamp
		b._refresh_book_notice()
		_check(b.objective_caption.text.contains("Щитоносец → "+shield.target.display_name),"live aim")
		_check(b.book_ring.visible==(stamp<9.0),"deadline ring")
		if stamp==8.25:
			shield.take_damage(9999.0)
			b._refresh_book_notice()
			_check(not b.book_recovered and b.book_ring.visible and not b.objective_caption.text.contains("Щитоносец"),"guard first")
		leader.take_damage(9999.0)
		b._refresh_book_notice()
		_check(b.book_recovered==(stamp<9.0) and not b.book_ring.visible,"strict deadline")
		if shield.alive:
			_check(b.objective_caption.text.contains("победите" if stamp<9.0 else "КНИГУ УВЕЗЛИ") and b.objective_caption.text.contains("Щитоносец →"),"pending victory")
		var before=state.gold
		var won=stamp!=8.5
		if won:
			if shield.alive:shield.take_damage(9999.0)
		else:
			for hero in b.units:
				if hero.team==0 and hero.alive:hero.take_damage(9999.0)
		for frame in 500:
			await process_frame
			if b.battle_finished:break
		_check(b.battle_finished and not b.objective_caption.visible,"finish")
		var summary=host.route.resolve_fight(state,won,b.book_recovered)
		print("CHECK ",stamp," ",summary," ",host.route.facts)
		_check(host.route.facts.has("toll_book")== (won and stamp<9.0),"fact")
		_check(state.gold-before==(9 if won else 0),"reward")
		host.battle=null
		host._show_start()
		await process_frame
	host.queue_free()
	await process_frame
	await root.get_node("SoundDirector").release_for_exit()
	OS.delay_msec(250)
	if failures==0:print("RECEIPT COMPLETE ",checks)
	quit(1 if failures else 0)
