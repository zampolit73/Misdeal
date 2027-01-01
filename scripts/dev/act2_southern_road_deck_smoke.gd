extends SceneTree

const OFFER_CHECK := preload("res://scripts/dev/d274_table_offer_smoke.gd")
const RUN := preload("res://scripts/core/act2_southern_road_run.gd")
const DECK_BATTLE := "res://scripts/dev/act2_deck_battle.gd"
const SCENE := "res://scenes/dev/act2_southern_road_deck.tscn"
var failures := 0
var checks := 0
var pilot := OS.get_environment("MISDEAL_CARDS51") != "0"
var offer_size := Vector2(185 if pilot else 211, 338)

func _initialize() -> void:
	call_deferred("_run")

func _check(ok: bool, copy: String) -> bool:
	checks += 1
	if not ok:
		failures += 1
		push_error("SOUTHERN_ROAD: " + copy)
	return ok

func _run() -> void:
	var state := root.get_node("RunState")
	var original_ids: Array = state.ACT1_CARD_IDS.duplicate()
	var model := RUN.new()
	var cards: Array = RUN.CATALOG.data
	var identifiers := {}
	var battles := 0
	var special_fights := 0
	_check(cards.size() == 45, "45 regular cards")
	for card in cards:
		_check(not identifiers.has(card.id) and int(card.tier) == (int(card.number) - 1) / 15, "unique id and proper tier: " + card.id)
		identifiers[card.id] = true
		_check(not state.CARD_PATHS.has(card.id), "Act I has no new card: " + card.id)
		if card.has("fight"):
			battles += 1
			var tokens := str(card.fight.pattern) + str(card.fight.get("wave", ""))
			for token in tokens:
				if token not in ["s", "c"]:
					special_fights += 1
					break
			_validate_encounter(card)
			continue
		for option in card.options:
			state.reset_run()
			state.choose_protagonist("knight")
			state.gold = 100
			state.change_hero_hp("knight", -35)
			model.setup(23)
			model.active = card
			for flag in option.get("requires", []):
				model.facts[flag] = true
			var summary: String = model.resolve_event(state, option.id)
			_check(not summary.is_empty() and state.has_event_outcome(card.id), card.id + "/" + option.id)
			_check(model.resolve_event(state, option.id).is_empty() and model.history.size() == 1, "choice commits once")
	_check(battles == 21, "21 actual encounter entries")
	_check(special_fights == 14, "14 of 21 cards now use special living roles")
	_check_links(model, state)

	var seen := {}
	for route_seed in range(32):
		model.setup(route_seed)
		for slot in range(12):
			var cards_now := model.deal()
			if not _check(cards_now.size() == 2 and cards_now[0].id != cards_now[1].id, "two distinct offers"):
				quit(1)
				return
			for card in cards_now:
				seen[card.id] = true
				_check(int(card.tier) == slot / 4, "slot stays in tier")
			_check(cards_now == model.deal(), "refresh leaves current offers unchanged")
			_check(not model.choose(RUN.BOSS_ID), "cannot select unopened boss")
			var id: String = cards_now[route_seed % 2].id
			_check(model.choose(id) and not model.choose(id), "only one choice")
			# Validate dealer independent of combat outcome or balance.
			model._complete("fixture")
		_check(model.deal().size() == 1 and model.offered[0].id == RUN.BOSS_ID, "XIII opens only after XII")
	_check(seen.size() == 45, "all cards can actually be dealt")

	var scene := load(SCENE) as PackedScene
	var host: Control = scene.instantiate()
	root.add_child(host)
	_check(host.start_review(3, 713), "F6 launch")
	await _verify_table(host)
	await _verify_approved_arenas(host)
	# The direct encounter fixtures use the same host, then restart the seeded route.
	host._show_start()
	_check(host.start_review(3, 713), "full route resumes from clean fixture")
	Engine.time_scale = 4.0
	for slot in range(13):
		var options: Array = host.route.deal()
		if not _check(not options.is_empty(), "complete route slot %d" % (slot + 1)):
			break
		var card: Dictionary = options[0]
		# The printed card hides the face and footer until the deal turns it over.
		if pilot:
			await create_timer(0.72).timeout
		for offer in options:
			if offer.has("fight") and offer.id != RUN.BOSS_ID:
				var button := host.screen.get_node("Offer_" + offer.id) as Button
				var footer := button.get_node("Hint") as Label
				var expected := 5 if slot % 4 == 2 else 25
				_check(not button.disabled and footer.visible == (not pilot) and footer.text == "ЗА ПОБЕДУ +%d%% HP" % expected, "recovery before choosing " + offer.id)
		# This is a moderate route with one required fight per chapter.
		for offer in options:
			if not offer.has("fight"):
				card = offer
				break
		var boss_art: Texture2D
		if slot == 12:
			_check(options.size() == 1 and card.id == RUN.BOSS_ID and host.route.history.size() == 12, "only XIII follows twelve resolved cards")
			boss_art = load("res://assets/pixel/act2_southern_road/cards/act2_gart_xiii.webp") as Texture2D
			_check(boss_art != null and boss_art.get_size() == Vector2(1254, 627), "approved XIII imports")
			var boss_offer := host.screen.get_node("Offer_" + RUN.BOSS_ID) as Button
			_check(_bound_source(boss_offer, boss_art) and boss_offer.get_node("DS3Roman").text == "XIII" and boss_offer.get_node("Type").text == "БОСС", "actual XIII uses approved face and boss label")
			_check_printed_offer(host, boss_offer, card)
			_check(boss_offer.position.is_equal_approx(Vector2(640 - offer_size.x / 2, 329)), "XIII centered in original slot")
			_check(host._inspect_card(boss_offer, card, "БОСС"), "actual XIII reader opens")
			var boss_reader: Control = host.screen.get_node("JourneyCardReader")
			_check(boss_reader.lore_art.texture == boss_offer.get_node("Art").texture and not host.choose_card(card.id), "XIII reader retains exact art and prevents premature choice")
			boss_reader.close()
			await process_frame
			await process_frame
			_check(host.route.deal() == options and root.gui_get_focus_owner() == boss_offer, "XIII reader preserves offer and restores focus")
		_check(host.choose_card(card.id), "choose live " + card.id)
		if slot == 12:
			var boss_active_art := host.screen.find_child("ActiveCardArt", true, false) as TextureRect
			_check(boss_active_art.texture == boss_art, "actual XIII action screen uses approved art")
		if slot <= 1:
			_verify_action_layout(host, card)
		if card.has("fight"):
			host.start_battle()
			var battle: Control = host.battle
			if not await _fight(battle):
				break
			battle.continue_button.pressed.emit()
			for i in 4:
				await process_frame
		else:
			for option in host.route.options(state):
				if option.enabled:
					_check(host.choose_event(option.id), "play live choice")
					break
		if host.phase == "travel":
			for travel in host.screen.get_children():
				if travel.has_method("_finish"):
					travel._finish()
			for i in 4:
				await process_frame
	_check(host.route.history.size() == 12 and host.route.boss_won and host.phase == "epilogue", "natural XIII victory and epilogue")
	if host.phase == "epilogue":
		var earned: Dictionary = host.route.facts.duplicate(true)
		for mask in range(4):
			host.route.facts.erase("grain_proof")
			host.route.facts.erase("transport")
			if mask & 1:
				host.route.facts.grain_proof = true
			if mask & 2:
				host.route.facts.transport = true
			host._show_ending()
			var divide: Button = host.screen.find_child("DivideGrainButton", true, false)
			var note: Label = host.screen.find_child("GrainRequirements", true, false)
			_check(divide.disabled == (mask != 3) and divide.accessibility_description == note.text, "divide requirements %d" % mask)
			_check(host.screen.find_child("CityGrainButton", true, false).has_focus() and note.size.x <= 810 and note.size.y <= 34, "ending focus and label bounds")
			if mask != 3:
				_check(not host.choose_ending("divide") and host.phase == "epilogue", "ineligible divide rejected")
		host.route.facts = earned
		host._show_ending()
		_check(host.choose_ending("city") and state.get_event_outcome("act2_gate_grain") == "city", "remember final decision")
	_check(original_ids == state.ACT1_CARD_IDS and state.cards_resolved == 0 and not state.has_active_card(), "keep Act I progression untouched")
	Engine.time_scale = 1.0
	print("ACT2_SOUTHERN_ROAD_DECK: %d checks, %d failures" % [checks, failures])
	host.queue_free()
	await process_frame
	# Let the actual mixer tear down voices even under --fixed-fps.
	for child in root.find_children("*", "AudioStreamPlayer", true, false):
		var player := child as AudioStreamPlayer
		player.stop()
		player.stream = null
	var audio_settle_until := Time.get_ticks_msec() + 500
	while Time.get_ticks_msec() < audio_settle_until:
		await process_frame
	quit(1 if failures else 0)

