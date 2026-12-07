extends "res://scripts/dev/combat_diversity_battery_mechanics_audit.gd"
## Real F6 pairs with every tick and ordinary-contact ledger matched.
## Controlled boundary checks are reported separately from natural battles.
const LIB := preload("res://scripts/battle/unit_animation_library.gd")
const NEW_ROUTE := "diversity63:battery_original_b"
const OLD_ROUTE := "diversity23:battery_b"
var native_dir := ""
var native_frames: Array[Dictionary] = []
var captured := {}
var prefix := ""
var events: Array[Dictionary] = []
var ordinary_contacts := {"bone_archer":0,"skeleton":0}
var sentry_contact_indices := {}
var visual_resolves := 0
var warning_samples := 0
var tick_samples := 0
var caption_samples := 0
var caption_errors := 0
var caption_owner_errors := 0
var pending_contact := {}
var expected_release: Array[Vector2] = []
var release_marks := 0
var current_tick := 0
var summaries: Array[Dictionary] = []

func _open(candidate: String, formation: int, party: Array) -> Control:
	var old: Dictionary = entries.b
	entries.b = entries[candidate]
	var b := await super._open("b",formation,party)
	entries.b = old
	if not is_instance_valid(b):
		return null
	var original := candidate == "original"
	_check(not original or b.original_art_ready,"strict role install")
	var enemies := 0
	for a: BattleUnit in b.units:
		if a.team != 1:
			_check(a.qa_contact_frames == null and not a.qa_ranged_release_anchor.is_finite(),"hero presentation untouched")
			continue
		enemies += 1
		_check((a.qa_contact_frames != null) == original and a._live_enemy_contact_sync(),"original per-instance only; actual contact renderer")
		if original:
			_check(a.sprite_frames == a.qa_contact_frames and a.art_sprite.texture.get_size() == Vector2(160,104) and a.art_sprite.flip_h and a.name_label.visible,"wide art, named preparation, left facing")
			_check(a.get_animation_sole_y() == 100.5 and a.get_animation_cell_height() == 104.0 and a._enemy_contact_pose().contact == 3,"exact source contact and pivot")
			_check(a.qa_ranged_release_anchor.is_finite() == (a.visual_role == "bone_archer"),"operator-only release socket")
	_check(enemies == 3 and b.diversity_hazard.source == _role(b,"bone_archer"),"two sentries and one actual source")
	return b

func _snapshot(b: Control) -> Array[Dictionary]:
	var result := super._snapshot(b)
	for i in range(result.size()):
		# Name is intentionally presentation-only, not a mechanical key.
		result[i].erase("name")
		var a: BattleUnit = b.units[i]
		result[i]["radius"] = a.body_radius
		result[i]["separation_padding"] = a.separation_padding
		result[i]["separation_strength"] = a.separation_strength
		result[i]["art_scale"] = [a.base_sprite_scale.x,a.base_sprite_scale.y]
		result[i]["resource"] = a.unit_data.resource_path
		result[i]["alive"] = a.alive
	return result

func _record_ordinary(attacker: BattleUnit,victim: BattleUnit,loss: float,b: Control,original: bool) -> void:
	var index: int = b.units.find(attacker)
	events.append({"actor":index,"victim":b.units.find(victim),"loss":loss,"t":b.combat_elapsed,"source":attacker.position,"target":victim.position})
	if not original or attacker.team != 1 or loss <= 0.0:
		return
	var dx := victim.global_position.x-attacker.global_position.x
	_check(attacker.frame_state == "attack" and attacker.art_sprite.texture == attacker.sprite_frames.get_frame_texture("attack",3) and (absf(dx)<=0.5 or attacker.art_sprite.flip_h==(dx<0)),"actual positive enemy damage presents cel 3 + victim facing")
	if attacker.visual_role == "bone_archer":
		var anchor := attacker.qa_ranged_release_anchor
		if attacker.art_sprite.flip_h:
			anchor.x = -anchor.x
		_check(attacker._readability_release_origin().is_equal_approx(attacker.art_sprite.to_global(anchor)),"actual crossbow tip socket")
		if is_instance_valid(attacker._ranged_fx):
			expected_release.append(attacker._ranged_fx.to_local(attacker._readability_release_origin()))
	else:
		sentry_contact_indices[index] = true
	ordinary_contacts[attacker.visual_role] += 1
	pending_contact[attacker.visual_role] = index

