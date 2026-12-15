extends "res://scripts/dev/armory_link_audit.gd"
## B vs C by default, C vs D with -- impact, D vs E with -- footwork, E vs F with -- melee, F vs G with -- heroes, G vs H with -- enemies, H vs I with -- alignment, I vs J with -- weight, J vs K with -- falls. Frame-by-frame combat and audio parity. Alpha overlap in native captures.
var active: Control
# Each scene inherits its predecessor. Letters are ordered by first support.
var current := ""
var include_falls := false
var recording_falls := false
var fall_rows := {}
var tail_frames := 0
var windup_ticks := {}
var release_ticks := {}
var enemy_ticks := {}
var enemy_errors := 0
var style_errors := 0
var ranger_step := 0.0
var knight_set := 0.0
var ticks: Array = []
var events: Array = []
var masks: Dictionary = {}
var samples := 0
var painted := 0
var covered := 0
var peak := 0.0
var total_ticks := 0
var total_events := 0
var sample_alpha := false
var coverage_by_role := {}
var name_distance := {}
var previous_lanes := {}
var lane_checks := 0
var lane_step := 0.0
var lane_peak := 0.0
var lane_errors := 0
var last_time := 0.0
var travel := {}
var weight_samples := {}
var weight_errors := 0
var recoil_peak := 0.0
var melee_pair := false
var extended := false
var melee_script: GDScript
var test_guard := false
var contact_gaps: Array[float] = []
var contact_keys: Array = []
var observed_braces := 0
var glint_ticks := 0
var last_brace := -10.0
var expected_deaths := 0
var expected_hits := 0
var expected_strong := 0

func _expects_link(_candidate: String) -> bool:
	return true

func _open_trial(candidate: String, formation: int, party: Array) -> Control:
	active = await super._open_trial(candidate,formation,party)
	if not is_instance_valid(active):
		return null
	current = candidate
	fall_rows.clear()
	tail_frames = 0
	recording_falls = false
	enemy_ticks.clear()
	enemy_errors = 0
	windup_ticks.clear()
	release_ticks.clear()
	style_errors = 0
	ranger_step = 0.0
	knight_set = 0.0
	contact_gaps.clear()
	contact_keys.clear()
	observed_braces = 0
	glint_ticks = 0
	last_brace = -10.0
	if test_guard:
		_check(active.toggle_trial_guard() and active.trial_guard, "matched Knight loadout")
	ticks = []
	events = []
	masks.clear()
	coverage_by_role.clear()
	name_distance.clear()
	travel.clear()
	weight_samples.clear()
	weight_errors = 0
	previous_lanes.clear()
	last_time = 0.0
	lane_checks = 0
	lane_step = 0.0
	lane_peak = 0.0
	lane_errors = 0
	recoil_peak = 0.0
	expected_hits = 0
	expected_strong = 0
	expected_deaths = 0
	samples = 0
	painted = 0
	covered = 0
	peak = 0.0
	_check(active.has_method("display_point") == (candidate >= "c"), "correct projection")
	_check(active.has_method("_draw_contact") == (candidate >= "d"), "D onwards draw impact")
	_check(active.has_method("_watchman_route") == (candidate >= "e"), "E onwards re-route the approach")
	_check(active.has_method("_stride") == (candidate >= "f"), "melee route")
	_check(active.has_method("_gather") == (candidate >= "g"),"hero choreography isolated")
	_check(active.has_method("_plate_pose") == (candidate >= "h"),"enemy choreography isolated")
	_check(active.has_method("_fit_contact") == (candidate >= "i"),"alignment isolated")
	_check(active.has_method("_catch_weight") == (candidate >= "j"),"weight isolated")
	_check(active.has_method("_glide") == (candidate == "k"),"finishing poses isolated")
	for u: BattleUnit in active.units:
		u.diagnostic_attack.connect(_attack)
		u.diagnostic_audio_requested.connect(_audio)
		u.damage_received.connect(_loss)
	return active

