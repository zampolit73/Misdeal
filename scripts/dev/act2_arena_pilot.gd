extends Control
## Direct F6 review of three candidate arenas with native Battle.

const RUN := preload("res://scripts/core/act2_southern_road_run.gd")
const BATTLE := preload("res://scenes/battle/battle.tscn")
const PILOT := preload("res://scripts/dev/act2_arena_pilot_battle.gd")
const ROLES_PILOT := preload("res://scripts/dev/act2_enemy_roles_pilot_battle.gd")
const ROLES_BATCH2 := preload("res://scripts/dev/act2_enemy_roles_batch2_battle.gd")
const SAVE := preload("res://scripts/core/run_save_service.gd")
const MEMORY := preload("res://scripts/memory/memory_profile.gd")
const ARCHIVE := preload("res://scripts/core/wizard_archive.gd")
const ANIMATION_LIBRARY := preload("res://scripts/battle/unit_animation_library.gd")
const SKIN := preload("res://scripts/ui/event_choice_skin.gd")
const CARD_IDS := ["act2_sack_under_canvas", "act2_broken_signpost", "act2_night_collectors"]
const MILL_CARD_IDS := ["act2_mill_channel", "act2_flour_on_boots", "act2_water_gate"]

const FOREST_CARD_IDS := ["act2_watchtower_whistle", "act2_snare_on_trail", "act2_pine_marks"]

const STONE_ROAD_CARD_IDS := ["act2_white_dust", "act2_three_stone_knocks", "act2_convoy_in_ditch"]

const FAIR_CARD_IDS := ["act2_sealed_granary", "act2_burning_hay", "act2_guard_change"]

const CITY_CARD_IDS := ["act2_signal_horn", "act2_false_pass", "act2_two_captains_yard"]
const ROLES_CARD_IDS := ["act2_watchtower_whistle", "act2_three_stone_knocks", "act2_signal_horn"]
const BATCH2_CARD_IDS := ["act2_snare_on_trail", "act2_sack_under_canvas", "act2_burning_hay", "act2_two_captains_yard"]
const BATCH2_ROLES := ["road_trapper", "road_cleaver", "road_firepot", "road_banner"]
const DIVERSITY_CARD_IDS := ["act2_broken_signpost", "act2_night_collectors", "act2_water_gate", "act2_convoy_in_ditch", "act2_sealed_granary", "act2_guard_change", "act2_false_pass"]
const DIVERSITY_ROLES := ["road_spearman", "road_cutthroat"]
const DIVERSITY_COMBOS := ["АРБАЛЕТ · КОПЬЁ", "ГОЛОВОРЕЗ · ЗАСЛОН", "КОПЬЁ · РЕЗЕРВ", "РУБАКА · ПЕРЕХВАТ", "ЩИТ · ЛЕКАРЬ", "АРБАЛЕТ · ЗНАМЯ", "АРБАЛЕТ · ГОЛОВОРЕЗ"]
const ROLE_TITLES := {"gart": "ГАРТ", "road_scout": "ДОЗОРНЫЙ", "road_field_medic": "ПОЛЕВОЙ ЛЕКАРЬ", "road_trapper": "ЛОВЧИЙ", "road_cleaver": "РУБАКА", "road_firepot": "ПОДЖИГАТЕЛЬ", "road_banner": "ЗНАМЕНОСЕЦ", "road_spearman": "КОПЕЙЩИК", "road_cutthroat": "ГОЛОВОРЕЗ"}

@export_enum("Road:1", "Mills:2", "Forest:3", "StoneRoad:4", "FreeFair:5", "City:6", "Gart:7", "HumanRoles:8", "HumanRoles2:9", "HumanDiversity:10", "LivingPaths:11") var review_batch: int = 1

