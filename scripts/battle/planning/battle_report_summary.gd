extends RefCounted
## Read the executor's original order of events. Timestamps restart every wave.
const PLAN := preload("res://scripts/battle/planning/hero_battle_plan.gd")


static func seconds(value: float) -> String:
	return ("%.1f" % value).replace(".", ",").trim_suffix(",0") + " с"


static func reason(event: Dictionary) -> String:
	var key := str(event.reason)
	if key == "timeout":
		return "Истёк лимит"
	if key == "time":
		return "Время вышло"
	var index := PLAN.CONDITIONS.find(key)
	return PLAN.CONDITION_NAMES[index] if index >= 0 else "Смена приказа"


static func _stamp(event: Dictionary, multiple: bool) -> String:
	var prefix := "Волна %d · " % int(event.wave) if multiple else ""
	return prefix + seconds(event.time)


static func _tactic(event: Dictionary) -> String:
	return str(event.order).get_slice(" / ", 0)


static func _destination(target: String) -> String:
	return "Без цели" if target == "—" else "Цель — " + target


static func highlight(log: Array, multiple: bool, health: Dictionary) -> Array[String]:
	# Show the last transition of the final wave. Its first observed target
	# may differ from both the assignment and the target at battle end.
	var order := ""
	var change := ""
	var target := ""
	var wave := 0
	for event: Dictionary in log:
		if event.kind == "result":
			continue
		if event.wave != wave:
			wave = event.wave
			order = ""
			change = ""
			target = ""
		match event.kind:
			"death":
				var note := "До конца боя в сражении не участвовал."
				if not health.is_empty() and health.hp > 0:
					note = "Вернулся в строй с %d%% здоровья." % roundi(100.0 * health.hp / health.cap)
				return [_stamp(event, multiple) + " · Выбыл из боя", note]
			"start":
				order = _tactic(event)
				target = ""
			"target":
				if target.is_empty():
					target = str(event.actual)
			"end":
				change = "%s · %s · %s (%s)" % [_stamp(event, multiple), order, reason(event), seconds(event.elapsed)]
	if order.is_empty():
		return ["Нет записей о приказах", ""]
	if change.is_empty():
		var prefix := "Волна %d · " % wave if multiple else ""
		return [prefix + order + " · Без смены приказа", "В начале: " + _destination(target) if not target.is_empty() else ""]
	return [change, order + " · " + _destination(target) if not target.is_empty() else order]
