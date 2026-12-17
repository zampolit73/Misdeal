extends RefCounted
const FIELDS := preload("res://scripts/core/run_save_fields.gd").FIELDS
const MEMORY := preload("res://scripts/memory/memory_profile.gd")
const CAMP_STOPS := preload("res://scripts/core/run_camp_stops.gd")
const ARCHIVE := preload("res://scripts/core/wizard_archive.gd")
const CHARTER := preload("res://scripts/core/run_charter.gd")
const TABLE := "res://scenes/table/table.tscn"
const REWARD := "res://scenes/reward/reward.tscn"
const BATTLE := "res://scenes/battle/battle.tscn"
const SCHEMA := 3
const CAMPAIGN_SCHEMA := 4
const CAMPAIGN := "res://scenes/campaign/act2_campaign.tscn"
static var shared: RefCounted
var path := ""
var last_written_campaign: Dictionary = {}
var error_message := ""
var resume_phase := ""
var resume_elite_preview := ""
var loading := false

static func instance() -> RefCounted:
	if shared == null:
		shared = load("res://scripts/core/run_save_service.gd").new()
		var args := " ".join(OS.get_cmdline_args())
		if not args.contains("--script") and not args.contains("-s ") and not args.replace("\\", "/").contains("/dev/") and not Engine.is_editor_hint():
			shared.path = "user://current_run.json"
	return shared

func snapshot(state: Node, scene: String = TABLE, phase: String = "") -> Dictionary:
	var values := {}
	for key in FIELDS:
		values[key] = state.get(key)
	return {"version":SCHEMA,"state":values.duplicate(true),"scene":scene,"phase":phase,
		"finished":state.is_run_complete(),"saved_at":Time.get_datetime_string_from_system(),
		"memory_run":MEMORY.instance().run_uid}

func _migrate(data: Variant) -> Variant:
	if data is Dictionary and data.get("version") in [1, 2] and data.get("state") is Dictionary:
		if data.state.has("starting_style") or data.state.has("oath_rank"):
			return null
		data = data.duplicate(true)
		if data.version == 1:
			if data.get("scene") not in [TABLE, REWARD] or data.state.has("hero_current_hp") or data.state.has("camp_stop"):
				return null
			data.state.hero_current_hp = {}
			data.state.camp_stop = {}
		data.version = SCHEMA
		data.state.starting_style = ""
		data.state.oath_rank = 0
	return data


func validate(data: Variant, state: Node) -> bool:
	if data is Dictionary and data.get("version") == CAMPAIGN_SCHEMA:
		return load("res://scripts/core/act2_campaign_save.gd").validate(data,state)
	data = _migrate(data)
	if not data is Dictionary or data.get("version") != SCHEMA or data.get("scene") not in [TABLE,REWARD,BATTLE] or not data.get("state") is Dictionary:
		return false
	if not data.get("finished") is bool or not data.get("saved_at") is String or not data.get("memory_run") is String or data.get("phase") not in ["","major_upgrade","bonus_upgrade","normal_loot","death_wager","elite_artifact"]:
		return false
	var values: Dictionary = data.state
	if values.size() != FIELDS.size():
		return false
	for key in FIELDS:
		if not values.has(key) or typeof(values[key]) != typeof(state.get(key)) or not _plain(values[key]):
			return false
		if values[key] is Array:
			if values[key].get_typed_builtin() != state.get(key).get_typed_builtin():
				return false
	if values.protagonist_role not in state.HERO_ROLES or not values.party_roles.has(values.protagonist_role) or values.party_roles.size() > 3 or values.cards_resolved < 0 or values.cards_resolved > 12 or values.gold < 0:
		return false
	if values.oath_rank < 0 or values.oath_rank >= CHARTER.OATHS.size() or not CHARTER.is_style_for_role(values.starting_style, values.protagonist_role):
		return false
	for key in ["party_roles","rescue_scar_roles"]:
		for id in values[key]:
			if id not in state.HERO_ROLES: return false
	for key in ["remaining_card_ids","current_offer_ids","rejected_card_ids","resolved_card_ids"]:
		for id in values[key]:
			if not state.CARD_PATHS.has(id): return false
	for key in ["active_card_id","active_rejected_card_id","held_card_id","wizard_mark_card_id","wizard_meddling_original_id","wizard_meddling_replacement_id"]:
		if not values[key].is_empty() and not state.CARD_PATHS.has(values[key]): return false
	for id in values.artifact_ids:
		if state.get_artifact(id) == null: return false
	for key in ["hero_upgrade_ids","extra_hero_upgrade_ids","current_major_upgrade_offer_ids","current_bonus_upgrade_offer_ids"]:
		for id in values[key]:
			if state.get_hero_upgrade(id) == null: return false
	for key in ["pending_wager_artifact_id","last_deal_offer_artifact_id"]:
		if not values[key].is_empty() and state.get_artifact(values[key]) == null: return false
	if not values.selected_encounter_path.begins_with("res://resources/encounters/") or not ResourceLoader.exists(values.selected_encounter_path) or not load(values.selected_encounter_path) is EncounterData: return false
	for entry in values.fate_choice_history:
		if not entry is Dictionary: return false
		for key in ["chosen","rejected"]:
			if not entry.get(key) is String or (not entry[key].is_empty() and not state.CARD_PATHS.has(entry[key])): return false
	for key in values.combat_formation_by_card:
		if not state.CARD_PATHS.has(key) or not values.combat_formation_by_card[key] is int: return false
	for key in values.hero_fates:
		if key not in state.HERO_ROLES or values.hero_fates[key] not in [state.FATE_UNKNOWN,state.FATE_PROTAGONIST,state.FATE_JOINED,state.FATE_LOST]: return false
	for role in values.hero_current_hp:
		var hp: Variant = values.hero_current_hp[role]
		if role not in values.party_roles or not hp is float or not is_finite(hp) or hp <= 0.0: return false
	if not CAMP_STOPS.is_valid(values.camp_stop, values, state): return false
	if data.scene == REWARD and (values.active_card_id.is_empty() or not values.last_battle_won): return false
	if data.scene == BATTLE:
		if values.active_card_id.is_empty() or values.last_battle_won or not (values.last_deal_pending or values.last_deal_used): return false
		var card: RunCardData = state.get_card(values.active_card_id)
		if card == null or card.resolution_type != "combat" or card.target_path != values.selected_encounter_path: return false
	if data.finished != (values.boss_defeated or values.run_failed): return false
	if data.scene == TABLE and not data.finished and not values.active_card_id.is_empty(): return false
	return true