func _record_bolt(origin: Vector2,endpoint: Vector2,b: Control) -> void:
	var h: Node2D = b.diversity_hazard
	_check(h.phase == h.RECOVER and origin == Vector2(h.bounds.end.x,h.locked_point.y) and endpoint == Vector2(h.bounds.position.x,h.locked_point.y),"authoritative resolve owns fixed horizontal discharge, independent of crew position")
	visual_resolves += 1

func _tick_digest(b: Control,digest: HashingContext) -> void:
	var actors: Array = []
	for a: BattleUnit in b.units:
		actors.append([a.position,a.hp,a.alive,a.combat_started,a.attack_cooldown,b.units.find(a.target),a.damage_taken_multiplier,a.hit_stop_time])
	var h: Node2D = b.diversity_hazard
	digest.update(var_to_bytes([b.combat_elapsed,actors,h.phase,h.running,h.remaining,h.locked_point,h.warnings,h.resolves,h.hits,h.cancellations]))
	tick_samples += 1

func _pose(a: BattleUnit) -> String:
	for name in ["idle","walk","attack","hit","death"]:
		for i in range(a.sprite_frames.get_frame_count(name)):
			if a.art_sprite.texture == a.sprite_frames.get_frame_texture(name,i):
				return name+":"+str(i)
	return ""

func _sample_original(b: Control) -> void:
	var h: Node2D = b.diversity_hazard
	var expected: bool = h.running and h.source.alive and h.phase in [h.WARN,h.RECOVER]
	_check(h.cue_visible() == expected and h.visual_discharges == h.resolves,"presentation never launches early or independently")
	if h.running and h.phase == h.WARN and h.source.alive:
		warning_samples += 1
		_check(h.muzzle().y == h.locked_point.y and h.exit_point().y == h.locked_point.y and not h.held,"locked independent cue; no suspension of crew")
	for a: BattleUnit in b.units:
		if a.team != 1:
			continue
		var sole := a.art_sprite.position.y+(a.get_animation_sole_y()-a.get_animation_cell_height()*0.5)*a.base_sprite_scale.y
		_check(absf(sole-BattleUnit.FLOOR_CONTACT_Y)<=0.51 and a.art_sprite.texture==a.rim_sprite.texture,"grounded actual cel and rim")
	_check(not b.combat_live or b.battle_finished or b.units.all(func(a: BattleUnit) -> bool: return a.team==0 or not a.name_label.is_visible_in_tree()),"active enemy names hidden")
	for release: Vector2 in expected_release:
		var fx := h.source._ranged_fx as Node
		var matched: bool = is_instance_valid(fx) and fx.marks.any(func(mark: Dictionary) -> bool: return mark.get("qa_crossbow",false) and (mark.release as Vector2).is_equal_approx(release))
		_check(matched,"actual ordinary crossbow contact emits authored tip mark")
		release_marks += int(matched)
	expected_release.clear()
	_sample_captions(b)

func _sample_captions(b: Control) -> void:
	var bodies: Array[Rect2] = b._caption_obstacles()
	caption_samples += 1
	for a: BattleUnit in b.units:
		if not a.alive:
			continue
		var rects: Array[Rect2] = []
		if a.health_bar.is_visible_in_tree():
			var hp := a.health_bar.get_global_rect()
			rects.append(Rect2(hp.position-Vector2(15,0),hp.size+Vector2(15,0)))
		if a.name_label.is_visible_in_tree():
			var label := a.name_label.get_global_rect()
			rects.append(label)
			if b._join_enemy_caption(a) and a.health_bar.is_visible_in_tree():
				var hp := a.health_bar.get_global_rect()
				caption_owner_errors += int(absf(label.get_center().x-hp.get_center().x)>0.1 or absf(hp.position.y-label.end.y-2.0)>0.1)
		for rect: Rect2 in rects:
			for body in bodies:
				if rect.intersects(body):
					caption_errors += 1
					break

