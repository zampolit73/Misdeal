extends "res://scripts/dev/ritual_replay.gd"
# One fresh profile per card and plan. Keep all timing and HP authoritative.
var incoming := 0.0
var first_hit := -1.0
var first_target := ""
var party_hits := 0
var enemy_hits := 0
var seen := {}
var actors := 0
var peak_obscured := 0
var longest := 0
var current := 0
var samples_live := 0
var affected := 0

func _frame() -> void:
	await process_frame
	RenderingServer.frame_post_draw.emit()
	if root.get_node("SceneTransition")._busy: OS.delay_msec(1)

func _attach() -> void:
	for u: BattleUnit in b.units:
		if not is_instance_valid(u) or seen.has(u.get_instance_id()): continue
		seen[u.get_instance_id()] = true
		u.diagnostic_damage.connect(_observe_damage)

func _observe_damage(a: BattleUnit, v: BattleUnit, loss: float) -> void:
	if loss <= 0.0: return
	if first_hit < 0.0: first_hit = b.combat_elapsed
	if a.team == 0:
		if first_target.is_empty(): first_target = v.visual_role
		party_hits += 1
	else:
		enemy_hits += 1
		incoming += loss

func _shoot(tag: String) -> void:
	RenderingServer.force_draw(false)
	var img := root.get_texture().get_image()
	if img.save_jpg(OS.get_environment("PREFIX")+"-"+tag+".jpg",0.93) != OK: push_error("screen capture")

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size()!=2 or not OS.get_user_data_dir().begins_with("/tmp/misdeal-ritual-") or args[1] not in ["assault","hunt"]:
		_fail("isolated profile and two args required")
		return
	var state := root.get_node("RunState")
	seed(713)
	state.reset_run()
	var label := OS.get_environment("PARTY")
	var roster: Array = ["ranger"] if label == "pet" else TEAMS[label]
	state.choose_protagonist(roster[0])
	for hero in roster.slice(1): state.recruit_companion(hero, "Formation replay")
	var pet := int(label in ["pack","pet"])
	if pet: state.set_event_outcome("jack","recruited")
	state.active_card_id = args[0]
	state.select_encounter(state.get_card(args[0]).target_path)
	change_scene_to_file(BATTLE)
	b = await _wait_scene(BATTLE)
	if b == null: return
	for i in 1800:
		if b.combat_plan_controller != null and b.warden_intro == null: break
		await _frame()
	stage = b.units_layer.get_node_or_null("RitualStage")
	projected = stage != null
	if projected != (OS.get_environment("VARIANT") == "spacing") or b.units.size() != 4 + roster.size() + pet:
		_fail("stage or roster mismatch")
		return
	var movie := OS.get_environment("MOVIE") == "yes"
	var previous := {}
	var max_move := 0.0
	var foot_min := 1000.0
	var foot_max := 0.0
	var trace := HashingContext.new()
	trace.start(HashingContext.HASH_SHA256)
	var plan: Node = b.combat_plan_controller
	PLANS.apply(plan.plans,args[1])
	plan.ui.show_overview()
	plan.ui.preserve_deployment_view()
	for i in 24: await _frame()
	if plan.ui.field.is_visible_in_tree():
		plan.ui.open_plan_button.pressed.emit()
		await _frame()
	var initial := []
	for u: BattleUnit in b.units:
		ids[u] = u.visual_role+"_"+str(ids.size())
		u.diagnostic_attack.connect(_attack)
		u.diagnostic_damage.connect(_damage)
		u.diagnostic_heal.connect(_heal)
		u.diagnostic_audio_requested.connect(_sound)
		initial.append([u.team,u.visual_role,u.hp,u.damage,u.position.x,u.position.y])
	_attach()
	if not plan.ui.start_button.is_visible_in_tree() or plan.ui.start_button.disabled:
		_fail("start unavailable")
		return
	seed(713)
	plan.ui.start_button.pressed.emit()
	var captured := false
	var wave := false
	while not b.battle_finished and tick < 7200:
		await _frame()
		tick += 1
		if movie and tick % 3 == 0 and tick <= 600:
			_shoot("%04d" % (tick / 3))
		for actor: BattleUnit in b.units:
			if b.combat_live and actor.alive and not b.battle_finished:
				var pt: Vector2 = stage.display_point(actor) if projected else actor.position
				if previous.has(actor):
					max_move = maxf(max_move, pt.distance_to(previous[actor]))
				previous[actor] = pt
				foot_min = minf(foot_min,pt.y)
				foot_max = maxf(foot_max,pt.y)
			trace.update(var_to_bytes([actor.position,actor.hp,actor.attack_cooldown,actor.hit_stop_time,actor.support_cooldown,actor.alive,b.units.find(actor.target)]))
		_attach()
		if b.wave_intermission and not wave and plan.ui.field.is_visible_in_tree():
			plan.ui.open_plan_button.pressed.emit()
		if b.wave_intermission and not wave and plan.ui.start_button.is_visible_in_tree() and not plan.ui.start_button.disabled:
			PLANS.apply(plan.plans,args[1])
			plan.ui.start_button.pressed.emit()
			wave = true
		if not b.combat_live or b.battle_finished: continue
		if not captured and first_hit >= 0.0 and b.combat_elapsed >= first_hit + 0.1:
			_shoot("contact")
			captured = true
		if tick % 3 != 0: continue
		var prior := half_hidden
		var high := worst
		_overlap(tick)
		samples_live += 1
		if half_hidden > prior:
			current += 1
			affected += 1
			longest = maxi(longest,current)
			peak_obscured = maxi(peak_obscured,half_hidden-prior)
		else: current = 0
		if worst > high and worst >= 0.5: _shoot("peak")
	if not b.battle_finished:
		_fail("unsettled")
		return
	if projected and (stage.last_time <= 0.0 or stage.offsets.is_empty()):
		_fail("missing live layout")
		return
	print("PACE ",JSON.stringify({"events":JSON.stringify(events).sha256_text(),"count":events.size(),"max_step":max_move,"low_y":foot_min,"high_y":foot_max,"team":label,"trace":trace.finish().hex_encode(),"card":args[0],"plan":args[1],"initial":initial,"time":b.combat_elapsed,"won":state.last_battle_won,"first_hit":first_hit,"first_target":first_target,"incoming":incoming,"wave":wave,"party_hits":party_hits,"enemy_hits":enemy_hits,"samples":samples_live,"affected":affected,"consecutive":longest,"peak":worst,"peak_tick":worst_frame,"hidden":half_hidden,"painted":painted,"covered":covered}))
	for i in 60: await _frame()
	change_scene_to_file(HUB)
	b = null
	stage = null
	plan = null
	if await _wait_scene(HUB) == null: return
	for i in 35:
		OS.delay_msec(10)
		await _frame()
	quit(0)
