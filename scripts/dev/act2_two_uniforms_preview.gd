extends Control
## Isolated F6 slice, using native Battle, UnitData and production planning.
signal linked_battle_finished(won: bool)

const START_GOLD := 35
const START_MISSING_HP := 26.0
const ROADSIDE := preload("res://scenes/dev/act2_roadside_table.tscn")
var linked_route := false
var linked_finished := false
const CARD: RunCardData = preload("res://resources/cards/act2_two_uniforms.tres")
const CARD_ART := preload("res://scripts/ui/card_art_catalog.gd")
const CARD_SKIN := preload("res://scripts/ui/card_ds3_skin.gd")
const TABLE_SKIN := preload("res://scripts/table/table_offer_skin.gd")
const ANIMATION_LIBRARY := preload("res://scripts/battle/unit_animation_library.gd")
const ROLES := ["royal_deserter_shield", "road_deserter_crossbow"]
const COUNTS := {"idle":4, "walk":6, "attack":6, "hit":3, "death":6}
const SAVE := preload("res://scripts/core/run_save_service.gd")
const MEMORY := preload("res://scripts/memory/memory_profile.gd")
const ARCHIVE := preload("res://scripts/core/wizard_archive.gd")

var party_picker: OptionButton
var formation_picker: OptionButton
var menu: Control
var card_preview: Button
var error_label: Label
var review_battle: Control

func _ready() -> void:
	if linked_route:
		var table := ROADSIDE.instantiate() as Control
		add_child(table)
		table.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		table.get_node("ReviewLegend").hide()
		table.set_process_unhandled_key_input(false)
	else:
		var background := TextureRect.new()
		background.texture = preload("res://assets/pixel/battle/arenas/act2_golden_harvest/two_uniforms.webp")
		background.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		background.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(background)
	var scrim := ColorRect.new()
	scrim.color = Color(0.018, 0.012, 0.010, 0.0 if linked_route else 0.50)
	scrim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scrim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(scrim)
	menu = Control.new()
	menu.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(menu)
	_build_card_preview()
	var panel := PanelContainer.new()
	panel.position = Vector2(740, 228) if linked_route else Vector2(590, 130)
	panel.size = Vector2(470, 430) if linked_route else Vector2(530, 460)
	menu.add_child(panel)
	var style := StyleBoxFlat.new()
	style.bg_color = Color("201612")
	style.border_color = Color("846342")
	style.set_border_width_all(1)
	style.content_margin_left = 28
	style.content_margin_right = 28
	style.content_margin_top = 22
	style.content_margin_bottom = 22
	panel.add_theme_stylebox_override("panel", style)
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 12)
	panel.add_child(content)
	content.add_child(_label("АКТ II · ЗОЛОТАЯ ЖАТВА / 1 ИЗ 2" if linked_route else "АКТ II · ЗОЛОТАЯ ЖАТВА", 17))
	content.add_child(_label(CARD.title, 33))
	content.add_child(_label("Состав отряда (тестовый, без наград)", 17))
	party_picker = OptionButton.new()
	party_picker.add_item("Рыцарь",1)
	party_picker.add_item("Рыцарь + Следопыт",2)
	party_picker.add_item("Рыцарь + Следопыт + Маг",3)
	party_picker.select(1)
	content.add_child(party_picker)
	content.add_child(_label("Вариант расстановки противников", 17))
	formation_picker = OptionButton.new()
	formation_picker.add_item("Арбалетчик на дальнем фланге",0)
	formation_picker.add_item("Арбалетчик на ближнем фланге",1)
	content.add_child(formation_picker)
	var launch := Button.new()
	launch.text = "НАЧАТЬ ПРОБНЫЙ БОЙ"
	launch.custom_minimum_size.y = 48
	launch.pressed.connect(_launch_selected)
	card_preview.pressed.connect(_launch_selected)
	content.add_child(launch)
	content.add_child(_label("35 золота, у каждого героя −26 HP на старте. Победа откроет встречу с Гартом. Пробный маршрут без наград и записи." if linked_route else "Нативный боевой план MISDEAL. Победа или поражение возвращают к обзору. Сохранения I акта не изменяются.", 15))
	error_label = _label("", 15)
	error_label.add_theme_color_override("font_color", Color("f1af9b"))
	content.add_child(error_label)
	if (card_preview.get_node("Art") as TextureRect).texture == null:
		_fail("Не найден утверждённый арт карты.")
		launch.disabled = true
		card_preview.disabled = true

func _build_card_preview() -> void:
	# Reuse the production Table face and catalog, not a baked card mockup.
	card_preview = Button.new()
	card_preview.name = "ApprovedCard"
	menu.add_child(card_preview)
	var art := TextureRect.new()
	art.name = "Art"
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.texture = CARD_ART.get_run_card_texture(CARD.card_id)
	card_preview.add_child(art)
	var copies := {"Title": CARD.title, "Type": CARD.type_label, "Description": TABLE_SKIN.short_description(CARD.card_text, 56), "Hint": "НАЧАТЬ БОЙ", "Mark": ""}
	for copy: String in copies:
		var label := Label.new()
		label.name = copy
		label.text = copies[copy]
		card_preview.add_child(label)
	CARD_SKIN.apply_table(card_preview)
	CARD_SKIN.fit_table_copy(card_preview.get_node("Title"), 18, 15, 2)
	CARD_SKIN.fit_table_copy(card_preview.get_node("Description"), 15, 13, 3)
	CARD_SKIN.grade(art)
	card_preview.position = Vector2(350, 248) if linked_route else Vector2(168, 132)
	card_preview.scale = Vector2.ONE * (1.20 if linked_route else 1.35)