func _capture(b: Control,label: String) -> void:
	if native_dir.is_empty() or captured.has(prefix+label):
		return
	var image := root.get_texture().get_image()
	_check(image != null and image.get_size()==Vector2i(1280,720),"actual 1280x720 framebuffer")
	if image == null:
		return
	var file := prefix+label+".png"
	_check(image.save_png(native_dir.path_join(file)) == OK,"real PNG capture")
	captured[prefix+label] = true
	var poses: Array = []
	for a: BattleUnit in b.units:
		poses.append({"role":a.visual_role,"pose":_pose(a),"left":a.art_sprite.flip_h,"hp":a.hp,"point":[a.position.x,a.position.y]})
	var h: Node2D = b.diversity_hazard
	native_frames.append({"file":file,"tick":current_tick,"seconds":b.combat_elapsed,"phase":h.phase,"running":h.running,"lock":[h.locked_point.x,h.locked_point.y],"actors":poses})

func _native_tick(b: Control,original: bool) -> void:
	var h: Node2D = b.diversity_hazard
	if h.running and h.phase==h.WARN and h.source.alive:
		_capture(b,"warning")
	elif h.running and h.phase==h.RECOVER and h.source.alive:
		_capture(b,"discharge")
	if original:
		for role in pending_contact:
			var a: BattleUnit = b.units[pending_contact[role]]
			if a.art_sprite.texture==a.sprite_frames.get_frame_texture("attack",3):
				_capture(b,role+"_contact")
		for a: BattleUnit in b.units:
			if a.team==1:
				if _pose(a).begins_with("walk:"):
					_capture(b,a.visual_role+"_walk")
				elif _pose(a).begins_with("death:"):
					_capture(b,a.visual_role+"_death")
	pending_contact.clear()

func _natural(candidate: String,formation: int,party: Array,policy: String) -> Dictionary:
	var b := await _open(candidate,formation,party)
	if b == null:
		return {}
	var original := candidate == "original"
	_opening(b,formation,policy)
	var h: Node2D = b.diversity_hazard
	var start := _snapshot(b)
	events.clear()
	pending_contact.clear()
	expected_release.clear()
	current_tick = 0
	prefix = candidate+"_"+"_".join(party)+"_"+str(formation)+"_"+policy+"_"
	for a: BattleUnit in b.units:
		a.diagnostic_damage.connect(_record_ordinary.bind(b,original))
	if original:
		h.bolt_resolving.connect(_record_bolt.bind(b))
	await _frame()
	if original:
		_sample_captions(b)
	if not native_dir.is_empty():
		session.hidden_panel = true
		await RenderingServer.frame_post_draw
		_capture(b,"prep")
	var digest := HashingContext.new()
	digest.start(HashingContext.HASH_SHA256)
	b.combat_plan_controller.start_planned_battle()
	for frame in range(6000):
		await _frame()
		current_tick = frame+1
		_tick_digest(b,digest)
		if original:
			_sample_original(b)
		if not native_dir.is_empty():
			await RenderingServer.frame_post_draw
			_native_tick(b,original)
		if b.battle_finished:
			break
	_check(b.battle_finished and not h.running and h.phase==h.WAIT and not h.held and not h.source.combat_started,"natural terminal cleanup")
	_check(h.warnings==h.resolves+h.cancellations and h.cycles.size()==h.warnings,"every warning resolved or cancelled")
	_check(not state.has_active_card() and state.cards_resolved==0 and state.gold==200 and save.shared.path.is_empty(),"no campaign reward/save")
	for cycle: Dictionary in h.cycles:
		var lock := Vector2(cycle.lock[0],cycle.lock[1])
		var lane := Rect2(cycle.lane[0],cycle.lane[1],cycle.lane[2],cycle.lane[3])
		_check(lane==Rect2(h.bounds.position.x,lock.y-h.HALF_LANE,h.bounds.size.x,h.HALF_LANE*2).intersection(h.bounds),"exact locked footprint")
		for hit: Dictionary in cycle.contacts:
			_check(lane.has_point(Vector2(hit.point[0],hit.point[1])),"actual contact inside immutable lane")
		for safe: Dictionary in cycle.safe:
			_check(not lane.has_point(Vector2(safe.point[0],safe.point[1])),"safe body outside lane")
		if cycle.status=="cancelled":
			_check(cycle.contacts.is_empty() and cycle.resolve_time<0,"cancelled without damage")
	if original:
		_check(h.visual_discharges==h.resolves and not h.cue_visible(),"no independent or lingering discharge")
	var row := {"start":start,"end":_snapshot(b),"win":state.last_battle_won,"seconds":b.combat_elapsed,"ticks":current_tick,
		"motion":digest.finish().hex_encode(),"events":events.duplicate(true),"cycles":h.cycles.duplicate(true),
		"warnings":h.warnings,"resolves":h.resolves,"cancellations":h.cancellations,"hits":h.hits,
		"ordinary_hits":h.ordinary_hits,"ordinary_damage":h.ordinary_damage,"bolt_damage":h.bolt_damage}
	var compact := {"candidate":candidate,"formation":formation,"party":party,"policy":policy,"win":row.win,"seconds":row.seconds,"ticks":row.ticks,"motion_sha256":row.motion,"events":row.events.size(),"warnings":row.warnings,"resolves":row.resolves,"cancellations":row.cancellations,"hits":row.hits,"bolt_damage":row.bolt_damage}
	summaries.append(compact)
	print("DIVERSITY63_CASE "+JSON.stringify(compact))
	if not native_dir.is_empty():
		_capture(b,"result")
	await _back()
	return row

