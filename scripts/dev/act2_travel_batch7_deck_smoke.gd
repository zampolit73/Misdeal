extends SceneTree
## Full development deck: actual options, exact gate films, committed state preserved.
var player_script: GDScript
const FILM := preload("res://scripts/travel/act2_batch7_motion.gd")
const DECK := "res://scenes/dev/act2_southern_road_deck.tscn"
const WAGON := "act2_two_wagon_seats"
const LODGING := "act2_last_lodging"
const BRIDGE := "act2_rope_under_bridge"
const GART := "act2_gart_last_offer"
const TOOLS := "act2_marked_contractor"
const IRON := "act2_horseshoe_on_door"
const COSTS := {"rest":7,"help":5,"repair":9,"evacuate":8}
var checks := 0
var failures := 0

func _initialize() -> void:
	call_deferred("_run")

func _check(ok: bool, label: String) -> bool:
	checks += 1
	if not ok:
		failures += 1
		push_error("TRAVEL II gate deck: " + label)
	return ok

func _offer(host: Control, id: String) -> bool:
	for data in host.RUN.CATALOG.data:
		if data.id == id:
			host.route.offered.assign([data])
			return host.choose_card(id)
	return false

func _snapshot(host: Control) -> Dictionary:
	return {
		"gold": host.state.gold,
		"hp": host.state.hero_current_hp.duplicate(true),
		"party": host.state.party_roles.duplicate(),
		"artifacts": host.state.artifact_ids.duplicate(),
		"outcomes": host.state.event_outcomes.duplicate(true),
		"facts": host.route.facts.duplicate(true),
		"history": host.route.history.duplicate(true),
		"debt": host.route.debt,
		"cards_resolved": host.state.cards_resolved
	}

func _blocked(host: Control, id: String, label: String) -> void:
	var before := _snapshot(host)
	_check(not host.choose_event(id) and host.phase=="card" and _snapshot(host)==before, label)

func _fixture(host: Control, count: int) -> bool:
	host._show_start()
	var ok: bool = host.start_review(count, 713)
	host.state.gold = 40
	for role in host.state.party_roles:
		host.state.change_hero_hp(role, -10 if role == host.state.party_roles[0] else -30)
	return ok

func _finish_movie(host: Control) -> bool:
	if not _check(host.phase=="travel","previous resolver opens travel"):
		return false
	host.screen.get_child(0)._finish()
	await process_frame
	await process_frame
	return _check(host.phase=="offer","prior film returns to offers")

func _prior_event(host: Control, id: String, choice: String, fact: String) -> bool:
	if not _check(_offer(host,id) and host.choose_event(choice),"actual previous event"):
		return false
	_check(host.route.facts.has(fact) and host.state.get_event_outcome(id)==choice,"previous fact earned by resolver")
	return await _finish_movie(host)

