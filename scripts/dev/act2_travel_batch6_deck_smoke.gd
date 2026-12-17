extends SceneTree
## Full deck, real event options, and controlled #29 battle-result boundary fixtures.
var player_script: GDScript
const FILM := preload("res://scripts/travel/act2_batch6_motion.gd")
const RED_BATTLE := "res://scripts/dev/act2_red_sails_battle.gd"
const DECK := "res://scenes/dev/act2_southern_road_deck.tscn"
const FLAG := "act2_white_flag"
const YARD := "act2_detainee_yard"
const TOLL := "act2_price_of_protection"
const RUTS := "act2_southern_ruts"
const DEBT := "act2_debt_board"
const RECEIPT := "act2_false_receipt"
const COSTS := {"rent":9,"ransom":10,"pay":7}
var checks := 0
var failures := 0

func _initialize() -> void:
	call_deferred("_run")

func _check(ok: bool, label: String) -> bool:
	checks += 1
	if not ok:
		failures += 1
		push_error("TRAVEL II city deck: " + label)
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
		host.state.change_hero_hp(role, -30)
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

func _receipt(host: Control, recovered: bool) -> bool:
	# Controlled objective boundary fixture. Spawn the actual battle and let
	# real death signals set the book outcome; do not claim a natural victory.
	if not _check(_offer(host,RECEIPT),"choose actual receipt encounter"):
		return false
	host.start_battle()
	var battle: Control=host.battle
	if not _check(is_instance_valid(battle) and battle.get_script().resource_path==RED_BATTLE and is_instance_valid(battle.toll_leader),"native receipt objective present"):
		return false
	var ring: Line2D = battle.book_ring
	_check(ring.visible and ring.get_parent() == battle.toll_leader and battle.toll_leader.display_name == "Главарь с книгой", "marked leader during deployment")
	var full := ring.points.size()
	battle.combat_elapsed = 4.5
	battle._update_book_ring()
	_check(ring.visible and ring.points.size() < full and ring.points.size() > 2, "book ring follows the combat clock")
	battle.combat_elapsed=8.99 if recovered else 9.0
	battle._update_book_ring()
	_check(ring.visible == recovered and not battle.book_recovered, "deadline hides the cue without granting the book")
	_check(battle._objective_seconds(0.01) == "0,1" and battle._objective_seconds(0.0) == "0,0", "no premature zero")
	var gold: int=host.state.gold
	for actor in battle.units:
		if actor.team==1:
			actor.hp=0.0
			actor._die()
	if not _check(battle.battle_finished and host.state.last_battle_won and battle.book_recovered==recovered,"actual objective death signal respects time boundary"):
		return false
	_check(not ring.visible, "marker cleared on finish")
	battle.continue_button.pressed.emit()
	await process_frame
	await process_frame
	_check(host.state.get_event_outcome(RECEIPT)==("book_recovered" if recovered else "book_lost") and host.route.facts.has("toll_book")==recovered,"authoritative battle result committed")
	_check(host.state.gold==gold+9 and host.route.history.size()==1,"actual victory reward once")
	return await _finish_movie(host)