func _boundary() -> void:
	var b := await _open("original",0,["knight","ranger","mage","jack"])
	if b==null:
		return
	var h: Node2D = b.diversity_hazard
	var knight := _role(b,"knight")
	var ranger := _role(b,"ranger")
	var mage := _role(b,"mage")
	var jack := _role(b,"jack")
	for a: BattleUnit in b.units:
		a.combat_started = true
	h.source.position = Vector2(1000,340)
	knight.position = Vector2(750,340)
	ranger.position = Vector2(510,405)
	mage.position = Vector2(630,340)
	jack.position = Vector2(390,340)
	var start := _snapshot(b)
	h.start()
	h.advance(h.INITIAL_DELAY)
	_check(h.phase==h.WARN and h.cue_visible() and h.source.combat_started and h.locked_point==knight.position,"B source not held; lock is nearest living human")
	var muzzle: Vector2 = h.muzzle()
	h.source.position = Vector2(1000,390)
	h.advance(h.WARNING_SECONDS-0.01)
	_check(h.resolves==0 and h.visual_discharges==0 and h.muzzle()==muzzle and knight.hp==start[b.units.find(knight)].hp,"no early damage or diagonal tracking of moving crew")
	h.advance(0.02)
	_check(h.hits==3 and h.resolves==1 and h.visual_discharges==1 and h.cycles[0].contacts.size()==3 and h.cycles[0].safe[0].role=="ranger","one actual bolt contact per occupant incl Jack")
	_check(ranger.hp==start[b.units.find(ranger)].hp and h.source.combat_started and h.cue_visible(),"safe opposite lane, no hold")
	h.advance(h.IMPACT_SECONDS)
	_check(h.phase==h.WAIT and not h.cue_visible(),"visual discharge expires on same recovery")
	h.advance(h.REST_SECONDS)
	_check(h.phase==h.WARN and h.cue_visible(),"second warning")
	h.source.take_damage(h.source.hp+1)
	_check(not h.cue_visible(),"dead source cannot render warning")
	h.advance(0.01)
	_check(not h.running and h.cancellations==1 and h.cycles[1].status=="cancelled","B death cancellation on next native advance")
	h.advance(10)
	_check(h.hits==3 and h.resolves==1 and h.visual_discharges==1,"no late visual or damage")
	await _back()

