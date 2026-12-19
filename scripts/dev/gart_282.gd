extends "res://scripts/dev/act2_southern_road_deck_smoke.gd"
func capture(tag):
	await RenderingServer.frame_post_draw
	var im=root.get_texture().get_image()
	print("CAP ",tag," ",im.get_size())
	_check(im.save_png("/tmp/out/"+OS.get_environment("SIZE")+"-"+tag+".png")==OK,"png")
func _front(actor):
	var sprite=actor.art_sprite
	var im=sprite.texture.get_image()
	var rect=sprite.get_rect()
	var points=[]
	for y in range(0,im.get_height(),2):
		for x in range(0,im.get_width(),2):
			if im.get_pixel(x,y).a<0.6:continue
			var uv=Vector2((x+0.5)/im.get_width(),(y+0.5)/im.get_height())
			if sprite.flip_h:uv.x=1.0-uv.x
			points.append(sprite.to_global(rect.position+rect.size*uv)+actor.combat_art_shift)
	return points
func _run() -> void:
	var host=load(SCENE).instantiate()
	root.add_child(host)
	var state=root.get_node("RunState")
	var cases=["k","r","m","kr","km","rm","krm","rj","krj","rmj","krmj"]
	var roles={"k":"knight","r":"ranger","m":"mage"}
	var hz=int(OS.get_environment("HZ"))
	var video=OS.get_environment("VIDEO")=="1"
	var orders=["krmj","rmkj","mkrj","krm","rmk","mkr","k","m","r","rj","kr","km","rm","krj","rmj"]
	if video:orders=["krmj","rmkj","rmk"]
	for code in orders:
		var solo=false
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
		pass
		b.combat_plan_controller.start_planned_battle()
		for frame in 2000:
			await process_frame
			if b.combat_live:break
		for enemy in guards:enemy.take_damage(9999.0)
		await process_frame
		_check(b.wave_intermission,"break")
		for i in 12:await process_frame
		pass
		b.combat_plan_controller.start_planned_battle()
		for frame in 2000:
			await process_frame
			if b.combat_live and is_instance_valid(b.gart_actor):break
		var g=b.gart_actor
		var bow=b.units.back()
		var mode=OS.get_environment("MODE")+code+("_video" if video else str(hz))
		var trace=FileAccess.open("/tmp/out/"+mode+".txt",FileAccess.WRITE)
		var visibility=FileAccess.open("/tmp/out/"+mode+"-visibility.csv",FileAccess.WRITE)
		var occ=0
		var peak=0.0
		var moved=[0,0.0]
		if OS.get_environment("MODE")=="after":
			for actor in b.units:
				actor.diagnostic_damage.connect(func(_a, victim, amount):
					if amount>0 and victim.combat_art_shift.length()>0.5:
						moved[0]+=1
						moved[1]=max(moved[1],victim.combat_art_shift.length())
						_check(victim._effect_origin().is_equal_approx(victim.global_position+b._gart_offsets[victim]),"projected hit"))
		var pending=[]
		var ledger=FileAccess.open("/tmp/out/"+mode+"-hits.csv",FileAccess.WRITE)
		for source in [party.back(),g]:
			if source.visual_role not in ["jack","gart"]:continue
			source.diagnostic_attack.connect(func(s,t):pending.append([s,t]))
		var motion=FileAccess.open("/tmp/out/"+mode+".csv",FileAccess.WRITE)
		var last={}
		for i in hz*9:
			await process_frame
			if b.battle_finished:break
			if video:await RenderingServer.frame_post_draw
			for pair in pending:
				var src=pair[0]
				last[src]=i
				var dst=pair[1]
				var points=_front(src)
				var body=_front(dst)
				var sign_x=sign(dst.position.x-src.position.x)
				var nearest=9999.0
				for p in points:
					if (p.x-src._effect_origin().x)*sign_x<24:continue
					for pt in body:
						nearest=minf(nearest,p.distance_squared_to(pt))
				var cells={}
				for pt in body:cells[Vector2i((pt/4.0).floor())]=true
				var count=0
				for p in points:
					if cells.has(Vector2i((p/4.0).floor())):count+=1
				ledger.store_line(str(i)+","+src.visual_role+","+dst.visual_role+","+str(sqrt(nearest))+","+str(float(count)/max(1,points.size())))
			pending.clear()
			if video:
				var im=root.get_texture().get_image()
				im.save_jpg("/tmp/"+mode+"/%04d.jpg" % i,0.95)
			for source in [g,party.back()]:
				if not source.alive or source.visual_role not in ["jack","gart"]:continue
				var pos=source.position+source.combat_art_shift
				motion.store_csv_line(PackedStringArray([str(i),source.visual_role,str(pos.x),str(pos.y),str(i-last.get(source,-999))]))
			if party.back().alive:
				visibility.store_line(str(i)+","+str(b._jack_occlusion.ratio))
				peak=max(peak,b._jack_occlusion.ratio)
				if b._jack_occlusion.ratio>=0.3:occ+=1
			for u in b.units:
				trace.store_line(str([i,u.visual_role,u.position,u.hp,u.target.visual_role if is_instance_valid(u.target) else "-"]))
		visibility.close()
		motion.close()
		ledger.close()
		trace.close()
		print("STATS ",mode," frames30=",occ," peak=",peak)
		if not b.battle_finished:
			for enemy in b.units:
				if enemy.team==1 and enemy.alive:enemy.take_damage(9999.0)
		for j in 35:await process_frame
		print("STATS hits ",code," ",moved)
		host.battle=null
		host._show_start()
		await process_frame
	host.queue_free()
	await process_frame
	await root.get_node("SoundDirector").release_for_exit()
	print("DONE ",failures)
	quit(failures)
