extends Control
## End-to-end F6 act with real offers, native battles and one in-memory party.

const RUN := preload("res://scripts/core/act2_southern_road_run.gd")
const CAMPAIGN_ENTRY := preload("res://scripts/core/act2_campaign_entry.gd")
const CAMPAIGN_SAVE := preload("res://scripts/core/act2_campaign_save.gd")
const ROUTER := preload("res://scripts/core/scene_router.gd")
const TABLE := preload("res://scenes/dev/act2_roadside_table.tscn")
const BATTLE := preload("res://scenes/battle/battle.tscn")
const DECK_BATTLE := preload("res://scripts/dev/act2_deck_battle.gd")
const RED_BATTLE := preload("res://scripts/dev/act2_red_sails_battle.gd")
const RED_RULES := preload("res://scripts/event/act2_red_sails_rules.gd")
const TRAVEL_BATCH1 := preload("res://scripts/dev/act2_travel_batch1_player.gd")
const TRAVEL_BATCH2 := preload("res://scripts/dev/act2_travel_batch2_player.gd")
const TRAVEL_BATCH3_FILM := preload("res://scripts/travel/act2_batch3_motion.gd")
const TRAVEL_BATCH4_FILM := preload("res://scripts/travel/act2_batch4_motion.gd")
const TRAVEL_BATCH5_FILM := preload("res://scripts/travel/act2_batch5_motion.gd")
const TRAVEL_BATCH6_FILM := preload("res://scripts/travel/act2_batch6_motion.gd")
const TRAVEL_BATCH7_FILM := preload("res://scripts/travel/act2_batch7_motion.gd")
const TRAVEL_BATCH8_FILM := preload("res://scripts/travel/act2_batch8_motion.gd")
const RED_TRAVEL := preload("res://scripts/dev/act2_red_sails_travel.gd")
const ART := preload("res://scripts/ui/card_art_catalog.gd")
const CARD_SKIN := preload("res://scripts/ui/card_ds3_skin.gd")
const OFFER_COPY := preload("res://scripts/table/table_offer_skin.gd")
const CHAPEL := preload("res://scripts/table/chapel_face.gd")
const CHAPEL_READER := preload("res://scripts/table/chapel_reader.gd")
const SOUTHERN_PRINT := preload("res://scripts/table/southern_print.gd")
const PRINTED_PREVIEWS := preload("res://scripts/ui/act2_printed_previews.gd")
const READER := preload("res://scenes/table/card_lore_inspect.tscn")
const GART_MILL := preload("res://assets/pixel/intro/act2_gateway/gart_mill.webp")
const CHAPTER_PLATES := [
	"res://assets/pixel/table/act2_roadside/roadside_background.webp",
	"res://assets/pixel/act2_red_sails/crossing.webp",
	"res://assets/pixel/act2_red_sails/market.webp",
]
const SKIN := preload("res://scripts/ui/event_choice_skin.gd")
const CHOICE_VIEW := preload("res://scripts/ui/event_choice_presentation.gd")
const TABLE_CHROME := preload("res://scripts/table/table_ds3_pass.gd")
const HUD := preload("res://scripts/ui/hud_visual_v2.gd")
const NAV := preload("res://scripts/table/table_navigation_v5.gd")
const FATE := preload("res://scenes/table/fate_spread_overlay.tscn")
const SQUAD := preload("res://scenes/table/squad_status.tscn")
const HANGING := preload("res://scripts/memory/road_hanging.gd")
const TAPESTRY := preload("res://scripts/memory/road_tapestry.gd")
const RESULT_STYLE := preload("res://scripts/battle/battle_result_visual.gd")
const MENU := preload("res://scripts/ui/system_dialog.gd")
const SAVE := preload("res://scripts/core/run_save_service.gd")
const MEMORY := preload("res://scripts/memory/memory_profile.gd")
const ARCHIVE := preload("res://scripts/core/wizard_archive.gd")
const ROLES := {"knight":"Рыцарь", "ranger":"Следопыт", "mage":"Маг"}
# Four chapter anchors, not random dialogue or new narrative facts.
const CHAPTER_WIZARD_LINES := {
	1: "«Смотри: Гарт раздаёт хлеб у мельницы. Пока дорога в город открыта.»",
	5: "«Люди Гарта открыли переправу. Теперь даже рыбаки платят. Вот тебе и сделка.»",
	9: "«С ярмарки уходят семьи. Гарт держит обоз и возчиков у заставы. Ставки растут.»",
	13: "«Гарт хочет гарантий для деревень. Ты требуешь отпустить людей. Последняя карта.»",
}
# Only the committed fourth card can color the crossing introduction.
const CROSSING_REPLIES := {
	"act2_fisher_smokehouse": {
		"meal": "«Сыт? Гарт на переправе берёт свою долю с каждой сети.»",
		"boat": "«Ты заплатил рыбаку за лодку. А рыбак платит Гарту за переправу.»",
		"pass": "«Сберёг монеты? На переправе Гарта их как раз сосчитают.»",
	},
	"act2_two_uniforms": {
		"victory": "«С двумя справился. А сколько их у Гарта на переправе?»",
	},
}
const CHOICE_REQUIREMENTS := {
	"repair_iron": "Требуется железо кузнеца",
	"wheel": "Нужно запасное колесо",
	"guide": "Требуется проводник",
	"toll_book": "Требуется запись о поборах",
	"debt_list": "Требуется список должников",
	"road_crew": "Требуется дорожная бригада",
}
const RIVER_PLATES := {
	RED_RULES.LEDGER: "warehouse", RED_RULES.HEALER: "infirmary",
	RED_RULES.RECEIPT: "crossing", RED_RULES.MARKET: "market"
}

var route := RUN.new()
var state: Node
var screen: Control
var battle: Control
var formation: OptionButton
var phase := ""
var last_message := ""
var active_seed := 0
# Exact Act I checkpoint retained separately from the active Act II route.
var campaign_source: Dictionary = {}
var campaign_persisted: Dictionary = {}
var campaign_entry_error := ""
# Enabled exclusively by the production campaign wrapper before _ready.
var campaign_live := false
var campaign_formation := 0
var campaign_battle_phase := ""
var campaign_battle_id := ""
var campaign_battle_message := ""
var table_view: Control
var _table_modal: Control
var _return_focus: Control
var table_audio: Node
const ROAD_VIEW := preload("res://scripts/table/road_presentation.gd")
var road_view: ROAD_VIEW
var _offer_paint: Control
var _offer_conditions := ""

func _ready() -> void:
	state = get_node_or_null("/root/RunState")
	table_audio = preload("res://scripts/table/table_audio.gd").new()
	add_child(table_audio)
	if campaign_live and get_parent().scene_file_path == SAVE.CAMPAIGN and get_tree().get_script() == null \
			and not get_tree().root.has_node("QAHubSession") and ROAD_VIEW.View.available():
		road_view = ROAD_VIEW.new()
		road_view.name = "RoadPresentation"
		add_child(road_view)
	_show_start()

func _safe() -> bool:
	if state == null: return false
	if campaign_live: return not SAVE.instance().path.is_empty()
	return SAVE.instance().path.is_empty() and MEMORY.instance().path.is_empty() and ARCHIVE.instance().path.is_empty()

func _new_screen(next: String) -> void:
	if road_view != null:
		road_view.leave_screen()
	_offer_paint = null
	_table_modal = null
	table_view = null
	if is_instance_valid(screen):
		remove_child(screen)
		screen.queue_free()
	phase = next
	screen = Control.new()
	add_child(screen)
	screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

# Explicit isolated fixtures for player review, not a natural draw or campaign.
const REVIEW_CASES := [
	{"id": "act2_salt_for_flour", "title": "Рынок · реликвии", "fact": ""},
	{"id": "act2_salt_for_flour", "title": "Рынок · мельница восстановлена", "fact": "mill_repaired"},
	{"id": "act2_sealed_granary", "title": "Амбар · расстановка", "fact": ""},
	{"id": "act2_signal_horn", "title": "Рог · обычный дозор", "fact": ""},
	{"id": "act2_signal_horn", "title": "Рог · дозор с вышки сорван", "fact": "quiet_road"},
]
var review_case_index := -1

