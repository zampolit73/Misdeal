extends "res://scripts/dev/act2_southern_road_deck_smoke.gd"
func _run() -> void:
	var host=load(SCENE).instantiate()
	root.add_child(host)
	var state=root.get_node("RunState")
	for stamp in [7.99,8.0,8.01,7.5]:
		seed(713)
		_check(host.start_review(3,713),"boot")
		for card in RUN.CATALOG.data:
			if card.id=="act2_watchtower_whistle":host.route.active=card
		host._show_card()
		await process_frame
		host.start_battle()
		await process_frame
		var b=host.battle
		var shield=b.units[4]
		_check(shield.visual_role=="royal_deserter_shield","shield")
		b.combat_plan_controller.start_planned_battle()
		for frame in 2000:
			await process_frame
			if b.combat_live and is_instance_valid(shield.target):break
		b.combat_elapsed=stamp
		b._update_objective()
		_check(b.objective_panel.text.contains("Щитоносец → "+shield.target.display_name),"live aim")
		b.objective_actor.take_damage(9999.0)
		b._update_objective()
		_check(b.objective_recovered==(stamp<8.0),"strict deadline")
		_check(b.objective_panel.text.contains("СИГНАЛ СОРВАН" if stamp<8.0 else "СИГНАЛ ПОДАН") and not b._intercept_ring.visible,"outcome")
		_check(shield.alive and not b.battle_finished and b.objective_panel.text.contains("Щитоносец →"),"shield remains")
		var before=state.gold
		var won=stamp!=7.5
		if won:shield.take_damage(9999.0)
		else:
			for hero in b.units:
				if hero.team==0 and hero.alive:hero.take_damage(9999.0)
		for frame in 500:
			await process_frame
			if b.battle_finished:break
		_check(b.battle_finished and not b.objective_panel.visible,"finish")
		var summary=host.route.resolve_fight(state,won,b.objective_recovered)
		print("CHECK ",stamp," ",summary," ",host.route.facts)
		_check(host.route.facts.has("quiet_road")== (won and stamp<8.0),"fact")
		_check(state.gold-before==(9 if won else 0),"reward")
		host.battle=null
		host._show_start()
		await process_frame
	host.queue_free()
	await process_frame
	await root.get_node("SoundDirector").release_for_exit()
	OS.delay_msec(250)
	if failures==0:print("WHISTLE COMPLETE ",checks)
	quit(1 if failures else 0)
