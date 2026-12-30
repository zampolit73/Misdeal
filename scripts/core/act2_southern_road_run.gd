extends RefCounted
## Act II progression for the playable F6 route. RunState remains the source
## for the actual party, health, gold, artifacts and event outcomes.

const CATALOG := preload("res://resources/act2/southern_road_deck.json")
const RIVER := preload("res://scripts/event/act2_red_sails_rules.gd")
const GART_BREAD := preload("res://scripts/event/act2_gart_bread.gd")
const BOSS_ID := "act2_gart_xiii"
const ACT_LENGTH := 12
const CONSECUTIVE_HEAL_FRACTION := 0.05
# Base stats of the second-wave shooter, before party scaling.
const HORN_HP_PENALTY := 20
const HORN_DAMAGE_PENALTY := 2
# Bounded candidate: existing early choices affect later purchases.
# No new option, flag, asset, save field, ending or combat modifier.
const ROAD_FAVORS := {
	"act2_salt_for_flour": {"food": ["mill_repaired", 3, "Восстановленная мельница: скидка на муку."]},
	"act2_carters_in_ditch": {"hire": ["carter_helped", 4, "Возчики помнят помощь: скидка на подводу."]},
	"act2_last_lodging": {"rest": ["shelter_open", 3, "Семьи помнят укрытие: скидка на ночлег."]},
}
var road_favors_enabled := false
var market_build_choices_enabled := false
# The existing narrative flags are also the journal's factual vocabulary.
# Text only: no new conditions, rewards, outcomes or save fields.
const FIGHT_FACT_COPY := {
	"road_cleared": "Перекрёсток открыт",
	"village_rations": "Деревенский паёк возвращён",
	"mill_recovered_sacks": "Мешки у мельницы отбиты",
	"quiet_road": "Сигнал дозорного сорван",
	"grain_kept": "Зерно у обоза сохранено",
	"grain_reserved": "Запас зерна в амбаре сохранён",
	"horn_stopped": "Сигнал сорван, резерв ослаблен",
	"genuine_seal": "Подлинная печать у отряда",
}
const MISSED_FACT_COPY := {
	"village_rations": "Паёк не удалось вернуть",
	"quiet_road": "Сигнал не удалось сорвать",
	"grain_kept": "Носильщик не перехвачен вовремя",
	"horn_stopped": "Сигнал не удалось сорвать",
}
const BOSS := {
	"id": BOSS_ID, "number": 13, "tier": 2, "title": "Гарт, хозяин Южной дороги",
	"art_path": "res://assets/pixel/act2_southern_road/cards/act2_gart_xiii.webp",
	"description": "Гарт удерживает возчиков и обоз у городских ворот. Разбейте заслон и освободите дорогу.",
	"fight": {"pattern": "sc", "wave": "gc", "formation": 1, "reward": 0},
}

var rng := RandomNumberGenerator.new()
var remaining: Array = []
var offered: Array[Dictionary] = []
var history: Array[Dictionary] = []
var active: Dictionary = {}
var facts: Dictionary = {}
var debt := 0
var defeated := false
var boss_won := false
var ending := ""

func setup(route_seed: int) -> void:
	rng.seed = route_seed
	remaining = CATALOG.data.duplicate()
	offered.clear()
	history.clear()
	active = {}
	facts.clear()
	debt = 0
	defeated = false
	boss_won = false
	ending = ""

func deal() -> Array[Dictionary]:
	if defeated or boss_won or not active.is_empty():
		return []
	if not offered.is_empty():
		return offered.duplicate()
	if history.size() == ACT_LENGTH:
		offered.append(BOSS)
		return offered.duplicate()
	var tier := history.size() / 4
	var events: Array[Dictionary] = []
	var combats: Array[Dictionary] = []
	for card in remaining:
		if int(card.tier) == tier:
			if card.has("fight"):
				combats.append(card)
			else:
				events.append(card)
	match history.size() % 4:
		0:
			_draw(events)
			_draw(events)
		1:
			_draw(combats)
			_draw(combats)
		_:
			_draw(events)
			_draw(combats)
			if rng.randi_range(0, 1) == 1:
				offered.reverse()
	return offered.duplicate()