func _attack(u: BattleUnit, v: BattleUnit) -> void:
	events.append([active.combat_elapsed, "attack", u.visual_role, v.visual_role])

func _audio(u: BattleUnit, cue: String) -> void:
	events.append([active.combat_elapsed, "audio", u.visual_role, cue])

func _loss(u: BattleUnit, loss: float) -> void:
	events.append([active.combat_elapsed, "loss", u.visual_role, loss])
	if current >= "d" and loss > 0.0:
		expected_hits += 1
		# Sample the real flash before its first decrement. This is independent
		# of the surviving-hit calculation used in the presentation.
		if u.hp > 0.0 and u.hit_flash_time > 0.13:
			expected_strong += 1
		if u.team == 1 and u.hp <= 0.0:
			expected_deaths += 1

func _capture(candidate: String, suffix: String) -> void:
	await super._capture(candidate,suffix)
	if suffix == "prep" and include_falls:
		recording_falls = true
	if candidate < "d" or suffix != "result":
		return
	if candidate >= "e":
		_check(lane_errors == 0 and lane_checks > 0, "unbroken screen paths and fixed hazard anchors")
		print("FOOTWORK_RESULT ",JSON.stringify({"samples":lane_checks,"errors":lane_errors,"max_step":lane_step,"max_offset":lane_peak}))
	if melee_pair:
		if current >= "f":
			_check(active.guarded == int(test_guard), "brace only on reduced hit")
			_check((glint_ticks > 0) == test_guard,"no spurious shield glint")
			if sample_alpha:
				_check(observed_braces == active.guarded, "shield pose visible")
		_check(not active.toggle_trial_guard(), "no loadout edits after battle")
		print("MELEE_RESULT ",JSON.stringify({"variant":candidate,"braces":observed_braces,"glint_ticks":glint_ticks,"gaps":contact_gaps}))
	if candidate >= "g":
		_check(style_errors == 0, "valid preparation, single confirmed release and bounded step")
		print("STYLE_RESULT ",JSON.stringify({"loads":windup_ticks,"releases":release_ticks,
			"ranger_step":ranger_step,"knight_set":knight_set,"errors":style_errors}))
	if candidate >= "i":
		_check(weight_errors == 0,"confirmed reactions, edge placement and intact sweep")
		print("WEIGHT_RESULT ",JSON.stringify({"variant":candidate,"hits":weight_samples.values(),"errors":weight_errors}))
	if candidate >= "h":
		_check(enemy_errors == 0 and not enemy_ticks.is_empty(),"enemy poses tied to movement, contact and sweep outcome")
		print("ENEMY_RESULT ",JSON.stringify({"ticks":enemy_ticks,"errors":enemy_errors}))
	_check(active.positive_count == expected_hits and expected_hits>0, "every HP loss and no extra impact")
	_check(active.strong_count == expected_strong, "strong survivor reactions agree with unit feedback")
	_check(active.falls.size() == expected_deaths, "one slide per enemy death")
	for actor: BattleUnit in active.falls:
		var vector: Vector2 = active.falls[actor].travel
		_check(not actor.alive and actor.team == 1 and vector.length() <= 43.01, "bounded enemy finish")
	print("IMPACT_RESULT ",JSON.stringify({"hits":expected_hits, "strong":expected_strong, "kills":expected_deaths,
		"travel":travel, "peak_offset":recoil_peak, "release":active.release_count, "windup":active.windup_seen}))

