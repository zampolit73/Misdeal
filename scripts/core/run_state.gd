extends Node

const ACT_CARD_TARGET: int = 12
const MAX_DEALS: int = ACT_CARD_TARGET
const BOSS_CARD_ID := "bone_warden"
const DOWNED_HP_FRACTION := 0.20
const VICTORY_HEAL_FRACTION := 0.25
const VICTORY_HP_FLOOR := DOWNED_HP_FRACTION + VICTORY_HEAL_FRACTION
const CAMP_STOPS := preload("res://scripts/core/run_camp_stops.gd")
const RUN_SAVE := preload("res://scripts/core/run_save_service.gd")
const CHARTER := preload("res://scripts/core/run_charter.gd")
const ARCHIVE := preload("res://scripts/core/wizard_archive.gd")
const DEFAULT_ENCOUNTER_PATH := "res://resources/encounters/graveyard_ambush.tres"
const WIZARD_MEDDLING_PER_RUN := 2
const WIZARD_WAGERS_PER_RUN := 2
const WIZARD_MARKS_PER_RUN := 2
const FATE_HOLD_DELAY := 2
const WIZARD_MARK_GOLD_REWARD := 20
const WIZARD_MARK_GOLD_PER_TIER := 10
const WIZARD_MARK_ENEMY_DAMAGE_BONUS := 0.15
const RECENT_DEAL_MEMORY := 2
const CASTLE_MEMORY_TEXT := preload("res://scripts/story/act1_castle_memory_text.gd")
const CASTLE_FACT_PROMISE := "promise_heard"
const CASTLE_FACT_CONFLICT := "orders_conflict"
const CASTLE_FACT_RATIONS := "rations_hidden"
const CASTLE_FACT_MARCH := "southern_march"
const CASTLE_FACT_SILENCED := "silenced_witness"

# Independently obtainable evidence from existing, victorious combats.
# Never grant evidence for seeing/rejecting a card or losing the encounter.
const CASTLE_COMBAT_FACTS := {
	"bone_patrol": ["promise_heard"],
	"graveyard_ambush": ["promise_heard"],
	"grave_crossfire": ["promise_heard"],
	"black_crossing": ["southern_march"],
	"black_lantern_road": ["southern_march"],
	"court_of_the_mute": ["orders_conflict", "silenced_witness"],
	"crypt_guard": ["silenced_witness"],
	"gallows_volley": ["silenced_witness"]
}

# Party-size compensation. Enemy pressure remains authored for full parties.
# Solo is unchanged; group-side bonuses preserve incentive to recruit even
# when earlier upgrades are concentrated on the protagonist. No save fields.
const SOLO_PARTY_HP_MULTIPLIER := 2.20
const SOLO_PARTY_DAMAGE_MULTIPLIER := 1.90
const SOLO_PARTY_ATTACK_INTERVAL_MULTIPLIER := 0.80
const SOLO_PARTY_MOVE_SPEED_MULTIPLIER := 1.10
const DUO_PARTY_HP_MULTIPLIER := 1.50
const DUO_PARTY_DAMAGE_MULTIPLIER := 1.45
const TRIO_PARTY_HP_MULTIPLIER := 1.20
const TRIO_PARTY_DAMAGE_MULTIPLIER := 1.20
const SOLO_ENEMY_HP_MULTIPLIER := 0.82
const SOLO_ENEMY_DAMAGE_MULTIPLIER := 0.80
const DUO_ENEMY_HP_MULTIPLIER := 0.92
const DUO_ENEMY_DAMAGE_MULTIPLIER := 0.90

const ARTIFACT_PATHS := {
	"dead_mans_shield": "res://resources/artifacts/dead_mans_shield.tres",
	"blind_quiver": "res://resources/artifacts/blind_quiver.tres",
	"cracked_focus": "res://resources/artifacts/cracked_focus.tres",
	"broken_crown": "res://resources/artifacts/broken_crown.tres",
	"sanguine_whetstone": "res://resources/artifacts/sanguine_whetstone.tres",
	"mourning_knot": "res://resources/artifacts/mourning_knot.tres",
	"harvest_ring": "res://resources/artifacts/harvest_ring.tres",
	"shieldbond": "res://resources/artifacts/shieldbond.tres",
	"ash_grimoire": "res://resources/artifacts/ash_grimoire.tres",
	"hollow_fletching": "res://resources/artifacts/hollow_fletching.tres",
	"watch_bell": "res://resources/artifacts/watch_bell.tres",
	"marked_coin": "res://resources/artifacts/marked_coin.tres",
	"scar_seal": "res://resources/artifacts/scar_seal.tres",
	"vanguard_spurs": "res://resources/artifacts/vanguard_spurs.tres",
	"executioner_blade": "res://resources/artifacts/executioner_blade.tres",
	"watchful_eye": "res://resources/artifacts/watchful_eye.tres",
	"hunter_charm": "res://resources/artifacts/hunter_charm.tres",
	"eclipse_shard": "res://resources/artifacts/eclipse_shard.tres",
	"ash_chalice": "res://resources/artifacts/ash_chalice.tres",
	"hermit_medallion": "res://resources/artifacts/hermit_medallion.tres",
	"usurer_key": "res://resources/artifacts/usurer_key.tres",
	"cursed_hourglass": "res://resources/artifacts/cursed_hourglass.tres",
	"iron_rosary": "res://resources/artifacts/iron_rosary.tres",
	"pilgrim_flask": "res://resources/artifacts/pilgrim_flask.tres",
	"oath_banner": "res://resources/artifacts/oath_banner.tres"
}

const HERO_ROLES: Array[String] = ["knight", "ranger", "mage"]
const HERO_UNIT_PATHS := {
	"knight": "res://resources/units/knight.tres",
	"ranger": "res://resources/units/ranger.tres",
	"mage": "res://resources/units/mage.tres"
}
const FATE_UNKNOWN := "unknown"
const FATE_PROTAGONIST := "protagonist"
const FATE_JOINED := "joined"
const FATE_LOST := "lost"

const RESCUE_SCAR_DATA := {
	"knight": {
		"title": "ШРАМ ЦЕПЕЙ",
		"description": "Вы разорвали чужие цепи и оставили их след на себе.",
		"hp_penalty": 10.0
	},
	"ranger": {
		"title": "ШРАМ ДОРОГИ",
		"description": "Вы вернулись за Следопытом. Дорога всё равно взяла свою цену.",
		"hp_penalty": 8.0
	},
	"mage": {
		"title": "ШЁПОТ ПОД КОЖЕЙ",
		"description": "Вы вытащили Мага из обречённого ритуала, и чужой шёпот остался в вашей крови.",
		"hp_penalty": 12.0
	}
}

const MAX_EXTRA_HERO_UPGRADES: int = 3
const HERO_UPGRADE_PATHS := {
	"knight_iron_oath": "res://resources/upgrades/knight_iron_oath.tres",
	"knight_executioner": "res://resources/upgrades/knight_executioner.tres",
	"knight_cleaver": "res://resources/upgrades/knight_cleaver.tres",
	"ranger_longshot": "res://resources/upgrades/ranger_longshot.tres",
	"ranger_arrowstorm": "res://resources/upgrades/ranger_arrowstorm.tres",
	"ranger_beast_trail": "res://resources/upgrades/ranger_beast_trail.tres",
	"mage_wildfire": "res://resources/upgrades/mage_wildfire.tres",
	"mage_glass_heart": "res://resources/upgrades/mage_glass_heart.tres",
	"mage_overload": "res://resources/upgrades/mage_overload.tres"
}

const CARD_PATHS := {
	"banner_seamstress": "res://resources/cards/banner_seamstress.tres",
	"unsent_letters": "res://resources/cards/unsent_letters.tres",
	"borrowed_boots": "res://resources/cards/borrowed_boots.tres",
	"false_weights": "res://resources/cards/false_weights.tres",
	"last_signal": "res://resources/cards/last_signal.tres",

	"jack": "res://resources/cards/jack.tres",
	"bone_patrol": "res://resources/cards/bone_patrol.tres",
	"bone_shepherd": "res://resources/cards/bone_shepherd.tres",
	# D151: original Tier1 Funeral Procession encounter.
	"funeral_procession": "res://resources/cards/funeral_procession.tres",
	# D152: original Tier1 Defiled Laboratory encounter, released after native 54-case challenge QA.
	"defiled_laboratory": "res://resources/cards/defiled_laboratory.tres",
	# D153: Tier1 original theatre encounter, released as Act1 card #36 after native QA.
	"threadbare_theatre": "res://resources/cards/threadbare_theatre.tres",
	# D198: live Act 1 card #37, released after native D197 Battle→Reward→Table QA.
	"black_crossing": "res://resources/cards/black_crossing.tres",
	# D260: released Act1 card #38; addressable Tier 1 original five-enemy encounter.
	"black_lantern_road": "res://resources/cards/black_lantern_road.tres",
	# D261: user-selected option A / second art; addressable QA card only.
	"court_of_the_mute": "res://resources/cards/court_of_the_mute.tres",
	"moon_seal": "res://resources/cards/moon_seal.tres",
	"echo_crypt": "res://resources/cards/echo_crypt.tres",
	"graveyard_ambush": "res://resources/cards/graveyard_ambush.tres",
	"whispering_well": "res://resources/cards/whispering_well.tres",
	"ash_rest": "res://resources/cards/ash_rest.tres",
	"debtor_bones": "res://resources/cards/debtor_bones.tres",
	"rattling_bridge": "res://resources/cards/rattling_bridge.tres",
	"lost_purse": "res://resources/cards/lost_purse.tres",
	"candle_seller": "res://resources/cards/candle_seller.tres",
	"gallows_volley": "res://resources/cards/gallows_volley.tres",
	"grave_bell": "res://resources/cards/grave_bell.tres",
	"bone_crush": "res://resources/cards/bone_crush.tres",
	"black_altar": "res://resources/cards/black_altar.tres",
	"chained_prisoner": "res://resources/cards/chained_prisoner.tres",
	"gravedigger_shop": "res://resources/cards/gravedigger_shop.tres",
	"curse_forge": "res://resources/cards/curse_forge.tres",
	"bone_tax": "res://resources/cards/bone_tax.tres",
	"crypt_guard": "res://resources/cards/crypt_guard.tres",
	"faceless_card": "res://resources/cards/faceless_card.tres",
	"wizard_tithe": "res://resources/cards/wizard_tithe.tres",
	"ossuary_gate": "res://resources/cards/ossuary_gate.tres",
	"blood_ledger": "res://resources/cards/blood_ledger.tres",
	"broken_crown": "res://resources/cards/broken_crown.tres",
	"last_camp": "res://resources/cards/last_camp.tres",
	"death_wager": "res://resources/cards/death_wager.tres",
	"bone_swarm": "res://resources/cards/bone_swarm.tres",
	# 4.12a: independent registered card; deck activation waits for route CI.
	"cursed_armory": "res://resources/cards/cursed_armory.tres",
	# 5.10: addressable for registered QA, not included in the live draw pool.
	"cursed_kennels": "res://resources/cards/cursed_kennels.tres",
	"grave_crossfire": "res://resources/cards/grave_crossfire.tres",
	"iron_wall": "res://resources/cards/iron_wall.tres",
	"last_bell": "res://resources/cards/last_bell.tres",
	"firing_square": "res://resources/cards/firing_square.tres",
	"bone_ritual": "res://resources/cards/bone_ritual.tres",
	"bone_warden": "res://resources/cards/bone_warden.tres"
}

