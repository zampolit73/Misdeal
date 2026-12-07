extends "res://scripts/dev/armory_slot_pressure_audit.gd"
## Context controls in the original Act I encounter scene, with the same
## recorded player build and legal counterparts of the armory opening orders.
const BATTLE_PATH := "res://scenes/battle/battle.tscn"
const REFERENCE_IDS := ["early_ranger_solo","early_mage_solo","mid_knight_solo",
	"mid_ranger_solo","mid_mage_trio","late_knight_solo","late_mage_trio","late_ranger_knight_jack"]

func _reference_opening(battle: Control, policy: String) -> void:
	var controller: Node = battle.combat_plan_controller
	PRESETS.apply(controller.plans,"assault")
	for actor: BattleUnit in battle.units:
		if actor.team != 0 or actor.visual_role == "jack":
			continue
		var desired := Vector2.ZERO
		match actor.visual_role:
			"knight": desired=Vector2(505,365)
			"ranger": desired=Vector2(455 if policy=="packed" else 245,330)
			_: desired=Vector2(455 if policy=="packed" else 180,405)
		actor.position=actor._clamp_to_placement_regions(desired)
		_check(actor.placement_enabled,"legal native placement")
	if policy=="spread_hunt":
		PRESETS.apply(controller.plans,"hunt")

func _reference(p: Dictionary, policy: String) -> Dictionary:
	seed(CASE_SEED)
	_check(session.prepare({"prep":"party","isolated":true},{"roles":source.party,"gold":200,"upgrades":false,"recruitment":true}),"isolated native preparation")
	_restore_build()
	var id: String=p.native_campaign_context.encounter
	var path := "res://resources/encounters/"+id+".tres"
	state.select_encounter(path)
	state.combat_formation_by_card[id]=0
	var battle := (load(BATTLE_PATH) as PackedScene).instantiate() as Control
	battle.isolated_encounter_review=true
	var old := current_scene
	current_scene=null
	root.remove_child(old)
	old.queue_free()
	root.add_child(battle)
	current_scene=battle
	await _frame()
	_check(battle.encounter.encounter_id==id and battle.enemy_formation_variant==0,"native encounter and formation")
	_check(battle.combat_plan_controller.editable() and not state.has_active_card() and save.shared.path.is_empty(),"isolated native planner")
	_check(drift.is_empty(),"current build matches historic effective stats")
	_reference_opening(battle,policy)
	var starting := _snapshot(battle)
	var heroes: Dictionary={}
	for actor: BattleUnit in battle.units:
		if actor.team!=0:
			continue
		heroes[actor.visual_role]=actor
		if actor.visual_role=="jack":
			continue
		var stats: Dictionary=expected_stats[actor.visual_role]
		_check(is_equal_approx(actor.hp,expected_hp[actor.visual_role]) and is_equal_approx(actor.max_hp,float(stats.hp))
			and is_equal_approx(actor.damage,float(stats.damage)) and is_equal_approx(actor.attack_interval,float(stats.attack_interval))
			and is_equal_approx(actor.attack_range,float(stats.attack_range)) and is_equal_approx(actor.move_speed,float(stats.move_speed)),"exact native mounted player stats")
	_check(heroes.size()==source.party.size()+(1 if state.has_jack_companion() else 0),"native party including real Jack")
	var wave_two_started := false
	battle.combat_plan_controller.start_planned_battle()
	for frame in range(60*180):
		await _frame()
		if battle.battle_finished:
			break
		if battle.wave_intermission and not wave_two_started and battle.combat_plan_controller.editable():
			PRESETS.apply(battle.combat_plan_controller.plans,"hunt" if policy=="spread_hunt" else "assault")
			battle.combat_plan_controller.start_planned_battle()
			wave_two_started=true
	_check(battle.battle_finished,"native battle reached result")
	var end_hp := {}
	var downed: Array[String]=[]
	var hp_loss := 0.0
	for role: String in heroes:
		var actor: BattleUnit=heroes[role]
		end_hp[role]=actor.hp
		if role!="jack":
			hp_loss+=float(expected_hp[role])-actor.hp
			if not actor.alive:
				downed.append(role)
	var row := {"profile":p.id,"encounter":id,"next_slot":p.next_slot,"formation":0,"policy":policy,
		"seed":CASE_SEED,"start":starting,"start_hp":expected_hp.duplicate(true),"end_hp":end_hp,"hp_loss":hp_loss,
		"downed":downed,"win":state.last_battle_won,"waves":battle.battle_wave_index,
		"seconds":battle.combat_elapsed,"finished":battle.battle_finished}
	print("ARMORY_SLOT_REFERENCE_CASE "+JSON.stringify(row))
	await _back()
	return row

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size()!=1 or DisplayServer.get_name()!="headless":
		quit(1)
		return
	var fixture = JSON.parse_string(FileAccess.get_file_as_string(SLOT_FIXTURE))
	if not fixture is Dictionary or not fixture.has("profiles"):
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
	health_mode="carried"
	var references: Array[Dictionary]=[]
	for p: Dictionary in fixture.profiles:
		if not p.id in REFERENCE_IDS:
			continue
		source=p.source
		for policy: String in ["packed","spread_hunt"]:
			references.append(await _reference(p,policy))
	_check(references.size()==16,"complete eight native controls with two policies")
	var summary := {"cases":references.size(),"profiles":REFERENCE_IDS.size(),"checks":checks,"failures":failures}
	var file := FileAccess.open(args[0],FileAccess.WRITE)
	if file==null:
		quit(1)
		return
	file.store_string(JSON.stringify({"summary":summary,"cases":references},"\t")+"\n")
	file.close()
	print("ARMORY_SLOT_REFERENCE_RESULT "+JSON.stringify(summary))
	quit(0 if failures==0 else 1)
