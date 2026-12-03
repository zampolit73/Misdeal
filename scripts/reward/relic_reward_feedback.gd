extends RefCounted
## Read-only offer projections and actual before/after receipts. Never claims, saves
## or changes the run; combat's own stat calculation supplies the numbers.

const STAT_LABELS := {
	"hp": "макс. HP", "damage": "урон", "attack_rate": "атак/с",
	"attack_range": "дальность", "minimum_range": "мин. дистанция",
	"move_speed": "скорость", "splash_radius": "радиус", "splash_damage": "доля сплэша",
}
const ROLE_LABELS := {"knight": "РЫЦАРЬ", "ranger": "СЛЕДОПЫТ", "mage": "МАГ", "*": "ОТРЯД"}
# These are concrete interactions with another held relic, not rarity or a
# predicted combat outcome. An extended blast can also conflict with isolation.
const LINKS := [
	["dead_mans_shield", "shieldbond", "Щит укрепляет рыцаря, а Оборона позволяет прикрывать союзников."],
	["blind_quiver", "watchful_eye", "Колчан увеличивает минимальную дистанцию; глаз поощряет дальние выстрелы."],
	["cracked_focus", "ash_grimoire", "Фокус расширяет взрывы, гримуар дополнительно усиливает первый радиус."],
	["ash_chalice", "ash_grimoire", "Гримуар расширяет первый взрыв, чаша заряжает следующие после убийств."],
	["ash_chalice", "harvest_ring", "Личное убийство мага заряжает чашу и может исцелить его кольцом."],
	["sanguine_whetstone", "mourning_knot", "Ранения усиливают урон; узел уменьшает один удар при низком HP."],
	["iron_rosary", "watch_bell", "Лечение между волнами помогает выполнить порог здоровья чёток."],
	["iron_rosary", "pilgrim_flask", "Дополнительное лечение на привале помогает войти в бой с высоким HP."],
	["usurer_key", "marked_coin", "Метка даёт золото за условия Волшебника; ключ уменьшает цену реликвий."],
]
const CONFLICTS := [
	["eclipse_shard", "cracked_focus", "Более широкий взрыв может захватить вторую цель и отключить бонус затмения."],
	["eclipse_shard", "ash_grimoire", "Расширенный первый взрыв может отключить бонус по одиночной цели."],
	["eclipse_shard", "ash_chalice", "Заряженный широкий взрыв может отключить бонус по одиночной цели."],
	["hermit_medallion", "oath_banner", "Медальон действует в одиночку, знамя требует живого союзника."],
]


static func role_text(item: ArtifactData) -> String:
	if item.effect == "scar_strength":
		return "ПРОТАГОНИСТ"
	if item.effect in ["relic_discount", "rest_bonus"]:
		return "ПОХОД"
	return ROLE_LABELS.get(item.target_role, "ГЕРОЙ")


static func capture(state: Node) -> Dictionary:
	var result := {}
	for role: String in state.party_roles:
		result[role] = state.get_effective_hero_stats(role)
	return result


static func preview(state: Node, id: String) -> Dictionary:
	var item: ArtifactData = state.get_artifact(id)
	if item == null:
		return {}
	var before := capture(state)
	var after := {}
	for role in before:
		after[role] = state.get_effective_hero_stats(role, 0.0, item)
	return _describe(state, item, before, after)


static func acquired(state: Node, id: String, before: Dictionary) -> Dictionary:
	var item: ArtifactData = state.get_artifact(id)
	if item == null:
		return {}
	return _describe(state, item, before, capture(state))