const ACT1_CARD_IDS := [
	"banner_seamstress",
	"unsent_letters",
	"borrowed_boots",
	"false_weights",
	"last_signal",

	"jack", # Ranger-only event; one animal bond or a lasting keepsake.
	"bone_patrol",
	"bone_shepherd",
	"moon_seal",
	"graveyard_ambush",
	"whispering_well",
	"ash_rest",
	"debtor_bones",
	"rattling_bridge",
	"lost_purse",
	"candle_seller",
	"gallows_volley",
	"grave_bell",
	"funeral_procession",
	"defiled_laboratory",
	"threadbare_theatre",
	"black_crossing",
	"echo_crypt",
	"bone_crush",
	"black_altar",
	"chained_prisoner",
	"gravedigger_shop",
	"curse_forge",
	"bone_tax",
	"crypt_guard",
	"faceless_card",
	"wizard_tithe",
	"ossuary_gate",
	"blood_ledger",
	"broken_crown",
	"last_camp",
	"death_wager",
	"bone_swarm",
	"grave_crossfire",
	"iron_wall",
	"last_bell",
	"firing_square",
	"bone_ritual",
	"black_lantern_road", # D260: released card #38, approved original five-role battle
	"court_of_the_mute", # D273: released card #39, painted D271 arena, D267 original undead trio + Verdict
	"cursed_armory" # 4.13: independent Armory; eligible from III
]

var pending_wager_artifact_id := ""
var gold: int = 0
var deals_survived: int = 0
var cards_resolved: int = 0
var party_hp_bonus: float = 0.0
var party_damage_bonus: float = 0.0
var last_battle_won := false
var selected_encounter_path: String = DEFAULT_ENCOUNTER_PATH
# Sampled once per encounter/card in a run; the same fight keeps its deployment on retry.
var combat_formation_by_card: Dictionary = {}
var whispering_well_resolved := false
var wizard_debt_active := false
var boss_defeated := false
var run_failed := false
var run_end_reason := ""

# Presentation preference, intentionally not reset between runs in the same app session.
var battle_target_preview_enabled := false

var last_deal_used := false
var last_deal_pending := false
var last_deal_offer_artifact_id := ""
var last_deal_payment_text := ""
var last_deal_hp_penalty: float = 0.0

var remaining_card_ids: Array[String] = []
var current_offer_ids: Array[String] = []
var rejected_card_ids: Array[String] = []
var resolved_card_ids: Array[String] = []
var fate_choice_history: Array[Dictionary] = []
var active_rejected_card_id := ""
var fate_spread_last_milestone_shown := 0
var active_card_id: String = ""
var artifact_ids: Array[String] = []
var protagonist_role: String = ""
var starting_style: String = ""
var oath_rank: int = 0
var party_roles: Array[String] = []
var hero_current_hp: Dictionary = {}
var camp_stop: Dictionary = {}
var hero_fates: Dictionary = {}
var hero_fate_notes: Dictionary = {}
var rescue_scar_roles: Array[String] = []
var event_outcomes: Dictionary = {}
# Facts are per run. The value is the first real source card id.
var castle_memory_facts: Dictionary = {}
var castle_memory_pending_facts: Array[String] = []
var hero_upgrade_ids: Array[String] = []
var extra_hero_upgrade_ids: Array[String] = []
var claimed_upgrade_tiers: Array[int] = []
var current_major_upgrade_offer_ids: Array[String] = []
var current_bonus_upgrade_offer_ids: Array[String] = []
var forced_combat_slots: Array[int] = []

var wizard_meddling_slots: Array[int] = []
var wizard_meddling_consumed_slots: Array[int] = []
var wizard_meddling_pending := false
var wizard_meddling_offer_index := -1
var wizard_meddling_original_id := ""
var wizard_meddling_replacement_id := ""

var wizard_wager_slots: Array[int] = []
var wizard_wager_consumed_slots: Array[int] = []
var wizard_wager_pending := false
var wizard_wagers_accepted := 0
var wizard_wagers_declined := 0
var sacrifice_order_ready := false
var defiance_order_ready := false
var defiance_refusal_count := 0

var fate_hold_used := false
var held_card_id := ""
var held_card_return_at := -1

var wizard_mark_slots: Array[int] = []
var wizard_mark_consumed_slots: Array[int] = []
var wizard_mark_card_id := ""
var wizard_mark_danger_active := false

var wizard_memory_counts: Dictionary = {}
var wizard_memory_pending_event := ""
var wizard_memory_pending_detail := ""

func ux_sample(action: String, detail: String = "") -> void:
	if has_meta(&"ux22_observe"):
		print("UX22_EVENT ", JSON.stringify({"ms":Time.get_ticks_msec(),"action":action,"detail":detail,"resolved":cards_resolved}))

func _ready() -> void:
	var preferences := preload("res://scripts/ui/player_settings.gd").new()
	preferences.name = "PlayerSettings"
	add_child(preferences)
	if OS.is_debug_build() and "--ux22-observe" in OS.get_cmdline_user_args():
		# Fail closed if a launcher requested isolation but the OS ignored it.
		var root := OS.get_environment("MISDEAL_UX22_PROFILE").replace("\\","/")
		if not root.is_empty() and not OS.get_user_data_dir().replace("\\","/").simplify_path().to_lower().begins_with(root.simplify_path().to_lower()+"/"):
			push_error("UX22: isolated profile unavailable")
			get_tree().quit(2)
			return
		# Observation belongs to the process, never to a run or its save schema.
		set_meta(&"ux22_observe", true)
	ux_sample("start")
	call_deferred("_install_run_menu")
	if remaining_card_ids.is_empty() and resolved_card_ids.is_empty() and active_card_id.is_empty():
		reset_run()

func reset_run() -> void:
	pending_wager_artifact_id = ""
	preload("res://scripts/memory/memory_profile.gd").instance().begin_run()
	gold = 0
	deals_survived = 0
	cards_resolved = 0
	party_hp_bonus = 0.0
	party_damage_bonus = 0.0
	last_battle_won = false
	selected_encounter_path = DEFAULT_ENCOUNTER_PATH
	combat_formation_by_card.clear()
	# Metadata intentionally stays outside the complete persistent save field list.
	set_meta("battle_plan_drafts", {})
	if has_meta("build_feedback"):
		remove_meta("build_feedback")
	whispering_well_resolved = false
	wizard_debt_active = false
	boss_defeated = false
	run_failed = false
	run_end_reason = ""
	last_deal_used = false
	last_deal_pending = false
	last_deal_offer_artifact_id = ""
	last_deal_payment_text = ""
	last_deal_hp_penalty = 0.0
	active_card_id = ""
	artifact_ids.clear()
	protagonist_role = ""
	starting_style = ""
	oath_rank = 0
	party_roles.clear()
	hero_current_hp.clear()
	camp_stop.clear()
	hero_fates.clear()
	hero_fate_notes.clear()
	rescue_scar_roles.clear()
	event_outcomes.clear()
	castle_memory_facts.clear()
	castle_memory_pending_facts.clear()
	for role in HERO_ROLES:
		hero_fates[role] = FATE_UNKNOWN
		hero_fate_notes[role] = "Судьба ещё не разыграна."
	hero_upgrade_ids.clear()
	extra_hero_upgrade_ids.clear()
	claimed_upgrade_tiers.clear()
	current_major_upgrade_offer_ids.clear()
	current_bonus_upgrade_offer_ids.clear()
	forced_combat_slots.clear()
	wizard_meddling_slots.clear()
	wizard_meddling_consumed_slots.clear()
	wizard_meddling_pending = false
	wizard_meddling_offer_index = -1
	wizard_meddling_original_id = ""
	wizard_meddling_replacement_id = ""
	wizard_wager_slots.clear()
	wizard_wager_consumed_slots.clear()
	wizard_wager_pending = false
	wizard_wagers_accepted = 0
	wizard_wagers_declined = 0
	sacrifice_order_ready = false
	defiance_order_ready = false
	defiance_refusal_count = 0
	fate_hold_used = false
	held_card_id = ""
	held_card_return_at = -1
	wizard_mark_slots.clear()
	wizard_mark_consumed_slots.clear()
	wizard_mark_card_id = ""
	wizard_mark_danger_active = false
	wizard_memory_counts.clear()
	wizard_memory_pending_event = ""
	wizard_memory_pending_detail = ""
	remaining_card_ids.clear()
	current_offer_ids.clear()
	rejected_card_ids.clear()
	resolved_card_ids.clear()
	fate_choice_history.clear()
	active_rejected_card_id = ""
	fate_spread_last_milestone_shown = 0

	for card_id in ACT1_CARD_IDS:
		remaining_card_ids.append(card_id)

	for tier in range(3):
		# The opening beat always gives the player one non-combat decision
		# before Act 1 forces its first fight. Later tiers may open with combat.
		if tier == 0:
			forced_combat_slots.append(randi_range(1, 2))
		else:
			forced_combat_slots.append(randi_range(0, 2))

	_schedule_wizard_meddling()
	_schedule_wizard_wagers()
	_schedule_wizard_marks()

func choose_protagonist(role: String, style: String = "", oath: int = 0) -> bool:
	if not HERO_ROLES.has(role):
		push_warning("Unknown protagonist role: %s" % role)
		return false
	if oath < 0 or not CHARTER.is_style_for_role(style, role):
		return false
	if not style.is_empty() and not ARCHIVE.instance().style_unlocked(role):
		return false
	if oath > 0 and oath > ARCHIVE.instance().highest_oath():
		return false

	protagonist_role = role
	starting_style = style
	oath_rank = oath
	party_roles.clear()
	party_roles.append(role)
	hero_current_hp.clear()
	clamp_party_health()

	for hero_role in HERO_ROLES:
		hero_fates[hero_role] = FATE_UNKNOWN
		hero_fate_notes[hero_role] = "Судьба ещё не разыграна."

	hero_fates[role] = FATE_PROTAGONIST
	hero_fate_notes[role] = "Это вы. С этой версии прошлого начинается партия."
	current_major_upgrade_offer_ids.clear()
	current_bonus_upgrade_offer_ids.clear()
	preload("res://scripts/core/run_save_service.gd").instance().write_slot(self)
	return true

func has_chosen_protagonist() -> bool:
	return not protagonist_role.is_empty() and party_roles.has(protagonist_role)

func is_role_in_party(role: String) -> bool:
	return party_roles.has(role)

func get_party_size() -> int:
	return party_roles.size()

# Jack is a Ranger-bound animal, never a fourth hero or compensation tier.
const JACK_RESCUE_PRICE := 25
const JACK_TOKEN_DAMAGE_MULTIPLIER := 1.10

func has_jack_companion() -> bool:
	return is_role_in_party("ranger") and get_event_outcome("jack") == "recruited"