func _case(host: Control, profile: Dictionary, choice: String, count: int) -> void:
	if not _check(_fixture(host,count),"actual deck fixture"):
		return
	match choice:
		"back_way":
			if not await _prior_event(host,RUTS,"guide","guide"):
				return
		"list":
			if not await _prior_event(host,DEBT,"list","debt_list"):
				return
		"book":
			if not await _receipt(host,true):
				return
	if not _check(_offer(host,profile.id),"choose actual offered card"):
		return
	if choice == "back_way":
		await process_frame
		var row: Node = host.screen.get_node("EventChoices")
		_check(row.get_node("back_way").has_focus() and not row.get_node("ransom").disabled, "guide defaults to free release and preserves paid choice")
	var before := _snapshot(host)
	var expected_cost: int=COSTS.get(choice,0)
	for option in host.route.options(host.state):
		if option.id==choice:
			_check(option.enabled and int(option.get("gold",0))==-expected_cost,"actual price and gate")
	if not _check(host.choose_event(choice) and host.phase=="travel","committed branch opens film "+profile.id+"/"+choice):
		return
	var movie: Control=host.screen.get_child(0)
	if not _check(movie.get_script()==player_script and is_instance_valid(movie.stage) and movie.stage.get_script()==FILM,"exact city film via common player"):
		return
	var stage: Node2D=movie.stage
	_check(stage.available and stage.event_id==profile.id and stage.action==choice and stage.roles==host.state.party_roles,"exact outcome and real roster")
	_check(stage.profile.has("scale_reference"),"calibrated profile retained")
	_check(host.state.get_event_outcome(profile.id)==choice and host.route.history.size()==before.history.size()+1 and host.route.active.is_empty(),"one committed outcome")
	_check(host.state.gold==before.gold-expected_cost and host.state.hero_current_hp==before.hp,"exact cost, no extra healing")
	_check(host.state.artifact_ids==before.artifacts and host.route.debt==before.debt,"no extra artifact/debt")
	for key in ["carters_safe","transport","family_released","toll_disputed","guide","toll_book","debt_list"]:
		var expected: bool=before.facts.has(key)
		for option in profile.options:
			if option.id==choice and key in option.get("flags",[]):
				expected=true
		_check(host.route.facts.has(key)==expected,"exact flag "+key)
	var after:=_snapshot(host)
	_check(not host.choose_event(choice) and _snapshot(host)==after,"cannot repeat resolve during film")
	_check(movie.caption==host.last_message and movie.text.text.contains(profile.title),"actual caption and title")
	movie._process(player_script.FILM.IN_END)
	_check(movie.text.text==host.last_message and _snapshot(host)==after,"result revealed, no mutation")
	stage.seek(4.0)
	_check(stage.layer_nodes.purse.visible==(choice in ["rent","ransom","pay"]),"purse only on payment")
	stage.seek(4.8)
	match profile.id:
		FLAG:
			_check(stage.layer_nodes.cart.visible==(choice=="rent"),"cart only on rent")
			_check((stage.layer_nodes.patient.texture==stage.layer_frames.patient[1])==(choice=="escort"),"patient supported on escort")
		YARD:
			_check((stage.layer_nodes.family.texture==stage.layer_frames.family[1])==(choice in ["ransom","back_way"]),"family only freed on release")
		TOLL:
			_check(stage.layer_nodes.book.visible==(choice=="book"),"book only from recovered objective")
			_check(stage.layer_nodes.list.visible==(choice=="list"),"list only from previous copy")
	for spec in stage.profile.get("foreground_parts",[]):
		var fg: Polygon2D=stage.world.get_node_or_null(spec.name)
		_check(is_instance_valid(fg) and fg.texture==stage.plate.texture and fg.uv==fg.polygon,"exact foreground retained")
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
		if not profile.id in [FLAG,YARD,TOLL]:
			continue
		for branch in profile.options:
			for count in [1,2,3]:
				await _case(host,profile,branch.id,count)
				cases+=1
	_check(cases==27,"nine outcomes / three party sizes")
	_check(_fixture(host,1) and _offer(host,YARD),"yard gates")
	_blocked(host,"back_way","no guide")
	host.state.gold=9
	_blocked(host,"ransom","ransom needs ten")
	host.state.gold = 10
	_check(host.choose_event("ransom") and host.state.gold == 0 and host.route.facts.has("family_released"), "exact ransom frees family")
	await _finish_movie(host)
	_check(_fixture(host, 3), "no gold with guide")
	if await _prior_event(host, "act2_no_banners_fire", "hire", "guide"):
		host.state.gold = 0
		_check(_offer(host, YARD), "yard after campfire")
		await process_frame
		_check(host.screen.get_node("EventChoices/back_way").has_focus(), "campfire guide works at zero gold")
		_check(host.choose_event("back_way") and host.state.gold == 0 and host.route.facts.has("family_released"), "free release at zero gold")
		await _finish_movie(host)
	_check(_fixture(host,1) and _offer(host,FLAG),"rent gate")
	host.state.gold=8
	_blocked(host,"rent","rent needs nine")
	_check(_fixture(host,1) and _offer(host,TOLL),"toll gates")
	_blocked(host,"book","no unearned book")
	_blocked(host,"list","no unearned list")
	host.state.gold=6
	_blocked(host,"pay","pay needs seven")
	host.state.gold=7
	_check(host.choose_event("pay") and host.phase=="travel" and host.state.gold==0,"exact seven-gold boundary")
	await _finish_movie(host)
	_check(_fixture(host,3),"previously hired guide")
	if await _prior_event(host,"act2_no_banners_fire","hire","guide"):
		_check(_offer(host,TOLL),"toll after campfire")
		var pay: Button = host.screen.get_node("EventChoices/pay")
		_check(pay.disabled and pay.get_node("Copy/Availability").text == "Проводник уже есть", "duplicate hire explained")
		_blocked(host,"pay","guide cannot be bought twice")
		_check(host.choose_event("pass") and host.route.facts.has("guide"), "leaving retains guide")
		await _finish_movie(host)
	_check(_fixture(host,1),"lost objective fixture")
	if await _receipt(host,false):
		_check(_offer(host,TOLL),"toll after book lost")
		_blocked(host,"book","actual book lost blocks option")
		_check(host.choose_event("pass") and host.phase=="travel","pass still available after objective loss")
		await _finish_movie(host)
	var rejected: Control = player_script.new()
	_check(not rejected.prepare(YARD,["knight"],"invalid","",FILM) and rejected.stage==null,"unsupported film safely refuses")
	rejected.free()
	_check(_fixture(host,1) and _offer(host,YARD),"committed fallback fixture")
	var message: String=host.route.resolve_event(host.state,"pass")
	var committed:=_snapshot(host)
	_check(not message.is_empty() and host.state.get_event_outcome(YARD)=="pass","actual committed outcome")
	host._continue_after(YARD,message,"invalid")
	_check(host.phase=="offer" and _snapshot(host)==committed,"fallback cannot replay resolver")
	host.free()
	await process_frame
	await root.get_node("SoundDirector").release_for_exit()
	OS.delay_msec(160)
	await process_frame
	print("TRAVEL II city deck: %d/%d checks; %d failures; %d cases" % [checks-failures,checks,failures,cases])
	quit(0 if failures==0 else 1)
