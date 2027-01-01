extends "res://scripts/dev/combat_diversity_armory_original_audit.gd"
## Natural isolated fights; no new gameplay, mock poses or forced strikes.
## Weapon head samples are source-cel coordinates (pixel centres) on attack 3.
## They are a screen-space readability diagnostic, NOT a second hit test.
const WEAPON_REGIONS := {
	"crypt_guard":Rect2i(135,37,17,27), # poleaxe blade
	"bone_bailiff":Rect2i(117,43,10,16), # hammer head
	"bone_thrall":Rect2i(108,39,27,10), # sword blade
}
const PARTIES_BY_NAME := {"solo":["knight"],"ranger":["ranger"],"mage":["mage"],"duo":["knight","mage"],
	"trio":["knight","ranger","mage"],"jack":["ranger","knight","mage","jack"]}
const BASELINE := "res://docs/qa/combat_diversity_42/cases.json"
const NATIVE_BASELINE := "res://docs/qa/combat_diversity_43/native_baseline.json"
var output := ""
var ledger: FileAccess
var drawn := false
var sample_index := 0
var samples: Dictionary
var last_positions: Dictionary
var alpha_points: Dictionary = {}
var weapon_points: Dictionary = {}
var evidence: Array[Dictionary] = []
var sweep_resolutions: Array[Dictionary] = []
var baseline: Dictionary = {}
var exact_cases := 0