func _show_start() -> void:
	review_case_index = -1
	_new_screen("setup")
	_mount_table()
	var panel := _panel(Rect2(250, 230, 780, 418))
	_label(panel, "ЮЖНАЯ ДОРОГА · АКТ II", Rect2(24, 17, 732, 52), 31)
	if not _safe():
		_label(panel, "Запустите сцену отдельно через F6.", Rect2(24, 96, 732, 60), 20)
		return
	_label(panel, "Двенадцать выборов на дороге. Гарт ждёт у городских ворот.", Rect2(34, 84, 712, 57), 19)
	var party := OptionButton.new()
	party.position = Vector2(394, 169)
	party.size = Vector2(186, 50)
	for pick in ["Один герой", "Два героя", "Три героя"]:
		party.add_item(pick)
	party.select(2)
	panel.add_child(party)
	RESULT_STYLE._style_action(party, Rect2(394, 169, 186, 50), false, 17, true)
	var protagonist := OptionButton.new()
	protagonist.name = "ReviewProtagonist"
	for title in ["Рыцарь", "Следопыт", "Маг"]:
		protagonist.add_item(title)
	panel.add_child(protagonist)
	protagonist.position = Vector2(200, 169)
	protagonist.size = Vector2(186, 50)
	RESULT_STYLE._style_action(protagonist, Rect2(200, 169, 186, 50), false, 17, true)
	# Explicit F6-only opt-in. Production entry and Continue are unchanged.
	var favors := CheckButton.new()
	favors.name = "RoadFavorsPreview"
	favors.text = "Решения и развитие · эксперимент"
	favors.position = Vector2(170, 226)
	favors.size = Vector2(440, 36)
	favors.button_pressed = false
	panel.add_child(favors)
	_button(panel, "НАЧАТЬ ЗАБЕГ", Rect2(200, 276, 380, 57), func(): start_review(party.selected + 1, randi(), favors.button_pressed, state.HERO_ROLES[protagonist.selected]))
	var review := OptionButton.new()
	review.name = "ReviewCase"
	for item in REVIEW_CASES:
		review.add_item(item.title)
	panel.add_child(review)
	RESULT_STYLE._style_action(review, Rect2(24, 350, 440, 43), false, 16, true)
	review.tooltip_text = "Одна контрольная карта, не обычный забег. Факты в названии заданы для проверки. Переключатель эксперимента действует и здесь."
	var open := _button(panel, "ПРОВЕРИТЬ КАРТУ", Rect2(474, 350, 282, 43), func(): start_review(party.selected + 1, 713, favors.button_pressed, state.HERO_ROLES[protagonist.selected], review.selected), false)
	open.name = "ReviewCaseOpen"
	open.tooltip_text = review.tooltip_text

func start_review(count: int, route_seed: int, favors: bool = false, protagonist: String = "knight", review_index: int = -1) -> bool:
	if campaign_live or not _safe() or phase != "setup" or not campaign_source.is_empty() or count < 1 or count > 3 or review_index < -1 or review_index >= REVIEW_CASES.size():
		return false
	var fixture: Dictionary = {}
	if review_index >= 0:
		for card in RUN.CATALOG.data:
			if card.id == REVIEW_CASES[review_index].id:
				fixture = card
				break
		if fixture.is_empty():
			return false
	state.reset_run()
	if not state.choose_protagonist(protagonist):
		return false
	for role: String in state.HERO_ROLES:
		if state.get_party_size() >= count:
			break
		if role != protagonist and not state.recruit_companion(role, "Состав пробного забега Южной дороги"):
			return false
	state.gold = 40
	route.setup(route_seed)
	route.road_favors_enabled = favors
	route.market_build_choices_enabled = favors
	active_seed = route_seed
	last_message = ""
	review_case_index = review_index
	if review_index >= 0:
		var fact: String = REVIEW_CASES[review_index].fact
		if not fact.is_empty():
			route.facts[fact] = true
		route.offered.append(fixture)
		if not route.choose(fixture.id):
			return false
		_show_card()
	else:
		_show_offers()
	return true

## F6 stays in-memory; production commits the new road to the campaign slot.
func start_from_checkpoint(checkpoint: Dictionary, route_seed: int) -> bool:
	campaign_entry_error = ""
	if not _safe() or phase != "setup" or not campaign_source.is_empty():
		campaign_entry_error = "Переход доступен только один раз."
		return false
	var prepared := CAMPAIGN_ENTRY.prepare(state, checkpoint)
	if not prepared.error.is_empty():
		campaign_entry_error = prepared.error
		return false
	# The complete preparation succeeded before the first mutation.
	var previous: Dictionary = SAVE.new().snapshot(state).state
	var previous_uid: String = MEMORY.instance().run_uid
	campaign_source = prepared.handoff.checkpoint
	campaign_persisted=campaign_source
	SAVE.new().restore_values(state, prepared.values)
	state.set_meta("battle_plan_drafts", {})
	if state.has_meta("build_feedback"):
		state.remove_meta("build_feedback")
	if MEMORY.instance().run_uid != campaign_source.memory_run:
		MEMORY.instance().restore_run(campaign_source.memory_run)
	# Route.setup only modifies the Act II dealer, never the carried RunState.
	route.setup(route_seed)
	active_seed = route_seed
	last_message = ""
	if campaign_live and not _commit_campaign("offer", ""):
		SAVE.new().restore_values(state,previous)
		MEMORY.instance().restore_run(previous_uid)
		campaign_source = {}
		campaign_persisted = {}
		campaign_entry_error = SAVE.instance().error_message
		return false
	if campaign_live:
		SAVE.instance().loading=false
		SAVE.instance().resume_phase=""
	_show_offers()
	return true

func resume_campaign(data: Dictionary) -> bool:
	if not campaign_live or not _safe() or phase!="setup" or not campaign_source.is_empty() or not CAMPAIGN_SAVE.validate(data,state):
		return false
	campaign_source=data.source.duplicate(true)
	campaign_persisted=data.duplicate(true)
	SAVE.instance().loading=false
	SAVE.instance().resume_phase=""
	ARCHIVE.instance().observe_act2_checkpoint(data)
	SAVE.new().restore_values(state,data.state)
	state.set_meta("battle_plan_drafts",{})
	if state.has_meta("build_feedback"): state.remove_meta("build_feedback")
	MEMORY.instance().restore_run(data.memory_run)
	CAMPAIGN_SAVE.restore_route(route,data.road)
	active_seed=data.road.seed
	last_message=data.message
	campaign_formation=data.formation
	match data.phase:
		"offer": _show_offers()
		"card": _show_card()
		"last_deal":
			_show_card()
			_open_battle()
		"epilogue": _show_ending()
		"done": _show_end(route.boss_won,last_message)
	return true

func _transaction() -> Dictionary:
	return {"state":SAVE.new().snapshot(state).state,"road":CAMPAIGN_SAVE.route_snapshot(route),
		"formation":campaign_formation,"message":last_message}

func _rollback(transaction: Dictionary) -> void:
	SAVE.new().restore_values(state,transaction.state)
	CAMPAIGN_SAVE.restore_route(route,transaction.road)
	campaign_formation=transaction.formation
	last_message=transaction.message

func _commit_campaign(next: String, message: String) -> bool:
	if not campaign_live: return true
	# Materialize the next pair once before writing; resume never rerolls.
	if next=="offer": route.deal()
	if not SAVE.instance().write_campaign(state,campaign_source,route,next,message,campaign_formation,campaign_persisted):
		return false
	campaign_persisted=SAVE.instance().last_written_campaign.duplicate(true)
	return true

func _show_save_error() -> void:
	var notice:=screen.get_node_or_null("CampaignSaveError") as Label
	if notice==null:
		notice=Label.new()
		notice.name="CampaignSaveError"
		notice.position=Vector2(170,5)
		notice.size=Vector2(940,38)
		notice.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
		notice.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		notice.add_theme_color_override("font_color",Color("ffb2a2"))
		notice.add_theme_color_override("font_outline_color",Color.BLACK)
		notice.add_theme_constant_override("outline_size",5)
		notice.mouse_filter=Control.MOUSE_FILTER_IGNORE
		notice.z_index=100
		screen.add_child(notice)
	notice.text="Не сохранено: "+SAVE.instance().error_message+" · повторите действие."