func get_jack_damage_multiplier(role: String) -> float:
	return JACK_TOKEN_DAMAGE_MULTIPLIER if role == "ranger" and get_event_outcome("jack") == "token" else 1.0

func is_card_eligible(card_id: String) -> bool:
	# Earliest natural deal III; a Fate-held card remains eligible on return.
	if card_id in ["cursed_armory", "cursed_kennels"]:
		return cards_resolved >= 2
	if preload("res://scripts/event/final_five_events.gd").IDS.has(card_id):
		return not has_event_outcome(card_id)
	return card_id != "jack" or (is_role_in_party("ranger") and not has_event_outcome("jack"))

func resolve_jack_event(choice: String) -> bool:
	if active_card_id != "jack" or not is_card_eligible("jack"):
		return false
	match choice:
		"recruited":
			if gold < JACK_RESCUE_PRICE:
				return false
			gold -= JACK_RESCUE_PRICE
		"passed", "token":
			pass
		_:
			return false
	set_event_outcome("jack", choice)
	return true


func get_combat_formation_variant(card_id: String, variant_count: int) -> int:
	if variant_count <= 1 or card_id.is_empty():
		return 0
	if not combat_formation_by_card.has(card_id):
		combat_formation_by_card[card_id] = randi_range(0, variant_count - 1)
	return clampi(int(combat_formation_by_card[card_id]), 0, variant_count - 1)

func get_companion_fate(role: String) -> String:
	return String(hero_fates.get(role, FATE_UNKNOWN))

func get_companion_fate_note(role: String) -> String:
	return String(hero_fate_notes.get(role, "Судьба ещё не разыграна."))

func can_recruit_companion(role: String) -> bool:
	if role == protagonist_role or not HERO_ROLES.has(role):
		return false
	return not is_role_in_party(role) and get_companion_fate(role) == FATE_UNKNOWN

func recruit_companion(role: String, note: String) -> bool:
	if not can_recruit_companion(role):
		return false

	party_roles.append(role)
	hero_current_hp.erase(role)
	clamp_party_health()
	hero_fates[role] = FATE_JOINED
	hero_fate_notes[role] = note
	current_major_upgrade_offer_ids.clear()
	current_bonus_upgrade_offer_ids.clear()
	record_wizard_memory("companion_recruited", role)
	return true


func lose_companion(role: String, note: String) -> bool:
	if not can_recruit_companion(role):
		return false

	hero_fates[role] = FATE_LOST
	hero_fate_notes[role] = note
	current_major_upgrade_offer_ids.clear()
	current_bonus_upgrade_offer_ids.clear()
	record_wizard_memory("companion_lost", role)
	if is_deliberate_loner():
		record_wizard_memory("deliberate_loner", role)
	return true

func get_lost_companion_count() -> int:
	var lost_count: int = 0
	for role in HERO_ROLES:
		if role == protagonist_role:
			continue
		if get_companion_fate(role) == FATE_LOST:
			lost_count += 1
	return lost_count

func is_deliberate_loner() -> bool:
	return get_party_size() == 1 and get_lost_companion_count() >= 2

func get_act1_reckoning_profile() -> String:
	if is_deliberate_loner():
		return "witnessless"
	if rescue_scar_roles.size() >= 2:
		return "scarred"
	var accepted_risks: int = wizard_wagers_accepted + get_wizard_memory_count("wizard_mark_accept")
	if accepted_risks >= 2:
		return "riskbound"
	return ""

func get_act1_reckoning_label() -> String:
	match get_act1_reckoning_profile():
		"witnessless":
			return "БЕЗ СВИДЕТЕЛЕЙ"
		"scarred":
			return "ИСПИСАН ШРАМАМИ"
		"riskbound":
			return "ЛЮБИМЕЦ СТАВОК"
		_:
			return ""

func add_rescue_scar(rescued_role: String) -> bool:
	if not RESCUE_SCAR_DATA.has(rescued_role):
		return false
	if rescue_scar_roles.has(rescued_role):
		return false
	rescue_scar_roles.append(rescued_role)
	record_wizard_memory("rescue_scar", rescued_role)
	return true

func has_rescue_scar(rescued_role: String) -> bool:
	return rescue_scar_roles.has(rescued_role)

func get_rescue_scar_title(rescued_role: String) -> String:
	var data: Dictionary = RESCUE_SCAR_DATA.get(rescued_role, {})
	return String(data.get("title", ""))

func get_rescue_scar_description(rescued_role: String) -> String:
	var data: Dictionary = RESCUE_SCAR_DATA.get(rescued_role, {})
	return String(data.get("description", ""))

func get_rescue_scar_hp_penalty(rescued_role: String) -> float:
	var data: Dictionary = RESCUE_SCAR_DATA.get(rescued_role, {})
	return float(data.get("hp_penalty", 0.0))

func get_total_rescue_scar_hp_penalty() -> float:
	var total: float = 0.0
	for rescued_role in rescue_scar_roles:
		total += get_rescue_scar_hp_penalty(rescued_role)
	return total

func get_total_protagonist_hp_penalty() -> float:
	return get_total_rescue_scar_hp_penalty() + last_deal_hp_penalty

func get_rescue_scar_entries() -> Array[Dictionary]:
	var entries: Array[Dictionary] = []
	for rescued_role in rescue_scar_roles:
		var role_data: Dictionary = RESCUE_SCAR_DATA.get(rescued_role, {})
		if role_data.is_empty():
			continue
		entries.append({
			"rescued_role": rescued_role,
			"title": String(role_data.get("title", "")),
			"description": String(role_data.get("description", "")),
			"hp_penalty": float(role_data.get("hp_penalty", 0.0))
		})
	return entries

func set_event_outcome(card_id: String, outcome: String) -> void:
	if card_id.is_empty():
		return
	event_outcomes[card_id] = outcome

func get_event_outcome(card_id: String) -> String:
	return String(event_outcomes.get(card_id, ""))

func has_event_outcome(card_id: String) -> bool:
	return event_outcomes.has(card_id)

# Only committed outcomes may record facts; merely seeing a deal or opening
# the inspect window cannot create evidence.
func record_castle_fact(fact_id: String, source_card_id: String) -> bool:
	if source_card_id.is_empty() or not [
		CASTLE_FACT_PROMISE, CASTLE_FACT_CONFLICT, CASTLE_FACT_RATIONS,
		CASTLE_FACT_MARCH, CASTLE_FACT_SILENCED
	].has(fact_id):
		return false
	if castle_memory_facts.has(fact_id):
		return false
	castle_memory_facts[fact_id] = source_card_id
	castle_memory_pending_facts.append(fact_id)
	return true


func has_castle_fact(fact_id: String) -> bool:
	return castle_memory_facts.has(fact_id)


func get_castle_fact_source(fact_id: String) -> String:
	return String(castle_memory_facts.get(fact_id, ""))


func consume_castle_memory_line() -> String:
	if castle_memory_pending_facts.is_empty():
		return ""
	var fact_id: String = castle_memory_pending_facts.pop_front()
	return CASTLE_MEMORY_TEXT.wizard_line_for_fact(fact_id)


func get_blood_ledger_gold_price() -> int:
	return 35 if has_castle_fact(CASTLE_FACT_CONFLICT) else 40


func get_bone_tax_gold_price() -> int:
	return 20 if has_castle_fact(CASTLE_FACT_RATIONS) else 25


func get_last_camp_healer_price() -> int:
	return get_merchant_price(30 if has_castle_fact(CASTLE_FACT_MARCH) else 35)


func get_gravedigger_shop_price() -> int:
	match get_event_outcome("lost_purse"):
		"untouched", "safe":
			return get_merchant_price(30)
		"greedy", "all_in":
			return get_merchant_price(45)
		_:
			return get_merchant_price(35)

func get_merchant_price(base_price: int) -> int:
	return ceili(base_price * CHARTER.GREED_MULTIPLIER) if CHARTER.oath_applies(oath_rank, 1) else base_price

func get_wizard_tithe_gold_price() -> int:
	var base_price := 30
	match get_event_outcome("debtor_bones"):
		"safe":
			base_price = 25
		"gamble", "break":
			base_price = 40
	return ceili(base_price * CHARTER.GREED_MULTIPLIER) if CHARTER.oath_applies(oath_rank, 4) else base_price

func has_blood_ledger_knowledge() -> bool:
	var outcome: String = get_event_outcome("blood_ledger")
	return not outcome.is_empty() and outcome != "closed"

func get_party_hp_multiplier() -> float:
	return _hp_for_size(get_party_size())

func _hp_for_size(count: int) -> float:
	match count:
		1:
			return SOLO_PARTY_HP_MULTIPLIER
		2:
			return DUO_PARTY_HP_MULTIPLIER
		3:
			return TRIO_PARTY_HP_MULTIPLIER
		_:
			return 1.0

func get_party_damage_multiplier() -> float:
	return _damage_for_size(get_party_size())

func _damage_for_size(count: int) -> float:
	match count:
		1:
			return SOLO_PARTY_DAMAGE_MULTIPLIER
		2:
			return DUO_PARTY_DAMAGE_MULTIPLIER
		3:
			return TRIO_PARTY_DAMAGE_MULTIPLIER
		_:
			return 1.0

func get_party_attack_interval_multiplier() -> float:
	return _attack_interval_for_size(get_party_size())

func _attack_interval_for_size(count: int) -> float:
	match count:
		1:
			return SOLO_PARTY_ATTACK_INTERVAL_MULTIPLIER
		_:
			return 1.0

func get_party_move_speed_multiplier() -> float:
	return _move_speed_for_size(get_party_size())

func _move_speed_for_size(count: int) -> float:
	var footwear := preload("res://scripts/event/final_five_events.gd").movement_multiplier(self)
	return footwear * (SOLO_PARTY_MOVE_SPEED_MULTIPLIER if count == 1 else 1.0)

func get_enemy_hp_multiplier() -> float:
	match get_party_size():
		1:
			return SOLO_ENEMY_HP_MULTIPLIER
		2:
			return DUO_ENEMY_HP_MULTIPLIER
		_:
			return 1.0

func get_enemy_base_damage_multiplier() -> float:
	match get_party_size():
		1:
			return SOLO_ENEMY_DAMAGE_MULTIPLIER
		2:
			return DUO_ENEMY_DAMAGE_MULTIPLIER
		_:
			return 1.0

func get_party_group_bonus_text() -> String:
	return "HP +%d%% • УРОН +%d%%" % [
		roundi((get_party_hp_multiplier() - 1.0) * 100.0),
		roundi((get_party_damage_multiplier() - 1.0) * 100.0)
	]

func get_party_strength_text() -> String:
	match get_party_size():
		1:
			return "ОДИНОЧКА: HP x2.2 • УРОН x1.9 • АТАКИ x1.25 • ВРАГИ: -18% HP / -20% УРОН"
		2:
			return "МАЛЫЙ ОТРЯД: %s • ВРАГИ: -8%% HP / -10%% УРОН" % get_party_group_bonus_text()
		3:
			return "ПОЛНЫЙ ОТРЯД: %s • ВРАГИ: 100%%" % get_party_group_bonus_text()
		_:
			return ""

