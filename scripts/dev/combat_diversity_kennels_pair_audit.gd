extends "res://scripts/dev/combat_diversity_kennels_rest_audit.gd"
## Matched natural F6 battles; optional actual native framebuffer evidence.
const ROUTES := {"b":"diversity17:kennels_b", "c":"diversity27:kennels_c", "pair_b":"diversity34:kennels_pair_b", "pair_c":"diversity34:kennels_pair_c"}
var native_dir := ""
var native_frames: Array[Dictionary] = []
var observed := {}
var active_hits: Array[Dictionary] = []
var contact_hits := 0
var contact_good := 0
var lunge_hits := 0
var handler_hits := 0
var hound_hits := 0
var command_frames := 0
var command_violations := 0
var fixture_command_frames := 0
var caption_samples := 0
var caption_rects := 0
var caption_body_intersections := 0
var caption_active_enemy_names := 0
var caption_joined_names := 0
var caption_owner_errors := 0

func _check(ok: bool, description: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("DIVERSITY34: "+description)

func _open(candidate: String, formation: int, party: Array) -> Control:
	var entry: Dictionary = entries[candidate].duplicate(true)
	entry.variant = formation
	seed(CASE_SEED)
	var roles := party.filter(func(role: String) -> bool: return role != "jack")
	var ok: bool = session.launch_entry(entry, {"roles":roles,"gold":200,"upgrades":false,"recruitment":true})
	_check(ok,"actual F6 launch "+candidate)
	if not ok:
		return null
	if "jack" in party:
		state.set_event_outcome("jack","recruited")
	var b := await _wait_scene(entry.scene) as Control
	_check(is_instance_valid(b) and is_instance_valid(b.kennels_tactics),"actual battle/tactics mounted")
	if not is_instance_valid(b):
		return null
	var h: Node2D = b.kennels_tactics
	_check(b.enemy_formation_variant == formation and b.units.size() == party.size()+3 and h.hounds.size() == 2 and is_instance_valid(h.handler),"matched roster/formation")
	_check(h.enabled and h.individual_rest == candidate.ends_with("c"),"exact B/C mechanics")
	_check(b.isolated_encounter_review and b.combat_plan_controller.editable() and not state.has_active_card() and save.shared.path.is_empty(),"isolated planner")
	var pair := candidate.begins_with("pair_")
	if pair:
		_check(b.pair_art_ready,"strict original role art installed")
	for actor: BattleUnit in b.units:
		if actor.team == 0:
			_check(actor.qa_contact_frames == null,"heroes untouched")
			continue
		_check((actor.qa_contact_frames != null) == pair and actor.uses_polished_enemy_art,"per-instance candidate only")
		_check(actor.name_label.visible and actor._live_enemy_contact_sync(),"real contact renderer and visible name")
		if pair:
			var handler: bool = actor == h.handler
			_check(actor.sprite_frames == actor.qa_contact_frames and actor.sprite_frames.get_frame_count("idle") == (3 if handler else 4),"ordinary idle count, uncached art")
			_check((actor.qa_command_texture != null) == handler and actor.art_sprite.flip_h,"handler-only command and enemy facing")
			_check(actor.art_sprite.texture == actor.rim_sprite.texture,"matching art rim")
			var sole := actor.art_sprite.position.y+(actor.get_animation_sole_y()-48.0)*actor.base_sprite_scale.y
			_check(absf(sole-BattleUnit.FLOOR_CONTACT_Y) <= 0.5,"native grounded sole")
			_check(actor._enemy_contact_pose().contact == 3,"authored contact cel")
		else:
			_check(actor._enemy_contact_pose().contact == (3 if actor == h.handler else 4),"legacy contact mapping unchanged")
	return b

func _mechanical_snapshot(b: Control) -> Array[Dictionary]:
	var result := _snapshot(b)
	for i in range(b.units.size()):
		var a: BattleUnit = b.units[i]
		result[i]["body_radius"] = a.body_radius
		result[i]["art_scale"] = [a.base_sprite_scale.x,a.base_sprite_scale.y]
		result[i]["resource"] = a.unit_data.resource_path
	return result

func _damage(attacker: BattleUnit, victim: BattleUnit, amount: float, b: Control, pair: bool) -> void:
	if not is_instance_valid(b):
		return
	var h: Node2D = b.kennels_tactics
	var lunging_now: bool = h.strike_source == attacker
	active_hits.append({"actor":b.units.find(attacker),"victim":b.units.find(victim),"amount":amount,"time":b.combat_elapsed,
		"attacker":[attacker.position.x,attacker.position.y],"target":[victim.position.x,victim.position.y],"lunge":lunging_now})
	if not pair or attacker.team != 1 or amount <= 0.0:
		return
	contact_hits += 1
	if lunging_now:
		lunge_hits += 1
	if attacker == h.handler:
		handler_hits += 1
	else:
		hound_hits += 1
	var good := attacker.art_sprite.texture == attacker.sprite_frames.get_frame_texture("attack",3) and attacker.frame_state == "attack"
	var dx := victim.global_position.x - attacker.global_position.x
	good = good and (absf(dx) <= 0.5 or attacker.art_sprite.flip_h == (dx < 0.0))
	contact_good += int(good)
	_check(good,"actual HP damage uses candidate contact cel and victim-facing lock")

func _capture(stem: String, b: Control) -> void:
	if native_dir.is_empty() or observed.has(stem):
		return
	observed[stem] = true
	var image := root.get_texture().get_image()
	_check(image != null and image.get_size() == Vector2i(1280,720),"real 1280x720 framebuffer")
	if image == null:
		return
	var file := stem+".png"
	_check(image.save_png(native_dir.path_join(file)) == OK,"native capture saved")
	var h: Node2D = b.kennels_tactics
	var actors := _mechanical_snapshot(b)
	for i in range(b.units.size()):
		var actor: BattleUnit = b.units[i]
		actors[i]["alive"] = actor.alive
		actors[i]["state"] = actor.frame_state
		actors[i]["left"] = actor.art_sprite.flip_h
		actors[i]["command"] = actor.qa_command_texture != null and actor.art_sprite.texture == actor.qa_command_texture
		var cel := -1
		if actor.sprite_frames != null and actor.sprite_frames.has_animation(actor.frame_state):
			for index in range(actor.sprite_frames.get_frame_count(actor.frame_state)):
				if actor.art_sprite.texture == actor.sprite_frames.get_frame_texture(actor.frame_state,index):
					cel = index
					break
		actors[i]["cel"] = cel
		actors[i]["health_rect"] = [actor.health_bar.global_position.x,actor.health_bar.global_position.y,actor.health_bar.size.x,actor.health_bar.size.y]
		actors[i]["name_visible"] = actor.name_label.is_visible_in_tree()
		actors[i]["name_rect"] = [actor.name_label.global_position.x,actor.name_label.global_position.y,actor.name_label.size.x,actor.name_label.size.y]
	native_frames.append({"file":file,"seconds":b.combat_elapsed,"phase":h.phase,"actors":actors})

# Sample the displayed readouts against the exact painted-AABB reservation,
# not combat collision circles. AABB is deliberately conservative.
func _sample_captions(b: Control) -> void:
	var bodies: Array[Rect2] = b._caption_obstacles()
	caption_samples += 1
	var occupied_readouts: Array[Rect2] = []
	var joined_blocks: Array[Rect2] = []
	for actor: BattleUnit in b.units:
		if not actor.alive:
			continue
		var rects: Array[Rect2] = []
		if actor.health_bar.is_visible_in_tree():
			var hp := actor.health_bar.get_global_rect()
			rects.append(Rect2(hp.position-Vector2(15.0,0.0),hp.size+Vector2(15.0,0.0)))
		if actor.name_label.is_visible_in_tree():
			rects.append(actor.name_label.get_global_rect())
			if b._join_enemy_caption(actor) and actor.health_bar.is_visible_in_tree():
				caption_joined_names += 1
				var label := actor.name_label.get_global_rect()
				var hp := actor.health_bar.get_global_rect()
				if absf(label.get_center().x-hp.get_center().x) > 0.1 or absf(hp.position.y-label.end.y-2.0) > 0.1:
					caption_owner_errors += 1
				joined_blocks.append(rects[0].merge(label))
			if b.combat_live and not b.battle_finished and actor.team == 1:
				caption_active_enemy_names += 1
		for rect: Rect2 in rects:
			occupied_readouts.append(rect)
			caption_rects += 1
			for body: Rect2 in bodies:
				if rect.intersects(body):
					caption_body_intersections += 1
					break
	# Exactly the owned name and badge/bar may be inside a joined block.
	# Another actor's caption must not intrude even into the small gap.
	for block in joined_blocks:
		var intersections := 0
		for rect in occupied_readouts:
			intersections += int(block.intersects(rect))
		if intersections != 2:
			caption_owner_errors += 1

func _natural(candidate: String, formation: int, party: Array, policy: String) -> Dictionary:
	var b := await _open(candidate,formation,party)
	if b == null:
		return {}
	var pair := candidate.begins_with("pair_")
	if pair:
		_sample_captions(b)
	_opening(b,policy)
	var h: Node2D = b.kennels_tactics
	var start := _mechanical_snapshot(b)
	active_hits = []
	for actor: BattleUnit in b.units:
		actor.diagnostic_damage.connect(_damage.bind(b,pair))
	var capture_prefix := candidate+"_"+"_".join(party)+"_"+str(formation)+"_"
	if not native_dir.is_empty():
		session.hidden_panel = true
		await RenderingServer.frame_post_draw
		_capture(capture_prefix+"prep",b)
	b.combat_plan_controller.start_planned_battle()
	var commands := 0
	var command_bad := 0
	var old_count := 0
	var walk_seen := false
	var death_seen := false
	for frame in range(6000):
		await _frame()
		if not native_dir.is_empty():
			await RenderingServer.frame_post_draw
		if pair:
			_sample_captions(b)
			var keeper: BattleUnit = h.handler
			if keeper.art_sprite.texture == keeper.qa_command_texture:
				commands += 1
				if not (h.running and h.phase == h.WARN and keeper.alive and not keeper.visual_moving and keeper.frame_state == "idle"):
					command_bad += 1
				if not native_dir.is_empty():
					_capture(capture_prefix+"command",b)
			for dog: BattleUnit in h.hounds:
				walk_seen = walk_seen or (dog.alive and dog.frame_state == "walk")
				death_seen = death_seen or (not dog.alive and dog.frame_state == "death")
				if not native_dir.is_empty() and dog.frame_state == "walk" and dog.alive:
					_capture(capture_prefix+"hound_walk",b)
				if not native_dir.is_empty() and dog.frame_state == "death" and not dog.alive:
					_capture(capture_prefix+"hound_death",b)
		if not native_dir.is_empty():
			if h.phase != h.WAIT:
				_capture(capture_prefix+"phase_"+str(h.phase),b)
			if active_hits.size() > old_count:
				for event in active_hits.slice(old_count):
					var source: BattleUnit = b.units[event.actor]
					if source.team == 1 and event.amount > 0 and source.frame_state == "attack":
						var cel: int = source._enemy_contact_pose().contact
						if source.art_sprite.texture == source.sprite_frames.get_frame_texture("attack",cel):
							_capture(capture_prefix+("handler_contact" if source == h.handler else ("hound_lunge_contact" if event.lunge else "hound_contact")),b)
			old_count = active_hits.size()
		if b.battle_finished:
			break
	_check(b.battle_finished and not h.running and not h.held and h.phase == h.WAIT and h.native_rest.is_empty(),"natural terminal cleanup")
	_check(not state.has_active_card() and state.cards_resolved == 0 and state.gold == 200 and save.shared.path.is_empty(),"no reward/save/progress")
	command_frames += commands
	command_violations += command_bad
	_check(command_bad == 0,"command never substitutes moving, hitting or inactive handler")
	var row := {"start":start,"end":_mechanical_snapshot(b),"win":state.last_battle_won,"seconds":b.combat_elapsed,
		"hits":active_hits.duplicate(true),"warnings":h.warnings,"launches":h.launches,"contacts":h.contacts,"misses":h.misses,"cancellations":h.cancellations,
		"interrupted":h.interrupted,"intercepts":h.intercepts,"lunge_hits":h.lunge_hits,"lunge_damage":h.lunge_damage,
		"ordinary_hits":h.ordinary_hits,"ordinary_damage":h.ordinary_damage,"rest_skips":h.rest_skips,"rest_violations":h.rest_violations,"paths":h.paths.duplicate(true)}
	if not native_dir.is_empty():
		_capture(capture_prefix+"result",b)
	print("DIVERSITY34_CASE "+JSON.stringify({"candidate":candidate,"formation":formation,"party":party,"policy":policy,"seconds":row.seconds,"win":row.win,"warnings":row.warnings,"lunge_hits":row.lunge_hits,"events":row.hits.size(),"command_frames":commands,"walk_seen":walk_seen,"death_seen":death_seen}))
	await _back()
	return row

# Separate controlled boundary, never counted as a natural fight. Put the
# keeper within normal attack reach with time remaining on its real cooldown.
# The ordinary controller must initiate WARN; no phase or pose is assigned.
func _command_boundary() -> void:
	var b := await _open("pair_b",0,["knight","mage"])
	if b == null:
		return
	var h: Node2D = b.kennels_tactics
	var keeper: BattleUnit = h.handler
	var knight := _role(b,"knight")
	var mage := _role(b,"mage")
	b.combat_plan_controller.start_planned_battle()
	keeper.position = Vector2(800,380)
	knight.position = Vector2(724,380)
	mage.position = Vector2(430,350)
	h.hounds[0].position = Vector2(710,300)
	h.hounds[1].position = Vector2(815,480)
	keeper.attack_cooldown = 0.9
	var observed_warning := false
	var cleared := false
	for frame in range(240):
		await _frame()
		if h.running and h.phase == h.WARN:
			observed_warning = true
		if keeper.art_sprite.texture == keeper.qa_command_texture:
			fixture_command_frames += 1
			_check(h.running and h.phase == h.WARN and keeper.alive and not keeper.visual_moving and keeper.frame_state == "idle","controlled command only on actual warning and idle")
		elif observed_warning and h.phase != h.WARN:
			cleared = true
			break
		if b.battle_finished:
			break
	_check(observed_warning and fixture_command_frames > 0 and cleared,"controlled actual warning displays command and clears outside warning")
	await _back()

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
	_check(entries.size() == ROUTES.size(),"four F6 routes")
	if entries.size() != ROUTES.size():
		quit(1)
		return
	var matched := 0
	var pairs := 0
	var parties: Array = [["knight"],["ranger"],["mage"],["knight","mage"],["ranger","jack"],["knight","ranger","mage"]]
	if not native_dir.is_empty():
		parties = [["knight"],["knight","ranger","mage"]]
	for party: Array in parties:
		for formation in [0,1]:
			for mechanic in ["b","c"]:
				var control := await _natural(mechanic,formation,party,"packed")
				var candidate := await _natural("pair_"+mechanic,formation,party,"packed")
				pairs += 1
				var same := not control.is_empty() and control == candidate
				matched += int(same)
				_check(same,"exact stats, positions, time, outcomes, ordered damage and tactical paths: "+mechanic+" "+str(formation)+" "+str(party))
				if not same:
					for key in control:
						if control[key] != candidate.get(key):
							print("DIVERSITY34_DIFF "+key+" "+str(control[key]).left(700)+" != "+str(candidate.get(key)).left(700))
	if native_dir.is_empty():
		await _command_boundary()
	_check(contact_hits > 0 and contact_good == contact_hits and lunge_hits > 0 and handler_hits > 0 and hound_hits > 0,"actual positive contact for both roles and actual lunge")
	_check(caption_samples > 0 and caption_rects > 0 and caption_body_intersections == 0 and caption_active_enemy_names == 0,"candidate captions avoid painted bodies and enemy names disappear during combat")
	_check(caption_joined_names > 0 and caption_owner_errors == 0,"compound name/HP identity stays attached and excludes other captions")
	var result := {"caption_joined_names":caption_joined_names,"caption_owner_errors":caption_owner_errors,"caption_samples":caption_samples,"caption_rects":caption_rects,"caption_body_intersections":caption_body_intersections,"caption_active_enemy_names":caption_active_enemy_names,"checks":checks,"failures":failures,"pairs":pairs,"exact_pairs":matched,"contact_hits":contact_hits,"correct_contact":contact_good,
		"hound_hits":hound_hits,"handler_hits":handler_hits,"lunge_hits":lunge_hits,"command_frames":command_frames,"command_violations":command_violations,"fixture_command_frames":fixture_command_frames,"native_frames":native_frames.size()}
	if not native_dir.is_empty():
		var manifest := FileAccess.open(native_dir.path_join("manifest.json"),FileAccess.WRITE)
		manifest.store_string(JSON.stringify({"result":result,"frames":native_frames},"\t"))
	print("DIVERSITY34_RESULT "+JSON.stringify(result))
	quit(0 if failures == 0 else 1)