func _draw(pool: Array[Dictionary]) -> void:
	var index := rng.randi_range(0, pool.size() - 1)
	offered.append(pool.pop_at(index))

func choose(card_id: String) -> bool:
	if defeated or boss_won or not active.is_empty():
		return false
	for candidate in offered:
		if candidate.id == card_id:
			active = candidate
			break
	if active.is_empty():
		return false
	for candidate in offered:
		remaining.erase(candidate)
	offered.clear()
	return true

# Only the mixed offers in slots 3 and 4 of a chapter can chain fights.
# The last completed card survives Continue and paid retries unchanged.
func victory_heal_fraction(state: Node, card: Dictionary) -> float:
	if card.has("fight") and card.id != BOSS_ID and history.size() % 4 >= 2:
		var previous_id: String = history.back().id
		for previous: Dictionary in CATALOG.data:
			if previous.id == previous_id:
				if previous.has("fight"):
					return CONSECUTIVE_HEAL_FRACTION
				break
	return state.VICTORY_HEAL_FRACTION

# Campaign and optional F6 consequence: a previously silenced watchtower delays the next alarm.
# Return an encounter-local copy; never mutate the catalog or persisted active card.
func alerted_patrol(id: String) -> bool:
	if not road_favors_enabled or facts.has("quiet_road"): return false
	if id not in ["act2_false_pass", "act2_two_captains_yard"]: return false
	for entry in history:
		if entry.id == "act2_watchtower_whistle": return true
	return false

func combat_card() -> Dictionary:
	if alerted_patrol(active.get("id","")):
		var alerted := active.duplicate(true)
		alerted.alerted = true
		alerted.planning_hint = "Тревога с вышки · стрелки бьют сильнее"
		alerted.planning_hint_detail = "Свисток с вышки предупредил патруль. Базовый урон арбалетчиков вырос с 14 до 16."
		return alerted
	if active.get("id","") == BOSS_ID and road_favors_enabled and facts.has("horn_stopped") and not facts.has("deserters_left"):
		var gart := active.duplicate(true)
		gart.late_escort = true
		return gart
	if not road_favors_enabled or active.get("id", "") != "act2_signal_horn" or not facts.has("quiet_road"):
		return active
	var card := active.duplicate(true)
	card.fight.time = int(card.fight.time) + 2
	var consequence := "Дозор с вышки сорван: на перехват сигнальщика на 2 сек. больше."
	card.description += "\n" + consequence
	card.planning_hint = "Перехват сигнальщика: %d сек. вместо 8." % int(card.fight.time)
	card.planning_hint_detail = consequence
	return card

func options(state: Node) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for option in _authored_options(state):
		var entry: Dictionary = option.duplicate()
		_apply_road_favor(entry)
		if road_favors_enabled and active.id == "act2_no_banners_fire" and entry.id == "escort" and state.party_roles == ["mage"]:
			entry.choice_preview = "Маг останется с Гартом один на один во второй волне. Беглецы уведут стрелка."
		var service: String = entry.get("unique_service", "")
		if not service.is_empty() and facts.has(service):
			entry.owned_service = service
		if active.id == "act2_gart_last_offer" and entry.id == "evacuate":
			if facts.has("transport") and facts.has("carters_safe"):
				entry.owned_service = "evacuation"
				entry.choice_preview = "Раненые в безопасности. Подводы у отряда."
			elif facts.has("transport"):
				entry.label = "Оплатить вывоз раненых"
				entry.choice_preview = "Транспорт уже есть. Возчики отвезут раненых в безопасное место."
				entry.result_copy = "Раненые вывезены"
			elif facts.has("carters_safe"):
				entry.label = "Нанять подводы"
				entry.choice_preview = "Раненые в безопасности. Отряд получит транспорт."
				entry.result_copy = "Подводы наняты"
		entry.enabled = not entry.has("owned_service") and _available(state, entry)
		if active.id == RIVER.LEDGER or active.id == RIVER.HEALER:
			entry.gold = -RIVER.price(state, active.id, entry.id)
			if entry.id == "treat":
				entry.heal = RIVER.TREATMENT
		elif active.id == GART_BREAD.ID:
			match entry.id:
				GART_BREAD.TAKE: entry.heal = GART_BREAD.RATION_HP
				GART_BREAD.FAMILY: entry.gold = -GART_BREAD.FAMILY_GOLD
		result.append(entry)
	return result

