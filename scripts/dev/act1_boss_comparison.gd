extends SceneTree
## Isolated fixture, NOT a campaign run. Uses the actual XIII Battle scene,
## authored units, phase II, default deployment and real Start button.
## Optional staged preset compares only the editable plan on equipped fixtures.
## Only inputs are prepared; combat state/results are never injected.
const ROLES := ["knight", "ranger", "mage"]
const UPGRADES := {"knight":"knight_iron_oath", "ranger":"ranger_longshot", "mage":"mage_wildfire"}
const ARTIFACTS := {"knight":"dead_mans_shield", "ranger":"blind_quiver", "mage":"cracked_focus"}
const CASE_SEED := 29100
const BATTLE_PATH := "res://scenes/battle/battle.tscn"
var state: Node
var plan_id := "assault"

func _initialize() -> void:
	call_deferred("_run")

func _log(kind: String, data: Dictionary) -> void:
	data["kind"] = kind
	print("BOSS_COMPARE "+JSON.stringify(data))

func _frame() -> void:
	await process_frame
	if DisplayServer.get_name()=="headless":
		RenderingServer.frame_post_draw.emit()

func _units(scene: Node) -> Array:
	var result := []
	for u in scene.units:
		result.append({"role":u.visual_role,"name":u.display_name,"team":u.team,"hp":u.hp,
			"max_hp":u.max_hp,"alive":u.alive,"position":[u.position.x,u.position.y]})
	return result

func _prepare(role: String, count: int, profile: String) -> bool:
	state.reset_run()
	seed(CASE_SEED)
	if not state.choose_protagonist(role): return false
	for other in ROLES:
		if state.get_party_size()>=count: break
		if other!=role:
			if not state.recruit_companion(other,"Isolated boss comparison"): return false
	if state.get_party_size()!=count: return false
	if profile=="equipped":
		for member in state.party_roles:
			if not state.add_hero_upgrade(UPGRADES[member]): return false
		if not state.add_artifact(ARTIFACTS[role]): return false
	# Fixture starts healthy, not a free heal available in the campaign.
	state.hero_current_hp.clear()
	state.clamp_party_health()
	state.cards_resolved=12
	# Normal boss offer/choose path at the synthetic XII checkpoint.
	if not state.choose_card("bone_warden"): return false
	return state.get_act1_reckoning_profile()=="" and state.selected_encounter_path.ends_with("bone_warden.tres")

func _run() -> void:
	if not OS.get_user_data_dir().begins_with("/tmp/misdeal-control-"):
		push_error("Boss comparison requires an isolated user-data directory")
		quit(2)
		return
	var args := OS.get_cmdline_user_args()
	if not args.is_empty():
		plan_id=args[0]
	if plan_id not in ["assault","staged"]:
		push_error("Unknown fixture plan: "+plan_id)
		quit(2)
		return
	state=root.get_node("RunState")
	load("res://scripts/core/run_save_service.gd").instance().path="user://current_run.json"
	load("res://scripts/memory/memory_profile.gd").instance().open_profile("user://memory_glass.json")
	load("res://scripts/core/wizard_archive.gd").instance().open_profile("user://wizard_archive.json")
	var total := 0
	var profiles := ["bare","equipped"] if plan_id=="assault" else ["equipped"]
	var expected := profiles.size()*9
	for profile in profiles:
		for role in ROLES:
			for count in [1,2,3]:
				if not _prepare(role,count,profile):
					_log("error",{"role":role,"count":count,"profile":profile,"reason":"fixture preparation"})
					quit(1)
					return
				var entry := {"role":role,"party":state.party_roles.duplicate(),"profile":profile,"plan":plan_id,"seed":CASE_SEED,
					"hp_multiplier":state.get_party_hp_multiplier(),"enemy_hp_multiplier":state.get_enemy_hp_multiplier(),
					"enemy_damage_multiplier":state.get_enemy_base_damage_multiplier(),
					"upgrades":state.hero_upgrade_ids.duplicate(),"artifacts":state.artifact_ids.duplicate(),"reckoning":state.get_act1_reckoning_profile()}
				change_scene_to_file(BATTLE_PATH)
				for startup_frame in range(120):
					await _frame()
					if is_instance_valid(current_scene) and current_scene.scene_file_path==BATTLE_PATH:
						break
				var scene := current_scene
				var started := false
				var phase_two := false
				var result := false
				for frames in range(10000):
					await _frame()
					if not is_instance_valid(scene): break
					if not started and scene.warden_intro==null and scene.combat_plan_controller!=null:
						var button: Button = scene.combat_plan_controller.ui.start_button
						if button.is_visible_in_tree() and not button.disabled:
							var controller: Node = scene.combat_plan_controller
							if plan_id!="assault":
								load("res://scripts/battle/planning/battle_plan_presets.gd").apply(controller.plans,plan_id)
							var orders := {}
							for member in controller.plans:
								orders[member]=controller.plans[member].copy_orders()
							entry["orders"]=orders
							entry["initial_units"]=_units(scene)
							_log("start",entry.duplicate(true))
							button.pressed.emit()
							started=true
					if started and scene.boss_reinforcements_spawned and not phase_two:
						phase_two=true
						var phase := entry.duplicate()
						phase["units"]=_units(scene)
						phase["seconds"]=scene.combat_elapsed
						_log("phase_two",phase)
					if scene.battle_finished:
						var outcome := entry.duplicate()
						outcome["won"]=state.last_battle_won
						outcome["seconds"]=scene.combat_elapsed
						outcome["phase_two"]=phase_two
						outcome["units"]=_units(scene)
						_log("result",outcome)
						total+=1
						result=true
						break
				if not result:
					_log("error",{"role":role,"count":count,"profile":profile,"reason":"battle timed out or changed scene","started":started})
					quit(1)
					return
				# Free old scene and effects before preparing the next fixture.
				scene.queue_free()
				await _frame()
				await _frame()
	_log("summary",{"completed":total,"expected":expected,"plan":plan_id})
	quit(0 if total==expected else 1)