func _frame() -> void:
	await super._frame()
	if recording_falls and is_instance_valid(active):
		_sample_falls()
		if active.battle_finished:
			recording_falls = false
			await _result_tail()
	if not is_instance_valid(active) or not active.combat_live or active.battle_finished:
		return
	var h: Node2D = active.armory_hazard
	if current >= "e":
		_check_lanes(h)
	if current >= "f" and active.guard_glint_active():
		glint_ticks += 1
	var tick: Array = [active.combat_elapsed,h.phase,h.remaining,h.resolves,h.cancellations,h.damage_dealt,h.locked_origin,h.locked_direction]
	for u: BattleUnit in active.units:
		var victim := u.target.visual_role if is_instance_valid(u.target) else ""
		tick.append([u.position, u.hp, u.alive, u.combat_started, u.attack_cooldown, u.hit_stop_time, victim, u.damage_taken_multiplier])
		if current >= "d":
			if active.falls.has(u):
				var lane: Vector2 = active.lanes.get(u,Vector2.ZERO) if current >= "e" else Vector2.ZERO
				if current >= "f":
					lane += Vector2(active.steps.get(u,Vector2.ZERO))
				var dist: float = (active.display_point(u) - lane - active.view * u.position).length()
				travel[u.visual_role] = maxf(travel.get(u.visual_role,0.0),dist)
			elif u.alive:
				recoil_peak = maxf(recoil_peak,absf(u.art_sprite.offset.x*u.art_sprite.scale.x))
		if current >= "i" and active.contacts.has(u):
			_sample_weight(u)
		if current >= "g" and u.visual_role in active.HEROES:
			_sample_style(u,h)
		if current >= "h" and u.team == 1:
			_sample_enemy(u,h)
		if melee_pair and sample_alpha:
			_sample_contact(u)
	ticks.append(tick)
	if sample_alpha and (extended or ticks.size()%2 == 0):
		_sample_coverage()

# Compare the visible displacement of the same living targets. At 100 ms
# the first painted contact has ended, but the new attack may already own it.
func _sample_weight(actor: BattleUnit) -> void:
	var hit: Dictionary = active.contacts[actor]
	var age: float = active.combat_elapsed-hit.at
	var edge: bool = hit.has("edge") and not hit.lethal
	if age > 0.25:
		return
	if age == 0.0:
		var needs_edge: bool = current >= "j" and hit.strong and hit.role == "knight" and active.impacts.has(actor)
		weight_errors += int(edge != needs_edge)
		if edge:
			var hero: BattleUnit = active.knight
			var release: Dictionary = active.releases.get(hero,{})
			weight_errors += int(release.get("at",-1.0) != hit.at or release.get("origin",Vector2.INF) != hit.edge)
		if hit.get("swept",false):
			weight_errors += int(active._sweep_at != hit.at or active.braced_at == hit.at or actor != active.knight)
	if not actor.alive or not hit.strong or actor.team != 1:
		return
	var key := actor.visual_role + str(hit.at)
	var art := actor.art_sprite
	var offset := art.offset*art.scale
	if age == 0.0:
		weight_samples[key] = {"at":hit.at,"target":actor.visual_role,"from":hit.role,"edge":edge,
			"mode":active.enemy_modes.get(actor,""),"start":offset.x,"max_x":0.0}
	if not weight_samples.has(key) or not active.impacts.has(actor) or actor.frame_state != "hit":
		return
	var sample: Dictionary = weight_samples[key]
	sample.max_x = maxf(sample.max_x,absf(offset.x))
	if age >= 0.099 and not sample.has("dx"):
		sample.dx = roundi(offset.x)
		sample.dy = roundi(offset.y)
	weight_errors += int(current >= "j" and (absf(offset.x)>29.01 or absf(offset.y)>9.01))
	if edge and active.enemy_modes.get(actor) == "charge":
		weight_errors += int(art.texture != actor._enemy_attack_texture(clampi(actor.qa_held_attack_cel,0,2)))

