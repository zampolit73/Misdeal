extends "res://scripts/dev/act2_southern_road_deck.gd"
## Manual fixtures use the current road controller, never the player's checkpoint.
## The only synthetic data are starting conditions, history and forced outcomes.

func _ready() -> void:
	super._ready()
	var session := get_node_or_null("/root/QAHubSession")
	if session == null or not _safe():
		return
	var entry: Dictionary = session.last_entry
	var mode: String = entry.get("road_mode", "table")
	var id: String = entry.get("road_id", "act2_gart_xiii" if mode.begins_with("end_") or mode == "epilogue" else "")
	route.setup(int(session.last_options.get("seed", 713)))
	active_seed = route.rng.seed
	last_message = "Контрольные данные QA Hub."
	var data: Dictionary = _find_card(id)
	if mode in ["battle_win", "battle_loss"]:
		for candidate: Dictionary in RUN.CATALOG.data:
			if candidate.has("fight"):
				data = candidate
				break
	var stages := 0
	if mode in ["fate4", "fate12"]:
		stages = 4 if mode == "fate4" else 12
	elif not data.is_empty():
		stages = 12 if data.id == RUN.BOSS_ID else int(data.tier)*4 + (1 if data.has("fight") else 0)
	_fill_history(stages, str(data.get("id", "")))
	if bool(session.last_options.get("facts", false)):
		for card: Dictionary in RUN.CATALOG.data:
			for option: Dictionary in card.get("options", []):
				for fact in option.get("requires", []):
					route.facts[fact] = true
		route.facts["grain_proof"] = true
		route.facts["transport"] = true
	if mode == "epilogue" or mode.begins_with("end_"):
		if mode == "end_loss":
			route.defeated = true
			_show_end(false, "Контрольный экран QA: поражение.")
		else:
			route.boss_won = true
			route.facts["grain_proof"] = true
			route.facts["transport"] = true
			_show_ending()
			if mode.begins_with("end_"):
				choose_ending(mode.trim_prefix("end_"))
		return
	if mode in ["offer_card", "card", "battle", "battle_win", "battle_loss", "travel"]:
		if data.is_empty():
			return
		route.offered.assign([data])
		# Production offers always contain two cards until XIII. Preserve the
		# actual visual geometry even when the user selects a specific card.
		if data.id != RUN.BOSS_ID:
			for candidate: Dictionary in route.remaining:
				if candidate.id!=data.id and int(candidate.tier)==int(data.tier) and candidate.has("fight")==data.has("fight"):
					route.offered.append(candidate)
					break
		_show_offers()
		if mode == "offer_card": return
		if not choose_card(data.id):
			return
		if mode == "travel":
			var choice: String = str(entry.get("variant", data.options[0].id))
			# Film fixtures must exercise the SAME resolved action as the live
			# road. Supply only missing prerequisites in this isolated profile;
			# ordinary event previews still test the selected gold/facts as-is.
			for option: Dictionary in data.options:
				if option.id == choice:
					for fact in option.get("requires", []):
						route.facts[fact] = true
					break
			if data.id == "act2_river_healer" and choice == "treat":
				# The isolated treatment film needs an injured party member.
				state.change_hero_hp(state.party_roles[0], -1)
			for option: Dictionary in route.options(state):
				if option.id == choice:
					state.gold = maxi(state.gold, -int(option.get("gold", 0)))
					break
			if not choose_event(choice):
				var error := "QA: не удалось разрешить %s / %s" % [data.id, choice]
				session.error_message = error
				push_error(error)
				_label(screen, error, Rect2(96, 641, 1088, 58), 16)
		elif mode != "card":
			start_battle()
			if mode in ["battle_win", "battle_loss"] and is_instance_valid(battle):
				battle._finish_battle(mode == "battle_win")
		return
	_show_offers()
	match mode:
		"fate4", "fate12": _show_journal()
		"squad": _show_squad()
		"archive": _show_archive()
		"memory": _show_memory()
		"inspect":
			if not route.offered.is_empty():
				var first: Dictionary = route.offered[0]
				_inspect_card(screen.get_node("Offer_"+first.id), first, "БОЙ" if first.has("fight") else "СОБЫТИЕ")

func _find_card(id: String) -> Dictionary:
	if id == RUN.BOSS_ID:
		return RUN.BOSS
	for card: Dictionary in RUN.CATALOG.data:
		if card.id == id:
			return card
	return {}

func _fill_history(count: int, except_id: String) -> void:
	for index in range(count):
		var tier := index / 4
		var fight := index % 4 == 1 or index % 4 == 3
		for card: Dictionary in route.remaining:
			if card.id != except_id and int(card.tier) == tier and card.has("fight") == fight:
				route.history.append({"id":card.id,"title":card.title,"result":"QA · контрольная история"})
				route.remaining.erase(card)
				break
