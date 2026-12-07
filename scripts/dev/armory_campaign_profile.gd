extends RefCounted
## Explicit F6-only persistent test profile. The registered control ID is used
## by the unchanged save schema; its candidate card/arena exist only here.
const SAVE := preload("res://scripts/core/run_save_service.gd")
const MEMORY := preload("res://scripts/memory/memory_profile.gd")
const ARCHIVE := preload("res://scripts/core/wizard_archive.gd")
const CARD_ID := "bone_swarm"
const CARD_PATH := "res://resources/cards/qa_combat_diversity/armory_trial.tres"
const ENCOUNTER_PATH := "res://resources/encounters/bone_swarm.tres"
const HISTORY := ["lost_purse", "bone_patrol", "candle_seller"]
const DIRECTORY := "user://qa_hub/armory_campaign_v1/slot_"
var slot := 0
var registered := false
var save: RefCounted
var memory: RefCounted
var archive: RefCounted
var card: RunCardData
var art: Texture2D
var error := ""

func folder() -> String:
	return ("user://qa_hub/armory_registered_v1/slot_" if registered else DIRECTORY) + str(slot)

func owns_profile() -> bool:
	return OS.is_debug_build() and slot in [3,4] and save != null and memory != null and archive != null and SAVE.shared == save and MEMORY.shared == memory and ARCHIVE.shared == archive and save.path == folder()+"/current_run.json" and memory.path == folder()+"/memory_glass.json" and archive.path == folder()+"/wizard_archive.json"

func matches_battle(state: Node) -> bool:
	return not registered and owns_profile() and state.cards_resolved + 1 == slot and state.active_card_id == CARD_ID and state.selected_encounter_path == ENCOUNTER_PATH

func prepare(state: Node, entry: Dictionary, options: Dictionary) -> bool:
	slot = int(entry.get("armory_campaign_slot",0))
	registered = bool(entry.get("armory_registered",false))
	if not OS.is_debug_build() or slot not in [3,4] or (registered and slot != 3):
		error = "Этот маршрут доступен только в отладочном QA Hub."
		return false
	card = load("res://resources/cards/cursed_armory.tres" if registered else CARD_PATH) as RunCardData
	art = load(card.art_path) as Texture2D if card != null else null
	if card == null or card.card_id != ("cursed_armory" if registered else CARD_ID) or card.target_path != ("res://resources/encounters/cursed_armory.tres" if registered else ENCOUNTER_PATH) or art == null:
		error = "Не удалось открыть контрольную карту Оружейной."
		return false
	if DirAccess.make_dir_recursive_absolute(folder()) != OK:
		error = "Не удалось создать отдельный профиль Оружейной."
		return false
	var resume := bool(entry.get("armory_campaign_resume",false))
	if not resume:
		# F9/start deliberately replace only this slot's QA run and collections.
		for name in ["current_run.json","memory_glass.json","wizard_archive.json"]:
			for suffix in ["",".bak",".tmp",".previous"]:
				var path: String = folder()+"/"+name+suffix
				if FileAccess.file_exists(path) and DirAccess.remove_absolute(path) != OK:
					error = "Не удалось очистить отдельный QA-профиль."
					return false
	save = SAVE.new()
	save.path = folder()+"/current_run.json"
	memory = MEMORY.new()
	memory.open_profile(folder()+"/memory_glass.json")
	archive = ARCHIVE.new()
	archive.open_profile(folder()+"/wizard_archive.json")
	SAVE.shared = save
	MEMORY.shared = memory
	ARCHIVE.shared = archive
	if not owns_profile():
		error = "Отдельный QA-профиль не прошёл проверку."
		return false
	if resume:
		var data: Dictionary = save.read_slot(state)
		if data.is_empty() or data.version != SAVE.SCHEMA or data.finished or data.state.cards_resolved < slot-1 or data.state.resolved_card_ids.slice(0,slot-1) != HISTORY.slice(0,slot-1) or not save.can_continue(state,data):
			error = "Нет незавершённого сохранения Оружейной для этой позиции. Запустите новый QA-забег."
			return false
		return true # Main -> Continue reads and applies the actual checkpoint.
	var roles: Array = options.get("roles",["knight"])
	var variant: int = int(entry.get("variant",0))
	if roles.is_empty() or variant not in [0,1,2,3]:
		error = "Некорректный состав или режим Оружейной."
		return false
	seed(int(options.get("seed",713)))
	state.reset_run()
	if not state.choose_protagonist(roles[0]):
		return false
	for role in roles.slice(1):
		state.recruit_companion(role,"QA Hub · Оружейная")
	if not bool(options.get("recruitment",true)):
		for role in ["knight","ranger","mage"]:
			if role not in roles:
				state.lose_companion(role,"QA Hub: вариант без найма")
	state.gold = int(options.get("gold",0))
	if bool(options.get("upgrades",false)):
		for role in roles:
			var id: String = state.get_next_available_hero_upgrade_id(role)
			if not id.is_empty():
				state.add_hero_upgrade(id)
	# Explicit synthetic pre-slot fixture, not a claimed naturally played history.
	for id in HISTORY.slice(0,slot-1):
		state.remaining_card_ids.erase(id)
		state.resolved_card_ids.append(id)
		state.fate_choice_history.append({"chosen":id,"rejected":""})
	state.cards_resolved = slot - 1
	state.deals_survived = 1
	# Keep normal future wizard interventions and Fate milestones. The one-card
	# target offer itself cannot trigger two-card wizard interventions.
	# One real selectable QA candidate; no holding/drawing it in another slot.
	var id: String = card.card_id
	if registered:
		# Stage the new real card against an ordinary alternative; suppress only
		# this fixture's intervention slot, never other campaign interventions.
		if not state.remaining_card_ids.has(id):
			state.remaining_card_ids.append(id)
		state.current_offer_ids.assign([id,"bone_shepherd"])
		state.wizard_meddling_slots.erase(slot-1)
		state.wizard_mark_slots.erase(slot-1)
		state.wizard_wager_slots.erase(slot-1)
	else:
		state.current_offer_ids.assign([id])
	state.combat_formation_by_card[id] = variant % 2
	state.clamp_party_health()
	if variant >= 2:
		# Stress fixture only: 1 HP at entry, real attacks and Last Deal.
		for role in roles:
			state.hero_current_hp[role] = 1.0
	if not save.write_slot(state,SAVE.TABLE):
		error = save.error_message
		return false
	return true
