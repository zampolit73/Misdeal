extends SceneTree
## Full development deck: early road films and real cross-batch consequences.
var player_script: GDScript
const FILM := preload("res://scripts/travel/act2_batch8_motion.gd")
const DECK := "res://scenes/dev/act2_southern_road_deck.tscn"
const WHEEL := "act2_wheel_wager"
const BREAD := "act2_bread_with_crown"
const LEDGER := "act2_grain_ledger"
const DITCH := "act2_carters_in_ditch"
const FIGHT := "act2_sack_under_canvas"
const BREAD_RULES := preload("res://scripts/event/act2_gart_bread.gd")
const RIVER := preload("res://scripts/event/act2_red_sails_rules.gd")
const RIVER_FILM := preload("res://scripts/travel/act2_batch5_motion.gd")
var checks := 0
var failures := 0

func _initialize() -> void:
	call_deferred("_run")

func _check(ok: bool, label: String) -> bool:
	checks += 1
	if not ok:
		failures += 1
		push_error("TRAVEL II early deck: " + label)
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

func _case(host: Control, profile: Dictionary, choice: String, count: int) -> void:
	if not _check(_fixture(host,count) and _offer(host,profile.id),"actual offered card"):
		return
	var before := _snapshot(host)
	var delta := 6 if choice=="wager" else (-15 if choice=="pay_for_family" else 0)
	var found := false
	for option in host.route.options(host.state):
		if option.id==choice:
			found=true
			_check(option.enabled and int(option.get("gold",0))==delta,"actual price and gate")
	_check(found,"real option")
	if not _check(host.choose_event(choice) and host.phase=="travel","committed branch opens film "+profile.id+"/"+choice):
		return
	var movie: Control=host.screen.get_child(0)
	if not _check(movie.get_script()==player_script and is_instance_valid(movie.stage) and movie.stage.get_script()==FILM,"exact film via common player"):
		return
	var stage: Node2D=movie.stage
	_check(stage.available and stage.event_id==profile.id and stage.action==choice and stage.roles==host.state.party_roles,"exact outcome and roster")
	_check(stage.profile.has("scale_reference") and stage.required_missing(profile.id).is_empty(),"calibrated profile retained")
	_check(host.state.get_event_outcome(profile.id)==choice and host.route.history.size()==before.history.size()+1 and host.route.active.is_empty(),"one committed outcome")
	_check(host.state.gold==before.gold+delta and host.route.debt==(9 if choice=="wager" else 0),"exact gold and debt")
	_check(host.route.facts.has("wheel")==(choice=="wager") and host.route.facts.size()==(1 if choice=="wager" else 0),"exact facts")
	_check(host.state.artifact_ids==before.artifacts and host.state.cards_resolved==before.cards_resolved,"no extra artifact or Act I progression")
	for role in stage.roles:
		var expected_hp: float=minf(host.state.get_hero_max_hp(role),float(before.hp[role])+(18.0 if choice=="take_ration" else 0.0))
		_check(is_equal_approx(float(host.state.hero_current_hp[role]),expected_hp),"once-only capped HP")
	_check(BREAD_RULES.story_context(host.state).family_helped==(choice=="pay_for_family"),"actual family witness")
	_check(RIVER.price(host.state,LEDGER,"check")==(5 if choice=="pay_for_family" else 14) and not host.route.facts.has("grain_proof"),"witness discount is not proof")
	var after := _snapshot(host)
	_check(not host.choose_event(choice) and _snapshot(host)==after,"cannot repeat resolver")
	_check(movie.caption==host.last_message and movie.text.text.contains(profile.title),"actual caption and title")
	movie._process(player_script.FILM.IN_END)
	_check(movie.text.text==host.last_message and _snapshot(host)==after,"result revealed without mutation")
	stage.seek(3.5)
	if profile.id==WHEEL:
		_check(stage.layer_nodes.coins.visible==(choice=="wager"),"coins only on wager")
		stage.seek(4.9)
		_check((stage.layer_nodes.wright.texture==stage.layer_frames.wright[2])==(choice=="wager"),"wheelwright works only on wager")
	else:
		_check(stage.layer_nodes.purse.visible==(choice=="pay_for_family"),"purse only for family")
		if stage.layer_nodes.purse.visible:
			_check(stage.layer_nodes.purse.position==Vector2(704,393),"purse on crate")
		stage.seek(4.9)
		_check(stage.layer_nodes.loaf.visible==(choice=="take_ration"),"loaf only for ration")
		if stage.layer_nodes.loaf.visible:
			_check(stage.layer_nodes.loaf.position==Vector2(684,398),"loaf on crate")
		_check((stage.layer_nodes.family.texture==stage.layer_frames.family[1])==(choice=="pay_for_family"),"paid bread reaches family")
	for spec in stage.profile.get("foreground_parts",[]):
		var fg: Polygon2D=stage.world.get_node_or_null(spec.name)
		_check(is_instance_valid(fg) and fg.texture==stage.plate.texture and fg.uv==fg.polygon and fg.z_index==int(spec.depth),"exact foreground retained")
	_check(_snapshot(host)==after,"seek does not mutate result")
	var emitted := [0]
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
	_check(host.route.offered.size()==2 and host.route.offered==host.route.deal(),"stable next offers")