func get_party_roles_text() -> String:
	if party_roles.is_empty():
		return "нет"

	var names: Array[String] = []
	for role in party_roles:
		match role:
			"knight":
				names.append("Рыцарь")
			"ranger":
				names.append("Следопыт")
			"mage":
				names.append("Маг")
	return ", ".join(names)

func get_artifact(artifact_id: String) -> ArtifactData:
	var path: String = ARTIFACT_PATHS.get(artifact_id, "")
	if path.is_empty():
		push_warning("Unknown artifact id: %s" % artifact_id)
		return null

	var loaded := load(path)
	if loaded is ArtifactData:
		return loaded as ArtifactData

	push_warning("Could not load ArtifactData: %s" % path)
	return null

func has_artifact(artifact_id: String) -> bool:
	return artifact_ids.has(artifact_id)

func add_artifact(artifact_id: String) -> bool:
	if has_artifact(artifact_id):
		return false

	var artifact := get_artifact(artifact_id)
	if artifact == null:
		return false

	artifact_ids.append(artifact_id)
	clamp_party_health()
	return true

func remove_artifact(artifact_id: String) -> bool:
	var index: int = artifact_ids.find(artifact_id)
	if index < 0:
		return false
	artifact_ids.remove_at(index)
	clamp_party_health()
	return true

func get_available_artifact_ids(for_shop_stock: bool = false) -> Array[String]:
	var available: Array[String] = []
	for artifact_id in ARTIFACT_PATHS.keys():
		var id := String(artifact_id)
		if has_artifact(id):
			continue

		var artifact := get_artifact(id)
		if artifact == null or not artifact.general_pool:
			continue
		if artifact.target_role != "*" and not is_role_in_party(artifact.target_role):
			continue
		if id == "hermit_medallion" and get_party_size() != 1:
			continue
		if id == "oath_banner" and get_party_size() < 2:
			continue
		# Rewards for card IX are evaluated while cards_resolved == 8.
		# Only the actual VIII merchant stock is allowed that boundary.
		if id == "usurer_key" and cards_resolved >= CAMP_STOPS.SHOP_SLOT and not (for_shop_stock and cards_resolved == CAMP_STOPS.SHOP_SLOT):
			continue
		if id == "pilgrim_flask" and cards_resolved >= 12:
			continue
		available.append(id)
	return available

func add_random_available_artifact() -> String:
	var available := get_available_artifact_ids()
	if available.is_empty():
		return ""

	available.shuffle()
	var artifact_id := available[0]
	add_artifact(artifact_id)
	return artifact_id

func get_artifacts_for_role(role: String) -> Array[ArtifactData]:
	var result: Array[ArtifactData] = []
	for artifact_id in artifact_ids:
		var artifact := get_artifact(artifact_id)
		if artifact != null and (artifact.target_role == role or artifact.target_role == "*"):
			result.append(artifact)
	return result


func get_relic_effects(role: String) -> Dictionary:
	var effects := {}
	for artifact in get_artifacts_for_role(role):
		if not artifact.effect.is_empty():
			effects[artifact.effect] = artifact
	return effects


func get_artifact_synergies(role: String) -> PackedStringArray:
	var effects := get_relic_effects(role)
	var result := PackedStringArray()
	if effects.has("wounded_damage") and (effects.has("wounded_guard") or effects.has("first_kill_heal")):
		result.append("Кровавый билд · Сила при ранениях и шанс выжить.")
	if effects.has("cover_allies") and has_artifact("dead_mans_shield"):
		result.append("Щит отряда · укреплённый Рыцарь прикрывает союзников из Обороны.")
	if effects.has("first_cast_radius") and has_artifact("cracked_focus"):
		result.append("Пепельный взрыв · фокус и гримуар увеличивают радиус первого удара.")
	if effects.has("wizard_purse"):
		result.append("Ставка на золото · Метка и условия Волшебника помогают оплатить товары.")
	return result

func get_artifact_titles_text() -> String:
	if artifact_ids.is_empty():
		return "нет"

	var titles: Array[String] = []
	for artifact_id in artifact_ids:
		var artifact := get_artifact(artifact_id)
		if artifact != null:
			titles.append(artifact.title)

	return ", ".join(titles)

func get_hero_upgrade(upgrade_id: String) -> HeroUpgradeData:
	var path: String = HERO_UPGRADE_PATHS.get(upgrade_id, "")
	if path.is_empty():
		push_warning("Unknown hero upgrade id: %s" % upgrade_id)
		return null

	var loaded := load(path)
	if loaded is HeroUpgradeData:
		return loaded as HeroUpgradeData

	push_warning("Could not load HeroUpgradeData: %s" % path)
	return null

func has_hero_upgrade(upgrade_id: String) -> bool:
	return hero_upgrade_ids.has(upgrade_id)

func add_hero_upgrade(upgrade_id: String) -> bool:
	if has_hero_upgrade(upgrade_id):
		return false

	var upgrade := get_hero_upgrade(upgrade_id)
	if upgrade == null:
		return false

	hero_upgrade_ids.append(upgrade_id)
	clamp_party_health()
	return true

func get_hero_upgrades_for_role(role: String) -> Array[HeroUpgradeData]:
	var result: Array[HeroUpgradeData] = []
	for upgrade_id in hero_upgrade_ids:
		var upgrade := get_hero_upgrade(upgrade_id)
		if upgrade != null and upgrade.target_role == role:
			result.append(upgrade)
	return result

func get_hero_unit_data(role: String) -> UnitData:
	var path: String = HERO_UNIT_PATHS.get(role, "")
	if path.is_empty():
		push_warning("Unknown hero role: %s" % role)
		return null

	var loaded := load(path)
	if loaded is UnitData:
		return loaded as UnitData

	push_warning("Could not load hero UnitData: %s" % path)
	return null

func get_effective_hero_stats(role: String, raw_hp_delta: float = 0.0, preview_artifact: ArtifactData = null, preview_upgrade: HeroUpgradeData = null, joining: String = "", scar: bool = false) -> Dictionary:
	var count := get_party_size() + int(not joining.is_empty())
	var new_scar := scar and RESCUE_SCAR_DATA.has(joining) and not has_rescue_scar(joining)
	if not is_role_in_party(role) and (joining.is_empty() or role != joining):
		return {}

	var data := get_hero_unit_data(role)
	if data == null:
		return {}

	var base_hp := data.max_hp
	var base_damage := data.damage
	var base_attack_interval := data.attack_interval
	var base_attack_range := data.attack_range
	var base_minimum_range := data.minimum_range
	var base_splash_radius := data.splash_radius
	var base_splash_damage := data.splash_damage_multiplier
	var base_move_speed := data.move_speed

	var hp := base_hp + party_hp_bonus + raw_hp_delta
	var damage := base_damage + party_damage_bonus
	var attack_interval := base_attack_interval
	var attack_range := base_attack_range
	var minimum_range := base_minimum_range
	var splash_radius := base_splash_radius
	var splash_damage := base_splash_damage
	var move_speed := base_move_speed
	damage *= get_jack_damage_multiplier(role)

	# Append a candidate only to the local calculation, in the same order as a real claim.
	var upgrades := get_hero_upgrades_for_role(role)
	if preview_upgrade != null and preview_upgrade.target_role == role and not has_hero_upgrade(preview_upgrade.upgrade_id):
		upgrades.append(preview_upgrade)
	for upgrade in upgrades:
		hp += upgrade.hp_bonus
		damage *= upgrade.damage_multiplier
		attack_interval = maxf(0.2, attack_interval * upgrade.attack_interval_multiplier)
		attack_range += upgrade.attack_range_bonus
		minimum_range += upgrade.minimum_range_bonus
		splash_radius += upgrade.splash_radius_bonus
		splash_damage += upgrade.splash_damage_bonus
		move_speed *= upgrade.move_speed_multiplier

	# The offer preview uses the same calculation, without adding to artifact_ids.
	var artifacts := get_artifacts_for_role(role)
	if preview_artifact != null and not has_artifact(preview_artifact.artifact_id) and preview_artifact.target_role in [role, "*"]:
		artifacts.append(preview_artifact)
	for artifact in artifacts:
		hp += artifact.hp_bonus
		damage *= artifact.damage_multiplier
		attack_interval = maxf(0.2, attack_interval * artifact.attack_interval_multiplier)
		attack_range += artifact.attack_range_bonus
		minimum_range += artifact.minimum_range_bonus
		splash_radius += artifact.splash_radius_bonus
		splash_damage += artifact.splash_damage_bonus
		move_speed *= artifact.move_speed_multiplier
		if artifact.effect == "scar_strength" and role == protagonist_role:
			damage *= 1.0 + artifact.effect_value * minf(rescue_scar_roles.size() + int(new_scar), artifact.effect_threshold)
		if artifact.effect == "solo_damage" and count == 1:
			damage *= artifact.effect_value

	hp *= _hp_for_size(count)
	damage *= _damage_for_size(count)
	attack_interval = maxf(0.2, attack_interval * _attack_interval_for_size(count))
	move_speed *= _move_speed_for_size(count)
	if role == protagonist_role:
		hp -= get_total_protagonist_hp_penalty()
		if new_scar:
			hp -= get_rescue_scar_hp_penalty(joining)
		match starting_style:
			"blood_oath": move_speed *= 0.92
			"shadow_hunter": attack_range -= 10.0
			"ash_seer":
				splash_radius += 18.0
				damage *= 0.92
	hp = maxf(20.0, hp)
	damage = maxf(1.0, damage)

	return {
		"unit_name": data.unit_name,
		"role": role,
		"base_hp": base_hp,
		"hp": hp,
		"base_damage": base_damage,
		"damage": damage,
		"base_attack_interval": base_attack_interval,
		"attack_interval": attack_interval,
		"base_attack_rate": 1.0 / maxf(0.01, base_attack_interval),
		"attack_rate": 1.0 / maxf(0.01, attack_interval),
		"base_attack_range": base_attack_range,
		"attack_range": attack_range,
		"base_minimum_range": base_minimum_range,
		"minimum_range": minimum_range,
		"base_splash_radius": base_splash_radius,
		"splash_radius": splash_radius,
		"base_splash_damage": base_splash_damage,
		"splash_damage": splash_damage,
		"base_move_speed": base_move_speed,
		"move_speed": move_speed,
		"base_dps": base_damage / maxf(0.01, base_attack_interval),
		"dps": damage / maxf(0.01, attack_interval)
	}

func recruitment_preview(joining: String, scar: bool) -> String:
	if not can_recruit_companion(joining):
		return ""
	var hero := protagonist_role
	var before := get_hero_max_hp(hero)
	var after := float(get_effective_hero_stats(hero, 0.0, null, null, joining, scar).hp)
	var total := 0
	for member in Array(party_roles) + [joining]:
		total += ceili(get_effective_hero_stats(member, 0.0, null, null, joining, scar).hp)
	return "%s в отряде · %d героя\n%s, макс. HP %d → %d\nВсего макс. HP %d" % [
		_get_memory_role_name(joining), get_party_size() + 1, _get_memory_role_name(hero), ceili(before), ceili(after), total]


