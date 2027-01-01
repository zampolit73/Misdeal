extends RefCounted
## Read-only quotes for the IV/XII relief. All writes still go through CampStopPanel.
const STOPS := preload("res://scripts/core/run_camp_stops.gd")
const BUILD := preload("res://scripts/ui/run_build_feedback.gd")
const STATS := {"hp":"Макс. HP", "damage":"Урон", "attack_rate":"Атак/с", "attack_range":"Дальность", "minimum_range":"Мин. дистанция", "move_speed":"Скорость", "splash_radius":"Радиус", "splash_damage":"Урон рядом"}


static func number(value: float, percent := false) -> String:
	return "%d%%" % roundi(value*100.) if percent else BUILD.format_value(value)


static func quote() -> Dictionary:
	var result := {
		"status": "Золото  %d     ·     Отряд  %d/3" % [RunState.gold, RunState.get_party_size()],
		"build": "Развитие  %d    ·    Доп.  %s    ·    Реликвии  %d" % [RunState.hero_upgrade_ids.size(), RunState.get_extra_upgrade_progress_text(), RunState.artifact_ids.size()],
		"night": RunState.camp_stop.slot == 12, "fraction": roundi(100.*STOPS.rest_fraction(RunState)),
		"rest":[], "training":[], "trainee": 0, "rite": STOPS.restriction(RunState, "rite"), "relic":"", "effect":"", "cost":""
	}
	var selected := RunState.get_least_developed_extra_role()
	for role: String in RunState.party_roles:
		var hero := RunState.get_hero_unit_data(role).unit_name
		var cap := RunState.get_hero_max_hp(role)
		var now := RunState.get_hero_current_hp(role)
		var then := minf(cap, now+cap*STOPS.rest_fraction(RunState))
		result.rest.append([hero, number(now), number(then), number(cap)])
		var id := RunState.get_next_extra_hero_upgrade_id(role)
		if id.is_empty():
			continue
		if role == selected:
			result.trainee = result.training.size()
		var skill := RunState.get_hero_upgrade(id)
		var before := RunState.get_effective_hero_stats(role)
		var after := RunState.get_effective_hero_stats(role, 0., null, skill)
		var effects := []
		for field: String in STATS:
			var origin: float = before[field]
			var end: float = after[field]
			if is_equal_approx(origin, end):
				continue
			var positive := end < origin if field == "minimum_range" else end > origin
			effects.append([STATS[field], number(origin, field == "splash_damage"), number(end, field == "splash_damage"), positive])
		result.training.append({"hero": hero, "role": role, "title": skill.title, "details": skill.description, "rows": effects})
	if not RunState.camp_stop.stock.is_empty():
		var item := RunState.get_artifact(String(RunState.camp_stop.stock[0]).get_slice("/", 1))
		var role := RunState.protagonist_role
		var hp := RunState.get_hero_current_hp(role)
		var price := STOPS.rite_cost(RunState)
		if not result.rite.is_empty():
			result.rite = "%s  ·  %s HP  ·  %s" % [RunState.get_hero_unit_data(role).unit_name, number(hp), result.rite]
		result.relic = item.title
		result.effect = item.description
		result.cost = "%s   %s → %s HP   (−%d)" % [RunState.get_hero_unit_data(role).unit_name, number(hp), number(hp-price), int(price)]
	return result
