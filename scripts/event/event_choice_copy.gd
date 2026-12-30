extends RefCounted
## Separates authored event copy from the button skin. The scene supplies live prices and gates.

# Explicit reward metadata, never inferred from localized text.
static func reward_gold(button: Button, amount: int) -> void:
	var reward := "+%d золота" % amount
	button.set_meta("event_reward", reward)
	button.set_meta("event_reward_kind", "gold")
	button.text += "\n\n" + reward


static func recruitment(button: Button, role: String, scar: bool) -> void:
	var preview := RunState.recruitment_preview(role, scar)
	if preview.is_empty():
		return
	if scar:
		preview += "\n" + RunState.get_rescue_scar_title(role).left(1) + RunState.get_rescue_scar_title(role).substr(1).to_lower()
	button.set_meta("event_body", preview)
	button.set_meta("event_outcome", preview)


static func gold(button: Button, price: int) -> void:
	button.set_meta("event_cost", "−%d золота" % price)
	button.set_meta("event_kind", "МОНЕТА")
	if button.disabled and not button.has_meta("event_restriction"):
		restrict(button, "Недостаточно золота")


## A possible curse is never the price of pressing the button. The compact
## print and the inspection panel use the same projected, capped HP values.
static func wager(button: Button, prize: int, hp_delta: float, damage_delta := 0.0) -> void:
	var changes := RunState.preview_max_hp_changes(hp_delta)
	var rows := PackedStringArray()
	var losses := PackedStringArray()
	for role in changes:
		var before: float = changes[role].before
		var after: float = changes[role].after
		var name_text: String = RunState.get_hero_unit_data(role).unit_name
		rows.append("%s  %s → %s" % [name_text, _hp_number(before), _hp_number(after)])
		losses.append(_hp_number(before - after))
	var hp_text := "Макс. HP по героям"
	if not losses.is_empty() and losses.count(losses[0]) == losses.size():
		hp_text = "Макс. HP без потерь" if losses[0] == "0" else "−%s макс. HP" % losses[0]
		if losses.size() > 1 and losses[0] != "0":
			hp_text += " каждому"
	var curse := damage_delta < 0.0
	var odds := "50%% · +%d золота\n50%% · %s" % [prize, "Проклятие" if curse else "Срыв"]
	var body := odds + "\n" + hp_text
	var detail := odds
	if curse:
		var damage := "−%s к базовому урону" % _hp_number(absf(damage_delta))
		body += "\n" + damage
		detail += " до конца забега\n%s каждого героя" % damage
	detail += ("\nМакс. HP при проклятии\n" if curse else "\nМакс. HP при срыве\n") + "\n".join(rows)
	button.set_meta("event_body", body)
	button.set_meta("event_outcome", detail)
	button.set_meta("event_kind", "РИСК")


## Collapse only like stats, never the heroes. The receipt is built from the
## two real snapshots, even when a floor prevents part of the curse.
static func wager_receipt(before: Dictionary, after: Dictionary, include_damage: bool) -> String:
	var lines := PackedStringArray()
	var stats := ["hp", "damage"] if include_damage else ["hp"]
	for stat in stats:
		var heroes := PackedStringArray()
		for role in after:
			if not before.has(role):
				continue
			heroes.append("%s %s → %s" % [after[role].unit_name, _hp_number(before[role][stat]), _hp_number(after[role][stat])])
		if not heroes.is_empty():
			lines.append(("Макс. HP" if stat == "hp" else "Урон") + "    " + "    ·    ".join(heroes))
	return "\n".join(lines)


