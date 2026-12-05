extends SceneTree
# Real isolated F6 scene; choose only legal deployment and actual plan orders.
# Headless search, not visual evidence; never set an enemy target, HP or timer.
var log_file: FileAccess

func _initialize() -> void:
	call_deferred("_run")

func _log(row: Dictionary) -> void:
	row["engine_frame"] = Engine.get_process_frames()
	log_file.store_line(JSON.stringify(row))

func _fail(message: String) -> void:
	push_error("COURT131_FAIL "+message)
	if log_file != null:
		_log({"type":"failure","message":message})
		log_file.close()
	quit(1)

func _wait_hub() -> Node:
	for i in range(600):
		await process_frame
		if is_instance_valid(current_scene) and current_scene.scene_file_path.ends_with("qa_hub.tscn") and not current_scene.get_entries().is_empty():
			return current_scene
	return null

func _alive_id(u: BattleUnit) -> int:
	return u.get_instance_id() if is_instance_valid(u) and u.alive else 0

func _actor(u: BattleUnit) -> Dictionary:
	return {"id":u.get_instance_id(),"role":u.visual_role,"alive":u.alive,"hp":u.hp,
		"target_id":_alive_id(u.target),"position":[u.global_position.x,u.global_position.y]}

func _prepare(b: Control, front: String, tactic: String, front_y: float) -> bool:
	var heroes: Array[BattleUnit] = []
	var points: Dictionary = {}
	var scribe: BattleUnit
	for u: BattleUnit in b.units:
		if u.team == 1 and u.visual_role == "ash_scrivener":
			scribe = u
		if u.team != 0 or not u.alive:
			continue
		if not u.placement_enabled or u.combat_started or u.placement_regions.size()!=1 or u.visual_role not in [front,"knight"]:
			return false
		var region: Rect2 = u.placement_regions[0]
		var margin := Vector2(u.body_radius,u.body_radius)
		var frac := Vector2(1.0,front_y) if u.visual_role==front else Vector2(0.845,1.0-front_y)
		var p := region.position+margin+(region.size-2.0*margin)*frac
		if not u._clamp_to_placement_regions(p).is_equal_approx(p):
			return false
		for other in heroes:
			var old: Vector2 = points[other.visual_role]
			if p.distance_to(old)<u.body_radius+other.body_radius+10.0:
				return false
		heroes.append(u)
		points[u.visual_role]=p
	if heroes.size()!=2 or not is_instance_valid(scribe):
		return false
	for u in heroes:
		u.position=points[u.visual_role]
		u.z_index=int(u.position.y)
		u.queue_redraw()
	for u in heroes:
		if u._overlaps_friendly_unit():
			return false
		var region: Rect2=u.placement_regions[0]
		_log({"type":"placement","role":u.visual_role,"id":u.get_instance_id(),"p":[u.position.x,u.position.y],
			"region":[region.position.x,region.position.y,region.size.x,region.size.y],
			"body_radius":u.body_radius,"enabled":u.placement_enabled})
	var plan: Node=b.combat_plan_controller
	if not is_instance_valid(plan) or not plan.editable() or plan.plans.size()!=2:
		return false
	if not plan.plans.has(front) or not plan.plans.has("knight"):
		return false
	var hold: Array[Dictionary]=[{"tactic":"defense","priority":"nearest","condition":"time","limit":12,"target":null},
		{"tactic":"assault","priority":"nearest","condition":"time","limit":4,"target":null}]
	var move: Array[Dictionary]=[]
	if tactic=="hunt":
		var slot: int=plan.first_wave_enemies.find(scribe)
		if slot<0:
			return false
		move.append({"tactic":"hunt","priority":"support","condition":"time","limit":4,"target":weakref(scribe),"spawn_slot":slot})
	else:
		move.append({"tactic":"assault","priority":"nearest","condition":"time","limit":4,"target":null})
	plan.plans[front].orders.assign(hold)
	plan.plans["knight"].orders.assign(move)
	plan.ui.refresh_board()
	_log({"type":"plan","front":front,"front_tactic":"defense","front_limit":12,"rear":"knight","rear_tactic":tactic,
		"target_role":"ash_scrivener" if tactic=="hunt" else "","rear_limit":4})
	return true

func _sample(b: Control) -> void:
	var court: CourtVerdictController=b.court_verdict_controller
	var heroes: Array[Dictionary]=[]
	var guards: Array[Dictionary]=[]
	for u: BattleUnit in b.units:
		if not is_instance_valid(u):
			continue
		if u.team==0:
			heroes.append(_actor(u))
		elif u.visual_role=="bone_bailiff":
			guards.append(_actor(u))
	var scribe: Dictionary=_actor(court.scrivener) if is_instance_valid(court.scrivener) else {}
	_log({"type":"snapshot","phase":court.phase,"running":court.running,"mark_id":_alive_id(court.marked_hero),
		"heroes":heroes,"guards":guards,"scribe":scribe,"warnings":court.warnings,
		"verdicts":court.verdicts,"redirects":court.bailiff_redirects,"interrupted":court.interrupted})

func _run() -> void:
	var args:=OS.get_cmdline_user_args()
	if args.size()!=5 or not args[0].is_absolute_path() or not args[1].is_valid_int() or args[2] not in ["mage","ranger"] or args[3] not in ["hunt","assault"] or args[4] not in ["0","1"]:
		_fail("Use -- <absolute output> <seed> <front hero> <rear tactic> <front y 0/1>")
		return
	var case_seed:=int(args[1])
	var front:=args[2]
	var tactic:=args[3]
	var front_y:=float(args[4])
	DirAccess.make_dir_recursive_absolute(args[0])
	log_file=FileAccess.open(args[0].path_join("events.jsonl"),FileAccess.WRITE)
	if log_file==null:
		_fail("open log")
		return
	change_scene_to_file("res://scenes/dev/qa_hub.tscn")
	var hub:=await _wait_hub()
	if not is_instance_valid(hub):
		_fail("QA hub unavailable")
		return
	var session: Node=hub.session
	session.hidden_panel=true
	var entry: Dictionary={}
	for row: Dictionary in hub.get_entries():
		if row.id=="card:court_of_the_mute":
			entry=row
			break
	var options: Dictionary={"roles":[front,"knight"],"gold":200,"seed":case_seed,"upgrades":false}
	seed(case_seed)
	if entry.is_empty() or not session.launch_entry(entry,options):
		_fail("launch real Court")
		return
	await process_frame
	await process_frame
	await process_frame
	var b:=current_scene as Control
	if not is_instance_valid(b) or not is_instance_valid(b.court_verdict_controller):
		_fail("Court scene not available")
		return
	_log({"type":"case","seed":case_seed,"front":front,"rear":"knight","tactic":tactic,"front_y":front_y,
		"formation":b.enemy_formation_variant,"roles":options.roles,"fixed_fps":60,"forced_damage":false})
	if not _prepare(b,front,tactic,front_y):
		_fail("legal placement / plan")
		return
	for i in range(60):
		await process_frame
	_sample(b)
	b.combat_plan_controller.start_planned_battle()
	_log({"type":"start_input"})
	for i in range(3600):
		await process_frame
		if not is_instance_valid(b):
			_fail("scene left before real result")
			return
		_sample(b)
		if b.battle_finished:
			_log({"type":"result","won":root.get_node("RunState").last_battle_won,"elapsed_samples":i+1})
			log_file.close()
			print("COURT131_PASS seed=",case_seed," front=",front," rear=",tactic," y=",front_y)
			quit()
			return
	_fail("no natural result in 60 simulated seconds")
