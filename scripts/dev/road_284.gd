extends "res://scripts/dev/act2_campaign_save_smoke.gd"

var tag := OS.get_environment("CASE")
var capture := OS.get_environment("CAP") == "1"
var roster := {"casters":["mage","ranger"],"archer":["ranger"],"wizard":["mage"],"pair":["knight","mage"],"full":["ranger","mage","knight"],"duo":["ranger","knight"],"solo":["knight"],"mage":["mage","knight","ranger"],"risk":["knight","ranger","mage"]}
var counter := 0
var relics := int(OS.get_environment("RELICS"))
var level := 0

var variants := ["plan","formation","hunt","backline"]
var random_state := 0

func _finish(source: Node, _roles: Array, index: int) -> void:
	super._finish(source,roster[tag],index)
	for id in source.artifact_ids.duplicate():
		if source.artifact_ids.size() <= relics:break
		source.remove_artifact(id)
	for role in source.party_roles:
		source.hero_current_hp[role]=maxf(1.0,source.get_hero_max_hp(role)-21.0)

func snap(label: String) -> void:
	if not capture:return
	await RenderingServer.frame_post_draw
	counter+=1
	var img:=root.get_texture().get_image()
	_check(img.save_jpg("/tmp/out/%s_%03d_%s.jpg" % [tag,counter,label],0.95)==OK,"capture")

func launch(b: Control) -> void:
	if level==3:
		var positions:={"knight":Vector2(510,365),"ranger":Vector2(410,406),"mage":Vector2(360,334)}
		for hero in b.units:
			if hero.team==0 and hero.alive and positions.has(hero.visual_role):
				hero.position=hero._clamp_to_placement_regions(positions[hero.visual_role])
				hero.z_index=int(hero.position.y)
	if level==2:b.hunt_order_button.pressed.emit()
	else:b.formation_order_button.pressed.emit()
	_check(b.tactical_order==("hunt" if level==2 else "formation"),"classic order selected")
	b.fight_button.pressed.emit()

func fight(n: int) -> bool:
	host.start_battle()
	await process_frame
	if not _check(is_instance_valid(host.battle),"battle opens"):return false
	var b:Control=host.battle
	for j in 12:await process_frame
	await snap("plan"+str(n))
	if n==13 and level>0:
		b.combat_plan_controller.return_to_hub()
		launch(b)
	else:
		b.combat_plan_controller.start_planned_battle()
	var second:=false
	var start_hp:=0.0
	var maxpool:=0.0
	for u in b.units:
		if u.team==0 and u.visual_role!="jack":
			start_hp+=u.hp
			maxpool+=u.max_hp
	var live:=0
	for frame in 6000:
		await process_frame
		if b.battle_finished:break
		if b.wave_intermission and not second:
			second=true
			for j in 12:await process_frame
			await snap("reserve"+str(n))
			if n==13 and level>0:launch(b)
			else:b.combat_plan_controller.start_planned_battle()
			live=0
		if b.combat_live:
			live+=1
			if live in [95,225,340]:await snap(("second" if second else "battle")+str(n))
	if not _check(b.battle_finished,"autobattle finished "+str(n)):return false
	for j in 14:await process_frame
	var pool:=0.0
	var down:=0
	var boss_hp:=-1.0
	var boss_max:=-1.0
	for u in b.units:
		if u.team==0 and u.visual_role!="jack":
			if u.alive:pool+=u.hp
			else:down+=1
		if u.visual_role=="gart":
			boss_hp=maxf(u.hp,0.0)
			boss_max=u.max_hp
	print("METRIC ",JSON.stringify([tag,relics,n,level,state.last_battle_won,start_hp,pool,maxpool,down,boss_hp,boss_max,live,host.route.facts.has("deserters_left")]))
	if n==13:
		if level>0:_check(b.tactical_order==("hunt" if level==2 else "formation"),"classic order retained")
		return true
	print("ROAD fight ",n," ",host.campaign_battle_phase," second=",second," HP ",state.hero_current_hp)
	await snap("result"+str(n))
	if host.campaign_battle_phase=="last_deal":
		b.last_deal_accept_button.pressed.emit()
		for j in 8:await process_frame
		if not _check(CODEC.is_paid_rematch(_read()),"paid retry recorded"):return false
		if not await _reopen():return false
		return await fight(n)
	if not state.last_battle_won:
		_check(_read().finished,"terminal loss saved")
		return false
	if not _check(_read().phase in ["offer","epilogue"],"reward saved"):return false
	b.continue_button.pressed.emit()
	for j in 4:await process_frame
	return true

