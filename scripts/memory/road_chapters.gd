extends RefCounted
## Read-only projection of the four introductions already delivered by the road.
## No archive writes, random draws, save migration or invented missed choices.
const BREAD := preload("res://scripts/event/act2_gart_bread.gd")
const RIVER := preload("res://scripts/event/act2_red_sails_rules.gd")

static func reached(completed: int) -> int:
	return clampi(1 + floori(completed / 4.0), 1, 4)

static func chapters(state: Node, route: RefCounted) -> Array[Dictionary]:
	var pages: Array[Dictionary] = []
	var bread: String = state.get_event_outcome(BREAD.ID)
	var ledger: String = state.get_event_outcome(RIVER.LEDGER)
	var paid := bread == BREAD.FAMILY
	var proof := ledger == RIVER.PROOF
	var cost := RIVER.price(state, RIVER.LEDGER, "check")
	var mill := _page("Золотая жатва", "Хлеб с короной",
		"У мельницы Гарт раздаёт хлеб. Женщина зовёт его по имени. Он замечает мою печать и отрезает ещё ломоть.",
		"У мельницы", "Здесь Гарта знают в лицо")
	if paid:
		mill.text = "Гарт заметил мою печать и отрезал ещё ломоть. Я заплатил за хлеб для женщины и её сына."
		mill.note = "Мельник стал свидетелем"
		mill.fact = "Сверка ведомости обойдётся в %d золотых" % cost
		if proof:
			mill.fact = "Ведомость сверена за %d золотых" % cost
		elif ledger != "" or route.history.size() >= 8:
			mill.fact = "Он показал, какую печать искать"
	elif bread == BREAD.TAKE:
		mill.text = "От жерновов тянуло тёплой мукой. Гарт протянул нам хлеб. Мы разломили буханку и разделили её в отряде."
		mill.note = "Паёк для отряда"
		mill.fact = "Мы взяли хлеб в дорогу"
	elif bread == "leave":
		mill.note = "Мы прошли мимо"
		mill.fact = "Отряд продолжил путь без хлеба"
	pages.append(mill)
	if reached(route.history.size()) == 1:
		return pages
	var river := _page("Красные паруса", "Цена переправы",
		"Прежде у причала грабили лодки. Люди Гарта прогнали грабителей. Теперь рыбак отсчитывает им монеты за каждую сеть.",
		"У речного торга", "Гарт берёт плату даже с рыбаков")
	if proof:
		river.note = "Хлебная ведомость"
		river.text = "Писарь развернул ведомость. Печати на полях выдали, откуда везли зерно. Копию мы забрали с собой."
		river.fact = "Мельник помог со сверкой · %d золотых" % cost if paid else "Сверка печатей · %d золотых" % cost
	elif ledger == RIVER.WAGONS:
		river.note = "Подводы наняты"
		river.fact = "Уехали без копии ведомости"
	elif ledger == "leave":
		river.note = "У писаря"
		river.fact = "Мы оставили ведомость у него"
	pages.append(river)
	if reached(route.history.size()) == 2:
		return pages
	var fair := _page("Вольная ярмарка", "Пустеющие ряды",
		"К вечеру на прилавках остались одни корзины. Семьи торопились уйти до темноты. У заставы Гарт держал обоз вместе с возчиками.",
		"У тракта", "У городских ворот стоит обоз")
	match state.get_event_outcome("act2_carters_in_ditch"):
		"fix":
			fair.note = "Возчики у канавы"
			fair.fact = "Запасное колесо подошло. Подвода на ходу."
		"hire":
			fair.note = "Возчики у канавы"
			fair.fact = "Для зерна наняли другую подводу"
		"pass":
			fair.note = "Мы проехали дальше"
			fair.fact = "Подвода осталась в канаве"
	pages.append(fair)
	if reached(route.history.size()) == 4:
		var status := "Для раздела нужны ведомость и транспорт"
		if route.facts.has("grain_proof"):
			status = "Есть ведомость и транспорт" if route.facts.has("transport") else "Не хватает транспорта"
		elif route.facts.has("transport"):
			status = "Не хватает ведомости"
		pages.append(_page("Городские ворота", "Хозяин дороги",
			"Гарт встал между телегами. Он требует гарантий для деревень. За его спиной молча ждут возчики. Я требую отпустить их.",
			"Раздел зерна", status))
	return pages

static func _page(place: String, title: String, text: String, note: String, fact: String) -> Dictionary:
	return {"place":place,"title":title,"text":text,"note":note,"fact":fact}