# Campaign market: preserve the food/pass options, price and authored market.
# Two mutually exclusive protective approaches; never offer an owned relic.
func _authored_options(state: Node) -> Array:
	var original: Array = active.get("options", [])
	if not market_build_choices_enabled or active.get("id", "") != "act2_salt_for_flour":
		return original
	var result: Array = []
	for option: Dictionary in original:
		if option.id != "gear":
			result.append(option)
			continue
		var ids: Array[String] = []
		if state.get_party_size() > 1 and "knight" in state.party_roles and not state.has_artifact("shieldbond"):
			ids.append("shieldbond")
		for id: String in ["mourning_knot", "iron_rosary"]:
			if not state.has_artifact(id) and ids.size() < 2:
				ids.append(id)
		# No eligible unowned gear: leave the food and pass choices only.
		for i in ids.size():
			var relic: ArtifactData = state.get_artifact(ids[i])
			if relic == null:
				continue
			var entry := option.duplicate()
			entry.id = "gear" if i == 0 else "gear_alt"
			entry.relic = ids[i]
			entry.label = "Купить " + relic.title.to_lower()
			entry.choice_preview = "Защитное снаряжение с речного рынка."
			result.append(entry)
	return result

func _apply_road_favor(entry: Dictionary) -> void:
	if not road_favors_enabled:
		return
	var choices: Dictionary = ROAD_FAVORS.get(active.id, {})
	var favor: Array = choices.get(entry.id, [])
	if favor.is_empty() or not facts.has(favor[0]):
		return
	var original := int(entry.get("gold", 0))
	if original >= 0:
		return
	entry.gold = mini(0, original + int(favor[1]))
	entry.road_favor = favor[2]
	entry.road_saving = entry.gold - original

func _available(state: Node, option: Dictionary) -> bool:
	match active.id:
		RIVER.LEDGER, RIVER.HEALER:
			return RIVER.available(state, active.id, option.id)
		GART_BREAD.ID:
			return GART_BREAD.available(state, option.id) or option.id == "leave"
	if state.gold + int(option.get("gold", 0)) < 0:
		return false
	if option.has("relic") and (state.has_artifact(option.relic) or state.get_artifact(option.relic) == null):
		return false
	for flag in option.get("requires", []):
		if not facts.has(flag):
			return false
	return true

