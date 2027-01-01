extends RefCounted
## Act I's offer is a quote, not a roll. Never prepare a reward, pick a
## random relic, reserve an upgrade or consume an event while reading it.
const SIEGE := preload("res://scripts/event/final_five_events.gd")
const ROLE_NAMES := {"knight": "Рыцарь", "ranger": "Следопыт", "mage": "Маг"}
const THREATS := {
	"black_crossing": "Под разбитыми мостками шевелятся утопленники.",
	"black_lantern_road": "Горящие фонари усиливают мертвецов на дороге.",
	"bone_shepherd": "Костяной пастух свистом направляет своё стадо.",
	"bone_swarm": "Трое налётчиков. Ещё трое вступят в бой через 3 секунды.",
	"bone_warden": "Удар по площади. Подкрепление при 50% здоровья.",
	"court_of_the_mute": "Приставы выберут первую жертву для суда.",
	"crypt_guard": "Тяжёлый страж бьёт по площади.",
	"death_wager": "Пятеро врагов. Два лучника бьют с флангов.",
	"defiled_laboratory": "Алхимиков давно нет. Их опыты всё ещё движутся.",
	"firing_square": "Часовой прикрывает лучников. Берегитесь перекрёстного залпа.",
	"funeral_procession": "Жрец за гробом готовит обряд воскрешения.",
	"grave_bell": "Могильный звонарь лечит ближайшую нежить.",
	"ossuary_gate": "Проход стерегут страж, звонарь, лучник и костяной раб.",
	"threadbare_theatre": "Над костяными актёрами возвышается хозяин сцены.",
}


static func describe(host: Control, id: String) -> Dictionary:
	var state := host.get_node("/root/RunState")
	var card: RunCardData = state.get_card(id)
	if card == null:
		return {}
	var result: Dictionary
	if card.resolution_type == "combat":
		result = _combat(state, card)
		result.risk = "Риск %d/3" % host._risk(card)
		result.copy = THREATS.get(id, card.card_preview if not card.card_preview.is_empty() else card.card_text)
	else:
		result = _event(state, id)
	# This payment is made on selection (including on events), never added
	# to the amount promised on victory. The mark applies to the next fight.
	if state.is_wizard_marked_card(id):
		result.copy = "При выборе +%d золота. Враги в следующем бою бьют на %d%% сильнее." % [
			state.get_wizard_mark_gold_reward(), roundi(state.WIZARD_MARK_ENEMY_DAMAGE_BONUS * 100.0)]
	return result


static func _gold(amount: int) -> String:
	return "%d золота" % amount


static func _combat(state: Node, card: RunCardData) -> Dictionary:
	var due: bool = state.major_upgrade_due(card)
	var development := ["upgrades", "Развитие"]
	var heading := "За победу"
	var awards := []
	# The tier upgrade precedes either elite payout. Neither special
	# reward pays off the wizard's debt, even if gold is chosen.
	if card.card_id in ["death_wager", "crypt_guard"]:
		var relic := ["gold", _gold(50)] if state.get_available_artifact_ids().is_empty() else ["relics", "Реликвия"]
		if card.card_id == "death_wager":
			heading = "Развитие + 1 из 3 наград" if due else "Одна награда на выбор"
			awards = [["gold", _gold(60)], relic, development if state.can_claim_extra_hero_upgrade() else ["gold", _gold(45)]]
		else:
			awards.append(relic)
	else:
		awards.append(["gold", _gold(25 * state.get_reward_multiplier())])
		if card.card_id == state.BOSS_CARD_ID:
			heading = "Победа в первом акте"
		elif state.wizard_debt_active:
			heading = "Двойная добыча за победу"
	if due and card.card_id != "death_wager":
		awards.push_front(development)
	return {"heading": heading, "awards": awards}


static func _options(title: String, rows: Array, copy: String) -> Dictionary:
	if rows.is_empty():
		return {"heading": title, "rows": [["Пройти мимо", "Бесплатно"]], "copy": "Для отряда нет доступных наград."}
	return {"heading": title, "rows": rows, "copy": copy}