# The persisted checkpoint is written at every data boundary; pause does not
# serialize partial animation or combat. During a committed film, save/exit
# simply uses the already persisted next offer.
func campaign_checkpoint_available() -> bool:
	return campaign_live and not campaign_source.is_empty() and (phase in ["offer","card","travel","epilogue","done"] or (phase=="battle" and not campaign_battle_phase.is_empty()))

func campaign_checkpoint() -> bool:
	if not campaign_checkpoint_available(): return false
	var data: Dictionary=SAVE.instance().read_slot(state)
	return not data.is_empty() and data.version==SAVE.CAMPAIGN_SCHEMA and data==campaign_persisted

func _mount_table() -> void:
	var table := TABLE.instantiate() as Control
	screen.add_child(table)
	table.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	table.get_node("ReviewLegend").hide()
	table.set_process_unhandled_key_input(false)
	if road_view != null and phase != "setup":
		road_view.present(table, route.remaining.size(), _rejected_count(), null, "", "", route.history.size()+1)

func _mount_offer_table(slot: int, excerpt: String, chapter_line: bool) -> void:
	# The packed Act I Table is the shared visual template. Its root controller
	# is removed BEFORE entering the tree; no Act I deals, awards or saves run.
	table_view = (load("res://scenes/table/table.tscn") as PackedScene).instantiate() as Control
	table_view.set_script(null)
	table_view.name = "SharedTableChrome"
	table_view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	table_view.get_node("WizardBackdrop").hide()
	table_view.get_node("Cards").hide()
	table_view.get_node("WagerOverlay/Root").hide()
	table_view.get_node("TableSpreadVisual").set_process(false)
	table_view.get_node("TableAudio").free()
	screen.add_child(table_view)
	table_view.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var roadside := TABLE.instantiate() as Control
	roadside.foreground_texture = load("res://assets/pixel/table/d416_clean_center/table_clean.webp") as Texture2D
	roadside.mouse_filter = Control.MOUSE_FILTER_IGNORE
	table_view.add_child(roadside)
	table_view.move_child(roadside, 1)
	roadside.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	roadside.get_node("ReviewLegend").hide()
	roadside.set_process_unhandled_key_input(false)
	var conditions: String = state.get_run_condition_text()
	if route.debt > 0:
		conditions += (" • " if not conditions.is_empty() else "") + "ДОЛГ ДОРОГИ: %d" % route.debt
	_offer_paint = roadside
	_offer_conditions = conditions
	TABLE_CHROME.apply(table_view, "БОСС" if slot == 13 else "КАРТА %d/12" % slot, conditions)
	CARD_SKIN.apply_table_backs(table_view)
	var wizard := table_view.get_node("WizardLine") as Label
	wizard.text = excerpt
	HUD.fit_wizard_line(wizard)
	var speaker := table_view.get_node("WizardLinePanel/Speaker") as Label
	speaker.text = "ВОЛШЕБНИК" if chapter_line else "ИТОГ"
	# The chapter narration must not erase the preceding actual outcome.
	if chapter_line and not last_message.is_empty():
		wizard.tooltip_text = "Предыдущая карта: " + last_message
		wizard.mouse_filter = Control.MOUSE_FILTER_PASS
	table_view.get_node("DeckCount").text = "%02d" % maxi(0, route.remaining.size() - (0 if slot == 13 else route.offered.size()))
	table_view.get_node("DiscardCount").text = "%02d" % _rejected_count()
	table_view.get_node("CardInspectHint").text = "ПКМ ПО КАРТЕ — ЧИТАТЬ ПОДРОБНЕЕ"
	# Use the same exact navigation props and native overlays as the castle.
	var squad := table_view.get_node("SquadButton") as Button
	NAV.apply(squad, "squad")
	squad.pressed.connect(_show_squad)
	var archive := Button.new()
	archive.name = "ArchiveGrimoire"
	table_view.add_child(archive)
	NAV.apply(archive, "archive")
	archive.pressed.connect(_show_archive)
	var memory := HANGING.new()
	var bounds: Array = NAV.LAYOUT.data.objects.memory.rect
	memory.arrange(Rect2(bounds[0],bounds[1],bounds[2],bounds[3]), TAPESTRY.CONTENT.reached(route.history.size()), road_view)
	table_view.add_child(memory)
	memory.pressed.connect(_show_memory)
	var fate := table_view.get_node("FateSpreadButton") as Button
	fate.pressed.connect(_show_journal)
	if campaign_live:
		preload("res://scripts/table/journey_thread.gd").new().present(table_view, state, 2, route.history, chapter_line or excerpt.is_empty())

func _rejected_count() -> int:
	# Each ordinary choice removes both offered cards; only chosen history and
	# active card are accounted for separately. XIII is outside the pool.
	var active_count := 1 if not route.active.is_empty() and route.active.id != RUN.BOSS_ID else 0
	return maxi(0, RUN.CATALOG.data.size() - route.remaining.size() - route.history.size() - active_count)

func _show_offers() -> void:
	if not campaign_live and review_case_index >= 0 and not route.history.is_empty():
		_show_review_result(last_message)
		return
	_new_screen("offer")
	var offers := route.deal()
	var slot := route.history.size() + 1
	var chapter_line := CHAPTER_WIZARD_LINES.has(slot)
	var excerpt: String = CHAPTER_WIZARD_LINES.get(slot, last_message)
	if slot == 5:
		var prior_id: String = route.history.back().id
		var replies: Dictionary = CROSSING_REPLIES.get(prior_id, {})
		excerpt = replies.get(state.get_event_outcome(prior_id), excerpt)
	_mount_offer_table(slot, excerpt, chapter_line)
	var first: Button
	var moving: Array[Button] = []
	for index in offers.size():
		var position := OFFER_COPY.SINGLE_CARD_POSITION if offers.size() == 1 else (OFFER_COPY.LEFT_CARD_POSITION if index == 0 else OFFER_COPY.RIGHT_CARD_POSITION)
		var card := _offer_card(offers[index], position, slot)
		card.rotation = 0.0 if offers.size() == 1 else (OFFER_COPY.LEFT_CARD_ROTATION if index == 0 else OFFER_COPY.RIGHT_CARD_ROTATION)
		if card.has_node("PrintedOfferRule"):
			moving.append(card)
			card.disabled = true
			card.z_index = 8 - index
			var step := OFFER_COPY._printed_deal_step.bind(card, card.position, -0.13, card.rotation)
			step.call(0.0)
			card.create_tween().tween_method(step, 0.0, 1.0, 0.43).set_delay(index * 0.13)
		if index == 0:
			first = card
	CHAPEL_READER.attach(self, screen, moving, table_view.get_node("CardInspectHint"))
	if road_view != null:
		road_view.present(_offer_paint, table_view.get_node("DeckCount").text.to_int(), _rejected_count(),
			table_view, "БОСС" if slot == 13 else "КАРТА %d/12" % slot, _offer_conditions, slot)
	if is_instance_valid(first):
		table_audio.play_event("deal")
		if moving.is_empty():
			first.grab_focus()
		else:
			screen.create_tween().tween_callback(_finish_offer_deal.bind(screen, moving)).set_delay(0.50 + 0.13 * (moving.size() - 1))

func _finish_offer_deal(owner_screen: Control, cards: Array[Button]) -> void:
	if owner_screen != screen or phase != "offer":
		return
	if cards.size() == 2:
		cards[0].focus_neighbor_right = cards[0].get_path_to(cards[1])
		cards[1].focus_neighbor_left = cards[1].get_path_to(cards[0])
	for card in cards:
		card.disabled = false
		card.z_index = 2
	if not _offer_modal_open():
		cards[0].grab_focus()

