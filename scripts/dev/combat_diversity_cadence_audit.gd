extends "res://scripts/dev/combat_diversity_caravan_audit.gd"
## Matched actual A/B/C, including authentic captured Act I→II builds.
const FIXTURES := "res://docs/qa/act2_pressure_2026-12-02/inherited_profiles.json"
const BUILD_ARRAYS := ["hero_upgrade_ids","artifact_ids","rescue_scar_roles"]
const BUILD_VALUES := ["party_hp_bonus","party_damage_bonus","last_deal_hp_penalty",
	"event_outcomes","wizard_debt_active","wizard_mark_danger_active","starting_style","oath_rank","hero_fates"]
var recorded: Dictionary
var profile := "bare"
var expected_hp: Dictionary = {}

func _prepare_extra_profile() -> void:
	if profile == "bare":
		return
	var record: Dictionary = recorded.solo if profile == "inherited_solo" else recorded.trio
	var source: Dictionary = record.act1_victory
	for key: String in BUILD_ARRAYS:
		var dest: Array = state.get(key)
		dest.assign(source.build[key])
	for key: String in BUILD_VALUES:
		var value: Variant = source.build[key]
		if key in ["party_hp_bonus","party_damage_bonus","last_deal_hp_penalty"]:
			value = float(value)
		if key == "oath_rank":
			value = int(value)
		state.set(key,value.duplicate(true) if value is Dictionary else value)
	expected_hp = (record.mid_hp if profile == "inherited_mid_trio" else source.hp).duplicate(true)
	state.hero_current_hp = expected_hp.duplicate(true)
	state.clamp_party_health()

func _verify_extra_profile(b: Control) -> void:
	if profile == "bare":
		return
	for actor: BattleUnit in b.units:
		if actor.team == 0 and actor.visual_role != "jack":
			_check(is_equal_approx(actor.hp, minf(float(expected_hp[actor.visual_role]), actor.max_hp)) and is_equal_approx(actor.hp,state.get_hero_current_hp(actor.visual_role)),"authentic inherited HP")

func _extra_meta() -> Dictionary:
	return {"profile":profile,"artifact_ids":state.artifact_ids.duplicate(),"upgrade_ids":state.hero_upgrade_ids.duplicate()}

func _cadence_boundary() -> void:
	var b := await _open("c",0,["knight"])
	if b == null:
		return
	var h: Node2D = b.caravan_charge
	var rider: BattleUnit = h.rider
	for actor: BattleUnit in b.units:
		actor.combat_started = true
	rider.position = Vector2(1020,342)
	_role(b,"knight").position = Vector2(510,419)
	h.start()
	h.advance(0.01)
	h.advance(h.WARNING_SECONDS)
	h.advance(3)
	_check(h.completed == 1 and h.misses == 1 and h.phase == h.RECOVER,"full first pass unchanged")
	h.advance(h.RECOVERY_SECONDS)
	_check(h.phase == h.WAIT and rider.combat_started and not h.held and is_equal_approx(h.remaining,5.0),"longer native rest starts after recovery")
	h.advance(h.rest_seconds-0.01)
	_check(h.phase == h.WAIT and h.warnings == 1 and rider.combat_started,"no early repeated warning")
	h.advance(0.02)
	_check(h.phase == h.WARN and h.warnings == 2 and not rider.combat_started and h.paths[1].warning_time-h.paths[0].release_time >= 5.0,"second warning only after full native interval")
	await _back()

func _triple(formation: int, party: Array, policy: String) -> bool:
	var a := await _natural("a",formation,party,policy)
	var b := await _natural("b",formation,party,policy)
	var c := await _natural("c",formation,party,policy)
	if a.is_empty() or b.is_empty() or c.is_empty():
		return false
	_check(a.start == b.start and a.start == c.start and a.artifact_ids == b.artifact_ids and a.artifact_ids == c.artifact_ids and a.upgrade_ids == b.upgrade_ids and a.upgrade_ids == c.upgrade_ids,"matched A/B/C starts and build")
	return true

func _run() -> void:
	audit_prefix = "DIVERSITY21"
	state = root.get_node("RunState")
	save = load("res://scripts/core/run_save_service.gd")
	recorded = JSON.parse_string(FileAccess.get_file_as_string(FIXTURES))
	change_scene_to_file(HUB)
	var hub := await _wait_scene(HUB)
	if not is_instance_valid(hub):
		quit(1)
		return
	session = hub.session
	for row: Dictionary in hub.get_entries():
		if str(row.id).begins_with("diversity19:caravan_") or row.id == "diversity21:caravan_c":
			entries[str(row.id).right(1)] = row
	_check(entries.size() == 3,"three isolated routes")
	if entries.size() != 3:
		quit(1)
		return
	await _cadence_boundary()
	var triples := 0
	for party: Array in PARTIES:
		for formation in [0,1]:
			for policy in ["lane","safe"]:
				triples += int(await _triple(formation,party,policy))
	for party: Array in [["knight"],["ranger"],["mage"],["knight","ranger","mage"]]:
		for formation in [0,1]:
			triples += int(await _triple(formation,party,"hunt"))
	for p in ["inherited_solo","inherited_wounded_trio","inherited_mid_trio"]:
		profile = p
		var record: Dictionary = recorded.solo if p == "inherited_solo" else recorded.trio
		var party: Array = record.act1_victory.party.duplicate()
		if record.act1_victory.build.event_outcomes.get("jack","") == "recruited":
			party.append("jack")
		for formation in [0,1]:
			for policy in ["lane","safe","hunt"]:
				triples += int(await _triple(formation,party,policy))
	_check(triples == 58 and rows.size() == 174,"58 complete A/B/C triples")
	_check(rows.any(func(r: Dictionary) -> bool: return r.candidate == "c" and r.contacts > 0 and r.misses > 0),"natural C contacts and miss")
	_check(rows.any(func(r: Dictionary) -> bool: return r.candidate == "c" and r.ordinary_hits > 0 and r.launches > 0),"native combat resumes between special opportunities")
	print(audit_prefix+"_RESULT "+JSON.stringify({"checks":checks,"failures":failures,"cases":rows.size(),"triples":triples}))
	quit(0 if failures == 0 else 1)