func card_ids() -> Array:
	match review_batch:
		2: return MILL_CARD_IDS
		3: return FOREST_CARD_IDS
		4: return STONE_ROAD_CARD_IDS
		5: return FAIR_CARD_IDS
		6: return CITY_CARD_IDS
		7: return [RUN.BOSS_ID]
		8: return ROLES_CARD_IDS
		9: return BATCH2_CARD_IDS
		10: return DIVERSITY_CARD_IDS
		11: return ["act2_broken_signpost", "act2_snare_on_trail"]
		_: return CARD_IDS

var menu: Control
var party: OptionButton
var battle: Control
var error_label: Label
var animation_review: Control
var animation_sprites: Array[AnimatedSprite2D] = []

func _safe() -> bool:
	return SAVE.instance().path.is_empty() and MEMORY.instance().path.is_empty() and ARCHIVE.instance().path.is_empty()

func _ready() -> void:
	menu = Control.new()
	add_child(menu)
	menu.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var background := ColorRect.new()
	background.color = Color("140e0c")
	menu.add_child(background)
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var title_by_batch := {1: "ЮЖНАЯ ДОРОГА · ПРОБНЫЕ АРЕНЫ", 2: "ЗОЛОТАЯ ЖАТВА · МЕЛЬНИЧНЫЕ АРЕНЫ", 3: "КРАСНЫЕ ПАРУСА · ЛЕСНЫЕ АРЕНЫ", 4: "ДОРОГА К ЯРМАРКЕ · ПРОБНЫЕ АРЕНЫ", 5: "ВОЛЬНАЯ ЯРМАРКА · ПРОБНЫЕ АРЕНЫ", 6: "ГОРОДСКИЕ ВОРОТА · ПРОБНЫЕ АРЕНЫ", 7: "XIII · ВОРОТА ЮЖНОЙ ДОРОГИ", 8: "ЮЖНАЯ ДОРОГА · НОВЫЕ ПРОТИВНИКИ", 9: "ЮЖНАЯ ДОРОГА · 4 НОВЫЕ РОЛИ", 10: "ЮЖНАЯ ДОРОГА · БОЕВОЕ РАЗНООБРАЗИЕ", 11: "ЮЖНАЯ ДОРОГА · ЖИВЫЕ АРЕНЫ"}
	var heading := _label(title_by_batch[review_batch], 30)
	heading.position = Vector2(40, 24)
	heading.size = Vector2(1200, 50)
	menu.add_child(heading)
	var boss_review := review_batch == 7
	var roles_review := review_batch == 8
	var batch2_review := review_batch == 9
	var diversity_review := review_batch == 10
	var subtitle := _label("Гарт усилен: широкий удар топора и ярость при половине здоровья. Два варианта боя. F6." if boss_review else "Три локации из утверждённых карт. Настоящий боевой план и живые противники. Только F6.", 18)
	if review_batch == 11:
		subtitle.text = "Выберите состав отряда и арену. Пробные бои не меняют сохранения."
	elif diversity_review:
		subtitle.text = "Семь составов из полной колоды: длинное копьё, охота на тыл и новые сочетания."
	elif roles_review:
		subtitle.text = "Дозорный: лук и перехват сигнала. Лекарь: лечение союзников. Изолированная проверка F6."
	elif batch2_review:
		subtitle.text = "Силок · тяжёлый удар · поджог · знамя. Четыре полных атласа и настоящие бои."
	subtitle.position = Vector2(40, 78)
	subtitle.size = Vector2(1200, 50)
	menu.add_child(subtitle)
	var ids := card_ids()
	for i in ids.size():
		var card := _find_card(ids[i])
		var panel := Panel.new()
		panel.add_theme_stylebox_override("panel", SKIN.plate_style())
		panel.position = Vector2(352, 132) if boss_review else Vector2(30 + i * 410, 150)
		panel.size = Vector2(576, 408) if boss_review else Vector2(400, 345)
		if review_batch == 11:
			panel.position.x = 235 + i * 410
		elif batch2_review:
			panel.position = Vector2(20 + i * 315, 150)
			panel.size = Vector2(295, 345)
		elif diversity_review:
			panel.position = Vector2(20 + (i % 4) * 315, 130 + int(i / 4) * 202)
			panel.size = Vector2(295, 192)
		menu.add_child(panel)
		var picture := TextureRect.new()
		picture.position = Vector2(8, 8)
		picture.size = Vector2(560, 315) if boss_review else Vector2(384, 216)
		if batch2_review:
			picture.position = Vector2(8, 25)
			picture.size = Vector2(279, 196)
		elif diversity_review:
			picture.size = Vector2(279, 105)
		picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		picture.texture = preload("res://scripts/dev/act2_living_paths_v15.gd").plate(ids[i]) if review_batch == 11 else load(PILOT.PILOT_PLATES[ids[i]]) as Texture2D
		picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
		panel.add_child(picture)
		var title := _label(("XIII · %s" % card.title) if boss_review else ("%d · %s" % [card.number, card.title]), 21)
		title.position = Vector2(8, 323) if boss_review else Vector2(8, 224)
		title.size = Vector2(560, 30) if boss_review else Vector2(384, 44)
		if batch2_review:
			title.size.x = 279
			title.add_theme_font_size_override("font_size", 18)
		elif diversity_review:
			title.position = Vector2(8, 113)
			title.size = Vector2(279, 30)
			title.add_theme_font_size_override("font_size", 16)
		panel.add_child(title)
		var launch := Button.new()
		launch.text = ("ПЕРЕХВАТ ДОЗОРНОГО" if i != 1 else "РЕЗЕРВ С ЛЕКАРЕМ") if roles_review else "ПРОБНЫЙ БОЙ"
		launch.position = Vector2(24, 280)
		launch.size = Vector2(352, 52)
		if batch2_review:
			launch.text = ROLE_TITLES[BATCH2_ROLES[i]]
			launch.position.x = 12
			launch.size.x = 271
		elif diversity_review:
			launch.text = DIVERSITY_COMBOS[i]
			launch.position = Vector2(12, 148)
			launch.size = Vector2(271, 36)
			launch.add_theme_font_size_override("font_size", 14)
		launch.disabled = not _safe() or picture.texture == null
		launch.pressed.connect(_launch_from_menu.bind(ids[i]))
		panel.add_child(launch)
		if boss_review:
			launch.text = "С ПОДКРЕПЛЕНИЕМ"
			launch.position = Vector2(16, 356)
			launch.size = Vector2(264, 44)
			var deserters := Button.new()
			deserters.text = "ДЕЗЕРТИРЫ УШЛИ"
			deserters.position = Vector2(296, 356)
			deserters.size = Vector2(264, 44)
			deserters.disabled = launch.disabled
			deserters.pressed.connect(_launch_from_menu.bind(ids[i], 0, true))
			panel.add_child(deserters)
		elif (review_batch == 5 or diversity_review) and card.fight.get("alternate", false):
			launch.text = "ОСНОВНОЙ"
			launch.size.x = 172
			var alternate := Button.new()
			alternate.text = "БОКОВОЙ"
			alternate.position = Vector2(204, 280)
			alternate.size = Vector2(172, 52)
			if diversity_review:
				launch.size.x = 130
				alternate.position = Vector2(151, 148)
				alternate.size = Vector2(132, 36)
				alternate.add_theme_font_size_override("font_size", 14)
			alternate.disabled = launch.disabled
			alternate.pressed.connect(_launch_from_menu.bind(ids[i], 1))
			panel.add_child(alternate)
	var party_label := _label("Состав отряда", 20)
	party_label.position = Vector2(200, 553 if boss_review else 530)
	party_label.size = Vector2(300, 45)
	menu.add_child(party_label)
	party = OptionButton.new()
	party.position = Vector2(510, 553 if boss_review else 530)
	party.size = Vector2(540, 48)
	for pick in ["Рыцарь", "Рыцарь + Следопыт", "Рыцарь + Следопыт + Маг"]:
		party.add_item(pick)
	party.select(2)
	menu.add_child(party)
	error_label = _label("" if _safe() else "Откройте эту сцену отдельно через F6.", 18)
	error_label.position = Vector2(40, 668 if boss_review or roles_review or batch2_review or diversity_review else 600)
	error_label.size = Vector2(1200, 42 if boss_review or roles_review else 70)
	menu.add_child(error_label)
	if boss_review:
		var animation_button := Button.new()
		animation_button.text = "АНИМАЦИИ ГАРТА · 25 КАДРОВ"
		animation_button.position = Vector2(352, 613)
		animation_button.size = Vector2(576, 48)
		animation_button.disabled = not _safe()
		animation_button.pressed.connect(_show_animation_review.bind("gart"))
		menu.add_child(animation_button)
	elif roles_review or diversity_review:
		for i in 2:
			var role: String = DIVERSITY_ROLES[i] if diversity_review else ["road_scout", "road_field_medic"][i]
			var button := Button.new()
			button.text = "%s · 25 КАДРОВ" % ROLE_TITLES[role]
			button.position = Vector2(120 + i * 530, 610)
			button.size = Vector2(510, 48)
			button.disabled = not _safe()
			button.pressed.connect(_show_animation_review.bind(role))
			menu.add_child(button)
	elif batch2_review:
		for i in 4:
			var role: String = BATCH2_ROLES[i]
			var button := Button.new()
			button.text = "%s · 25 КАДРОВ" % ROLE_TITLES[role]
			button.position = Vector2(20 + i * 315, 610)
			button.size = Vector2(295, 48)
			button.disabled = not _safe()
			button.pressed.connect(_show_animation_review.bind(role))
			menu.add_child(button)