func _sample_enemy(u: BattleUnit, h: Node2D) -> void:
	var mode: String = active.enemy_modes.get(u,"")
	var art := u.art_sprite.texture
	if not u.alive:
		enemy_errors += int(not mode.is_empty())
		return
	if u == h.source and h.held:
		if h.phase == h.WARN:
			enemy_errors += int(mode != "charge" or art == u._enemy_attack_texture(3))
		if h.phase == h.RECOVER and h.interrupted and h.warnings == 1:
			enemy_errors += int(mode == "sweep" or art == u._enemy_attack_texture(3))
			if not h.broken_early and h.remaining > h.STAGGER-0.40:
				enemy_errors += int(mode != "stagger" or art != u._enemy_attack_texture(5))
		if active.combat_elapsed == active._sweep_at:
			enemy_errors += int(mode != "sweep" or art != u._enemy_attack_texture(3))
	if mode.is_empty():
		return
	var key := u.visual_role+"."+mode
	enemy_ticks[key] = enemy_ticks.get(key,0)+1
	enemy_errors += int(art != u.rim_sprite.texture)
	match mode:
		"walk":
			enemy_errors += int(u.frame_state != "walk")
		"load":
			enemy_errors += int(not is_instance_valid(u.target) or not u.target.alive or art == u._enemy_attack_texture(3))
		"hit":
			enemy_errors += int(not active.impacts.has(u) or u.frame_state != "hit")
		"contact","recover":
			enemy_errors += int(not active.swings.has(u) or active.swings[u].at != active.strikes.get(u))
			enemy_errors += int((mode == "contact") != (art == u._enemy_attack_texture(3)))
		"sweep":
			enemy_errors += int(h.phase != h.RECOVER or active.combat_elapsed-active._sweep_at >= 0.33)

func _sample_style(u: BattleUnit, h: Node2D) -> void:
	var role := u.visual_role
	if active.preparing.has(u):
		windup_ticks[role] = windup_ticks.get(role,0)+1
		var cel: int = active.preparing[u].cel
		if not u.alive or not is_instance_valid(u.target) or not u.target.alive or u.frame_state == "hit" \
				or u.art_sprite.texture != u.sprite_frames.get_frame_texture("attack",cel):
			style_errors += 1
		if role == "knight":
			knight_set = maxf(knight_set,absf(u.art_sprite.offset.x*u.art_sprite.scale.x))
	if role == "ranger":
		var offset: Vector2 = active.steps.get(u,Vector2.ZERO)
		ranger_step = maxf(ranger_step,offset.length())
		if not offset.is_zero_approx() and (offset.length() > 21.01 or h.phase == h.WARN \
				or h.impact_remaining > 0.0 or not u.alive or not active.releases.has(u)):
			style_errors += 1
	if active.releases.has(u) and active.releases[u].at == active.combat_elapsed:
		release_ticks[role] = release_ticks.get(role,0)+1
		var victim: BattleUnit = active.targets[u]
		if active.strikes[u] != active.combat_elapsed or not active.contacts.has(victim) \
				or active.contacts[victim].at != active.combat_elapsed:
			style_errors += 1
		if not active.impacts.has(u) and u.alive:
			var cel := 3 if role == "knight" else 4
			var expected := u.sprite_frames.get_frame_texture("attack",cel)
			if current >= "i" and u == active.knight and active.swings.has(u) and active.swings[u].at == active.combat_elapsed:
				expected = active.swings[u].get("pose",expected)
			if not active.releases[u].has("origin") or u.art_sprite.texture != expected:
				style_errors += 1