func _prior(host: Control,id: String,choice: String) -> bool:
	if not _check(_fixture(host,1) and _offer(host,id) and host.choose_event(choice),"actual previous early event"):
		return false
	return await _finish_movie(host)

func _ledger(host: Control, choice: String) -> void:
	if not await _prior(host,BREAD,choice):
		return
	var expected := 5 if choice=="pay_for_family" else 14
	var gold: int=host.state.gold
	if not _check(_offer(host,LEDGER),"actual ledger after "+choice):
		return
	for option in host.route.options(host.state):
		if option.id=="check":
			_check(option.enabled and int(option.gold)==-expected,"real ledger price")
	_check(host.choose_event("check") and host.phase=="travel" and host.state.gold==gold-expected,"real ledger payment")
	_check(host.state.get_event_outcome(LEDGER)==RIVER.PROOF and host.route.facts.has("grain_proof") and host.route.history.size()==2,"proof only after actual ledger")
	_check(host.screen.get_child(0).stage.get_script()==RIVER_FILM,"ledger keeps exact Batch 5 film")
	await _finish_movie(host)

func _wheel_gate(host: Control, choice: String) -> void:
	if not await _prior(host,WHEEL,choice):
		return
	_check(_offer(host,DITCH),"actual ditch after "+choice)
	_check(host.screen.get_node("EventChoices/fix/Copy/Action").text == "Поставить запасное колесо", "repair accepts either source of the wheel")
	if choice=="refuse":
		_blocked(host,"fix","refusal does not unlock repair")
		return
	var gold: int=host.state.gold
	_check(host.choose_event("fix") and host.phase=="travel" and host.route.facts.has("transport") and host.state.gold==gold and host.route.history.size()==2,"actual wager unlocks free repair")
	_check(host.screen.get_child(0).stage.get_script()==RIVER_FILM,"ditch keeps exact Batch 5 film")
	await _finish_movie(host)

func _repayment(host: Control, choice: String) -> void:
	# Controlled victory fixture via actual battle death signals; natural route tested separately.
	if not await _prior(host,WHEEL,choice):
		return
	if not _check(_offer(host,FIGHT),"actual nine-gold encounter"):
		return
	var gold: int=host.state.gold
	host.start_battle()
	var battle: Control=host.battle
	if not _check(is_instance_valid(battle),"actual encounter starts"):
		return
	for actor in battle.units:
		if actor.team==1:
			actor.hp=0.0
			actor._die()
	if not _check(battle.battle_finished and host.state.last_battle_won,"controlled victory through death signals"):
		return
	battle.continue_button.pressed.emit()
	await process_frame
	await process_frame
	_check(host.phase=="offer" and host.route.debt==0 and host.state.gold==gold+(0 if choice=="wager" else 9) and host.route.history.size()==2,"actual reward repays debt exactly once")

func _run() -> void:
	player_script = load("res://scripts/dev/act2_travel_batch2_player.gd")
	var host: Control=(load(DECK) as PackedScene).instantiate()
	root.add_child(host)
	var cases := 0
	for profile in host.RUN.CATALOG.data:
		if not profile.id in [WHEEL,BREAD]:
			continue
		for branch in profile.options:
			for count in [1,2,3]:
				await _case(host,profile,branch.id,count)
				cases+=1
	_check(cases==15,"five outcomes / three party sizes")
	for choice in ["take_ration","pay_for_family","leave"]:
		await _ledger(host,choice)
	for choice in ["wager","refuse"]:
		await _wheel_gate(host,choice)
		await _repayment(host,choice)
	_check(_fixture(host,1) and _offer(host,BREAD),"family payment gate")
	host.state.gold=14
	_blocked(host,"pay_for_family","payment needs fifteen")
	host.state.gold=15
	_check(host.choose_event("pay_for_family") and host.phase=="travel" and host.state.gold==0,"exact fifteen-gold boundary")
	await _finish_movie(host)
	var rejected: Control = player_script.new()
	_check(not rejected.prepare(BREAD,["knight"],"invalid","",FILM) and rejected.stage==null,"unsupported film safely refuses")
	rejected.free()
	_check(_fixture(host,1) and _offer(host,WHEEL),"committed fallback fixture")
	var message: String=host.route.resolve_event(host.state,"wager")
	var committed := _snapshot(host)
	_check(not message.is_empty() and host.state.get_event_outcome(WHEEL)=="wager","actual committed outcome")
	host._continue_after(WHEEL,message,"invalid")
	_check(host.phase=="offer" and _snapshot(host)==committed,"fallback cannot replay resolver")
	host.free()
	await process_frame
	await root.get_node("SoundDirector").release_for_exit()
	OS.delay_msec(160)
	await process_frame
	print("TRAVEL II early deck: %d/%d checks; %d failures; %d cases" % [checks-failures,checks,failures,cases])
	quit(0 if failures==0 else 1)
