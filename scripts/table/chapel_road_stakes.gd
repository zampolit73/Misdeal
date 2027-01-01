extends RefCounted
## Hover never chooses a card or changes the live route, even during Shift comparison.
const ROAD := preload("res://scripts/core/act2_southern_road_run.gd")
const RIVER := preload("res://scripts/event/act2_red_sails_rules.gd")

# Only shorten long choice labels. Prices, discounts and gear come from options().
const SHORT := {
	"Выкупить зерно для посева": "Выкупить семена",
	"Оставить железо дорожным мастерам": "Оставить железо",
	"Помочь с перевозкой раненого": "Довезти раненого",
	"Помочь запустить жернов": "Запустить жернов",
	"Пустить в дело железо кузнеца": "Принести железо",
	"Купить паёк и продолжить": "Купить паёк",
	"Выкупить долю для возчиков": "Доля для возчиков",
	"Переписать список поборов": "Переписать поборы",
	"Поставить запасное колесо": "Заменить колесо",
	"Провести их дорогой беглецов": "Вывести тайной тропой",
	"Показать запись о поборах": "Показать книгу",
	"Показать список должников": "Показать список",
	"Заплатить за проводника": "Нанять проводника",
	"Вывезти раненых возчиков": "Вывезти возчиков",
	"Вывезти свидетелей поборов": "Вывезти свидетелей",
	"Оплатить недостающий настил": "Оплатить настил",
	"Позвать дорожную бригаду": "Позвать бригаду",
	"Спросить о сухом проходе": "Узнать обход",
	"Нанять подводы для раненых": "Подводы для раненых",
}

static func describe(host: Control, id: String) -> Dictionary:
	var route: ROAD = host.get("route")
	var state: Node = host.get("state")
	for card: Dictionary in route.offered:
		if card.id == id:
			if card.has("fight"):
				return _fight(route, state, card)
			return _event(route, state, card)
	return {}

static func _fight(route: ROAD, state: Node, card: Dictionary) -> Dictionary:
	var heal := "+%d%%" % roundi(route.victory_heal_fraction(state, card) * 100.0)
	if card.id == ROAD.BOSS_ID:
		return {"heading": "После победы", "rows": [
			["Здоровье отряда", heal], ["Судьба зерна", "Ваш выбор"]
		], "risk": "Две волны"}

	# The inherited wager doubles the gross payout before the road debt is paid.
	var gross := int(card.fight.reward) * int(state.get_reward_multiplier())
	var paid := mini(route.debt, gross)
	var awards := [["gold", "%d золота" % (gross - paid)], [heal, "Здоровье"]]
	var info := {"heading": "За победу", "awards": awards}
	if paid > 0:
		info.heading = "За победу · %d в счёт долга" % paid
	# The market is a native encounter. Its wave lives outside the road's pattern.
	if card.id == RIVER.MARKET or not String(card.fight.get("wave", "")).is_empty():
		info.risk = "Две волны"
	if card.id == RIVER.MARKET:
		info.copy = "Щитоносец и арбалетчик, затем ещё один стрелок."
	return info

static func _event(route: ROAD, state: Node, card: Dictionary) -> Dictionary:
	# options() reads the active card. Bind only the inputs it needs to a private
	# view so the original deal, active card, flags and generator stay untouched.
	var preview := ROAD.new()
	preview.active = card
	preview.facts = route.facts
	preview.road_favors_enabled = route.road_favors_enabled
	preview.market_build_choices_enabled = route.market_build_choices_enabled
	var rows := []
	var info := {"heading": "На выбор", "rows": rows}
	for option: Dictionary in preview.options(state):
		if option.id in ["leave", "pass"]:
			continue
		var name: String = SHORT.get(option.label, option.label)
		var gold := int(option.get("gold", 0))
		if option.has("debt"):
			name = "Взять на колесо"
			info.copy = "За монеты на колесе волшебник удержит %d золота из наград." % int(option.debt)
		var price := _restriction(state, option, gold)
		if price.is_empty():
			if state.gold + gold < 0:
				info.risk = "Мало золота"
			price = "Без платы" if gold == 0 else "%d золота" % absi(gold)
			if gold > 0:
				price = "+" + price
		rows.append([name, price])
	if card.id == RIVER.LEDGER:
		info.heading = "Услуги на дороге"
		info.copy = "Можно уйти без сделки."
	return info

static func _restriction(state: Node, option: Dictionary, gold: int) -> String:
	if option.enabled:
		return ""
	if option.has("owned_service"):
		return "Уже есть" if option.owned_service != "evacuation" else "Не нужно"
	if option.id == "treat" and not RIVER.needs_treatment(state):
		return "Не нужно"
	if option.has("relic") and state.has_artifact(option.relic):
		return "Уже есть"
	return "Недоступно" if state.gold + gold >= 0 else ""
