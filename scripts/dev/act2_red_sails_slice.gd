extends "res://scripts/dev/act2_golden_harvest_slice.gd"
## Runs the actual Golden Harvest route followed by the four isolated Red Sails cards.

const RULES := preload("res://scripts/event/act2_red_sails_rules.gd")
const RED_BATTLE := preload("res://scripts/dev/act2_red_sails_battle.gd")
const RED_TRAVEL := preload("res://scripts/dev/act2_red_sails_travel.gd")
const BATTLE := preload("res://scenes/battle/battle.tscn")
const ROUTE := [RULES.LEDGER, RULES.HEALER, RULES.RECEIPT, RULES.MARKET]
const PLATES := ["warehouse", "infirmary", "crossing", "market"]
const CONSEQUENCES := {
	RULES.PROOF: "Две печати сверены. У отряда копия документа о происхождении зерна.",
	RULES.WAGONS: "Возчики согласились ждать у пристани.",
	"treat": "Лекарь перевязал раненых.",
	"infirmary_supplied": "Оставлены припасы для второй койки.",
	"leave": "Отряд продолжил дорогу.",
	"book_recovered": "Книга поборов осталась у отряда.",
	"book_lost": "Книгу успели отправить на паром.",
	"market_cleared": "У рынка открыт проход к дороге.",
}

var episode := -1
var option_buttons: Dictionary = {}
var battle: Control
var card: RunCardData

func start_review() -> void:
	if stage in ["", "complete", "defeated", "blocked"]:
		episode = -1
	super.start_review()

func _summary_prefix() -> String:
	return "КРАСНЫЕ ПАРУСА" if episode >= 0 else super._summary_prefix()

func _summary_footer() -> String:
	return "Тестовый маршрут · без изменения сохранений" if episode >= 0 else super._summary_footer()

func safe_to_preview() -> bool:
	if not super.safe_to_preview():
		return false
	for id in ROUTE:
		if state.CARD_PATHS.has(id):
			return false
	return true

func _after_gart() -> void:
	if stage != "gart" or not safe_to_preview() or screen.stage != "completed":
		return
	if not RULE.CHOICES.has(RULE.story_context(state).outcome):
		return
	episode = 0
	_show_episode()

func _plate() -> Texture2D:
	return load("res://assets/pixel/act2_red_sails/%s.webp" % PLATES[episode]) as Texture2D

func _show_episode() -> void:
	_clear_screen()
	stage = "red_card"
	card = load("res://resources/cards/%s.tres" % ROUTE[episode]) as RunCardData
	screen = Control.new()
	_attach_screen()
	var backdrop := TextureRect.new()
	backdrop.texture = _plate()
	backdrop.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	screen.add_child(backdrop)
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var panel := Panel.new()
	panel.add_theme_stylebox_override("panel", SKIN.plate_style())
	screen.add_child(panel)
	panel.position = Vector2(125, 116)
	panel.size = Vector2(1030, 500)
	_label(panel, "КРАСНЫЕ ПАРУСА · %d / 4" % (episode + 1), Rect2(25, 22, 980, 32), 19, Color("d8b47b"))
	_label(panel, card.title, Rect2(25, 53, 980, 57), 34, Color("e8d8c0"), true)
	# The location plate stays separate from the exact player-selected card face.
	var art_well := Panel.new()
	art_well.add_theme_stylebox_override("panel", SKIN.plate_style())
	art_well.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(art_well)
	art_well.position = Vector2(27, 114)
	art_well.size = Vector2(486, 270)
	var illustration := TextureRect.new()
	illustration.name = "ActiveCardArt"
	illustration.texture = load(card.art_path) as Texture2D
	illustration.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	illustration.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	illustration.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	illustration.mouse_filter = Control.MOUSE_FILTER_IGNORE
	art_well.add_child(illustration)
	illustration.position = Vector2(7, 7)
	illustration.size = Vector2(472, 256)
	_label(panel, _description(), Rect2(29, 394, 482, 102), 17, Color("e8d8c0"))
	_label(panel, _party_summary(), Rect2(544, 114, 455, 98), 17, Color("e8d8c0"))
	option_buttons.clear()
	if RULES.LAYOUT.has(card.card_id):
		_build_options(panel)
	else:
		var encounter := load(card.target_path) as EncounterData
		_label(panel, encounter.formation_hint, Rect2(544, 222, 455, 112), 18, Color("d8b47b"))
		_button(panel, "РАССТАВИТЬ ОТРЯД", Rect2(544, 350, 455, 56), _start_battle).grab_focus()

