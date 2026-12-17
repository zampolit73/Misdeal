extends SceneTree
## Actual full F6 card -> committed resolver -> corrected film -> next offer.
const MARKET := preload("res://scripts/travel/act2_batch4_motion.gd")
const EVENT_IDS := ["act2_debt_board", "act2_marked_contractor", "act2_salt_for_flour"]
const DECK := "res://scenes/dev/act2_southern_road_deck.tscn"
var checks := 0
var failures := 0

func _initialize() -> void:
	call_deferred("_run")

func _check(ok: bool, label: String) -> bool:
	checks += 1
	if not ok:
		failures += 1
		push_error("TRAVEL II market deck: " + label)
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

func _check_market_copy(host: Control) -> void:
	for roles in [["mage"], ["ranger", "mage"], ["knight"], ["knight", "mage"]]:
		host._show_start()
		_check(host.start_review(1, 713, false, roles[0]), "market party")
		if roles.size() > 1:
			_check(host.state.recruit_companion(roles[1], "QA"), "second hero")
		host.route.facts["mill_repaired"] = true
		host.state.gold = 18
		_check(_offer(host, "act2_salt_for_flour"), "market preview")
		var row: Control = host.screen.get_node("EventChoices")
		var gear: Button = row.get_node("gear")
		var copy: String = gear.accessibility_description
		_check(row.get_node("food/Copy/Cost").text == "−6 золота · останется 12", "review-only discount stays off")
		_check(not gear.disabled and gear.get_node("Copy/Cost").text.ends_with("останется 0"), "exact payment remains possible")
		_check(gear.get_node("Copy/Action").text.to_upper().contains(host.state.get_artifact("shieldbond").title), "actual relic named before purchase")
		_check(copy.contains("12%") and copy.contains("150"), "cover rules remain readable")
		_check(copy.contains("Нет Рыцаря") == (not "knight" in roles), "absent Knight warning")
		_check(copy.contains("Некого прикрывать") == (roles == ["knight"]), "solo Knight warning")
		_check(host.state.artifact_ids.is_empty() and host.state.gold == 18, "inspection is free")
		host.state.add_artifact("shieldbond")
		host.state.gold = 0
		host._show_card()
		gear = host.screen.get_node("EventChoices/gear")
		_check(gear.disabled and gear.accessibility_description.contains("уже есть"), "duplicate is visibly blocked")
		_blocked(host, "gear", "no duplicate payment")

