extends SceneTree
## Real Act I button → existing Travel/skip → Table; test data never writes a player slot.

const SAVE_PATH := "res://scripts/core/run_save_service.gd"
const TABLE := "res://scenes/table/table.tscn"
const CATALOG := preload("res://scripts/travel/travel_catalog.gd")
const HUD_PATH := "res://scripts/ui/hud_visual_v2.gd"
const MERCHANT := preload("res://scripts/travel/cinematic_v5/merchant_v5.gd")
const BUILD := preload("res://scripts/ui/run_build_feedback.gd")
const EVENT := "res://scenes/event/act_choice.tscn"
var evidence_dir := ""


func _initialize() -> void:
	call_deferred("_run")


func _wait_until(check: Callable) -> bool:
	var deadline := Time.get_ticks_msec() + 15000
	while not bool(check.call()):
		if Time.get_ticks_msec() >= deadline:
			return false
		await process_frame
	return true


func _capture(file: String) -> void:
	if evidence_dir.is_empty():
		return
	await RenderingServer.frame_post_draw
	assert(root.get_texture().get_image().save_webp(evidence_dir.path_join(file), false, 0.90) == OK)


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if DisplayServer.get_name() == "headless":
		# Dummy rendering never emits this; mirror the existing route harnesses.
		process_frame.connect(func() -> void: RenderingServer.frame_post_draw.emit())
	if DisplayServer.get_name() != "headless" and not args.is_empty():
		evidence_dir = args[0]
		DirAccess.make_dir_recursive_absolute(evidence_dir)
	# A bounded watchdog turns a failed GDScript assertion into a failed job.
	create_timer(45.0, true, false, true).timeout.connect(func() -> void:
		push_error("Blood Ledger smoke timed out.")
		quit(1)
	)
	var ledger_mark: StringName = load(HUD_PATH).LEDGER_RELIC_MARK
	var save: RefCounted = load(SAVE_PATH).instance()
	save.path = "user://qa_blood_ledger_%d.json" % OS.get_process_id()
	var state := root.get_node("RunState")
	for mode in ["relic", "scar", "leave", "no_travel"]:
		state.reset_run()
		state.choose_protagonist("knight")
		if mode == "scar":
			state.party_roles.assign(["knight", "ranger", "mage"])
			assert(state.add_rescue_scar("mage"))
		state.gold = 100
		state.active_card_id = "blood_ledger"
		CATALOG.enabled = mode != "no_travel"
		var hp_before := BUILD.capture(state)
		assert(change_scene_to_file(EVENT) == OK)
		assert(await _wait_until(func() -> bool: return current_scene != null and current_scene.scene_file_path == EVENT))
		await process_frame
		var event := current_scene
		var blood := event.get_node("Panel/Choices/ChoiceB") as Button
		var leave := event.get_node("Panel/Choices/LeaveButton") as Button
		var cost := blood.get_node("Copy/Cost") as Label
		assert((blood.get_node("Copy/CostHeader") as Label).text == "МАКС. HP ДО НАГРАДЫ")
		assert((blood.get_node("Copy/EffectHeader") as Label).text == "ПОЛУЧАЕШЬ")
		assert((blood.get_node("Copy/Outcome") as Label).text == "Макс. HP до награды\nСлучайная реликвия")
		assert(cost.text.split("\n").size() == hp_before.size())
		assert((blood.get_node("Copy/Outcome") as Label).position.y > cost.position.y + cost.size.y)
		assert(not root.has_meta(ledger_mark))
		if mode == "relic":
			await _capture("01-choice.webp")
		var choice := leave if mode == "leave" else blood
		choice.pressed.emit()
		var snapshot: Dictionary = save.snapshot(state)
		choice.pressed.emit()
		assert(save.snapshot(state).state == snapshot.state)
		var persisted: Dictionary = save.read_slot(state)
		assert(not persisted.is_empty() and persisted.scene == TABLE and persisted.state == snapshot.state)
		assert(state.cards_resolved == 1)
		assert(not root.has_meta(ledger_mark))
		var expected_gold := 100
		assert(state.gold == expected_gold)
		assert(state.artifact_ids.size() == (0 if mode == "leave" else 1))
		assert(is_equal_approx(state.party_hp_bonus, 0.0 if mode == "leave" else (-10.0 if mode == "scar" else -25.0)))
		event.continue_button.pressed.emit()
		event.continue_button.pressed.emit()
		if mode != "no_travel":
			assert(await _wait_until(func() -> bool:
				var overlay := root.get_node_or_null("TravelTransition")
				return overlay != null and overlay.get("available") == true
			))
			var travel := root.get_node("TravelTransition")
			assert(travel.merchant_v5 != null)
			assert(travel.merchant_v5.action == ("leave" if mode == "leave" else "blood"))
			if mode != "leave":
				travel.set_process(false)
				travel.elapsed = MERCHANT.HANDOFF - 0.12
				travel.update_frame()
				assert(travel.merchant_v5.state_indices[0] == 0)
				assert(travel.caption.text.contains("ещё нет подписи"))
				travel.elapsed = MERCHANT.HANDOFF + 0.22
				travel.update_frame()
				assert(travel.merchant_v5.state_indices[0] == 2)
				assert(travel.caption.text.contains("Книга приняла плату"))
				var artifact := state.get_artifact(state.artifact_ids[0]) as ArtifactData
				assert(travel.caption.text.contains(artifact.title))
				assert(not travel.merchant_v5.glow.visible)
				if mode == "relic":
					await _capture("02-travel.webp")
					travel.set_process(true)
				else:
					travel.elapsed = 0.75
					travel.update_frame()
					var escape := InputEventKey.new()
					escape.keycode = KEY_ESCAPE
					escape.pressed = true
					travel._input(escape)
					assert(travel.done)
			else:
				travel.skip_button.pressed.emit()
				travel.skip_button.pressed.emit()
		assert(await _wait_until(func() -> bool:
			return current_scene != null and current_scene.scene_file_path == TABLE \
				and not root.get_node("SceneTransition").get("_busy")
		))
		assert(not root.has_meta(ledger_mark))
		var table := current_scene
		assert(not table.has_node("BloodLedgerReceipt"))
		var number := table.get_node("HudPanel/MetricValue4") as Label
		assert(number.text == str(state.artifact_ids.size()))
		assert((number.self_modulate != Color.WHITE) == (mode != "leave"))
		assert(state.cards_resolved == 1 and state.gold == expected_gold)
		if mode == "relic":
			await _capture("03-table.webp")
			assert(await _wait_until(func() -> bool: return table.can_open_table_modal()))
			var next := table.get_node("Cards/BonePatrolCard") as Button
			assert(next.visible and not next.disabled)
			var next_id := String(next.get_meta("card_id"))
			next.pressed.emit()
			assert(number.self_modulate == Color.WHITE)
			assert(state.active_card_id == next_id)
			assert(await _wait_until(func() -> bool:
				return current_scene != null and current_scene.scene_file_path != TABLE and not root.get_node("SceneTransition").get("_busy")
			))
		elif mode == "no_travel":
			assert(await _wait_until(func() -> bool: return number.self_modulate == Color.WHITE))
		assert(save.apply_slot(state, persisted))
		assert(change_scene_to_file(TABLE) == OK)
		await process_frame
		await process_frame
		assert(current_scene.scene_file_path == TABLE and not current_scene.has_node("BloodLedgerReceipt"))
		assert((current_scene.get_node("HudPanel/MetricValue4") as Label).self_modulate == Color.WHITE)
		print("BLOOD_LEDGER_PILOT_PASS: " + mode)
	CATALOG.enabled = true
	DirAccess.remove_absolute(save.path)
	# Finish the actual last Table deal before ending the QA process.
	assert(await _wait_until(func() -> bool:
		return current_scene != null and current_scene.scene_file_path == TABLE and current_scene.can_open_table_modal()
	))
	var started := Time.get_ticks_msec()
	while Time.get_ticks_msec() - started < 250:
		await process_frame
		OS.delay_msec(1)
	print("BLOOD_LEDGER_PILOT_PASS: 4/4 actual routes")
	quit(0)