func _case(host: Control, profile: Dictionary, choice: String, count: int, supplies := false) -> void:
	if not _check(_fixture(host,count),"actual deck fixture"):
		return
	if choice=="crew":
		if supplies:
			if not await _prior_event(host,IRON,"iron","repair_iron"):
				return
		if not await _prior_event(host,TOOLS,"supplies" if supplies else "tools","road_crew"):
			return
		_check(host.state.gold==(40 if supplies else 32),"actual contractor cost")
	if not _check(_offer(host,profile.id),"choose actual offered card"):
		return
	var before := _snapshot(host)
	var expected_cost: int=COSTS.get(choice,0)
	var option_found := false
	for option in host.route.options(host.state):
		if option.id==choice:
			option_found=true
			_check(option.enabled and int(option.get("gold",0))==-expected_cost,"actual price and gate")
	_check(option_found,"real enabled option")
	if not _check(host.choose_event(choice) and host.phase=="travel","committed branch opens film "+profile.id+"/"+choice):
		return
	var movie: Control=host.screen.get_child(0)
	if not _check(movie.get_script()==player_script and is_instance_valid(movie.stage) and movie.stage.get_script()==FILM,"exact gate film via common player"):
		return
	var stage: Node2D=movie.stage
	_check(stage.available and stage.event_id==profile.id and stage.action==choice and stage.roles==host.state.party_roles,"exact outcome and real roster")
	_check(stage.profile.has("scale_reference") and stage.required_missing(profile.id).is_empty(),"calibrated profile retained")
	_check(host.state.get_event_outcome(profile.id)==choice and host.route.history.size()==before.history.size()+1 and host.route.active.is_empty(),"one committed outcome")
	_check(host.state.gold==before.gold-expected_cost,"exact cost")
	for role in stage.roles:
		var expected_hp: float=minf(host.state.get_hero_max_hp(role),float(before.hp[role])+(24.0 if choice=="rest" else 0.0))
		_check(is_equal_approx(float(host.state.hero_current_hp[role]),expected_hp),"once-only capped HP")
	_check(host.state.artifact_ids==before.artifacts and host.route.debt==before.debt,"no extra artifact/debt")
	var expected_facts: Dictionary=before.facts.duplicate(true)
	for option in profile.options:
		if option.id==choice:
			for flag in option.get("flags",[]):
				expected_facts[flag]=true
	_check(host.route.facts==expected_facts,"exact facts")
	var after:=_snapshot(host)
	_check(not host.choose_event(choice) and _snapshot(host)==after,"cannot repeat resolve during film")
	_check(movie.caption==host.last_message and movie.text.text.contains(profile.title),"actual caption and title")
	movie._process(player_script.FILM.IN_END)
	_check(movie.text.text==host.last_message and _snapshot(host)==after,"result revealed, no mutation")
	stage.seek(3.5)
	if profile.id in [LODGING,BRIDGE,GART]:
		_check(stage.layer_nodes.purse.visible==(choice in COSTS),"purse only on payment")
	stage.seek(5.3)
	match profile.id:
		WAGON:
			for passenger in ["carters","witnesses"]:
				_check((stage.layer_nodes[passenger].texture==stage.layer_frames[passenger][2])==(choice==passenger),"only chosen passengers board")
		LODGING:
			_check(stage.rest_poses.size()==(stage.roles.size() if choice=="rest" else 0),"living poses only for rest")
			for role in stage.roles:
				_check((stage.current_frame[role].clip=="kneel")==(choice=="rest"),"paid living rest")
			stage.seek(6.2)
			_check(stage.layer_nodes.family.visible==(choice!="help"),"family enters only on help")
		BRIDGE:
			_check(stage.layer_nodes.crew.visible==(choice=="crew"),"crew only from actual earlier flag")
			_check(stage.layer_nodes.plank.visible==(choice in ["crew","repair"]),"repair material only on repair")
		GART:
			_check(stage.layer_nodes.cart.visible==(choice=="evacuate"),"evacuation cart only on evacuation")
			if choice=="evacuate":
				_check(not stage.npc_shadows.carters.visible and stage.layer_nodes.carters.z_index<stage.layer_nodes.cart.z_index,"seated carters occluded by cart")
			else:
				stage.seek(FILM.OUT_START)
				var feet: Dictionary=stage.party_feet.duplicate(true)
				stage.seek(8.4)
				_check(stage.party_feet==feet,"stay route remains near carters")
				for role in stage.roles:
					_check(stage.current_frame[role].clip=="idle","stay does not walk away")
	for spec in stage.profile.get("foreground_parts",[]):
		var fg: Polygon2D=stage.world.get_node_or_null(spec.name)
		_check(is_instance_valid(fg) and fg.texture==stage.plate.texture and fg.uv==fg.polygon and fg.z_index==int(spec.depth),"exact foreground retained")
	_check(_snapshot(host)==after,"seek does not mutate committed result")
	var emitted:=[0]
	movie.finished.connect(func(): emitted[0]+=1)
	if count==2:
		movie._process(player_script.FILM.FILM_END)
	else:
		movie.find_child("Continue",true,false).pressed.emit()
	movie._finish()
	_check(emitted[0]==1 and movie.completed,"skip or timeout emits once")
	await process_frame
	await process_frame
	_check(host.phase=="offer" and _snapshot(host)==after,"next offer preserves outcome")
	_check(host.route.offered.size()==2 and host.route.offered==host.route.deal(),"stable offers")

