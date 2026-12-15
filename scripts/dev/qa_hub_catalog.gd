extends RefCounted
## F6-only index: current authored tools + every live card + labelled historical previews.
const LIVING_ARENAS_GROUP := "ЖИВЫЕ АРЕНЫ"
const LIVING_PROFILE := preload("res://scripts/battle/living_arena_profile.gd")
const LIVING_PREVIEW := "res://scenes/dev/living_arena_preview.tscn"
const GROUPS := ["ВСЁ","ИГРА","КАРТЫ","СОБЫТИЯ","TRAVEL","БОЙ",LIVING_ARENAS_GROUP,"АНИМАЦИИ","ИНТЕРФЕЙС","АРХИВ"]
const ACTS := ["ВСЕ АКТЫ", "АКТ I", "АКТ II", "ОБЩЕЕ"]
const ROAD := preload("res://scripts/core/act2_southern_road_run.gd")
const ROAD_PREVIEW := "res://scenes/dev/qa_hub_act2_preview.tscn"
const TRAVEL_DRIVERS := [
	"res://scripts/dev/travel_pilot_batch01_playtest.gd",
	"res://scripts/dev/travel_batch02_playtest.gd",
	"res://scripts/dev/travel_batch03_playtest.gd",
]

static func travel_cases(driver: Script, batch: int) -> Array:
	return driver.cases() if batch == 3 else driver.get_script_constant_map().CASES