func _tap(code: Key) -> void:
	for down in [true, false]:
		var key := InputEventKey.new()
		key.keycode = code
		key.physical_keycode = code
		key.pressed = down
		root.push_input(key)
		await process_frame

func _verify_table(host: Control) -> void:
	await process_frame
	var offers: Array = host.route.deal()
	var chrome := host.screen.get_node("SharedTableChrome") as Control
	var track := chrome.get_node("FateSpreadButton") as Control
	_check(chrome.get_node("HudPanel/MetricValue0").text == "1/12" and track.visible, "shared Act I HUD and Fate control")
	var first := host.screen.get_node("Offer_" + offers[0].id) as Button
	var second := host.screen.get_node("Offer_" + offers[1].id) as Button
	if pilot:
		_check(first.disabled and second.disabled, "input locked during deal")
		await create_timer(0.72).timeout
		_check(not first.disabled and not second.disabled, "input restored after deal")
		await _tap(KEY_RIGHT)
		_check(second.has_focus(), "right arrow selects second offer")
		await _tap(KEY_I)
		_check(host._offer_modal_open(), "keyboard opens reader")
		await _tap(KEY_ESCAPE)
		await create_timer(0.3).timeout
		_check(second.has_focus() and not host._offer_modal_open() and host.route.deal() == offers, "Escape restores second offer without choosing")
		await _tap(KEY_R)
		_check(host.screen.has_node("JourneyJournal"), "keyboard opens Road spread")
		await create_timer(0.4).timeout
		await _tap(KEY_ESCAPE)
		await create_timer(0.5).timeout
		_check(second.has_focus() and not host._offer_modal_open() and host.route.deal() == offers, "Road spread restores right offer")
		await _tap(KEY_LEFT)
		_check(first.has_focus(), "left arrow returns to first offer")
	var viewport := Rect2(0, 0, 1280, 720)
	_check(viewport.encloses(first.get_global_rect()) and viewport.encloses(second.get_global_rect()), "offers fit 1280x720")
	_check(not first.get_global_rect().intersects(second.get_global_rect()) and not first.get_global_rect().intersects(track.get_global_rect()), "offer spacing fits progress")
	var left := Vector2(434.5 if pilot else 379.5, 329)
	var right := Vector2(660.5 if pilot else 689.5, 329)
	_check(first.position == left and second.position == right and first.size.is_equal_approx(offer_size) and second.size.is_equal_approx(offer_size) and first.scale == Vector2.ONE and second.scale == Vector2.ONE, "exact centered Act I B deal geometry")
	_check(chrome.get_node("HudPanel").position == Vector2(312,13) and chrome.get_node("HudPanel").size == Vector2(656,54), "approved shared HUD geometry")
	_check(chrome.get_node("SquadButton/Caption").text == "Отряд [Tab]" and chrome.get_node("ArchiveGrimoire/Caption").text == "Архив [A]", "identical navigation props")
	_check(not chrome.get_node("Cards").visible and not chrome.get_node("WagerOverlay/Root").visible, "no inactive Act I controls")
	host._show_journal()
	var spread: Control = host.screen.get_node("JourneyJournal")
	_check(spread.slot_panels.size() == 12 and not spread.boss_panel.visible and spread.subtitle.text.begins_with("ДО ГАРТА"), "shared 12+XIII Fate Spread with true Act II state")
	_check(not host.choose_card(offers[0].id) and host.route.deal() == offers, "Fate modal blocks underlying card choice")
	spread.close()
	for frame in range(30):
		await process_frame
	_check(not host._offer_modal_open(), "Fate modal closes")
	for button in [first, second]:
		_check(button.get_node("Art").texture != null and button.get_node("DS3Roman").text == "I", "physical cards carry scenery and slot")
	var exact_art: Texture2D = host._offer_art({"id": "act2_two_uniforms", "tier": 0})
	_check(exact_art == host.ART.get_run_card_texture("act2_two_uniforms"), "approved source retained")
	_check(host._inspect_card(first, offers[0], "СОБЫТИЕ"), "production reader opens")
	var reader: Control = host.screen.get_node("JourneyCardReader")
	_check(reader.lore_body.text == offers[0].description, "reader shows full card copy")
	_check(not host.choose_card(offers[0].id) and host.route.deal() == offers, "reader preserves the current offer")
	reader.close()
	await process_frame
	await process_frame
	_check(not host._offer_modal_open() and root.gui_get_focus_owner() == first, "reader restores card focus")

	# Every ordinary card now has a final face. Two accepted source images
	# predate the per-card catalogue path and must remain exact.
	for card in RUN.CATALOG.data:
		var approved: Texture2D
		var expected_size := Vector2(1254, 627)
		if card.id == "act2_two_uniforms":
			approved = host.ART.get_run_card_texture(card.id)
			expected_size = Vector2(448, 274)
		elif card.id == RUN.GART_BREAD.ID:
			approved = host.GART_MILL
			expected_size = Vector2(1280, 720)
		else:
			var path := "res://assets/pixel/act2_southern_road/cards/%s.webp" % card.id
			_check(card.get("art_path", "") == path, "catalogue art path: " + card.id)
			approved = load(path) as Texture2D
			if int(card.number) >= 27 and int(card.number) <= 30:
				expected_size = Vector2(836, 470 if int(card.number) < 29 else 471)
				var native_card := load("res://resources/cards/%s.tres" % card.id) as RunCardData
				_check(native_card.art_path == card.art_path, "shared Red Sails card resource path: " + card.id)
		_check(approved != null and approved.get_size() == expected_size, "approved art imports: " + card.id)
		var offer: Button = host._offer_card(card, Vector2(15, 235), 1)
		_check(approved != null and _bound_source(offer, approved), "approved offer face: " + card.id)
		_check_printed_offer(host, offer, card)
		_check(host._inspect_card(offer, card, "ЮЖНАЯ ДОРОГА"), "reader opens: " + card.id)
		reader = host.screen.get_node("JourneyCardReader")
		_check(approved != null and reader.lore_art.texture == offer.get_node("Art").texture, "approved reader art: " + card.id)
		if card.has("fight") and card.id != RUN.BOSS_ID:
			_check(reader.lore_kind.text.contains("+5%") and reader.lore_body.text.contains("45%"), "recovery rule: " + card.id)
		reader.close()
		await process_frame
		await process_frame
		offer.queue_free()
		host.route.active = card
		host._show_card()
		var active_art := host.screen.find_child("ActiveCardArt", true, false) as TextureRect
		_check(approved != null and active_art != null and active_art.texture == approved, "approved art on action screen: " + card.id)
		host.route.active = {}
		host._show_offers()
	_check(host.route.deal() == offers, "checking all 45 approved faces keeps the offer pair")
	for solo in [false, true]:
		var facts := {"deserters_left": true} if solo else {}
		var boss: Control = host.DECK_BATTLE.new()
		boss.road_card = RUN.BOSS
		boss.road_facts = facts
		var wave: PackedStringArray = boss._load_selected_encounter().second_wave_names
		var preview: String = host.PRINTED_PREVIEWS.for_card(RUN.BOSS, facts)
		_check(preview.contains("арбалетчик") == wave.has("Арбалетчик") and preview.contains("один") == (wave.size() == 1), "boss preview matches actual reserve")
		boss.free()

