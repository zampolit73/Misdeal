extends "res://scripts/dev/act2_southern_road_deck_smoke.gd"
var losses={}
var widest=0.0
var longest=""
var hits=0
func _hit(_source, victim, amount):
	losses[victim.display_name]=amount
func _width(label):
	var size=label.get_theme_font_size("font_size")
	var w=label.get_theme_font("font").get_string_size(label.text,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x
	if w>widest:
		widest=w
		longest=label.text
	_check(w<=750,"width "+str(w)+" "+label.text)
func _run() -> void:
	var host=load(SCENE).instantiate()
	root.add_child(host)
	var state=root.get_node("RunState")
	var cases=["k","r","m","kr","km","rm","krm","rj","krj","rmj","krmj"]
	var roles={"k":"knight","r":"ranger","m":"mage"}
	for layout in 22:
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
		_width(b.role_notice)
		b.combat_plan_controller.start_planned_battle()
		for frame in 2000:
			await process_frame
			if b.combat_live:break
		for enemy in guards:enemy.take_damage(9999.0)
		await process_frame
		_check(b.wave_intermission,"break")
		b.fight_button.pressed.emit()
		for frame in 2000:
			await process_frame
			if b.combat_live and is_instance_valid(b.gart_actor):break
		var g=b.gart_actor
		g.diagnostic_damage.connect(_hit)
		g.position=Vector2(450,365)
		for phase in 2:
			var primary=party[0] if phase==0 else party.back()
			if phase==1:g.take_damage(g.hp-g.max_hp*0.5)
			_check(g.enraged==(phase==1),"rage")
			g.target=primary
			primary.position=Vector2(400,365)
			var offsets=[Vector2(-72,0),Vector2(0,60),Vector2(0,-50)]
			var i=0
			for ally in party:
				if ally==primary:continue
				ally.position=primary.position+offsets[i]
				if phase==0 and i==0 and not code.ends_with("j"):ally.position.x-=1
				i+=1
			if not solo:b.units.back().target=party[0]
			b._update_gart_notice()
			_width(b.role_notice)
			var warning=b.role_notice.text.split("    ")[0]
			_check(warning.begins_with(("ГАРТ В ЯРОСТИ → " if phase else "ГАРТ → ")+primary.display_name),"primary")
			_check(b.role_notice.text.contains("Арбалетчик →")== (not solo),"shooter")
			losses.clear()
			g._attack_target()
			for ally in party:
				var name=ally.display_name
				_check(warning.contains(name)==(losses.get(name,0)>0),code+" "+warning+" "+str(losses))
			_check(losses.has(primary.display_name),"direct")
			hits+=1
			if code=="krmj":print("JACK ",warning," ",losses)
		g.take_damage(9999.0)
		if not solo:b.units.back().take_damage(9999.0)
		await process_frame
		_check(b.battle_finished and not b.role_notice.visible,"finish")
		host.battle=null
		host._show_start()
		await process_frame
	host.queue_free()
	await process_frame
	await root.get_node("SoundDirector").release_for_exit()
	OS.delay_msec(250)
	print("WIDTH ",widest," ",longest," hits=",hits)
	if failures==0:print("CONTACT COMPLETE ",checks)
	quit(1 if failures else 0)
