extends SceneTree
## Controlled production fixtures. The movie runner separately plays both orders.
var failures := 0
var checks := 0


func _initialize() -> void:
	call_deferred("_run")


func _check(ok: bool, description: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(description)


func _run() -> void:
	var state := root.get_node("RunState")
	for formation in [0, 1]:
		state.reset_run()
		state.choose_protagonist("knight")
		state.active_card_id = "funeral_procession"
		state.select_encounter("res://resources/encounters/funeral_procession.tres")
		state.combat_formation_by_card[state.active_card_id] = formation
		var battle := (load("res://scenes/battle/battle.tscn") as PackedScene).instantiate() as Control
		battle.set("isolated_encounter_review", true)
		root.add_child(battle)
		await process_frame
		var view: TextureRect = battle.battle_backdrop
		var motion: Node2D = view.procession
		var rite: LastRiteController = battle.last_rite_controller
		_check(battle.enemy_formation_variant == formation and motion.rite == rite, "Formation and binding")
		_check(view.material == null and motion.get_parent() == view, "Backdrop only")
		view.set_living_paused(true)
		var frozen: float = motion.elapsed
		await process_frame
		_check(not motion.is_processing() and motion.elapsed == frozen, "Pause")
		view.set_living_paused(false)
		await process_frame
		_check(motion.elapsed > frozen, "Resume")
		rite.start_rite()
		rite.set_process(false)
		rite.advance_battle(rite.data.initial_delay)
		rite.advance_battle(0.75 * rite.data.telegraph_seconds)
		await process_frame
		_check(is_equal_approx(motion.warning, 0.75), "Warning follows controller")
		rite.stop_rite()
		await process_frame
		_check(motion.warning == 0.0 and motion.revival_age < 0 and motion.fury_age < 0, "Interruption")
		rite.start_rite()
		rite.set_process(false)
		var bearer := rite.bearers[0]
		bearer.take_damage(bearer.max_hp + 10.0)
		if formation == 1:
			view.set_living_enabled(false)
		rite.advance_battle(rite.data.initial_delay)
		rite.advance_battle(rite.data.telegraph_seconds)
		await process_frame
		_check(bearer.alive and rite.revive_count == 1, "Actual revival")
		if formation == 1:
			_check(not motion.visible and not motion.is_processing(), "Static mode")
			view.set_living_enabled(true)
			await process_frame
			_check(motion.revival_age < 0, "No stale revival")
		else:
			_check(motion.revival_age >= 0 and motion.fury_age < 0, "Cold response")
			motion._process(2.3)
			_check(motion.revival_age < 0, "Revival settles")
		rite.advance_battle(rite.data.cooldown_seconds)
		rite.advance_battle(rite.data.telegraph_seconds)
		rite.advance_battle(0.25)
		await process_frame
		_check(rite.fury_count == 1 and is_equal_approx(motion.fury_age, 0.25) and motion.revival_age < 0, "Warm response")
		rite.priest.take_damage(rite.priest.max_hp + 100.0)
		await process_frame
		_check(rite.phase == rite.IDLE and motion.fury_age < 0, "Priest death ends fury")
		view.finish_living_arena(true)
		frozen = motion.elapsed
		await process_frame
		_check(motion.elapsed == frozen and not motion.is_processing(), "Result")
		battle.queue_free()
		for frame in range(10):
			await process_frame
	# A fixed frame step does not advance the audio mixer clock.
	for i in 20:
		OS.delay_msec(10)
		await process_frame
	print("Funeral motion ", checks, " checks, ", failures, " failures")
	quit(0 if failures == 0 else 1)
