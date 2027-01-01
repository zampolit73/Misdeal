extends "res://scripts/dev/combat_diversity_armory_sector_audit.gd"
## Matched real F6 fights: only the original B role presentation differs.
const LIB := preload("res://scripts/battle/unit_animation_library.gd")
const ROUTES := {"a":"diversity12:armory_a","b":"diversity12:armory_b","c":"diversity28:armory_c",
	"original_a":"diversity42:armory_original_a","original_b":"diversity42:armory_original_b","original_c":"diversity42:armory_original_c"}
var events: Array[Dictionary] = []
var contact_counts := {"crypt_guard":0,"bone_bailiff":0,"bone_thrall":0}
var sweep_contacts := 0
var sweep_damage_contacts := 0
var warning_samples := 0
var motion_samples := 0
var caption_samples := 0
var caption_rects := 0
var caption_body_intersections := 0
var caption_owner_errors := 0
var native_dir := ""
var native_frames: Array[Dictionary] = []
var captured := {}
var pending: Array[Dictionary] = []
var last_visual: Dictionary = {}
var case_prefix := ""
var sample_tick := 0
var summaries: Array[Dictionary] = []

func _check(ok: bool, description: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("DIVERSITY42: "+description)

func _open(candidate: String, formation: int, party: Array) -> Control:
	var entry: Dictionary = entries[candidate].duplicate(true)
	entry.variant = formation
	seed(CASE_SEED)
	var roles := party.filter(func(role: String) -> bool: return role != "jack")
	var launched: bool = session.launch_entry(entry, {"roles":roles,"gold":200,"upgrades":false,"recruitment":true})
	_check(launched,"actual F6 launch "+candidate)
	if not launched:
		return null
	if "jack" in party:
		state.set_event_outcome("jack","recruited")
	var b := await _wait_scene(entry.scene) as Control
	_check(is_instance_valid(b) and is_instance_valid(b.armory_hazard),"actual battle/hazard mounted")
	if not is_instance_valid(b):
		return null
	var mechan := candidate.right(1)
	var original := candidate.begins_with("original_")
	_check(b.enemy_formation_variant == formation and b.units.size() == party.size()+3 and state.has_jack_companion() == ("jack" in party),"matched roster/layout including Jack")
	_check(b.sweeping == (mechan != "a") and b.narrow_sweep == (mechan == "c") and b.armory_hazard.narrow_sweep == b.narrow_sweep,"exact A/B/C controller")
	_check(b.isolated_encounter_review and not state.has_active_card() and save.shared.path.is_empty() and b.combat_plan_controller.editable(),"isolated editable planner")
	if original:
		_check(b.original_art_ready,"strict three-role candidate installation")
	for actor: BattleUnit in b.units:
		if actor.team == 0:
			_check(actor.qa_contact_frames == null,"hero atlas unchanged")
			continue
		_check((actor.qa_contact_frames != null) == original and actor.uses_polished_enemy_art and actor._live_enemy_contact_sync(),"per-instance original only, real contact renderer")
		if original:
			_check(actor.name_label.visible and actor.sprite_frames == actor.qa_contact_frames and actor.art_sprite.flip_h and actor.art_sprite.texture == actor.rim_sprite.texture,"named preparation and actual facing/rim")
			_check(actor.art_sprite.texture.get_size() == Vector2(160,104) and actor.get_animation_sole_y() == 100.5 and actor.get_animation_cell_height() == 104.0,"wide intact cell and sole contract")
			var sole := actor.art_sprite.position.y + (actor.get_animation_sole_y()-actor.get_animation_cell_height()*0.5)*actor.base_sprite_scale.y
			_check(absf(sole-BattleUnit.FLOOR_CONTACT_Y) <= 0.51 and actor._enemy_contact_pose().contact == 3,"grounded original contact cel")
	return b

func _mechanical_snapshot(b: Control) -> Array[Dictionary]:
	var result := _snapshot(b)
	for i in range(b.units.size()):
		var a: BattleUnit = b.units[i]
		result[i]["radius"] = a.body_radius
		result[i]["separation_padding"] = a.separation_padding
		result[i]["separation_strength"] = a.separation_strength
		result[i]["art_scale"] = [a.base_sprite_scale.x,a.base_sprite_scale.y]
		result[i]["resource"] = a.unit_data.resource_path
		result[i]["alive"] = a.alive
	return result

func _record_damage(attacker: BattleUnit, victim: BattleUnit, amount: float, b: Control, kind: String, original: bool) -> void:
	events.append({"kind":kind,"actor":b.units.find(attacker),"victim":b.units.find(victim),"amount":amount,"time":b.combat_elapsed,
		"source":[attacker.position.x,attacker.position.y],"target":[victim.position.x,victim.position.y]})
	if not original or attacker.team != 1 or amount <= 0.0:
		return
	var good := attacker.art_sprite.texture == attacker._enemy_attack_texture(3)
	if kind == "sweep":
		good = good and attacker.art_sprite.flip_h == (b.armory_hazard.locked_direction.x < 0.0)
		sweep_damage_contacts += int(good)
	else:
		var dx := victim.global_position.x-attacker.global_position.x
		good = good and attacker.frame_state == "attack" and (absf(dx) <= 0.5 or attacker.art_sprite.flip_h == (dx < 0.0))
		contact_counts[attacker.visual_role] += int(good)
		_schedule_contact(b,attacker,attacker.visual_role+"_ordinary")
	_check(good,"real positive damage displays correct original contact/facing ("+kind+" "+attacker.visual_role+")")

func _ordinary(attacker: BattleUnit,victim: BattleUnit,amount: float,b: Control,original: bool) -> void:
	_record_damage(attacker,victim,amount,b,"ordinary",original)

func _sweep_damage(victim: BattleUnit, amount: float, b: Control, original: bool) -> void:
	_record_damage(b.armory_hazard.source,victim,amount,b,"sweep",original)

func _sweep_resolve(b: Control, original: bool) -> void:
	if not original:
		return
	var h: Node2D = b.armory_hazard
	var actor: BattleUnit = h.source
	_check(h.phase == h.RECOVER and h.held and actor.art_sprite.texture == actor.sprite_frames.get_frame_texture("attack",3) and actor.qa_held_attack_cel == 3,"actual sweep resolve owns cel 3 before damage")
	sweep_contacts += 1
	_schedule_contact(b,actor,"plate_sweep")

static func _sha(data: PackedByteArray) -> String:
	var hashing := HashingContext.new()
	hashing.start(HashingContext.HASH_SHA256)
	hashing.update(data)
	return hashing.finish().hex_encode()

func _motion_digest(b: Control, hashing: HashingContext) -> void:
	# Every fixed simulation tick, not merely final HP or aggregate totals.
	var actors: Array = []
	for a: BattleUnit in b.units:
		actors.append([a.position,a.hp,a.alive,a.combat_started,a.damage_taken_multiplier,a.attack_cooldown,b.units.find(a.target)])
	var h: Node2D = b.armory_hazard
	var membership: Array = []
	for a: BattleUnit in b.units:
		if a.team == 0:
			membership.append(h.contains(a.position))
	hashing.update(var_to_bytes([b.combat_elapsed,actors,h.phase,h.running,h.held,h.remaining,h.locked_origin,h.locked_direction,h.footprint,membership,h.warnings,h.resolves,h.hits]))
	motion_samples += 1

func _cel(actor: BattleUnit) -> String:
	if actor.sprite_frames == null:
		return ""
	for name in ["idle","walk","attack","hit","death"]:
		for i in range(actor.sprite_frames.get_frame_count(name)):
			if actor.art_sprite.texture == actor.sprite_frames.get_frame_texture(name,i):
				return name+":"+str(i)
	if actor.qa_attack_variant != "attack" and actor.sprite_frames.has_animation(actor.qa_attack_variant):
		for i in range(actor.sprite_frames.get_frame_count(actor.qa_attack_variant)):
			if actor.art_sprite.texture == actor.sprite_frames.get_frame_texture(actor.qa_attack_variant,i):
				return "attack:"+str(i)
	return ""

func _visual_snapshot(b: Control) -> Dictionary:
	var actors := _mechanical_snapshot(b)
	for i in range(b.units.size()):
		var a: BattleUnit = b.units[i]
		actors[i]["pose"] = _cel(a)
		actors[i]["left"] = a.art_sprite.flip_h
		actors[i]["held_cel"] = a.qa_held_attack_cel
		actors[i]["health_rect"] = str(a.health_bar.get_global_rect())
		actors[i]["name_visible"] = a.name_label.is_visible_in_tree()
	return {"seconds":b.combat_elapsed,"phase":b.armory_hazard.phase,"tick":sample_tick,"actors":actors}

func _capture(stem: String, snapshot: Dictionary) -> void:
	if native_dir.is_empty() or captured.has(stem):
		return
	captured[stem] = true
	var image := root.get_texture().get_image()
	_check(image != null and image.get_size() == Vector2i(1280,720),"actual native framebuffer")
	if image == null:
		return
	var file := stem+".png"
	_check(image.save_png(native_dir.path_join(file)) == OK,"native PNG saved")
	var record := snapshot.duplicate(true)
	record.file = file
	native_frames.append(record)

func _schedule_contact(b: Control, actor: BattleUnit, label: String) -> void:
	if native_dir.is_empty():
		return
	var stem := case_prefix+label
	if captured.has(stem+"_before") or last_visual.is_empty():
		return
	# The callback runs before rendering this tick; this is the last
	# completed framebuffer and its matching metadata, not a forced pose.
	_capture(stem+"_before",last_visual)
	pending.append({"stem":stem,"index":b.units.find(actor),"age":0})

func _native_tick(b: Control) -> void:
	var shot := _visual_snapshot(b)
	var h: Node2D = b.armory_hazard
	if h.running and h.phase == h.WARN:
		_capture(case_prefix+"warning",shot)
	if h.running and h.phase == h.RECOVER:
		_capture(case_prefix+"recovery",shot)
	for item: Dictionary in pending:
		var index: int = item.index
		if item.age == 0:
			shot["contact_source"] = index
			shot["contact_rendered"] = shot.actors[index].pose == "attack:3"
			_capture(item.stem+"_contact",shot)
		elif item.age == 6:
			_capture(item.stem+"_after",shot)
		item.age += 1
	pending = pending.filter(func(item: Dictionary) -> bool: return item.age <= 6)
	last_visual = _visual_snapshot(b)

func _sample_visual(b: Control) -> void:
	var h: Node2D = b.armory_hazard
	if h.running and h.held and h.source.alive:
		var a: BattleUnit = h.source
		if h.phase == h.WARN:
			warning_samples += 1
			var pose := _cel(a)
			_check(pose in ["attack:0","attack:1","attack:2"] and a.art_sprite.flip_h == (h.locked_direction.x < 0.0),"warn never displays contact early; locked facing")
	else:
		_check(h.source.qa_held_attack_cel == -1 or not h.source.alive,"no scripted pose after cancel/release")
	for actor: BattleUnit in b.units:
		if actor.team != 1 or not actor.alive:
			continue
		var sole := actor.art_sprite.position.y+(actor.get_animation_sole_y()-actor.get_animation_cell_height()*0.5)*actor.base_sprite_scale.y
		_check(absf(sole-BattleUnit.FLOOR_CONTACT_Y) <= 0.51 and actor.art_sprite.texture == actor.rim_sprite.texture,"actual grounded sole and rim")
	_check(not b.combat_live or b.battle_finished or b.units.all(func(a: BattleUnit) -> bool: return a.team == 0 or not a.name_label.is_visible_in_tree()),"active names hidden")

func _sample_captions(b: Control) -> void:
	var bodies: Array[Rect2] = b._caption_obstacles()
	caption_samples += 1
	for a: BattleUnit in b.units:
		if not a.alive:
			continue
		var rects: Array[Rect2] = []
		if a.health_bar.is_visible_in_tree():
			var hp := a.health_bar.get_global_rect()
			rects.append(Rect2(hp.position-Vector2(15.0,0.0),hp.size+Vector2(15.0,0.0)))
		if a.name_label.is_visible_in_tree():
			var name_rect := a.name_label.get_global_rect()
			rects.append(name_rect)
			if b._join_enemy_caption(a) and a.health_bar.is_visible_in_tree():
				var hp := a.health_bar.get_global_rect()
				caption_owner_errors += int(absf(name_rect.get_center().x-hp.get_center().x)>0.1 or absf(hp.position.y-name_rect.end.y-2.0)>0.1)
		for rect: Rect2 in rects:
			caption_rects += 1
			for body: Rect2 in bodies:
				if rect.intersects(body):
					caption_body_intersections += 1
					break

func _natural(candidate: String, formation: int, party: Array, policy: String) -> Dictionary:
	var b := await _open(candidate,formation,party)
	if b == null:
		return {}
	var original := candidate.begins_with("original_")
	_opening(b,policy)
	var h: Node2D = b.armory_hazard
	var start := _mechanical_snapshot(b)
	var prior: float = h.source.damage_taken_multiplier
	events = []
	pending = []
	last_visual = {}
	sample_tick = 0
	case_prefix = candidate+"_"+"_".join(party)+"_"+str(formation)+"_"+policy+"_"
	for a: BattleUnit in b.units:
		a.diagnostic_damage.connect(_ordinary.bind(b,original))
	h.sweep_damage.connect(_sweep_damage.bind(b,original))
	h.sweep_resolving.connect(_sweep_resolve.bind(b,original))
	if original:
		# Deferred caption placement runs after frame processing.
		await _frame()
		_sample_captions(b)
	else:
		await _frame()
	if not native_dir.is_empty():
		session.hidden_panel = true
		await RenderingServer.frame_post_draw
		last_visual = _visual_snapshot(b)
		_capture(case_prefix+"prep",last_visual)
	var digest := HashingContext.new()
	digest.start(HashingContext.HASH_SHA256)
	b.combat_plan_controller.start_planned_battle()
	# Historical pose, caption and path ledgers have one sample per simulation
	# tick. Keep full native captures below, including held render frames.
	var last_tick := -1
	for frame in range(6000):
		await _frame()
		if b.tempo.ticks == 0 or b.tempo.ticks != last_tick:
			last_tick = b.tempo.ticks
			sample_tick += 1
			_motion_digest(b,digest)
			if original:
				_sample_visual(b)
				_sample_captions(b)
		if not native_dir.is_empty():
			await RenderingServer.frame_post_draw
			_native_tick(b)
		if b.battle_finished:
			break
	_check(b.battle_finished and not h.running and not h.held and h.footprint.is_empty() and is_equal_approx(h.source.damage_taken_multiplier,prior),"natural terminal cleanup")
	_check(h.resolves <= h.warnings and (candidate.ends_with("a") or h.normal_hits == 0),"no ordinary damage added to sector attack")
	_check(not state.has_active_card() and state.cards_resolved == 0 and state.gold == 200 and save.shared.path.is_empty(),"no campaign reward/save/progress")
	var row := {"start":start,"end":_mechanical_snapshot(b),"win":state.last_battle_won,"seconds":b.combat_elapsed,
		"ticks":sample_tick,"motion_sha256":digest.finish().hex_encode(),"events":events.duplicate(true),
		"warnings":h.warnings,"resolves":h.resolves,"hits":h.hits,"normal_hits":h.normal_hits,"normal_damage":h.normal_damage,
		"sweep_damage":h.damage_dealt,"sweep_hits_by_role":h.sweep_hits_by_role.duplicate(),"sweep_damage_by_role":h.sweep_damage_by_role.duplicate(),
		"recovery_damage":h.recovery_damage,"cancellations":h.cancellations}
	if not native_dir.is_empty():
		# Capture the real terminal frame; do not continue sim for evidence.
		_capture(case_prefix+"result",_visual_snapshot(b))
	var compact := {"candidate":candidate,"formation":formation,"party":party,"policy":policy,"win":row.win,"seconds":row.seconds,"ticks":row.ticks,"motion_sha256":row.motion_sha256,
		"ledger_sha256":_sha(var_to_bytes(row.events)),
		"event_count":row.events.size(),"warnings":row.warnings,"resolves":row.resolves,"hits":row.hits,"sweep_damage":row.sweep_damage,"recovery_damage":row.recovery_damage}
	summaries.append(compact)
	print("DIVERSITY42_CASE "+JSON.stringify(compact))
	await _back()
	return row

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if not args.is_empty():
		native_dir = args[0]
		if DisplayServer.get_name() == "headless":
			push_error("Native capture cannot use headless display")
			quit(1)
			return
		DirAccess.make_dir_recursive_absolute(native_dir)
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
	_check(entries.size() == 6,"six distinct F6 routes")
	if entries.size() != 6:
		quit(1)
		return
	var pairs := 0
	var exact := 0
	var parties: Array = PARTIES if native_dir.is_empty() else [["knight","ranger","mage"]]
	var policies := ["packed","screened","spread_assault"] if native_dir.is_empty() else ["packed"]
	for party: Array in parties:
		for formation in [0,1]:
			for policy: String in policies:
				for mechanic in ["a","b","c"]:
					var control := await _natural(mechanic,formation,party,policy)
					var candidate := await _natural("original_"+mechanic,formation,party,policy)
					pairs += 1
					var same := not control.is_empty() and control == candidate
					exact += int(same)
					_check(same,"exact stats, outcome, ordered damage, per-tick positions and sector membership "+mechanic+" "+str(party)+" "+policy+" "+str(formation))
					if not same:
						for key in control:
							if control[key] != candidate.get(key):
								print("DIVERSITY42_DIFF "+key+" "+str(control[key]).left(300)+" != "+str(candidate.get(key)).left(300))
	_check(pairs == (108 if native_dir.is_empty() else 6),"full matched matrix")
	_check(contact_counts.values().all(func(n: int) -> bool: return n>0) and sweep_contacts>0 and sweep_damage_contacts>0 and warning_samples>0,"all three positive native attack contacts and real sweep")
	_check(caption_samples>0 and caption_rects>0 and caption_body_intersections==0 and caption_owner_errors==0,"readouts clear painted bounds and joined preparation names")
	for role in ["qa_armory_plate_b","qa_armory_armorer_b","qa_armory_watchman_b"]:
		_check(LIB.get_frames(role)==null,"no candidate global cache registration")
	var result := {"checks":checks,"failures":failures,"pairs":pairs,"exact_pairs":exact,"cases":summaries.size(),"ordinary_contacts":contact_counts,"sweep_contacts":sweep_contacts,"sweep_damage_contacts":sweep_damage_contacts,
		"warning_samples":warning_samples,"motion_samples":motion_samples,"caption_samples":caption_samples,"caption_rects":caption_rects,"caption_body_intersections":caption_body_intersections,"caption_owner_errors":caption_owner_errors,"native_frames":native_frames.size()}
	if not native_dir.is_empty():
		var manifest := FileAccess.open(native_dir.path_join("manifest.json"),FileAccess.WRITE)
		manifest.store_string(JSON.stringify({"result":result,"frames":native_frames,"cases":summaries},"\t"))
	print("DIVERSITY42_RESULT "+JSON.stringify(result))
	quit(0 if failures == 0 else 1)