func _description() -> String:
	if card.card_id != RULES.LEDGER:
		return card.card_text
	if RULE.story_context(state).grain_source_lead == "three_yards_miller_witness":
		return card.card_text + "\nМельник из Трёх Дворов подскажет, какую печать проверить. Копии ведомости пока нет."
	return card.card_text + "\nПисарь может найти запись сам. За поиск придётся заплатить."

func _build_options(panel: Control) -> void:
	var options: Array = RULES.LAYOUT[card.card_id]
	var focused := false
	for index in options.size():
		var choice: String = options[index][0]
		var title: String = options[index][1]
		var cost := RULES.price(state, card.card_id, choice)
		var button := _button(panel, title + (" · %d золота" % cost if cost > 0 else ""),
			Rect2(544, 228 + 66 * index, 455, 56), _choose.bind(choice))
		button.disabled = not RULES.available(state, card.card_id, choice)
		option_buttons[choice] = button
		if not button.disabled and not focused:
			button.grab_focus()
			focused = true
		if choice == "treat":
			var amounts := RULES.healing_preview(state)
			var detail: PackedStringArray = []
			for role in state.party_roles:
				detail.append("%s +%s HP" % [ROLE_NAMES.get(role, role), String.num(amounts[role], 1)])
			button.tooltip_text = ", ".join(detail)
			if not RULES.needs_treatment(state):
				button.text = "Лечение не требуется"
		elif choice == "leave" and card.card_id == RULES.HEALER and not RULES.needs_treatment(state):
			button.grab_focus()
		elif choice == "fund":
			button.tooltip_text = "Припасы для будущего лазарета."

func _button(parent: Control, title: String, bounds: Rect2, action: Callable) -> Button:
	var button := Button.new()
	button.text = title
	parent.add_child(button)
	button.position = bounds.position
	button.size = bounds.size
	UI.apply_action_button(button, UI.GOLD, true)
	button.pressed.connect(action)
	return button

func _choose(choice: String) -> void:
	if stage != "red_card" or not safe_to_preview():
		return
	var result := RULES.resolve(state, card.card_id, choice)
	if not result.is_empty():
		_open_travel(CONSEQUENCES[result.outcome])

func _start_battle() -> void:
	if stage != "red_card" or not safe_to_preview() or state.has_active_card():
		return
	state.select_encounter(card.target_path)
	_clear_screen()
	stage = "red_battle"
	battle = BATTLE.instantiate() as Control
	battle.set_script(RED_BATTLE)
	battle.set("market_motion_preview", card.card_id == RULES.MARKET)
	battle.set("isolated_encounter_review", true)
	battle.set("isolated_review_action_label", "ДАЛЬШЕ")
	battle.connect("isolated_review_finished", _after_red_battle, CONNECT_DEFERRED)
	screen = battle
	_attach_screen()

func _after_red_battle() -> void:
	if stage != "red_battle" or not is_instance_valid(battle) or not battle.get("battle_finished") or not safe_to_preview():
		return
	if not state.last_battle_won:
		_show_summary("defeated", "Красные паруса · отряд потерпел поражение.\n\n" + _party_summary())
		battle = null
		return
	for actor in battle.get("units"):
		if actor.team == 0 and actor.visual_role != "jack":
			state.record_battle_health(actor.visual_role, actor.hp if actor.alive else 0.0)
	state.heal_party_after_victory()
	var outcome := "market_cleared"
	if card.card_id == RULES.RECEIPT:
		outcome = "book_recovered" if battle.get("book_recovered") else "book_lost"
	state.set_event_outcome(card.card_id, outcome)
	_open_travel(CONSEQUENCES[outcome])
	battle = null

func _open_travel(copy: String) -> void:
	_clear_screen()
	stage = "red_travel"
	var travel := RED_TRAVEL.new()
	travel.plate = _plate()
	travel.caption = copy
	travel.party.assign(state.party_roles)
	travel.finished.connect(_next_episode, CONNECT_DEFERRED)
	screen = travel
	_attach_screen()

func _next_episode() -> void:
	if stage != "red_travel":
		return
	episode += 1
	if episode < ROUTE.size():
		_show_episode()
		return
	var report: PackedStringArray = []
	for id in ROUTE:
		var outcome: String = state.get_event_outcome(id)
		report.append(CONSEQUENCES.get(outcome, ""))
	_show_summary("complete", "%s\n\n%s" % ["\n".join(report), _party_summary()])
