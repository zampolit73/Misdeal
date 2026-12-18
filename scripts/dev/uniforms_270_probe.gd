extends "res://scripts/dev/act2_southern_road_deck_smoke.gd"
func _run() -> void:
	var host=load(SCENE).instantiate()
	root.add_child(host)
	for layout in 4:
		seed(713)
		assert(host.start_review(3,713))
		for card in RUN.CATALOG.data:
			if card.id=="act2_two_uniforms":host.route.active=card
		host._show_card()
		await process_frame
		host.start_battle()
		await process_frame
		var b=host.battle
		var shield=b.paired_melee
		var bow=b.paired_partner
		assert(shield.display_name=="Щитоносец" and bow.display_name=="Арбалетчик")
		assert(b.encounter.planning_hint.contains("ближайшего"))
		print("SPAWN ",layout," ",shield.position," ",bow.position," ",b.role_notice.text)
		var saved=b.units[0].position
		var second=b.units[1].position
		var third=b.units[2].position
		b.units[2].position=Vector2(180,380)
		for i in 2:
			b.units[i].position=Vector2(480,shield.position.y)
			b.units[1-i].position=Vector2(480,bow.position.y)
			b._process_role_effects(0.0)
			print("SPLIT ",b.role_notice.text)
			assert(b.role_notice.text=="ЩИТОНОСЕЦ → "+b.units[i].display_name+"    АРБАЛЕТЧИК → "+b.units[1-i].display_name)
		for hero in 3:b.units[hero].position=Vector2(210,330+hero*40)
		for i in 3:
			var pos=b.units[i].position
			b.units[i].position=Vector2(445,380)
			b._process_role_effects(0.0)
			assert(b.role_notice.visible and b.role_notice.text=="ЩИТОНОСЕЦ → "+b.units[i].display_name+"    АРБАЛЕТЧИК → "+b.units[i].display_name)
			b.units[i].position=pos
		b.units[0].position=saved
		b.units[1].position=second
		b.units[2].position=third
		if layout==1:
			b.units[0].position=b.units[2].position
			b.units[2].position=saved
		b.combat_plan_controller.start_planned_battle()
		var seen=false
		var single=false
		for frame in 8000:
			await process_frame
			if b.battle_finished:break
			if not b.combat_live:continue
			b._process_role_effects(0.0)
			var lines=PackedStringArray()
			for enemy in [shield,bow]:
				if enemy.alive and is_instance_valid(enemy.target) and enemy.target.alive:
					lines.append(enemy.display_name.to_upper()+" → "+enemy.target.display_name)
			if lines.size()>0:
				assert(b.role_notice.visible and b.role_notice.text=="    ".join(lines))
			if lines.size()==2 and not seen:
				seen=true
				if layout==2:shield.take_damage(9999.0)
				if layout==3:bow.take_damage(9999.0)
			elif lines.size()==1 and (not shield.alive or not bow.alive):single=true
		print("RESULT ",layout," ",seen," ",single," ",b.battle_finished)
		assert(seen and b.battle_finished)
		if layout>=2:assert(single)
		host.battle=null
		host._show_start()
		await process_frame
	host.queue_free()
	await process_frame
	await root.get_node("SoundDirector").release_for_exit()
	OS.delay_msec(250)
	print("UNIFORMS COMPLETE")
	quit()
