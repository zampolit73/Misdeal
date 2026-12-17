extends SceneTree
## Checks the actual F6 card -> committed resolver -> film -> next offer path.

const STORY := preload("res://resources/travel/act2/batch2_storyboard.json")
const DECK := "res://scenes/dev/act2_southern_road_deck.tscn"
var checks := 0
var failures := 0

func _initialize() -> void:
	call_deferred("_run")

func _check(ok: bool, label: String) -> bool:
	checks += 1
	if not ok:
		failures += 1
		push_error("TRAVEL II deck: " + label)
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

func _check_crossing(host: Control) -> void:
	var replies := {}
	for choice in ["meal", "boat", "pass", "victory", "other"]:
		host._show_start()
		_check(host.start_review(2, 713), "crossing fixture")
		var route: RefCounted = host.route
		for prior in [["act2_silent_millstone", "restore"], ["act2_night_collectors", "victory"], ["act2_borrowed_bed", "help"]]:
			_check(_offer(host, prior[0]), "prior choice " + prior[0])
			if prior[1] == "victory":
				route.resolve_fight(host.state, true, true)
			else:
				route.resolve_event(host.state, prior[1])
			host._show_offers()
		var card := "act2_fisher_smokehouse"
		if choice == "victory":
			card = "act2_two_uniforms"
		elif choice == "other":
			card = "act2_mill_channel"
		_check(_offer(host, card), "fourth choice " + card)
		var result: String
		if card == "act2_fisher_smokehouse":
			result = route.resolve_event(host.state, choice)
			_check(not result.begins_with({"meal":"Купить", "boat":"Нанять", "pass":"Пройти"}[choice]), "record the completed outcome " + choice)
		else:
			result = route.resolve_fight(host.state, true, false)
		host.last_message = result
		host._show_offers()
		await process_frame
		var line: Label = host.table_view.get_node("WizardLine")
		_check(route.history.size()==4 and route.facts.has("carter_helped") and route.facts.has("village_rations"), "preserve prior outcomes")
		_check(line.tooltip_text.contains(result) and line.get_line_count() <= line.max_lines_visible, "visible chapter line and result tooltip " + choice)
		_check(line.text.contains("Гарт") and line.text.contains("переправ"), "retain chapter context")
		if choice == "other":
			_check(line.text == host.CHAPTER_WIZARD_LINES[5], "unrelated fourth card retains chapter line")
		_check(not replies.has(line.text), "distinct crossing reply " + choice)
		replies[line.text] = true
		var prior_text := line.text
		var snapshot := _snapshot(host)
		host._show_offers()
		_check(host.table_view.get_node("WizardLine").text==prior_text and _snapshot(host)==snapshot, "repeat display is read-only")

func _run() -> void:
	var player_script: GDScript = load("res://scripts/dev/act2_travel_batch2_player.gd")
	var host: Control = (load(DECK) as PackedScene).instantiate()
	root.add_child(host)
	var cases := 0
	for profile in STORY.data:
		for branch in profile.branches:
			for count in [1, 2, 3]:
				cases += 1
				host._show_start()
				_check(host.start_review(count,713),"isolated actual deck")
				for role in host.state.party_roles:
					host.state.change_hero_hp(role,-30)
				if branch.id == "restore_iron":
					_check(_offer(host, "act2_horseshoe_on_door") and host.choose_event("iron"), "real prior smith choice")
					_check(host.phase == "travel" and host.route.facts.has("repair_iron"),"iron earned before mill")
					host.screen.get_child(0)._finish()
					await process_frame
					await process_frame
					_check(host.phase == "offer","prior travel still returns to offers")
				_check(_offer(host, profile.id),"select actual offered card")
				if branch.heal > 0:
					var choice: Button = host.screen.get_node("EventChoices/" + branch.id)
					var expected := "+%d HP отряду" % (count * int(branch.heal))
					_check(choice.accessibility_description.contains(expected), "healing preview for party of %d" % count)
				var before := _snapshot(host)
				if not _check(host.choose_event(branch.id) and host.phase == "travel","resolved event starts travel: "+profile.id+"/"+branch.id):
					continue
				var movie: Control = host.screen.get_child(0)
				if not _check(movie.get_script() == player_script,"uses layered candidate, not old card art"):
					continue
				_check(movie.stage.available and movie.stage.event_id == profile.id and movie.stage.action == branch.id and movie.stage.roles == host.state.party_roles,"exact profile, resolved outcome and roster")
				_check(host.state.get_event_outcome(profile.id) == branch.id and host.route.history.size()==before.history.size()+1 and host.route.active.is_empty(),"one committed result")
				_check(host.state.gold == before.gold+int(branch.gold),"exact cost")
				for role in host.state.party_roles:
					_check(is_equal_approx(float(host.state.hero_current_hp[role]),float(before.hp[role])+float(branch.heal)),"exact heal")
				for flag in branch.flags:
					_check(host.route.facts.has(flag),"actual story flag")
				var after := _snapshot(host)
				_check(not host.choose_event(branch.id),"cannot replay choice during film")
				_check(movie.caption==host.last_message and movie.text.text.contains(profile.title),"real result caption / opening title")
				movie._process(player_script.FILM.IN_END)
				_check(movie.text.text==host.last_message and _snapshot(host)==after,"film reveals actual summary without mutating state")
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
	_check(cases==27,"all nine outcomes across three party sizes")
	host._show_start()
	_check(host.start_review(1,713),"gating fixture")
	_check(_offer(host,"act2_silent_millstone"),"mill offered")
	var gated := _snapshot(host)
	_check(not host.choose_event("restore_iron") and host.phase=="card" and _snapshot(host)==gated,"unearned iron cannot resolve or open travel")
	host.state.gold=0
	gated = _snapshot(host)
	_check(not host.choose_event("restore") and host.phase=="card" and _snapshot(host)==gated,"unaffordable repair cannot resolve or open travel")
	var rejected: Control = player_script.new()
	_check(not rejected.prepare("act2_silent_millstone",["knight"],"invalid","") and rejected.stage==null,"unsupported film safely refuses")
	rejected.free()
	# Commit a genuine event first, then exercise routing without a supported film.
	var summary: String = host.route.resolve_event(host.state,"pass")
	_check(not summary.is_empty() and host.state.get_event_outcome("act2_silent_millstone")=="pass","fallback has an actual committed result")
	var committed := _snapshot(host)
	host._continue_after("act2_silent_millstone",summary,"invalid")
	_check(host.phase=="offer" and host.route.offered.size()==2 and _snapshot(host)==committed,"unsupported presentation never blocks committed result")
	await _check_crossing(host)
	host.free()
	await process_frame
	# Fixed FPS can finish the last deal before the audio mixer releases its voices.
	await root.get_node("SoundDirector").release_for_exit()
	OS.delay_msec(160)
	await process_frame
	print("TRAVEL II deck: %d/%d checks; %d failures; %d cases" % [checks-failures,checks,failures,cases])
	quit(0 if failures==0 else 1)