static func _recruit(state: Node, id: String) -> Dictionary:
	match id:
		"ash_rest", "rattling_bridge":
			if state.can_recruit_companion("ranger"):
				return _options("Судьба следопыта", [["Спасти следопыта", "Шрам"], ["Забрать припасы", "+20 золота"]],
					"Если забрать припасы, следопыт не присоединится.")
		"whispering_well", "black_altar":
			if state.can_recruit_companion("mage"):
				var price := 25 if id == "whispering_well" else 35
				var rows := [["Спасти кровью", "Шрам"], ["Заплатить за мага", _gold(price)]]
				if id == "black_altar":
					rows.append(["Взять подношение", "+40 золота"])
				return _options("Спасение мага", rows, "Откажетесь от спасения — маг будет потерян.")
		"chained_prisoner", "last_camp":
			if state.can_recruit_companion("knight"):
				var rows := [["Спасти рыцаря", "Шрам"]]
				if id == "last_camp":
					rows.append(["Оплатить лекаря", _gold(state.get_last_camp_healer_price())])
					rows.append(["Забрать снаряжение", "+40 золота"])
				else:
					rows.append(["Обыскать пленника", "+25 золота"])
				return _options("Судьба рыцаря", rows, "Если бросить рыцаря, он больше не присоединится.")
	return {}


static func _training(state: Node, id: String) -> Dictionary:
	var price := "Бесплатно"
	match id:
		"candle_seller":
			price = _gold(state.candle_price())
		"gravedigger_shop":
			price = _gold(state.get_gravedigger_shop_price())
		"black_altar":
			price = "Кровь"
	var rows := []
	for role in state.party_roles:
		if not state.get_next_extra_hero_upgrade_id(role).is_empty():
			rows.append([ROLE_NAMES[role], price])
	var copy := "Алтарь требует кровь за новый приём." if id == "black_altar" else "Можно обучить одного героя или уйти."
	return _options("Развитие на выбор", rows, copy)


