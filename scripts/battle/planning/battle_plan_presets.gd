extends RefCounted
const IDS := ["custom","assault","defense","hunt","staged"]
const NAMES := ["Свой план","Общий натиск","Удерживать позицию","Охота на поддержку","Прикрытие → охота"]
const DESCRIPTIONS := [
	"Продолжить свой сценарий. Новые герои начинают с одного приказа «Натиск».",
	"Все герои сближаются с ближайшими врагами до конца боя.",
	"Все герои держат свои позиции, атакуют врагов в пределах досягаемости и получают на 30% меньше урона. Если 6 с никого не достать под обстрелом, выходят к врагу.",
	"Герои преследуют целителей, затем стрелков: +15% скорости и +25% урона по ним. По пути бьют тех, до кого дотягиваются.",
	"Редактируемый пример: рыцарь держит позицию, следопыт ищет поддержку, маг меняет тактику после первого попадания.",
]

static func step(tactic: String, priority: String="nearest", condition: String="time", limit: int=4) -> Dictionary:
	return {"tactic":tactic,"priority":priority,"condition":condition,"limit":limit,"target":null}

static func apply(plans: Dictionary, id: String) -> void:
	if id=="custom": return
	for role in plans:
		var orders: Array=[step(id,"support" if id=="hunt" else "nearest")]
		if id=="staged": orders = staged_orders(role)
		plans[role].orders.assign(orders)

static func staged_orders(role: String) -> Array:
	match role:
		"knight": return [step("defense","nearest","time",5),step("hunt","support","personal_kill",8),step("assault")]
		"ranger": return [step("hunt","support","damage_dealt",8),step("defense","weakest","time",3),step("hunt","support")]
		"mage": return [step("assault","support","damage_dealt",6),step("defense")]
	return [step("assault")]
