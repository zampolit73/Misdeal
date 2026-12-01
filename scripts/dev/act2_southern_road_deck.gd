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
const READER := preload("res://scenes/table/card_lore_inspect.tscn")
const GART_MILL := preload("res://assets/pixel/intro/act2_gateway/gart_mill.webp")
const CHAPTER_PLATES := [
	"res://assets/pixel/table/act2_roadside/roadside_background.webp",
	"res://assets/pixel/act2_red_sails/crossing.webp",
	"res://assets/pixel/act2_red_sails/market.webp",
]
const ROMAN := ["I", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX", "X", "XI", "XII", "XIII"]
const SKIN := preload("res://scripts/ui/event_choice_skin.gd")
const CHOICE_VIEW := preload("res://scripts/ui/event_choice_presentation.gd")
const UI := preload("res://scripts/ui/misdeal_ui_kit.gd")
const SAVE := preload("res://scripts/core/run_save_service.gd")
const MEMORY := preload("res://scripts/memory/memory_profile.gd")
const ARCHIVE := preload("res://scripts/core/wizard_archive.gd")
const TITLES := ["ЗОЛОТАЯ ЖАТВА", "КРАСНЫЕ ПАРУСА", "ВОЛЬНАЯ ЯРМАРКА"]
const ROLES := {"knight":"Рыцарь", "ranger":"Следопыт", "mage":"Маг"}
const CHOICE_REQUIREMENTS := {
	"repair_iron": "Требуется железо кузнеца",
	"wheel": "Требуется колесо со старого тракта",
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

func _ready() -> void:
	state = get_node_or_null("/root/RunState")
	_show_start()

func _safe() -> bool:
	if state == null: return false
	if campaign_live: return not SAVE.instance().path.is_empty()
	return SAVE.instance().path.is_empty() and MEMORY.instance().path.is_empty() and ARCHIVE.instance().path.is_empty()

func _new_screen(next: String) -> void:
	if is_instance_valid(screen):
		remove_child(screen)
		screen.queue_free()
	phase = next
	screen = Control.new()
	add_child(screen)
	screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func _show_start() -> void:
	_new_screen("setup")
	_mount_table()
	var panel := _panel(Rect2(250, 230, 780, 418))
	_label(panel, "ЮЖНАЯ ДОРОГА · АКТ II", Rect2(24, 17, 732, 52), 31)
	if not _safe():
		_label(panel, "Запустите сцену отдельно через F6.", Rect2(24, 96, 732, 60), 20)
		return
	_label(panel, "Двенадцать выборов на дороге. Гарт ждёт у городских ворот.", Rect2(34, 84, 712, 57), 19)
	var party := OptionButton.new()
	party.position = Vector2(200, 169)
	party.size = Vector2(380, 50)
	for pick in ["Рыцарь", "Рыцарь + Следопыт", "Рыцарь + Следопыт + Маг"]:
		party.add_item(pick)
	party.select(2)
	panel.add_child(party)
	_button(panel, "НАЧАТЬ ЗАБЕГ", Rect2(200, 276, 380, 57), func(): start_review(party.selected + 1, randi()))

func start_review(count: int, route_seed: int) -> bool:
	if campaign_live or not _safe() or phase != "setup" or not campaign_source.is_empty() or count < 1 or count > 3:
		return false
	state.reset_run()
	if not state.choose_protagonist("knight"):
		return false
	for index in range(1, count):
		if not state.recruit_companion(state.HERO_ROLES[index], "Состав пробного забега Южной дороги"):
			return false
	state.gold = 40
	route.setup(route_seed)
	active_seed = route_seed
	last_message = ""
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

func _show_offers() -> void:
	_new_screen("offer")
	_mount_table()
	var offers := route.deal()
	var header := _panel(Rect2(190, 20, 900, 142))
	var slot := route.history.size() + 1
	var chapter: String = TITLES[mini((slot - 1) / 4, 2)]
	_label(header, "ГОРОДСКИЕ ВОРОТА" if slot == 13 else chapter, Rect2(12, 8, 876, 41), 28)
	_label(header, _status(), Rect2(12, 51, 876, 30), 17)
	var excerpt: String = last_message
	if slot in [1, 5, 9, 13]:
		excerpt = [
			"У мельницы Гарт раздаёт хлеб. Дорога к городу всё ещё открыта.",
			"Люди Гарта открыли переправу. Теперь они берут плату даже с рыбаков.",
			"Семьи покидают ярмарку. Гарт удерживает обоз и возчиков у заставы.",
			"Гарт просит гарантий для деревень. Герой требует сначала отпустить людей."
		][(slot - 1) / 4]
	_label(header, excerpt, Rect2(24, 87, 852, 43), 16)
	_show_progress(slot)
	var first: Button
	for index in offers.size():
		var position := Vector2(482.0, 231.0) if offers.size() == 1 else Vector2(302.0 + 360.0 * index, 231.0)
		var card := _offer_card(offers[index], position, slot)
		if index == 0:
			first = card
	_button(screen, "ЖУРНАЛ ДОРОГИ", Rect2(975, 641, 245, 48), _show_journal)
	_label(screen, "Описание карты · ПКМ / I", Rect2(515, 641, 250, 35), 15)
	if is_instance_valid(first):
		first.grab_focus()

func _show_progress(slot: int) -> void:
	var track := _panel(Rect2(332, 170, 616, 46))
	track.name = "RoadProgress"
	track.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for index in ROMAN.size():
		var step := Label.new()
		step.name = "Step" + ROMAN[index]
		step.text = ROMAN[index]
		var x := 15 + index * 42 + (index / 4) * 12
		step.position = Vector2(x, 6)
		step.size = Vector2(38, 32)
		step.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		step.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		step.add_theme_font_override("font", SKIN.serif(index == slot - 1))
		step.add_theme_font_size_override("font_size", 15)
		var ink := Color("a79988")
		if index < route.history.size():
			ink = Color("cb9e64")
		elif index == slot - 1:
			ink = Color("ffe7b2")
			var outline := StyleBoxFlat.new()
			outline.bg_color = Color("502c24")
			outline.border_color = Color("c39c61")
			outline.set_border_width_all(1)
			outline.set_corner_radius_all(3)
			step.add_theme_stylebox_override("normal", outline)
		step.add_theme_color_override("font_color", ink)
		step.mouse_filter = Control.MOUSE_FILTER_IGNORE
		track.add_child(step)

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
	if data.id == RUN.BOSS_ID:
		kind = "БОСС"
	var copies := {
		"Title": data.title.to_upper(), "Type": kind, "Description": OFFER_COPY.short_description(data.description, 92),
		"Hint": "ВЫБРАТЬ", "Mark": ""
	}
	for key: String in copies:
		var label := Label.new()
		label.name = key
		label.text = copies[key]
		button.add_child(label)
	CARD_SKIN.apply_table(button)
	CARD_SKIN.fit_table_copy(button.get_node("Title"), 18, 13, 2)
	CARD_SKIN.fit_table_copy(button.get_node("Description"), 15, 12, 3)
	CARD_SKIN.update_table_roman(button, slot)
	CARD_SKIN.grade(art)
	button.position = position
	button.scale = Vector2.ONE * 1.16
	button.pressed.connect(choose_card.bind(data.id))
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
	var keyboard: bool = event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_I
	if (secondary_click or keyboard) and _inspect_card(button, data, kind):
		button.accept_event()

func _inspect_card(button: Button, data: Dictionary, kind: String) -> bool:
	if phase != "offer" or _offer_modal_open():
		return false
	button.grab_focus()
	var reader := READER.instantiate() as Control
	reader.name = "JourneyCardReader"
	screen.add_child(reader)
	reader.call("present", data.title, kind, data.description, button.get_node("Art").texture)
	return true

func _offer_modal_open() -> bool:
	return screen.has_node("JourneyJournal") or screen.has_node("JourneyCardReader")

func choose_card(id: String) -> bool:
	if phase != "offer" or _offer_modal_open() or not _safe():
		return false
	var before:=_transaction() if campaign_live else {}
	if not route.choose(id): return false
	campaign_formation=0
	if campaign_live and not _commit_campaign("card",last_message):
		_rollback(before)
		_show_save_error()
		return false
	_show_card()
	return true

func _show_card() -> void:
	_new_screen("card")
	_mount_table()
	var data: Dictionary = route.active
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

	var copy: String = data.description
	if data.id == RED_RULES.LEDGER:
		var lead: String = RUN.GART_BREAD.story_context(state).grain_source_lead
		if lead == "three_yards_miller_witness":
			copy += "\nМельник подскажет, какую печать сверить. Копии пока нет."
	_label(panel, copy, Rect2(32, 344, 466, 139), 19)
	_label(panel, _status(), Rect2(542, 83, 470, 66), 16)
	if data.has("fight"):
		if data.id == RUN.BOSS_ID:
			_label(panel, "Широкий удар топора задевает бойцов рядом с целью. При 50% здоровья Гарт впадает в ярость.", Rect2(542, 151, 470, 100), 18)
		formation = null
		if data.fight.get("alternate", false):
			formation = OptionButton.new()
			formation.add_item("Прямая позиция")
			formation.add_item("Боковой подход")
			if campaign_live: formation.select(campaign_formation)
			panel.add_child(formation)
			formation.position = Vector2(542, 173)
			formation.size = Vector2(470, 47)
		var advance := _button(panel, "РАССТАВИТЬ ОТРЯД", Rect2(542, 260, 470, 56), start_battle)
		advance.grab_focus()
		return

	var focused := false
	for index in options.size():
		var option := options[index]
		var copy_option: String = option.label
		if int(option.get("gold", 0)) < 0:
			copy_option += " · %d золота" % -int(option.gold)
		if option.has("debt"):
			copy_option += " · долг %d золота" % int(option.debt)
		if option.has("heal"):
			copy_option += " · до +%d HP каждому" % int(option.heal)
		var choice := _button(panel, copy_option, Rect2(542, 168 + 65 * index, 470, 52), choose_event.bind(option.id))
		choice.disabled = not option.enabled
		choice.clip_text = true
		if choice.disabled:
			choice.tooltip_text = copy_option + "\nУсловия этого выбора пока не выполнены."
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
	backdrop.self_modulate = Color(0.48, 0.45, 0.43)
	screen.add_child(backdrop)
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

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
		card.set_meta("event_cost", "%d золота" % -gold if gold < 0 else "Без платы")
		var kind := "МОНЕТА" if gold < 0 else "ВЫБОР"
		if option.id in ["pass", "leave", "refuse"]:
			kind = "ОТКАЗ"
		card.set_meta("event_kind", kind)
		var outcome := PackedStringArray([option.choice_preview])
		if gold > 0:
			outcome.append("+%d золота" % gold)
		if option.has("debt"):
			outcome.append("Долг: %d золота" % int(option.debt))
		if option.has("heal"):
			outcome.append("До +%d HP каждому" % int(option.heal))
		if option.has("relic"):
			var relic := state.get_artifact(option.relic) as ArtifactData
			if relic != null:
				outcome.append(relic.description)
		card.set_meta("event_outcome", "\n".join(outcome))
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
	var stats := Label.new()
	title.text = data.title
	description.text = data.description
	if data.id == RED_RULES.LEDGER and RUN.GART_BREAD.story_context(state).grain_source_lead == "three_yards_miller_witness":
		quote.text = "Мельник подскажет, какую печать сверить. Копии пока нет."
	stats.text = _status()
	for label in [title, quote, description, result, stats]:
		screen.add_child(label)
	var presentation := CHOICE_VIEW.new()
	screen.add_child(presentation)
	presentation.track(cards)
	presentation.build(screen, row, title, quote, description, result, [stats], cards)
	for index in cards.size():
		cards[index].pressed.connect(choose_event.bind(options[index].id))

func _choice_restriction(option: Dictionary, gold: int) -> String:
	if state.gold + gold < 0:
		return "Не хватает золота"
	if option.has("relic") and state.has_artifact(option.relic):
		return "Реликвия уже есть у отряда"
	for fact in option.get("requires", []):
		if not route.facts.has(fact) and CHOICE_REQUIREMENTS.has(fact):
			return CHOICE_REQUIREMENTS[fact]
	return "Условия этого выбора пока не выполнены"

func choose_event(choice: String) -> bool:
	if phase != "card" or not _safe():
		return false
	var id: String = route.active.id
	var before:=_transaction() if campaign_live else {}
	var message := route.resolve_event(state, choice)
	if message.is_empty():
		return false
	if campaign_live and not _commit_campaign("offer",message):
		_rollback(before)
		_show_save_error()
		return false
	_continue_after(id, message, state.get_event_outcome(id))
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
	else:
		battle.set_script(DECK_BATTLE)
		battle.set("road_card", route.active)
		battle.set("road_facts", route.facts)
	battle.set("isolated_encounter_review", true)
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
		state.heal_party_after_victory()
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
		state.heal_party_after_victory()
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
		battle.continue_button.text="ДАЛЬШЕ"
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
	battle.RESULT_VISUAL.show_save_error(battle.get_node("ResultOverlay"),battle.status_label.text)
	_show_save_error()

func _accept_campaign_last_deal() -> void:
	if campaign_battle_phase!="last_deal" or not state.last_deal_pending: return
	var before:=_transaction()
	if not state.accept_last_deal() or not _commit_campaign("card","Последняя сделка оплачена"):
		_rollback(before)
		battle.last_deal_accept_button.disabled=false
		battle.last_deal_refuse_button.disabled=false
		battle.RESULT_VISUAL.show_save_error(battle.get_node("ResultOverlay"),SAVE.instance().error_message)
		_show_save_error()
		return
	last_message="Последняя сделка оплачена"
	_cleanup_campaign_battle()
	_show_card()
	_open_battle()

func _after_campaign_battle() -> void:
	if campaign_battle_phase.is_empty():
		_campaign_battle_result(state.last_battle_won)
		if campaign_battle_phase.is_empty(): return
		if campaign_battle_phase=="last_deal":
			# A failed defeat save originally used a single retry action.
			# Rebuild the real two-choice result after the retry succeeds.
			battle.RESULT_VISUAL.present(battle.get_node("ResultOverlay"),false,battle.encounter.title,battle.status_label.text)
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
			battle.last_deal_refuse_button.disabled=false
			_show_save_error()
			return
		campaign_battle_phase="done"
		campaign_battle_message=message
	var next:=campaign_battle_phase
	var id:=campaign_battle_id
	var message:=campaign_battle_message
	_cleanup_campaign_battle()
	match next:
		"offer": _continue_after(id,message)
		"epilogue": _show_ending()
		"done": _show_end(false,message)

func _cleanup_campaign_battle() -> void:
	for child in battle.find_children("*","AudioStreamPlayer",true,false):
		var player:=child as AudioStreamPlayer
		player.stop()
		player.stream=null
	battle=null
	campaign_battle_phase=""

func _continue_after(id: String, message: String, resolved_action := "") -> void:
	last_message = message
	if TRAVEL_BATCH1.FILM.supports(id, resolved_action):
		var movie := TRAVEL_BATCH1.new()
		if movie.prepare(id, state.party_roles, resolved_action, message):
			_new_screen("travel")
			movie.finished.connect(_show_offers, CONNECT_DEFERRED)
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
			_new_screen("travel")
			movie.finished.connect(_show_offers, CONNECT_DEFERRED)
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
	travel.finished.connect(_show_offers, CONNECT_DEFERRED)
	screen.add_child(travel)
	travel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func _show_ending() -> void:
	_new_screen("epilogue")
	_mount_table()
	var panel := _panel(Rect2(190, 207, 900, 439))
	_label(panel, "ГОРОДСКИЕ ВОРОТА ОТКРЫТЫ", Rect2(25, 20, 850, 57), 29)
	_label(panel, "Гарт разбит. Возчики свободны. Куда отправить уцелевшее зерно?", Rect2(45, 96, 810, 61), 20)
	_button(panel, "Отправить в город", Rect2(180, 190, 540, 54), choose_ending.bind("city"))
	_button(panel, "Вернуть деревням", Rect2(180, 256, 540, 54), choose_ending.bind("villages"))
	var divide := _button(panel, "Разделить зерно по происхождению", Rect2(180, 322, 540, 54), choose_ending.bind("divide"))
	divide.disabled = not (route.facts.has("grain_proof") and route.facts.has("transport"))
	divide.tooltip_text = "Нужны сверенная ведомость и транспорт."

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

func _show_end(victory: bool, message: String) -> void:
	_new_screen("done")
	_mount_table()
	var panel := _panel(Rect2(220, 220, 840, 420))
	_label(panel, "АКТ II ПРОЙДЕН" if victory else "ОТРЯД ПОТЕРПЕЛ ПОРАЖЕНИЕ", Rect2(30, 18, 780, 67), 30)
	_label(panel, message, Rect2(40, 104, 760, 74), 21)
	_label(panel, _status(), Rect2(40, 187, 760, 52), 16)
	if campaign_live:
		_button(panel,"В ГЛАВНОЕ МЕНЮ",Rect2(220,294,400,54),func(): ROUTER.change_to(self,"res://scenes/main/main.tscn"))
	elif campaign_source.is_empty():
		_button(panel, "НОВЫЙ ЗАБЕГ", Rect2(220, 294, 400, 54), _show_start)
	else:
		_button(panel, "ЗАКРЫТЬ ПРОВЕРКУ", Rect2(220, 294, 400, 54), func(): get_tree().quit())
	_button(panel, "Журнал дороги", Rect2(280, 360, 280, 43), _show_journal)

func _show_journal() -> void:
	if phase not in ["offer", "done"] or _offer_modal_open():
		return
	var previous := get_viewport().gui_get_focus_owner()
	var covered := _panel(Rect2(130, 30, 1020, 659))
	covered.name = "JourneyJournal"
	_label(covered, "ЖУРНАЛ ЮЖНОЙ ДОРОГИ · %d / XII" % route.history.size(), Rect2(30, 11, 960, 47), 24)
	if route.history.is_empty():
		_label(covered, "Дорога ещё впереди.", Rect2(30, 150, 960, 74), 20)
	for index in route.history.size():
		var record: Dictionary = route.history[index]
		_label(covered, "%02d · %s — %s" % [index+1, record.title, record.result],
			Rect2(22, 65 + 42 * index, 976, 40), 16)
	var close := _button(covered, "ЗАКРЫТЬ", Rect2(330, 588, 360, 46), func():
		covered.queue_free()
		if is_instance_valid(previous):
			previous.grab_focus())
	close.focus_next = NodePath(".")
	close.focus_previous = NodePath(".")
	close.grab_focus()

func _status() -> String:
	var parts: PackedStringArray = ["Золото %d" % state.gold]
	if not campaign_source.is_empty() and state.wizard_debt_active:
		parts.append("Долг I акта")
	for role in state.party_roles:
		parts.append("%s %s/%s HP" % [ROLES.get(role, role), String.num(state.get_hero_current_hp(role), 1), String.num(state.get_hero_max_hp(role), 1)])
	return "  ·  ".join(parts)

func _panel(bounds: Rect2) -> Panel:
	var panel := Panel.new()
	panel.add_theme_stylebox_override("panel", SKIN.plate_style())
	screen.add_child(panel)
	panel.position = bounds.position
	panel.size = bounds.size
	return panel

func _label(parent: Control, copy: String, bounds: Rect2, points: int) -> void:
	var label := Label.new()
	label.text = copy
	label.position = bounds.position
	label.size = bounds.size
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_override("font", SKIN.serif())
	label.add_theme_font_size_override("font_size", points)
	label.add_theme_color_override("font_color", Color("e8d8c0"))
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(label)

func _button(parent: Control, copy: String, bounds: Rect2, action: Callable) -> Button:
	var button := Button.new()
	button.text = copy
	button.position = bounds.position
	button.size = bounds.size
	UI.apply_action_button(button, UI.GOLD, true)
	parent.add_child(button)
	button.pressed.connect(action)
	return button