func get_hero_max_hp(role: String) -> float:
	return float(get_effective_hero_stats(role).get("hp", 0.0))

## Read-only projection for a fixed party, including one known development.
## Uses the combat formula before its multiplier, protagonist scars and HP floor.
func preview_max_hp_changes(party_hp_delta: float, upgrade_id: String = "") -> Dictionary:
	var changes := {}
	var upgrade: HeroUpgradeData = get_hero_upgrade(upgrade_id) if not upgrade_id.is_empty() else null
	for role in party_roles:
		var raw_delta := party_hp_delta
		if upgrade != null and upgrade.target_role == role and not has_hero_upgrade(upgrade_id):
			raw_delta += upgrade.hp_bonus
		changes[role] = {
			"before": get_hero_max_hp(role),
			"after": float(get_effective_hero_stats(role, raw_delta).get("hp", 0.0)),
		}
	return changes



func get_hero_current_hp(role: String) -> float:
	var maximum := get_hero_max_hp(role)
	return minf(float(hero_current_hp.get(role, maximum)), maximum)


func clamp_party_health() -> void:
	for role in party_roles:
		hero_current_hp[role] = get_hero_current_hp(role)


func change_hero_hp(role: String, amount: float) -> float:
	if not is_role_in_party(role):
		return 0.0
	var previous := get_hero_current_hp(role)
	var current := clampf(previous + amount, minf(1.0, previous), get_hero_max_hp(role))
	hero_current_hp[role] = current
	return current - previous


func record_battle_health(role: String, remaining_hp: float) -> void:
	if is_role_in_party(role):
		var maximum := get_hero_max_hp(role)
		hero_current_hp[role] = minf(remaining_hp if remaining_hp > 0.0 else maximum * DOWNED_HP_FRACTION, maximum)

func heal_party_after_victory(fraction: float = VICTORY_HEAL_FRACTION) -> void:
	for role in party_roles:
		# Short recovery between fights never lowers the victory safety net.
		var maximum := get_hero_max_hp(role)
		var recovered := get_hero_current_hp(role) + maximum * fraction
		hero_current_hp[role] = clampf(recovered, maximum * VICTORY_HP_FLOOR, maximum)

func get_available_hero_upgrade_ids_for_role(role: String) -> Array[String]:
	var available: Array[String] = []
	if not is_role_in_party(role):
		return available
	for upgrade_id_value in HERO_UPGRADE_PATHS.keys():
		var upgrade_id := String(upgrade_id_value)
		if has_hero_upgrade(upgrade_id):
			continue

		var upgrade := get_hero_upgrade(upgrade_id)
		if upgrade != null and upgrade.target_role == role:
			available.append(upgrade_id)

	return available

func get_hero_upgrade_titles_text() -> String:
	if hero_upgrade_ids.is_empty():
		return "нет"

	var titles: Array[String] = []
	for upgrade_id in hero_upgrade_ids:
		var upgrade := get_hero_upgrade(upgrade_id)
		if upgrade != null:
			titles.append(upgrade.title)

	return ", ".join(titles)

func get_role_upgrade_count(role: String) -> int:
	var count := 0
	for upgrade_id in hero_upgrade_ids:
		var upgrade := get_hero_upgrade(upgrade_id)
		if upgrade != null and upgrade.target_role == role:
			count += 1
	return count

func get_next_available_hero_upgrade_id(role: String) -> String:
	var available := get_available_hero_upgrade_ids_for_role(role)
	if available.is_empty():
		return ""

	available.sort()
	return available[0]

func can_claim_extra_hero_upgrade() -> bool:
	return extra_hero_upgrade_ids.size() < MAX_EXTRA_HERO_UPGRADES

func get_extra_upgrade_progress_text() -> String:
	return "%d/%d" % [extra_hero_upgrade_ids.size(), MAX_EXTRA_HERO_UPGRADES]

func get_next_extra_hero_upgrade_id(role: String) -> String:
	if not can_claim_extra_hero_upgrade():
		return ""
	return get_next_available_hero_upgrade_id(role)

func add_next_extra_hero_upgrade(role: String) -> String:
	var upgrade_id := get_next_extra_hero_upgrade_id(role)
	if upgrade_id.is_empty():
		return ""
	if not add_hero_upgrade(upgrade_id):
		return ""

	extra_hero_upgrade_ids.append(upgrade_id)
	return upgrade_id

func get_least_developed_extra_role() -> String:
	if not can_claim_extra_hero_upgrade():
		return ""

	var best_role := ""
	var best_count := 999

	for role in party_roles:
		if get_next_available_hero_upgrade_id(role).is_empty():
			continue

		var count := get_role_upgrade_count(role)
		if count < best_count:
			best_count = count
			best_role = role

	return best_role

func add_extra_upgrade_to_least_developed_role() -> String:
	var role := get_least_developed_extra_role()
	if role.is_empty():
		return ""
	return add_next_extra_hero_upgrade(role)

func get_last_hero_upgrade_id() -> String:
	if hero_upgrade_ids.is_empty():
		return ""
	return hero_upgrade_ids[hero_upgrade_ids.size() - 1]

func remove_last_hero_upgrade() -> String:
	var upgrade_id := get_last_hero_upgrade_id()
	if upgrade_id.is_empty():
		return ""

	hero_upgrade_ids.remove_at(hero_upgrade_ids.size() - 1)
	var extra_index := extra_hero_upgrade_ids.find(upgrade_id)
	if extra_index >= 0:
		extra_hero_upgrade_ids.remove_at(extra_index)
	return upgrade_id

func clear_wizard_debt() -> void:
	if wizard_debt_active:
		record_wizard_memory("debt_cleared")
	wizard_debt_active = false

func is_major_upgrade_due_for_active_card() -> bool:
	return major_upgrade_due(get_active_card())

func major_upgrade_due(card: RunCardData) -> bool:
	if card == null or card.resolution_type != "combat" or card.card_id == BOSS_CARD_ID:
		return false
	if card.tier < 0 or card.tier > 2:
		return false
	if claimed_upgrade_tiers.has(card.tier):
		return false

	for role in party_roles:
		if not get_next_available_hero_upgrade_id(role).is_empty():
			return true

	return false

func _build_party_upgrade_offer() -> Array[String]:
	var result: Array[String] = []
	if party_roles.is_empty():
		return result

	if party_roles.size() == 1:
		var solo_available := get_available_hero_upgrade_ids_for_role(party_roles[0])
		solo_available.shuffle()
		for upgrade_id in solo_available:
			if result.size() >= 3:
				break
			result.append(upgrade_id)
		return result

	var leftovers: Array[String] = []
	for role in party_roles:
		var available := get_available_hero_upgrade_ids_for_role(role)
		if available.is_empty():
			continue
		available.shuffle()
		result.append(available[0])
		for index in range(1, available.size()):
			leftovers.append(available[index])

	leftovers.shuffle()
	for upgrade_id in leftovers:
		if result.size() >= 3:
			break
		result.append(upgrade_id)

	return result

func get_major_upgrade_offer_ids() -> Array[String]:
	if not is_major_upgrade_due_for_active_card():
		current_major_upgrade_offer_ids.clear()
		return []

	if not current_major_upgrade_offer_ids.is_empty():
		return current_major_upgrade_offer_ids.duplicate()

	current_major_upgrade_offer_ids = _build_party_upgrade_offer()
	return current_major_upgrade_offer_ids.duplicate()

func claim_major_upgrade(upgrade_id: String) -> bool:
	if not is_major_upgrade_due_for_active_card():
		return false

	var offer := get_major_upgrade_offer_ids()
	if not offer.has(upgrade_id):
		return false
	if not add_hero_upgrade(upgrade_id):
		return false

	var card := get_active_card()
	if card != null and not claimed_upgrade_tiers.has(card.tier):
		claimed_upgrade_tiers.append(card.tier)

	current_major_upgrade_offer_ids.clear()
	current_bonus_upgrade_offer_ids.clear()
	return true

func get_bonus_upgrade_offer_ids() -> Array[String]:
	if not can_claim_extra_hero_upgrade():
		current_bonus_upgrade_offer_ids.clear()
		return []

	if not current_bonus_upgrade_offer_ids.is_empty():
		return current_bonus_upgrade_offer_ids.duplicate()

	current_bonus_upgrade_offer_ids = _build_party_upgrade_offer()
	return current_bonus_upgrade_offer_ids.duplicate()

func claim_bonus_upgrade(upgrade_id: String) -> bool:
	if not can_claim_extra_hero_upgrade():
		return false

	var offer := get_bonus_upgrade_offer_ids()
	if not offer.has(upgrade_id):
		return false
	if not add_hero_upgrade(upgrade_id):
		return false

	extra_hero_upgrade_ids.append(upgrade_id)
	current_bonus_upgrade_offer_ids.clear()
	return true

func get_card(card_id: String) -> RunCardData:
	# The F6 Armory candidate borrows a registered ID only in its own profile.
	if OS.is_debug_build() and is_inside_tree():
		var session := get_tree().root.get_node_or_null("QAHubSession")
		if is_instance_valid(session) and session.has_method("kennels_trial_card"):
			var candidate: RunCardData = session.kennels_trial_card(card_id)
			if candidate != null:
				return candidate
		if is_instance_valid(session) and session.has_method("armory_trial_card"):
			var candidate: RunCardData = session.armory_trial_card(card_id)
			if candidate != null:
				return candidate
	var path: String = CARD_PATHS.get(card_id, "")
	if path.is_empty():
		push_warning("Unknown run card id: %s" % card_id)
		return null

	var loaded := load(path)
	if loaded is RunCardData:
		return loaded as RunCardData

	push_warning("Could not load RunCardData: %s" % path)
	return null

func get_active_card() -> RunCardData:
	if active_card_id.is_empty():
		return null
	return get_card(active_card_id)

func has_active_card() -> bool:
	return not active_card_id.is_empty()

func is_boss_due() -> bool:
	return cards_resolved >= ACT_CARD_TARGET and not boss_defeated

func get_progress_text() -> String:
	if is_boss_due() or active_card_id == BOSS_CARD_ID:
		return "БОСС"
	return "КАРТА %d/%d" % [mini(cards_resolved + 1, ACT_CARD_TARGET), ACT_CARD_TARGET]

func _schedule_wizard_meddling() -> void:
	wizard_meddling_slots.clear()

	if WIZARD_MEDDLING_PER_RUN <= 0:
		return

	var mid_slot := 4 + randi_range(0, 2)
	var late_slot := 8 + randi_range(0, 2)
	wizard_meddling_slots.append(mid_slot)

	if WIZARD_MEDDLING_PER_RUN > 1:
		wizard_meddling_slots.append(late_slot)

func _schedule_wizard_marks() -> void:
	wizard_mark_slots.clear()
	if WIZARD_MARKS_PER_RUN <= 0:
		return

	wizard_mark_slots.append(1 + randi_range(0, 1))
	if WIZARD_MARKS_PER_RUN > 1:
		wizard_mark_slots.append(6 + randi_range(0, 2))