func _check(ok: bool, description: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("ARMORY_MOTION_FAIL: "+description)

func _log(row: Dictionary) -> void:
	if ledger != null:
		row["sample"] = sample_index
		row["engine_frame"] = Engine.get_process_frames()
		ledger.store_line(JSON.stringify(row))

func _after_frame() -> void:
	await _frame()
	if drawn:
		await RenderingServer.frame_post_draw

func _pixel_world(sprite: Sprite2D, point: Vector2) -> Vector2:
	var size := sprite.texture.get_size()
	if sprite.flip_h:
		point.x = size.x-point.x
	if sprite.flip_v:
		point.y = size.y-point.y
	return sprite.global_transform * (sprite.get_rect().position+point)

func _painted_points(texture: Texture2D, region: Rect2i, step: int, cache: Dictionary) -> PackedVector2Array:
	var id := texture.get_instance_id()
	if cache.has(id):
		return cache[id]
	var image := texture.get_image()
	var points := PackedVector2Array()
	if image == null:
		return points
	var rect := region.intersection(Rect2i(Vector2i.ZERO,image.get_size()))
	for y in range(rect.position.y,rect.end.y,step):
		for x in range(rect.position.x,rect.end.x,step):
			if image.get_pixel(x,y).a >= 0.6:
				points.append(Vector2(x+0.5,y+0.5))
	cache[id] = points
	return points

func _weapon_region(attacker: BattleUnit) -> Rect2i:
	return WEAPON_REGIONS[attacker.visual_role]

func _weapon_gap(attacker: BattleUnit, victim: BattleUnit) -> Dictionary:
	# Actual displayed cel and post-damage victim sprite; sample opaque
	# weapon pixels, not the padded cell or the victim's collision circle.
	var a := attacker.art_sprite
	var v := victim.art_sprite
	var blade := _painted_points(a.texture,_weapon_region(attacker),1,weapon_points)
	var body := _painted_points(v.texture,Rect2i(Vector2i.ZERO,Vector2i(v.texture.get_size())),2,alpha_points)
	_check(not blade.is_empty() and not body.is_empty(),"weapon/victim painted pixels exist")
	if blade.is_empty() or body.is_empty():
		return {}
	var world_body := PackedVector2Array()
	for p in body:
		world_body.append(_pixel_world(v,p))
	var best := INF
	var weapon := Vector2.ZERO
	var target := Vector2.ZERO
	for p in blade:
		var w := _pixel_world(a,p)
		for q in world_body:
			var d := w.distance_squared_to(q)
			if d < best:
				best = d
				weapon = w
				target = q
	return {"gap_px":snappedf(sqrt(best),0.01),"weapon":[weapon.x,weapon.y],"painted_victim":[target.x,target.y],
		"source_to_target":[victim.global_position.x-attacker.global_position.x,victim.global_position.y-attacker.global_position.y],
		"victim_pose":_cel(victim),"victim_visible":v.is_visible_in_tree(),"weapon_pixels":blade.size()}

func _ordinary_motion(attacker: BattleUnit,victim: BattleUnit,amount: float,b: Control) -> void:
	_record_damage(attacker,victim,amount,b,"ordinary",true)
	if attacker.team != 1 or amount <= 0.0:
		return
	var row := {"type":"contact","kind":"ordinary","role":attacker.visual_role,"victim":victim.visual_role,
		"actor_index":b.units.find(attacker),"victim_index":b.units.find(victim),"amount":amount,
		"seconds":b.combat_elapsed,"pose":_cel(attacker),"left":attacker.art_sprite.flip_h,"attack_variant":attacker.qa_attack_variant}
	row.merge(_weapon_gap(attacker,victim))
	evidence.append(row)
	_log(row.duplicate(true))

func _sweep_motion(b: Control) -> void:
	_sweep_resolve(b,true)
	var h: Node2D = b.armory_hazard
	var members: Array = []
	for a: BattleUnit in b.units:
		if a.team == 0 and a.alive and a.combat_started and h.contains(a.position):
			members.append(b.units.find(a))
	var row := {"type":"resolve","seconds":b.combat_elapsed,"angle":70 if h.narrow_sweep else 110,
		"origin":[h.locked_origin.x,h.locked_origin.y],"direction":[h.locked_direction.x,h.locked_direction.y],
		"members":members,"pose":_cel(h.source),"losses":[]}
	sweep_resolutions.append(row)
	_log(row.duplicate(true))

func _sweep_loss(victim: BattleUnit, amount: float,b: Control) -> void:
	_sweep_damage(victim,amount,b,true)
	var h: Node2D = b.armory_hazard
	_check(not sweep_resolutions.is_empty(),"sweep loss has actual resolve")
	if sweep_resolutions.is_empty():
		return
	var row := {"type":"contact","kind":"sweep","role":h.source.visual_role,"victim":victim.visual_role,
		"actor_index":b.units.find(h.source),"victim_index":b.units.find(victim),"amount":amount,
		"seconds":b.combat_elapsed,"pose":_cel(h.source),"left":h.source.art_sprite.flip_h,
		"distance":h.locked_origin.distance_to(victim.position)}
	_check(row.victim_index in sweep_resolutions[-1].members,"victim was current sector member at resolution")
	sweep_resolutions[-1].losses.append(row.victim_index)
	evidence.append(row)
	_log(row.duplicate(true))

var last_display_tick := -1

func _sample(b: Control, stage: String) -> void:
	# Rendering holds a pose between 60 Hz steps. Count consecutive AI
	# stops in simulation ticks while still observing every rendered frame.
	var advanced: bool = last_display_tick != b.tempo.ticks
	last_display_tick = b.tempo.ticks
	var h: Node2D = b.armory_hazard
	var actors: Array[Dictionary] = []
	for i in range(b.units.size()):
		var a: BattleUnit = b.units[i]
		if a.team != 1:
			continue
		var pose := _cel(a)
		var clip := pose.get_slice(":",0)
		var cel := int(pose.get_slice(":",1))
		var step: Vector2 = a.position-last_positions.get(i,a.position)
		last_positions[i] = a.position
		var stats: Dictionary = samples[i]
		var cels: Array = stats.cels.get(clip,[])
		if not cel in cels:
			cels.append(cel)
			cels.sort()
		stats.cels[clip] = cels
		stats.unknown += int(pose.is_empty())
		if stage == "combat" and a.alive:
			if step.length() >= 0.20:
				stats.travel += step.length()
				stats.moving_clips[clip] = 1+int(stats.moving_clips.get(clip,0))
				if clip == "walk" and absf(step.x)>0.65 and absf(step.x)>absf(step.y)*0.55:
					stats.horizontal_walk += 1
					stats.wrong_facing += int(a.art_sprite.flip_h != (step.x < 0.0))
			if step.length()<0.20 and clip=="walk" and cel>0 and not a.attack_animating and not a.visual_moving:
				stats.stop_streak += int(advanced)
				stats.longest_stop = maxi(stats.longest_stop,stats.stop_streak)
				stats.extended_stop_frames += int(stats.stop_streak>=3)
			else:
				stats.stop_streak = 0
			if h.held and a==h.source:
				_check(a.position.is_equal_approx(h.locked_origin),"held source stays at warned origin")
		actors.append({"index":i,"role":a.visual_role,"p":[a.position.x,a.position.y],"step":[step.x,step.y],
			"hp":a.hp,"alive":a.alive,"clip":clip,"cel":cel,"state":a.frame_state,
			"left":a.art_sprite.flip_h,"moving":a.visual_moving,"native_ai":a.combat_started,
			"held":a.qa_held_attack_cel,"opacity":a.modulate.a,"art_opacity":a.art_sprite.modulate.a})
	_log({"type":"frame","stage":stage,"seconds":b.combat_elapsed,"phase":h.phase,"actors":actors})
	sample_index += 1

func _key(candidate: String, formation: int, party: Array, policy: String) -> String:
	return candidate+"_"+str(formation)+"_"+"_".join(party)+"_"+policy

func _fight(candidate: String, formation: int, party: Array, policy: String) -> Dictionary:
	var b := await _open(candidate,formation,party)
	if b == null:
		return {}
	_opening(b,policy)
	var h: Node2D = b.armory_hazard
	var id := _key(candidate,formation,party,policy)
	ledger = FileAccess.open(output.path_join(id+".jsonl"),FileAccess.WRITE)
	_check(ledger!=null,"frame ledger open")
	if ledger == null:
		return {}
	samples = {}
	last_positions = {}
	alpha_points = {}
	weapon_points = {}
	evidence = []
	sweep_resolutions = []
	events = []
	sample_index = 0
	last_display_tick = -1
	for i in range(b.units.size()):
		var a: BattleUnit = b.units[i]
		a.diagnostic_damage.connect(_ordinary_motion.bind(b))
		if a.team == 1:
			samples[i] = {"role":a.visual_role,"cels":{},"travel":0.0,"moving_clips":{},"horizontal_walk":0,"wrong_facing":0,
				"stop_streak":0,"longest_stop":0,"extended_stop_frames":0,"unknown":0}
	h.sweep_resolving.connect(_sweep_motion.bind(b))
	h.sweep_damage.connect(_sweep_loss.bind(b))
	# Exactly the same pre-start wait and digest sampling order as 4.2.
	await _frame()
	_sample_captions(b)
	session.hidden_panel = true
	if drawn:
		await RenderingServer.frame_post_draw
	_sample(b,"prep")
	var digest := HashingContext.new()
	digest.start(HashingContext.HASH_SHA256)
	b.combat_plan_controller.start_planned_battle()
	var ticks := 0
	var last_tick := -1
	for i in range(6000):
		await _frame()
		# The archived 4.2 digest contains the intro and every combat tick.
		# Sample it before draw, independently of the full video ledger.
		if b.tempo.ticks == 0 or b.tempo.ticks != last_tick:
			last_tick = b.tempo.ticks
			ticks += 1
			_motion_digest(b,digest)
		elif not drawn:
			# Headless 4.3 contact evidence samples each step exactly once.
			# A native ledger below still includes every displayed frame.
			continue
		_sample_visual(b)
		_sample_captions(b)
		if drawn:
			await RenderingServer.frame_post_draw
		_sample(b,"combat" if b.combat_live else ("terminal" if b.battle_finished else "intro"))
		if b.battle_finished:
			break
	_check(b.battle_finished and not h.running and not h.held and h.footprint.is_empty(),"terminal cleanup")
	var seconds: float = b.combat_elapsed
	var compact := {"candidate":candidate,"formation":formation,"party":party,"policy":policy,"win":state.last_battle_won,
		"seconds":seconds,"ticks":ticks,"motion_sha256":digest.finish().hex_encode(),"ledger_sha256":_sha(var_to_bytes(events)),
		"event_count":events.size(),"warnings":h.warnings,"resolves":h.resolves,"hits":h.hits,"sweep_damage":h.damage_dealt,"recovery_damage":h.recovery_damage}
	var same: bool = baseline.has(id)
	if same:
		for field in compact:
			var expected = baseline[id].get(field)
			var actual = compact[field]
			if not (is_equal_approx(float(actual),float(expected)) if actual is float and expected is float else actual == expected):
				same = false
				print("ARMORY_MOTION_FIELD_DIFF "+field+" "+str(compact[field])+" != "+str(baseline[id].get(field)))
	_check(same,"exact 4.2 mechanical digest/ordered damage "+id)
	if not same:
		print("ARMORY_MOTION_DIFF "+JSON.stringify(compact))
	exact_cases += int(same)
	for i in range(60):
		await _after_frame()
		_sample(b,"result")
	for stats: Dictionary in samples.values():
		_check(stats.unknown==0,"all displayed enemy cels known")
		_check(stats.wrong_facing==0,"horizontal walk follows actual displacement")
		_check(stats.extended_stop_frames==0,"no extended walk drawing after three stationary samples")
		if stats.cels.has("death"):
			_check(stats.cels.death==[0,1,2,3,4,5],"full six-cel native death")
	for resolve in sweep_resolutions:
		_check(resolve.members==resolve.losses,"actual resolve hits all current occupants exactly once")
	_check(not state.has_active_card() and state.cards_resolved==0 and state.gold==200 and save.shared.path.is_empty(),"isolation preserved")
	var row := {"case":id,"mechanics":compact,"samples":sample_index,"actors":samples,"contacts":evidence,
		"sweep_resolutions":sweep_resolutions,"matches_42":same}
	ledger.close()
	ledger = null
	print("ARMORY_MOTION_CASE "+JSON.stringify({"case":id,"samples":sample_index,"matches_42":same,"contacts":evidence.size(),"resolves":sweep_resolutions.size()}))
	return row

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size()!=1 and args.size()!=5:
		push_error("Usage: output [original_a|original_b|original_c 0|1 solo|ranger|mage|duo|trio|jack packed|screened|spread_assault]")
		quit(1)
		return
	output = args[0]
	drawn = DisplayServer.get_name()!="headless"
	DirAccess.make_dir_recursive_absolute(output)
	var base = JSON.parse_string(FileAccess.get_file_as_string(NATIVE_BASELINE if drawn else BASELINE))
	for row: Dictionary in base.cases:
		baseline[_key(row.candidate,row.formation,row.party,row.policy)] = row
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
	_check(entries.size()==6,"all actual QA routes present")
	var cases: Array = []
	if args.size()==5:
		if not args[1] in ["original_a","original_b","original_c"] or not args[2] in ["0","1"] or not PARTIES_BY_NAME.has(args[3]) or not args[4] in ["packed","screened","spread_assault"]:
			quit(1)
			return
		if drawn and (args[3] != "trio" or args[4] != "packed"):
			push_error("Native comparison requires existing 4.2 trio/packed baseline")
			quit(1)
			return
		cases.append([args[1],int(args[2]),PARTIES_BY_NAME[args[3]],args[4]])
	elif drawn:
		push_error("Native recording requires one explicit route")
		quit(1)
		return
	else:
		for formation in [0,1]:
			for party in PARTIES:
				for policy in ["packed","screened","spread_assault"]:
					cases.append(["original_b",formation,party,policy])
			for route in ["original_a","original_c"]:
				cases.append([route,formation,PARTIES_BY_NAME.trio,"packed"])
	var results: Array = []
	for i in range(cases.size()):
		var spec: Array = cases[i]
		results.append(await _fight(spec[0],spec[1],spec[2],spec[3]))
		await _back()
	_check(exact_cases==cases.size(),"all sampled cases match 4.2")
	_check(caption_body_intersections==0 and caption_owner_errors==0 and caption_samples>0,"actual readout obstacles/owners")
	if cases.size()>1:
		_check(contact_counts.values().all(func(n: int) -> bool: return n>0) and sweep_damage_contacts>0,"all role contacts and sweep covered")
	for row in results:
		_check(not row.is_empty(),"all requested motion cases recorded")
	var report := {"checks":checks,"failures":failures,"display":DisplayServer.get_name(),"fixed_fps":60,
		"frame_sample":"post_draw" if drawn else "next_process_frame","cases":results,"exact_cases":exact_cases,
		"ordinary_contacts":contact_counts,"sweep_contacts":sweep_contacts,"sweep_damage_contacts":sweep_damage_contacts,
		"caption_rects":caption_rects,"caption_body_intersections":caption_body_intersections,"caption_owner_errors":caption_owner_errors}
	var file := FileAccess.open(output.path_join("motion.json"),FileAccess.WRITE)
	if file==null:
		quit(1)
		return
	file.store_string(JSON.stringify(report,"\t"))
	file.close()
	print("ARMORY_MOTION_RESULT "+JSON.stringify({"checks":checks,"failures":failures,"cases":results.size(),"exact_cases":exact_cases,
		"ordinary_contacts":contact_counts,"sweep_contacts":sweep_contacts,"sweep_damage_contacts":sweep_damage_contacts}))
	quit(0 if failures==0 else 1)
