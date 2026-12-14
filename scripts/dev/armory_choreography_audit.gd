extends "res://scripts/dev/armory_link_audit.gd"
## B vs C. Frame-by-frame combat and audio parity. Alpha overlap in native captures.
var active: Control
var current := ""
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

func _expects_link(_candidate: String) -> bool:
	return true

func _open_trial(candidate: String, formation: int, party: Array) -> Control:
	active = await super._open_trial(candidate,formation,party)
	if not is_instance_valid(active):
		return null
	current = candidate
	ticks = []
	events = []
	masks.clear()
	coverage_by_role.clear()
	name_distance.clear()
	samples = 0
	painted = 0
	covered = 0
	peak = 0.0
	_check(active.has_method("display_point") == (candidate == "c"), "correct projection")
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

func _frame() -> void:
	await super._frame()
	if not is_instance_valid(active) or not active.combat_live or active.battle_finished:
		return
	var h: Node2D = active.armory_hazard
	var tick: Array = [active.combat_elapsed,h.phase,h.remaining,h.resolves,h.cancellations,h.damage_dealt,h.locked_origin,h.locked_direction]
	for u: BattleUnit in active.units:
		var victim := u.target.visual_role if is_instance_valid(u.target) else ""
		tick.append([u.position, u.hp, u.alive, u.combat_started, u.attack_cooldown, u.hit_stop_time, victim, u.damage_taken_multiplier])
	ticks.append(tick)
	if sample_alpha and ticks.size()%2 == 0:
		_sample_coverage()

func _pixels(sprite: Sprite2D) -> PackedVector2Array:
	var frame := sprite.texture
	var key := Vector3i(frame.get_instance_id(),int(sprite.flip_h),roundi(sprite.scale.x*1000.0))
	if masks.has(key):
		return masks[key]
	var pixels := PackedVector2Array()
	var img := frame.get_image()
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
		var za := int(active.display_point(a).y) if current=="c" else a.z_index
		var zb := int(active.display_point(b).y) if current=="c" else b.z_index
		return za > zb if za != zb else a.get_index() > b.get_index())
	var seen := {}
	for u in ordered:
		var sprite := u.art_sprite
		var foot: Vector2 = active.display_point(u) if current=="c" else u.position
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
		if current == "c" and u.name_label.is_visible_in_tree():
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
	if sample_alpha:
		print("STAGE_COVERAGE ", JSON.stringify(observation))
		print("STAGE_DETAIL ", JSON.stringify({"variant":candidate,"roles":coverage_by_role,"name_distance":name_distance}))
		if candidate == "c" and not output.is_empty() and formation == 0 and party == PARTIES[4] and policy == "focus":
			_check(name_distance.has("mage") and name_distance.mage < 65.0, "Mage caption stays by the caster in the recorded crossing")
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
	hub._search.text = "combat11"
	hub._search.text_changed.emit("combat11")
	var routes: Array = hub.get_visible_entries()
	if routes.size() != 2 or routes[0].id != "combat10:armory_b" or routes[1].id != "combat11:armory_c":
		push_error("Missing combat11 comparison")
		quit(1)
		return
	entries = {"b":routes[0],"c":routes[1]}
	var args := OS.get_cmdline_user_args()
	var groups := PARTIES
	var formations := [0,1]
	var policies := ["assault","focus"]
	if args.size() >= 3:
		groups = [PARTIES[int(args[0])]]
		formations = [int(args[1])]
		policies = [args[2]]
		sample_alpha = true
	if args.size() > 3:
		output = args[3]
		if DisplayServer.get_name()=="headless" or DirAccess.make_dir_recursive_absolute(output) != OK:
			quit(2)
			return
		session.hidden_panel = true
	var pairs := 0
	for party: Array in groups:
		for f: int in formations:
			for policy: String in policies:
				var b := await _measure("b",f,party,policy)
				var c := await _measure("c",f,party,policy)
				if b.is_empty() or c.is_empty():
					quit(1)
					return
				_check(b.initial == c.initial and b.ticks.size()>0 and b.ticks == c.ticks,"position / target / health / timers at every tick")
				_check(b.events.size()>0 and b.events == c.events,"all attacks, HP changes and audio requests")
				for k in b.result:
					if k != "version":
						_check(b.result[k]==c.result[k],"matched "+k)
				total_ticks += b.ticks.size()
				total_events += b.events.size()
				pairs += 1
	print("ARMORY_STAGE_RESULT ",JSON.stringify({"checks":checks,"failures":failures,"pairs":pairs,"ticks":total_ticks,"events":total_events,"frames":captures}))
	await _finish_audio_playback()
	quit(0 if failures == 0 and pairs>0 else 1)