func _offer_card(data: Dictionary, position: Vector2, slot: int) -> Button:
	var button := Button.new()
	button.name = "Offer_" + data.id
	screen.add_child(button)
	var art := TextureRect.new()
	art.name = "Art"
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.texture = _offer_art(data)
	button.add_child(art)
	var kind := "БОЙ" if data.has("fight") else "СОБЫТИЕ"
	var footer := "ВЫБРАТЬ"
	if data.id == RUN.BOSS_ID:
		kind = "БОСС"
		footer = "ПРИНЯТЬ ВЫЗОВ"
	elif data.has("fight"):
		footer = "ЗА ПОБЕДУ +%d%% HP" % roundi(route.victory_heal_fraction(state, data) * 100)
	var copies := {
		"Title": data.title, "Type": kind, "Description": OFFER_COPY.short_description(_road_face(data), 56),
		"Hint": footer, "Mark": ""
	}
	for key: String in copies:
		var label := Label.new()
		label.name = key
		label.text = copies[key]
		button.add_child(label)
	CARD_SKIN.apply_table(button, false, true)
	if not button.has_node("PrintedOfferRule"):
		CARD_SKIN.fit_table_copy(button.get_node("Title"), 18, 15, 2)
	CARD_SKIN.fit_table_copy(button.get_node("Description"), 16, 13, 3)
	CARD_SKIN.update_table_roman(button, slot)
	button.set_meta("card_id", data.id)
	CARD_SKIN.update_table_type(button, kind)
	CARD_SKIN.update_printed_footer(button)
	CARD_SKIN.grade(art)
	button.position = OFFER_COPY.offer_origin(position, button.size.x)
	button.scale = Vector2.ONE
	button.pivot_offset = button.size * 0.5
	button.z_index = 2
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.get_node("Mark").hide()
	CARD_SKIN.UNIFIED.bind_physical_feedback(button, [], "table")
	SOUTHERN_PRINT.attach(button)
	CHAPEL.apply(button, 0)
	button.pressed.connect(_press_offer.bind(button, data.id))
	button.gui_input.connect(_offer_input.bind(button, data, kind))
	return button

func _offer_art(data: Dictionary) -> Texture2D:
	var approved_path: String = data.get("art_path", "")
	if not approved_path.is_empty():
		return load(approved_path) as Texture2D
	if data.id == "act2_two_uniforms":
		var approved := ART.get_run_card_texture(data.id)
		if approved != null:
			return approved
	if data.id == RUN.GART_BREAD.ID:
		return GART_MILL
	if RIVER_PLATES.has(data.id):
		return load("res://assets/pixel/act2_red_sails/%s.webp" % RIVER_PLATES[data.id]) as Texture2D
	return load(CHAPTER_PLATES[int(data.tier)]) as Texture2D

func _offer_input(event: InputEvent, button: Button, data: Dictionary, kind: String) -> void:
	var secondary_click: bool = event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_RIGHT
	var keyboard: bool = event is InputEventKey and event.pressed and not event.echo and (event.physical_keycode == KEY_I or event.keycode == KEY_I)
	if not button.disabled and (secondary_click or keyboard) and _inspect_card(button, data, kind):
		button.accept_event()

func _road_face(data: Dictionary) -> String:
	if route.alerted_patrol(data.id):
		return "Тревога с вышки. Арбалетчики бьют сильнее."
	if route.road_favors_enabled:
		if data.id == RUN.BOSS_ID and route.facts.has("horn_stopped") and not route.facts.has("deserters_left"):
			return "Сигнал сорван. Стрелок Гарта ослаблен."
		if data.id == "act2_signal_horn" and route.facts.has("quiet_road"):
			return "Вышка молчит. До сигнала 10 секунд вместо 8."
	return PRINTED_PREVIEWS.for_card(data, route.facts)

func _card_description(data: Dictionary) -> String:
	if data.id == RUN.BOSS_ID or route.alerted_patrol(data.id):
		return data.description + " " + _road_face(data)
	if route.road_favors_enabled and data.id == "act2_watchtower_whistle":
		return data.description + " Свисток даст стрелкам у пропуска и во дворе +2 к базовому урону."
	if route.road_favors_enabled and data.id == "act2_signal_horn" and not route.facts.has("deserters_left"):
		return data.description + " Без сигнала у стрелка второй волны Гарта −%d к базовому здоровью и −%d к урону." % [RUN.HORN_HP_PENALTY, RUN.HORN_DAMAGE_PENALTY]
	return data.description

func _inspect_card(button: Button, data: Dictionary, kind: String) -> bool:
	if phase != "offer" or _offer_modal_open():
		return false
	button.grab_focus()
	var reader := READER.instantiate() as Control
	reader.name = "JourneyCardReader"
	_mount_modal(reader, button)
	var description := _card_description(data)
	if data.has("fight") and data.id != RUN.BOSS_ID:
		kind += " • После события +%d%% HP, за бой подряд +%d%%" % [
			roundi(state.VICTORY_HEAL_FRACTION * 100), roundi(RUN.CONSECUTIVE_HEAL_FRACTION * 100)]
		description += "\nПосле победы у всех от %d%% HP." % roundi(state.VICTORY_HP_FLOOR * 100)
	reader.call("present", data.title, kind, description, button.get_node("Art").texture)
	return true

func _offer_modal_open() -> bool:
	return is_instance_valid(_table_modal)

func has_table_modal() -> bool:
	return _offer_modal_open()

func close_table_modal() -> bool:
	if not _offer_modal_open():
		return false
	if _table_modal.has_method("close"):
		_table_modal.close()
	elif _table_modal.has_method("_close"):
		_table_modal._close()
	else:
		_table_modal.queue_free()
	return true

func _mount_modal(modal: Control, focus_return: Control) -> void:
	for child in screen.get_children():
		if child is Control:
			CARD_SKIN.UNIFIED.reset_card_lift(child)
	_table_modal = modal
	_return_focus = focus_return
	screen.focus_behavior_recursive = FOCUS_BEHAVIOR_DISABLED
	screen.mouse_behavior_recursive = MOUSE_BEHAVIOR_DISABLED
	modal.focus_behavior_recursive = FOCUS_BEHAVIOR_ENABLED
	modal.mouse_behavior_recursive = MOUSE_BEHAVIOR_ENABLED
	modal.z_index = 4095
	modal.tree_exited.connect(_modal_exited.bind(screen))
	screen.add_child(modal)

func _modal_exited(owner: Control) -> void:
	_table_modal = null
	if not is_instance_valid(owner) or not owner.is_inside_tree() or owner != screen:
		return
	owner.focus_behavior_recursive = FOCUS_BEHAVIOR_INHERITED
	owner.mouse_behavior_recursive = MOUSE_BEHAVIOR_INHERITED
	if is_instance_valid(_return_focus):
		_return_focus.grab_focus.call_deferred()
	_return_focus = null

func _show_squad() -> void:
	if phase == "offer" and not _offer_modal_open():
		_mount_modal(SQUAD.instantiate() as Control, table_view.get_node("SquadButton"))

func _show_archive() -> void:
	if phase != "offer" or _offer_modal_open():
		return
	var archive := (load("res://scenes/archive/wizard_archive.tscn") as PackedScene).instantiate() as Control
	archive.opens_over_table = true
	_mount_modal(archive, table_view.get_node("ArchiveGrimoire"))

func _show_memory() -> void:
	if phase == "offer" and not _offer_modal_open():
		var loom := TAPESTRY.new()
		loom.configure(state, route, MEMORY.instance().unlocked.size())
		var hanging := table_view.get_node("MemoryWindow") as HANGING
		_mount_modal(loom, hanging)
		hanging.unfurl(loom)

func _input(event: InputEvent) -> void:
	if phase != "offer" or _offer_modal_open() or get_tree().paused or not event is InputEventKey or not event.pressed or event.echo:
		return
	match event.keycode:
		KEY_F4:
			if road_view == null or event.get_modifiers_mask() != 0:
				return
			road_view.toggle()
		KEY_TAB: _show_squad()
		KEY_A: _show_archive()
		KEY_M: _show_memory()
		KEY_R: _show_journal()
		_: return
	get_viewport().set_input_as_handled()

func _press_offer(button: Button, id: String) -> void:
	if button.disabled or button.get_parent() != screen:
		return
	_commit_offer(id, button.has_node("PrintedOfferRule"))

# Programmatic consumers expect the next screen immediately.
func choose_card(id: String) -> bool:
	return _commit_offer(id, false)

