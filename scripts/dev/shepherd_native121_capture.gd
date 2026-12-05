extends SceneTree
# QA only. One authentic isolated F6 fight per process; Movie Maker records
# actual framebuffer and mixer on a fixed 60 Hz clock. No damage injection.
const SPECIAL121 := {
	"shepherd_knight_rear": {
		"scene": "card:bone_shepherd",
		"roles": [
			"knight"
		],
		"order": "hold",
		"delay": 12,
		"kind": "whistle"
	},
	"shepherd_ranger_rear": {
		"scene": "card:bone_shepherd",
		"roles": [
			"ranger"
		],
		"order": "hold",
		"delay": 12,
		"kind": "whistle"
	},
	"shepherd_mage_rear": {
		"scene": "card:bone_shepherd",
		"roles": [
			"mage"
		],
		"order": "hold",
		"delay": 12,
		"kind": "whistle"
	}
}
const ROUTES := {
	"shepherd_knight_rear":"card:bone_shepherd",
	"shepherd_ranger_rear":"card:bone_shepherd",
	"shepherd_mage_rear":"card:bone_shepherd",
	"last_bell_jack":"card:last_bell",
	"two_uniforms":"road_battle:act2_two_uniforms",
	"bone_warden":"card:bone_warden",
	"gart":"road_battle:act2_gart_xiii",
	"crypt_guard":"card:crypt_guard",
	"funeral_procession":"card:funeral_procession",
	"sack_under_canvas":"road_battle:act2_sack_under_canvas",
	"broken_signpost":"road_battle:act2_broken_signpost",
	"sealed_granary":"road_battle:act2_sealed_granary",
	"bone_shepherd":"card:bone_shepherd",
	"defiled_laboratory":"card:defiled_laboratory",
	"threadbare_theatre":"card:threadbare_theatre",
	"medic_solo":"road_battle:act2_sealed_granary",
	"lab_solo":"card:defiled_laboratory",
	"scout_solo":"road_battle:act2_watchtower_whistle",
	"trapper_solo":"road_battle:act2_snare_on_trail",
	"firepot_solo":"road_battle:act2_burning_hay",
	"banner_solo":"road_battle:act2_guard_change",
	"cutthroat_solo":"road_battle:act2_false_pass",
	"firepot_trio":"road_battle:act2_burning_hay",
	"cutthroat_trio":"road_battle:act2_false_pass",
	"crossing_solo":"card:black_crossing",
	"lantern_solo":"card:black_lantern_road",
	"court_solo":"card:court_of_the_mute",
}
const ENEMY101_ROUTES := ["crossing_solo", "lantern_solo", "court_solo"]
const ROAD102_ROUTES := ["scout_solo", "trapper_solo", "firepot_solo", "banner_solo", "cutthroat_solo", "firepot_trio", "cutthroat_trio"]
const MAX_FRAMES := 3600
const RESULT_TAIL := 120
var route := ""
var variant := "live"
var out := ""
var log_file: FileAccess
var frame_i := -1
var phase_count := 0
var attack_count := 0
var damage_count := 0
var jack_seen := false
var previous: Dictionary = {}

func _initialize() -> void:
	call_deferred("_run")

func _log(row: Dictionary) -> void:
	row["route"] = route
	row["sample"] = frame_i
	row["engine_frame"] = Engine.get_process_frames()
	log_file.store_line(JSON.stringify(row))

func _fail(message: String) -> void:
	push_error("NATURAL_AV_FAIL: "+message)
	if log_file != null:
		_log({"type":"failure","message":message})
		log_file.close()
	quit(1)

func _wait_hub() -> Node:
	for i in range(600):
		await process_frame
		if current_scene != null and current_scene.scene_file_path.ends_with("qa_hub.tscn") and not current_scene.get_entries().is_empty():
			return current_scene
	return null

func _actor(u: BattleUnit) -> Dictionary:
	return {"id":u.get_instance_id(),"role":u.visual_role,"team":u.team,"p":[u.global_position.x,u.global_position.y],"hp":u.hp,"alive":u.alive}

