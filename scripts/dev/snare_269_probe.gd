extends "res://scripts/dev/act2_southern_road_deck_smoke.gd"
func _run() -> void:
	var host=load(SCENE).instantiate()
	root.add_child(host)
	for layout in 4:
		seed(713)
		assert(host.start_review(3,713))
		for card in RUN.CATALOG.data:
			if card.id=="act2_snare_on_trail":host.route.active=card
		host._show_card()
		await process_frame
		host.start_battle()
		await process_frame
		var b=host.battle
		var trapper=b.units[3]
		assert(trapper.visual_role=="road_trapper")
		var hero=b.units[layout%3]
		var other=b.units[(layout+1)%3]
		var original=hero.wave_move_speed_multiplier
		var other_speed=other.wave_move_speed_multiplier
		var start=-1.0
		var duration=-1.0
		var warned=false
		var triggered=false
		var armed=-1.0
		b.combat_plan_controller.start_planned_battle()
		for frame in 8000:
			await process_frame
			if b.battle_finished:break
			if not b.combat_live:continue
			if layout==1 and trapper.alive:trapper.take_damage(9999.0)
			if b.trap_armed and armed<0:armed=b.combat_elapsed
			if b.role_notice.text.contains("ЛОВЧИЙ ПАЛ"):warned=true
			if layout>0 and not triggered and b.combat_elapsed>=1.35:
				triggered=true
				hero.position=b.TRAP_CENTER
				b._update_trap(0.0)
				assert(b.snared==hero and is_equal_approx(hero.wave_move_speed_multiplier,original*0.55))
				other.position=b.TRAP_CENTER+Vector2(45,0)
				b._update_trap(0.0)
				assert(b.snared==hero and other.wave_move_speed_multiplier==other_speed)
				if layout==2:trapper.take_damage(9999.0)
			if b.snared==hero and start<0:start=b.combat_elapsed
			if start>=0 and b.snared==null and duration<0:
				duration=b.combat_elapsed-start
				assert(is_equal_approx(hero.wave_move_speed_multiplier,original))
				print("RESTORE ",layout," ",duration," ",b.role_notice.text)
		print("RESULT ",layout," armed=",armed," hits=",b.trap_hits," duration=",duration," warned=",warned," done=",b.battle_finished)
		assert(b.battle_finished and b.trap_hits<=1 and not b.trap_marker.visible)
		if layout>0:assert(b.trap_hits==1 and abs(duration-1.8)<0.05)
		if layout==1:assert(warned)
		host.battle=null
		host._show_start()
		await process_frame
	host.queue_free()
	await process_frame
	await root.get_node("SoundDirector").release_for_exit()
	OS.delay_msec(250)
	print("SNARE COMPLETE")
	quit()
