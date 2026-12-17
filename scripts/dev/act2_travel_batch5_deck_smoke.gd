extends SceneTree
## Full F6 card -> exactly one committed resolver -> environment-scaled film -> offers.
var player_script: GDScript
const FILM := preload("res://scripts/travel/act2_batch5_motion.gd")
const RED_TRAVEL := preload("res://scripts/dev/act2_red_sails_travel.gd")
const DECK := "res://scenes/dev/act2_southern_road_deck.tscn"
const LEDGER := "act2_grain_ledger"
const HEALER := "act2_river_healer"
const DITCH := "act2_carters_in_ditch"
const BREAD := "act2_bread_with_crown"
const RUTS := "act2_southern_ruts"
const OUTCOMES := {
	"check": "grain_provenance_documented",
	"wagons": "wagons_hired",
	"fund": "infirmary_supplied",
}
const COSTS := {"check": 14, "wagons": 12, "treat": 10, "fund": 10, "hire": 10}
var checks := 0
var failures := 0

func _initialize() -> void:
	call_deferred("_run")

func _check(ok: bool, label: String) -> bool:
	checks += 1
	if not ok:
		failures += 1
		push_error("TRAVEL II river deck: " + label)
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

func _wheel(host: Control) -> bool:
	if not _check(_offer(host,RUTS) and host.choose_event("wheel"),"resolve actual earlier #1 wheel"):
		return false
	if not _check(host.phase=="travel" and host.route.facts.has("wheel") and host.state.get_event_outcome(RUTS)=="wheel","wheel comes from #1 only"):
		return false
	host.screen.get_child(0)._finish()
	await process_frame
	await process_frame
	return _check(host.phase=="offer","previous wheel film returns to offers")

func _witness(host: Control) -> bool:
	if not _check(_offer(host,BREAD) and host.choose_event("pay_for_family") and host.phase=="travel" and host.state.get_event_outcome(BREAD)=="pay_for_family" and host.state.gold==25,"actual #6 payment earns witness and costs 15"):
		return false
	host.screen.get_child(0)._finish()
	await process_frame
	await process_frame
	return _check(host.phase=="offer","previous family film returns to offers")