func _run() -> void:
	player_script = load("res://scripts/dev/act2_travel_batch2_player.gd")
	var host: Control=(load(DECK) as PackedScene).instantiate()
	root.add_child(host)
	var cases:=0
	for profile in host.RUN.CATALOG.data:
		if not profile.id in [WAGON,LODGING,BRIDGE,GART]:
			continue
		for branch in profile.options:
			for count in [1,2,3]:
				await _case(host,profile,branch.id,count)
				cases+=1
		if profile.id==BRIDGE:
			await _case(host,profile,"crew",3,true)
			cases+=1
	_check(cases==31,"ten outcomes / three sizes plus alternate crew prerequisite")
	_check(_fixture(host,1) and _offer(host,BRIDGE),"bridge gates")
	_blocked(host,"crew","no road crew fact")
	host.state.gold=8
	_blocked(host,"repair","repair needs nine")
	host.state.gold=9
	_check(host.choose_event("repair") and host.phase=="travel" and host.state.gold==0,"exact nine-gold boundary")
	await _finish_movie(host)
	for spec in [[LODGING,"rest",7],[LODGING,"help",5],[GART,"evacuate",8]]:
		_check(_fixture(host,1) and _offer(host,spec[0]),"payment gate "+spec[1])
		host.state.gold=spec[2]-1
		_blocked(host,spec[1],"insufficient gold")
		host.state.gold=spec[2]
		_check(host.choose_event(spec[1]) and host.phase=="travel" and host.state.gold==0,"exact gold boundary "+spec[1])
		await _finish_movie(host)
	for prior in ["transport", "carters_safe", "both"]:
		_check(_fixture(host, 3), "evacuation history " + prior)
		if prior != "transport":
			await _prior_event(host, WAGON, "carters", "carters_safe")
		if prior != "carters_safe":
			await _prior_event(host, "act2_carters_in_ditch", "hire", "transport")
		_check(_offer(host, GART), "Gart after previous services")
		var row: Control = host.screen.get_node("EventChoices")
		var paid: Button = row.get_node("evacuate")
		var gold: int = host.state.gold
		if prior == "both":
			await process_frame
			_check(paid.disabled and paid.get_node("Copy/Availability").text == "Эвакуация не требуется" and row.get_node("stay").has_focus(), "no empty payment, free choice focused")
			_blocked(host, "evacuate", "duplicate evacuation blocked in resolver")
			_check(host.choose_event("stay") and host.state.gold == gold and host.route.facts.has("stand_with_carters"), "stay still completes event")
		else:
			var label := "Оплатить вывоз раненых" if prior == "transport" else "Нанять подводы"
			_check(not paid.disabled and paid.get_node("Copy/Action").text == label, "only missing benefit advertised")
			_check(host.choose_event("evacuate") and host.state.gold == gold - 8 and host.route.facts.has("carters_safe") and host.route.facts.has("transport"), "only missing benefit added")
			_check(host.last_message.begins_with("Раненые вывезены" if prior == "transport" else "Подводы наняты"), "accurate caption")
			var stage: Node2D = host.screen.get_child(0).stage
			for t in [0.0, 3.8, 5.5, 8.0]:
				stage.seek(t)
				_check(stage.layer_nodes.carters.visible == (prior == "transport"), "only board carters still needing rescue")
				if prior == "carters_safe":
					_check(not stage.npc_shadows.carters.visible, "no orphaned passenger shadow")
				if t >= 5.5:
					_check(stage.layer_nodes.cart.visible, "paid cart still arrives")
		await _finish_movie(host)
	var rejected: Control = player_script.new()
	_check(not rejected.prepare(BRIDGE,["knight"],"invalid","",FILM) and rejected.stage==null,"unsupported film safely refuses")
	rejected.free()
	_check(_fixture(host,1) and _offer(host,BRIDGE),"committed fallback fixture")
	var message: String=host.route.resolve_event(host.state,"path")
	var committed:=_snapshot(host)
	_check(not message.is_empty() and host.state.get_event_outcome(BRIDGE)=="path","actual committed outcome")
	host._continue_after(BRIDGE,message,"invalid")
	_check(host.phase=="offer" and _snapshot(host)==committed,"fallback cannot replay resolver")
	host.free()
	await process_frame
	await root.get_node("SoundDirector").release_for_exit()
	OS.delay_msec(160)
	await process_frame
	print("TRAVEL II gate deck: %d/%d checks; %d failures; %d cases" % [checks-failures,checks,failures,cases])
	quit(0 if failures==0 else 1)