func _terminal_death() -> void:
	var b := await _open("original",0,["ranger","jack"])
	if b==null:
		return
	var h: Node2D = b.diversity_hazard
	for a: BattleUnit in b.units:
		a.combat_started = true
	var ranger := _role(b,"ranger")
	var jack := _role(b,"jack")
	h.source.position = Vector2(1000,340)
	ranger.position = Vector2(750,340)
	jack.position = Vector2(630,340)
	ranger.hp = 1.0
	var jhp := jack.hp
	h.start()
	h.advance(h.INITIAL_DELAY)
	h.advance(h.WARNING_SECONDS+0.01)
	_check(b.battle_finished and not state.last_battle_won and not h.running and not h.cue_visible(),"synchronous terminal clears cue")
	_check(h.hits==1 and h.visual_discharges==1 and h.cycles[0].contacts[0].role=="ranger" and is_equal_approx(h.bolt_damage,1.0) and jack.hp==jhp,"terminal first contact, no late Jack damage")
	h.advance(10)
	_check(h.hits==1 and h.visual_discharges==1 and jack.hp==jhp and save.shared.path.is_empty(),"no late visual, damage or save")
	await _back()

func _run() -> void:
	audit_prefix = "DIVERSITY63"
	var args := OS.get_cmdline_user_args()
	if not args.is_empty():
		native_dir = args[0]
		if DisplayServer.get_name()=="headless" or DirAccess.make_dir_recursive_absolute(native_dir)!=OK:
			push_error("Native capture requires actual display/directory")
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
	for row: Dictionary in hub.get_entries():
		if row.id==OLD_ROUTE: entries.b=row
		elif row.id==NEW_ROUTE: entries.original=row
	_check(entries.size()==2,"both isolated actual routes")
	if entries.size()!=2:
		quit(1)
		return
	await _boundary()
	await _terminal_death()
	var parties: Array=[["knight"],["ranger"],["mage"],["ranger","knight","mage","jack"]]
	var policies := ["packed","spread"]
	if not native_dir.is_empty():
		parties = [["knight"],["ranger","knight","mage","jack"]]
		policies = ["packed"]
	var pairs := 0
	var matched := 0
	for party: Array in parties:
		for formation in [0,1]:
			for policy: String in policies:
				var baseline := await _natural("b",formation,party,policy)
				var other := await _natural("original",formation,party,policy)
				pairs += 1
				var same := not baseline.is_empty() and baseline==other
				matched += int(same)
				_check(same,"exact positions/HP/stats/time/ordered damage and bolt cycles "+str(party)+" "+str(formation)+" "+policy)
				if not same:
					for key in baseline:
						if baseline[key]!=other.get(key): print("DIVERSITY63_DIFF "+key+" "+str(baseline[key]).left(500)+" != "+str(other.get(key)).left(500))
	_check(pairs==(16 if native_dir.is_empty() else 4) and matched==pairs,"all natural pairs identical")
	_check(ordinary_contacts.bone_archer>0 and release_marks==ordinary_contacts.bone_archer and ordinary_contacts.skeleton>0 and sentry_contact_indices.size()>=2 and visual_resolves>0 and warning_samples>0,"real ordinary and bolt contacts for all roles")
	_check(caption_samples>0 and caption_errors==0 and caption_owner_errors==0,"caption separation and preparation identity")
	_check(LIB.get_frames("qa_battery_operator_a")==null and LIB.get_frames("qa_battery_sentry_a")==null,"no live role cache registration")
	var result := {"checks":checks,"failures":failures,"cases":summaries.size(),"pairs":pairs,"exact_pairs":matched,"ordinary_contacts":ordinary_contacts,"release_marks":release_marks,"visual_resolves":visual_resolves,"warning_samples":warning_samples,"tick_samples":tick_samples,"caption_samples":caption_samples,"caption_errors":caption_errors,"caption_owner_errors":caption_owner_errors,"native_frames":native_frames.size()}
	if not native_dir.is_empty():
		var manifest := FileAccess.open(native_dir.path_join("manifest.json"),FileAccess.WRITE)
		manifest.store_string(JSON.stringify({"result":result,"frames":native_frames,"cases":summaries},"\t"))
	print("DIVERSITY63_RESULT "+JSON.stringify(result))
	quit(0 if failures==0 else 1)