# Distance in projected px from the authored striking edge to the nearest
# opaque sample of the actual victim on the HP-loss tick. Ignore particles.
func _sample_contact(u: BattleUnit) -> void:
	if current >= "f" and u == active.knight and active.braced_at > last_brace \
			and u.art_sprite.texture == u.sprite_frames.get_frame_texture("attack",1):
		observed_braces += 1
		last_brace = active.braced_at
	if u.visual_role not in melee_script.MELEE or active.strikes.get(u) != active.combat_elapsed:
		return
	var v: BattleUnit = active.targets[u]
	if not v.alive or not active.contacts.has(v) or active.contacts[v].at != active.combat_elapsed \
			or active.contacts[v].role != u.visual_role:
		return
	var a := u.art_sprite
	var contact := u._enemy_attack_texture(3) if u.team == 1 else u.sprite_frames.get_frame_texture("attack",3)
	var tip: Vector2 = melee_script.TIP.get(u.qa_attack_variant,melee_script.TIP[u.visual_role])
	if current >= "i" and u == active.knight and active.swings.has(u) and active.swings[u].at == active.combat_elapsed:
		var swing: Dictionary = active.swings[u]
		if swing.has("pose"):
			contact = swing.pose
			# Rotate the original survey point independently of the solver.
			var pivot := Vector2(14,-3)
			tip = pivot+(tip-pivot).rotated(deg_to_rad(swing.angle))
			var end := pivot+(Vector2(41.5,7.5)-pivot).rotated(deg_to_rad(swing.angle))
			var survey: Vector2 = active.display_point(u)+a.position+a.scale*(a.offset+end*Vector2(-1 if a.flip_h else 1,1))
			_check(a.texture == contact and a.texture != u.sprite_frames.get_frame_texture("attack",3),"distinct contact cel")
			_check(contact.get_image().get_pixelv(Vector2i(end+Vector2(48,48))).a >= 0.5,"steel reaches marked endpoint")
			_check(survey.distance_to(active.releases[u].origin) <= 0.72,"release on painted tip")
	if a.texture != contact:
		print("MELEE_INTERRUPTED ",[current,active.combat_elapsed,u.visual_role])
		return
	var b := v.art_sprite
	var point: Vector2 = active.display_point(u)+a.position+a.scale*(a.offset+tip*Vector2(-1 if a.flip_h else 1,1))
	var relative: Vector2 = point-active.display_point(v)-b.position-b.scale*b.offset
	var nearest := INF
	for pixel in _pixels(b):
		nearest = minf(nearest,relative.distance_squared_to(pixel))
	var gap := snappedf(sqrt(nearest),0.01)
	contact_keys.append([active.combat_elapsed,u.visual_role,v.visual_role])
	contact_gaps.append(gap)
	print("MELEE_CONTACT ",JSON.stringify([current,active.combat_elapsed,u.visual_role,v.visual_role,gap]))

func _check_lanes(h: Node2D) -> void:
	var delta: float = active.combat_elapsed - last_time
	last_time = active.combat_elapsed
	for u: BattleUnit in active.units:
		var lane: Vector2 = active.lanes.get(u,Vector2.ZERO)
		var previous: Vector2 = previous_lanes.get(u,Vector2.ZERO)
		var step := lane.distance_to(previous)
		previous_lanes[u] = lane
		lane_checks += 1
		lane_step = maxf(lane_step,step)
		lane_peak = maxf(lane_peak,lane.length())
		if not lane.is_finite() or step > delta*active.MAX_SPEED + 0.01:
			lane_errors += 1
		if not u.alive:
			continue
		var point: Vector2 = active.display_point(u)
		var fixed: bool = u == h.source or u.visual_role == "jack"
		if h.phase == h.WARN:
			fixed = fixed or u.team == 0 or (u == active.smith and h.warnings == 1)
		if fixed and not point.is_equal_approx(h.floor_view * u.position):
			lane_errors += 1
		if not Rect2(70,180,1140,300).has_point(point):
			lane_errors += 1

