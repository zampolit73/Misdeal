extends "res://scripts/dev/act2_southern_road_deck_smoke.gd"
func _run() -> void:
	var host=load(SCENE).instantiate()
	root.add_child(host)
	for layout in 5:
		seed(713)
		assert(host.start_review(3,713))
		for card in RUN.CATALOG.data:
			if card.id=="act2_night_collectors":host.route.active=card
		host._show_card()
		await process_frame
		host.start_battle()
		await process_frame
		var b=host.battle
		var hunter=b.paired_melee
		var carrier=b.objective_actor
		b.units[0].position=Vector2(440,370)
		b.units[1].position=Vector2(220 if layout==1 else 340,370)
		b.units[2].position=Vector2(340 if layout==1 else 220,370)
		for frame in 10:await process_frame
		var before=host.state.gold
		var seen=[]
		var hits=[]
		hunter.diagnostic_attack.connect(func(a,t):hits.append(t.display_name))
		b.combat_plan_controller.start_planned_battle()
		var forced=false
		for frame in 8000:
			await process_frame
			if b.battle_finished:break
			if b.combat_live and layout>=2 and not forced:
				forced=true
				b.combat_elapsed=[10.99,11.0,11.01][layout-2]
				carrier.take_damage(9999.0)
				b._update_objective()
				print("BOUND ",b.combat_elapsed," ",b.objective_recovered," ",b.objective_panel.text)
				assert(not carrier.alive and b.objective_recovered==(layout==2))
			if b.role_notice.visible and not b.role_notice.text in seen:seen.append(b.role_notice.text)
		var won=host.state.last_battle_won
		assert(b.battle_finished and won and not b.role_notice.visible)
		var summary=host.route.resolve_fight(host.state,won,b.objective_recovered)
		var gold=host.state.gold
		print("RESULT ",layout," ",seen," ",hits," ",summary)
		assert(gold==before+9 and host.route.facts.has("village_rations")==b.objective_recovered)
		assert(host.route.resolve_fight(host.state,true,true)=="" and host.state.gold==gold)
		host.battle=null
		host._show_start()
		await process_frame
	assert(host.start_review(3,713))
	for card in RUN.CATALOG.data:
		if card.id=="act2_night_collectors":host.route.active=card
	var start_gold=host.state.gold
	host.route.resolve_fight(host.state,false,true)
	assert(not host.route.facts.has("village_rations") and host.state.gold==start_gold)
	host.queue_free()
	await process_frame
	await root.get_node("SoundDirector").release_for_exit()
	OS.delay_msec(250)
	print("COLLECTORS COMPLETE")
	quit()
