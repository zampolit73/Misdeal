extends "res://scripts/dev/combat_diversity_armory_original_audit.gd"
## Post-XIII recorded builds are stress inputs, not pre-slot campaign saves.
## Matched current-stat full-health controls isolate the effect of carried HP.
const FIXTURE := "res://docs/qa/act2_pressure_2026-12-02/inherited_profiles.json"
const BUILD_ARRAYS := ["hero_upgrade_ids","artifact_ids","rescue_scar_roles"]
const BUILD_VALUES := ["party_hp_bonus","party_damage_bonus","last_deal_hp_penalty",
	"event_outcomes","wizard_debt_active","wizard_mark_danger_active","starting_style","oath_rank","hero_fates"]
const PRESSURE_ROUTES := {"original_a":"diversity42:armory_original_a",
	"original_b":"diversity44:armory_contact_b","original_c":"diversity42:armory_original_c"}
var source: Dictionary
var profile := ""
var health_mode := ""
var expected_hp: Dictionary
var expected_stats: Dictionary
var drift: Dictionary
var results: Array[Dictionary] = []

func _check(ok: bool, description: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("ARMORY_PRESSURE_FAIL: "+description)

func _restore_build() -> void:
	for key: String in BUILD_ARRAYS:
		var dest: Array = state.get(key)
		dest.assign(source.build[key])
	for key: String in BUILD_VALUES:
		var value: Variant = source.build[key]
		if key in ["party_hp_bonus","party_damage_bonus","last_deal_hp_penalty"]:
			value = float(value)
		elif key == "oath_rank":
			value = int(value)
		state.set(key,value.duplicate(true) if value is Dictionary else value)
	expected_hp = {}
	expected_stats = {}
	drift = {}
	for role: String in source.party:
		var current: Dictionary = state.get_effective_hero_stats(role)
		_check(not current.is_empty(),"recorded hero exists")
		expected_stats[role] = current
		var historical: Dictionary = source.build.effective[role]
		for key: String in ["hp","damage","attack_interval","attack_range","minimum_range","move_speed","splash_radius","splash_damage"]:
			if not is_equal_approx(float(current[key]),float(historical[key])):
				drift[role+"/"+key] = [historical[key],current[key]]
		expected_hp[role] = float(current.hp) if health_mode=="full" else minf(float(source.hp[role]),float(current.hp))
	state.hero_current_hp = expected_hp.duplicate(true)
	state.clamp_party_health()

func _open(candidate: String, formation: int, party: Array) -> Control:
	var entry: Dictionary = entries[candidate].duplicate(true)
	entry.variant = formation
	seed(CASE_SEED)
	# Preserve recorded protagonist and recruitment order (Ranger first in both).
	var ok: bool = session.launch_entry(entry,{"roles":source.party,"gold":200,"upgrades":false,"recruitment":true})
	_check(ok,"actual F6 launch")
	if not ok:
		return null
	_restore_build()
	_check(state.party_roles==source.party and state.protagonist_role==source.party[0],"recorded party and protagonist")
	_check(state.has_jack_companion()==("jack" in party),"recorded event restores actual Jack")
	var b := await _wait_scene(entry.scene) as Control
	_check(is_instance_valid(b) and is_instance_valid(b.armory_hazard),"actual battle/hazard mounted")
	if not is_instance_valid(b):
		return null
	_check(b.enemy_formation_variant==formation and b.units.size()==party.size()+3,"actual formation and roster")
	_check(b.original_art_ready and b.isolated_encounter_review and b.combat_plan_controller.editable(),"original roles and editable isolated planner")
	_check(b.sweeping==(candidate!="original_a") and b.narrow_sweep==(candidate=="original_c"),"actual selected mechanic / comparison")
	if candidate=="original_b":
		_check(b.directional_ready,"latest 4.4 hammer candidate")
	_check(not state.has_active_card() and state.cards_resolved==0 and save.shared.path.is_empty(),"no active campaign card or save")
	for actor: BattleUnit in b.units:
		if actor.team==1:
			_check(actor.qa_contact_frames!=null and actor.uses_polished_enemy_art,"actual original enemy art")
			continue
		if actor.visual_role=="jack":
			continue
		var role := actor.visual_role
		_check(is_equal_approx(actor.hp,expected_hp[role]) and is_equal_approx(actor.hp,state.get_hero_current_hp(role)),"exact carried or full HP")
		var stats: Dictionary = expected_stats[role]
		# Unit initialization may apply independent battle policies later; verify the prepared build.
		_check(is_equal_approx(actor.max_hp,float(stats.hp)) and is_equal_approx(actor.damage,float(stats.damage))
			and is_equal_approx(actor.attack_interval,float(stats.attack_interval)) and is_equal_approx(actor.attack_range,float(stats.attack_range))
			and is_equal_approx(actor.move_speed,float(stats.move_speed)),"actual mounted stats equal current build")
	return b

func _back() -> void:
	# An isolated battle must not alter HP, inventory, or award campaign gold.
	_check(state.hero_current_hp==expected_hp and state.artifact_ids==source.build.artifact_ids
		and state.hero_upgrade_ids==source.build.hero_upgrade_ids and state.gold==200,"no inherited build or HP mutation")
	await super._back()

func _record(candidate: String, formation: int, party: Array, policy: String) -> Dictionary:
	var raw := await _natural(candidate,formation,party,policy)
	if raw.is_empty():
		return {}
	var start_hp := {}
	var end_hp := {}
	var max_hp := {}
	var downed: Array[String] = []
	var hp_loss := 0.0
	for i in range(raw.start.size()):
		var before: Dictionary = raw.start[i]
		var after: Dictionary = raw.end[i]
		if before.team!=0:
			continue
		start_hp[before.role]=before.hp
		end_hp[before.role]=after.hp
		max_hp[before.role]=before.max_hp
		if before.role!="jack":
			hp_loss+=float(before.hp)-float(after.hp)
			if not after.alive:
				downed.append(before.role)
	var row := {"profile":profile,"health":health_mode,"candidate":candidate.right(1),"formation":formation,
		"party":party,"policy":policy,"seed":CASE_SEED,"start":raw.start,"start_hp":start_hp,"max_hp":max_hp,
		"end_hp":end_hp,"downed":downed,"hp_loss":hp_loss,"win":raw.win,"seconds":raw.seconds,
		"warnings":raw.warnings,"resolves":raw.resolves,"hits":raw.hits,"sweep_damage":raw.sweep_damage,
		"sweep_hits_by_role":raw.sweep_hits_by_role,"sweep_damage_by_role":raw.sweep_damage_by_role,
		"normal_hits":raw.normal_hits,"normal_damage":raw.normal_damage,"recovery_damage":raw.recovery_damage,
		"cancellations":raw.cancellations,"motion_sha256":raw.motion_sha256,"ledger_sha256":_sha(var_to_bytes(raw.events)),
		"event_count":raw.events.size(),"historic_stat_drift":drift.duplicate(true)}
	results.append(row)
	print("ARMORY_PRESSURE_CASE "+JSON.stringify(row))
	return row

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size()!=1 or DisplayServer.get_name()!="headless":
		push_error("Usage: --headless --fixed-fps 60 --script res://scripts/dev/armory_inherited_pressure_audit.gd -- output.json")
		quit(1)
		return
	var fixture = JSON.parse_string(FileAccess.get_file_as_string(FIXTURE))
	if not fixture is Dictionary or not fixture.has("solo") or not fixture.has("trio"):
		push_error("Missing recorded build fixtures")
		quit(1)
		return
	state=root.get_node("RunState")
	save=load("res://scripts/core/run_save_service.gd")
	change_scene_to_file(HUB)
	var hub := await _wait_scene(HUB)
	if not is_instance_valid(hub):
		quit(1)
		return
	session=hub.session
	for row: Dictionary in hub.get_entries():
		for key: String in PRESSURE_ROUTES:
			if row.id==PRESSURE_ROUTES[key]:
				entries[key]=row
	_check(entries.size()==3,"all real comparison routes available")
	if entries.size()!=3:
		quit(1)
		return
	var triples := 0
	for name: String in ["solo","trio"]:
		profile=name
		source=fixture[name].act1_victory
		var party: Array=source.party.duplicate()
		if source.build.event_outcomes.get("jack","")=="recruited":
			party.append("jack")
		for mode: String in ["carried","full"]:
			health_mode=mode
			for formation in [0,1]:
				for policy: String in ["packed","screened","spread_assault"]:
					var a := await _record("original_a",formation,party,policy)
					var b := await _record("original_b",formation,party,policy)
					var c := await _record("original_c",formation,party,policy)
					if a.is_empty() or b.is_empty() or c.is_empty():
						quit(1)
						return
					_check(a.start==b.start and a.start==c.start,"matched actual preparation and all unit stats")
					_check(a.historic_stat_drift==b.historic_stat_drift and a.historic_stat_drift==c.historic_stat_drift,"matched historical stat comparison")
					triples+=1
	_check(triples==24 and results.size()==72,"complete 24 matched triples")
	_check(caption_samples>0 and caption_body_intersections==0 and caption_owner_errors==0,"actual caption clearances")
	var summary := {"cases":results.size(),"triples":triples,"checks":checks,"failures":failures,
		"caption_rects":caption_rects,"caption_body_intersections":caption_body_intersections,"caption_owner_errors":caption_owner_errors}
	var file := FileAccess.open(args[0],FileAccess.WRITE)
	if file==null:
		quit(1)
		return
	file.store_string(JSON.stringify({"summary":summary,"cases":results},"\t")+"\n")
	file.close()
	print("ARMORY_PRESSURE_RESULT "+JSON.stringify(summary))
	quit(0 if failures==0 else 1)