static func entries() -> Array[Dictionary]:
	var rows: Array[Dictionary]=[]
	# Load after autoload initialization; preloading RunState from an F6 scene
	# creates a cycle through RunMenu while its singleton name is unavailable.
	var registry: Dictionary=(load("res://scripts/core/run_state.gd") as Script).get_script_constant_map().CARD_PATHS
	var tools := [
		["ИГРА","Начало партии","scenes/main/main.tscn","Настоящее главное меню: новая QA-партия, продолжение QA-сохранения.",""],
		["ИГРА","Выбор героя","scenes/class_select/class_select.tscn","Три героя и настоящий выбор протагониста.",""],
		["ИГРА","Игровой стол","scenes/table/table.tscn","Настоящая раздача и Расклад Судьбы. Параметры отряда справа.","party"],
		["КАРТЫ","Все карты — галерея DS3","scenes/dev/d315_card_ds3_gallery.tscn","Все карточные изображения, полный текст, рамки и оптические центры.",""],
		["СОБЫТИЯ","Пять историй «Эхо осады»","scenes/dev/final_five_playtest.tscn","Настоящие события, выбор, последствия и продолжение к столу.",""],
		["СОБЫТИЯ","Джек — событие и спутник","scenes/dev/jack_event_playtest.tscn","Встреча Джека при Следопыте и переход к настоящей игре.",""],
		["БОЙ","Засада на кладбище","scenes/battle/battle.tscn","Настоящий бой: подготовка, расстановка, награда и стол.","graveyard"],
		["БОЙ","Боевой план 1.0 — Могильный звон","scenes/dev/combat_planning_pilot.tscn","Изолированный опыт: прежний автобой / индивидуальные планы, solo/duo/trio, seed, журнал и повтор.",""],
		["БОЙ","Суд Безмолвных — пускатель","scenes/dev/court_of_the_mute_d268_real_battle_preview.tscn","Авторский пускатель настоящего боя и расстановок.",""],
		["БОЙ","Чёрные фонари — пускатель","scenes/dev/black_lantern_d260_released_battle_preview.tscn","Пять врагов, состав отряда и Battle → Reward → Table.",""],
		["БОЙ","Костяной пастырь — пускатель","scenes/dev/bone_shepherd_playtest.tscn","Настоящий бой с Костяным пастырем.",""],
		["БОЙ","Чёрная переправа — пускатель","scenes/dev/black_crossing_playtest.tscn","Арена и реальный бой на переправе.",""],
		["БОЙ","Изношенный театр — пускатель","scenes/dev/threadbare_theatre_playtest.tscn","Арена, состав и настоящее столкновение.",""],
		["БОЙ","Погребальная процессия — пускатель","scenes/dev/funeral_procession_playtest.tscn","Постановка и настоящее столкновение процессии.",""],
		["АНИМАЦИИ","Герои D412 — действующие анимации","scenes/dev/d412_three_hero_animation_preview.tscn","Три принятых героя: позы и ходьба при масштабе 1×.",""],
		["АНИМАЦИИ","Враги D420 V2 — было и стало","scenes/dev/enemy_visual_review.tscn","24 врага, пять анимаций, покадровый просмотр и настоящий бой с любым вариантом.",""],
		["АНИМАЦИИ","Персонажи Суда — 25 кадров","scenes/dev/court_of_the_mute_d267_three_animation_preview.tscn","Idle, Walk, Attack, Hit и Death авторских персонажей.",""],
		["АНИМАЦИИ","Pack 1 — анимации юнитов","scenes/dev/unit_animation_pack1_preview.tscn","Сравнение состояний первого набора.",""],
		["АНИМАЦИИ","Pack 2 — анимации и кандидаты","scenes/dev/unit_animation_pack2_preview.tscn","Существующие игровые спрайты и отдельно обозначенные кандидаты.",""],
		["ИНТЕРФЕЙС","Досье отряда — действующее окно","scenes/dev/d413_squad_dossier_preview.tscn","Настоящее досье со стола, герои, реликвии и развитие.",""],
		["ИНТЕРФЕЙС","Награда — настоящее развитие героя","scenes/reward/reward.tscn","Живые карточки развития и реальные обработчики выбора. Награды остаются в QA-партии.","reward_major"],
		["ИНТЕРФЕЙС","Награда — настоящая обычная добыча","scenes/reward/reward.tscn","Живые варианты обычной добычи после боя.","reward_loot"],
		["ИНТЕРФЕЙС","Награда — трофей стража / реликвии","scenes/reward/reward.tscn","Реальный выбор реликвии, предпросмотр и экран получения.","reward_elite"],
		["ИНТЕРФЕЙС","Награда — ставка смерти / реликвия","scenes/reward/reward.tscn","Реальный выигрыш с реликвией; после выбора — экран получения.","reward_wager"],
		["ИНТЕРФЕЙС","Расклад Судьбы — 4 карты","scenes/table/fate_spread_overlay.tscn","Настоящий просмотрщик Расклада, четыре завершённых карты.","fate4"],
		["ИНТЕРФЕЙС","Расклад Судьбы — 12 карт","scenes/table/fate_spread_overlay.tscn","Настоящий Расклад I–XII и запечатанный XIII перед боссом.","fate12"],
		["ИНТЕРФЕЙС","Конец забега — победа","scenes/run_end/run_end.tscn","Настоящий итог победного QA-забега.","end_win"],
		["ИНТЕРФЕЙС","Конец забега — поражение","scenes/run_end/run_end.tscn","Настоящий итог поражения; новая игра затрагивает только QA-профиль.","end_loss"],
		["ИНТЕРФЕЙС","Витраж Памяти — 0 / 7 / 24","scenes/dev/a1v2_memory_preview.tscn","F1/F2/F3 — число осколков, F4 — открыть просмотрщик. Только QA-профиль.",""],
		["ИНТЕРФЕЙС","Награды — QA-превью","scenes/dev/design_system_v2_reward_preview.tscn","Существующее превью наград и кнопок; историческая DS2-оболочка подписана в сцене.",""],
		["ИНТЕРФЕЙС","Панель Волшебника","scenes/dev/d308_wizard_panel_preview.tscn","Условия и рисованная панель Волшебника.",""],
		["ИНТЕРФЕЙС","Компоненты дизайн-системы","scenes/dev/design_system_components_preview.tscn","Существующие материалы, типографика, кнопки и состояния.",""],
		["TRAVEL","Тропа вдоль мёртвых стен","scenes/dev/travel_transition_playtest.tscn","Оригинальная дорога; 1/2/3 — состав, P — пауза, R — повтор.",""],
		["TRAVEL","Почта последнего рассвета","scenes/dev/posthouse_playtest.tscn","Три исхода: release / read / passed.",""],
		["TRAVEL","Последний перевязочный пункт","scenes/dev/dressing_station_playtest.tscn","Три исхода, задний ракурс и перспективный маршрут.",""],
		["TRAVEL","Костёр без хозяина","scenes/dev/campfire_playtest.tscn","repair / hobnails / passed и движение по дороге.",""],
		["TRAVEL","Склад мёртвых пайков","scenes/dev/dead_rations_granary_playtest.tscn","fair / silence / passed; раскрытые запасы и откуп.",""],
		["TRAVEL","Pilot Batch 01 — 11 исходов","scenes/dev/travel_pilot_batch01_playtest.tscn","Сигнал, могильщик и кошель. ←/→ — исход, 1/2/3 — состав.",""],
		["TRAVEL","Cinematic Travel V5 — Проклятая кузня (пилот)","scenes/dev/travel_forge_v5_preview.tscn","Новый постановочный эпизод 6,6 с; действующие герои, кузнец и четыре исхода. Только QA: 1/2/3, ←/→, P/R, H.",""],
		["TRAVEL","Batch 02 V2 — 31 исход","scenes/dev/travel_batch02_playtest.tscn","Все семь новых Travel-сцен. ←/→ — исход, 1/2/3 — состав, P/R — пауза/повтор.",""],
		["TRAVEL","Batch 03 — 72 исхода","scenes/dev/travel_batch03_playtest.tscn","Десять локаций первого акта. ←/→ — исход, 1/2/3 — состав, P/R — пауза/повтор.",""]]
	var used := {}
	for row in tools:
		var path: String="res://"+row[2]
		if not ResourceLoader.exists(path,"PackedScene"): continue
		rows.append({"id":"scene:"+path+":"+str(row[4]),"group":row[0],"title":row[1],"scene":path,"desc":row[3],"prep":row[4]})
		used[path]=true
	used[LIVING_PREVIEW] = true
	for profile_id: String in LIVING_PROFILE.ALL_PROFILES:
		var encounter_id := LIVING_PROFILE.encounter_for(profile_id)
		var encounter := load("res://resources/encounters/"+encounter_id+".tres") as EncounterData
		rows.append({
			"id": "living:"+profile_id, "group": LIVING_ARENAS_GROUP,
			"title": encounter.title, "scene": LIVING_PREVIEW, "prep": "",
			"desc": "Сравнение исходного и живого фона в настоящем бою. Доступны пауза и повтор.",
			"search": profile_id+" "+encounter_id, "living_profile": profile_id,
		})
		# Keep the six direct F6 launchers without duplicating their catalog rows.
		used["res://scenes/dev/living_"+profile_id+".tscn"] = true
	# Individual authored locations are searchable by their real title, while
	# the complete batch launchers remain available for sequential review.
	for batch in range(1, TRAVEL_DRIVERS.size() + 1):
		var driver_path: String = TRAVEL_DRIVERS[batch - 1]
		if not ResourceLoader.exists(driver_path): continue
		var cases := travel_cases(load(driver_path) as Script, batch)
		var start := 0
		while start<cases.size():
			var id: String=cases[start][0]
			var count := 1
			while start+count<cases.size() and cases[start+count][0]==id: count+=1
			var catalog: Script=load("res://scripts/travel/travel_catalog.gd")
			var resource: Resource=load(catalog.resource_for({"resolved_card_id":id}))
			var path := "res://scenes/dev/qa_hub_travel_preview.tscn"
			rows.append({"id":"travel:"+id,"group":"TRAVEL","title":str(resource.title)+" · "+str(count)+" исхода","scene":path,"desc":"Прямой просмотр этой локации. ←/→ — её исходы, 1/2/3 — состав, P — пауза, R — повтор.","prep":"","search":id,"batch":batch,"case_start":start,"case_count":count})
			var row: Dictionary = rows.back()
			var variants: Array[Dictionary] = []
			for offset in range(count):
				var v: Array = cases[start + offset]
				variants.append({"label": str(v[1]), "value": offset})
				row.search += " "+str(v[1])
			row["variants"] = variants
			used[path]=true
			start+=count
	var ids: Array=registry.keys()
	ids.sort()
	for id in ids:
		var card: Resource=load(registry[id])
		if card==null: continue
		var battle: bool=card.resolution_type=="combat"
		rows.append({"id":"card:"+str(id),"group":"БОЙ" if battle else "СОБЫТИЯ","title":str(card.title),"scene":("res://scenes/battle/"+str(id)+"/battle.tscn" if id in ["cursed_armory","cursed_kennels"] else "res://scenes/battle/battle.tscn") if battle else str(card.target_path),"desc":str(card.card_text)+(" · Читаемость боя: V включает/выключает пилот." if id == "last_bell" else ""), "prep":"card","card_id":str(id),"search":str(id)+" "+str(card.type_label), "combat_readability":id == "last_bell"})
		if id == "echo_crypt":
			var row: Dictionary = rows.back()
			row["variant_label"] = "Состояние склепа (QA):"
			row["variants"] = [
				{"label":"Без печати · реликвии есть", "value":"relic_forced"},
				{"label":"Печать сохранена · реликвии есть", "value":"relic_kept"},
				{"label":"Без печати · реликвии исчерпаны", "value":"empty_plain"},
				{"label":"Печать сохранена · реликвии исчерпаны", "value":"empty_kept"},
			]
			row.search += " art83 context seal"
			row.desc += " · Выберите память о печати и доступность реликвий."
	rows.append({"id":"art8:lab_arena","group":"БОЙ","title":"ОСКВЕРНЁННАЯ ЛАБОРАТОРИЯ · A/B (QA)","scene":"res://scenes/battle/battle.tscn","desc":"Утверждённая лаборатория B в настоящем бою. G — сравнить с исходной криптой A; F9 — повтор. Только QA.","prep":"card","card_id":"defiled_laboratory","search":"defiled_laboratory lab arena art correction","post":"lab_arena_art"})
	# B is the approved production plate; keep the original A and alternative C available for comparison.
	rows.append({"id":"art84:grave_bell_arena","group":"БОЙ","title":"МОГИЛЬНЫЙ ЗВОН · A/B/C (QA)","scene":"res://scenes/battle/battle.tscn","desc":"Настоящий бой. B — production; G переключает A/B/C в одной расстановке, F9 повторяет выбранный вариант. A и C доступны только для QA-сравнения.","prep":"card","card_id":"grave_bell","search":"art84 grave_bell arena art correction","post":"grave_bell_arena_art","variant_label":"Оформление арены (QA):","variants":[{"label":"B · Утверждённая колокольня","value":"b"},{"label":"C · Разрушенное аббатство","value":"c"},{"label":"A · Исходное кладбище","value":"a"}]})
	# Funeral Procession B is approved; A/C remain reversible QA alternatives.
	rows.append({"id":"art85:funeral_procession_arena","group":"БОЙ","title":"ПОГРЕБАЛЬНАЯ ПРОЦЕССИЯ · A/B/C (QA)","scene":"res://scenes/battle/battle.tscn","desc":"Настоящий бой с Последним обрядом. G — A/B/C в одной расстановке, F9 повторяет выбранный вариант. B — production; A и C только для сравнения.","prep":"card","card_id":"funeral_procession","search":"art85 funeral_procession arena art correction","post":"funeral_procession_arena_art","variant_label":"Оформление арены (QA):","variants":[{"label":"B · Утверждённые соборные ворота","value":"b"},{"label":"C · Погребальная аркада","value":"c"},{"label":"A · Исходное кладбище","value":"a"}]})
	# Assign the original curated routes before adding the second act.
	for row in rows:
		row["act"] = "I"
		if row.scene in ["res://scenes/main/main.tscn", "res://scenes/class_select/class_select.tscn"] or row.scene.contains("d412_three_hero") or row.scene.contains("design_system_components") or row.scene.contains("d413_squad"):
			row.act = "common"
	_add_shared(rows, used)
	_add_road(rows, used)
	# Combat Diversity pilots are isolated battle mechanics, not canonical cards.
	for spec in [
		["last_battery", "I", "ПОСЛЕДНЯЯ БАТАРЕЯ"],
		["weavers_yard", "II", "ТКАЦКИЙ ДВОР"],
	]:
		var path := "res://scenes/dev/combat_diversity_" + str(spec[0]) + ".tscn"
		rows.append({"id":"diversity10:"+str(spec[0]),"act":spec[1],"group":"БОЙ",
			"title":str(spec[2])+(" · A · механика QA" if spec[0] == "weavers_yard" else " · механика QA"),"scene":path,"prep":"party","isolated":true,
			"search":"diversity10 combat diversity "+str(spec[0])+(" diversity11 diversity22" if spec[0] == "weavers_yard" else " diversity13"),
			"variant_label":"Расстановка врага (QA):",
			"variants":[{"label":"Первая","value":0},{"label":"Вторая","value":1}] + ([{"label":"III · копейщик прикрывает","value":2},{"label":"IV · прикрытие снизу","value":3}] if spec[0] == "weavers_yard" else []),
			"desc":"Пробный бой на временном фоне и спрайтах. Расстановка и план — настоящие; F9 — повтор, F10 — хаб. Не входит в кампанию."})
		used[path] = true
	var court_fixture: Script = load("res://scripts/dev/court_redirect133_fixture.gd")
	court_fixture.append_entries(rows)
	# Preserve both 1.0 baselines. This candidate is easy to compare in F6.
	var linked_path := "res://scenes/dev/combat_diversity_weavers_linked.tscn"
	rows.append({"id":"diversity11:weavers_linked","act":"II","group":"БОЙ",
		"title":"ТКАЦКИЙ ДВОР · B · СЕТЬ И РУБАКА","scene":linked_path,"prep":"party","isolated":true,
		"search":"diversity11 diversity22 diversity10 combat diversity weavers_yard",
		"variant_label":"Расстановка врага (QA):","variants":[{"label":"Первая","value":0},{"label":"Вторая","value":1},{"label":"III · копейщик прикрывает","value":2},{"label":"IV · прикрытие снизу","value":3}],
		"desc":"Кандидат B: рубака преследует пойманного героя, без дополнительного урона или здоровья. Сравните с механикой QA; временные арты."})
	used[linked_path] = true
	# C: staged cooperative net attack, with the original two routes preserved.
	var staged_path := "res://scenes/dev/combat_diversity_weavers_staged.tscn"
	rows.append({"id":"diversity22:weavers_staged","act":"II","group":"БОЙ",
		"title":"ТКАЦКИЙ ДВОР · C · ПОДГОТОВКА СВЯЗКИ","scene":staged_path,"prep":"party","isolated":true,
		"search":"diversity22 diversity11 combat diversity weavers_yard",
		"variant_label":"Расстановка врага (QA):","variants":[{"label":"Первая","value":0},{"label":"Вторая","value":1},{"label":"III · копейщик прикрывает","value":2},{"label":"IV · прикрытие снизу","value":3}],
		"desc":"C: рубака готовит подход во время предупреждения сети, затем атакует пойманного только обычным ударом. Арт временный; только QA."})
	used[staged_path] = true
	# A/B armory: same isolated roster, ordinary attacks versus locked sector.
	for spec in [["a","A · обычные атаки"],["b","B · замах и уязвимость"]]:
		var path := "res://scenes/dev/combat_diversity_armory_" + str(spec[0]) + ".tscn"
		rows.append({"id":"diversity12:armory_"+str(spec[0]),"act":"I","group":"БОЙ",
			"title":"ПРОКЛЯТАЯ ОРУЖЕЙНАЯ · "+str(spec[1]),"scene":path,"prep":"party","isolated":true,
			"search":"diversity12 diversity28 combat diversity cursed_armory",
			"variant_label":"Расстановка врага (QA):",
			"variants":[{"label":"Центр","value":0},{"label":"Нижняя линия","value":1}],
			"desc":"Одинаковые противники и характеристики; сравните обычный удар и секторный замах. Арт временный, бой не входит в кампанию."})
		used[path] = true
	# Mechanical C: narrower sector, same damage and existing temporary plate.
	var armory_c := "res://scenes/dev/combat_diversity_armory_c.tscn"
	rows.append({"id":"diversity28:armory_c","act":"I","group":"БОЙ",
		"title":"ПРОКЛЯТАЯ ОРУЖЕЙНАЯ · C · УЗКИЙ ЗАМАХ","scene":armory_c,"prep":"party","isolated":true,
		"search":"diversity28 diversity12 combat diversity cursed_armory",
		"variant_label":"Расстановка врага (QA):",
		"variants":[{"label":"Центр","value":0},{"label":"Нижняя линия","value":1}],
		"desc":"Сектор 70° вместо 110°, тот же урон, предупреждение и уязвимость. Временный арт; только QA."})
	used[armory_c] = true
	# Owner-selected B mechanic first; keep both A/C controls and the temporary arena.
	for spec in [["b","B · замах 110° · ВЫБРАНО"],["a","A · обычные удары"],["c","C · замах 70°"]]:
		var path := "res://scenes/dev/combat_diversity_armory_original_" + str(spec[0]) + ".tscn"
		rows.append({"id":"diversity42:armory_original_"+str(spec[0]),"act":"I","group":"БОЙ",
			"title":"ПРОКЛЯТАЯ ОРУЖЕЙНАЯ · НОВЫЕ РОЛИ · "+str(spec[1]),"scene":path,"prep":"party","isolated":true,
			"search":"diversity42 combat diversity cursed armory original plate armorer watchman",
			"variant_label":"Расстановка врага (QA):","variants":[{"label":"Центр","value":0},{"label":"Нижняя линия","value":1}],
			"desc":("Выбранный замах 110°. " if spec[0] == "b" else "Контроль для сравнения с выбранным замахом 110°. ") + "Три оригинальные роли B, временная арена. Только QA. F9 — повтор, F10 — хаб."})
		used[path] = true
	# Directional armorer candidate; original selected B remains comparison.
	var armory_contact := "res://scenes/dev/combat_diversity_armory_contact_b.tscn"
	rows.append({"id":"diversity44:armory_contact_b","act":"I","group":"БОЙ",
		"title":"ПРОКЛЯТАЯ ОРУЖЕЙНАЯ · B · УДАР МОЛОТОМ","scene":armory_contact,"prep":"party","isolated":true,
		"search":"diversity44 combat diversity cursed armory directional contact",
		"variant_label":"Расстановка врага (QA):",
		"variants":[{"label":"Центр","value":0},{"label":"Нижняя линия","value":1}],
		"desc":"Замах 110° без изменений. Оружейник выбирает нижний удар по положению цели. Сравнить с исходным B. Только QA."})
	used[armory_contact] = true
	# D168 owner-selected forge B first; A/C stay as reversible controls.
	for spec in [["b","B · Проклятая кузница · ВЫБРАНО"],["a","A · Хранилище лат"],["c","C · Мастерская доспехов"]]:
		var path := "res://scenes/dev/combat_diversity_armory_arena_" + str(spec[0]) + ".tscn"
		rows.append({"id":"diversity45:armory_arena_"+str(spec[0]),"act":"I","group":"БОЙ",
			"title":"ПРОКЛЯТАЯ ОРУЖЕЙНАЯ · "+str(spec[1]),"scene":path,"prep":"party","isolated":true,
			"search":"diversity45 combat diversity cursed armory arena art",
			"variant_label":"Расстановка врага (QA):",
			"variants":[{"label":"Центр","value":0},{"label":"Нижняя линия","value":1}],
			"desc":("Выбранный фон B. " if spec[0] == "b" else "Альтернативный фон для сравнения. ") + "Во всех трёх вариантах один и тот же замах 110°, три оригинальные роли и новый удар молотом. Только QA."})
		used[path] = true
	# Selected forge living candidate; static B remains the exact comparison.
	var forge_living := "res://scenes/dev/combat_diversity_armory_forge_living.tscn"
	rows.append({"id":"diversity472:armory_forge_living","act":"I","group":"БОЙ",
		"title":"ПРОКЛЯТАЯ ОРУЖЕЙНАЯ · B · ЖИВАЯ КУЗНИЦА","scene":forge_living,"prep":"party","isolated":true,
		"search":"diversity472 combat diversity cursed armory forge living",
		"variant_label":"Расстановка врага (QA):","variants":[{"label":"Центр","value":0},{"label":"Нижняя линия","value":1}],
		"desc":"Утверждённый фон B: огонь в горне, отражённый свет и редкие искры. Замах 110° и боевые правила неизменны. Статический фон сохранён отдельно. Только QA."})
	used[forge_living] = true
	for version in ["a", "b"]:
		var trial_path := "res://scenes/dev/armory_link_" + str(version) + ".tscn"
		rows.append({"id":"combat10:armory_" + str(version), "act":"I", "group":"БОЙ",
			"title":"ОРУЖЕЙНАЯ · " + ("A · ОБЫЧНЫЙ БОЙ" if version == "a" else "B · СВЯЗЬ С ОРУЖЕЙНИКОМ"),
			"scene":trial_path, "prep":"party", "isolated":true, "search":"combat10 armory",
			"variant_label":"Расстановка врага", "variants":[{"label":"Центр","value":0},{"label":"Нижняя линия","value":1}],
			"desc":("Обычный замах доспехов. " if version == "a" else "Раньте Оружейника во время первого замаха, чтобы сорвать удар. ") + "До боя нажмите T для примера приказов или составьте свой план."})
		if version == "b":
			rows[-1].search += " combat11"
		used[trial_path] = true
	var motion := "res://scenes/dev/armory_choreography.tscn"
	rows.append({"id":"combat11:armory_c", "act":"I", "group":"БОЙ",
		"title":"ОРУЖЕЙНАЯ · C · ДВИЖЕНИЕ В БОЮ", "scene":motion, "prep":"party", "isolated":true,
		"search":"combat11 combat12 armory", "variant_label":"Расстановка врага",
		"variants":[{"label":"Центр","value":0},{"label":"Нижняя линия","value":1}],
		"desc":"Правила B. Больше глубины в строю, новые акценты в движении и при попаданиях. До боя T заменит приказы примером."})
	used[motion] = true
	var impact := "res://scenes/dev/armory_impact.tscn"
	rows.append({"id":"combat12:armory_d", "act":"I", "group":"БОЙ",
		"title":"ОРУЖЕЙНАЯ · D · ВЕС УДАРА", "scene":impact, "prep":"party", "isolated":true,
		"search":"combat12 combat13 armory", "variant_label":"Расстановка врага",
		"variants":[{"label":"Центр","value":0},{"label":"Нижняя линия","value":1}],
		"desc":"Расстановка C. У героев разные замахи и отдача. Сильные удары и добивания видны по реакции цели. T заменит приказы примером."})
	used[impact] = true
	var footwork := "res://scenes/dev/armory_footwork.tscn"
	rows.append({"id":"combat13:armory_e", "act":"I", "group":"БОЙ",
		"title":"ОРУЖЕЙНАЯ · E · ДВИЖЕНИЕ ОТРЯДА", "scene":footwork, "prep":"party", "isolated":true,
		"search":"combat13 combat14 armory", "variant_label":"Расстановка врага",
		"variants":[{"label":"Центр","value":0},{"label":"Нижняя линия","value":1}],
		"desc":"На нижней линии Караульный обходит доспехи со стороны зрителя. Сравните с D за одного Рыцаря на «Натиске». T заменит приказы примером. B включает Железные чётки для Рыцаря."})
	used[footwork] = true
	var melee := "res://scenes/dev/armory_melee.tscn"
	rows.append({"id":"combat14:armory_f", "act":"I", "group":"БОЙ",
		"title":"ОРУЖЕЙНАЯ · F · БЛИЖНИЙ БОЙ", "scene":melee, "prep":"party", "isolated":true,
		"search":"combat14 combat15 armory", "variant_label":"Расстановка врага",
		"variants":[{"label":"Центр","value":0},{"label":"Нижняя линия","value":1}],
		"desc":"Один Рыцарь, центр, «Натиск». Сравните выпады и возврат в стойку с E. До старта B даёт Рыцарю Железные чётки. T заменяет приказы примером."})
	used[melee] = true
	var heroes := "res://scenes/dev/armory_heroes.tscn"
	rows.append({"id":"combat15:armory_g", "act":"I", "group":"БОЙ",
		"title":"ОРУЖЕЙНАЯ · G · СТИЛИ ГЕРОЕВ", "scene":heroes, "prep":"party", "isolated":true,
		"search":"combat15 combat16 armory", "variant_label":"Расстановка врага",
		"variants":[{"label":"Центр","value":0},{"label":"Нижняя линия","value":1}],
		"desc":"Возьмите троих, выберите центр и нажмите T до старта. Сравните замах Рыцаря, шаг Следопыта и чары Мага с F."})
	used[heroes] = true
	var enemy_styles := "res://scenes/dev/armory_enemies.tscn"
	rows.append({"id":"combat16:armory_h", "act":"I", "group":"БОЙ",
		"title":"ОРУЖЕЙНАЯ · H · ХАРАКТЕР ВРАГОВ", "scene":enemy_styles, "prep":"party", "isolated":true,
		"search":"combat16 combat17 armory", "variant_label":"Расстановка врага",
		"variants":[{"label":"Центр","value":0},{"label":"Нижняя линия","value":1}],
		"desc":"Один Рыцарь, центр, «Натиск». Сравните шаг и замах трёх врагов с G. Для срыва замаха возьмите троих и нажмите T до старта."})
	used[enemy_styles] = true
	var alignment := "res://scenes/dev/armory_alignment.tscn"
	rows.append({"id":"combat17:armory_i", "act":"I", "group":"БОЙ",
		"title":"ОРУЖЕЙНАЯ · I · ТОЧНОСТЬ УДАРА", "scene":alignment, "prep":"party", "isolated":true,
		"search":"combat17 combat18 armory", "variant_label":"Расстановка врага",
		"variants":[{"label":"Центр","value":0},{"label":"Нижняя линия","value":1}],
		"desc":"Один Рыцарь, центр, T до старта. Сравните удары Рыцаря и Караульного с H. Затем выберите Рыцаря с Магом, нижнюю линию и «Натиск»."})
	used[alignment] = true
	var weight := "res://scenes/dev/armory_weight.tscn"
	rows.append({"id":"combat18:armory_j", "act":"I", "group":"БОЙ",
		"title":"ОРУЖЕЙНАЯ · J · ВЕС УДАРА", "scene":weight, "prep":"party", "isolated":true,
		"search":"combat18 combat19 armory", "variant_label":"Расстановка врага",
		"variants":[{"label":"Центр","value":0},{"label":"Нижняя линия","value":1}],
		"desc":"Один Рыцарь, центр, T до старта. Сравните, как принимают удар Оружейник, Караульный и доспехи. F7 вернёт версию I."})
	used[weight] = true
	var finish := "res://scenes/dev/armory_falls.tscn"
	rows.append({"id":"combat19:armory_k", "act":"I", "group":"БОЙ",
		"title":"ОРУЖЕЙНАЯ · K · ПОСЛЕДНИЙ УДАР", "scene":finish, "prep":"party", "isolated":true,
		"search":"combat19 armory", "variant_label":"Расстановка врага",
		"variants":[{"label":"Центр","value":0},{"label":"Нижняя линия","value":1}],
		"desc":"Один Рыцарь, центр, T до старта. Сравните три падения и момент появления победы. Пробел или щелчок пропустит финал."})
	used[finish] = true
	for slot in [3,4]:
		var roman := "III" if slot == 3 else "IV"
		var trial_id := "diversity49:armory_campaign_"+str(slot)
		rows.append({"id":trial_id,"act":"I","group":"БОЙ","title":"ОРУЖЕЙНАЯ · "+roman+" · НОВЫЙ QA-ЗАБЕГ",
			"scene":"res://scenes/table/table.tscn","prep":"","armory_campaign_slot":slot,
			"search":"diversity49 armory campaign trial",
			"variant_label":"Расстановка / давление:",
			"variants":[{"label":"Центр · полное здоровье","value":0},{"label":"Нижняя линия · полное здоровье","value":1},{"label":"Центр · 1 HP (стресс-тест)","value":2},{"label":"Нижняя линия · 1 HP (стресс-тест)","value":3}],
			"desc":"Настоящий стол с утверждённой иллюстрацией A на QA-карте Оружейной, бой B 110°, награда и продолжение Акта I. Старт перезапишет только отдельный QA-забег этой позиции. F9 — новый тест, F10 — хаб."})
		rows.append({"id":trial_id+"_resume","act":"I","group":"БОЙ","title":"ОРУЖЕЙНАЯ · "+roman+" · ПРОДОЛЖИТЬ QA",
			"scene":"res://scenes/main/main.tscn","prep":"","armory_campaign_slot":slot,"armory_campaign_resume":true,
			"search":"diversity49 armory campaign trial",
			"desc":"Открывает главное меню с сохранением этой QA-позиции, в том числе после перезапуска Godot. Нажмите «Продолжить». Личная партия не затронута."})
	rows.append({"id":"diversity412:armory_registered_3","act":"I","group":"БОЙ","title":"ОРУЖЕЙНАЯ · III · НОВАЯ КАРТА",
		"scene":"res://scenes/table/table.tscn","prep":"","armory_campaign_slot":3,"armory_registered":true,
		"search":"diversity412 armory registered campaign",
		"variant_label":"Расстановка / давление:",
		"variants":[{"label":"Центр · полное здоровье","value":0},{"label":"Нижняя линия · полное здоровье","value":1},{"label":"Центр · 1 HP (стресс-тест)","value":2},{"label":"Нижняя линия · 1 HP (стресс-тест)","value":3}],
		"desc":"Две настоящие карты на III: независимая Проклятая Оружейная и Костяной пастырь. Новый изолированный профиль. F9 — новый тест, F10 — хаб."})
	rows.append({"id":"diversity412:armory_registered_3_resume","act":"I","group":"БОЙ","title":"ОРУЖЕЙНАЯ · III · ПРОДОЛЖИТЬ НОВУЮ КАРТУ",
		"scene":"res://scenes/main/main.tscn","prep":"","armory_campaign_slot":3,"armory_registered":true,"armory_campaign_resume":true,
		"search":"diversity412 armory registered campaign",
		"desc":"Настоящее Продолжить с отдельного сохранения новой карты."})
	var armory_card_gallery := "res://scenes/dev/armory_card_gallery.tscn"
	rows.append({"id":"diversity411:armory_card_art","act":"I","group":"КАРТЫ","title":"ПРОКЛЯТАЯ ОРУЖЕЙНАЯ · A ВЫБРАНО · ИЛЛЮСТРАЦИИ",
		"scene":armory_card_gallery,"prep":"","isolated":true,"search":"diversity411 armory card art",
		"desc":"Утверждённая A в рамке DS3; B/C и прежний фон архивные. Клик открывает крупную карту. Без изменения колоды, сохранений или выбранной арены."})
	used[armory_card_gallery] = true
	# Owner-selected B first; retain A/C and temporary baseline for reversible F6 comparison.
	for spec in [["b","B · Артиллерийская галерея · ВЫБРАНО"],["a","A · Открытый бастион"],["c","C · Батарея у пролома"]]:
		var path := "res://scenes/dev/combat_diversity_battery_art_" + str(spec[0]) + ".tscn"
		rows.append({"id":"diversity13:battery_"+str(spec[0]),"act":"I","group":"БОЙ",
			"title":"ПОСЛЕДНЯЯ БАТАРЕЯ · "+str(spec[1]),"scene":path,"prep":"party","isolated":true,
			"search":"diversity13 combat diversity last_battery",
			"variant_label":"Расстановка врага (QA):",
			"variants":[{"label":"Первая","value":0},{"label":"Вторая","value":1}],
			"desc":("Выбранное оформление B. " if spec[0] == "b" else "Альтернативное оформление для сравнения. ")+"Настоящий бой с баллистой, статический фон, только QA. F9 — повтор, F10 — хаб."})
		used[path] = true
	# Mechanical comparison, separate from the owner-selected art B.
	for spec in [["a","A · обычные атаки"],["b","B · исходная баллиста"],["c","C · залп вместо атаки"]]:
		var path := "res://scenes/dev/combat_diversity_battery_mechanic_" + str(spec[0]) + ".tscn"
		rows.append({"id":"diversity23:battery_"+str(spec[0]),"act":"I","group":"БОЙ",
			"title":"ПОСЛЕДНЯЯ БАТАРЕЯ · "+str(spec[1]),"scene":path,"prep":"party","isolated":true,
			"search":"diversity23 combat diversity last_battery",
			"variant_label":"Расстановка врага (QA):",
			"variants":[{"label":"Первая","value":0},{"label":"Вторая","value":1}],
			"desc":"Механическое сравнение на выбранной артиллерийской галерее B; одинаковые противники и характеристики. Только QA."})
		used[path] = true
	# Orchard A/B: genuine ordinary attack targeting, identical roster.
	for spec in [["a","A · обычные цели"],["b","B · совместная засада"]]:
		var path := "res://scenes/dev/combat_diversity_orchard_" + str(spec[0]) + ".tscn"
		rows.append({"id":"diversity14:orchard_"+str(spec[0]),"act":"II","group":"БОЙ",
			"title":"ЗАБРОШЕННЫЙ ЯБЛОНЕВЫЙ САД · "+str(spec[1]),"scene":path,"prep":"party","isolated":true,
			"search":"diversity14 combat diversity abandoned_orchard"+(" diversity15" if spec[0] == "b" else ""),
			"variant_label":"Расстановка врага (QA):",
			"variants":[{"label":"Пращник справа","value":0},{"label":"Пращник слева","value":1}],
			"desc":"Одинаковые живые противники: сравните обычные цели и сигнал на оторвавшегося героя. Без дополнительного урона. Фон и роли временные; F9 — повтор, F10 — хаб."})
		used[path] = true
	# Owner-selected Orchard B first; identical coordinated mechanics, reversible alternatives.
	for spec in [["b","B · Двор сидродельни · ВЫБРАНО"],["a","A · Старый яблоневый сад"],["c","C · Сад у разрушенной ограды"]]:
		var path := "res://scenes/dev/combat_diversity_orchard_art_" + str(spec[0]) + ".tscn"
		rows.append({"id":"diversity15:orchard_"+str(spec[0]),"act":"II","group":"БОЙ",
			"title":"ЯБЛОНЕВЫЙ САД · ФОН "+str(spec[1]),"scene":path,"prep":"party","isolated":true,
			"search":"diversity15 combat diversity abandoned_orchard",
			"variant_label":"Расстановка врага (QA):",
			"variants":[{"label":"Пращник справа","value":0},{"label":"Пращник слева","value":1}],
			"desc":("Выбранное оформление B. " if spec[0] == "b" else "Альтернативное оформление для сравнения. ")+"Одинаковый бой с совместной засадой и двумя открытыми флангами. Статический фон; только QA. F9 — повтор, F10 — хаб."})
		used[path] = true
	# Same owner-selected background for all mechanical variants.
	for spec in [["a","A · обычные цели"],["b","B · исходная засада"],["c","C · совместное сближение"]]:
		var path := "res://scenes/dev/combat_diversity_orchard_mechanic_" + str(spec[0]) + ".tscn"
		rows.append({"id":"diversity25:orchard_"+str(spec[0]),"act":"II","group":"БОЙ",
			"title":"ЯБЛОНЕВЫЙ САД · "+str(spec[1]),"scene":path,"prep":"party","isolated":true,
			"search":"diversity25 combat diversity abandoned_orchard",
			"variant_label":"Расстановка врага (QA):",
			"variants":[{"label":"Пращник справа","value":0},{"label":"Пращник слева","value":1}],
			"desc":"Один выбранный фон B. A — обычные цели, B — исходная засада, C — оценка сближения и метка до 6 секунд. Без бонусного урона. Только QA; F9 — повтор, F10 — хаб."})
		used[path] = true
	var hound_preview := "res://scenes/dev/kennels_hound_animation_preview.tscn"
	rows.append({"id":"diversity32:kennels_hound_b","act":"I","group":"АНИМАЦИИ",
		"title":"КОСТЯНАЯ ГОНЧАЯ · B · 25 КАДРОВ (QA)","scene":hound_preview,"prep":"","isolated":true,
		"search":"diversity32 combat diversity kennels hound",
		"desc":"Отдельная проверка полного оригинального атласа: обе стороны, ×1/×3, пять состояний, покадрово. Не заменяет противников в бою; фон B пока кандидат."})
	used[hound_preview] = true
	var handler_preview := "res://scenes/dev/kennels_handler_animation_preview.tscn"
	rows.append({"id":"diversity33:kennels_handler_b","act":"I","group":"АНИМАЦИИ",
		"title":"КОСТЯНОЙ ПСАРЬ · B · 25 КАДРОВ (QA)","scene":handler_preview,"prep":"","isolated":true,
		"search":"diversity33 combat diversity kennels handler",
		"desc":"Полный оригинальный атлас псаря: обе стороны, ×1/×3, пять состояний, покадрово. Отдельная проверка, без замены противника в бою."})
	used[handler_preview] = true
	var plate_preview := "res://scenes/dev/armory_plate_animation_preview.tscn"
	rows.append({"id":"diversity39:armory_plate_b","act":"I","group":"АНИМАЦИИ",
		"title":"ПУСТЫЕ ДОСПЕХИ · B · 25 КАДРОВ (QA)","scene":plate_preview,"prep":"","isolated":true,
		"search":"diversity39 combat diversity cursed armory plate",
		"desc":"Оригинальный выбранный дизайн B: пять состояний, обе стороны, ×1/×3, полный замах секирой без обрезки. Только проверка анимации, без замены в бою."})
	used[plate_preview] = true
	var armorer_preview := "res://scenes/dev/armory_armorer_animation_preview.tscn"
	rows.append({"id":"diversity40:armory_armorer_b","act":"I","group":"АНИМАЦИИ",
		"title":"ОРУЖЕЙНИК · B · 25 КАДРОВ (QA)","scene":armorer_preview,"prep":"","isolated":true,
		"search":"diversity40 combat diversity cursed armory armorer",
		"desc":"Оригинальный оружейник B: полный молот, пять состояний, обе стороны, ×1/×3, покадровая проверка. Не меняет боевые роли."})
	used[armorer_preview] = true
	var watchman_preview := "res://scenes/dev/armory_watchman_animation_preview.tscn"
	rows.append({"id":"diversity41:armory_watchman_b","act":"I","group":"АНИМАЦИИ",
		"title":"КАРАУЛЬНЫЙ · B · 25 КАДРОВ (QA)","scene":watchman_preview,"prep":"","isolated":true,
		"search":"diversity41 combat diversity cursed armory watchman",
		"desc":"Оригинальный караульный B: короткий меч, пять состояний, обе стороны, ×1/×3, покадровая проверка. Не меняет боевые роли."})
	used[watchman_preview] = true
	# Original role atlases, isolated B/C mechanical controls.
	for spec in [["b","B · БРОСКИ"],["c","C · РАЗДЕЛЬНАЯ ПЕРЕДЫШКА"]]:
		var path := "res://scenes/dev/combat_diversity_kennels_pair_" + str(spec[0]) + ".tscn"
		rows.append({"id":"diversity34:kennels_pair_"+str(spec[0]),"act":"I","group":"БОЙ",
			"title":"КАРАУЛЬНАЯ ПСАРНЯ · НОВЫЕ РОЛИ · "+str(spec[1]),"scene":path,"prep":"party","isolated":true,
			"search":"diversity34 combat diversity kennels original hound handler",
			"variant_label":"Расстановка врага (QA):",
			"variants":[{"label":"Первый пёс сверху","value":0},{"label":"Первый пёс снизу","value":1}],
			"desc":"Две оригинальные гончие и псарь на дворе B (кандидат). Та же механика B или C, без правок характеристик. F9 — повтор, F10 — хаб."})
		used[path] = true
	# Same original actors and fixed B lunge on all three exact 1.7 plates.
	for spec in [["b","B · Караульный двор · ВЫБРАНО"],["a","A · Каменные стойла"],["c","C · Псарня у пролома"]]:
		var path := "res://scenes/dev/combat_diversity_kennels_original_arena_" + str(spec[0]) + ".tscn"
		rows.append({"id":"diversity50:kennels_arena_"+str(spec[0]),"act":"I","group":"БОЙ",
			"title":"ПСАРНЯ · НОВЫЕ РОЛИ · ФОН "+str(spec[1]),"scene":path,"prep":"party","isolated":true,
			"search":"diversity50 guard kennels original arena",
			"variant_label":"Расстановка врага (QA):",
			"variants":[{"label":"Первый пёс сверху","value":0},{"label":"Первый пёс снизу","value":1}],
			"desc":"Две оригинальные гончие и псарь. Тот же бросок B, те же позиции и статы на трёх фонах. Фон B утверждён; A/C сохранены для сравнения. F9 — повтор, F10 — хаб."})
		used[path] = true
	# Selected B: localized living profile, separate from the exact static review.
	var kennels_living := "res://scenes/dev/combat_diversity_kennels_courtyard_living.tscn"
	rows.append({"id":"diversity52:kennels_courtyard_living","act":"I","group":"БОЙ",
		"title":"ПСАРНЯ · B · ЖИВОЙ КАРАУЛЬНЫЙ ДВОР","scene":kennels_living,"prep":"party","isolated":true,
		"search":"diversity52 guard kennels courtyard living",
		"variant_label":"Расстановка врага (QA):","variants":[{"label":"Первый пёс сверху","value":0},{"label":"Первый пёс снизу","value":1}],
		"desc":"Утверждённый фон B, лёгкое движение ткани и мерцание фонаря. Пол, враги, рывки и все боевые правила неизменны. Статический B — отдельный маршрут просмотра фона. F9 — повтор, F10 — хаб."})
	used[kennels_living] = true
	# Pressure candidates inherit the exact living B scene. Only hound HP differs.
	for percent in [25,50]:
		var path := "res://scenes/dev/combat_diversity_kennels_pressure_"+str(percent)+".tscn"
		rows.append({"id":"diversity58:kennels_hp_"+str(percent),"act":"I","group":"БОЙ",
			"title":"ПСАРНЯ · ГОНЧИЕ +%d%% HP · QA"%percent,"scene":path,"prep":"party","isolated":true,
			"search":"diversity58 guard kennels pressure hp",
			"variant_label":"Расстановка врага (QA):",
			"variants":[{"label":"Первый пёс сверху","value":0},{"label":"Первый пёс снизу","value":1}],
			"desc":"Тот же утверждённый живой двор B. Только запас здоровья обеих гончих +%d%%. Псарь, урон и рывок неизменны. Исходный живой B доступен отдельно. F9 — повтор, F10 — хаб."%percent})
		used[path] = true
	var kennels_card_gallery := "res://scenes/dev/kennels_card_gallery.tscn"
	rows.append({"id":"diversity54:kennels_card_art","act":"I","group":"КАРТЫ",
		"title":"КАРАУЛЬНАЯ ПСАРНЯ · B УТВЕРЖДЕНО · ИЛЛЮСТРАЦИЯ",
		"scene":kennels_card_gallery,"prep":"","isolated":true,"search":"diversity54 kennels card art",
		"desc":"Утверждённая B в реальной рамке DS3, ЛКМ/ПКМ открывает полный текст. Без изменения колоды, боя или сохранений."})
	used[kennels_card_gallery] = true
	for slot in [3,4]:
		var roman := "III" if slot == 3 else "IV"
		var trial_id := "diversity55:kennels_campaign_"+str(slot)
		rows.append({"id":trial_id,"act":"I","group":"БОЙ","title":"ПСАРНЯ · "+roman+" · НОВЫЙ QA-ЗАБЕГ",
			"scene":"res://scenes/table/table.tscn","prep":"","kennels_campaign_slot":slot,
			"search":"diversity55 kennels campaign trial",
			"variant_label":"Расстановка / давление:",
			"variants":[{"label":"Первый пёс сверху · полное здоровье","value":0},{"label":"Первый пёс снизу · полное здоровье","value":1},{"label":"Первый пёс сверху · 1 HP (стресс-тест)","value":2},{"label":"Первый пёс снизу · 1 HP (стресс-тест)","value":3}],
			"desc":"Настоящий стол с картой B, живой караульный двор, рывки, награда и продолжение Акта I. Старт перезапишет только отдельный QA-забег позиции. F9 — новый тест, F10 — хаб."})
		rows.append({"id":trial_id+"_resume","act":"I","group":"БОЙ","title":"ПСАРНЯ · "+roman+" · ПРОДОЛЖИТЬ QA",
			"scene":"res://scenes/main/main.tscn","prep":"","kennels_campaign_slot":slot,"kennels_campaign_resume":true,
			"search":"diversity55 kennels campaign trial",
			"desc":"Открывает отдельное сохранение позиции через главное меню. Нажмите «Продолжить». Личная партия не затронута."})
	for slot in [3,4]:
		var roman := "III" if slot == 3 else "IV"
		var registered_id := "diversity510:kennels_registered_"+str(slot)
		rows.append({"id":registered_id,"act":"I","group":"БОЙ","title":"ПСАРНЯ · "+roman+" · НОВАЯ КАРТА",
			"scene":"res://scenes/table/table.tscn","prep":"","kennels_campaign_slot":slot,"kennels_registered":true,
			"search":"diversity510 kennels registered campaign",
			"variant_label":"Расстановка / давление:",
			"variants":[{"label":"Первый пёс сверху · полное здоровье","value":0},{"label":"Первый пёс снизу · полное здоровье","value":1},{"label":"Первый пёс сверху · 1 HP (стресс-тест)","value":2},{"label":"Первый пёс снизу · 1 HP (стресс-тест)","value":3}],
			"desc":"Две самостоятельные карты: Караульная Псарня (+50% HP гончих) и Костяной пастырь. Отдельный QA-профиль; пока не в обычной колоде. F9 — новый тест, F10 — хаб."})
		rows.append({"id":registered_id+"_resume","act":"I","group":"БОЙ","title":"ПСАРНЯ · "+roman+" · ПРОДОЛЖИТЬ НОВУЮ КАРТУ",
			"scene":"res://scenes/main/main.tscn","prep":"","kennels_campaign_slot":slot,"kennels_registered":true,"kennels_campaign_resume":true,
			"search":"diversity510 kennels registered campaign",
			"desc":"Открывает сохранение новой карты через настоящее главное меню; личная партия не затронута."})
	used["res://scenes/battle/cursed_kennels/battle.tscn"] = true
	used["res://scenes/dev/kennels_campaign_trial/battle.tscn"] = true
	# Kennels: exact same roster, sequential fixed-path contact pilot.
	for spec in [["a","A · обычные атаки"],["b","B · поочерёдные броски"]]:
		var path := "res://scenes/dev/combat_diversity_kennels_" + str(spec[0]) + ".tscn"
		rows.append({"id":"diversity16:kennels_"+str(spec[0]),"act":"I","group":"БОЙ",
			"title":"КАРАУЛЬНАЯ ПСАРНЯ · "+str(spec[1]),"scene":path,"prep":"party","isolated":true,
			"search":"diversity16 diversity27 combat diversity cursed_kennels"+(" diversity17" if spec[0] == "b" else ""),
			"variant_label":"Расстановка врага (QA):",
			"variants":[{"label":"Первый пёс сверху","value":0},{"label":"Первый пёс снизу","value":1}],
			"desc":"Сравните обычные атаки и бросок по фиксированной линии с перехватом. Псы и псарь — временные бойцы первого акта; фон временный. F9 — повтор, F10 — хаб."})
		used[path] = true
	# Mechanical C uses the same temporary crypt, not a selected new plate.
	var kennels_c := "res://scenes/dev/combat_diversity_kennels_c.tscn"
	rows.append({"id":"diversity27:kennels_c","act":"I","group":"БОЙ",
		"title":"КАРАУЛЬНАЯ ПСАРНЯ · C · РАЗДЕЛЬНАЯ ПЕРЕДЫШКА","scene":kennels_c,"prep":"party","isolated":true,
		"search":"diversity27 diversity16 combat diversity cursed_kennels",
		"variant_label":"Расстановка врага (QA):",
		"variants":[{"label":"Первый пёс сверху","value":0},{"label":"Первый пёс снизу","value":1}],
		"desc":"Каждый пёс после восстановления получает 3 секунды обычного боя; второй может бросаться по прежней схеме. Временный фон и роли; только QA."})
	used[kennels_c] = true
	# Kennels visual candidates: exact 1.6 B combat, not another mechanic A/B.
	for spec in [["a","A · Каменные стойла"],["b","B · Караульный двор"],["c","C · Псарня у пролома"]]:
		var path := "res://scenes/dev/combat_diversity_kennels_art_" + str(spec[0]) + ".tscn"
		rows.append({"id":"diversity17:kennels_"+str(spec[0]),"act":"I","group":"БОЙ",
			"title":"КАРАУЛЬНАЯ ПСАРНЯ · ФОН "+str(spec[1]),"scene":path,"prep":"party","isolated":true,
			"search":"diversity17 combat diversity cursed_kennels",
			"variant_label":"Расстановка врага (QA):",
			"variants":[{"label":"Первый пёс сверху","value":0},{"label":"Первый пёс снизу","value":1}],
			"desc":"Один и тот же бой с поочерёдными бросками, три варианта фона. Псы и псарь пока временные. F9 — повтор, F10 — хаб."})
		used[path] = true
	# Chapel: same role stand-ins, deterministic alternating floor bands.
	for spec in [["a","A · обычные атаки"],["b","B · чередующийся свет"]]:
		var path := "res://scenes/dev/combat_diversity_chapel_" + str(spec[0]) + ".tscn"
		rows.append({"id":"diversity18:chapel_"+str(spec[0]),"act":"I","group":"БОЙ",
			"title":"ЧАСОВНЯ РАЗБИТОГО ВИТРАЖА · "+str(spec[1]),"scene":path,"prep":"party","isolated":true,
			"search":"diversity18 diversity24 combat diversity shattered_chapel",
			"variant_label":"Первый свет (QA):" if spec[0] == "b" else "Расстановка (QA):",
			"variants":[{"label":"Верхняя полоса" if spec[0] == "b" else "Первая","value":0},{"label":"Нижняя полоса" if spec[0] == "b" else "Вторая","value":1}],
			"desc":"Два одинаковых состава. B — три импульса в предупреждённой полосе, затем другая полоса. Смерть служителя гасит свет. Временные арты; только QA."})
		used[path] = true
	# C: longer native rest; old routes remain exact comparison controls.
	var chapel_c_path := "res://scenes/dev/combat_diversity_chapel_c.tscn"
	rows.append({"id":"diversity24:chapel_c","act":"I","group":"БОЙ",
		"title":"ЧАСОВНЯ РАЗБИТОГО ВИТРАЖА · C · ПЕРЕДЫШКА","scene":chapel_c_path,"prep":"party","isolated":true,
		"search":"diversity24 diversity18 combat diversity shattered_chapel",
		"variant_label":"Первый свет (QA):",
		"variants":[{"label":"Верхняя полоса","value":0},{"label":"Нижняя полоса","value":1}],
		"desc":"Те же три импульса и чередование полос; после восстановления 3 сек. обычного боя. Тот же состав, временные арты. Только QA."})
	used[chapel_c_path] = true
	# Caravan: same Act II human stand-ins; entire committed charge lane.
	for spec in [["a","A · обычные атаки"],["b","B · сквозной конный налёт"]]:
		var path := "res://scenes/dev/combat_diversity_caravan_" + str(spec[0]) + ".tscn"
		rows.append({"id":"diversity19:caravan_"+str(spec[0]),"act":"II","group":"БОЙ",
			"title":"КАРАВАННАЯ СТОЯНКА · "+str(spec[1]),"scene":path,"prep":"party","isolated":true,
			"search":"diversity19 diversity21 combat diversity caravan_camp",
			"variant_label":"Расстановка (QA):",
			"variants":[{"label":"Всадник сверху","value":0},{"label":"Всадник снизу","value":1}],
			"desc":"B: проход по отмеченной линии до края, каждое живое тело поражается не более раза. Одна временная пешая роль вместо всадника; настоящий бой, только QA."})
		used[path] = true
	# 2.0 cadence candidate preserves old Caravan A/B routes.
	var caravan_c := "res://scenes/dev/combat_diversity_caravan_c.tscn"
	rows.append({"id":"diversity21:caravan_c","act":"II","group":"БОЙ",
		"title":"КАРАВАННАЯ СТОЯНКА · C · редкие налёты","scene":caravan_c,"prep":"party","isolated":true,
		"search":"diversity21 diversity19 combat diversity caravan_camp",
		"variant_label":"Расстановка (QA):",
		"variants":[{"label":"Всадник сверху","value":0},{"label":"Всадник снизу","value":1}],
		"desc":"C: те же налёты, но после передышки не менее 5 с обычного боя. Аналогичные состав и позиции; временные арты; только QA."})
	used[caravan_c] = true
	# Ferry: short pull to a reserved landing; same live Act II stand-ins.
	for spec in [["a","A · обычные атаки"],["b","B · крюк и притягивание"]]:
		var path := "res://scenes/dev/combat_diversity_ferry_" + str(spec[0]) + ".tscn"
		rows.append({"id":"diversity20:ferry_"+str(spec[0]),"act":"II","group":"БОЙ",
			"title":"ЦЕПНАЯ ПЕРЕПРАВА · "+str(spec[1]),"scene":path,"prep":"party","isolated":true,
			"search":"diversity20 diversity26 combat diversity chain_ferry",
			"variant_label":"Расстановка (QA):",
			"variants":[{"label":"Крючник сверху","value":0},{"label":"Крючник снизу","value":1}],
			"desc":"B: предупредит, поймает одного бойца на линии и подтянет к отметке, если путь свободен. Временные актёры и фон; только QA."})
		used[path] = true
	# C: one ordinary guard follow-up after an actual completed pull.
	var ferry_c := "res://scenes/dev/combat_diversity_ferry_c.tscn"
	rows.append({"id":"diversity26:ferry_c","act":"II","group":"БОЙ",
		"title":"ЦЕПНАЯ ПЕРЕПРАВА · C · АТАКА СООБЩНИКА","scene":ferry_c,"prep":"party","isolated":true,
		"search":"diversity26 diversity20 combat diversity chain_ferry",
		"variant_label":"Расстановка (QA):",
		"variants":[{"label":"Крючник сверху","value":0},{"label":"Крючник снизу","value":1}],
		"desc":"После успешного притягивания один доступный сообщник пытается нанести обычный удар. Без бонусного урона. Только QA."})
	used[ferry_c] = true
	# All remaining authored F6 scenes remain reachable, clearly separated from
	# the current tools so rejected historical art is not presented as live art.
	var files:=DirAccess.get_files_at("res://scenes/dev")
	files.sort()
	for file in files:
		var path: String="res://scenes/dev/"+file
		if not file.ends_with(".tscn") or used.has(path) or file=="qa_hub.tscn": continue
		rows.append({"id":"scene:"+path,"group":"АРХИВ","title":file.get_basename().replace("_"," "),"scene":path,"desc":"Исторический QA-пускатель или кандидат. Автотесты в архиве могут завершить процесс; не являются текущим UI.","prep":"","act":"II" if file.begins_with("act2_") else "I","isolated":file.begins_with("act2_")})
	return rows