func _attack(a: BattleUnit, v: BattleUnit) -> void:
	attack_count+=1
	_log({"type":"attack","actor":_actor(a),"victim":_actor(v),"distance":a.global_position.distance_to(v.global_position),"range":a.attack_range})

func _damage(a: BattleUnit, v: BattleUnit, amount: float) -> void:
	damage_count+=1
	_log({"type":"damage","actor":_actor(a),"victim":_actor(v),"amount":amount})

func _heal(a: BattleUnit, v: BattleUnit, amount: float) -> void:
	_log({"type":"heal","actor":_actor(a),"victim":_actor(v),"amount":amount})

func _received(v: BattleUnit, amount: float) -> void:
	_log({"type":"received","victim":_actor(v),"amount":amount})

func _phase(u: BattleUnit) -> void:
	phase_count+=1
	_log({"type":"phase","actor":_actor(u)})

func _requested(u: BattleUnit, event: String) -> void:
	_log({"type":"actor_cue","event":event,"actor":_actor(u),"anim":u.frame_state,"attacking":u.attack_animating})

func _cue(event: String, role: String, family: String, disposition: String, voice: int, displaced: int) -> void:
	_log({"type":"cue","event":event,"role":role,"family":family,"disposition":disposition,"voice":voice,"displaced_priority":displaced})

func _connect_units(b: Control) -> void:
	for u: BattleUnit in b.units:
		if u.visual_role=="jack": jack_seen=true
		if not u.diagnostic_attack.is_connected(_attack):
			u.diagnostic_attack.connect(_attack)
			u.diagnostic_damage.connect(_damage)
			if (variant.begins_with("enemy96_") or variant.begins_with("enemy97_")):
				u.diagnostic_heal.connect(_heal)
			u.damage_received.connect(_received)
			u.diagnostic_audio_requested.connect(_requested)
			u.boss_enraged.connect(_phase)

func _sample(b: Control) -> void:
	for u: BattleUnit in b.units:
		if not is_instance_valid(u.art_sprite): continue
		var a: Dictionary = _actor(u)
		var key: int = u.get_instance_id()
		var d: Vector2 = u.global_position-previous.get(key,u.global_position)
		previous[key]=u.global_position
		var cel := -1
		if u.sprite_frames!=null and u.sprite_frames.has_animation(u.frame_state):
			for f in range(u.sprite_frames.get_frame_count(u.frame_state)):
				if u.art_sprite.texture==u.sprite_frames.get_frame_texture(u.frame_state,f):
					cel=f
					break
		var source_left: bool = not u.uses_polished_enemy_art and u.SOURCE_FACES_LEFT_ROLES.has(u.visual_role)
		var facing_left: bool = u.art_sprite.flip_h!=source_left
		var sole: Vector2 = u.art_sprite.to_global(Vector2(0,u.get_animation_sole_y()-48.0))
		a.merge({"type":"pose","anim":u.frame_state,"cel":cel,"dx":d.x,"dy":d.y,"facing_left":facing_left,"combat_started":u.combat_started,"moving":u.visual_moving,"attacking":u.attack_animating,"enraged":u.enraged,"alpha":u.modulate.a,"visible":u.art_sprite.is_visible_in_tree(),"sole_error":sole.y-u.global_position.y-u.FLOOR_CONTACT_Y})
		if variant == "enemy_sync" or variant.begins_with("enemy96_") or variant.begins_with("enemy97_"):
			# Keep actual displayed pose separate from the simulation state.
			# Returning to an idle texture during attack recovery is legitimate.
			var displayed_anim: String = u.frame_state if cel >= 0 else ""
			var displayed_cel: int = cel
			if cel < 0 and u.sprite_frames != null:
				for anim: StringName in u.sprite_frames.get_animation_names():
					for f in range(u.sprite_frames.get_frame_count(anim)):
						if u.art_sprite.texture == u.sprite_frames.get_frame_texture(anim,f):
							displayed_anim = String(anim)
							displayed_cel = f
							break
					if displayed_cel >= 0:
						break
			a.merge({"displayed_anim":displayed_anim,"displayed_cel":displayed_cel,"polished":u.uses_polished_enemy_art,
				"art_scale":[u.art_sprite.scale.x,u.art_sprite.scale.y],"root_scale":[u.scale.x,u.scale.y],
				"art_rotation":u.art_sprite.rotation,"state_elapsed":u.frame_time})
		_log(a)

