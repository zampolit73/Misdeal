extends RefCounted
## Read-only victory presentation. The battle owns saves and both live buttons.
const HEALTH := preload("res://scripts/ui/health_display.gd")
const RESULT := preload("res://scripts/battle/battle_result_visual.gd")
const SKIN := preload("res://scripts/battle/planning/battle_plan_skin.gd")
const ROAD := preload("res://scripts/travel/travel_catalog.gd").DEFAULT_LOCATION
const ROLES := {"knight":"Рыцарь", "mage":"Маг", "ranger":"Следопыт"}

static func present(battle: Control, review: Button, facts: Dictionary) -> void:
	var overlay := battle.get_node("ResultOverlay") as CanvasLayer
	var walk := preload("res://scripts/travel/travel_transition.gd").new()
	walk.layer = overlay.layer - 1
	walk.data_path = ROAD
	walk.victory_walk = true
	var wounded: Array[String] = []
	for role in RunState.party_roles:
		if RunState.get_hero_current_hp(role) < RunState.get_hero_max_hp(role)*0.5: wounded.append(role)
	walk.context = {"wounded":wounded, "resolved_card_id":facts.id, "party_roles":RunState.party_roles.duplicate(),
		"jack_companion":RunState.has_jack_companion(), "duration_sec":4.0}
	battle.add_child(walk)
	# Armory and Kennels can hold the curtain until a final fall completes.
	# An independent CanvasLayer must respect that pause and visibility.
	overlay.visibility_changed.connect(func():
		walk.visible = overlay.visible
		walk.set_process(overlay.visible)
	)
	for control in [battle.result_scrim, battle.result_backdrop, battle.result_label, battle.result_subtitle]:
		control.hide()
	var page := TextureRect.new()
	page.name = "VictoryJourney"
	page.mouse_filter = Control.MOUSE_FILTER_STOP
	var ink := Gradient.new()
	ink.offsets = PackedFloat32Array([0, 0.32, 0.47, 0.62, 1])
	ink.colors = PackedColorArray([Color("0c0908"), Color("100e0df2"), Color("0e0b0ab8"), Color("100d0b00"), Color("100d0b00")])
	var texture := GradientTexture1D.new()
	texture.gradient = ink
	page.texture = texture
	page.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	overlay.add_child(page)
	# Godot dispatches GUI input in reverse tree order, independently of z_index.
	# Keep the click shield behind both actions, including delayed curtain reveals.
	overlay.move_child(page, 0)
	RESULT._place(page, Rect2(0,0,1280,720))
	page.draw.connect(func():
		for y in [195, 402, 566]:
			SKIN.ribbon_rule(page, Vector2(68, y), Vector2(564, y))
	)
	var slot := "НАДЗИРАТЕЛЬ" if facts.slot > 12 else "КАРТА %d / 12" % facts.slot
	_line(page, "АКТ I    ·    %s    ·    %.1f с" % [slot, battle.combat_elapsed], 47, 18, RESULT.GOLD)
	_line(page, "ПОБЕДА", 84, 54, RESULT.GOLD)
	_line(page, battle.encounter.title, 152, 26, RESULT.COPY)
	_line(page, "ОТРЯД                         ДО БОЯ  →  ПОСЛЕ ЛЕЧЕНИЯ", 214, 16, RESULT.MUTED)
	var y := 254
	for role in RunState.party_roles:
		var hp := RunState.get_hero_current_hp(role)
		var cap := RunState.get_hero_max_hp(role)
		_line(page, ROLES.get(role, role), y, 21, RESULT.COPY)
		_bar(page, Rect2(204, y+10, 151, 6), Color("#4d3029"))
		_bar(page, Rect2(204, y+10, 151 * clampf(hp/maxf(1,cap),0,1), 6), Color("#c59455"))
		var before := int(facts.get("before",{}).get(role,HEALTH.points(hp)))
		var health := _line(page, "%d  →  %d / %d" % [before,HEALTH.points(hp),HEALTH.points(cap)], y, 19, RESULT.NEGATIVE if role in wounded else RESULT.BONE)
		health.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		y += 43
	var answer := party_line(RunState.party_roles, wounded, RunState.has_jack_companion(), facts.slot, battle.first_fall)
	if not answer.is_empty():
		var companion := _line(page, answer, 366, 17, RESULT.GOLD)
		companion.name = "PartyReply"
		companion.modulate.a = 0.0
		companion.create_tween().tween_property(companion,"modulate:a",1.0,0.35)
	var action := "К СТОЛУ"
	var reward := "+%d золота" % facts.earned
	var info := "В кошельке  ·  %d" % RunState.gold
	if facts.upgrade:
		action = "ВЫБРАТЬ УЛУЧШЕНИЕ"
		reward = "Улучшение героя"
		info = "За бой  ·  +%d золота после выбора" % facts.pending if facts.pending else "Затем выберите награду за бой"
	elif facts.id == "crypt_guard":
		action = "ОТКРЫТЬ ТАЙНИК"
		reward = "Тайник стража"
		info = "Выберите один трофей из склепа"
	elif facts.id == "death_wager":
		action = "ВЫБРАТЬ НАГРАДУ"
		reward = "Ставка выиграна"
		info = "Волшебник предлагает награду"
	elif RunState.is_run_complete():
		action = "ИТОГИ АКТА"
	elif not RunState.camp_stop.is_empty():
		action = "В ЛАГЕРЬ"
	var earned := _line(page, reward, 420, 31, RESULT.GOLD)
	if facts.earned > 0 and reward.begins_with("+"):
		# Emphasise the settled amount without counting fictitious payments.
		earned.position.y += 7
		earned.self_modulate = Color(1.45,1.36,1.18)
		var gleam := earned.create_tween().set_parallel(true)
		gleam.tween_property(earned,"position:y",420.0,0.32).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		gleam.tween_property(earned,"self_modulate",Color.WHITE,0.58)
	_line(page, info, 465, 19, RESULT.COPY)
	var notes: PackedStringArray = facts.bonus.strip_edges().split("\n", false)
	for i in notes.size():
		_line(page, notes[i], 500 + i*25, 16, RESULT.MUTED)
	if notes.size() < 2:
		var summary := _first_kill(battle.combat_plan_controller)
		if not summary.is_empty(): _line(page, summary, 500 + notes.size()*25, 17, RESULT.COPY)
	var proceed: Button = battle.continue_button
	proceed.text = action
	RESULT._style_action(proceed, Rect2(60, 596, 282, 60), true, 20)
	var actions: Array[Button] = [proceed]
	if is_instance_valid(review) and review.visible:
		RESULT._style_action(review, Rect2(352, 598, 224, 56), false, 17)
		actions.append(review)
	RESULT._link_focus(actions)
	proceed.grab_focus()