static func _add_shared(rows: Array[Dictionary], used: Dictionary) -> void:
	var routes := [
		["intro", "ИГРА", "Вступительный комикс", "scenes/intro/intro.tscn", "", "common", ""],
		["table_pause", "ИНТЕРФЕЙС", "Пауза / сохранить / загрузить", "scenes/table/table.tscn", "party", "I", "pause"],
		["table_inspect", "КАРТЫ", "Чтение карты со стола", "scenes/table/table.tscn", "party", "I", "inspect"],
		["squad", "ИНТЕРФЕЙС", "Отряд · действующее досье", "scenes/table/squad_status.tscn", "party", "common", ""],
		["archive_relics", "ИНТЕРФЕЙС", "Архив · реликвии", "scenes/archive/wizard_archive.tscn", "", "common", "archive_0"],
		["archive_relics_full", "ИНТЕРФЕЙС", "Архив · все 25 реликвий (QA)", "scenes/archive/wizard_archive.tscn", "relic_catalog", "common", "archive_5"],
		["archive_enemies", "ИНТЕРФЕЙС", "Архив · бестиарий", "scenes/archive/wizard_archive.tscn", "", "common", "archive_1"],
		["archive_history", "ИНТЕРФЕЙС", "Архив · хроники", "scenes/archive/wizard_archive.tscn", "", "common", "archive_2"],
		["archive_challenges", "ИНТЕРФЕЙС", "Архив · испытания", "scenes/archive/wizard_archive.tscn", "", "common", "archive_3"],
		["archive_achievements", "ИНТЕРФЕЙС", "Архив · все достижения", "scenes/archive/wizard_archive.tscn", "", "common", "archive_4"],
		["last_deal", "БОЙ", "Последняя сделка · поражение", "scenes/battle/battle.tscn", "graveyard", "I", "loss"],
		["battle_win", "БОЙ", "Экран победы в бою", "scenes/battle/battle.tscn", "graveyard", "I", "win"],
		["gateway", "ИГРА", "Переход I → II · кампания / Continue", "scenes/campaign/act2_campaign.tscn", "gateway", "II", ""],
		["road_landing", "ИГРА", "Южная дорога · сохранение и Continue", "scenes/campaign/act2_campaign.tscn", "gateway", "II", "road_landing"],
		["road_last_deal", "БОЙ", "II · Последняя сделка (кампания)", "scenes/campaign/act2_campaign.tscn", "gateway", "II", "road_last_deal"],
	]
	for spec in routes:
		var path: String = "res://" + spec[3]
		rows.append({"id":"screen:"+spec[0], "group":spec[1], "title":spec[2], "scene":path,
			"prep":spec[4], "act":spec[5], "post":spec[6], "desc":"Действующий экран. Тестовые данные и отдельный QA-профиль."})
		used[path] = true