# Observe the actual special controllers, not synthetic ability calls.
func _sample_specials(b: Control) -> void:
	if is_instance_valid(b.shepherd_whistle_controller):
		var c: BoneShepherdWhistleController = b.shepherd_whistle_controller
		_log({"type":"special","kind":"whistle","phase":c.phase,"warnings":c.warning_count,"rushes":c.rush_count,"expiries":c.expiry_count})
	if is_instance_valid(b.laboratory_hazards_controller):
		var c: LaboratoryHazardController = b.laboratory_hazards_controller
		_log({"type":"special","kind":"laboratory","phase":c.phase,"warnings":c.warnings,"pulses":c.pulses,"spills":c.spills,"zones":c.zones.size(),"running":c.running})
	if is_instance_valid(b.thread_tether_controller):
		var c: ThreadTetherController = b.thread_tether_controller
		_log({"type":"special","kind":"threads","connected":c.connections_made,"broken":c.connections_broken,"master_death_breaks":c.master_death_breaks,"running":c.running})

# Additional encounter-specific controller observations; never advance or modify them.
func _sample_enemy101(b: Control) -> void:
	if is_instance_valid(b.black_crossing_surge_controller):
		var c: BlackCrossingSurgeController = b.black_crossing_surge_controller
		_log({"type":"special","kind":"crossing","phase":c.phase,"warnings":c.warnings,"surges":c.surges,"units_pushed":c.units_pushed,"slow_resets":c.slow_resets,"running":c.running})
	if is_instance_valid(b.black_lantern_light_controller):
		var c: BlackLanternLightController = b.black_lantern_light_controller
		_log({"type":"special","kind":"lantern","phase":c.get_phase(),"buffed_enemy_count":c.buffed_enemy_count,"running":c.running})
	if is_instance_valid(b.court_verdict_controller):
		var c: CourtVerdictController = b.court_verdict_controller
		_log({"type":"special","kind":"court","phase":c.phase,"warnings":c.warnings,"verdicts":c.verdicts,"interrupted":c.interrupted,"bailiff_redirects":c.bailiff_redirects,"running":c.running})

# Read real Act II state after rendering; do not activate any role ability.
func _sample_road102(b: Control) -> void:
	var objective: BattleUnit = b.objective_actor
	var trapped: BattleUnit = b.snared
	var banner: BattleUnit = b.banner_actor
	var links: Array[String] = []
	for actor: BattleUnit in b.banner_intervals:
		if is_instance_valid(actor):
			links.append("%s:%s" % [actor.visual_role, actor.attack_interval])
	links.sort()
	_log({"type":"special","kind":"road","wave":b.battle_wave_index,
		"objective_role":objective.visual_role if is_instance_valid(objective) else "",
		"objective_recovered":b.objective_recovered,
		"trap_present":is_instance_valid(b.trap_marker),"trap_armed":b.trap_armed,
		"trap_hits":b.trap_hits,"trap_consumed":b.trap_consumed,
		"snared_role":trapped.visual_role if is_instance_valid(trapped) else "",
		"snare_left":b.snare_left,
		"banner_alive":is_instance_valid(banner) and banner.alive,
		"banner_peak":b.banner_peak,"banner_links":links})
	for actor: BattleUnit in b.units:
		if actor.team != 1 or actor.visual_role != "road_cutthroat" or not actor.alive:
			continue
		var victim: BattleUnit = actor.target
		_log({"type":"target_observation","role":actor.visual_role,
			"target_role":victim.visual_role if is_instance_valid(victim) and victim.alive else ""})