func _pixels(sprite: Sprite2D) -> PackedVector2Array:
	var frame := sprite.texture
	var key := Vector3i(frame.get_instance_id(),int(sprite.flip_h),roundi(sprite.scale.x*1000.0))
	if masks.has(key):
		return masks[key]
	var pixels := PackedVector2Array()
	# The headless renderer can return an ImageTexture's backing image.
	# Resizing an audit copy must not alter a later attack or its mask.
	var img := frame.get_image().duplicate() as Image
	if img.is_compressed():
		img.decompress()
	img.resize(roundi(img.get_width()*sprite.scale.x),roundi(img.get_height()*sprite.scale.y),Image.INTERPOLATE_NEAREST)
	if sprite.flip_h:
		img.flip_x()
	var middle := Vector2(img.get_size()) * 0.5
	# One sample per 2x2 block. Count opaque costume pixels, not atlas rectangles.
	for y in range(0,img.get_height(),2):
		for x in range(0,img.get_width(),2):
			if img.get_pixel(x,y).a >= 0.5:
				pixels.append(Vector2(x,y)-middle)
	masks[key] = pixels
	return pixels

func _sample_coverage() -> void:
	var ordered: Array[BattleUnit] = []
	for u: BattleUnit in active.units:
		if u.alive and u.art_sprite.is_visible_in_tree():
			ordered.append(u)
	ordered.sort_custom(func(a: BattleUnit,b: BattleUnit) -> bool:
		var za := int(active.display_point(a).y) if current >= "c" else a.z_index
		var zb := int(active.display_point(b).y) if current >= "c" else b.z_index
		return za > zb if za != zb else a.get_index() > b.get_index())
	var seen := {}
	for u in ordered:
		var sprite := u.art_sprite
		var foot: Vector2 = active.display_point(u) if current >= "c" else u.position
		var center := foot + sprite.position + sprite.offset*sprite.scale
		var pixels := _pixels(sprite)
		var hidden := 0
		for p in pixels:
			var at := Vector2i((center+p)*0.5)
			if seen.has(at):
				hidden += 1
			seen[at] = true
		painted += pixels.size()
		covered += hidden
		peak = maxf(peak, float(hidden)/maxi(1,pixels.size()))
		var role := u.visual_role
		var counts: Dictionary = coverage_by_role.get(role,{"pixels":0,"covered":0,"half_hidden":0})
		counts.pixels += pixels.size()
		counts.covered += hidden
		if not pixels.is_empty() and hidden * 2 >= pixels.size():
			counts.half_hidden += 1
		coverage_by_role[role] = counts
		if current >= "c" and u.name_label.is_visible_in_tree():
			# The actor and its caption receive the same draw shift, which
			# cancels from their distance. Horizontal flip leaves sole Y intact.
			var ink: Rect2 = active._painted_rect(sprite.texture)
			ink.position += sprite.get_rect().position
			var sole := Vector2(u.global_position.x, (sprite.global_transform * ink).end.y)
			var separation := sole.distance_to(u.name_label.get_global_rect().get_center())
			name_distance[role] = maxf(name_distance.get(role,0.0),separation)
	samples += 1

func _measure(candidate: String, formation: int, party: Array, policy: String) -> Dictionary:
	var result := await _fight(candidate,formation,party,policy)
	if result.is_empty():
		return {}
	var observation := {"variant":candidate,"ticks":ticks.size(),"events":events.size(),"samples":samples,
		"pixels":painted,"occluded":covered,"fraction":float(covered)/maxi(painted,1),"worst":peak}
	if candidate >= "h" and extended:
		observation.contacts = contact_keys.duplicate()
		observation.outside = contact_gaps.filter(func(g: float) -> bool: return g > 12.0).size()
	if sample_alpha:
		if candidate >= "i":
			observation.gaps = contact_gaps.duplicate()
		if extended:
			var obscured := 0
			for tally: Dictionary in coverage_by_role.values():
				obscured += tally.half_hidden
			observation.half_hidden = obscured
		print("STAGE_COVERAGE ", JSON.stringify(observation))
		print("STAGE_DETAIL ", JSON.stringify({"variant":candidate,"roles":coverage_by_role,"name_distance":name_distance}))
		if candidate >= "c" and not output.is_empty() and formation == 0 and party == PARTIES[4] and policy == "focus":
			_check(name_distance.has("mage") and name_distance.mage < 65.0, "Mage caption stays by the caster in the recorded crossing")
	if include_falls:
		observation.deaths = []
		for row: Dictionary in fall_rows.values():
			observation.deaths.append([row.role,row.at,row.source])
	return {"initial":result.start,"ticks":ticks,"events":events,"result":result.row,"observation":observation}