static func _event(state: Node, id: String) -> Dictionary:
	var rescue := _recruit(state, id)
	if not rescue.is_empty():
		return rescue
	if id in ["ash_rest", "last_camp", "black_altar", "candle_seller", "gravedigger_shop"]:
		return _training(state, id)
	var rows := []
	match id:
		"jack":
			return _options("Пёс или жетон", [["Взять Джека", _gold(state.JACK_RESCUE_PRICE)], ["Жетон охотника", "+10% урона"]],
				"Джек сражается рядом. Жетон усиливает только следопыта.")
		"moon_seal":
			return _options("Лунная печать", [["Сохранить печать", "+10 золота"], ["Продать", "+30 золота"], ["Сжечь за кровь", "+1 к урону"]],
				"Сохранённую печать узнают в склепе.")
		"echo_crypt":
			var kept: bool = state.get_event_outcome("moon_seal") == "kept"
			if state.get_available_artifact_ids().is_empty():
				rows.append(["Пустой реликварий", "+35 золота"])
			else:
				rows.append(["Случайная реликвия", "Бесплатно" if kept else "Кровь"])
			rows.append(["Взять подношения", "+40 золота" if kept else "+25 золота"])
			rows.append(["Урон отряда +1,5", "Кровь"])
			return _options("Дары склепа", rows, "Склеп узнал вашу печать." if kept else "В склепе можно забрать только один дар.")
		"whispering_well":
			var lesson: bool = not state.get_least_developed_extra_role().is_empty()
			if lesson:
				rows.append(["Развитие героя", "Кровь"])
			if not state.get_available_artifact_ids().is_empty():
				rows.append(["Случайная реликвия", _gold(25)])
			elif lesson:
				rows.append(["Развитие героя", _gold(25)])
			return _options("Дары колодца", rows, "Можно отойти от колодца без потерь.")
		"curse_forge":
			for key in ["dead_mans_shield", "blind_quiver", "cracked_focus"]:
				var relic: ArtifactData = state.get_artifact(key)
				if not state.has_artifact(key) and state.is_role_in_party(relic.target_role):
					rows.append([relic.title.capitalize(), ROLE_NAMES[relic.target_role]])
			return _options("Реликвия на выбор", rows, "Кузнец выкует одну вещь для героя отряда.")
		"chained_prisoner":
			if not state.get_least_developed_extra_role().is_empty():
				rows.append(["Обучение", _gold(25)])
			rows.append(["35 золота" if state.get_available_artifact_ids().is_empty() else "Реликвия", "Кровь"])
			rows.append(["25 золота", "Кровь"])
			return _options("Цена свободы", rows, "Можно оставить пленника в цепях.")
		"bone_tax":
			rows.append(["Заплатить стражу", _gold(state.get_bone_tax_gold_price())])
			rows.append(["Показать шрам", "Бесплатно"] if state.has_rescue_scar("knight") else ["Заплатить кровью", "Макс. HP"])
			if not state.get_least_developed_extra_role().is_empty():
				rows.append(["Прорыв с развитием", "Макс. HP"])
			return _options("Плата за проход", rows, "Страж не пропустит отряд без ответа.")
		"wizard_tithe":
			return _options("Десятина", [["Заплатить", _gold(state.get_wizard_tithe_gold_price())], ["Отдать кровь", "Макс. HP"], ["Принять долг", "Добыча ×2"]],
				"При долге враги бьют на 25% сильнее до обычной добычи.")
		"debtor_bones":
			return _options("Кости должника", [["Бросок с шансом 50%", "+45 золота"], ["Взять мелочь", "+15 золота"], ["Разбить за кровь", "+25 золота"]],
				"Проигрыш в броске снизит урон и запас здоровья.")
		"lost_purse":
			return _options("Сколько взять", [["Верхние монеты", "+15 золота"], ["Залезть глубже", "+35 золота"], ["Вырвать кошель", "+55 золота"]],
				"За всё, что глубже первых монет, придётся платить кровью.")
		"rattling_bridge":
			return _options("На мосту", [["Перебежать с риском", "+25 золота"], ["Монеты за кровь", "+15 золота"], ["Пройти медленно", "Без риска"]],
				"При перебежке шанс сорваться и потерять здоровье — 50%.")
		"faceless_card":
			rows.append(["Перевернуть карту", "Случай"])
			if not state.get_least_developed_extra_role().is_empty():
				rows.append(["Развитие героя", _gold(15 if state.has_rescue_scar("ranger") else 30)])
			rows.append(["Сжечь карту", "Снять долг" if state.wizard_debt_active else "+20 золота"])
			return _options("Игра с судьбой", rows, "Карта скрывает исход до последнего.")
		"blood_ledger":
			var lesson: bool = not state.get_least_developed_extra_role().is_empty()
			if lesson:
				rows.append(["Развитие героя", _gold(state.get_blood_ledger_gold_price())])
			if not state.get_available_artifact_ids().is_empty():
				rows.append(["Случайная реликвия", "Кровь"])
			elif lesson:
				rows.append(["Развитие героя", "Кровь"])
			if not state.get_last_hero_upgrade_id().is_empty():
				rows.append(["Забыть приём", "+70 золота"])
			return _options("Цена подписи", rows, "Шрам мага снижает цену крови." if state.has_rescue_scar("mage") else "Книгу можно закрыть без потерь.")
		"broken_crown":
			if not state.has_artifact("broken_crown"):
				rows.append(["Надеть за кровь", "+22% урона"])
			rows.append(["Разломать корону", "+40 золота"])
			if not state.get_least_developed_extra_role().is_empty():
				rows.append(["Переплавить осколки", "Развитие"])
			var bonus: bool = rows.back()[1] == "Развитие" and state.has_blood_ledger_knowledge()
			return _options("Осколки короны", rows, "При переплавке книга даст ещё 15 золота." if bonus else "Можно оставить корону на месте.")
		"banner_seamstress":
			return _options("Судьба знамени", [["Бинты · урон", "−0,5"], ["Знамя · урон", "+0,75"]],
				"Бинты повысят запас здоровья, знамя его снизит.")
		"unsent_letters":
			if not state.defiance_order_ready:
				rows.append(["Отправить письмо", _gold(SIEGE.GOLD_COSTS[id])])
			rows.append(["Прочитать письма", "Улика"])
			return _options("Почта гарнизона", rows, "Приказ уже готов к бою." if state.defiance_order_ready else "Отправка подготовит «Неповиновение» на один бой.")
		"borrowed_boots":
			return _options("Выбор обуви", [["Лёгкая пара", _gold(SIEGE.GOLD_COSTS[id])], ["Тяжёлая пара", "Бесплатно"]],
				"Лёгкие сапоги ускоряют, тяжёлые замедляют и дают здоровье.")
		"false_weights":
			return _options("Цена пайка", [["Честный паёк", _gold(SIEGE.GOLD_COSTS[id])], ["Откуп", "+18 золота"]],
				"Честный паёк даёт здоровье и улику, откуп стоит здоровья.")
		"last_signal":
			if state.wizard_debt_active:
				rows.append(["Снять долг", _gold(SIEGE.GOLD_COSTS[id])])
			rows.append(["Забрать чашу", "+22 золота"])
			return _options("Последний сигнал", rows, "Сняв долг, вы потеряете двойную добычу." if state.wizard_debt_active else "Можно оставить дозорного у жаровни.")
	return {}