# Fixture-only plan data uses existing authored tactics, targets and executor.
# No unit stats, positions, ability timers, damage or outcomes are assigned.
# Set a normal player-reachable rear deployment in the real encounter.
# This is fixture setup, not a drag-input test. Clamp through BattleUnit's
# existing placement rule; never alter the encounter or unit statistics.
func _prepare_rear_deployment(b: Control) -> bool:
	var heroes: Array[BattleUnit] = []
	var lambs: Array[BattleUnit] = []
	for u: BattleUnit in b.units:
		if u.team == 0 and u.alive:
			heroes.append(u)
		elif u.team == 1 and u.alive and u.visual_role == "ossuary_lamb":
			lambs.append(u)
	if heroes.size() != 1 or lambs.size() != 2:
		return false
	var hero: BattleUnit = heroes[0]
	if not hero.placement_enabled or hero.placement_regions.is_empty() or hero.combat_started:
		return false
	var prior: Vector2 = hero.position
	var chosen: Vector2 = prior
	var best := -1.0
	# All candidates are clamped to legal body-radius-inset deployment.
	# Pick the point that maximizes the distance to the nearer lamb.
	for region in hero.placement_regions:
		for corner in [region.position, Vector2(region.position.x, region.end.y), Vector2(region.end.x, region.position.y), region.end]:
			var candidate: Vector2 = hero._clamp_to_placement_regions(corner)
			var gap := INF
			for lamb in lambs:
				gap = minf(gap, candidate.distance_to(lamb.position))
			if gap > best:
				best = gap
				chosen = candidate
	if not chosen.is_equal_approx(hero._clamp_to_placement_regions(chosen)):
		return false
	hero.position = chosen
	if hero._overlaps_friendly_unit():
		hero.position = prior
		return false
	hero.z_index = int(hero.position.y)
	hero.queue_redraw()
	_log({"type":"fixture_deployment","hero":hero.visual_role,"from":[prior.x,prior.y],"to":[chosen.x,chosen.y],
		"nearest_lamb_distance":best,"legal":true})
	return true


func _prepare_special_plan(b: Control) -> bool:
	var plan: Node = b.combat_plan_controller
	if not is_instance_valid(plan) or not plan.editable() or plan.plans.is_empty():
		return false
	var spec: Dictionary = SPECIAL121[route]
	var target: BattleUnit = null
	if spec.has("target"):
		for u: BattleUnit in b.units:
			if u.team == 1 and u.visual_role == spec["target"] and u.alive:
				target = u
				break
		if target == null:
			return false
	for role in plan.plans:
		var orders: Array[Dictionary] = []
		if spec["order"] == "hold":
			orders.append({"tactic":"defense","priority":"nearest","condition":"time","limit":int(spec["delay"]),"target":null})
			orders.append({"tactic":"assault","priority":"nearest","condition":"time","limit":4,"target":null})
		else:
			orders.append({"tactic":"hunt","priority":"support","condition":"time","limit":4,"target":weakref(target),"spawn_slot":plan.first_wave_enemies.find(target)})
		plan.plans[role].orders.assign(orders)
		_log({"type":"fixture_plan","hero":str(role),"mode":spec["order"],"target_role":target.visual_role if is_instance_valid(target) else "","delay":int(spec.get("delay",0))})
	plan.ui.refresh_board()
	return true

func _target_role(u: BattleUnit) -> String:
	return u.visual_role if is_instance_valid(u) and u.alive else ""