## Do not expose an unscaled party bonus as the player's HP loss.
## If a random relic follows, the numbers describe the price BEFORE that reward.
static func max_hp(button: Button, raw_delta: float, upgrade_id: String = "", before_random_reward: bool = false, keep_cost: bool = false) -> void:
	if button.disabled:
		return
	var changes: Dictionary = RunState.preview_max_hp_changes(raw_delta, upgrade_id)
	var rows := PackedStringArray()
	var common_delta := 0.0
	var same := true
	var any_loss := false
	var any_gain := false
	for role in changes:
		var before: float = changes[role].before
		var after: float = changes[role].after
		var delta := after - before
		any_loss = any_loss or delta < -0.001
		any_gain = any_gain or delta > 0.001
		if rows.is_empty():
			common_delta = delta
		elif not is_equal_approx(delta, common_delta):
			same = false
		var role_name: String = {"knight": "Рыцарь", "ranger": "Следопыт", "mage": "Маг"}.get(role, role)
		rows.append("%s: %s → %s" % [role_name, _hp_number(before), _hp_number(after)])
	button.set_meta("event_hp_projection", "\n".join(rows))
	button.set_meta("event_hp_loss", any_loss)
	button.set_meta("event_hp_gain_only", any_gain and not any_loss and not keep_cost)
	var price := "Макс. HP по героям"
	if before_random_reward:
		price = "Макс. HP до реликвии"
	elif same:
		if is_zero_approx(common_delta):
			price = "Макс. HP без изменений"
		else:
			var sign := "−" if common_delta < 0.0 else "+"
			price = "%s%s макс. HP" % [sign, _hp_number(absf(common_delta))]
			if rows.size() > 1:
				price += "/герой"
	var parts := button.text.split("\n\n", true, 1)
	var detail := String(button.get_meta("event_outcome", parts[1] if parts.size() > 1 else ""))
	if not upgrade_id.is_empty():
		var upgrade := RunState.get_hero_upgrade(upgrade_id)
		if upgrade != null and not is_zero_approx(upgrade.hp_bonus):
			# HP is already included in the exact before/after rows. Keep only
			# the other effects, rather than showing a contradictory raw HP bonus.
			var effects := PackedStringArray()
			if not is_equal_approx(upgrade.damage_multiplier, 1.0):
				effects.append("Урон ×%s" % _hp_number(upgrade.damage_multiplier))
			if not is_equal_approx(upgrade.attack_interval_multiplier, 1.0):
				effects.append("Интервал атак ×%s" % _hp_number(upgrade.attack_interval_multiplier))
			if not is_equal_approx(upgrade.move_speed_multiplier, 1.0):
				effects.append("Скорость ×%s" % _hp_number(upgrade.move_speed_multiplier))
			if not is_zero_approx(upgrade.minimum_range_bonus):
				effects.append("Дистанция отступления %+d" % int(upgrade.minimum_range_bonus))
			var effects_text := ", ".join(effects)
			if detail.contains(upgrade.description):
				detail = detail.replace(upgrade.description, effects_text)
			elif not effects_text.is_empty():
				detail += "\n" + effects_text
	if not keep_cost:
		button.set_meta("event_cost", price)
		button.set_meta("event_kind", "КРОВЬ")
	else:
		rows.insert(0, price + ":")
	button.set_meta("event_outcome", ("\n".join(rows) + "\n" + detail).strip_edges())


static func _hp_number(value: float) -> String:
	if is_equal_approx(value, roundf(value)):
		return str(roundi(value))
	return String.num(value, 2).replace(".", ",")


static func restrict(button: Button, reason: String) -> void:
	button.set_meta("event_restriction", reason)


static func prepare(button: Button) -> void:
	var sections := button.text.split("\n\n", true, 1)
	var action := sections[0]
	var detail := String(button.get_meta("event_outcome", sections[1] if sections.size() > 1 else ""))
	var reason := String(button.get_meta("event_restriction", ""))
	if button.disabled and not reason.is_empty():
		detail = detail.replace(reason, "").strip_edges()
	if button.has_meta("event_cost") and action.contains(" — "):
		var tail := action.get_slice(" — ", 1)
		if tail.is_valid_int():
			action = action.get_slice(" — ", 0)

	# Existing authored copy describes up-front HP prices in either word order.
	# Chance outcomes (e.g. «50%: −20 здоровья») stay in the consequences.
	if not button.has_meta("event_cost"):
		var price := RegEx.create_from_string("(?m)(?:^|(?<= • ))(?:[-−]\\d+ (?:макс\\. HP|здоровья)(?: отряд[ау]| каждому герою)?|Здоровье отряда [-−]\\d+)")
		var found := price.search(detail)
		if found != null:
			button.set_meta("event_cost", found.get_string().replace("-", "−"))
			button.set_meta("event_kind", "КРОВЬ")
			var remaining := detail.substr(found.get_end()).trim_prefix(".").trim_prefix(", но ").strip_edges()
			var preceding := detail.left(found.get_start()).trim_suffix(" • ").strip_edges()
			detail = (preceding + "\n" + remaining).strip_edges()

	if not button.has_meta("event_kind"):
		var kind := "ВЫБОР"
		if detail.begins_with("50%") or detail.begins_with("Исход неизвестен"):
			kind = "РИСК"
		elif action.begins_with("НЕ ") or action.begins_with("ОСТАВИТЬ") or action.begins_with("ОТОЙТИ") or action == "ОТКАЗАТЬ":
			kind = "ОТКАЗ"
		elif button.has_meta("choice_role"):
			kind = "РАЗВИТИЕ"
		button.set_meta("event_kind", kind)
	button.set_meta("event_action", action)
	button.set_meta("event_outcome", detail.replace("\n\n", "\n"))
