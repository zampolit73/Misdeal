extends "res://scripts/dev/act2_southern_road_deck_smoke.gd"
func _run() -> void:
	var host=load(SCENE).instantiate()
	root.add_child(host)
	var state=root.get_node("RunState")
	for layout in 4:
		seed(713)
		_check(host.start_review(3,713),"boot")
		var solo=layout>=2
		if solo:host.route.facts["deserters_left"]=true
		host.route.active=RUN.BOSS
		host._show_card()
		await process_frame
		host.start_battle()
		await process_frame
		var b=host.battle
		var first=b.units[3+layout%2]
		var other=b.units[4-layout%2]
		_check(b.role_notice.text.contains("ЩИТОНОСЕЦ →") and b.role_notice.text.contains("АРБАЛЕТЧИК →"),"opening")
		_check(b.encounter.second_wave_hint.contains("арбалетчик")!=solo,"brief")
		b.combat_plan_controller.start_planned_battle()
		for frame in 2000:
			await process_frame
			if b.combat_live and is_instance_valid(first.target) and is_instance_valid(other.target):break
		first.take_damage(9999.0)
		await process_frame
		_check(b.role_notice.text==other.display_name.to_upper()+" → "+other.target.display_name,"survivor")
		other.take_damage(9999.0)
		await process_frame
		_check(b.wave_intermission,"regroup")
		b.fight_button.pressed.emit()
		for frame in 2000:
			await process_frame
			if b.combat_live and is_instance_valid(b.gart_actor) and is_instance_valid(b.gart_actor.target) and (solo or is_instance_valid(b.units.back().target)):break
		var g=b.gart_actor
		var bow=null if solo else b.units.back()
		var primary=g.target
		var rest=[]
		for actor in b.units:
			if actor.team==0 and actor!=primary:rest.append(actor)
		primary.position=Vector2(400,360)
		rest[0].position=Vector2(472,360)
		rest[1].position=Vector2(473,360)
		b._update_gart_notice()
		var msg=b.role_notice.text
		print("BOSS ",layout," ",msg)
		_check(msg.contains("ГАРТ → "+primary.display_name) and msg.contains("Под ударом ещё "+rest[0].display_name),"primary and edge")
		_check(msg.contains("Арбалетчик →")== (not solo),"reserve")
		rest[0].position.x=300
		b._update_gart_notice()
		_check(not b.role_notice.text.contains("Под ударом"),"73 clear")
		g.take_damage(g.hp-g.max_hp*0.5)
		b._update_gart_notice()
		_check(g.enraged and b.role_notice.text.contains("ЯРОСТИ"),"rage")
		if not solo and layout==1:bow.take_damage(9999.0)
		g.take_damage(9999.0)
		if not solo and layout==0:
			b._update_gart_notice()
			_check(b.role_notice.text=="Арбалетчик → "+bow.target.display_name,"bow survives")
			bow.take_damage(9999.0)
		await process_frame
		_check(b.battle_finished and not b.role_notice.visible,"finish")
		host.battle=null
		host._show_start()
		await process_frame
	host.queue_free()
	await process_frame
	await root.get_node("SoundDirector").release_for_exit()
	OS.delay_msec(250)
	if failures==0:print("GART COMPLETE ",checks)
	quit(1 if failures else 0)
