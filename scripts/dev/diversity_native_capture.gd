extends SceneTree
## Native-only visual evidence. Never changes a combat phase or actor pose.
const HUB := "res://scenes/dev/qa_hub.tscn"
const PRESETS := preload("res://scripts/battle/planning/battle_plan_presets.gd")
const CASE_SEED := 713
const ROUTES := [
	["diversity22:weavers_staged","diversity_hazard",2],
	["diversity28:armory_c","armory_hazard",2],
	["diversity23:battery_b","diversity_hazard",2],
	["diversity25:orchard_c","orchard_tactics",2],
	["diversity27:kennels_c","kennels_tactics",2],
	["diversity24:chapel_c","chapel_light",2],
	["diversity21:caravan_c","caravan_charge",2],
	["diversity26:ferry_c","ferry_hook",2],
	["diversity17:kennels_a","kennels_tactics",1],
	["diversity17:kennels_b","kennels_tactics",1],
	["diversity17:kennels_c","kennels_tactics",1],
]
var destination := ""
var frames: Array[Dictionary] = []
var cases: Array[Dictionary] = []
var state: Node
var session: Node
var save: GDScript
var failed := false

func _initialize() -> void:
	_run.call_deferred()

func _require(ok: bool, message: String) -> bool:
	if not ok:
		failed = true
		push_error("DIVERSITY_NATIVE: " + message)
	return ok

func _wait_scene(path: String) -> Node:
	for frame in range(600):
		await process_frame
		if is_instance_valid(current_scene) and current_scene.scene_file_path == path:
			await process_frame
			return current_scene
	_require(false,"scene timeout "+path)
	return null

func _actors(battle: Control) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for actor: BattleUnit in battle.units:
		result.append({"role":actor.visual_role,"name":actor.display_name,"team":actor.team,
			"unit_data":actor.unit_data.resource_path if actor.unit_data != null else "",
			"sprite_frames":actor.sprite_frames.resource_path if actor.sprite_frames != null else "",
			"feet":[actor.position.x,actor.position.y],"radius":actor.body_radius,
			"hp":actor.hp,"alive":actor.alive,"frame_state":actor.frame_state,"native_active":actor.combat_started})
	return result

func _snap(stem: String, kind: String, battle: Control, controller: Node2D) -> bool:
	await RenderingServer.frame_post_draw
	if not _require(is_instance_valid(battle) and current_scene == battle,"capture is actual live battle"):
		return false
	var image := root.get_texture().get_image()
	if not _require(image != null and image.get_width() == 1280 and image.get_height() == 720,"exact native 1280x720 framebuffer"):
		return false
	var filename := stem + "_" + kind + ".png"
	if not _require(image.save_png(destination.path_join(filename)) == OK,"write "+filename):
		return false
	frames.append({"case":stem,"file":filename,"kind":kind,
		"phase":int(controller.get("phase")),"running":bool(controller.get("running")),
		"seconds":float(battle.combat_elapsed),"finished":bool(battle.battle_finished),
		"actors":_actors(battle)})
	return true

func _case(entry: Dictionary, spec: Array, formation: int) -> bool:
	var route := str(spec[0])
	var stem := route.replace(":","_") + "_f" + str(formation)
	entry = entry.duplicate(true)
	entry.variant = formation
	seed(CASE_SEED)
	if not _require(session.launch_entry(entry,{"roles":["ranger","knight","mage"],"gold":200,"upgrades":false,"recruitment":true}),"actual F6 launch "+route):
		return false
	state.set_event_outcome("jack","recruited")
	var battle := await _wait_scene(str(entry.scene)) as Control
	if not _require(is_instance_valid(battle),"battle "+route):
		return false
	var controller := battle.get(str(spec[1])) as Node2D
	if not _require(is_instance_valid(controller) and battle.isolated_encounter_review and battle.combat_plan_controller.editable() and not state.has_active_card() and save.shared.path.is_empty(),"isolated controller and planner "+route):
		return false
	if not _require(battle.enemy_formation_variant == formation and state.has_jack_companion(),"requested formation and real Jack "+route):
		return false
	session.hidden_panel = true
	PRESETS.apply(battle.combat_plan_controller.plans,"assault")
	var start := _actors(battle)
	var first_frame := frames.size()
	if not await _snap(stem,"preparation",battle,controller):
		return false
	battle.combat_plan_controller.start_planned_battle()
	var seen := {}
	var next_sample := 2.0
	for frame in range(6000):
		await process_frame
		if battle.battle_finished:
			break
		if bool(controller.get("running")):
			var phase := int(controller.get("phase"))
			if not seen.has(phase):
				seen[phase] = true
				if not await _snap(stem,"phase_"+str(phase),battle,controller):
					return false
		if float(battle.combat_elapsed) >= next_sample and next_sample <= 8.0:
			if not await _snap(stem,"t"+str(int(next_sample)),battle,controller):
				return false
			next_sample += 2.0
	if not _require(battle.battle_finished,"natural battle finish "+route):
		return false
	for frame in range(30):
		await process_frame
	if not await _snap(stem,"result",battle,controller):
		return false
	if not _require(not state.has_active_card() and state.cards_resolved == 0 and state.gold == 200 and save.shared.path.is_empty(),"no campaign progression, reward or save "+route):
		return false
	cases.append({"id":stem,"route":route,"formation":formation,"scene":entry.scene,
		"seed":CASE_SEED,"policy":"default placement / Assault","start":start,
		"observed_phases":seen.keys(),"win":state.last_battle_won,
		"frame_count":frames.size()-first_frame,"seconds":float(battle.combat_elapsed)})
	session.return_to_hub()
	return is_instance_valid(await _wait_scene(HUB))

func _run() -> void:
	if DisplayServer.get_name() == "headless" or OS.get_cmdline_user_args().size() != 1:
		push_error("Native window and one output directory are required; no headless evidence.")
		quit(1)
		return
	destination = OS.get_cmdline_user_args()[0]
	if not _require(DirAccess.make_dir_recursive_absolute(destination) == OK,"output directory"):
		quit(1)
		return
	state = root.get_node("RunState")
	save = load("res://scripts/core/run_save_service.gd")
	change_scene_to_file(HUB)
	var hub := await _wait_scene(HUB)
	if not is_instance_valid(hub):
		quit(1)
		return
	session = hub.session
	var entries := {}
	for entry: Dictionary in hub.get_entries():
		entries[str(entry.id)] = entry
	for spec: Array in ROUTES:
		if not _require(entries.has(str(spec[0])),"route exists "+str(spec[0])):
			break
		for formation in range(int(spec[2])):
			if not await _case(entries[str(spec[0])],spec,formation):
				failed = true
				break
		if failed:
			break
	var manifest := FileAccess.open(destination.path_join("manifest.json"),FileAccess.WRITE)
	if not _require(manifest != null,"manifest"):
		quit(1)
		return
	manifest.store_string(JSON.stringify({"revision":OS.get_environment("GITHUB_SHA"),
		"engine":Engine.get_version_info(),"native":true,"resolution":[1280,720],
		"cases":cases,"frames":frames,"failed":failed},"  "))
	manifest.close()
	_require(cases.size() == 19 and frames.size() >= 38,"19 genuine fights with preparation and result")
	print("DIVERSITY_NATIVE_RESULT "+JSON.stringify({"cases":cases.size(),"frames":frames.size(),"failed":failed}))
	quit(1 if failed else 0)