func _run() -> void:
	state = root.get_node("RunState")
	save = load("res://scripts/core/run_save_service.gd")
	change_scene_to_file(HUB)
	var hub := await _wait_scene(HUB)
	if not is_instance_valid(hub):
		quit(1)
		return
	session = hub.session
	var args := OS.get_cmdline_user_args()
	var modes := ["impact","footwork","melee","heroes","enemies","alignment","weight","falls"]
	var index := 0 if args.is_empty() else modes.find(args[0])+1
	if index > 0:
		args = args.slice(1)
	melee_pair = index >= 3
	if melee_pair:
		melee_script = load("res://scripts/dev/armory_melee.gd")
	var query := "combat"+str(11+index)
	var first := "bcdefghij"[index]
	var second := "cdefghijk"[index]
	include_falls = second == "k"
	var ids := {first:"combat%d:armory_%s" % [10+index,first], second:query+":armory_"+second}
	hub._search.text = query
	hub._search.text_changed.emit(query)
	var routes: Array = hub.get_visible_entries()
	if routes.size() != 2 or routes[0].id != ids[first] or routes[1].id != ids[second]:
		push_error("Missing comparison " + query)
		quit(1)
		return
	entries = {first:routes[0],second:routes[1]}
	var groups := PARTIES
	var formations := [0,1]
	var policies := ["assault","focus"]
	# Include the close approaches to a stationary Mage and the pet.
	# Sample both tick parities so brief obstructions cannot pass unseen.
	extended = melee_pair and args.size() == 1 and args[0] == "extended"
	if extended:
		policies = ["assault","focus","defense","hunt","staged"]
	if extended or (args.size() == 1 and args[0] == "coverage"):
		sample_alpha = true
		args.clear()
	if args.size() >= 3:
		groups = [PARTIES[int(args[0])]]
		formations = [int(args[1])]
		test_guard = melee_pair and args[2] == "guard"
		policies = [args[2]]
		sample_alpha = true
	if args.size() > 3:
		output = args[3]
		if DisplayServer.get_name()=="headless" or DirAccess.make_dir_recursive_absolute(output) != OK:
			quit(2)
			return
		session.hidden_panel = true
		capture_every_tick = second >= "i"
	var pairs := 0
	for party: Array in groups:
		for f: int in formations:
			for policy: String in policies:
				if extended and policy in ["defense","hunt","staged"] and party in [PARTIES[1],PARTIES[2]]:
					continue
				var b := await _measure(first,f,party,policy)
				var c := await _measure(second,f,party,policy)
				if b.is_empty() or c.is_empty():
					quit(1)
					return
				_check(b.initial == c.initial and b.ticks.size()>0 and b.ticks == c.ticks,"position / target / health / timers at every tick")
				_check(b.events.size()>0 and b.events == c.events,"all attacks, HP changes and audio requests")
				for k in b.result:
					if k != "version":
						_check(b.result[k]==c.result[k],"matched "+k)
				if extended:
					_check(c.observation.half_hidden <= b.observation.half_hidden,"no additional half-hidden actors")
					if second >= "i":
						_check(c.observation.contacts == b.observation.contacts,"same measured contact times and pairs")
						_check(c.observation.outside == 0,"no sampled melee gaps above 12 px in this replay")
				if second >= "j" and sample_alpha:
					_check(b.observation.gaps == c.observation.gaps,"all measured gaps preserved")
				if include_falls:
					_check(b.observation.deaths == c.observation.deaths,"same deaths, sources and times")
				total_ticks += b.ticks.size()
				total_events += b.events.size()
				pairs += 1
	print("ARMORY_STAGE_RESULT ",JSON.stringify({"checks":checks,"failures":failures,"pairs":pairs,"ticks":total_ticks,"events":total_events,"frames":captures}))
	await _finish_audio_playback()
	quit(0 if failures == 0 and pairs>0 else 1)