func _case(host: Control, profile: Dictionary, choice: String, count: int, witness: bool) -> void:
	if not _check(_fixture(host,count),"actual deck fixture"):
		return
	if choice=="fix" and not await _wheel(host):
		return
	if witness and not await _witness(host):
		return
	if choice=="treat" and count==3:
		# One hero has only seven missing HP; the actual resolver must clamp.
		host.state.change_hero_hp(host.state.party_roles[0],23)
	if not _check(_offer(host,profile.id),"choose actual offered card"):
		return
	var before := _snapshot(host)
	var outcome: String = OUTCOMES.get(choice,choice)
	var expected_cost: int = 5 if witness else COSTS.get(choice,0)
	for option in host.route.options(host.state):
		if option.id==choice:
			_check(option.enabled and int(option.get("gold",0))==-expected_cost,"actual option price and gate")
	if not _check(host.choose_event(choice) and host.phase=="travel","committed branch opens film: "+profile.id+"/"+choice):
		return
	var movie: Control = host.screen.get_child(0)
	if not _check(movie.get_script()==player_script and is_instance_valid(movie.stage) and movie.stage.get_script()==FILM,"new layered film, not old RED_TRAVEL"):
		return
	var stage: Node2D = movie.stage
	_check(stage.available and stage.event_id==profile.id and stage.action==outcome and stage.roles==host.state.party_roles,"exact normalized outcome and real roster")
	_check(stage.profile.has("scale_reference"),"environment-calibrated profile unchanged")
	_check(host.state.get_event_outcome(profile.id)==outcome and host.route.history.size()==before.history.size()+1 and host.route.active.is_empty(),"one committed result")
	_check(host.state.gold==before.gold-expected_cost,"exact resolved cost")
	_check(host.state.artifact_ids==before.artifacts and host.route.debt==before.debt,"no extra artifact or debt")
	_check(host.route.facts.has("grain_proof")==(choice=="check"),"proof only from check")
	_check(host.route.facts.has("transport")==(choice in ["wagons","fix","hire"]),"transport only from real transport choice")
	_check(host.route.facts.has("infirmary_supplied")==(choice=="fund"),"infirmary only from fund")
	_check(host.route.facts.has("wheel")==(choice=="fix"),"wheel prerequisite retained")
	for role in host.state.party_roles:
		var healed := minf(host.state.get_hero_max_hp(role),float(before.hp[role])+22.0) if choice=="treat" else float(before.hp[role])
		_check(is_equal_approx(float(host.state.hero_current_hp[role]),healed),"exact capped heal")
	var after := _snapshot(host)
	_check(not host.choose_event(choice) and _snapshot(host)==after,"cannot repeat resolver during film")
	_check(movie.caption==host.last_message and movie.text.text.contains(profile.title),"real result caption and opening title")
	movie._process(player_script.FILM.IN_END)
	_check(movie.text.text==host.last_message and _snapshot(host)==after,"presentation reveals result without mutation")
	stage.seek(4.8)
	match profile.id:
		LEDGER:
			_check(stage.layer_nodes.parchment.visible==(choice=="check"),"parchment only on proof")
			_check(stage.layer_nodes.porter.texture==stage.layer_frames.porter[1] if choice=="wagons" else stage.layer_nodes.porter.texture!=stage.layer_frames.porter[1],"contract only on hire wagons")
			var desk: Polygon2D = stage.world.get_node_or_null("DeskForeground")
			_check(is_instance_valid(desk) and desk.texture==stage.plate.texture and desk.uv==desk.polygon,"exact desk foreground retained")
		HEALER:
			_check(stage.layer_nodes.bandages.visible==(choice=="treat"),"bandages only on treatment")
			_check(stage.layer_nodes.supplies.visible==(choice=="fund"),"supplies only on fund")
		DITCH:
			_check(stage.layer_nodes.wheel.visible==(choice=="fix"),"earlier wheel shown only on repair")
			_check((stage.layer_nodes.driver.texture==stage.layer_frames.driver[1])==(choice=="hire"),"driver hired pose only on hire")
	var emitted := [0]
	movie.finished.connect(func(): emitted[0]+=1)
	if count==2:
		movie._process(player_script.FILM.FILM_END)
	else:
		movie.find_child("Continue",true,false).pressed.emit()
	movie._finish()
	_check(emitted[0]==1 and movie.completed,"skip / timeout emits once")
	await process_frame
	await process_frame
	_check(host.phase=="offer" and _snapshot(host)==after,"next offer preserves actual outcome")
	_check(host.route.offered.size()==2 and host.route.offered==host.route.deal(),"stable next offers")