func _sample_special_details(b: Control) -> void:
	for u: BattleUnit in b.units:
		if not is_instance_valid(u):
			continue
		_log({"type":"special_actor","id":u.get_instance_id(),"role":u.visual_role,"team":u.team,"alive":u.alive,
			"target_role":_target_role(u.target),"rush_target_role":_target_role(u.shepherd_rush_target),
			"rush_multiplier":u.shepherd_rush_speed_multiplier,"wave_multiplier":u.wave_move_speed_multiplier,
			"damage_multiplier":u.damage_taken_multiplier,"position":[u.global_position.x,u.global_position.y]})
	if is_instance_valid(b.shepherd_whistle_controller):
		var whistle: BoneShepherdWhistleController = b.shepherd_whistle_controller
		_log({"type":"special_detail","kind":"whistle","target_role":_target_role(whistle.shared_target),"remaining":whistle.seconds_remaining})
	if is_instance_valid(b.thread_tether_controller):
		var threads: ThreadTetherController = b.thread_tether_controller
		var live_links: Array[String] = []
		for puppet: BattleUnit in threads.marionettes:
			if is_instance_valid(puppet) and puppet.alive and threads.is_linked(puppet):
				live_links.append(str(puppet.get_instance_id()))
		_log({"type":"special_detail","kind":"threads","master_alive":is_instance_valid(threads.puppeteer) and threads.puppeteer.alive,"live_links":live_links})
	if is_instance_valid(b.black_crossing_surge_controller):
		var crossing: BlackCrossingSurgeController = b.black_crossing_surge_controller
		_log({"type":"special_detail","kind":"crossing","lane_y":crossing.current_center_y,"remaining":crossing.remaining,"slowed":crossing.slowed_units.size()})
	if is_instance_valid(b.court_verdict_controller):
		var court: CourtVerdictController = b.court_verdict_controller
		_log({"type":"special_detail","kind":"court","marked_role":_target_role(court.marked_hero),"remaining":court.remaining,"affected":court.affected_bailiffs.size()})

