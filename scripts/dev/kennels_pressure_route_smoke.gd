extends SceneTree
## Check mount, F9 replay and cross-route isolation in ONE actual QA session.
const HUB := "res://scenes/dev/qa_hub.tscn"
const BASE := "diversity52:kennels_courtyard_living"
const HP_25 := "diversity58:kennels_hp_25"
const HP_50 := "diversity58:kennels_hp_50"
var checks := 0
var failures := 0
var routes: Dictionary = {}
var session: Node
var base_hp := 0.0
var base_handler_hp := 0.0

func _initialize() -> void:
	call_deferred("_run")

func _check(ok: bool, why: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("KENNELS_PRESSURE_ROUTE_FAIL: "+why)

func _wait_scene(path: String, different := -1) -> Node:
	for frame in range(1200):
		await process_frame
		if DisplayServer.get_name() == "headless":
			RenderingServer.frame_post_draw.emit()
		var s := current_scene
		if is_instance_valid(s) and s.scene_file_path == path and s.get_instance_id() != different:
			return s
	_check(false,"scene timeout "+path)
	return null

func _inspect(b: Control, percent: int, formation: int) -> void:
	_check(b != null and b.isolated_encounter_review and not b.campaign_trial and b.pair_art_ready and b.living_courtyard,"mounted exact isolated living B")
	if b == null or not b.pair_art_ready:
		return
	_check(b.enemy_formation_variant == formation and b.combat_plan_controller.editable() and not b.combat_started,"correct formation/editable native planner")
	_check(b.kennels_tactics.hounds.size()==2,"two actual original hounds")
	if base_hp == 0.0:
		base_hp = b.kennels_tactics.hounds[0].max_hp
		base_handler_hp = b.kennels_tactics.handler.max_hp
	for h: BattleUnit in b.kennels_tactics.hounds:
		var expected := base_hp * (1.0 + float(percent)/100.0)
		_check(is_equal_approx(h.hp,expected) and is_equal_approx(h.max_hp,expected) and is_equal_approx(h.health_bar.max_value,expected) and is_equal_approx(h.health_bar.value,expected),"native current/max HP and visible bar")
		_check(h.unit_data.resource_path.ends_with("/bone_raider.tres") and is_equal_approx(h.unit_data.max_hp,62.0),"same resource identity; shared data untouched")
	_check(is_equal_approx(b.kennels_tactics.handler.max_hp,base_handler_hp),"handler unchanged across routes")
	var state := root.get_node("RunState")
	var save: Script = load("res://scripts/core/run_save_service.gd")
	_check(not state.has_active_card() and state.cards_resolved==0 and save.shared.path.is_empty(),"ordinary campaign untouched")

func _launch(id: String, percent: int, variant: int) -> Control:
	var entry: Dictionary = routes[id].duplicate(true)
	entry.variant = variant
	_check(session.launch_entry(entry,{"roles":["knight","mage"],"gold":200,"upgrades":false,"recruitment":true}),"actual F6 session launch")
	var b := await _wait_scene(entry.scene) as Control
	_inspect(b,percent,variant)
	return b

func _back() -> void:
	session.return_to_hub()
	_check(is_instance_valid(await _wait_scene(HUB)),"actual F10 hub return")

func _run() -> void:
	if DisplayServer.get_name()!="headless" or not OS.get_user_data_dir().begins_with("/tmp/misdeal-kennels58-"):
		quit(2)
		return
	change_scene_to_file(HUB)
	var hub := await _wait_scene(HUB)
	await process_frame
	if hub == null:
		quit(1)
		return
	session = hub.session
	for entry: Dictionary in hub.get_entries():
		if entry.id in [BASE,HP_25,HP_50]:
			routes[entry.id]=entry
	_check(routes.size()==3,"all three F6 routes present")
	if routes.size()!=3:
		quit(1)
		return
	await _launch(BASE,0,0)
	await _back()
	var b := await _launch(HP_50,50,1)
	if b==null:
		quit(1)
		return
	var id := b.get_instance_id()
	session.replay()
	b = await _wait_scene(routes[HP_50].scene,id) as Control
	_inspect(b,50,1)
	await _back()
	await _launch(HP_25,25,0)
	await _back()
	await _launch(BASE,0,1)
	await _back()
	print("KENNELS_PRESSURE_ROUTE_RESULT ",JSON.stringify({"checks":checks,"failures":failures,"base_hound_hp":base_hp,"base_handler_hp":base_handler_hp}))
	quit(0 if failures==0 else 1)