func _run() -> void:
	player_script = load("res://scripts/dev/act2_travel_batch2_player.gd")
	var host: Control = (load(DECK) as PackedScene).instantiate()
	root.add_child(host)
	var cases := 0
	for profile in host.RUN.CATALOG.data:
		if not profile.id in [LEDGER,HEALER,DITCH]:
			continue
		for branch in profile.options:
			for count in [1,2,3]:
				await _case(host,profile,branch.id,count,false)
				cases += 1
				if branch.id=="check":
					await _case(host,profile,branch.id,count,true)
					cases += 1
	_check(cases==30,"nine outcomes / three sizes plus three discounted checks")
	_check(_fixture(host,1) and _offer(host,LEDGER),"normal ledger price gate")
	host.state.gold=13
	_blocked(host,"check","without witness cannot pay 13")
	host.state.gold=11
	_blocked(host,"wagons","cannot hire wagons with 11")
	_check(_fixture(host,1),"discount fixture")
	_check(await _witness(host),"actual family witness")
	_check(_offer(host,LEDGER),"discount gate fixture")
	host.state.gold=4
	_blocked(host,"check","witness still needs five")
	host.state.gold=5
	_check(host.choose_event("check") and host.phase=="travel" and host.state.gold==0 and host.state.get_event_outcome(LEDGER)==OUTCOMES.check,"exact five-gold discounted payment starts film")
	host.screen.get_child(0)._finish()
	await process_frame
	await process_frame
	_check(_fixture(host,1) and _offer(host,HEALER),"healer gates")
	host.state.gold=9
	_blocked(host,"treat","cannot treat with nine")
	_blocked(host,"fund","cannot fund with nine")
	host.state.gold = 10
	host.state.change_hero_hp("knight", 30.0)
	host._show_card()
	await process_frame
	var row: Control = host.screen.get_node("EventChoices")
	_check(row.get_node("treat").disabled and row.get_node("treat/Copy/Availability").text.contains("не требуется"), "full health explains disabled treatment")
	_check(not row.get_node("fund").disabled and row.get_node("leave").has_focus(), "donation remains optional")
	_blocked(host, "treat", "no charge for zero healing")
	if host.phase != "card":
		return
	host.state.change_hero_hp("knight", -0.5)
	host._show_card()
	_check(host.screen.get_node("EventChoices/treat/Copy/Effect0").text == "+0.5 HP отряду", "fractional wound preview")
	_check(host.choose_event("treat") and host.state.gold == 0 and host.state.get_hero_current_hp("knight") == host.state.get_hero_max_hp("knight"), "exact payment for a real wound")
	_check(_fixture(host,3) and _offer(host,LEDGER), "previous transport setup")
	_check(host.choose_event("wagons") and host.route.facts.has("transport"), "wagons secured at ledger")
	host.screen.get_child(0)._finish()
	await process_frame
	await process_frame
	_check(_offer(host,DITCH), "ditch after wagons")
	var hire: Button = host.screen.get_node("EventChoices/hire")
	_check(hire.disabled and hire.get_node("Copy/Availability").text == "Транспорт уже есть", "duplicate transport explained")
	_blocked(host,"hire","transport cannot be purchased twice at ditch")
	for favors in [false,true]:
		host._show_start()
		_check(host.start_review(1,713,favors), "carter price setup")
		host.route.facts["carter_helped"] = true
		var price := 6 if favors else 10
		host.state.gold = price
		_check(_offer(host,DITCH), "ditch after prior help")
		_check(host.screen.get_node("EventChoices/hire/Copy/Cost").text == "−%d золота · останется 0" % price, "carter displayed price")
		_check(host.choose_event("hire") and host.state.gold == 0 and host.route.facts.has("transport"), "carter exact price")
		host.screen.get_child(0)._finish()
		await process_frame
		await process_frame
	_check(_fixture(host,1) and _offer(host,DITCH),"ditch gates")
	_blocked(host,"fix","without #1 wheel cannot repair")
	host.state.gold=9
	_blocked(host,"hire","cannot hire with nine")
	var rejected: Control = player_script.new()
	_check(not rejected.prepare(LEDGER,["knight"],"invalid","",FILM) and rejected.stage==null,"unsupported movie safely refuses")
	rejected.free()
	# Actual committed outcomes still continue if no new film supports presentation.
	var message: String=host.route.resolve_event(host.state,"pass")
	_check(not message.is_empty() and host.state.get_event_outcome(DITCH)=="pass","committed ditch fallback")
	var committed := _snapshot(host)
	host._continue_after(DITCH,message,"invalid")
	_check(host.phase=="offer" and _snapshot(host)==committed,"non-river fallback continues without replay")
	_check(_fixture(host,1) and _offer(host,LEDGER),"river fallback fixture")
	message=host.route.resolve_event(host.state,"leave")
	_check(not message.is_empty() and host.state.get_event_outcome(LEDGER)=="leave","actual committed river fallback")
	committed=_snapshot(host)
	host._continue_after(LEDGER,message,"invalid")
	_check(host.phase=="travel" and host.screen.get_child(0).get_script()==RED_TRAVEL,"old red transition remains fallback")
	host.screen.get_child(0)._finish()
	await process_frame
	await process_frame
	_check(host.phase=="offer" and _snapshot(host)==committed,"old red fallback preserves result")
	host.free()
	await process_frame
	await root.get_node("SoundDirector").release_for_exit()
	OS.delay_msec(160)
	await process_frame
	print("TRAVEL II river deck: %d/%d checks; %d failures; %d cases" % [checks-failures,checks,failures,cases])
	quit(0 if failures==0 else 1)