func _start_real(b: Control) -> void:
	var plan: Node = b.combat_plan_controller
	if is_instance_valid(plan) and plan.editable():
		plan.start_planned_battle()
	else:
		b.fight_button.pressed.emit()

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size()<2 or args.size()>3 or not args[0].is_absolute_path() or not ROUTES.has(args[1]):
		_fail("Use -- <absolute output directory> <route key>")
		return
	if DisplayServer.get_name()=="headless":
		_fail("Native framebuffer and actual Movie Maker audio required")
		return
	out=args[0]
	route=args[1]
	if args.size()==3: variant=args[2]
	if variant not in ["live","knight_sync","pet_crossbow_sync","boss_sync","enemy_sync","enemy96_live","enemy97_live","enemy97_homunculus_live","enemy97_enemy101_live","enemy97_enemy103_live","enemy97_special121"]:
		_fail("Unknown pose variant")
		return
	if (variant == "enemy97_homunculus_live") != (route == "lab_solo"):
		_fail("Use lab_solo with enemy97_homunculus_live")
		return
	if (variant == "enemy97_enemy101_live") != (route in ENEMY101_ROUTES):
		_fail("Use a dedicated crossing/lantern/court route with enemy97_enemy101_live")
		return
	if (variant == "enemy97_enemy103_live") != (route in ROAD102_ROUTES):
		_fail("Use a dedicated Act II route with enemy97_enemy103_live")
		return
	if (variant == "enemy97_special121") != SPECIAL121.has(route):
		_fail("Use a dedicated special121 route")
		return
	DirAccess.make_dir_recursive_absolute(out)
	log_file=FileAccess.open(out.path_join("events.jsonl"),FileAccess.WRITE)
	if log_file==null:
		_fail("Cannot open telemetry")
		return
	root.size=Vector2i(1280,720)
	change_scene_to_file("res://scenes/dev/qa_hub.tscn")
	var hub: Node = await _wait_hub()
	if hub==null:
		_fail("QA Hub not available")
		return
	var session := root.get_node("QAHubSession")
	session.hidden_panel=true
	var id: String = ROUTES[route]
	var entry: Dictionary = {}
	for row in hub.get_entries():
		if row.id==id:
			entry=row
			break
	if entry.is_empty():
		_fail("Missing route "+id)
		return
	seed(713)
	var options := {"roles":["knight","ranger","mage"],"gold":200,"seed":713,"upgrades":true}
	if route in ["medic_solo","lab_solo","crossing_solo","lantern_solo","court_solo"] or (route in ROAD102_ROUTES and route.ends_with("_solo")):
		options["roles"]=["knight"]
	if variant == "enemy97_special121":
		options["roles"] = SPECIAL121[route]["roles"].duplicate()
		options["upgrades"] = false
	if route=="last_bell_jack":
		if not session.prepare(entry,options):
			_fail("Jack fixture preparation")
			return
		root.get_node("RunState").set_event_outcome("jack","recruited")
		if change_scene_to_file(entry.scene)!=OK:
			_fail("Jack fixture scene")
			return
	elif not session.launch_entry(entry,options):
		_fail("Route launch")
		return
	await process_frame
	await process_frame
	await process_frame
	var b: Control = current_scene.battle if id.begins_with("road_battle:") else current_scene
	if not is_instance_valid(b):
		_fail("No battle")
		return
	# Turn off only the experimental melee mode. start_combat resolves the
	# node by name; disabling the QA node disables the approved ranged layer too.
	var fx: Node = b.get_node_or_null("UnitsLayer/CombatReadabilityPreview")
	if fx!=null:
		fx.name="CombatRangedFeedback"
		b.combat_readability_preview=false
		fx.set_preview(true)
	fx=b.get_node_or_null("UnitsLayer/CombatRangedFeedback")
	if fx==null or not fx.enabled:
		_fail("Approved live ranged renderer missing")
		return
	if variant == "enemy97_special121":
		if not _prepare_rear_deployment(b):
			_fail("Legal rear deployment unavailable")
			return
		if not _prepare_special_plan(b):
			_fail("Special121 plan unavailable")
			return
	b.combat_audio.diagnostic_cue.connect(_cue)
	_connect_units(b)
	_log({"type":"route_start","scene":b.scene_file_path,"fixture":options,"jack_fixture":route=="last_bell_jack","fixed_fps":60,"variant":variant,"ranged_live":true})
	var began := false
	var last_wave_started := 0
	var result_frame := -1
	for i in range(MAX_FRAMES+RESULT_TAIL):
		frame_i=i
		await process_frame
		if not is_instance_valid(b):
			_fail("Battle scene left before capture finished")
			return
		_connect_units(b)
		# Keep normal pre-fight and boss introduction. Only press real
		# fight/plan controls, including a genuine second wave if present.
		if not began and i>=60 and b.warden_intro==null:
			_start_real(b)
			began=true
			last_wave_started=int(b.battle_wave_index)
			_log({"type":"start_input","wave":last_wave_started})
		elif b.wave_intermission and not b.battle_finished and int(b.battle_wave_index)>=last_wave_started:
			# Existing intermission can last several frames; one input only
			# per next wave, rather than repeatedly emitting the button.
			if last_wave_started==1:
				_start_real(b)
				last_wave_started=2
				_log({"type":"start_input","wave":2})
		await RenderingServer.frame_post_draw
		if not is_instance_valid(b):
			_fail("No battle after draw")
			return
		_sample(b)
		if variant.begins_with("enemy97_"):
			_sample_specials(b)
		if variant == "enemy97_enemy101_live":
			_sample_enemy101(b)
		if variant == "enemy97_enemy103_live":
			_sample_road102(b)
		if variant == "enemy97_special121":
			_sample_enemy101(b)
			if SPECIAL121[route]["kind"] == "road":
				_sample_road102(b)
			_sample_special_details(b)
		if i==0:
			var image := root.get_texture().get_image()
			if image==null or image.get_size()!=Vector2i(1280,720):
				_fail("No 1280x720 native framebuffer")
				return
		if b.battle_finished and result_frame<0:
			result_frame=i
			_log({"type":"natural_result","won":root.get_node("RunState").last_battle_won,"result_label":b.result_label.text})
		if result_frame>=0 and i-result_frame>=RESULT_TAIL:
			break
		if i>=MAX_FRAMES and result_frame<0:
			_fail("No natural result in 60 simulated seconds")
			return
	if not began or result_frame<0 or attack_count<=0 or damage_count<=0:
		_fail("Incomplete natural fight")
		return
	if route=="last_bell_jack" and not jack_seen:
		_fail("Jack was not present")
		return
	_log({"type":"summary","result_frame":result_frame,"attack_count":attack_count,"damage_count":damage_count,"phase_count":phase_count,"jack_seen":jack_seen,"last_sample":frame_i,"forced_damage":false,"variant":variant})
	log_file.close()
	print("NATURAL_AV_PASS ",route," attacks=",attack_count," damage=",damage_count," phases=",phase_count)
	quit()
