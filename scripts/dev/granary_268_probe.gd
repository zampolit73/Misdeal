extends "res://scripts/dev/act2_southern_road_deck_smoke.gd"
func _run() -> void:
	var host=load(SCENE).instantiate()
	root.add_child(host)
	for layout in 4:
		seed(713)
		assert(host.start_review(3,713))
		for card in RUN.CATALOG.data:
			if card.id=="act2_sealed_granary":host.route.active=card
		host._show_card()
		await process_frame
		host.start_battle()
		await process_frame
		var b=host.battle
		var m=b.medic_actor
		var a=b.granary_crossbow
		var g=b.units[3]
		for i in 3:b.units[i].position=Vector2(440-100*((i-layout%3+3)%3),370)
		for frame in 10:await process_frame
		var before=host.state.gold
		var shown=b.role_notice.text
		var shots=[]
		var heals=[]
		var clocks=false
		var width=0.0
		a.diagnostic_attack.connect(func(source,t):shots.append(t.display_name))
		m.diagnostic_heal.connect(func(source,t,amount):heals.append([t.display_name,amount]))
		b.combat_plan_controller.start_planned_battle()
		var forced=false
		for frame in 8000:
			await process_frame
			if b.battle_finished:break
			if b.combat_live and layout==3 and not forced:
				forced=true
				g.position=m.position-Vector2(160,0)
				a.position=m.position+Vector2(100,0)
				g.hp-=20
				a.hp-=20
				m.support_cooldown=0
				b._update_granary_notice()
				print("ELIGIBLE ",b.role_notice.text)
				m._process_support(0)
				assert(heals.size()==2)
			if b.combat_live and m.alive and b.role_notice.text.contains("сек."):clocks=true
			var label=b.role_notice
			width=maxf(width,label.get_theme_font("font").get_string_size(label.text,HORIZONTAL_ALIGNMENT_LEFT,-1,label.get_theme_font_size("font_size")).x)
		var won=host.state.last_battle_won
		var summary=host.route.resolve_fight(host.state,won,false)
		print("RESULT ",layout," ",shown," shots ",shots," heals ",heals," width ",width," ",summary)
		assert(b.battle_finished and not b.role_notice.visible and clocks and width<=750)
		assert(host.state.gold==before+(9 if won else 0) and host.route.facts.has("grain_reserved")==won)
		var gold=host.state.gold
		assert(host.route.resolve_fight(host.state,true,true)=="" and host.state.gold==gold)
		host.battle=null
		host._show_start()
		await process_frame
	for prior in [true,false]:
		assert(host.start_review(3,713))
		if prior:host.route.facts["grain_reserved"]=true
		for card in RUN.CATALOG.data:
			if card.id=="act2_sealed_granary":host.route.active=card
		var start_gold=host.state.gold
		host.route.resolve_fight(host.state,false,true)
		assert(host.route.facts.has("grain_reserved")==prior and host.state.gold==start_gold)
		host._show_start()
		await process_frame
	host.queue_free()
	await process_frame
	await root.get_node("SoundDirector").release_for_exit()
	OS.delay_msec(250)
	print("GRANARY COMPLETE")
	quit()
