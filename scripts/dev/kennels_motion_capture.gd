extends "res://scripts/dev/combat_diversity_kennels_pair_audit.gd"
## Natural isolated F6 fights. Records displayed textures rather than
## inferring a pose from frame_state. Native Movie Maker is external.
var output := ""
var ledger: FileAccess
var actor_stats: Dictionary
var last_positions: Dictionary
var stop_streak: Dictionary
var last_pose: Dictionary
var last_hp: Dictionary
var sample_index := 0
var drawn := false

func _check(ok: bool, description: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("KENNELS_MOTION_FAIL: "+description)

func _pose(actor: BattleUnit) -> Array:
	if actor.qa_command_texture != null and actor.art_sprite.texture == actor.qa_command_texture:
		return ["command",0]
	for clip in ["idle","walk","attack","hit","death"]:
		for cel in range(actor.sprite_frames.get_frame_count(clip)):
			if actor.art_sprite.texture == actor.sprite_frames.get_frame_texture(clip,cel):
				return [clip,cel]
	return ["unknown",-1]

func _log(row: Dictionary) -> void:
	if ledger != null:
		row["sample"] = sample_index
		row["engine_frame"] = Engine.get_process_frames()
		ledger.store_line(JSON.stringify(row))

func _drawn_frame() -> void:
	await _frame()
	if drawn:
		await RenderingServer.frame_post_draw

func _sample(b: Control, stage: String) -> void:
	var h: Node2D = b.kennels_tactics
	var samples: Array[Dictionary] = []
	for i in range(b.units.size()):
		var actor: BattleUnit = b.units[i]
		if actor.team != 1:
			continue
		var pose := _pose(actor)
		var clip: String = pose[0]
		var cel: int = pose[1]
		var step: Vector2 = actor.position - last_positions.get(i,actor.position)
		last_positions[i] = actor.position
		var stats: Dictionary = actor_stats[i]
		var cels: Array = stats.cels.get(clip,[])
		if not cel in cels:
			cels.append(cel)
			cels.sort()
		stats.cels[clip] = cels
		if stage == "combat" and actor.alive:
			var moving := step.length() >= 0.20
			var lunge: bool = h.running and h.phase == h.LUNGE and h.source == actor
			if moving:
				stats.travel += step.length()
				stats.moving_clips[clip] = 1 + int(stats.moving_clips.get(clip,0))
				if clip == "walk" and absf(step.x) > 0.65 and absf(step.x) > absf(step.y)*0.55:
					stats.horizontal_walk += 1
					if actor.art_sprite.flip_h != (step.x < 0.0):
						stats.wrong_facing += 1
				if lunge:
					stats.lunge_travel += 1
					stats.lunge_walk += int(clip == "walk")
					var actual_hit: bool = clip == "hit" and actor.hp < float(last_hp.get(i,actor.hp))
					stats.lunge_hit_frames += int(actual_hit)
					if clip == "walk":
						# Compare to traversed path, not an assumed animation
						# state. Allow precision at exact cell boundaries.
						var stride: float = h.origin.distance_to(actor.position) / BattleUnit.C3_WALK_PIXELS_PER_FRAME
						var low := int(maxf(0.0,stride-0.005)) % 6
						var high := int(stride+0.005) % 6
						if cel != low and cel != high:
							stats.lunge_phase_errors += 1
			if not moving and clip == "walk" and cel > 0 and actor.combat_started and not actor.attack_animating and not actor.visual_moving:
				stop_streak[i] = 1 + int(stop_streak.get(i,0))
				stats.longest_extended_stop = maxi(stats.longest_extended_stop,stop_streak[i])
				if stop_streak[i] >= 3:
					stats.extended_stop_frames += 1
			else:
				stop_streak[i] = 0
			if clip == "walk" and last_pose.get(i,[]) != pose:
				stats.walk_pose_changes += 1
		last_pose[i] = pose
		last_hp[i] = actor.hp
		stats.unknown += int(clip == "unknown")
		samples.append({"index":i,"role":stats.role,"p":[actor.position.x,actor.position.y],"step":[step.x,step.y],
			"hp":actor.hp,"alive":actor.alive,"clip":clip,"cel":cel,"state":actor.frame_state,
			"left":actor.art_sprite.flip_h,"moving":actor.visual_moving,"native_ai":actor.combat_started,
			"opacity":actor.modulate.a,"art_opacity":actor.art_sprite.modulate.a})
	_log({"type":"frame","stage":stage,"seconds":b.combat_elapsed,"phase":h.phase,"actors":samples})
	sample_index += 1

func _motion_damage(attacker: BattleUnit, victim: BattleUnit, amount: float, b: Control) -> void:
	_damage(attacker,victim,amount,b,true)
	_log({"type":"damage","actor":b.units.find(attacker),"victim":b.units.find(victim),"amount":amount,
		"pose":_pose(attacker) if attacker.team == 1 else [],"seconds":b.combat_elapsed})

func _fight(candidate: String, formation: int, party: Array) -> Dictionary:
	var b := await _open(candidate,formation,party)
	if b == null:
		return {}
	var h: Node2D = b.kennels_tactics
	_opening(b,"packed")
	var id := candidate+"_"+str(formation)+"_"+"_".join(party)
	ledger = FileAccess.open(output.path_join(id+".jsonl"),FileAccess.WRITE)
	_check(ledger != null,"frame ledger opened")
	if ledger == null:
		return {}
	actor_stats = {}
	last_positions = {}
	stop_streak = {}
	last_pose = {}
	last_hp = {}
	sample_index = 0
	active_hits = []
	for i in range(b.units.size()):
		var actor: BattleUnit = b.units[i]
		actor.diagnostic_damage.connect(_motion_damage.bind(b))
		if actor.team == 1:
			actor_stats[i] = {"role":"handler" if actor == h.handler else "hound","cels":{},"travel":0.0,
				"moving_clips":{},"horizontal_walk":0,"wrong_facing":0,"lunge_travel":0,"lunge_walk":0,"lunge_hit_frames":0,"lunge_phase_errors":0,
				"longest_extended_stop":0,"extended_stop_frames":0,"walk_pose_changes":0,"unknown":0}
	session.hidden_panel = true
	# Real preparation, then normal planner start and all natural fight
	# ticks, including an unforced one-second death/result tail.
	for i in range(60):
		await _drawn_frame()
		_sample(b,"prep")
	b.combat_plan_controller.start_planned_battle()
	_check(b.combat_started,"actual planner started (intro may still be running)")
	for i in range(6000):
		await _drawn_frame()
		_sample(b,"combat" if b.combat_live else ("terminal" if b.battle_finished else "intro"))
		if b.battle_finished:
			break
	_check(b.battle_finished and not h.running and not h.held,"terminal cleanup")
	var end := _mechanical_snapshot(b)
	var seconds: float = b.combat_elapsed
	var win: bool = state.last_battle_won
	for i in range(60):
		await _drawn_frame()
		_sample(b,"result")
	_check(not state.has_active_card() and state.cards_resolved == 0 and state.gold == 200 and save.shared.path.is_empty(),"no campaign/save/reward change")
	for stats: Dictionary in actor_stats.values():
		_check(stats.unknown == 0,"known authored displayed cels")
		_check(stats.wrong_facing == 0,"horizontal walk follows displacement")
		_check(stats.lunge_walk + stats.lunge_hit_frames == stats.lunge_travel,"ongoing real lunge walks except real received HP damage")
		_check(stats.lunge_phase_errors == 0,"stride phase resumes at distance along path")
		_check(stats.extended_stop_frames == 0,"no stationary extended walk beyond two samples")
		if stats.cels.has("death"):
			_check(stats.cels.death == [0,1,2,3,4,5],"all authored death cels observed naturally")
	var row := {"case":id,"win":win,"seconds":seconds,"samples":sample_index,"actors":actor_stats,
		"hits":active_hits.duplicate(true),"end":end,"launches":h.launches,"contacts":h.contacts}
	if ledger != null:
		ledger.close()
		ledger = null
	print("KENNELS_MOTION_CASE "+JSON.stringify(row))
	return row

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 1 and args.size() != 4:
		push_error("Usage: output [pair_b|pair_c 0|1 solo|trio|ranger|ranger_jack]")
		quit(1)
		return
	output = args[0]
	drawn = DisplayServer.get_name() != "headless"
	DirAccess.make_dir_recursive_absolute(output)
	state = root.get_node("RunState")
	save = load("res://scripts/core/run_save_service.gd")
	change_scene_to_file(HUB)
	var hub := await _wait_scene(HUB)
	if not is_instance_valid(hub):
		quit(1)
		return
	session = hub.session
	for row: Dictionary in hub.get_entries():
		for key in ROUTES:
			if row.id == ROUTES[key]:
				entries[key] = row
	_check(entries.size() == ROUTES.size(),"actual QA routes available")
	var cases: Array = []
	if args.size() == 4:
		var parties := {"solo":["knight"],"trio":["knight","ranger","mage"],"ranger":["ranger"],"ranger_jack":["ranger","jack"]}
		if not args[1] in ["pair_b","pair_c"] or not args[2] in ["0","1"] or not parties.has(args[3]):
			quit(1)
			return
		cases.append([args[1],int(args[2]),parties[args[3]]])
	else:
		for candidate in ["pair_b","pair_c"]:
			for formation in [0,1]:
				for party in [["knight"],["ranger"],["mage"],["knight","mage"],["ranger","jack"],["knight","ranger","mage"]]:
					cases.append([candidate,formation,party])
	var results: Array = []
	for i in range(cases.size()):
		var spec: Array = cases[i]
		results.append(await _fight(spec[0],spec[1],spec[2]))
		if i < cases.size()-1:
			await _back()
	_check(contact_hits > 0 and contact_good == contact_hits,"real positive enemy contact")
	var result := {"checks":checks,"failures":failures,"display":DisplayServer.get_name(),"fixed_fps":60,"frame_sample":"post_draw" if drawn else "next_process_frame","cases":results,
		"contact_hits":contact_hits,"correct_contact":contact_good,"lunge_hits":lunge_hits}
	var report := FileAccess.open(output.path_join("motion.json"),FileAccess.WRITE)
	if report == null:
		quit(1)
		return
	report.store_string(JSON.stringify(result,"\t"))
	report.close()
	print("KENNELS_MOTION_RESULT "+JSON.stringify({"checks":checks,"failures":failures,"cases":results.size(),"contact_hits":contact_hits,"correct_contact":contact_good,"lunge_hits":lunge_hits}))
	quit(0 if failures == 0 else 1)