func _run() -> void:
	# Load after autoloads are ready so the film can access SoundDirector.
	var player_script: GDScript = load("res://scripts/dev/act2_travel_batch2_player.gd")
	var host: Control = (load(DECK) as PackedScene).instantiate()
	root.add_child(host)
	var cases := 0
	for profile in host.RUN.CATALOG.data:
		if not EVENT_IDS.has(profile.id):
			continue
		for branch in profile.options:
			for count in [1, 2, 3]:
				cases += 1
				host._show_start()
				_check(host.start_review(count,713),"isolated actual deck")
				for role in host.state.party_roles:
					host.state.change_hero_hp(role,-30)
				if branch.id=="supplies":
					_check(_offer(host,"act2_horseshoe_on_door") and host.choose_event("iron"),"real prior #9 iron choice")
					if not _check(host.phase=="travel" and host.route.facts.has("repair_iron") and host.state.get_event_outcome("act2_horseshoe_on_door")=="iron","actual smith resolve earned iron"):
						continue
					host.screen.get_child(0)._finish()
					await process_frame
					await process_frame
					_check(host.phase=="offer","previous film returns to offers")
				_check(_offer(host,profile.id),"select actual offered card")
				var before := _snapshot(host)
				if not _check(host.choose_event(branch.id) and host.phase=="travel","resolved event starts travel: "+profile.id+"/"+branch.id):
					continue
				var movie: Control = host.screen.get_child(0)
				if not _check(movie.get_script()==player_script and is_instance_valid(movie.stage) and movie.stage.get_script()==MARKET,"uses corrected layered candidate"):
					continue
				_check(movie.stage.available and movie.stage.event_id==profile.id and movie.stage.action==branch.id and movie.stage.roles==host.state.party_roles,"exact resolved outcome and roster")
				_check(movie.stage.profile.has("scale_reference"),"environment-calibrated profile retained")
				_check(host.state.get_event_outcome(profile.id)==branch.id and host.route.history.size()==before.history.size()+1 and host.route.active.is_empty(),"one committed result")
				_check(host.state.gold==before.gold+int(branch.get("gold",0)),"exact cost")
				_check(host.state.has_artifact("shieldbond")==(branch.id=="gear"),"actual shieldbond only on gear")
				_check(host.state.artifact_ids.size()==before.artifacts.size()+(1 if branch.id=="gear" else 0),"no duplicated reward")
				for role in host.state.party_roles:
					_check(is_equal_approx(float(host.state.hero_current_hp[role]),float(before.hp[role])+float(branch.get("heal",0))),"exact heal")
				for flag in branch.get("flags",[]):
					_check(host.route.facts.has(flag),"actual story flag")
				var after := _snapshot(host)
				_check(not host.choose_event(branch.id),"cannot replay choice during film")
				_check(movie.caption==host.last_message and movie.text.text.contains(profile.title),"real result caption / opening title")
				movie._process(player_script.FILM.IN_END)
				_check(movie.text.text==host.last_message and _snapshot(host)==after,"film reveals real result without mutating state")
				movie.stage.seek(4.7)
				if profile.id=="act2_marked_contractor":
					_check(movie.stage.layer_nodes.iron.visible==(branch.id=="supplies"),"iron transfer shows only actual supplies")
					_check(is_instance_valid(movie.stage.world.get_node_or_null("CartForeground")),"corrected cart foreground is mounted")
				if profile.id=="act2_salt_for_flour":
					_check(movie.stage.layer_nodes.talisman.visible==(branch.id=="gear"),"talisman only on gear")
					_check(is_instance_valid(movie.stage.world.get_node_or_null("CounterForeground")),"corrected counter foreground is mounted")
				var emitted := [0]
				movie.finished.connect(func(): emitted[0]+=1)
				if count==2:
					movie._process(player_script.FILM.FILM_END)
				else:
					movie.find_child("Continue",true,false).pressed.emit()
				movie._finish()
				_check(emitted[0]==1 and movie.completed,"skip / automatic finish fires exactly once")
				await process_frame
				await process_frame
				_check(host.phase=="offer" and _snapshot(host)==after,"next offer preserves committed state")
				_check(host.route.offered.size()==2 and host.route.offered==host.route.deal(),"next offer stable")
	_check(cases==24,"all eight outcomes across three party sizes")
	host._show_start()
	_check(host.start_review(1,713),"gating fixture")
	_check(_offer(host,"act2_marked_contractor"),"contractor offered")
	_blocked(host,"supplies","unearned smith iron cannot commit or open film")
	host.state.gold=7
	_blocked(host,"tools","unaffordable tools cannot commit or open film")
	host._show_start()
	_check(host.start_review(1,713) and _offer(host,"act2_debt_board"),"debt gate fixture")
	host.state.gold=8
	_blocked(host,"redeem","unaffordable redemption cannot commit or open film")
	host._show_start()
	_check(host.start_review(1,713) and _offer(host,"act2_salt_for_flour"),"market gate fixture")
	host.state.gold=5
	_blocked(host,"food","unaffordable food cannot commit or open film")
	host.state.gold=17
	_blocked(host,"gear","unaffordable gear cannot commit or open film")
	host.state.gold=40
	_check(host.state.add_artifact("shieldbond"),"existing artifact fixture")
	_blocked(host,"gear","owned shieldbond cannot be purchased twice")
	var rejected: Control = player_script.new()
	_check(not rejected.prepare("act2_salt_for_flour",["knight"],"invalid","",MARKET) and rejected.stage==null,"unsupported film safely refuses")
	rejected.free()
	# A committed choice must continue even when no matching film exists.
	var summary: String = host.route.resolve_event(host.state,"pass")
	_check(not summary.is_empty() and host.state.get_event_outcome("act2_salt_for_flour")=="pass","fallback has an actual committed result")
	var committed := _snapshot(host)
	host._continue_after("act2_salt_for_flour",summary,"invalid")
	_check(host.phase=="offer" and host.route.offered.size()==2 and _snapshot(host)==committed,"unsupported presentation never blocks committed result")
	_check_market_copy(host)
	host.free()
	await process_frame
	await root.get_node("SoundDirector").release_for_exit()
	OS.delay_msec(160)
	await process_frame
	print("TRAVEL II market deck: %d/%d checks; %d failures; %d cases" % [checks-failures,checks,failures,cases])
	quit(0 if failures==0 else 1)