func _bound_source(slot: Button, original: Texture2D) -> bool:
	var art := slot.get_node("Art") as TextureRect
	var surface := slot.get_node_or_null("SouthernPrint") as SubViewport
	if not pilot or DisplayServer.get_name() == "headless" or OS.get_environment("MISDEAL_CARDS80") == "0":
		return surface == null and art.texture == original
	return surface != null and surface.get_node("Ink").texture == original and art.texture == surface.get_texture()

func _check_printed_offer(host: Control, offer: Button, card: Dictionary) -> void:
	var printed := preload("res://scripts/ui/tarot_printed_face.gd")
	var copy := offer.get_node("Description") as Label
	var heading := offer.get_node("Title") as Label
	var hint := offer.get_node("Hint") as Label
	var category := offer.get_node("Type") as Label
	var mark := offer.get_node("TarotTypeMark") as TextureRect
	var seal := offer.get_node("PrintedFooterSeal") as TextureRect
	var frame := offer.get_node("DS3CardFrame") as TextureRect
	var body := String(host.PRINTED_PREVIEWS.COPY.get(card.id, ""))
	if card.id == RUN.BOSS_ID and host.route.facts.has("deserters_left"):
		body = host.PRINTED_PREVIEWS.for_card(card, host.route.facts)
	_check(not body.is_empty() and body.length() <= 56 and copy.text == body, "complete printed preview: " + card.id)
	if pilot:
		var issue := OFFER_CHECK.chapel_issue(offer, card.title, 0)
		_check(issue.is_empty(), "Chapel: " + card.id + " " + issue)
		var kind := "БОСС" if card.id == RUN.BOSS_ID else ("БОЙ" if card.has("fight") else "СОБЫТИЕ")
		_check(category.text == kind and mark.texture != null, "preserved card type: " + card.id)
		var footer := "ВЫБРАТЬ"
		if card.id == RUN.BOSS_ID:
			footer = "ПРИНЯТЬ ВЫЗОВ"
		elif card.has("fight"):
			footer = "ЗА ПОБЕДУ +%d%% HP" % roundi(host.route.victory_heal_fraction(host.state, card) * 100)
		_check(hint.text == footer, "preserved payoff: " + card.id)
		return
	_check(copy.get_visible_line_count() == copy.get_line_count() and heading.get_visible_line_count() == heading.get_line_count(), "visible printed copy: " + card.id)
	_check(not heading.get_rect().intersects(copy.get_rect()) and not copy.get_rect().intersects(hint.get_rect()), "printed text separation: " + card.id)
	_check(frame.texture == printed.rank_face(category.text, not pilot) and offer.has_node("PrintedOfferRule") == pilot and mark.visible and mark.texture != null, "printed rank and type: " + card.id)
	_check(seal.visible == (not card.has("fight")) and hint.visible == card.has("fight"), "printed footer state: " + card.id)
	if card.has("fight"):
		var width := hint.get_theme_font("font").get_string_size(hint.text, HORIZONTAL_ALIGNMENT_LEFT, -1, hint.get_theme_font_size("font_size")).x
		_check(width <= hint.size.x, "recovery text fits: " + card.id)
	_check(offer.size.is_equal_approx(offer_size) and offer.has_node("PrintedAperture"), "printed B geometry: " + card.id)

func _verify_action_layout(host: Control, card: Dictionary) -> void:
	var illustration := host.screen.find_child("ActiveCardArt", true, false) as TextureRect
	_check(illustration != null and illustration.texture == host._offer_art(card), "same card illustration on action screen")
	var row := host.screen.get_node_or_null("EventChoices") as HBoxContainer
	if row != null:
		_check(Rect2(0, 0, 1280, 720).encloses(row.get_global_rect()), "choice row fits 1280x720")
		_check(illustration != null and illustration.z_index < row.z_index
			and illustration.mouse_filter == Control.MOUSE_FILTER_IGNORE, "approved backdrop stays behind the choice cards and does not intercept input")
		return
	var panel: Control = host.screen.get_node("ActiveCard")
	_check(Rect2(0, 0, 1280, 720).encloses(panel.get_global_rect()), "action screen fits 1280x720")
	for action in panel.find_children("*", "Button", true, false):
		_check(illustration != null and not action.get_global_rect().intersects(illustration.get_global_rect()), "illustration stays clear of action buttons")