func resolve_event(state: Node, option_id: String) -> String:
	for option in options(state):
		if option.id != option_id or not option.enabled:
			continue
		var title: String = option.get("result_copy", option.label)
		var original_gold: int = state.gold
		var original_debt := debt
		var healed := 0.0
		match active.id:
			GART_BREAD.ID:
				if option_id == "leave":
					state.set_event_outcome(active.id, option_id)
				else:
					var result := GART_BREAD.resolve(state, option_id)
					if result.is_empty():
						return ""
					for amount in result.healed.values():
						healed += float(amount)
			RIVER.LEDGER, RIVER.HEALER:
				var result := RIVER.resolve(state, active.id, option_id)
				if result.is_empty():
					return ""
				match result.outcome:
					RIVER.PROOF:
						facts["grain_proof"] = true
					RIVER.WAGONS:
						facts["transport"] = true
					"infirmary_supplied":
						facts["infirmary_supplied"] = true
				for amount in result.healed.values():
					healed += float(amount)
			_:
				if option.has("relic") and not state.add_artifact(option.relic):
					return ""
				state.gold += int(option.get("gold", 0))
				debt += int(option.get("debt", 0))
				for role in state.party_roles:
					if option.has("heal"):
						healed += state.change_hero_hp(role, float(option.heal))
				for flag in option.get("flags", []):
					facts[flag] = true
				state.set_event_outcome(active.id, "gear" if active.id == "act2_salt_for_flour" and option_id == "gear_alt" else option_id)
		var gold_delta: int = state.gold - original_gold
		var summary := title
		if option.has("road_favor"):
			summary += " · " + String(option.road_favor)
		if gold_delta != 0:
			summary += " · %+d золота" % gold_delta
		if healed > 0.0:
			summary += " · +%s HP отряду" % String.num(healed, 1)
		if debt > original_debt:
			summary += " · долг +%d" % (debt - original_debt)
		if option.has("relic"):
			var relic := state.get_artifact(option.relic) as ArtifactData
			if relic != null:
				summary += " · " + relic.title
		_complete(summary)
		return summary
	return ""

func resolve_fight(state: Node, won: bool, objective: bool) -> String:
	if not active.has("fight"):
		return ""
	if not won:
		defeated = true
		active = {}
		return "Отряд потерпел поражение."
	if active.id == BOSS_ID:
		boss_won = true
		state.set_event_outcome(BOSS_ID, "carters_freed")
		active = {}
		return "Гарт разбит. Возчики свободны."
	var fight: Dictionary = active.fight
	# An outstanding Act I wizard wager is a different contract from the
	# road's numeric debt. Keep its danger/multiplier until the first paid win.
	var gross := int(fight.reward) * int(state.get_reward_multiplier())
	var inherited_debt: bool = state.wizard_debt_active and gross > 0
	if inherited_debt:
		state.clear_wizard_debt()
	var repayment := mini(debt, gross)
	debt -= repayment
	state.gold += gross - repayment
	var outcome := "victory"
	var summary := "Победа · +%d золота" % (gross - repayment)
	if repayment > 0:
		summary += " · %d в счёт долга" % repayment
	if inherited_debt:
		summary += " · долг I акта закрыт"
	if fight.has("flag") and (not fight.has("target") or objective):
		facts[fight.flag] = true
		outcome = fight.flag
		summary += " · " + String(FIGHT_FACT_COPY.get(fight.flag, "Цель выполнена" if fight.has("target") else "Результат записан"))
	elif fight.has("target") and MISSED_FACT_COPY.has(fight.get("flag", "")):
		summary += " · " + String(MISSED_FACT_COPY[fight.flag])
	if road_favors_enabled and active.id == "act2_watchtower_whistle":
		summary += " · +2 с у рога" if objective else " · у пропуска и во дворе стрелки бьют сильнее"
	if road_favors_enabled and outcome == "horn_stopped" and not facts.has("deserters_left"):
		summary += " · стрелок Гарта ослаблен"
	if active.id == RIVER.RECEIPT:
		outcome = "book_recovered" if objective else "book_lost"
		if objective:
			facts["toll_book"] = true
		summary += " · " + ("Книга поборов у отряда" if objective else "Книгу увезли")
	state.set_event_outcome(active.id, outcome)
	_complete(summary)
	return summary

func _complete(summary: String) -> void:
	history.append({"id": active.id, "title": active.title, "result": summary})
	active = {}

func finish(state: Node, choice: String) -> bool:
	if not boss_won or not ending.is_empty():
		return false
	if choice == "divide" and not (facts.has("grain_proof") and facts.has("transport")):
		return false
	if choice not in ["city", "villages", "divide"]:
		return false
	ending = choice
	state.set_event_outcome("act2_gate_grain", choice)
	return true
