extends RefCounted
## Explicit F6-only persistent test profiles. Legacy 5.5 aliases a control ID;
## 5.10 uses the registered candidate ID and its own save directory.
const SAVE := preload("res://scripts/core/run_save_service.gd")
const MEMORY := preload("res://scripts/memory/memory_profile.gd")
const ARCHIVE := preload("res://scripts/core/wizard_archive.gd")
const CARD_ID := "bone_swarm"
const CARD_PATH := "res://resources/cards/qa_combat_diversity/kennels_trial.tres"
const ENCOUNTER_PATH := "res://resources/encounters/bone_swarm.tres"
const HISTORY := ["lost_purse", "bone_patrol", "candle_seller"]
const DIRECTORY := "user://qa_hub/kennels_campaign_v1/slot_"
var slot := 0
var registered := false
var save: RefCounted
var memory: RefCounted
var archive: RefCounted
var card: RunCardData
var art: Texture2D
var error := ""

func folder() -> String:
	return ("user://qa_hub/kennels_registered_v1/slot_" if registered else DIRECTORY) + str(slot)

func owns_profile() -> bool:
	return OS.is_debug_build() and slot in [3,4] and save != null and memory != null and archive != null and SAVE.shared == save and MEMORY.shared == memory and ARCHIVE.shared == archive and save.path == folder()+"/current_run.json" and memory.path == folder()+"/memory_glass.json" and archive.path == folder()+"/wizard_archive.json"

func matches_battle(state: Node) -> bool:
	return not registered and owns_profile() and state.cards_resolved + 1 == slot and state.active_card_id == CARD_ID and state.selected_encounter_path == ENCOUNTER_PATH

func prepare(state: Node, entry: Dictionary, options: Dictionary) -> bool:
	slot = int(entry.get("kennels_campaign_slot",0))
	registered = bool(entry.get("kennels_registered",false))
	if not OS.is_debug_build() or slot not in [3,4]:
		error = "Этот маршрут доступен только в отладочном QA Hub."
		return false
	var source := load("res://resources/cards/cursed_kennels.tres" if registered else CARD_PATH) as RunCardData
	if source == null or source.card_id != ("cursed_kennels" if registered else "qa_diversity_cursed_kennels") or source.target_path != ("res://resources/encounters/cursed_kennels.tres" if registered else "res://resources/encounters/qa_combat_diversity/cursed_kennels.tres"):
		error = "Не удалось открыть QA-карту Псарни."
		return false
	# Legacy alias only in this owned profile; registered uses the real card.
	card = source if registered else source.duplicate() as RunCardData
	if not registered:
		card.card_id = CARD_ID
		card.target_path = ENCOUNTER_PATH
	art = load(card.art_path) as Texture2D
	if art == null:
		error = "Не удалось открыть иллюстрацию Псарни."
		return false
	if DirAccess.make_dir_recursive_absolute(folder()) != OK:
		error = "Не удалось создать отдельный профиль Псарни."
		return false
	var resume := bool(entry.get("kennels_campaign_resume",false))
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
			error = "Нет незавершённого сохранения Псарни для этой позиции. Запустите новый QA-забег."
			return false
		var values: Dictionary = data.state
		if not values.combat_formation_by_card.has(card.card_id) or (not registered and ((values.cards_resolved == slot-1 and values.active_card_id != CARD_ID and not values.current_offer_ids.has(CARD_ID)) or (values.cards_resolved >= slot and values.resolved_card_ids[slot-1] != CARD_ID))):
			error = "Сохранение не содержит контрольную карту Псарни на выбранной позиции."
			return false
		return true # Main -> Continue reads and applies the actual checkpoint.
	var roles: Array = options.get("roles",["knight"])
	var variant: int = int(entry.get("variant",0))
	if roles.is_empty() or variant not in [0,1,2,3]:
		error = "Некорректный состав или режим Псарни."
		return false
	seed(int(options.get("seed",713)))
	state.reset_run()
	# Keep legacy alias fixtures on their historical pool; registered uses the live ID.
	if not registered:
		state.remaining_card_ids.erase("cursed_kennels")
	if not state.choose_protagonist(roles[0]):
		return false
	for role in roles.slice(1):
		state.recruit_companion(role,"QA Hub · Псарня")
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
	# Keep normal future wizard interventions and Fate milestones. Only this
	# registered fixture stages a two-card offer; do not alter the live pool.
	var id: String = card.card_id
	if registered:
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
