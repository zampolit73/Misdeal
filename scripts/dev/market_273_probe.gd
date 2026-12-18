extends "res://scripts/dev/act2_southern_road_deck_smoke.gd"
func _run() -> void:
	var host=load(SCENE).instantiate()
	root.add_child(host)
	var state=root.get_node("RunState")
	for layout in 4:
		seed(713)
		_check(host.start_review(3,713),"boot")
		for card in RUN.CATALOG.data:
			if card.id=="act2_closing_market":host.route.active=card
		host._show_card()
		await process_frame
		host.start_battle()
		await process_frame
		var b=host.battle
		b.set_market_motion(layout<2)
		var first=b.units[3+layout%2]
		var other=b.units[4-layout%2]
		_check(b.objective_caption.text.contains("Щитоносец →") and b.objective_caption.text.contains("Верхний стрелок →"),"deployment")
		_check(b.units.size()==5 and is_equal_approx(b.market_screen.scale.y,3.18),"opening")
		b.combat_plan_controller.start_planned_battle()
		for frame in 2000:
			await process_frame
			if b.combat_live and is_instance_valid(first.target) and is_instance_valid(other.target):break
		first.take_damage(9999.0)
		await process_frame
		_check(not b.wave_intermission and other.alive and is_equal_approx(b.market_screen.scale.y,3.18),"one death does not lift")
		var title="Верхний стрелок" if layout%2==0 else "Щитоносец"
		_check(b.objective_caption.text==title+" → "+other.target.display_name,"survivor")
		other.take_damage(9999.0)
		var moving=false
		for frame in 120:
			await process_frame
			var y=b.market_screen.scale.y
			if y>0.19 and y<3.17:moving=true
			if is_equal_approx(y,0.18):break
		_check(moving and is_equal_approx(b.market_screen.scale.y,0.18),"lift")
		_check(b.wave_intermission and not b.objective_caption.visible and not b.combat_live,"intermission")
		b.fight_button.pressed.emit()
		for frame in 2000:
			await process_frame
			if b.combat_live and b.battle_wave_index==2 and b.objective_caption.visible:break
		var lower=b.units.back()
		_check(lower.display_name=="Стрелок нижнего ряда" and b.battle_wave_index==2,"wave two")
		_check(b.objective_caption.text=="Нижний стрелок → "+lower.target.display_name,"lower aim")
		print("MARKET ROW ",layout," ",b.objective_caption.text)
		lower.take_damage(9999.0)
		await process_frame
		_check(b.battle_finished and not b.objective_caption.visible,"finish")
		var before=state.gold
		host.route.resolve_fight(state,true,false)
		_check(state.gold-before==9,"reward")
		host.battle=null
		host._show_start()
		await process_frame
	host.queue_free()
	await process_frame
	await root.get_node("SoundDirector").release_for_exit()
	OS.delay_msec(250)
	if failures==0:print("MARKET COMPLETE ",checks)
	quit(1 if failures else 0)