func _plain(value: Variant) -> bool:
	if value is Array:
		for item in value:
			if not _plain(item): return false
		return true
	if value is Dictionary:
		for key in value:
			if not _plain(key) or not _plain(value[key]): return false
		return true
	return typeof(value) in [TYPE_NIL,TYPE_BOOL,TYPE_INT,TYPE_FLOAT,TYPE_STRING]

func read_slot(state: Node, filename: String = "") -> Dictionary:
	error_message = ""
	var target := path if filename.is_empty() else filename
	if target.is_empty() or not FileAccess.file_exists(target): return {}
	if FileAccess.get_file_as_bytes(target).size() > 2097152:
		error_message = "Сохранение слишком велико. Файл сохранён."
		return {}
	var parser := JSON.new()
	if parser.parse(FileAccess.get_file_as_string(target)) != OK or not parser.data is Dictionary:
		error_message = "Сохранение повреждено. Файл сохранён."
		return {}
	var envelope: Dictionary = parser.data
	if not envelope.get("payload") is String or not envelope.get("sha256") is String:
		error_message = "Неверный формат сохранения."
		return {}
	var payload: String = envelope.payload
	if payload.sha256_text() != envelope.sha256:
		error_message = "Контрольная сумма сохранения не совпадает."
		return {}
	var data: Variant = _migrate(bytes_to_var(Marshalls.base64_to_raw(payload)))
	if not validate(data,state):
		error_message = "Сохранение несовместимо или содержит неверные данные."
		return {}
	return data

func write_slot(state: Node, scene: String = TABLE, phase: String = "", elite_preview: String = "") -> bool:
	if path.is_empty(): return true # explicit QA isolation
	var data := snapshot(state, scene, phase)
	if scene == REWARD and phase == "elite_artifact" and not elite_preview.is_empty():
		data.elite_preview = elite_preview
	return _write_data(state, data)

func write_campaign(state: Node, source: Dictionary, route: RefCounted, phase: String, message: String, formation: int, expected: Dictionary = {}) -> bool:
	if path.is_empty():
		error_message = "Сохранение кампании недоступно."
		return false
	var data: Dictionary = load("res://scripts/core/act2_campaign_save.gd").snapshot(state,source,route,phase,message,formation)
	return _write_data(state,data,expected)

# An explicit save still refreshes the primary slot. Retain the last distinct
# checkpoint when Save & Exit follows an autosave of the same Act I choice.
func _needs_backup(state: Node, previous: Dictionary, data: Dictionary) -> bool:
	if data.version != SCHEMA:
		return true
	var comparable := data.duplicate()
	comparable.saved_at = previous.saved_at
	# A different highlighted trophy alone is not a new gameplay checkpoint.
	var prior := previous.duplicate()
	prior.erase("elite_preview")
	comparable.erase("elite_preview")
	if comparable != prior:
		return true
	# A missing or unreadable backup must be rebuilt from the validated primary.
	return read_slot(state, path + ".bak").is_empty()