func _verify_approved_arenas(host: Control) -> void:
	var expected := {
		"act2_sack_under_canvas": "sack_under_canvas_v7.webp",
		"act2_broken_signpost": "broken_signpost.webp",
		"act2_night_collectors": "night_collectors.webp",
		"act2_mill_channel": "mill_channel_scale_v2.webp",
		"act2_flour_on_boots": "flour_on_boots_scale_v2.webp",
		"act2_water_gate": "water_gate_scale_v2.webp",
		"act2_watchtower_whistle": "watchtower_whistle.webp",
		"act2_snare_on_trail": "snare_on_trail.webp",
		"act2_pine_marks": "pine_marks.webp",
		"act2_white_dust": "white_dust.webp",
		"act2_three_stone_knocks": "three_stone_knocks.webp",
		"act2_convoy_in_ditch": "convoy_in_ditch_road_v2.webp",
		"act2_sealed_granary": "sealed_granary_v7.webp",
		"act2_burning_hay": "burning_hay.webp",
		"act2_guard_change": "guard_change.webp",
		"act2_signal_horn": "signal_horn.webp",
		"act2_false_pass": "false_pass.webp",
		"act2_two_captains_yard": "two_captains_yard.webp",
		"act2_gart_xiii": "gart_xiii.webp",
	}
	var deck := load(DECK_BATTLE) as Script
	var all_cards: Array = RUN.CATALOG.data.duplicate()
	all_cards.append(RUN.BOSS)
	for card in all_cards:
		if not card.has("fight"):
			continue
		# Direct fixture: the normal deck's card and start_battle path, not the
		# pilot subclass or an injected texture. Do not resolve a synthetic win.
		host.route.active = card
		host._show_card()
		await process_frame
		var description: Label = host.screen.get_node("ActiveCard/BattleDescription")
		_check(description.size.x <= 466 and description.size.y <= 139 and description.get_line_count() * description.get_line_height() <= 139, "battle description fits left column " + card.id)
		if card.id == "act2_pine_marks":
			for copy: String in [host.PRINTED_PREVIEWS.for_card(card), description.text]:
				_check(copy.to_lower().contains("два арбалетчика"), "Pines names both shooters")
		if card.id == "act2_flour_on_boots":
			for copy: String in [host.PRINTED_PREVIEWS.for_card(card), description.text]:
				_check(copy.to_lower().contains("арбалетчик") and copy.to_lower().contains("щитоносец"), "Flour names both guards")
		if card.id == "act2_mill_channel":
			for copy: String in [host.PRINTED_PREVIEWS.for_card(card), description.text]:
				_check(copy.to_lower().contains("арбалетчик") and copy.to_lower().contains("щитоносец"), "Mill names both guards")
		if card.id == "act2_sack_under_canvas":
			for copy: String in [host.PRINTED_PREVIEWS.for_card(card), description.text]:
				_check(copy.to_lower().contains("рубака") and copy.to_lower().contains("щитоносец"), "Sack identifies both ambushers")
		if card.id == "act2_broken_signpost":
			for copy: String in [host.PRINTED_PREVIEWS.for_card(card), description.text]:
				_check(copy.to_lower().contains("копейщик") and copy.to_lower().contains("арбалетчик"), "Broken Signpost names both attackers")
		if card.id == "act2_false_pass":
			for copy: String in [host.PRINTED_PREVIEWS.for_card(card), description.text]:
				_check(copy.to_lower().contains("головорез") and copy.to_lower().contains("арбалетчик"), "False Pass names both attackers")
		if card.id == "act2_burning_hay":
			var preview: String = host.PRINTED_PREVIEWS.for_card(card)
			_check(preview.contains("поджигатель") and description.text.contains("поджигатель") and description.text.contains("рядом"), "Burning Hay print and reader describe the firepot")
		if card.id == "act2_two_uniforms":
			for copy: String in [host.PRINTED_PREVIEWS.for_card(card), description.text]:
				_check(copy.contains("Щитоносец") and copy.contains("арбалетчик") and copy.contains("ближайшего"), "Two Uniforms names both enemies and nearest targeting")
		if card.id == "act2_watchtower_whistle":
			for copy: String in [host.PRINTED_PREVIEWS.for_card(card), description.text]:
				_check(copy.to_lower().contains("дозорный") and copy.to_lower().contains("щитоносец") and copy.contains("8 секунд"), "Watchtower shows both guards and deadline")
		if card.id == "act2_false_receipt":
			var brief: String = host.PRINTED_PREVIEWS.for_card(card)
			_check(brief.contains("9 с") and brief.contains("выиграйте бой"), "Receipt separates deadline from victory")
			_check(description.text.contains("кольце") and description.text.contains("выиграйте бой"), "Receipt identifies the marked leader and win condition")
		if card.id == "act2_closing_market":
			var market_copy: String = host.PRINTED_PREVIEWS.for_card(card)
			_check(market_copy.contains("щитоносец и стрелок") and market_copy.contains("ещё один стрелок"), "Market previews both waves")
			_check(description.text.contains("щитоносца и верхнего стрелка") and description.text.contains("Перестройте"), "Market explains clear and regroup")
		if not expected.has(card.id):
			continue
		if card.id == "act2_guard_change":
			_check(host.formation.get_item_text(0).contains("дальней") and host.formation.get_item_text(1).contains("ближней"), "guard choices identify crossbow lanes")
		host.start_battle()
		await process_frame
		var b: Control = host.battle
		_check(is_instance_valid(b) and b.get_script() == deck, "normal deck Battle " + card.id)
		var path := "res://assets/pixel/battle/arenas/act2_southern_road/" + str(expected[card.id])
		var floor := Rect2(110, 310, 1060, 132)
		_check(b.battle_backdrop.texture == load(path) and b._get_combat_bounds() == floor, "exact accepted plate and floor " + card.id)
		_check(b.encounter.encounter_id == card.id and b.units.size() == 3 + (3 if card.id == RUN.BOSS_ID else str(card.fight.pattern).length()), "full deck roster")
		if card.id in ["act2_white_dust", "act2_sealed_granary", "act2_guard_change"]:
			_check(not b.encounter.planning_hint.is_empty() and not b.encounter.planning_hint_detail.is_empty(), "scoped counterplay copy " + card.id)
			if card.id == "act2_white_dust":
				_check(b.encounter.enemy_unit_paths == PackedStringArray([deck.SHIELD, deck.CROSSBOW, deck.CROSSBOW]), "two distinct firing lines")
			for actor in b.units:
				if actor.team != 1 or not actor.visual_role in ["royal_deserter_shield", "road_deserter_crossbow"]:
					continue
				var ranged: bool = actor.visual_role == "road_deserter_crossbow"
				var garrison: bool = card.id != "act2_white_dust"
				var expected_hp := (88.0 if ranged else 180.0) if garrison else (57.0 if ranged else 93.5)
				var expected_damage := (17.0 if ranged else 13.0) if garrison else (12.0 if ranged else 10.0)
				_check(is_equal_approx(actor.max_hp, expected_hp) and is_equal_approx(actor.damage, expected_damage), "scoped authored stats " + card.id)
		if card.id == RUN.BOSS_ID:
			_check(b.encounter.second_wave_names[0] == "Гарт" and b.encounter.second_wave_unit_paths[0] == deck.GART_UNIT, "ordinary deck uses the same unique Gart as F6 review")
		for actor in b.units:
			_check(floor.has_point(actor.position), "actor feet on accepted floor")
		if card.id in ["act2_watchtower_whistle", "act2_signal_horn"]:
			_check(b.encounter.enemy_unit_paths == PackedStringArray([deck.SCOUT, deck.SHIELD]) and b.objective_actor.visual_role == "road_scout" and b.objective_actor.uses_polished_enemy_art, "normal deck spawns the exact scout atlas on the same target")
			if card.id == "act2_watchtower_whistle":
				_check(b.objective_panel.text.contains("до свистка") and b.objective_panel.text.contains("Щитоносец →"), "Watchtower shows shield aim alongside timer")
		elif card.id == "act2_three_stone_knocks":
			_check(b.encounter.enemy_unit_paths == PackedStringArray([deck.SHIELD]) and b.encounter.second_wave_unit_paths == PackedStringArray([deck.CROSSBOW, deck.MEDIC]) and b.encounter.second_wave_hint.contains("«Поддержка»"), "normal deck reserves the medic and explains its counterplay")
			_check(b.role_notice.visible and b.role_notice.text.contains("В РЕЗЕРВЕ"), "reserve announced before shield fight")
			b._begin_wave_intermission()
			var lead: BattleUnit = b.units[0]
			var other: BattleUnit = b.units[1]
			lead.position = Vector2(440, 370)
			other.position = Vector2(300, 370)
			b.units[2].position = Vector2(180, 370)
			b._refresh_wave_briefing()
			_check(b.role_notice.visible and b.role_notice.text == "Цель арбалетчика · " + lead.display_name, "Knocks previews closest hero")
			lead.position.x = 220
			b._refresh_wave_briefing()
			_check(b.role_notice.text == "Цель арбалетчика · " + other.display_name, "Knocks updates aim after moving")
			var editor: OptionButton = b.combat_plan_controller.ui.priority
			_check(editor.get_item_text(3) == "Поддержка", "support priority matches editor")
			for hint: Label in [b.combat_plan_controller.ui.field_hint, b.combat_plan_controller.ui.board_hint]:
				_check(hint.text.contains("«Поддержка»") and hint.get_theme_font("font").get_string_size(hint.text, HORIZONTAL_ALIGNMENT_LEFT, -1, hint.get_theme_font_size("font_size")).x <= hint.size.x, "Knocks advice fits deployment views")
		elif card.id == "act2_white_dust":
			var left: BattleUnit = b.paired_melee
			var right: BattleUnit = b.paired_partner
			_check(left != right and left.position.x < right.position.x and left.visual_role == "road_deserter_crossbow" and right.visual_role == "road_deserter_crossbow", "Dust excludes the shield from paired fire")
			b.units[2].position = Vector2(220, 375)
			for upper in 2:
				b.units[upper].position = Vector2(440, 345)
				b.units[1 - upper].position = Vector2(440, 415)
				b._process_role_effects(0.0)
				_check(b.role_notice.visible and b.role_notice.text == "Левый арбалетчик → %s    Правый → %s" % [b.units[1 - upper].display_name, b.units[upper].display_name], "Dust exchanges targets")
			for hint: Label in [b.combat_plan_controller.ui.field_hint, b.combat_plan_controller.ui.board_hint]:
				_check(hint.text == b.encounter.planning_hint and hint.get_theme_font("font").get_string_size(hint.text, HORIZONTAL_ALIGNMENT_LEFT, -1, hint.get_theme_font_size("font_size")).x <= hint.size.x, "Dust advice fits")
			b.units[1].position.x = 300
			b._process_role_effects(0.0)
			_check(b.role_notice.text == "Оба арбалетчика → " + b.units[0].display_name, "Dust shared aim")
			for first: BattleUnit in [left, right]:
				first.alive = false
				b._update_pair_notice()
				_check(b.role_notice.visible and b.role_notice.text == "Арбалетчик → " + b.units[0].display_name, "Dust loses either shooter")
				first.alive = true
				b._update_pair_notice()
			left.alive = false
			right.alive = false
			b._update_pair_notice()
			_check(not b.role_notice.visible, "Dust clears both names with shield still alive")
			left.alive = true
			right.alive = true
		elif card.id == "act2_pine_marks":
			_check(b.paired_melee.position.x < b.paired_partner.position.x and b.encounter.enemy_unit_paths == PackedStringArray([deck.CROSSBOW, deck.CROSSBOW]), "Pines distinct shooters")
			b.units[2].position = Vector2(220, 370)
			for upper in 2:
				b.units[upper].position = Vector2(440, 335)
				b.units[1 - upper].position = Vector2(440, 405)
				b._process_role_effects(0.0)
				_check(b.role_notice.visible and b.role_notice.text == "Левый арбалетчик → %s    Правый → %s" % [b.units[1 - upper].display_name, b.units[upper].display_name], "Pines split and swap")
				_check(b.role_notice.get_theme_font("font").get_string_size(b.role_notice.text, HORIZONTAL_ALIGNMENT_LEFT, -1, b.role_notice.get_theme_font_size("font_size")).x <= 750, "Pines line fits")
			b.units[1].position.x = 300
			b._process_role_effects(0.0)
			_check(b.role_notice.text == "Оба арбалетчика → " + b.units[0].display_name, "Pines shared target")
		elif card.id == "act2_flour_on_boots":
			_check(b.paired_partner.position.y < b.paired_melee.position.y and b.encounter.enemy_unit_paths == PackedStringArray([deck.CROSSBOW, deck.SHIELD]), "Flour guards match far and near lanes")
			b.units[2].position = Vector2(220, 375)
			for far_index in 2:
				b.units[far_index].position = Vector2(440, 335)
				b.units[1 - far_index].position = Vector2(440, 415)
				b._process_role_effects(0.0)
				_check(b.role_notice.visible and b.role_notice.text == "ЩИТОНОСЕЦ → " + b.units[1 - far_index].display_name + "    АРБАЛЕТЧИК → " + b.units[far_index].display_name, "Flour splits aim and follows lane swap")
			b.units[0].position.x = 275
			b._process_role_effects(0.0)
			_check(b.role_notice.text == "ЩИТОНОСЕЦ → " + b.units[1].display_name + "    АРБАЛЕТЧИК → " + b.units[1].display_name, "Flour concentrated aim")
		elif card.id == "act2_mill_channel":
			_check(b.encounter.enemy_unit_paths == PackedStringArray([deck.SHIELD, deck.CROSSBOW]), "Mill preserves shield and crossbow")
			for lead in 3:
				for i in 3:
					b.units[i].position = Vector2(440 - 100 * ((i - lead + 3) % 3), 370)
				b._process_role_effects(0.0)
				var hero_name: String = b.units[lead].display_name
				_check(b.role_notice.visible and b.role_notice.text == "ЩИТОНОСЕЦ → " + hero_name + "    АРБАЛЕТЧИК → " + hero_name, "Mill updates both targets")
			for hint: Label in [b.combat_plan_controller.ui.field_hint, b.combat_plan_controller.ui.board_hint]:
				_check(hint.text.contains("в упор") and hint.get_theme_font("font").get_string_size(hint.text, HORIZONTAL_ALIGNMENT_LEFT, -1, hint.get_theme_font_size("font_size")).x <= hint.size.x, "Mill advice fits both views")
			var shooter: BattleUnit = b.paired_partner
			var original_pos := shooter.position
			shooter.position.x = floor.end.x - shooter.body_radius
			for hz in [30, 60, 120]:
				_check(not shooter._can_move_in_direction(Vector2.RIGHT, 1.0 / hz), "Mill blocks retreat at platform end")
			shooter.position = original_pos
		elif card.id == "act2_sack_under_canvas":
			for lead in 3:
				for i in 3:
					b.units[i].position = Vector2(440 - 100 * ((i - lead + 3) % 3), 370)
				b._process_role_effects(0.0)
				var front_name: String = b.units[lead].display_name
				_check(b.role_notice.visible and b.role_notice.text == "РУБАКА → " + front_name + "    ЩИТОНОСЕЦ → " + front_name, "Sack tracks both opening targets")
			for hint: Label in [b.combat_plan_controller.ui.field_hint, b.combat_plan_controller.ui.board_hint]:
				_check(hint.text.contains("одной цели") and hint.get_theme_font("font").get_string_size(hint.text, HORIZONTAL_ALIGNMENT_LEFT, -1, hint.get_theme_font_size("font_size")).x <= hint.size.x, "Sack advice fits both views")
			_check(b.encounter.enemy_unit_paths == PackedStringArray([deck.CLEAVER, deck.SHIELD]) and b.role_notice.text.contains("РУБАКА"), "ordinary deck cleaver and warning")
		elif card.id == "act2_snare_on_trail":
			_check(b.encounter.enemy_unit_paths == PackedStringArray([deck.TRAPPER, deck.SHIELD]) and is_instance_valid(b.trap_marker) and b.trap_marker.visible and b.role_notice.text.contains("СИЛОК"), "ordinary deck trapper visible before battle")
		elif card.id == "act2_burning_hay":
			_check(b.encounter.enemy_unit_paths == PackedStringArray([deck.SHIELD]) and b.encounter.second_wave_unit_paths == PackedStringArray([deck.FIREPOT]) and b.encounter.second_wave_hint.contains("горшки"), "ordinary deck firepot reserve and counterplay")
			_check(b.role_notice.visible and b.role_notice.text.contains("РЕЗЕРВЕ"), "firepot announced before first wave")
			b._begin_wave_intermission()
			var primary: BattleUnit = b.units[0]
			var neighbor: BattleUnit = b.units[1]
			primary.position = Vector2(440, 370)
			neighbor.position = Vector2(368, 370)
			b.units[2].position = Vector2(200, 370)
			b._refresh_wave_briefing()
			_check(b.role_notice.visible and b.role_notice.text.contains(primary.display_name) and b.role_notice.text.contains(neighbor.display_name) and not b.role_notice.text.contains(b.units[2].display_name), "firepot preview includes only allies at most 72 px from first target")
			neighbor.position.x -= 1
			b._refresh_wave_briefing()
			_check(not b.role_notice.visible, "firepot warning clears at 73 px")
			neighbor.position.x += 1
			b._refresh_wave_briefing()
			_check(b.role_notice.visible, "moving back to the edge restores the warning")
			for hint: Label in [b.combat_plan_controller.ui.field_hint, b.combat_plan_controller.ui.board_hint]:
				_check(hint.text.contains("поджигатель") and hint.text.contains("Рыцаря") and hint.get_theme_font("font").get_string_size(hint.text, HORIZONTAL_ALIGNMENT_LEFT, -1, hint.get_theme_font_size("font_size")).x <= hint.size.x, "Burning Hay advice fits deployment views")
		elif card.id == "act2_two_captains_yard":
			_check(b.encounter.enemy_unit_paths == PackedStringArray([deck.SHIELD, deck.BANNER]) and b.encounter.second_wave_unit_paths == PackedStringArray([deck.CROSSBOW, deck.CROSSBOW]) and is_instance_valid(b.banner_actor) and b.banner_actor.uses_polished_enemy_art and b.banner_actor.is_support_role(), "ordinary deck banner and unchanged reserve")
			var front: BattleUnit = b.units[0]
			var rear: BattleUnit = b.units[1]
			b._begin_wave_intermission()
			front.position = Vector2(400, 406)
			rear.position = Vector2(240, 334)
			b.units[2].position = Vector2(180, 390)
			b._refresh_wave_briefing()
			_check(b.role_notice.visible and b.role_notice.text == "Общая цель арбалетчиков · " + front.display_name, "Yard replaces banner notice with shared opening target")
			rear.position.x = 400
			b._refresh_wave_briefing()
			_check(b.role_notice.text == "Ближний арбалетчик → %s    Дальний → %s" % [front.display_name, rear.display_name], "Yard updates both targets after repositioning")
			var notice: Label = b.role_notice
			_check(notice.get_theme_font("font").get_string_size(notice.text, HORIZONTAL_ALIGNMENT_LEFT, -1, notice.get_theme_font_size("font_size")).x <= 750, "Yard preview fits existing notice")
			for hint: Label in [b.combat_plan_controller.ui.field_hint, b.combat_plan_controller.ui.board_hint]:
				_check(hint.text.contains("два арбалетчика") and hint.get_theme_font("font").get_string_size(hint.text, HORIZONTAL_ALIGNMENT_LEFT, -1, hint.get_theme_font_size("font_size")).x <= hint.size.x, "Yard second wave fits both planning views")
		elif card.id == "act2_broken_signpost":
			for lead in 3:
				for i in 3:
					b.units[i].position = Vector2(440 - 100 * ((i - lead + 3) % 3), 370)
				b._process_role_effects(0.0)
				var name_at_front: String = b.units[lead].display_name
				_check(b.role_notice.visible and b.role_notice.text == "КОПЕЙЩИК → " + name_at_front + "    АРБАЛЕТЧИК → " + name_at_front, "Signpost follows the nearest hero")
			for hint: Label in [b.combat_plan_controller.ui.field_hint, b.combat_plan_controller.ui.board_hint]:
				_check(hint.text == b.encounter.planning_hint and hint.text.contains("ближайшего"), "Signpost opening advice in both views")
			_check(b.encounter.enemy_unit_paths == PackedStringArray([deck.CROSSBOW, deck.SPEARMAN]) and b.role_notice.text.contains("КОПЕЙЩИК"), "ordinary deck crossbow and spear")
		elif card.id == "act2_night_collectors":
			_check(b.paired_partner == b.objective_actor and b.paired_melee.visual_role == "road_cutthroat", "Collectors keep the timed carrier distinct from the hunter")
			b.units[0].position = Vector2(440, 370)
			for near_index in [1, 2]:
				b.units[near_index].position = Vector2(340, 370)
				b.units[3 - near_index].position = Vector2(220, 370)
				b._process_role_effects(0.0)
				_check(b.role_notice.visible and b.role_notice.text == "ГОЛОВОРЕЗ → %s    СБОРЩИК → %s" % [b.units[near_index].display_name, b.units[0].display_name], "Collectors preview nearest ranged hero and shield target")
			b.combat_elapsed = 11.0
			b._update_objective()
			_check(b.objective_panel.text.contains("ПАЁК ПОТЕРЯН") and not b.objective_recovered, "Collectors deadline is exclusive")
			b.combat_elapsed = 0.0
			b._update_objective()
			_check(b.encounter.enemy_unit_paths == PackedStringArray([deck.CUTTHROAT, deck.SHIELD]) and b.objective_actor.visual_role == "royal_deserter_shield" and b.role_notice.text.contains("ГОЛОВОРЕЗ"), "ordinary deck cutthroat preserves runner")
		elif card.id == "act2_water_gate":
			_check(b.encounter.enemy_unit_paths == PackedStringArray([deck.SPEARMAN]) and b.encounter.second_wave_unit_paths == PackedStringArray([deck.CROSSBOW]), "ordinary deck spear with unchanged reserve")
			_check(b.role_notice.visible and b.role_notice.text.contains("КОПЕЙЩИК"), "spear advice during first deployment")
			var planner: Node = b.combat_plan_controller
			var plan: Dictionary = planner.plans.knight.orders[0]
			plan.tactic = "defense"
			plan.target = weakref(b.units.back())
			plan.spawn_slot = 0
			b._begin_wave_intermission()
			_check(b.wave_intermission and not b.role_notice.visible, "spear advice clears at Water Gate intermission")
			_check(plan.target == null and not plan.has("spawn_slot") and plan.tactic == "defense", "reserve clears assigned spear without replacing the order")
			_check(b.placement_hint.text.contains("Арбалетчик") and b.placement_hint.text.contains("обороне"), "classic briefing explains the range risk")
			for hint: Label in [planner.ui.field_hint, planner.ui.board_hint]:
				_check(hint.text.contains("Натиск") and hint.text.contains("арбалетчика"), "Water Gate reserve advice in both deployment views")
				_check(hint.get_theme_font("font").get_string_size(hint.text, HORIZONTAL_ALIGNMENT_LEFT, -1, hint.get_theme_font_size("font_size")).x <= hint.size.x, "reserve advice fits its label")
		elif card.id == "act2_convoy_in_ditch":
			_check(b.paired_partner == b.objective_actor and b.paired_melee.visual_role == "road_cleaver", "Convoy timer tracks the carrier alone")
			for lead in 3:
				for i in 3:
					b.units[i].position = Vector2(440 - 100 * ((i - lead + 3) % 3), 370)
				b._process_role_effects(0.0)
				var front: String = b.units[lead].display_name
				_check(b.role_notice.visible and b.role_notice.text == "РУБАКА → " + front + "    НОСИЛЬЩИК → " + front, "Convoy updates both attackers")
			b.combat_elapsed = 9.0
			b._update_objective()
			_check(b.objective_panel.text.contains("ЗЕРНО ПОТЕРЯНО") and not b.objective_recovered, "Convoy expires exactly at nine seconds")
			b.combat_elapsed = 0.0
			b._update_objective()
			_check(b.encounter.enemy_unit_paths == PackedStringArray([deck.CLEAVER, deck.SHIELD]) and b.objective_actor.visual_role == "royal_deserter_shield", "ordinary deck cleaver preserves carrier")
		elif card.id == "act2_sealed_granary":
			for lead in 3:
				for i in 3:
					b.units[i].position = Vector2(440 - 100 * ((i - lead + 3) % 3), 370)
				b._process_role_effects(0.0)
				_check(b.role_notice.text.ends_with("Арбалетчик → " + b.units[lead].display_name), "Granary follows nearest target")
			var healer: BattleUnit = b.medic_actor
			var guard: BattleUnit = b.units[3]
			var shooter: BattleUnit = b.granary_crossbow
			var start_pos := guard.position
			_check(b._granary_wounded().is_empty(), "full health needs no healing")
			guard.hp -= 20
			shooter.hp -= 20
			healer.hp -= 20
			b.units[0].hp -= 20
			guard.position = healer.position - Vector2(205, 0)
			_check(b._granary_wounded() == PackedStringArray([guard.display_name, shooter.display_name]), "Granary names both wounded allies including range edge")
			guard.position.x -= 1
			_check(b._granary_wounded() == PackedStringArray([shooter.display_name]), "Granary excludes guard outside radius")
			guard.position = start_pos
			for actor: BattleUnit in [guard, shooter, healer, b.units[0]]:
				actor.hp += 20
			_check(b.encounter.enemy_unit_paths == PackedStringArray([deck.SHIELD, deck.MEDIC, deck.CROSSBOW]) and b.role_notice.text.contains("ЛЕКАРЬ"), "ordinary deck shield and medic")
		elif card.id == "act2_guard_change":
			_check(b.encounter.enemy_positions[1].y < b.encounter.alternate_enemy_positions[1].y, "crossbow lane matches selector")
			_check(b.encounter.planning_hint.contains("25%") and is_equal_approx(1.0 / deck.BANNER_INTERVAL_FACTOR, 1.25), "banner advice matches rate")
			_check(b.encounter.enemy_unit_paths == PackedStringArray([deck.SHIELD, deck.CROSSBOW, deck.BANNER]) and b.encounter.alternate_enemy_positions.size() == 3 and is_instance_valid(b.banner_actor), "ordinary deck banner with both formations")
		elif card.id == "act2_false_pass":
			for i in 3:
				b.units[i].position = Vector2(440 - i * 100, 370)
			b._process_role_effects(0.0)
			_check(b.role_notice.text == "ГОЛОВОРЕЗ → " + b.units[1].display_name + "    АРБАЛЕТЧИК → " + b.units[0].display_name, "False Pass split targets")
			b.units[2].position.x = 410
			b._process_role_effects(0.0)
			_check(b.role_notice.text.begins_with("ГОЛОВОРЕЗ → " + b.units[2].display_name), "False Pass follows closer mage")
			_check(b.encounter.enemy_unit_paths == PackedStringArray([deck.CROSSBOW, deck.CUTTHROAT]) and b.role_notice.text.contains("ГОЛОВОРЕЗ"), "ordinary deck crossbow and cutthroat")
		elif card.id == RUN.BOSS_ID:
			_check(b.role_notice.visible and b.role_notice.text.contains("ЩИТОНОСЕЦ →") and (b.role_notice.text.contains("ОБА АРБАЛЕТЧИКА →") or b.role_notice.text.contains("СТРЕЛКИ →")) and not b.role_notice.text.contains("ГАРТ"), "opening targets without premature axe warning")
			_check(b.encounter.second_wave_hint.contains("арбалетчик") == b.encounter.second_wave_unit_paths.has(deck.CROSSBOW), "Gart deployment matches reserve")
			var heroes := []
			for actor in b.units:
				if actor.team == 0:
					heroes.append(actor)
			heroes[0].position = Vector2(300, 370)
			heroes[1].position = Vector2(372, 370)
			heroes[2].position = Vector2(500, 370)
			b.wave_intermission = true
			b._update_gart_notice()
			_check(b.role_notice.visible and b.role_notice.text.contains(heroes[0].display_name) and b.role_notice.text.contains(heroes[1].display_name), "axe edge includes both names at 72")
			heroes[1].position.x += 1
			b._update_gart_notice()
			_check(not b.role_notice.visible, "withdraw warning at 73")
			b.wave_intermission = false
		else:
			_check(not is_instance_valid(b.role_notice) and not is_instance_valid(b.trap_marker) and not is_instance_valid(b.banner_actor), "no extra role effects in unrelated ordinary encounters")
		if card.fight.has("target"):
			var enemies: Array[BattleUnit] = []
			for actor in b.units:
				if actor.team == 1:
					enemies.append(actor)
			_check(b.objective_actor == enemies[int(card.fight.target)] and b.objective_panel.text.contains("%.1f" % float(card.fight.time)), "same intercept target and duration")
		for child in b.find_children("*", "AudioStreamPlayer", true, false):
			var player := child as AudioStreamPlayer
			player.stop()
			player.stream = null
		host.battle = null
		host._show_start()
		await process_frame
		_check(host.start_review(3, 713), "fresh preview state")

