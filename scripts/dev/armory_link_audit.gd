extends "res://scripts/dev/combat_diversity_armory_sector_audit.gd"
## Actual QA Hub launch, ordinary BattleUnit policies. Optionally capture native frames.
var output := ""
var captures := 0
var capture_every_tick := false

func _expects_link(candidate: String) -> bool:
	return candidate == "b"

func _open_trial(candidate: String, formation: int, party: Array) -> Control:
	var entry: Dictionary = entries[candidate].duplicate(true)
	entry.variant = formation
	seed(CASE_SEED)
	var roles := party.filter(func(role: String) -> bool: return role != "jack")
	if not session.launch_entry(entry, {"roles":roles,"gold":200,"upgrades":false,"recruitment":true}):
		_check(false, "hub refused " + candidate)
		return null
	if "jack" in party:
		state.set_event_outcome("jack", "recruited")
	var b := await _wait_scene(entry.scene) as Control
	if not is_instance_valid(b) or not is_instance_valid(b.get("armory_hazard")):
		_check(false, "trial failed to mount")
		return null
	_check(b.enemy_formation_variant == formation and b.units.size() == party.size()+3, "exact roster and formation")
	_check(b.link_enabled == _expects_link(candidate) and b.directional_ready and b.living_forge, "correct route and art")
	_check(b.isolated_encounter_review and not state.has_active_card() and save.shared.path.is_empty(), "isolated profile")
	return b

func _capture(candidate: String, suffix: String) -> void:
	if output.is_empty():
		return
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	var path := output.path_join(candidate+"_"+suffix+".jpg")
	_check(image != null and image.get_size() == Vector2i(1280,720) and image.save_jpg(path,0.94) == OK, "native frame")
	captures += 1

func _fight(candidate: String, formation: int, party: Array, plan: String) -> Dictionary:
	var b := await _open_trial(candidate, formation, party)
	if not is_instance_valid(b):
		return {}
	var h: Node2D = b.armory_hazard
	var before: float = h.source.damage_taken_multiplier
	var start := _snapshot(b)
	if plan == "focus":
		var key := InputEventKey.new()
		key.keycode = KEY_T
		key.pressed = true
		b._unhandled_key_input(key)
		var plans: Dictionary = b.combat_plan_controller.plans
		var shooter := "ranger" if plans.has("ranger") else ("mage" if plans.has("mage") else "knight")
		_check(plans[shooter].orders.size()==2 and plans[shooter].orders[0].target.get_ref()==b.smith, "editable smith assignment")
	else:
		PRESETS.apply(b.combat_plan_controller.plans,plan if plan in ["defense","hunt","staged"] else "assault")
	await _frame()
	await _capture(candidate, "prep")
	b.combat_plan_controller.start_planned_battle()
	_check(not b.prepare_example(), "no plan change after start")
	var start_at := -1.0
	var interrupted_at := -1.0
	var first_contact := -1.0
	var count := 0
	for frame in range(60*80):
		await _frame()
		if h.warnings > 0 and start_at < 0:
			start_at = b.combat_elapsed
		if h.resolves > 0 and first_contact < 0:
			first_contact = b.combat_elapsed
		if b.link_enabled and h.interrupted and interrupted_at < 0:
			interrupted_at = b.combat_elapsed
			_check(h.resolves == 0 and h.hits == 0 and h.footprint.is_empty(), "no phantom contact")
		if not output.is_empty() and (capture_every_tick or frame % 2 == 0) and b.combat_live:
			await _capture(candidate, "%04d" % count)
			count += 1
		if b.battle_finished:
			break
	_check(b.battle_finished and not h.running and not h.held and h.footprint.is_empty(), "terminal cleanup")
	_check(is_equal_approx(before, h.source.damage_taken_multiplier), "restore vulnerability")
	_check(h.resolves + h.cancellations == h.warnings and h.normal_hits == 0, "single outcome per windup")
	_check(not state.has_active_card() and state.cards_resolved == 0 and state.gold == 200 and save.shared.path.is_empty(), "no rewards or save")
	await _frame()
	await _capture(candidate, "result")
	var loss := 0.0
	for i in b.units.size():
		if start[i].team == 0 and start[i].role != "jack":
			loss += start[i].hp - b.units[i].hp
	var row := {"version":candidate,"formation":formation,"party":party,"plan":plan,"loss":loss,
		"won":state.last_battle_won,"seconds":b.combat_elapsed,"warning_at":start_at,"break_at":interrupted_at,
		"contact_at":first_contact,"warnings":h.warnings,"resolved":h.resolves,"hits":h.hits,"sweep_loss":h.damage_dealt,
		"early":b.link_enabled and h.broken_early,"exposed_damage":h.recovery_damage,"frames":count}
	print("ARMORY_LINK ",JSON.stringify(row))
	await _back()
	return {"start":start,"row":row}