func _write_data(state: Node, data: Dictionary, expected_previous: Dictionary = {}) -> bool:
	if not validate(data,state):
		error_message = "Сейчас нельзя создать безопасное сохранение."
		return false
	# Prevent a stale Act I scene or another campaign overwriting Act II.
	var previous := {}
	if FileAccess.file_exists(path):
		previous = read_slot(state)
		if previous.is_empty(): return false
		if not expected_previous.is_empty() and previous!=expected_previous:
			error_message = "Сохранение изменилось. Загрузите актуальный прогресс."
			return false
		if previous.version == CAMPAIGN_SCHEMA and data.version != CAMPAIGN_SCHEMA:
			error_message = "Сохранение уже относится ко II акту."
			return false
		if data.version == CAMPAIGN_SCHEMA:
			var expected: Dictionary = previous.source if previous.version == CAMPAIGN_SCHEMA else previous
			if data.source != expected:
				error_message = "Исходное сохранение кампании изменилось."
				return false
	elif data.version == CAMPAIGN_SCHEMA:
		error_message = "Исходное сохранение первого акта не найдено."
		return false
	var payload := Marshalls.raw_to_base64(var_to_bytes(data))
	var temp := path + ".tmp"
	var file := FileAccess.open(temp,FileAccess.WRITE)
	if file == null:
		error_message = "Не удалось записать сохранение."
		return false
	file.store_string(JSON.stringify({"payload":payload,"sha256":payload.sha256_text()}))
	file.flush()
	var status := file.get_error()
	file.close()
	if status != OK or read_slot(state,temp).is_empty(): return false
	if FileAccess.file_exists(path):
		# Never replace a corrupt original implicitly.
		if read_slot(state) != previous:
			error_message = "Сохранение изменилось во время записи."
			return false
		if _needs_backup(state, previous, data) and DirAccess.copy_absolute(path,path+".bak") != OK:
			error_message = "Не удалось создать резервную копию."
			return false
	if DirAccess.rename_absolute(temp,path) != OK:
		error_message = "Не удалось заменить сохранение."
		return false
	error_message = ""
	if data.version == CAMPAIGN_SCHEMA:
		last_written_campaign=data.duplicate(true)
		ARCHIVE.instance().observe_act2_checkpoint(data)
	else:
		ARCHIVE.instance().observe_checkpoint(data.state, data.memory_run, data.saved_at)
	return true

func apply_slot(state: Node, data: Dictionary) -> bool:
	var current: Variant = _migrate(data)
	if not current is Dictionary or current.get("version") != SCHEMA or not validate(current,state) or current.finished: return false
	restore_values(state, current.state)
	state.clamp_party_health()
	# Encounter-local tactic drafts must never leak from a previously open run.
	# This metadata is intentionally excluded from the existing save schema.
	state.set_meta("battle_plan_drafts", {})
	if state.has_meta("build_feedback"):
		state.remove_meta("build_feedback")
	MEMORY.instance().restore_run(data.memory_run)
	ARCHIVE.instance().observe_checkpoint(current.state, current.memory_run, current.saved_at)
	resume_phase = data.phase
	resume_elite_preview = ""
	if data.scene == REWARD and data.phase == "elite_artifact" and data.get("elite_preview") is String:
		resume_elite_preview = data.elite_preview
	loading = true
	return true


func can_continue(state: Node, data: Dictionary) -> bool:
	if not validate(data,state): return false
	if not data.finished: return true
	if data.version == CAMPAIGN_SCHEMA: return false
	return load("res://scripts/core/act2_campaign_entry.gd").prepare(state,data).error.is_empty()

# Act II scene reads and applies the atomic slot itself. No stale in-memory
# pending handoff, no mutation on an invalid or terminal campaign.
func continue_scene(state: Node, data: Dictionary) -> String:
	if not can_continue(state,data):
		if error_message.is_empty(): error_message = "Нет доступного продолжения."
		return ""
	if data.version == CAMPAIGN_SCHEMA or data.finished:
		return CAMPAIGN
	return data.scene if apply_slot(state,data) else ""

func restore_values(state: Node, values: Dictionary) -> void:
	for key in FIELDS:
		var value: Variant = values[key]
		state.set(key, value.duplicate(true) if value is Array or value is Dictionary else value)


# Called only after the main-menu reset confirmation.
func prepare_new_game(reset_memory: bool = true) -> bool:
	error_message = ""
	var had_run := not path.is_empty() and FileAccess.file_exists(path)
	if had_run:
		if DirAccess.copy_absolute(path,path+".previous") != OK or DirAccess.remove_absolute(path) != OK:
			error_message = "Не удалось сохранить прежнее прохождение. Новая игра не начата."
			return false
	if reset_memory and not MEMORY.instance().reset_collection():
		error_message = MEMORY.instance().error_message
		if had_run and DirAccess.copy_absolute(path+".previous",path) != OK:
			error_message += " Предыдущее прохождение доступно в резервной копии .previous."
		return false
	return true