func _validate_encounter(card: Dictionary) -> void:
	if card.fight.get("native", false):
		var source := load("res://resources/cards/%s.tres" % card.id) as RunCardData
		var encounter := load(source.target_path) as EncounterData
		_check(encounter != null and encounter.encounter_id == card.id, "reuse native fight")
		return
	var battle := (load(DECK_BATTLE) as Script).new() as Control
	battle.set("road_card", card)
	battle.set("road_facts", {})
	var data := battle.call("_load_selected_encounter") as EncounterData
	_check(data.enemy_unit_paths.size() == data.enemy_positions.size(), "authored formation")
	for path in data.enemy_unit_paths + data.second_wave_unit_paths:
		var unit := load(path) as UnitData
		var expected_roles: Array[String] = ["royal_deserter_shield", "road_deserter_crossbow"]
		if card.id in ["act2_watchtower_whistle", "act2_signal_horn"]:
			expected_roles.append("road_scout")
		elif card.id in ["act2_three_stone_knocks", "act2_sealed_granary"]:
			expected_roles.append("road_field_medic")
		elif card.id in ["act2_sack_under_canvas", "act2_convoy_in_ditch"]:
			expected_roles.append("road_cleaver")
		elif card.id == "act2_snare_on_trail":
			expected_roles.append("road_trapper")
		elif card.id == "act2_burning_hay":
			expected_roles.append("road_firepot")
		elif card.id in ["act2_two_captains_yard", "act2_guard_change"]:
			expected_roles.append("road_banner")
		elif card.id in ["act2_broken_signpost", "act2_water_gate"]:
			expected_roles.append("road_spearman")
		elif card.id in ["act2_night_collectors", "act2_false_pass"]:
			expected_roles.append("road_cutthroat")
		_check(unit != null and unit.visual_role in expected_roles, "living actor on scoped card " + card.id)
	battle.free()

