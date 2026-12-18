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
var snapshot=""
var last_text=""
var attacks=0
var changed=0
var missed=0
var jack_hits=0
func _capture(_source,_victim,b):
	last_text=b.role_notice.text.split("    ")[0]
	snapshot=b.role_notice.text.split("    ")[0]
	_width(b.role_notice)
	losses.clear()
	attacks+=1
func _compare(party):
	if snapshot=="":return
	var different=false
	for ally in party:
		var name=ally.display_name
		var hit=losses.has(name)
		if hit and ally.visual_role=="jack":jack_hits+=1
		if snapshot.contains(name)!=hit:missed+=1
		if last_text.contains(name)!=hit:different=true
	if different:changed+=1
	snapshot=""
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
		if code=="krmj":
			var label=b.role_notice
			var original=label.text
			label.text="ГАРТ В ЯРОСТИ → Джек · Топор → Рыцарь, Следопыт, Маг    Арбалетчик → Следопыт"
			_width(label)
			label.text=original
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
		g.diagnostic_attack.connect(_capture.bind(b))
		var prior=attacks
		for frame in 24000:
			await process_frame
			_compare(party)
			if b.battle_finished:break
		print("FREE ",code," ",solo," ",attacks-prior," ",state.last_battle_won)
		_check(b.battle_finished,"finish")
		host.battle=null
		host._show_start()
		await process_frame
	host.queue_free()
	await process_frame
	await root.get_node("SoundDirector").release_for_exit()
	OS.delay_msec(250)
	print("WIDTH ",widest," ",longest," attacks=",attacks," jack=",jack_hits," changed=",changed," mismatch=",missed)
	_check(missed==0 and changed==0 and jack_hits>0 and attacks>0,"live recipient agreement")
	if failures==0:print("GART COMPLETE ",checks)
	quit(1 if failures else 0)
