extends SceneTree
## Checks the actual F6 card -> committed resolver -> film -> next offer path.
var player_script: GDScript
const FOREST := preload("res://scripts/travel/act2_batch3_motion.gd")
const EVENT_IDS := ["act2_forest_share", "act2_hunter_shelter", "act2_no_banners_fire"]
const DECK := "res://scenes/dev/act2_southern_road_deck.tscn"
var checks := 0
var failures := 0

func _initialize() -> void:
	call_deferred("_run")

func _check(ok: bool, label: String) -> bool:
	checks += 1
	if not ok:
		failures += 1
		push_error("TRAVEL II forest deck: " + label)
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
		"facts": host.route.facts.duplicate(true),
		"history": host.route.history.duplicate(true),
		"debt": host.route.debt,
		"cards_resolved": host.state.cards_resolved
	}

func _run() -> void:
	player_script = load("res://scripts/dev/act2_travel_batch2_player.gd")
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
				_check(_offer(host, profile.id),"select actual offered card")
				var before := _snapshot(host)
				if not _check(host.choose_event(branch.id) and host.phase == "travel","resolved event starts travel: "+profile.id+"/"+branch.id):
					continue
				var movie: Control = host.screen.get_child(0)
				if not _check(movie.get_script() == player_script and movie.stage.get_script() == FOREST,"uses layered candidate, not old card art"):
					continue
				_check(movie.stage.available and movie.stage.event_id == profile.id and movie.stage.action == branch.id and movie.stage.roles == host.state.party_roles,"exact profile, resolved outcome and roster")
				_check(host.state.get_event_outcome(profile.id) == branch.id and host.route.history.size()==before.history.size()+1 and host.route.active.is_empty(),"one committed result")
				_check(host.state.gold == before.gold+int(branch.get("gold",0)),"exact cost")
				for role in host.state.party_roles:
					_check(is_equal_approx(float(host.state.hero_current_hp[role]),float(before.hp[role])+float(branch.get("heal",0))),"exact heal")
				for flag in branch.get("flags",[]):
					_check(host.route.facts.has(flag),"actual story flag")
				if profile.id == "act2_no_banners_fire":
					var boss: Control = host.DECK_BATTLE.new()
					boss.road_card = host.RUN.BOSS
					boss.road_facts = host.route.facts
					var roster: PackedStringArray = boss._load_selected_encounter().second_wave_names
					_check(roster == PackedStringArray(["Гарт"] if branch.id == "escort" else ["Гарт", "Арбалетчик"]), "campfire determines Gart escort")
					boss.free()
				var after := _snapshot(host)
				_check(not host.choose_event(branch.id),"cannot replay choice during film")
				_check(movie.caption==host.last_message and movie.text.text.contains(profile.title),"real result caption / opening title")
				movie._process(player_script.FILM.IN_END)
				_check(movie.text.text==host.last_message and _snapshot(host)==after,"film reveals actual summary without mutating state")
				if branch.id == "rest":
					movie.stage.seek(4.3)
					for role in host.state.party_roles:
						_check(movie.stage.current_frame[role].clip=="kneel","actual rest film uses living kneel")
				var emitted := [0]
				movie.finished.connect(func(): emitted[0]+=1)
				if count == 2:
					movie._process(player_script.FILM.FILM_END)
				else:
					movie.find_child("Continue",true,false).pressed.emit()
				movie._finish()
				_check(emitted[0]==1 and movie.completed,"skip / automatic finish fires exactly once")
				await process_frame
				await process_frame
				_check(host.phase=="offer" and _snapshot(host)==after,"next offer preserves committed state")
				_check(host.route.offered.size()==2 and host.route.offered==host.route.deal(),"next offer stable")
	_check(cases==21,"all seven outcomes across three party sizes")
	host._show_start()
	_check(host.start_review(1,713),"gating fixture")
	_check(_offer(host,"act2_forest_share"),"forest offered")
	host.state.gold=0
	var gated := _snapshot(host)
	_check(not host.choose_event("reserve") and host.phase=="card" and _snapshot(host)==gated,"unaffordable reserve cannot resolve or open travel")
	var rejected: Control = player_script.new()
	_check(not rejected.prepare("act2_forest_share",["knight"],"invalid","",FOREST) and rejected.stage==null,"unsupported film safely refuses")
	rejected.free()
	# Commit a genuine event first, then exercise routing without a supported film.
	var summary: String = host.route.resolve_event(host.state,"share")
	_check(not summary.is_empty() and host.state.get_event_outcome("act2_forest_share")=="share","fallback has an actual committed result")
	var committed := _snapshot(host)
	host._continue_after("act2_forest_share",summary,"invalid")
	_check(host.phase=="offer" and host.route.offered.size()==2 and _snapshot(host)==committed,"unsupported presentation never blocks committed result")
	host._show_start()
	_check(host.start_review(3,713), "existing guide setup")
	host.route.facts["guide"] = true
	_check(_offer(host, "act2_no_banners_fire"), "campfire with guide")
	var row: Node = host.screen.get_node("EventChoices")
	_check(row.get_node("hire").disabled and row.get_node("hire/Copy/Availability").text == "Проводник уже есть", "explain duplicate guide")
	var snapshot := _snapshot(host)
	_check(not host.choose_event("hire") and _snapshot(host) == snapshot, "no repeat guide charge")
	_check(host.choose_event("escort") and host.route.facts.has("deserters_left") and host.state.gold == snapshot.gold - 7, "escort still weakens Gart")
	host.free()
	await process_frame
	await root.get_node("SoundDirector").release_for_exit()
	OS.delay_msec(160)
	await process_frame
	print("TRAVEL II forest deck: %d/%d checks; %d failures; %d cases" % [checks-failures,checks,failures,cases])
	quit(0 if failures==0 else 1)