func _check_links(model: RefCounted, state: Node) -> void:
	state.reset_run()
	state.choose_protagonist("knight")
	state.gold = 40
	model.setup(0)
	model.active = RUN.CATALOG.data[4]
	model.resolve_event(state, "wager")
	_check(model.debt == 9 and state.gold == 46 and model.facts.has("wheel"), "wager actual advance")
	model.active = RUN.CATALOG.data[1]
	model.resolve_fight(state, true, false)
	_check(model.debt == 0 and state.gold == 46, "next battle repays promised gold")
	model.active = RUN.CATALOG.data[31]
	_check(not model.resolve_event(state, "fix").is_empty() and model.facts.has("transport"), "wheel unlocks transport")
	model.active = RUN.CATALOG.data[5]
	model.resolve_event(state, "pay_for_family")
	model.active = RUN.CATALOG.data[26]
	_check(not model.facts.has("grain_proof") and model.options(state)[0].gold == -5, "witness gives clue only")
	model.resolve_event(state, "check")
	_check(model.facts.has("grain_proof"), "verification unlocks proof")
	model.active = RUN.BOSS
	model.resolve_fight(state, true, false)
	_check(model.finish(state, "divide") and not model.finish(state, "city"), "verified divided ending commits once")

func _fight(battle: Control) -> bool:
	var gart_battle: bool = battle.encounter.encounter_id == RUN.BOSS_ID
	if gart_battle:
		Engine.time_scale = 1.0
		# Send the ranger down the near lane to hunt the two crossbows.
		var opening := {"knight": Vector2(490, 375), "ranger": Vector2(535, 428), "mage": Vector2(440, 310)}
		for hero: BattleUnit in battle.units:
			if hero.team == 0 and opening.has(hero.visual_role):
				hero.position = hero._clamp_to_placement_regions(opening[hero.visual_role])
				hero.z_index = int(hero.position.y)
		preload("res://scripts/battle/planning/battle_plan_presets.gd").apply(battle.combat_plan_controller.plans, "hunt")
	battle.combat_plan_controller.start_planned_battle()
	var deadline := Time.get_ticks_msec() + (60000 if battle.encounter.encounter_id == RUN.BOSS_ID else 30000)
	while not battle.battle_finished and Time.get_ticks_msec() < deadline:
		if battle.wave_intermission:
			if gart_battle:
				# Use the readable counterplay instead of the old always-assault
				# fixture; no synthetic health, rewards, damage or wins.
				battle.formation_order_button.pressed.emit()
				preload("res://scripts/battle/planning/battle_plan_presets.gd").apply(battle.combat_plan_controller.plans, "assault")
				var positions := {"knight": Vector2(510, 372), "ranger": Vector2(492, 428), "mage": Vector2(476, 312)}
				for hero: BattleUnit in battle.units:
					if hero.team == 0 and hero.alive and positions.has(hero.visual_role):
						print("ROUTE_GART_WAVE2 ", hero.visual_role, " hp=", hero.hp, "/", hero.max_hp)
						hero.position = hero._clamp_to_placement_regions(positions[hero.visual_role])
						hero.z_index = int(hero.position.y)
			battle.fight_button.pressed.emit()
		await process_frame
	if gart_battle:
		for actor: BattleUnit in battle.units:
			if actor.team == 0 or actor.visual_role == "gart":
				print("ROUTE_GART_RESULT ", actor.visual_role, " hp=", actor.hp, "/", actor.max_hp)
	return _check(battle.battle_finished and root.get_node("RunState").last_battle_won, "natural victory: " + battle.encounter.encounter_id)
