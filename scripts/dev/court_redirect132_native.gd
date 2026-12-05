extends "res://scripts/dev/court_redirect131_search.gd"
# Reproduce the found legal headless fixture with actual native framebuffer and stereo mixer.
# Inherited preparation and snapshot use the same controller, units and legal plans.
var attacks := 0
var damage_events := 0
var cues := 0
var draw_samples := 0
var previous_draw_key := ""
var photo_count := 0

func _cue(event: String, role: String, family: String, disposition: String, voice: int, displaced: int) -> void:
	cues+=1
	_log({"type":"cue","event":event,"role":role,"family":family,"disposition":disposition,
		"voice":voice,"displaced_priority":displaced})

func _attack(a: BattleUnit, victim: BattleUnit) -> void:
	attacks+=1
	_log({"type":"attack","actor":_actor(a),"victim":_actor(victim)})

func _damage(a: BattleUnit, victim: BattleUnit, amount: float) -> void:
	damage_events+=1
	_log({"type":"damage","actor":_actor(a),"victim":_actor(victim),"amount":amount})

func _photo(label: String) -> bool:
	var img:=root.get_texture().get_image()
	if img==null or img.get_size()!=Vector2i(1280,720):
		return false
	var name:="%02d_%s_f%d.png" % [photo_count,label,Engine.get_process_frames()]
	var dir:String=OS.get_cmdline_user_args()[0]
	if img.save_png(dir.path_join(name))!=OK:
		return false
	photo_count+=1
	_log({"type":"framebuffer","label":label,"file":name,"width":img.get_width(),"height":img.get_height()})
	return true

func _draw_sample(b: Control) -> bool:
	var court: CourtVerdictController=b.court_verdict_controller
	var guards: Array[Dictionary]=[]
	var heroes: Array[Dictionary]=[]
	for u: BattleUnit in b.units:
		if not is_instance_valid(u):
			continue
		if u.team==0:
			heroes.append(_actor(u))
		elif u.visual_role=="bone_bailiff":
			guards.append(_actor(u))
	draw_samples+=1
	_log({"type":"native_draw","phase":court.phase,"running":court.running,"mark_id":_alive_id(court.marked_hero),
		"warnings":court.warnings,"verdicts":court.verdicts,"redirects":court.bailiff_redirects,
		"heroes":heroes,"guards":guards,"finished":b.battle_finished})
	var key:="%s:%d:%d:%d:%s" % [court.phase,court.warnings,court.verdicts,court.bailiff_redirects,str(b.battle_finished)]
	if key!=previous_draw_key:
		previous_draw_key=key
		return _photo("result" if b.battle_finished else court.phase)
	return true

func _run() -> void:
	if DisplayServer.get_name()=="headless" or Engine.get_write_movie_path().is_empty():
		_fail("real native Movie Maker required")
		return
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
	root.size=Vector2i(1280,720)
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
	# Same original setup and 60-frame wait as the successful search.
	if b.combat_readability_preview or not b.combat_audio.enable_qa_recording_clock(60):
		_fail("native 60Hz recorder clock rejected")
		return
	b.combat_audio.diagnostic_cue.connect(_cue)
	for u: BattleUnit in b.units:
		u.diagnostic_attack.connect(_attack)
		u.diagnostic_damage.connect(_damage)
	_log({"type":"native_config","fps":b.combat_audio.get_qa_recording_clock_fps(),"movie":true,
		"width":1280,"height":720,"renderer":DisplayServer.get_name(),"qa_melee_preview":b.combat_readability_preview})
	for i in range(60):
		await process_frame
		# Preserve the original start input before processing the last wait frame.
		if i==59:
			break
		await RenderingServer.frame_post_draw
		if i==0 and not _photo("preparation"):
			_fail("native preparation framebuffer")
			return
	_sample(b)
	b.combat_plan_controller.start_planned_battle()
	_log({"type":"start_input"})
	for i in range(3600):
		await process_frame
		if not is_instance_valid(b):
			_fail("scene left before real result")
			return
		_sample(b)
		await RenderingServer.frame_post_draw
		if not _draw_sample(b):
			_fail("native framebuffer evidence")
			return
		if b.battle_finished:
			_log({"type":"result","won":root.get_node("RunState").last_battle_won,"elapsed_samples":i+1})
			if attacks<=0 or damage_events<=0 or cues<=0:
				_fail("no actual combat/audio evidence")
				return
			_log({"type":"native_summary","attacks":attacks,"damage_events":damage_events,"cues":cues,"draw_samples":draw_samples})
			log_file.close()
			print("COURT132_PASS seed=",case_seed," front=",front," rear=",tactic," y=",front_y)
			quit()
			return
	_fail("no natural result in 60 simulated seconds")