func _prepare_wizard_mark_if_due() -> void:
	if not wizard_mark_card_id.is_empty() or wizard_mark_danger_active:
		return
	if not active_card_id.is_empty() or is_boss_due():
		return
	if current_offer_ids.size() < 2:
		return
	if not wizard_mark_slots.has(cards_resolved):
		return
	if wizard_mark_consumed_slots.has(cards_resolved):
		return
	if wizard_meddling_pending or wizard_wager_pending:
		return

	var offer_index: int = randi_range(0, current_offer_ids.size() - 1)
	wizard_mark_card_id = current_offer_ids[offer_index]
	wizard_mark_consumed_slots.append(cards_resolved)

func _schedule_wizard_wagers() -> void:
	wizard_wager_slots.clear()

	if WIZARD_WAGERS_PER_RUN <= 0:
		return

	wizard_wager_slots.append(2 + randi_range(0, 1))
	if WIZARD_WAGERS_PER_RUN > 1:
		wizard_wager_slots.append(7)

func can_hold_offer_card(card_id: String) -> bool:
	if fate_hold_used or not held_card_id.is_empty():
		return false
	if not active_card_id.is_empty() or is_boss_due():
		return false
	if cards_resolved > 9:
		return false
	if current_offer_ids.size() < 2 or not current_offer_ids.has(card_id):
		return false
	return card_id != BOSS_CARD_ID

func hold_offer_card(card_id: String) -> bool:
	if not can_hold_offer_card(card_id):
		return false

	fate_hold_used = true
	held_card_id = card_id
	held_card_return_at = cards_resolved + FATE_HOLD_DELAY

	if wizard_mark_card_id == card_id:
		record_wizard_memory("wizard_mark_decline", card_id)
		_register_defiance_refusal()
		wizard_mark_card_id = ""

	return true

func is_card_held(card_id: String) -> bool:
	return not held_card_id.is_empty() and held_card_id == card_id

func has_held_card() -> bool:
	return not held_card_id.is_empty()

func get_held_card_title() -> String:
	if held_card_id.is_empty():
		return ""
	var card := get_card(held_card_id)
	return card.title if card != null else ""

func is_wizard_marked_card(card_id: String) -> bool:
	return not wizard_mark_card_id.is_empty() and wizard_mark_card_id == card_id

func get_offer_cards() -> Array[RunCardData]:
	_ensure_current_offers()

	var cards: Array[RunCardData] = []
	for card_id in current_offer_ids:
		var card := get_card(card_id)
		if card != null:
			cards.append(card)
	return cards


func _ensure_current_offers() -> void:
	if not active_card_id.is_empty():
		current_offer_ids.clear()
		current_offer_ids.append(active_card_id)
		return

	if not current_offer_ids.is_empty():
		_prepare_wizard_meddling_if_due()
		_prepare_wizard_wager_if_due()
		_prepare_wizard_mark_if_due()
		return

	if is_boss_due():
		current_offer_ids.clear()
		current_offer_ids.append(BOSS_CARD_ID)
		return

	var tier := mini(int(cards_resolved / 4), 2)
	var slot_in_tier := cards_resolved % 4
	var tier_candidates: Array[String] = []

	for card_id in remaining_card_ids:
		var card := get_card(card_id)
		if card != null and card.tier == tier and is_card_eligible(card_id):
			tier_candidates.append(card_id)

	var candidates: Array[String] = []
	var forced_slot := forced_combat_slots[tier] if tier < forced_combat_slots.size() else 0

	if slot_in_tier < forced_slot:
		for card_id in tier_candidates:
			if not _is_combat_card_id(card_id):
				candidates.append(card_id)
	elif slot_in_tier == forced_slot:
		for card_id in tier_candidates:
			if _is_combat_card_id(card_id):
				candidates.append(card_id)
	else:
		candidates = tier_candidates.duplicate()

	if candidates.size() < 2:
		candidates = tier_candidates.duplicate()

	if candidates.size() < 2:
		candidates.clear()
		for card_id in remaining_card_ids:
			if is_card_eligible(card_id):
				candidates.append(card_id)

	candidates.shuffle()

	var returning_held_id: String = ""
	if not held_card_id.is_empty() and held_card_return_at >= 0 and cards_resolved >= held_card_return_at:
		var held_card := get_card(held_card_id)
		# The Fate Hold can never replace a mandatory combat choice with
		# an event. Keep the actual held card for the very next deal instead;
		# this is an exceptional +1 delay, not a discarded or new card.
		if slot_in_tier == forced_slot and held_card != null and held_card.resolution_type != "combat":
			held_card_return_at = cards_resolved + 1
		else:
			returning_held_id = held_card_id
			held_card_id = ""
			held_card_return_at = -1
			record_wizard_memory("held_card_return", returning_held_id)

	if not returning_held_id.is_empty():
		# A Fate-held card must return, even if it is outside the current tier.
		current_offer_ids.append(returning_held_id)
		candidates.erase(returning_held_id)
		if not candidates.is_empty():
			current_offer_ids.append(_pick_deal_candidate(candidates, returning_held_id))
	else:
		var offer_count := mini(2, candidates.size())
		for index in range(offer_count):
			var picked := _pick_deal_candidate(candidates, current_offer_ids[0] if not current_offer_ids.is_empty() else "")
			current_offer_ids.append(picked)
			candidates.erase(picked)

	_prepare_wizard_meddling_if_due(returning_held_id)
	_prepare_wizard_wager_if_due()
	_prepare_wizard_mark_if_due()

func _prepare_wizard_wager_if_due() -> void:
	if wizard_wager_pending:
		return
	if not active_card_id.is_empty() or is_boss_due():
		return
	if current_offer_ids.size() < 2:
		return
	if not wizard_wager_slots.has(cards_resolved):
		return
	if wizard_wager_consumed_slots.has(cards_resolved):
		return
	if wizard_meddling_pending:
		return

	if wizard_debt_active:
		wizard_wager_consumed_slots.append(cards_resolved)
		return

	wizard_wager_pending = true

func has_pending_wizard_wager() -> bool:
	return wizard_wager_pending and not wizard_debt_active



func accept_pending_wizard_wager() -> bool:
	if not has_pending_wizard_wager():
		return false

	activate_wizard_debt()
	sacrifice_order_ready = true
	wizard_wagers_accepted += 1
	record_wizard_memory("wager_accept")
	_consume_pending_wizard_wager()
	return true

func _register_defiance_refusal() -> void:
	if defiance_order_ready:
		return

	defiance_refusal_count += 1
	if defiance_refusal_count < 2:
		return

	defiance_refusal_count = 0
	defiance_order_ready = true
	record_wizard_memory("defiance_ready")

func has_defiance_order_for_next_battle() -> bool:
	return defiance_order_ready

func consume_defiance_order_for_battle() -> bool:
	if not defiance_order_ready:
		return false
	defiance_order_ready = false
	return true

func has_sacrifice_order_for_next_battle() -> bool:
	return sacrifice_order_ready

func consume_sacrifice_order_for_battle() -> bool:
	if not sacrifice_order_ready:
		return false
	sacrifice_order_ready = false
	return true


func decline_pending_wizard_wager() -> bool:
	if not wizard_wager_pending:
		return false

	wizard_wagers_declined += 1
	record_wizard_memory("wager_decline")
	_register_defiance_refusal()
	_consume_pending_wizard_wager()
	return true

func _consume_pending_wizard_wager() -> void:
	if not wizard_wager_consumed_slots.has(cards_resolved):
		wizard_wager_consumed_slots.append(cards_resolved)
	wizard_wager_pending = false

func _prepare_wizard_meddling_if_due(protected_return_id: String = "") -> void:
	if wizard_meddling_pending:
		return
	if not active_card_id.is_empty() or is_boss_due():
		return
	if current_offer_ids.size() < 2:
		return
	if not wizard_meddling_slots.has(cards_resolved):
		return
	if wizard_meddling_consumed_slots.has(cards_resolved):
		return

	var offer_indices: Array[int] = [0, 1]
	offer_indices.shuffle()

	for offer_index in offer_indices:
		var original_id := current_offer_ids[offer_index]
		# The promised Fate Hold return cannot disappear into a Wizard replacement.
		if original_id == protected_return_id:
			continue
		var original_card := get_card(original_id)
		if original_card == null:
			continue

		var replacements: Array[String] = []
		for candidate_id in remaining_card_ids:
			if not is_card_eligible(candidate_id):
				continue
			if current_offer_ids.has(candidate_id):
				continue

			var candidate_card := get_card(candidate_id)
			if candidate_card == null:
				continue
			if candidate_card.tier != original_card.tier:
				continue
			if candidate_card.resolution_type != original_card.resolution_type:
				continue

			replacements.append(candidate_id)

		if replacements.is_empty():
			continue

		replacements.shuffle()
		wizard_meddling_pending = true
		wizard_meddling_offer_index = offer_index
		wizard_meddling_original_id = original_id
		wizard_meddling_replacement_id = _pick_deal_candidate(replacements, current_offer_ids[1 - offer_index])
		return

	wizard_meddling_consumed_slots.append(cards_resolved)

func has_pending_wizard_meddling() -> bool:
	return (
		wizard_meddling_pending
		and wizard_meddling_offer_index >= 0
		and wizard_meddling_offer_index < current_offer_ids.size()
		and not wizard_meddling_replacement_id.is_empty()
	)

func get_pending_wizard_meddling_index() -> int:
	return wizard_meddling_offer_index if has_pending_wizard_meddling() else -1

func apply_pending_wizard_meddling() -> Dictionary:
	if not has_pending_wizard_meddling():
		return {}

	var offer_index := wizard_meddling_offer_index
	if current_offer_ids[offer_index] != wizard_meddling_original_id:
		_clear_pending_wizard_meddling()
		return {}

	var old_card_id := wizard_meddling_original_id
	var new_card_id := wizard_meddling_replacement_id
	current_offer_ids[offer_index] = new_card_id

	if not wizard_meddling_consumed_slots.has(cards_resolved):
		wizard_meddling_consumed_slots.append(cards_resolved)

	_clear_pending_wizard_meddling()

	return {
		"offer_index": offer_index,
		"old_card_id": old_card_id,
		"new_card_id": new_card_id
	}

func _clear_pending_wizard_meddling() -> void:
	wizard_meddling_pending = false
	wizard_meddling_offer_index = -1
	wizard_meddling_original_id = ""
	wizard_meddling_replacement_id = ""

# Keep mandatory combat, act tiers, Fate Hold and same-kind Wizard replacements
# authoritative: this helper only ranks the candidates already allowed.
# Incoming shuffle breaks ties, preserving run-to-run variation.
func _pick_deal_candidate(candidate_ids: Array[String], paired_id: String = "") -> String:
	var best_id := ""
	var best_score := -99999
	var paired: RunCardData = get_card(paired_id) if not paired_id.is_empty() else null

	for candidate_id in candidate_ids:
		var card := get_card(candidate_id)
		if card == null:
			continue
		var score := 0
		# Offer a battle and an event side-by-side where the slot permits.
		if paired != null and card.resolution_type != paired.resolution_type:
			score += 16
		for offset in range(mini(RECENT_DEAL_MEMORY, resolved_card_ids.size())):
			var previous_id := resolved_card_ids[resolved_card_ids.size() - 1 - offset]
			var previous := get_card(previous_id)
			if previous == null:
				continue
			var weight := RECENT_DEAL_MEMORY - offset
			if card.resolution_type == previous.resolution_type:
				score -= 2 * weight
			if card.type_label == previous.type_label:
				score -= weight
		if score > best_score:
			best_score = score
			best_id = candidate_id

	return best_id if not best_id.is_empty() else candidate_ids[0]


