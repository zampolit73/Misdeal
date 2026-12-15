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
	state.choose_protagonist("knight")
	for hero in ["ranger","mage"]: state.recruit_companion(hero, "Formation replay")
	state.active_card_id = args[0]
	state.select_encounter(state.get_card(args[0]).target_path)
	change_scene_to_file(BATTLE)
	b = await _wait_scene(BATTLE)
	if b == null: return
	for i in 1800:
		if b.combat_plan_controller != null and b.warden_intro == null: break
		await _frame()
	stage = b.units_layer.get_node_or_null("RitualStage")
	if OS.get_environment("VARIANT") == "spacing":
		stage = preload("res://scripts/battle/bone_ritual_stage.gd").new()
		stage.mount(b,true,true,true)
		b._ritual_stage = stage
		if args[0] == "bone_swarm":
			var lanes := [Vector2(-16,-24),Vector2(14,-69),Vector2(14,69),Vector2(-16,24)]
			var cursor := 0
			for u: BattleUnit in b.units:
				if u.team == 1:
					stage.routes[u] = lanes[cursor]
					cursor += 1
	projected = stage != null
	var focus: int = {"bone_swarm-assault":225,"bone_swarm-hunt":198,"ossuary_gate-assault":552,"ossuary_gate-hunt":267}[args[0]+"-"+args[1]]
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
		if tick == focus:
			if projected and (stage.last_time <= 0.0 or stage.offsets.is_empty()):
				_fail("spacing stage did not advance")
				return
			_shoot("match")
		for actor: BattleUnit in b.units:
			trace.update(var_to_bytes([actor.position,actor.hp,actor.attack_cooldown,actor.alive,b.units.find(actor.target)]))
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
	print("PACE ",JSON.stringify({"trace":trace.finish().hex_encode(),"card":args[0],"plan":args[1],"initial":initial,"time":b.combat_elapsed,"won":state.last_battle_won,"first_hit":first_hit,"first_target":first_target,"incoming":incoming,"wave":wave,"party_hits":party_hits,"enemy_hits":enemy_hits,"samples":samples_live,"affected":affected,"consecutive":longest,"peak":worst,"peak_tick":worst_frame,"hidden":half_hidden,"painted":painted,"covered":covered}))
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