func _launch_selected() -> void:
	launch_review(party_picker.get_selected_id(), formation_picker.get_selected_id())

func _label(message: String, point: int) -> Label:
	var label := Label.new()
	label.text = message
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size", point)
	label.add_theme_color_override("font_color", Color("e4cfad"))
	return label

func launch_review(party_count: int, formation: int) -> bool:
	if linked_finished or is_instance_valid(review_battle) or party_count < 1 or party_count > 3 or formation < 0 or formation > 1:
		return false
	var state := get_node_or_null("/root/RunState")
	if state == null or not SAVE.instance().path.is_empty() or not MEMORY.instance().path.is_empty() or not ARCHIVE.instance().path.is_empty():
		return _fail("Откройте сцену отдельно через F6. Пробный бой не использует сохранения.")
	if state.CARD_PATHS.has(CARD.card_id):
		return _fail("Карта ещё не должна попадать в колоду I акта.")
	var encounter := load(CARD.target_path) as EncounterData
	if encounter == null or encounter.get_formation_count() != 2 or encounter.enemy_unit_paths.size() != 2:
		return _fail("Неполная конфигурация боя.")
	for role in ROLES:
		var frames: SpriteFrames = ANIMATION_LIBRARY.get_frames(role)
		if not ANIMATION_LIBRARY.is_polished_enemy_frames(role, frames):
			return _fail("Неполный авторский атлас: " + role)
		for animation in COUNTS:
			if not frames.has_animation(animation) or frames.get_frame_count(animation) != COUNTS[animation]:
				return _fail("Неполная анимация %s / %s" % [role, animation])
	for i in range(party_count):
		var role: String = state.HERO_ROLES[i]
		if not ANIMATION_LIBRARY.is_approved_hero_frames(role, ANIMATION_LIBRARY.get_frames(role)):
			return _fail("Отсутствует утверждённый атлас героя: " + role)
	var scene := load("res://scenes/battle/battle.tscn") as PackedScene
	if scene == null:
		return _fail("Не удалось загрузить настоящий Battle.")
	state.reset_run()
	if not state.choose_protagonist("knight"):
		return _fail("Не удалось выбрать героя.")
	for i in range(1, party_count):
		if not state.recruit_companion(state.HERO_ROLES[i], "Временный состав для проверки второго акта."):
			return _fail("Не удалось подготовить отряд.")
	if linked_route:
		state.gold = START_GOLD
		for role in state.party_roles:
			state.change_hero_hp(role, -START_MISSING_HP)
	state.select_encounter(CARD.target_path)
	state.combat_formation_by_card[CARD.card_id] = formation
	# No active card: no campaign rewards, archive, save, or Last Deal.
	review_battle = scene.instantiate() as Control
	review_battle.set("isolated_encounter_review", true)
	if linked_route:
		review_battle.set("isolated_review_action_label", "ДАЛЬШЕ")
	review_battle.connect("isolated_review_finished", _on_battle_review_finished, CONNECT_DEFERRED)
	menu.hide()
	add_child(review_battle)
	review_battle.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var seen: Array[String] = []
	for actor in review_battle.get("units"):
		if actor.team != 1:
			continue
		if not actor.uses_polished_enemy_art or actor.sprite_frames != ANIMATION_LIBRARY.get_frames(actor.visual_role):
			_return_to_review()
			return _fail("Боевой актёр не использует оригинальный атлас: " + actor.visual_role)
		seen.append(actor.visual_role)
	if seen.size() != 2 or not seen.has(ROLES[0]) or not seen.has(ROLES[1]):
		_return_to_review()
		return _fail("Неполный состав противников.")
	print("ACT2_TWO_UNIFORMS_READY: native Battle, %d heroes, formation %d, two original 25-pose humans" % [party_count, formation])
	return true

func _on_battle_review_finished() -> void:
	if not is_instance_valid(review_battle) or not review_battle.get("battle_finished"):
		return
	var state := get_node_or_null("/root/RunState")
	if state == null or not SAVE.instance().path.is_empty() or not MEMORY.instance().path.is_empty() or not ARCHIVE.instance().path.is_empty() or state.has_active_card():
		return
	var won: bool = state.last_battle_won
	linked_finished = linked_route
	# Same health transition as normal victories. Never grant campaign rewards,
	# resolve an Act I card, or record a defeat/Last Deal for an isolated route.
	if linked_route and won:
		for unit in review_battle.get("units"):
			if unit.team == 0 and unit.visual_role != "jack":
				state.record_battle_health(unit.visual_role, unit.hp if unit.alive else 0.0)
		state.heal_party_after_victory()
	_return_to_review()
	if linked_route:
		menu.hide()
		linked_battle_finished.emit(won)

func _return_to_review() -> void:
	if is_instance_valid(review_battle):
		# Stop the preview-owned SFX before destroying its whole scene tree.
		_stop_review_audio(review_battle)
		remove_child(review_battle)
		review_battle.queue_free()
	review_battle = null
	menu.show()
	error_label.text = ""

func _stop_review_audio(node: Node) -> void:
	if node is AudioStreamPlayer:
		node.stop()
		node.stream = null
	for child in node.get_children():
		_stop_review_audio(child)

func _fail(message: String) -> bool:
	error_label.text = message
	push_error("Act II Two Uniforms: " + message)
	return false