func _commit_offer(id: String, animate: bool) -> bool:
	if phase != "offer" or _offer_modal_open() or not _safe():
		return false
	var before:=_transaction() if campaign_live else {}
	var echo := preload("res://scripts/table/journey_thread.gd")
	var previous := echo.snapshot(state, 2, route.history.size()+1, id) if campaign_live and animate else {}
	if not route.choose(id): return false
	campaign_formation=0
	if campaign_live and not _commit_campaign("card",last_message):
		_rollback(before)
		_show_save_error()
		return false
	table_audio.play_event("select")
	if animate:
		phase = "choosing"
		if road_view != null:
			road_view.accepted(id)
		for child in screen.get_children():
			if child is Button and child.has_node("PrintedOfferRule"):
				CARD_SKIN.UNIFIED.reset_card_lift(child)
				child.disabled = true
				var selected := String(child.get_meta("card_id")) == id
				if selected and not previous.is_empty(): echo.enter(state, child, previous)
				child.z_index = 30 if selected else 8
				OFFER_COPY.animate_choice(child, child.create_tween().set_parallel(true), selected)
		screen.create_tween().tween_callback(_finish_offer_choice.bind(screen)).set_delay(0.34)
	else:
		_show_card()
	return true

func _finish_offer_choice(owner_screen: Control) -> void:
	if screen != owner_screen or phase != "choosing": return
	# The selected card has already been saved. Keep the briefings for
	# alternate deployments, the timed signal, and Gart's two phases.
	var active: Dictionary = route.active
	if campaign_live and active.has("fight") and not active.fight.get("alternate", false) and not active.fight.has("time") and active.id not in [RUN.BOSS_ID, "act2_signal_horn", RED_RULES.RECEIPT, RED_RULES.MARKET]:
		_open_battle()
	else:
		_show_card()

func _granary_formation_preview() -> bool:
	return not campaign_live and route.market_build_choices_enabled and route.active.get("id", "") == "act2_sealed_granary"

func _show_card() -> void:
	_new_screen("card")
	_mount_table()
	var data: Dictionary = route.combat_card()
	var options := route.options(state)
	if not options.is_empty() and options[0].has("choice_art"):
		_show_illustrated_event(data, options)
		return
	var panel := _panel(Rect2(116, 168, 1048, 520))
	panel.name = "ActiveCard"
	_label(panel, data.title, Rect2(30, 15, 988, 56), 31)

	var art_well := Panel.new()
	art_well.add_theme_stylebox_override("panel", SKIN.plate_style())
	art_well.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(art_well)
	art_well.position = Vector2(28, 83)
	art_well.size = Vector2(474, 244)
	var illustration := TextureRect.new()
	illustration.name = "ActiveCardArt"
	illustration.texture = _offer_art(data)
	illustration.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	illustration.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	illustration.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	illustration.mouse_filter = Control.MOUSE_FILTER_IGNORE
	art_well.add_child(illustration)
	illustration.position = Vector2(7, 7)
	illustration.size = Vector2(460, 230)

	var copy := _card_description(data)
	if data.id == "act2_signal_horn":
		copy = "До сигнала %d сек. " % int(data.fight.time) + copy
		if route.road_favors_enabled:
			copy = ("Вышка молчит. " if route.facts.has("quiet_road") else "") + "До сигнала %d с. Перехват оставит стрелка без щита." % int(data.fight.time)
			if not route.facts.has("deserters_left"): copy += " Стрелок Гарта будет слабее."
	if data.id == RED_RULES.LEDGER:
		var lead: String = RUN.GART_BREAD.story_context(state).grain_source_lead
		if lead == "three_yards_miller_witness":
			copy += "\nМельник подскажет, какую печать сверить. Копии пока нет."
	_label(panel, copy, Rect2(32, 344, 466, 139), 19).name = "BattleDescription"
	_label(panel, _status(true), Rect2(542, 83, 470, 66), 15)
	var status_label := panel.get_child(panel.get_child_count() - 1) as Label
	status_label.name = "ActivePartyStatus"
	if data.has("fight"):
		if data.id == RUN.BOSS_ID:
			_label(panel, _gart_warning(), Rect2(542, 151, 470, 100), 18)
		formation = null
		var granary_preview := _granary_formation_preview()
		if data.fight.get("alternate", false) or granary_preview:
			formation = OptionButton.new()
			formation.name = "EnemyFormation"
			if data.id == "act2_guard_change":
				formation.add_item("Арбалетчик на дальней линии")
				formation.add_item("Арбалетчик на ближней линии")
			else:
				formation.add_item("Лекарь за щитом" if granary_preview else "Прямая позиция")
				formation.add_item("Лекарь на ближнем фланге" if granary_preview else "Боковой подход")
			if campaign_live: formation.select(campaign_formation)
			panel.add_child(formation)
			formation.position = Vector2(542, 173)
			formation.size = Vector2(470, 47)
			RESULT_STYLE._style_action(formation, Rect2(542, 173, 470, 47), false, 18, true)
		var advance := _button(panel, "РАССТАВИТЬ ОТРЯД", Rect2(542, 260, 470, 56), start_battle)
		if campaign_live and CAMPAIGN_SAVE.is_paid_rematch(campaign_persisted):
			var receipt := _label(panel, "Повторный бой оплачен\n" + state.last_deal_payment_text,
				Rect2(542, 344, 470, 139), 19)
			receipt.name = "DealReceipt"
			advance.accessibility_name = advance.text + ". " + receipt.text
		elif campaign_live and state.last_deal_used:
			var warning := _label(panel, "Последняя сделка уже использована.\nПоражение завершит забег.",
				Rect2(542, 344, 470, 139), 18)
			warning.name = "DealSpentWarning"
			advance.accessibility_name = advance.text + ". " + warning.text
		advance.grab_focus()
		return

	var focused := false
	for index in options.size():
		var option := options[index]
		var copy_option: String = option.label
		if int(option.get("gold", 0)) < 0:
			copy_option += " · " + _payment_text(int(option.gold))
		if option.has("debt"):
			copy_option += " · долг %d золота" % int(option.debt)
		if option.has("heal"):
			copy_option += " · " + String(_healing_preview(option.heal).summary)
		var choice := _button(panel, copy_option, Rect2(542, 168 + 65 * index, 470, 52), choose_event.bind(option.id))
		choice.disabled = not option.enabled
		choice.clip_text = true
		if choice.disabled:
			choice.tooltip_text = copy_option + "\n" + _choice_restriction(option, int(option.get("gold", 0)))
		elif not focused:
			choice.grab_focus()
			focused = true
		var font := choice.get_theme_font("font")
		for point in range(17, 12, -1):
			choice.add_theme_font_size_override("font_size", point)
			if font.get_string_size(copy_option, HORIZONTAL_ALIGNMENT_LEFT, -1, point).x <= choice.size.x - 30:
				break
		if not choice.disabled and font.get_string_size(copy_option, HORIZONTAL_ALIGNMENT_LEFT, -1, choice.get_theme_font_size("font_size")).x > choice.size.x - 30:
			choice.tooltip_text = copy_option