static func _add_road(rows: Array[Dictionary], used: Dictionary) -> void:
	used[ROAD_PREVIEW] = true
	# These older F6 entrypoints may read the real completed slot. The QA
	# production gateway above instead creates its own completed checkpoint.
	used["res://scenes/dev/act2_gateway_completed_run.tscn"] = true
	used["res://scenes/dev/act2_campaign_handoff_preview.tscn"] = true
	var setup_scene := "res://scenes/dev/act2_southern_road_deck.tscn"
	used[setup_scene] = true
	rows.append({"id":"road:setup", "group":"ИГРА", "title":"Южная дорога · запуск F6",
		"desc":"Полный вход в самостоятельный пробный забег II с выбором состава.", "scene":setup_scene, "prep":"", "act":"II", "isolated":true})
	for item in [
		["table", "ИГРА", "Южная дорога · игровой стол"],
		["fate4", "ИНТЕРФЕЙС", "Южная дорога · расклад 4/12"],
		["fate12", "ИНТЕРФЕЙС", "Южная дорога · расклад 12/12 + XIII"],
		["squad", "ИНТЕРФЕЙС", "Южная дорога · отряд"],
		["memory", "ИНТЕРФЕЙС", "Южная дорога · витраж"],
		["archive", "ИНТЕРФЕЙС", "Южная дорога · архив"],
		["inspect", "КАРТЫ", "Южная дорога · чтение карты"],
		["epilogue", "ИГРА", "Гарт побеждён · выбор судьбы зерна"],
		["end_city", "ИНТЕРФЕЙС", "Итог II · Город"],
		["end_villages", "ИНТЕРФЕЙС", "Итог II · Деревни"],
		["end_divide", "ИНТЕРФЕЙС", "Итог II · Разделить зерно"],
		["end_loss", "ИНТЕРФЕЙС", "Итог II · поражение"],
		["battle_win", "БОЙ", "II · экран победы в бою"],
		["battle_loss", "БОЙ", "II · экран поражения в бою"],
	]:
		rows.append({"id":"road:"+item[0], "group":item[1], "title":item[2], "desc":"Действующий контроллер Южной дороги с тестовыми данными; без записи игровой кампании.",
			"scene":ROAD_PREVIEW, "prep":"road", "act":"II", "road_mode":item[0], "isolated":true})
	var cards: Array = ROAD.CATALOG.data.duplicate()
	cards.append(ROAD.BOSS)
	for card: Dictionary in cards:
		var id: String = card.id
		var fight: bool = card.has("fight")
		var prefix := "%02d · " % int(card.number)
		var title: String = prefix + str(card.title) if id != ROAD.BOSS_ID else "XIII · "+str(card.title)
		rows.append({"id":"road_card:"+id, "group":"БОЙ" if fight else "СОБЫТИЯ", "title":title,
			"desc":str(card.description), "scene":ROAD_PREVIEW, "prep":"road", "act":"II", "road_mode":"card",
			"road_id":id, "search":id, "isolated":true})
		rows.append({"id":"road_offer:"+id, "group":"КАРТЫ", "title":title+" · карта на столе",
			"desc":"Настоящая карточка предложения; правая кнопка мыши или I открывает её полный текст.", "scene":ROAD_PREVIEW, "prep":"road",
			"act":"II", "road_mode":"offer_card", "road_id":id, "search":id, "isolated":true})
		if fight:
			rows.append({"id":"road_battle:"+id, "group":"БОЙ", "title":title+" · расстановка",
				"desc":"Пилот анимации заднего плана. V — исходный фон / анимация. Бой и расстановка штатные." if id == "act2_closing_market" else ("Читаемость боя: V включает/выключает пилот. Гарт появляется во второй волне." if id == ROAD.BOSS_ID else "Сразу на настоящую арену: планирование, размещение, бой и результат."), "scene":ROAD_PREVIEW, "prep":"road",
				"act":"II", "road_mode":"battle", "road_id":id, "search":id, "isolated":true})
		else:
			var variants: Array[Dictionary] = []
			var search := id
			for option: Dictionary in card.options:
				variants.append({"label":str(option.label), "value":str(option.id)})
				search += " "+str(option.label)+" "+str(option.id)
			rows.append({"id":"road_travel:"+id, "group":"TRAVEL", "title":title+" · %d исхода" % variants.size(),
				"desc":"Выберите исход справа. Сразу воспроизводится игровой Travel II, без прохождения события.",
				"scene":ROAD_PREVIEW, "prep":"road", "act":"II", "road_mode":"travel", "road_id":id,
				"search":search, "variants":variants, "isolated":true})
	# Current authored enemy/arena browsers remain accessible as such, not
	# as a substitute for individual live encounters above.
	for spec in [
		["АНИМАЦИИ","Враги II · разнообразие составов","act2_enemy_diversity"],
		["АНИМАЦИИ","Враги II · роли и анимации","act2_enemy_roles_pilot"],
		["АНИМАЦИИ","Враги II · новые роли","act2_enemy_roles_batch2"],
		["ИГРА","Комикс перехода · варианты кадров","act2_gateway_comic"],
	]:
		var path: String = "res://scenes/dev/"+spec[2]+".tscn"
		used[path] = true
		rows.append({"id":"scene:"+path, "group":spec[0], "title":spec[1], "scene":path, "desc":"Авторский браузер F6. Собственные настройки внутри сцены.",
			"prep":"", "act":"II", "isolated":true})