func _show_animation_review(role: String = "gart") -> void:
	if not _safe() or is_instance_valid(battle) or is_instance_valid(animation_review):
		return
	if not ((review_batch == 7 and role == "gart") or (review_batch == 8 and role in ["road_scout", "road_field_medic"]) or (review_batch == 9 and role in BATCH2_ROLES) or (review_batch == 10 and role in DIVERSITY_ROLES)):
		return
	var frames := ANIMATION_LIBRARY.get_frames(role)
	if frames == null:
		error_label.text = "Атлас не прошёл проверку."
		return
	animation_review = Control.new()
	add_child(animation_review)
	animation_review.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var bg := ColorRect.new()
	bg.color = Color("140e0c")
	animation_review.add_child(bg)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var title := _label("%s · ПРОСМОТР АНИМАЦИЙ" % ROLE_TITLES[role], 30)
	title.position = Vector2(40, 24)
	title.size = Vector2(1200, 50)
	animation_review.add_child(title)
	var roles_review := review_batch == 8
	var subtitle := _label("Исходные кадры из боевого атласа. Нажмите состояние для повторного воспроизведения.", 18)
	subtitle.position = Vector2(40, 80)
	subtitle.size = Vector2(1200, 40)
	animation_review.add_child(subtitle)
	for i in range(2):
		var panel := Panel.new()
		panel.add_theme_stylebox_override("panel", SKIN.plate_style())
		panel.position = Vector2(40 + i * 610, 138)
		panel.size = Vector2(590, 380)
		animation_review.add_child(panel)
		var native_scale := BattleUnit.ENEMY_DISPLAY_SCALE * float(BattleUnit.ENEMY_ROLE_VISUAL_SCALES.get(role, 1.0))
		var hint := _label("БОЕВОЙ МАСШТАБ · %.2f×" % native_scale if i == 0 else "ДЕТАЛИ · 3.5×", 20)
		hint.position = Vector2(10, 8)
		hint.size = Vector2(570, 36)
		panel.add_child(hint)
		var floor_line := ColorRect.new()
		floor_line.position = Vector2(45, 344)
		floor_line.size = Vector2(500, 1)
		floor_line.color = Color("9a7850")
		panel.add_child(floor_line)
		var sprite := AnimatedSprite2D.new()
		sprite.sprite_frames = frames
		sprite.centered = false
		sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		var magnification := native_scale if i == 0 else 3.5
		sprite.scale = Vector2.ONE * magnification
		sprite.position = Vector2(295 - 48 * magnification, 344 - 92.5 * magnification)
		panel.add_child(sprite)
		animation_sprites.append(sprite)
	var states := ["idle", "walk", "attack", "hit", "death"]
	var captions := ["ПОКОЙ · 4", "ХОДЬБА · 6", "УДАР · 6", "ПОПАДАНИЕ · 3", "ГИБЕЛЬ · 6"]
	for i in states.size():
		var button := Button.new()
		button.text = captions[i]
		button.position = Vector2(40 + i * 242, 544)
		button.size = Vector2(232, 52)
		button.pressed.connect(_play_review_animation.bind(states[i]))
		animation_review.add_child(button)
	var back := Button.new()
	back.text = "К АРЕНЕ XIII" if review_batch == 7 else "К АРЕНАМ"
	back.position = Vector2(470, 620)
	back.size = Vector2(340, 52)
	back.pressed.connect(_close_animation_review)
	animation_review.add_child(back)
	menu.hide()
	_play_review_animation("idle")