func _show_illustrated_event(data: Dictionary, options: Array[Dictionary]) -> void:
	var backdrop := TextureRect.new()
	backdrop.name = "ActiveCardArt"
	backdrop.texture = _offer_art(data)
	backdrop.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	backdrop.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	backdrop.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	backdrop.self_modulate = CHOICE_VIEW.BACKDROP_GRADE
	screen.add_child(backdrop)
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var shade := ColorRect.new()
	shade.name = "EventBackdropShade"
	shade.color = Color(0.02, 0.015, 0.018, 0.27)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	screen.add_child(shade)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var row := HBoxContainer.new()
	row.name = "EventChoices"
	screen.add_child(row)
	var cards: Array[Button] = []
	for option in options:
		var card := Button.new()
		card.name = option.id
		card.disabled = not option.enabled
		var gold := int(option.get("gold", 0))
		card.set_meta("event_action", option.label)
		card.set_meta("event_cost", "%d золота" % -gold if card.disabled and gold < 0 else _payment_text(gold))
		var kind := "МОНЕТА" if gold < 0 else "ВЫБОР"
		if option.id in ["pass", "leave", "refuse"]:
			kind = "ОТКАЗ"
		card.set_meta("event_kind", kind)
		var outcome := PackedStringArray([option.choice_preview])
		var body := PackedStringArray([option.choice_preview])
		var effects: Array[Dictionary] = []
		if option.has("road_favor"):
			var favor_copy := String(option.road_favor) + " −%d золота" % int(option.road_saving)
			outcome.append(favor_copy)
			body.append(favor_copy)
			effects.append({"text": "Скидка −%d золота" % int(option.road_saving), "ink": CARD_SKIN.UNIFIED.POSITIVE})
		if gold > 0:
			var value := "+%d золота" % gold
			outcome.append(value)
			effects.append({"text": value, "ink": CARD_SKIN.UNIFIED.GOLD})
		if option.has("debt"):
			var value := "Долг: %d золота" % int(option.debt)
			outcome.append(value)
			effects.append({"text": value, "ink": CARD_SKIN.UNIFIED.NEGATIVE})
		if option.has("heal"):
			var healing := _healing_preview(option.heal)
			outcome.append(healing.summary)
			outcome.append(healing.details)
			effects.append({"text": healing.summary, "ink": CARD_SKIN.UNIFIED.POSITIVE if healing.total > 0.0 else CARD_SKIN.UNIFIED.MUTED})
		if option.has("relic"):
			var relic := state.get_artifact(option.relic) as ArtifactData
			if relic != null:
				if relic.effect == "cover_allies":
					# Buying for a later recruit remains legal. Explain the current party.
					body.clear()
					var warning := ""
					if relic.target_role not in state.party_roles:
						warning = "Нет Рыцаря в отряде"
					elif state.get_party_size() < 2:
						warning = "Некого прикрывать"
					if not warning.is_empty() and not card.disabled:
						outcome.append(warning)
						effects.append({"text": warning, "ink": CARD_SKIN.UNIFIED.NEGATIVE})
				outcome.append(relic.description)
				body.append(relic.description)
		card.set_meta("event_outcome", "\n".join(outcome))
		card.set_meta("event_body", "\n".join(body))
		card.set_meta("event_effect_rows", effects)
		if card.disabled:
			card.set_meta("event_restriction", _choice_restriction(option, gold))
		var art := TextureRect.new()
		art.name = "ChoiceArt"
		art.texture = load(option.choice_art) as Texture2D
		art.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		card.add_child(art)
		row.add_child(card)
		cards.append(card)

	var title := Label.new()
	var quote := Label.new()
	var description := Label.new()
	var result := Label.new()
	var gold_readout := Label.new()
	var stats := Label.new()
	title.text = data.title
	description.text = data.description
	if data.id == RED_RULES.LEDGER and RUN.GART_BREAD.story_context(state).grain_source_lead == "three_yards_miller_witness":
		quote.text = "Мельник подскажет, какую печать сверить. Копии пока нет."
	var readouts := CHOICE_VIEW.run_stats(state, "ДОЛГ ДОРОГИ: %d" % route.debt if route.debt > 0 else "")
	gold_readout.text = readouts[0]
	stats.text = readouts[1]
	for label in [title, quote, description, result, gold_readout, stats]:
		screen.add_child(label)
	var presentation := CHOICE_VIEW.new()
	screen.add_child(presentation)
	presentation.track(cards)
	presentation.build(screen, row, title, quote, description, result, [gold_readout, stats], cards)
	var layout := preload("res://scripts/ui/encounter_story.gd")
	if layout.enabled(data.id,true):
		var story := layout.new()
		if not story.mount(screen,presentation,title,quote,description,[gold_readout,stats]):
			story.free()
	# A healthy party should not default to the paid donation.
	if data.id == RED_RULES.HEALER and not RED_RULES.needs_treatment(state):
		row.get_node("leave").grab_focus()
	elif data.id == "act2_detainee_yard" and not row.get_node("back_way").disabled:
		row.get_node("back_way").grab_focus()
	stats.tooltip_text += "\n" + _status()
	for index in cards.size():
		cards[index].pressed.connect(choose_event.bind(options[index].id))

# Match change_hero_hp without mutating the party while browsing choices.
func _healing_preview(amount: float) -> Dictionary:
	var total := 0.0
	var gains := PackedStringArray()
	for role in state.party_roles:
		var missing: float = state.get_hero_max_hp(role) - state.get_hero_current_hp(role)
		var gain := clampf(missing, 0.0, amount)
		total += gain
		gains.append("%s +%s" % [ROLES.get(role, role), String.num(gain, 1).trim_suffix(".0")])
	return {
		"total": total,
		"summary": "+%s HP отряду" % String.num(total, 1).trim_suffix(".0") if total > 0.0 else "Отряд здоров",
		"details": " · ".join(gains),
	}

func _payment_text(gold: int) -> String:
	if gold >= 0:
		return "Без платы"
	var remaining: int = state.gold + gold
	if remaining < 0:
		return "%d золота" % -gold
	return "−%d золота · останется %d" % [-gold, remaining]

func _choice_restriction(option: Dictionary, gold: int) -> String:
	if option.has("owned_service"):
		if option.owned_service == "evacuation":
			return "Эвакуация не требуется"
		return "Проводник уже есть" if option.owned_service == "guide" else "Транспорт уже есть"
	if option.id == "treat" and route.active.id == RED_RULES.HEALER and not RED_RULES.needs_treatment(state):
		return "Лечение не требуется"
	if option.has("relic") and state.has_artifact(option.relic):
		return "Реликвия уже есть у отряда"
	if state.gold + gold < 0:
		return "Не хватает %d золота" % -(state.gold + gold)
	for fact in option.get("requires", []):
		if not route.facts.has(fact) and CHOICE_REQUIREMENTS.has(fact):
			return CHOICE_REQUIREMENTS[fact]
	return "Условия этого выбора пока не выполнены"

func choose_event(choice: String) -> bool:
	if phase != "card" or not _safe():
		return false
	var id: String = route.active.id
	var before:=_transaction() if campaign_live else {}
	var transport_only: bool = id == "act2_gart_last_offer" and choice == "evacuate" and route.facts.has("carters_safe")
	var message := route.resolve_event(state, choice)
	if message.is_empty():
		return false
	if campaign_live and not _commit_campaign("offer",message):
		_rollback(before)
		_show_save_error()
		return false
	_continue_after(id, message, state.get_event_outcome(id), transport_only)
	return true

func start_battle() -> void:
	if phase != "card" or not _safe() or not route.active.has("fight"):
		return
	var before:=_transaction() if campaign_live else {}
	if campaign_live:
		campaign_formation=0 if not is_instance_valid(formation) else formation.selected
		if not _commit_campaign("card",last_message):
			_rollback(before)
			_show_save_error()
			return
	_open_battle()

func _open_battle() -> void:
	var id: String = route.active.id
	var variant := campaign_formation if campaign_live else (0 if not is_instance_valid(formation) else formation.selected)
	campaign_battle_phase=""
	campaign_battle_id=id
	campaign_battle_message=""
	_new_screen("battle")
	battle = BATTLE.instantiate() as Control
	if route.active.fight.get("native", false):
		var card := load("res://resources/cards/%s.tres" % id) as RunCardData
		state.select_encounter(card.target_path)
	else:
		state.select_encounter("")
	state.last_battle_won = false
	state.combat_formation_by_card[id] = variant
	if id in [RED_RULES.RECEIPT, RED_RULES.MARKET]:
		battle.set_script(RED_BATTLE)
		battle.set("market_motion_preview", not campaign_live and id == RED_RULES.MARKET)
	else:
		battle.set_script(DECK_BATTLE)
		battle.set("road_card", route.combat_card())
		battle.set("road_facts", route.facts)
		battle.set("granary_formation_preview", _granary_formation_preview())
	battle.set("isolated_encounter_review", true)
	battle.set("combat_readability_preview", not campaign_live and id == RUN.BOSS_ID)
	battle.set("isolated_review_action_label", "ДАЛЬШЕ")
	if campaign_live:
		battle.set("campaign_result_callback",_campaign_battle_result)
		battle.set("campaign_accept_callback",_accept_campaign_last_deal)
	battle.connect("isolated_review_finished", _after_battle, CONNECT_DEFERRED)
	screen.add_child(battle)
	battle.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func _after_battle() -> void:
	if phase != "battle" or not is_instance_valid(battle) or not battle.get("battle_finished") or not _safe():
		return
	if campaign_live:
		_after_campaign_battle()
		return
	var id: String = route.active.id
	var won: bool = state.last_battle_won
	if won:
		for actor in battle.get("units"):
			if actor.team == 0 and actor.visual_role != "jack":
				state.record_battle_health(actor.visual_role, actor.hp if actor.alive else 0.0)
		state.heal_party_after_victory(route.victory_heal_fraction(state, route.active))
	var objective := bool(battle.get("book_recovered") if id == RED_RULES.RECEIPT else battle.get("objective_recovered") if id != RED_RULES.MARKET else false)
	var message := route.resolve_fight(state, won, objective)
	for child in battle.find_children("*", "AudioStreamPlayer", true, false):
		var player := child as AudioStreamPlayer
		player.stop()
		player.stream = null
	battle = null
	if not won:
		_show_end(false, message)
	elif id == RUN.BOSS_ID:
		_show_ending()
	else:
		_continue_after(id, message)