func road() -> String:
	var route_seed:=int(OS.get_environment("SEED"))
	seed(route_seed)
	if not await _start(5,false,false,route_seed):return "setup_error"
	print("ROAD start ",tag," ",route_seed," ",state.party_roles," HP ",state.hero_current_hp)
	for n in range(1,14):
		if not _check(host.phase=="offer" and not host.route.offered.is_empty(),"offer "+str(n)):return "offer_error"
		for j in 40:await process_frame
		await snap("offer"+str(n))
		var cards:Array=host.route.offered
		var card:Dictionary=cards[0]
		for c in cards:
			if c.has("fight")== (tag=="risk"):
				card=c
				break
		print("ROAD card ",n," ",card.id," ",card.get("title","")," gold=",state.gold)
		if not _check(host.choose_card(card.id),"select "+card.id):return "choice_error"
		if n in [3,8,13]:
			if not await _reopen():return "resume_error"
		for j in 8:await process_frame
		await snap("card"+str(n))
		if card.has("fight"):
			if n==13:
				var snapshot:=FileAccess.get_file_as_bytes(path)
				for k in variants.size():
					level=k
					var out:=FileAccess.open(path,FileAccess.WRITE)
					out.store_buffer(snapshot)
					out.close()
					if not await _reopen():return "resume_error"
					seed(route_seed)
					if not await fight(n):return "battle_error"
				return "tested"
			if not await fight(n):return "loss_"+str(n) if failures==0 else "battle_error"
		else:
			var opts:Array=host.route.options(state).filter(func(o):return o.enabled)
			if not _check(not opts.is_empty(),"valid options"):return "no_options"
			var option:Dictionary=opts[0]
			for o in opts:
				if o.get("heal",0)>option.get("heal",0):option=o
			print("ROAD choice ",option.id)
			if not _check(host.choose_event(option.id),"event"):return "event_error"
		for frame in 900:
			if host.phase!="travel":break
			if frame==85:await snap("travel"+str(n))
			await process_frame
		if not _check(host.phase==("epilogue" if n==13 else "offer"),"next "+str(n)+" "+host.phase):return "advance_error"
		if n in [5,11,13]:
			if not await _reopen():return "resume_error"
	await snap("epilogue")
	if not _check(host.choose_ending("city"),"city"):return "end_error"
	for j in 12:await process_frame
	await snap("end")
	var final:=_read()
	_check(final.finished and final.road.ending=="city" and not service.can_continue(state,final),"terminal checkpoint")
	await _mount("res://scenes/main/main.tscn")
	_check(view.get_node("ContinueButton").disabled,"menu finished")
	return "city"

func _run() -> void:
	state=root.get_node("RunState")
	SAVE=load("res://scripts/core/run_save_service.gd")
	MEMORY=load("res://scripts/memory/memory_profile.gd")
	ARCHIVE=load("res://scripts/core/wizard_archive.gd")
	ENTRY=load(ENTRY_PATH)
	CODEC=load("res://scripts/core/act2_campaign_save.gd")
	SAVE.shared=SAVE.new()
	MEMORY.shared=MEMORY.new()
	ARCHIVE.shared=ARCHIVE.new()
	service=SAVE.instance()
	path="user://act2_campaign_v4_qa_%d.json" % Time.get_ticks_usec()
	service.path=path
	ARCHIVE.instance().open_profile(path+".archive")
	Engine.time_scale=1.0
	var outcome:=await road()
	print("ROAD outcome ",tag," ",outcome," checks=",checks," failures=",failures)
	_dispose_view()
	await process_frame
	# As in act2_red_sails_smoke, fixed FPS can outrun the mixer at shutdown.
	await root.get_node("SoundDirector").release_for_exit()
	OS.delay_msec(160)
	await process_frame
	for suffix in ["",".bak",".tmp",".archive",".archive.bak",".archive.tmp"]:DirAccess.remove_absolute(path+suffix)
	service.path=""
	print("Road check: %d/%d checks; %d failures" % [checks-failures,checks,failures])
	quit(0 if failures==0 else 1)