func _play_review_animation(state: String) -> void:
	for sprite in animation_sprites:
		sprite.stop()
		sprite.play(state)

func _close_animation_review() -> void:
	animation_sprites.clear()
	if is_instance_valid(animation_review):
		animation_review.queue_free()
	animation_review = null
	menu.show()

func _label(copy: String, point: int) -> Label:
	var label := Label.new()
	label.text = copy
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_override("font", SKIN.serif(true))
	label.add_theme_color_override("font_color", Color("e4cfad"))
	label.add_theme_font_size_override("font_size", point)
	return label

func _find_card(id: String) -> Dictionary:
	if id == RUN.BOSS_ID:
		return RUN.BOSS
	for card in RUN.CATALOG.data:
		if card.id == id:
			return card
	return {}

func _launch_from_menu(id: String, formation: int = 0, deserters_left: bool = false) -> void:
	launch_review(id, party.selected + 1, formation, deserters_left)

func launch_review(id: String, party_count: int, formation: int = 0, deserters_left: bool = false) -> bool:
	if not _safe() or is_instance_valid(battle) or is_instance_valid(animation_review) or id not in card_ids() or party_count < 1 or party_count > 3:
		return false
	var card := _find_card(id)
	var state := get_node_or_null("/root/RunState")
	if state == null or card.is_empty() or not ResourceLoader.exists(PILOT.PILOT_PLATES[id]):
		return false
	if formation < 0 or formation > 1 or (formation == 1 and not card.fight.get("alternate", false)):
		return false
	if deserters_left and id != RUN.BOSS_ID:
		return false
	state.reset_run()
	if not state.choose_protagonist("knight"):
		return false
	for index in range(1, party_count):
		if not state.recruit_companion(state.HERO_ROLES[index], "Пробная арена"):
			return false
	state.select_encounter("")
	state.last_battle_won = false
	state.combat_formation_by_card[id] = formation
	battle = BATTLE.instantiate() as Control
	if review_batch == 11:
		battle.set_script(_paths_script())
	else:
		battle.set_script(ROLES_BATCH2 if review_batch == 9 else (ROLES_PILOT if review_batch == 8 else PILOT))
	battle.set("road_card", card)
	battle.set("road_facts", {"deserters_left": true} if deserters_left else {})
	battle.set("isolated_encounter_review", true)
	battle.set("isolated_review_action_label", "К АРЕНАМ")
	battle.connect("isolated_review_finished", _return_to_menu, CONNECT_DEFERRED)
	menu.hide()
	add_child(battle)
	battle.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	return true

func _return_to_menu() -> void:
	if is_instance_valid(battle):
		for child in battle.find_children("*", "AudioStreamPlayer", true, false):
			var player := child as AudioStreamPlayer
			player.stop()
			player.stream = null
		remove_child(battle)
		battle.queue_free()
	battle = null
	menu.show()

func _paths_script() -> Script:
	return preload("res://scripts/dev/act2_living_paths_v15.gd")