static func _describe(state: Node, item: ArtifactData, before: Dictionary, after: Dictionary) -> Dictionary:
	var rows: Array[Dictionary] = []
	var parts := PackedStringArray()
	for role in before:
		if not after.has(role):
			continue
		var changes := PackedStringArray()
		var direction := 0
		var minimum_changed := false
		for key in STAT_LABELS:
			var old := float(before[role][key])
			var next := float(after[role][key])
			if is_equal_approx(old, next):
				continue
			changes.append("%s %s → %s" % [STAT_LABELS[key], _number(old), _number(next)])
			if key == "minimum_range":
				minimum_changed = true
			else:
				var sign_value := 1 if next > old else -1
				direction = sign_value if direction == 0 else (direction if direction == sign_value else 2)
		if not changes.is_empty():
			if minimum_changed and direction != 0:
				direction = 2
			var line := "%s · %s" % [before[role].unit_name, ", ".join(changes)]
			rows.append({"text": line, "direction": direction})
			parts.append(line)
	var context := _context(state, item)
	var link := _link(state, item, CONFLICTS, true)
	if link.is_empty():
		link = _link(state, item, LINKS, false)
	var headline: String = "СРАБОТАЕТ ПО УСЛОВИЮ" if rows.is_empty() else "ИЗМЕНЕНИЕ ХАРАКТЕРИСТИК"
	if item.target_role != "*" and item.target_role not in state.party_roles:
		headline = "ГЕРОЙ НЕ В ОТРЯДЕ"
	var impact := "\n".join(parts) if not parts.is_empty() else context
	var short_impact := str(rows[0].text) if not rows.is_empty() else context
	if not rows.is_empty():
		var fields := short_impact.split(", ", false)
		if fields.size() > 2:
			short_impact = ", ".join(fields.slice(0, 2)) + " · ещё"
		if rows.size() > 1:
			short_impact += " · и ещё %d гер." % (rows.size() - 1)
	return {"id": item.artifact_id, "title": item.title, "description": item.description,
		"role": role_text(item), "headline": headline, "rows": rows,
		"impact": impact, "short": short_impact, "link": link}


static func tooltip(data: Dictionary) -> String:
	if data.is_empty():
		return ""
	var value: String = "%s · %s\n%s\n%s" % [data.role, data.headline, data.description, data.impact]
	if not data.link.is_empty():
		value += "\n\n%s · %s\n%s" % [data.link.label, data.link.title, data.link.text]
	return value


static func _context(state: Node, item: ArtifactData) -> String:
	if item.target_role != "*" and item.target_role not in state.party_roles:
		return "Эффект доступен только соответствующему герою."
	match item.effect:
		"relic_discount":
			return "Только реликвии торговца VIII." if state.cards_resolved < 8 or (state.cards_resolved == 8 and not state.camp_stop.is_empty()) else "Торговец VIII уже пройден."
		"rest_bonus": return "На привале; не влияет на лечение у торговца."
		"solo_damage": return "Только в одиночном походе."
		"allied_strike": return "Только рядом с живым союзным героем."
		"scar_strength": return "Нет шрамов спасения: бонус пока не действует." if state.rescue_scar_roles.is_empty() else "Зависит от шрамов спасения."
		"wounded_damage", "wounded_guard": return "Срабатывает при низком здоровье героя."
		"hunt_targets": return "Только в Охоте против поддержки и стрелков."
		"cover_allies": return "Только в Обороне у рыцаря рядом с союзниками."
		"first_cast_radius", "opening_damage", "opening_guard": return "Срабатывает в начале каждой волны при условиях реликвии."
		"kill_splash_radius", "first_kill_heal": return "Срабатывает после личного убийства."
		"wave_heal": return "Восстановление между волнами."
		"wizard_purse": return "Золото за Метку или выполненное условие."
		"assault_speed": return "Только при приказе «Натиск»."
		"execution_damage": return "Против целей с низким здоровьем."
		"long_range_damage": return "Только при выстреле с указанной дистанции."
		"elite_damage": return "Против стражей склепа и боссов."
		"isolated_damage": return "Только если взрыв поражает одну цель."
	return "Постоянный эффект; точные условия указаны на реликвии."


static func _link(state: Node, item: ArtifactData, pairs: Array, conflict: bool) -> Dictionary:
	for pair in pairs:
		var other := ""
		if item.artifact_id == pair[0]:
			other = pair[1]
		elif item.artifact_id == pair[1]:
			other = pair[0]
		if other.is_empty() or not state.has_artifact(other):
			continue
		var partner: ArtifactData = state.get_artifact(other)
		if partner == null or (partner.target_role != "*" and partner.target_role not in state.party_roles):
			continue
		if item.target_role != "*" and item.target_role not in state.party_roles:
			continue
		if other == "shieldbond" or item.artifact_id == "shieldbond":
			if not state.party_roles.has("knight") or state.get_party_size() < 2:
				continue
		return {"label": "КОМПРОМИСС" if conflict else "СВЯЗКА", "title": partner.title, "text": pair[2], "conflict": conflict}
	return {}


static func _number(value: float) -> String:
	return str(roundi(value)) if is_equal_approx(value, roundf(value)) else String.num(value, 2).replace(".", ",")