static func _first_kill(driver: Node) -> String:
	if driver == null or driver.using_classic: return ""
	var best := INF
	var line := ""
	for role in driver.plans:
		var events: Array = driver.histories.get(role, []).duplicate()
		if driver.executors.has(role): events.append_array(driver.executors[role].journal)
		for row: Dictionary in events:
			if row.kind != "kill" or row.wave != 1 or row.time >= best: continue
			best = row.time
			var victim := str(row.target).split(" [#")[0]
			line = "%.1f с   ·   %s сразил врага «%s»" % [best, ROLES.get(role, role), victim]
	return line

static func _bar(parent: Control, rect: Rect2, color: Color) -> void:
	var bar := ColorRect.new()
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar.position = rect.position
	bar.size = rect.size
	bar.color = color
	parent.add_child(bar)

static func _line(parent: Control, value: String, y: int, point: int, tone: Color) -> Label:
	var label := Label.new()
	var font := SKIN.serif(point >= 26)
	while point > 14 and font.get_string_size(value, HORIZONTAL_ALIGNMENT_LEFT, -1, point).x > 492:
		point -= 1
	label.add_theme_font_override("font", font)
	label.add_theme_font_size_override("font_size", point)
	label.add_theme_color_override("font_color", tone)
	label.text = value
	label.position = Vector2(68,y)
	label.size = Vector2(496,point+7)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(label)
	return label


static func party_line(party: Array, wounded: Array, jack: bool, slot: int, fallen: String) -> String:
	if jack and "ranger" in party and ("ranger" in wounded or fallen == "ranger"):
		return "Следопыт: «Тише, Джек. Дай мне встать»."
	if not wounded.is_empty():
		if "knight" in party and "knight" not in wounded:
			return "Рыцарь: «Держись за мой ремень. Я сбавлю шаг»."
		if "ranger" in party and "ranger" not in wounded:
			return "Следопыт: «Привал за поворотом. Я пойду первым»."
		if "mage" in party and "mage" not in wounded:
			return "Маг: «Ещё шаг. Дальше я тебя подхвачу»."
		if party.size() > 1: return "Раненые идут молча, плечом к плечу."
	if jack and "ranger" in party and slot % 2 == 0:
		return "Следопыт: «Хороший пёс. Теперь можно и порычать»."
	if party.size() < 2 or slot % 3 != 1: return ""
	if "mage" in party and "knight" in party:
		return "Маг: «Ты опять заслонил мне цель».  Рыцарь: «И тебя»."
	return "Следопыт: «Я считаю стрелы. Ты считай шаги»."