# The combat trace stops on the original result tick. Record the visible
# aftermath separately, including frame zero and the return of the buttons.
func _sample_falls() -> void:
	var covered: bool = active.get_node("ResultOverlay").visible and active.battle_finished
	for u: BattleUnit in active.falls:
		var fall: Dictionary = active.falls[u]
		if not fall_rows.has(u):
			fall_rows[u] = {"role":u.visual_role,"source":active.contacts[u].role,"at":fall.at,
				"cels":[],"seen":[],"times":[],"alpha":1.0,"travel":0.0,"landing":false}
		var row: Dictionary = fall_rows[u]
		if u.frame_time > 0.96:
			continue
		var origin: Vector2 = active.view*u.position+Vector2(active.lanes.get(u,Vector2.ZERO))+Vector2(active.steps.get(u,Vector2.ZERO))
		var distance: float = origin.distance_to(active.display_point(u))
		row.travel = maxf(row.travel,distance)
		row.landing = fall.has("landing")
		var sprite := u.art_sprite
		for cel in 6:
			if sprite.texture == u.sprite_frames.get_frame_texture("death",cel):
				if row.cels.is_empty() or row.cels.back() != cel:
					row.cels.append(cel)
					row.times.append(snappedf(u.frame_time,0.001))
					row.alpha = minf(row.alpha,u.modulate.a)
					_check(sprite.texture == u.rim_sprite.texture and not u.alive,"death rim follows painted pose")
				if not covered and u.is_visible_in_tree() and u.modulate.a >= 0.90 and not row.seen.has(cel):
					row.seen.append(cel)
				break

func _result_tail() -> void:
	var layer: CanvasLayer = active.get_node("ResultOverlay")
	var stamp: float = active.combat_elapsed
	var won: bool = state.last_battle_won
	var event_count := events.size()
	var shown := -1
	# Audits run on fixed process time, including at 30 and 120 Hz.
	var dt: float = active.get_process_delta_time()
	var frames := maxi(2,roundi(0.9/dt))
	for i in frames:
		if i > 0:
			await super._frame()
			_sample_falls()
		if layer.visible and shown < 0:
			shown = i
		if not output.is_empty():
			await super._capture(current,"%04d" % (ticks.size()+i))
			tail_frames += 1
	_check(shown >= 0 and layer.visible,"result becomes visible")
	_check(active.battle_finished and not active.combat_live and stamp == active.combat_elapsed and won == state.last_battle_won,"outcome and clock frozen")
	_check(events.size()==event_count and not state.has_active_card() and save.shared.path.is_empty(),"no late attacks, audio or progression")
	if won:
		_check(active.continue_button.is_visible_in_tree() and not active.continue_button.disabled,"return button available")
		_check(active.combat_plan_controller.review_button.is_visible_in_tree(),"order review available")
		_check(fall_rows.size()==3,"all three enemy falls")
	_check(absf(shown*dt-(0.70 if current=="k" and won else 0.0)) < dt+0.001,"panel timing")
	for row: Dictionary in fall_rows.values():
		_check(row.travel <= 43.75 and row.cels == [0,1,2,3,4,5],"bounded travel, six ordered death poses")
		if current == "k" and won:
			_check(row.seen == row.cels and row.alpha >= 0.90 and row.landing,"complete unobstructed fall before result")
	print("FALL_RESULT ",JSON.stringify({"variant":current,"tail":tail_frames,"panel":shown,"dt":dt,"deaths":fall_rows.values()}))
