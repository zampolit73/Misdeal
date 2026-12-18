extends "res://scripts/dev/act2_southern_road_deck_smoke.gd"
func capture(tag):
	await RenderingServer.frame_post_draw
	var im=root.get_texture().get_image()
	print("CAP ",tag," ",im.get_size())
	_check(im.save_png("/tmp/out/"+OS.get_environment("SIZE")+"-"+tag+".png")==OK,"png")
func _run() -> void:
	var host=load(SCENE).instantiate()
	root.add_child(host)
	var state=root.get_node("RunState")
	var cases=["k","r","m","kr","km","rm","krm","rj","krj","rmj","krmj"]
	var roles={"k":"knight","r":"ranger","m":"mage"}
	for layout in [10]:
		var code=cases[layout%11]
		var solo=layout>=11
		seed(713)
		_check(host.start_review(1,713,false,roles[code[0]]),"setup")
		for key in code.substr(1):
			if key=="j":state.set_event_outcome("jack","recruited")
			else:_check(state.recruit_companion(roles[key],"QA"),"recruit")
		if solo:host.route.facts["deserters_left"]=true
		host.route.active=RUN.BOSS
		host._show_card()
		await process_frame
		host.start_battle()
		await process_frame
		var b=host.battle
		var party=[]
		var guards=[]
		for actor in b.units:
			if actor.team==0:party.append(actor)
			else:guards.append(actor)
		_check(party.size()==code.length() and party.back().visual_role==("jack" if code.ends_with("j") else roles[code[-1]]),"party "+code)
		for i in 10:await process_frame
		await capture("plan")
		b.combat_plan_controller.start_planned_battle()
		for frame in 2000:
			await process_frame
			if b.combat_live:break
		for enemy in guards:enemy.take_damage(9999.0)
		await process_frame
		_check(b.wave_intermission,"break")
		for i in 12:await process_frame
		await capture("break")
		b.combat_plan_controller.start_planned_battle()
		for frame in 2000:
			await process_frame
			if b.combat_live and is_instance_valid(b.gart_actor):break
		var g=b.gart_actor
		var bow=b.units.back()
		for i in 400:
			await process_frame
			if b.battle_finished:break
			if OS.get_environment("SIZE")=="1280x720":
				await RenderingServer.frame_post_draw
				root.get_texture().get_image().save_jpg("/tmp/frames/%04d.jpg" % i,0.94)
				if i in [10,60,100,140,180,225,270]:
					root.get_texture().get_image().save_png("/tmp/out/1280x720-"+str(i)+".png")
			elif i in [10,60,100,140,180,225,270]:await capture(str(i))
			if i==30 and OS.get_environment("SIZE")!="1280x720":
				var old=[]
				for u in b.units:old.append([u.position,u.target])
				for j in 4:party[j].position=Vector2(580+(j%2)*42,350+floor(j/2.0)*48)
				g.target=party[3]
				bow.target=party[1]
				g.enraged=true
				b._update_gart_notice()
				await capture("stress")
				g.enraged=false
				for j in b.units.size():
					b.units[j].position=old[j][0]
					b.units[j].target=old[j][1]
		if not b.battle_finished:
			for enemy in b.units:
				if enemy.team==1 and enemy.alive:enemy.take_damage(9999.0)
		for j in 35:await process_frame
		host.queue_free()
		await process_frame
	await root.get_node("SoundDirector").release_for_exit()
	print("DONE ",failures)
	quit(failures)