# Called synchronously by the shared battle before the result UI is presented.
# Reward, healing, route and save form one transaction; never replay on Continue.
func _campaign_battle_result(won: bool) -> void:
	if not campaign_battle_phase.is_empty(): return
	if state.last_deal_pending:
		campaign_battle_phase="last_deal"
		battle._show_last_deal_offer()
		return
	var before:=_transaction()
	var id: String=route.active.id
	var next: String
	var message: String
	if won:
		for actor in battle.units:
			if actor.team==0 and actor.visual_role!="jack":
				state.record_battle_health(actor.visual_role,actor.hp if actor.alive else 0.0)
		state.heal_party_after_victory(route.victory_heal_fraction(state, route.active))
		var objective:=bool(battle.get("book_recovered") if id==RED_RULES.RECEIPT else battle.get("objective_recovered") if id!=RED_RULES.MARKET else false)
		message=route.resolve_fight(state,true,objective)
		state.deals_survived+=1
		next="epilogue" if id==RUN.BOSS_ID else "offer"
	elif state.begin_last_deal():
		state.record_wizard_memory("battle_defeat",id)
		next="last_deal"
		message="Последняя сделка"
	else:
		state.record_wizard_memory("battle_defeat",id)
		state.record_wizard_memory("run_defeat",id)
		message=route.resolve_fight(state,false,false)
		next="done"
	if not _commit_campaign(next,message):
		_rollback(before)
		_retry_result_save()
		return
	campaign_battle_phase=next
	campaign_battle_message=message
	last_message=message
	if next=="last_deal":
		battle._show_last_deal_offer()
	elif next=="done":
		battle._show_final_defeat()
	else:
		battle.continue_button.disabled=false
		battle.continue_button.text = "К РАЗВЯЗКЕ" if next == "epilogue" else "К СТОЛУ"
		battle.result_subtitle.text=message
		battle._set_status("Результат сохранён")

func _retry_result_save() -> void:
	battle.last_deal_price_label.visible=false
	battle.last_deal_accept_button.visible=false
	battle.last_deal_refuse_button.visible=false
	battle.continue_button.text="ПОВТОРИТЬ СОХРАНЕНИЕ"
	battle.continue_button.visible=true
	battle.continue_button.disabled=false
	battle._set_status("Не сохранено: "+SAVE.instance().error_message)
	# The result panel owns this error. The deal-only label overlaps the encounter here.
	battle.result_subtitle.text="Сохраните итог боя, чтобы продолжить."

func _accept_campaign_last_deal() -> void:
	if campaign_battle_phase!="last_deal" or not state.last_deal_pending: return
	var before:=_transaction()
	if not state.accept_last_deal() or not _commit_campaign("card",CAMPAIGN_SAVE.PAID_MESSAGE):
		_rollback(before)
		battle.last_deal_accept_button.disabled=false
		battle.last_deal_refuse_button.disabled=false
		_show_deal_save_error()
		return
	last_message=CAMPAIGN_SAVE.PAID_MESSAGE
	_cleanup_campaign_battle()
	_show_card()
	_open_battle()

func _show_deal_save_error() -> void:
	RESULT_STYLE.show_save_error(battle.get_node("ResultOverlay"), SAVE.instance().error_message)
	battle._restore_last_deal_focus()

func _after_campaign_battle() -> void:
	if campaign_battle_phase.is_empty():
		_campaign_battle_result(state.last_battle_won)
		# A save retry never doubles as Continue or a decision on the new offer.
		var review: Button = null
		if is_instance_valid(battle.combat_plan_controller):
			review = battle.combat_plan_controller.review_button
		RESULT_STYLE.present(battle.get_node("ResultOverlay"), state.last_battle_won,
			battle.encounter.title, battle.status_label.text, review)
		return
	if campaign_battle_phase=="last_deal":
		var before:=_transaction()
		state.last_deal_pending=false
		state.last_deal_offer_artifact_id=""
		state.record_wizard_memory("last_deal_refuse",campaign_battle_id)
		state.record_wizard_memory("run_defeat",campaign_battle_id)
		var message:=route.resolve_fight(state,false,false)
		if not _commit_campaign("done",message):
			_rollback(before)
			battle.last_deal_accept_button.disabled=false
			battle.last_deal_refuse_button.disabled=false
			_show_deal_save_error()
			return
		campaign_battle_phase="done"
		campaign_battle_message=message
	var next:=campaign_battle_phase
	var message:=campaign_battle_message
	_cleanup_campaign_battle()
	match next:
		"offer": _show_offers()
		"epilogue": _show_ending()
		"done": _show_end(false,message)

func _cleanup_campaign_battle() -> void:
	for child in battle.find_children("*","AudioStreamPlayer",true,false):
		var player:=child as AudioStreamPlayer
		player.stop()
		player.stream=null
	battle=null
	campaign_battle_phase=""

func _continue_after(id: String, message: String, resolved_action := "", transport_only := false) -> void:
	last_message = message
	if campaign_live and not preload("res://scripts/travel/travel_chrome.gd").should_show(id, resolved_action):
		_show_offers()
		return
	if TRAVEL_BATCH1.FILM.supports(id, resolved_action):
		var movie := TRAVEL_BATCH1.new()
		if movie.prepare(id, state.party_roles, resolved_action, message):
			_new_screen("travel")
			movie.finished.connect(_finish_travel.bind(movie), CONNECT_DEFERRED)
			screen.add_child(movie)
			movie.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			return
		movie.free() # Result is already committed; missing art must not block progress.

	var film_script: GDScript
	if TRAVEL_BATCH2.FILM.supports_event(id, resolved_action):
		film_script = TRAVEL_BATCH2.FILM
	elif TRAVEL_BATCH3_FILM.supports_forest_event(id, resolved_action):
		film_script = TRAVEL_BATCH3_FILM
	elif TRAVEL_BATCH4_FILM.supports_market_event(id, resolved_action):
		film_script = TRAVEL_BATCH4_FILM
	elif TRAVEL_BATCH5_FILM.supports_river_road_event(id, resolved_action):
		film_script = TRAVEL_BATCH5_FILM
	elif TRAVEL_BATCH6_FILM.supports_city_event(id, resolved_action):
		film_script = TRAVEL_BATCH6_FILM
	elif TRAVEL_BATCH7_FILM.supports_gate_event(id, resolved_action):
		film_script = TRAVEL_BATCH7_FILM
	elif TRAVEL_BATCH8_FILM.supports_early_event(id, resolved_action):
		film_script = TRAVEL_BATCH8_FILM
	if film_script != null:
		var movie := TRAVEL_BATCH2.new()
		if movie.prepare(id, state.party_roles, resolved_action, message, film_script):
			if transport_only and film_script == TRAVEL_BATCH7_FILM:
				movie.stage.show_transport_only()
			_new_screen("travel")
			movie.finished.connect(_finish_travel.bind(movie), CONNECT_DEFERRED)
			screen.add_child(movie)
			movie.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			return
		movie.free() # Missing layers must not block the already resolved event.

	if not RIVER_PLATES.has(id):
		_show_offers()
		return
	_new_screen("travel")
	var travel := RED_TRAVEL.new()
	travel.plate = load("res://assets/pixel/act2_red_sails/%s.webp" % RIVER_PLATES[id])
	travel.caption = message
	travel.party.assign(state.party_roles)
	travel.finished.connect(_finish_travel.bind(travel), CONNECT_DEFERRED)
	screen.add_child(travel)
	travel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func _finish_travel(movie: Control) -> void:
	# A deferred signal from a disposed film cannot overwrite a newer screen.
	if phase == "travel" and is_instance_valid(movie) and movie.get_parent() == screen:
		_show_offers()