func _is_combat_card_id(card_id: String) -> bool:
	var card := get_card(card_id)
	return card != null and card.resolution_type == "combat"


func choose_card(card_id: String) -> bool:
	if not is_card_eligible(card_id):
		return false
	if active_card_id == card_id:
		if not last_battle_won:
			record_wizard_memory("battle_retry", card_id)
		return true

	if not active_card_id.is_empty():
		return false

	_ensure_current_offers()
	if not current_offer_ids.has(card_id):
		push_warning("Attempted to choose card outside the current offer: %s" % card_id)
		return false

	active_rejected_card_id = ""
	var chose_marked_card: bool = card_id == wizard_mark_card_id
	for offered_id in current_offer_ids:
		var remaining_index := remaining_card_ids.find(offered_id)
		if remaining_index >= 0:
			remaining_card_ids.remove_at(remaining_index)

		if offered_id != card_id and offered_id != held_card_id:
			rejected_card_ids.append(offered_id)
			if active_rejected_card_id.is_empty():
				active_rejected_card_id = offered_id

	if card_id == held_card_id:
		held_card_id = ""
		held_card_return_at = -1

	if chose_marked_card:
		var mark_reward := get_wizard_mark_gold_reward()
		gold += mark_reward
		wizard_mark_danger_active = true
		record_wizard_memory("wizard_mark_accept", str(mark_reward))
	elif not wizard_mark_card_id.is_empty():
		record_wizard_memory("wizard_mark_decline", wizard_mark_card_id)
		_register_defiance_refusal()
	wizard_mark_card_id = ""

	active_card_id = card_id
	current_offer_ids.clear()

	var card := get_active_card()
	if card != null and card.resolution_type == "combat":
		select_encounter(card.target_path)

	return true


func complete_active_card() -> void:
	var card := get_active_card()
	if card == null:
		push_warning("No active run card to complete.")
		return

	resolved_card_ids.append(card.card_id)
	# Only a resolved victorious battle may yield a witness or document.
	# All card identities, encounter rewards and forced combat windows stay intact.
	if card.resolution_type == "combat" and last_battle_won:
		for fact_id in CASTLE_COMBAT_FACTS.get(card.card_id, []):
			record_castle_fact(String(fact_id), card.card_id)
	# A1V2 only observes confirmed outcomes; failed combat earns no memory.
	if card.resolution_type != "combat" or last_battle_won:
		preload("res://scripts/memory/memory_profile.gd").instance().resolved(
			protagonist_role, 13 if card.card_id == BOSS_CARD_ID else cards_resolved + 1,
			castle_memory_facts, card.card_id == BOSS_CARD_ID and last_battle_won,
			str(cards_resolved) + ":" + card.card_id)
	if card.card_id != BOSS_CARD_ID:
		fate_choice_history.append({
			"chosen": card.card_id,
			"rejected": active_rejected_card_id,
		})

	if card.card_id == BOSS_CARD_ID:
		boss_defeated = true
	else:
		cards_resolved += 1
		camp_stop = CAMP_STOPS.open(self, cards_resolved)
		if cards_resolved >= 6 and get_wizard_memory_count("solo_endurance") == 0 and get_party_size() == 1 and not is_deliberate_loner() and wizard_memory_pending_event.is_empty():
			record_wizard_memory("solo_endurance")

	if card.resolution_type == "combat":
		deals_survived += 1
		wizard_mark_danger_active = false

	pending_wager_artifact_id = ""
	active_card_id = ""
	active_rejected_card_id = ""
	current_offer_ids.clear()
	selected_encounter_path = DEFAULT_ENCOUNTER_PATH
	clamp_party_health()

func get_fate_choice_history_entry(index: int) -> Dictionary:
	if index < 0:
		return {}
	if index < fate_choice_history.size():
		return fate_choice_history[index]

	# Compatibility for runs already in progress when fate-choice history was
	# introduced. Normal Act 1 pair choices keep rejected/resolved order aligned.
	if index < resolved_card_ids.size():
		var rejected_id := ""
		if index < rejected_card_ids.size():
			rejected_id = rejected_card_ids[index]
		return {
			"chosen": resolved_card_ids[index],
			"rejected": rejected_id,
		}
	return {}


func get_fate_milestone_due() -> int:
	for milestone in [4, 8, 12]:
		if cards_resolved >= milestone and fate_spread_last_milestone_shown < milestone:
			return milestone
	return 0


func mark_fate_milestone_shown(milestone: int) -> void:
	fate_spread_last_milestone_shown = maxi(fate_spread_last_milestone_shown, milestone)


func select_encounter(encounter_path: String) -> void:
	selected_encounter_path = encounter_path


func is_run_complete() -> bool:
	return boss_defeated or run_failed


func can_offer_last_deal() -> bool:
	return not last_deal_used and not last_deal_pending and not run_failed

func begin_last_deal() -> bool:
	if not can_offer_last_deal():
		return false

	last_deal_pending = true
	last_deal_offer_artifact_id = ""
	if not artifact_ids.is_empty():
		var index: int = randi_range(0, artifact_ids.size() - 1)
		last_deal_offer_artifact_id = artifact_ids[index]
	return true

func get_last_deal_price_text() -> String:
	if not last_deal_offer_artifact_id.is_empty():
		var artifact: ArtifactData = get_artifact(last_deal_offer_artifact_id)
		if artifact != null:
			return "ЦЕНА: %s\nВолшебник заберёт реликвию навсегда." % artifact.title
		return "ЦЕНА: ОДНА РЕЛИКВИЯ"
	return "ЦЕНА: КЛЕЙМО СДЕЛКИ\n-%d макс. HP протагониста до конца забега." % int(get_last_deal_hp_cost())

func get_last_deal_hp_cost() -> float:
	return CHARTER.DEBT_HP_COST if CHARTER.oath_applies(oath_rank, 4) else 15.0

func accept_last_deal() -> bool:
	if not last_deal_pending or last_deal_used:
		return false
	var save := RUN_SAVE.instance()
	var before: Dictionary = save.snapshot(self).state

	if not last_deal_offer_artifact_id.is_empty():
		var artifact: ArtifactData = get_artifact(last_deal_offer_artifact_id)
		var artifact_title: String = artifact.title if artifact != null else "реликвия"
		if not remove_artifact(last_deal_offer_artifact_id):
			return false
		last_deal_payment_text = "Отдана реликвия: %s" % artifact_title
	else:
		var payment := get_last_deal_hp_cost()
		last_deal_hp_penalty += payment
		last_deal_payment_text = "Клеймо сделки: -%d макс. HP" % int(payment)
	
	last_deal_used = true
	last_deal_pending = false
	last_deal_offer_artifact_id = ""
	clamp_party_health()
	record_wizard_memory("last_deal_accept")
	if has_active_card() and not save.write_slot(self, RUN_SAVE.BATTLE):
		save.restore_values(self, before)
		return false
	return true

func end_run_in_defeat(reason: String) -> bool:
	if run_failed:
		# Already computed; retrying persistence must not record defeat again.
		return RUN_SAVE.instance().write_slot(self)
	last_deal_pending = false
	last_deal_offer_artifact_id = ""
	run_failed = true
	run_end_reason = reason
	record_wizard_memory("run_defeat", active_card_id)
	return RUN_SAVE.instance().write_slot(self)

func refuse_last_deal(reason: String) -> bool:
	if not run_failed:
		record_wizard_memory("last_deal_refuse", active_card_id)
	return end_run_in_defeat(reason)

func resolve_whispering_well() -> void:
	whispering_well_resolved = true

func activate_wizard_debt() -> void:
	wizard_debt_active = true


func get_enemy_damage_multiplier() -> float:
	var danger_multiplier := 1.0
	if wizard_debt_active:
		danger_multiplier += 0.25
	if wizard_mark_danger_active:
		danger_multiplier += WIZARD_MARK_ENEMY_DAMAGE_BONUS
	return get_enemy_base_damage_multiplier() * danger_multiplier * (1.0 + get_oath_enemy_bonus())

func get_oath_enemy_bonus() -> float:
	var encounter_id := selected_encounter_path.get_file().get_basename()
	if CHARTER.oath_applies(oath_rank, 3) and encounter_id in CHARTER.BLACK_DECK:
		return CHARTER.BLACK_DECK_BONUS
	return 0.0

func get_wizard_mark_gold_reward() -> int:
	# Same explicit +15% enemy damage risk, with a better later-act payout.
	return WIZARD_MARK_GOLD_REWARD + WIZARD_MARK_GOLD_PER_TIER * mini(int(cards_resolved / 4), 2)


func get_wizard_deal_line() -> String:
	# Contextual dialogue only, not a new hidden rule or Wizard action.
	if not active_card_id.is_empty() or is_boss_due() or cards_resolved < 2:
		return ""
	if wizard_mark_danger_active:
		return "Моя печать всё ещё на тебе. Следующий бой это почувствует."
	# Three discreet callbacks during Act 1: the Wizard recognizes the
	# *actually rejected* card from the Fate Spread, never a future/hidden card.
	# Flavor only: no card returns to the deck and no mechanical debt is added.
	if cards_resolved == 3 or cards_resolved == 7 or cards_resolved == 11:
		if not fate_choice_history.is_empty():
			var latest_choice: Dictionary = fate_choice_history.back()
			var rejected_id: String = str(latest_choice.get("rejected", ""))
			if not rejected_id.is_empty():
				var rejected_card := get_card(rejected_id)
				if rejected_card != null:
					match cards_resolved:
						3:
							return "«%s» ушла в сброс. В этом замке ничего не забывают." % rejected_card.title
						7:
							return "Ты прошёл мимо «%s». Мои карты помнят и отказы." % rejected_card.title
						11:
							return "«%s» тоже могла стать твоей судьбой. Уже близко к концу." % rejected_card.title
	if cards_resolved == 4 or cards_resolved == 8:
		var avoided := 0
		for entry in fate_choice_history:
			var left := str(entry.get("rejected",""))
			if left.is_empty(): continue
			var other := get_card(left)
			var chosen := get_card(str(entry.get("chosen","")))
			if other != null and chosen != null and other.resolution_type == "combat" and chosen.resolution_type != "combat":
				avoided += 1
		if avoided >= 3:
			return "Уже %d раза мимо драки. Меч хоть из ножен выходит?" % avoided if avoided < 5 else "Столько обходных троп… Ты сам их протоптал?"
		if artifact_ids.size() >= 4:
			return "У тебя уже целая сокровищница. А я всё жду одной ошибки."
	if resolved_card_ids.size() >= 2:
		var latest := get_card(resolved_card_ids[resolved_card_ids.size() - 1])
		var before := get_card(resolved_card_ids[resolved_card_ids.size() - 2])
		if latest != null and before != null and latest.resolution_type == before.resolution_type:
			if latest.resolution_type == "combat":
				return "Два боя подряд? Похоже, тебе нравится звук ломающихся костей." if cards_resolved % 2 == 0 else "Опять бой. Мои солдаты почти успели к тебе привыкнуть."
			return "Всё торгуешься с судьбой? Смерть тоже умеет считать сдачу." if cards_resolved % 2 == 0 else "Столько разговоров, столько сделок. А цена всегда найдётся."
	if get_party_size() == 1 and cards_resolved >= 6:
		return "Упрямо идёшь один. У стола длинная память."
	if get_party_size() == 3 and cards_resolved >= 8:
		return "Теперь вас трое. Посмотрим, останетесь ли вы вместе."
	return ""