func _check_window(early: bool) -> void:
	var b := await _open_trial("b", 0, ["knight"])
	if not is_instance_valid(b):
		return
	var h: Node2D = b.armory_hazard
	var hero: BattleUnit = b.units.filter(func(actor: BattleUnit) -> bool: return actor.team == 0)[0]
	h.source.position = h.bounds.get_center()
	hero.position = h.source.position + Vector2(-80,0)
	h.source.combat_started = true
	hero.combat_started = true
	h.source.damage_taken_multiplier = 0.8
	var hp := hero.hp
	h.start()
	b.smith.take_damage(10000.0 if early else 1.0, "knight", hero.position, hero)
	h.advance(1.0/60.0)
	if not early:
		b.smith.take_damage(0.0)
		h.advance(h.WARNING_SECONDS - 0.01)
		_check(h.phase == h.WARN and not h.interrupted, "early chip damage and zero damage do not interrupt")
		b.smith.take_damage(1.0, "knight", hero.position, hero)
	_check(h.interrupted and h.broken_early == early and h.phase == h.RECOVER and h.held, "one cancellation on correct edge")
	_check(h.resolves == 0 and h.cancellations == 1 and h.footprint.is_empty() and hero.hp == hp, "no impact after cancellation")
	_check(is_equal_approx(h.source.damage_taken_multiplier, 1.0) and b._recovery_pose(h) == 5, "vulnerable without contact cel")
	h.advance(h.STAGGER - 0.01)
	_check(h.phase == h.RECOVER and b._recovery_pose(h) == -1, "full exposure")
	h.advance(0.02)
	_check(h.phase == h.WARN and h.warnings == 2 and is_equal_approx(h.source.damage_taken_multiplier, 0.8), "second swing restores prior multiplier")
	b.smith.take_damage(1.0, "knight", hero.position, hero)
	h.advance(h.WARNING_SECONDS + 0.01)
	_check(h.resolves == 1 and h.cancellations == 1 and h.hits == 1 and hero.hp < hp and b._recovery_pose(h) == 3, "second swing cannot be interrupted")
	h.stop()
	_check(not h.held and is_equal_approx(h.source.damage_taken_multiplier, 0.8), "cleanup with non-default multiplier")
	hero.combat_started = false
	h.source.combat_started = false
	await _back()

func _run() -> void:
	state = root.get_node("RunState")
	save = load("res://scripts/core/run_save_service.gd")
	change_scene_to_file(HUB)
	var hub := await _wait_scene(HUB)
	if not is_instance_valid(hub):
		quit(1)
		return
	session = hub.session
	for row: Dictionary in hub.get_entries():
		if str(row.id).begins_with("combat10:armory_"):
			entries[str(row.id).right(1)] = row
	if entries.size() != 2:
		push_error("Both Armory trials are required")
		quit(1)
		return
	var args := OS.get_cmdline_user_args()
	var groups := PARTIES
	var formations := [0,1]
	var policies := ["assault","focus"]
	if not args.is_empty():
		groups = [PARTIES[int(args[0])]]
		formations = [int(args[1])]
		policies = [args[2]]
		if args.size() > 3:
			output = args[3]
			if DisplayServer.get_name()=="headless" or DirAccess.make_dir_recursive_absolute(output) != OK:
				quit(2)
				return
			session.hidden_panel = true
	if args.is_empty():
		await _check_window(false)
		await _check_window(true)
	var pairs := 0
	var interrupts := 0
	for party: Array in groups:
		for formation: int in formations:
			for policy: String in policies:
				var a := await _fight("a",formation,party,policy)
				var b := await _fight("b",formation,party,policy)
				if a.is_empty() or b.is_empty():
					quit(1)
					return
				_check(a.start == b.start,"matched initial conditions")
				if b.row.break_at >= 0:
					interrupts += 1
				else:
					for key in ["won","loss","seconds","hits","warnings","resolved","sweep_loss"]:
						_check(a.row[key]==b.row[key],"untriggered parity " + str(key))
				pairs += 1
	if args.is_empty():
		_check(pairs == 24 and interrupts > 0 and interrupts < pairs, "both outcomes reached in real battles")
	print("ARMORY_LINK_RESULT ",JSON.stringify({"pairs":pairs,"interrupts":interrupts,"checks":checks,"failures":failures,"frames":captures}))
	await _finish_audio_playback()
	quit(0 if failures == 0 and pairs > 0 else 1)


func _finish_audio_playback() -> void:
	# At fixed FPS the Dummy mixer still runs on wall time. Let it release
	# queued WAVs after the final return to the hub, outside measured frames.
	if AudioServer.get_driver_name() == "Dummy":
		for _step in 16:
			OS.delay_msec(10)
			await process_frame