func _show_ending() -> void:
	_new_screen("epilogue")
	_mount_table()
	var panel := _panel(Rect2(190, 207, 900, 439))
	_label(panel, "ГОРОДСКИЕ ВОРОТА ОТКРЫТЫ", Rect2(25, 20, 850, 57), 29)
	_label(panel, "Гарт разбит. Возчики свободны. Куда отправить уцелевшее зерно?", Rect2(45, 96, 810, 61), 20)
	var city := _button(panel, "Отправить в город", Rect2(180, 190, 540, 54), choose_ending.bind("city"))
	city.name = "CityGrainButton"
	var villages := _button(panel, "Вернуть деревням", Rect2(180, 256, 540, 54), choose_ending.bind("villages"), false)
	villages.name = "VillagesGrainButton"
	var divide := _button(panel, "Разделить зерно по происхождению", Rect2(180, 322, 540, 54), choose_ending.bind("divide"), false)
	divide.name = "DivideGrainButton"
	var proof := route.facts.has("grain_proof")
	var transport := route.facts.has("transport")
	divide.disabled = not (proof and transport)
	var requirements := "Ведомость и транспорт есть. Зерно можно разделить."
	if not proof and not transport:
		requirements = "Для раздела зерна нужны ведомость и транспорт."
	elif not proof:
		requirements = "Транспорт есть. Для раздела зерна не хватает ведомости."
	elif not transport:
		requirements = "Ведомость есть. Для раздела зерна не хватает транспорта."
	divide.focus_mode = Control.FOCUS_NONE if divide.disabled else Control.FOCUS_ALL
	divide.accessibility_description = requirements
	city.grab_focus()
	divide.tooltip_text = requirements
	_label(panel, requirements, Rect2(45, 381, 810, 34), 16)
	panel.get_child(panel.get_child_count() - 1).name = "GrainRequirements"

func choose_ending(choice: String) -> bool:
	if phase != "epilogue" or not _safe(): return false
	var before:=_transaction() if campaign_live else {}
	if not route.finish(state,choice): return false
	var copy := {"city": "Зерно отправили к городским пекарям.", "villages": "Зерно вернули деревням.", "divide": "Зерно разделили по происхождению."}
	if campaign_live and not _commit_campaign("done",copy[choice]):
		_rollback(before)
		_show_save_error()
		return false
	_show_end(true, copy[choice])
	return true

func _show_review_result(message: String) -> void:
	_new_screen("done")
	_mount_table()
	var panel := _panel(Rect2(220, 220, 840, 420))
	_label(panel, "КОНТРОЛЬНАЯ КАРТА ЗАВЕРШЕНА", Rect2(30, 18, 780, 67), 30)
	_label(panel, REVIEW_CASES[review_case_index].title, Rect2(40, 92, 760, 44), 20)
	_label(panel, message, Rect2(40, 142, 760, 74), 20)
	_label(panel, _status(), Rect2(40, 224, 760, 52), 16)
	_button(panel, "К ВЫБОРУ ПРОВЕРКИ", Rect2(220, 316, 400, 54), _show_start)

func _show_end(victory: bool, message: String) -> void:
	if not campaign_live and review_case_index >= 0:
		_show_review_result(message)
		return
	_new_screen("done")
	_mount_table()
	var panel := _panel(Rect2(220, 220, 840, 420))
	_label(panel, "АКТ II ПРОЙДЕН" if victory else "ОТРЯД ПОТЕРПЕЛ ПОРАЖЕНИЕ", Rect2(30, 18, 780, 67), 30)
	_label(panel, message, Rect2(40, 104, 760, 74), 21)
	_label(panel, _status(), Rect2(40, 187, 760, 52), 16)
	if campaign_live:
		_button(panel,"В ГЛАВНОЕ МЕНЮ",Rect2(220,294,400,54),func(): ROUTER.change_to(self,"res://scenes/main/main.tscn")).grab_focus()
	elif campaign_source.is_empty():
		_button(panel, "НОВЫЙ ЗАБЕГ", Rect2(220, 294, 400, 54), _show_start)
	else:
		_button(panel, "ЗАКРЫТЬ ПРОВЕРКУ", Rect2(220, 294, 400, 54), func(): get_tree().quit())
	_button(panel, "РАСКЛАД СУДЬБЫ", Rect2(280, 360, 280, 43), _show_journal, false)

func _show_journal() -> void:
	if phase not in ["offer", "done"] or _offer_modal_open():
		return
	var previous := get_viewport().gui_get_focus_owner()
	if phase == "offer" and road_view != null and road_view.enabled and road_view.stage != null:
		var circle := road_view.stage.get_node_or_null("FateCircle")
		if circle != null:
			var journal: Control = circle.reader()
			journal.name = "JourneyJournal"
			_mount_modal(journal, previous)
			return
	var textures := {}
	for record in route.history:
		for data in RUN.CATALOG.data:
			if data.id == record.id:
				textures[record.id] = _offer_art(data)
				break
	var spread := FATE.instantiate() as Control
	spread.name = "JourneyJournal"
	spread.road_view = {"history": route.history.duplicate(true), "rejected": _rejected_count(),
		"art": textures, "boss_art": _offer_art(RUN.BOSS), "boss_won": route.boss_won}
	_mount_modal(spread, previous)

func _status(compact: bool = false) -> String:
	var parts: PackedStringArray = ["Золото %d" % state.gold]
	if not campaign_source.is_empty() and state.wizard_debt_active:
		parts.append("Долг I акта")
	var heroes := PackedStringArray()
	for role in state.party_roles:
		heroes.append("%s %s/%s HP" % [ROLES.get(role, role), String.num(state.get_hero_current_hp(role), 1), String.num(state.get_hero_max_hp(role), 1)])
	if compact:
		var rows := PackedStringArray(["  ·  ".join(parts)])
		for i in range(0, heroes.size(), 2):
			rows.append("  ·  ".join(heroes.slice(i, mini(i + 2, heroes.size()))))
		return "\n".join(rows)
	parts.append_array(heroes)
	return "  ·  ".join(parts)

func _panel(bounds: Rect2) -> Panel:
	var panel := Panel.new()
	panel.add_theme_stylebox_override("panel", MENU.plate_style(MENU.SECONDARY))
	screen.add_child(panel)
	panel.position = bounds.position
	panel.size = bounds.size
	return panel

func _label(parent: Control, copy: String, bounds: Rect2, points: int) -> Label:
	var label := Label.new()
	label.size = bounds.size
	label.position = bounds.position
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_override("font", MENU.TYPOGRAPHY.face())
	label.add_theme_font_size_override("font_size", points)
	label.add_theme_color_override("font_color", MENU.BONE if points >= 24 else MENU.COPY)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(label)
	label.text = copy
	# Apply bounds after wrapping and font metrics to avoid a single-line minimum.
	label.size = bounds.size
	return label

func _button(parent: Control, copy: String, bounds: Rect2, action: Callable, primary := true) -> Button:
	var button := Button.new()
	button.text = copy
	button.position = bounds.position
	button.size = bounds.size
	parent.add_child(button)
	RESULT_STYLE._style_action(button, bounds, primary, 19, true)
	button.pressed.connect(action)
	return button


func _gart_warning() -> String:
	if state.party_roles == ["mage"]:
		var hint := "Оставьте Магу дистанцию до Гарта и следите за стрелком."
		if route.facts.has("deserters_left"):
			hint = "Беглецы увели стрелка. Во второй волне Гарт один."
		elif state.has_hero_upgrade("mage_overload"):
			hint = "У Гарта есть стрелок. Попробуйте «Натиск» с «Перегрузкой»."
		return hint + " При 50% здоровья Гарт впадает в ярость."
	if state.get_party_size() > 1:
		return "Сначала щитоносец и два арбалетчика. Разведите бойцов перед ударом топора. При 50% здоровья Гарт впадает в ярость."
	return "Широкий удар топора задевает бойцов рядом с целью. При 50% здоровья Гарт впадает в ярость."