func get_reward_multiplier() -> int:
	return 2 if wizard_debt_active else 1



func get_run_condition_text() -> String:
	var conditions: Array[String] = []
	if oath_rank > 0:
		conditions.append(CHARTER.OATHS[oath_rank][0])
	if wizard_debt_active:
		conditions.append("ДОЛГ ВОЛШЕБНИКУ")
	if wizard_mark_danger_active:
		conditions.append("ПЕЧАТЬ: ВРАГИ +15%")
	if sacrifice_order_ready:
		conditions.append("ЖЕРТВА ГОТОВА")
	if defiance_order_ready:
		conditions.append("НЕПОВИНОВЕНИЕ ГОТОВО")
	if not held_card_id.is_empty():
		conditions.append("КАРТА УДЕРЖАНА")
	return " • ".join(conditions)

func get_wizard_wager_history_text() -> String:
	if wizard_wagers_accepted == 0 and wizard_wagers_declined == 0:
		return "ставок ещё не было"
	return "принято %d • отклонено %d" % [wizard_wagers_accepted, wizard_wagers_declined]

func record_wizard_memory(event_id: String, detail: String = "") -> void:
	if event_id.is_empty():
		return

	var count := int(wizard_memory_counts.get(event_id, 0)) + 1
	wizard_memory_counts[event_id] = count
	wizard_memory_pending_event = event_id
	wizard_memory_pending_detail = detail

func get_wizard_memory_count(event_id: String) -> int:
	return int(wizard_memory_counts.get(event_id, 0))

func consume_wizard_memory_line() -> String:
	if wizard_memory_pending_event.is_empty():
		return ""

	var event_id := wizard_memory_pending_event
	var detail := wizard_memory_pending_detail
	wizard_memory_pending_event = ""
	wizard_memory_pending_detail = ""
	return _build_wizard_memory_line(event_id, detail)


func _build_wizard_memory_line(event_id: String, detail: String) -> String:
	var count := get_wizard_memory_count(event_id)

	match event_id:
		"wager_accept":
			if count > 1:
				return "Снова согласился на мою ставку. Начинаю думать, что боль тебе нравится."
			return "Ты принял мою ставку. Запомню эту тягу к плохим решениям."
		"wager_decline":
			if count > 1:
				return "Опять отказался. Осторожность уже становится твоей любимой картой."
			return "Ты отказался от моей ставки. Какая неожиданная привязанность к собственной шкуре."
		"companion_recruited":
			return _get_recruited_memory_line(detail, count)
		"companion_lost":
			return _get_lost_memory_line(detail, count)
		"debt_cleared":
			if count > 1:
				return "Ты снова нашёл лазейку из моего долга. Они имеют привычку заканчиваться."
			return "Сжёг мой долг вместе с картой? Хорошо. Я запомнил."
		"battle_defeat":
			if count > 2:
				return "Ещё одно поражение. Странно, что упрямство до сих пор держится лучше твоего отряда."
			if count > 1:
				return "Ты уже знаешь этот вкус поражения. И всё равно возвращаешься."
			return "Я видел, как ты проиграл. Не переживай — стол тоже видел."
		"battle_retry":
			if count > 1:
				return "Опять за ту же карту? Упрямство — почти стратегия."
			return "Вернулся к той же карте после поражения. Вот это я уважаю. Почти."
		"greed":
			if count > 1:
				return "Снова золото. Некоторые привычки переживают даже переписанную жизнь."
			return "Ты выбрал золото, когда мог выбрать силу. Очень человечески."
		"rescue_scar":
			match detail:
				"knight":
					return "Ты разорвал его цепи. Забавно, что след от них теперь носишь ты."
				"ranger":
					return "Ты вернулся за Следопытом. Дорога всё-таки взяла с тебя плату."
				"mage":
					# Older result saves have the last resolved card but no Altar outcome.
					var altar := get_event_outcome("black_altar")
					if altar == "rescue_blood" or (altar.is_empty() and not resolved_card_ids.is_empty() and resolved_card_ids.back() == "black_altar"):
						return "Круг погас на камне. А на твоей коже всё ещё горит."
					return "Маг выбрался из колодца. Шёпот, кажется, выбрался вместе с ним."
				_:
					return "Ты спас чужую жизнь и оставил цену на собственной коже."
		"deliberate_loner":
			if count > 1:
				return "По-прежнему один. Последовательность — редкая форма жестокости."
			return "Теперь понимаю. Ты не исправляешь прошлое — ты убираешь из него свидетелей."
		"solo_endurance":
			return "Шесть карт, а рядом всё ещё пусто. Не одиночество, конечно. Стратегия."
		"sacrifice_order":
			if count > 1:
				return "Снова «Жертва». Мне нравится, как быстро плохая идея становится привычкой."
			return "Ты выбрал «Жертву». Наконец-то приказ, который понимает цену победы."
		"last_deal_accept":
			return "Ты уже умер за этим столом один раз. Не заставляй меня продавать тебе вторую смерть — её не будет."
		"last_deal_refuse":
			return "Вот и всё. Даже упрямство иногда заканчивается раньше партии."
		"held_card_return":
			return "Я придержал её, как ты просил. Не заставляй меня думать, что это было зря."
		"wizard_mark_accept":
			return "Ты выбрал карту с моей печатью. %s монет уже твои. Следующий бой тоже теперь немного мой." % detail
		"wizard_mark_decline":
			return "Не понравилась моя печать? Какая неожиданная осторожность."
		"defiance_ready":
			return "Дважды сказал мне «нет». Хорошо. В следующем бою попробуй приказать так, будто стол принадлежит тебе."
		"defiance_order":
			return "Неповиновение? Какая трогательная попытка пережить меня назло."
		"run_defeat":
			return "Стол закрылся. Эта версия жизни закончилась здесь."
		_:
			return ""

func _get_recruited_memory_line(role: String, count: int) -> String:
	if role == "mage" and get_event_outcome("black_altar") == "rescue_gold":
		return "Тридцать пять монет за Мага. А ведь ты даже не торговался."
	if role == "mage" and get_event_outcome("whispering_well") == "rescue_gold":
		return "За Мага ты отдал двадцать пять монет. Сколько он отдаст за тебя?"
	var role_name := _get_memory_role_name(role)
	if count > 1:
		return "Снова кого-то тащишь за собой. На этот раз — %s." % role_name
	match role:
		"knight":
			return "Рыцаря ты всё-таки поднял. Посмотрим, не пожалеешь ли о спасённой жизни."
		"ranger":
			return "Следопыт снова идёт рядом. В прошлой жизни это тоже казалось хорошей идеей."
		"mage":
			return "Маг спасён. Любопытно, чью судьбу пришлось сдвинуть ради его."
		_:
			return "%s присоединился. Я запомню, кого ты решил спасти." % role_name

func _get_lost_memory_line(role: String, count: int) -> String:
	if role == "mage" and get_event_outcome("black_altar") == "abandon_loot":
		return "Сорок монет. Ты успел их пересчитать, пока он ещё дышал?"
	if role == "mage" and get_event_outcome("whispering_well") == "leave_lost":
		return "Когда ты отвернулся, он ещё держался за край."
	var role_name := _get_memory_role_name(role)
	if count > 1:
		return "Ещё одна жизнь оставлена за столом. Сегодня это %s." % role_name
	match role:
		"knight":
			return "Рыцаря ты оставил позади. Не волнуйся, я напомню об этом позже."
		"ranger":
			return "Следопыт потерян. Быстро же ты научился переписывать чужую жизнь."
		"mage":
			return "Мага ты не спас. Знание, видимо, оказалось недостаточно ценным."
		_:
			return "%s потерян. Такие решения я особенно хорошо запоминаю." % role_name

func _get_memory_role_name(role: String) -> String:
	match role:
		"knight":
			return "Рыцарь"
		"ranger":
			return "Следопыт"
		"mage":
			return "Маг"
		_:
			return "спутник"

func apply_reward(reward_id: String) -> void:
	var multiplier := get_reward_multiplier()

	match reward_id:
		"blood_coin":
			gold += 25 * multiplier
		"iron_ward":
			party_hp_bonus += 20.0 * multiplier
		"tempered_steel":
			party_damage_bonus += 3.0 * multiplier
		_:
			push_warning("Unknown reward id: %s" % reward_id)
			return

	if wizard_debt_active:
		wizard_debt_active = false

func _install_run_menu() -> void:
	if get_tree() != null and get_tree().root.get_node_or_null("RunMenu") == null:
		var menu := preload("res://scripts/core/run_menu.gd").new()
		menu.name = "RunMenu"
		get_tree().root.add_child(menu)


func previous_deals() -> Array[Dictionary]:
	var uid: String = preload("res://scripts/memory/memory_profile.gd").instance().run_uid
	return ARCHIVE.instance().recent_deals(uid)

func remembered_opening() -> String:
	var recent := previous_deals()
	if recent.is_empty(): return ""
	var last := recent[0]
	if last.road.get("finished") == true:
		return "Гарт пал. А ты опять у меня в гостях." if last.road.get("won") == true else "Южная дорога оборвалась. Сдадим заново?"
	if last.record.won:
		return "Надзиратель всё ещё ищет свой ключ. Начнём?"
	var lost := str(last.echo.get("loss",""))
	if lost == BOSS_CARD_ID or int(last.record.card) == 13:
		return "В прошлый раз ты дошёл до XIII. Я придержал тебе место."
	if not lost.is_empty() and CARD_PATHS.has(lost):
		var card := get_card(lost)
		if card != null:
			return "Помнишь «%s»? Там ты и остался." % card.title
	return "В прошлый раз мы расстались на карте №%d." % int(last.record.card)

func remembered_wager() -> String:
	if wizard_wagers_accepted + wizard_wagers_declined > 0: return ""
	var recent := previous_deals()
	if recent.is_empty(): return ""
	var echo: Dictionary = recent[0].echo
	if echo.get("declined") == 2:
		return "«В прошлый раз ты дважды сказал „нет“. А сегодня?»"
	if echo.get("accepted") == 2:
		return "«Два пари за прошлую партию. Я даже не убирал монеты.»"
	return ""

func candle_price() -> int:
	# One visit, one existing payment. Apply the oath after the discount.
	return get_merchant_price(20 if has_jack_companion() else 25)
