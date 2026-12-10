extends SceneTree
var checks := 0
var failures := 0

func _initialize() -> void:
	_run.call_deferred()

func _check(ok: bool, detail: String) -> bool:
	checks += 1
	if not ok:
		failures += 1
		push_error("ROAD_REVIEW_CASE: " + detail)
	return ok

func _run() -> void:
	for path in ["core/run_save_service", "core/wizard_archive", "memory/memory_profile"]:
		var service := load("res://scripts/%s.gd" % path) as GDScript
		service.shared = service.new()
	var deck := (load("res://scenes/dev/act2_southern_road_deck.tscn") as PackedScene).instantiate()
	root.add_child(deck)
	var expected := ["act2_salt_for_flour", "act2_salt_for_flour", "act2_sealed_granary", "act2_signal_horn", "act2_signal_horn"]
	for enabled in [false, true]:
		for index in range(expected.size()):
			await process_frame
			var picker := deck.find_child("ReviewCase", true, false) as OptionButton
			var open := deck.find_child("ReviewCaseOpen", true, false) as Button
			var toggle := deck.find_child("RoadFavorsPreview", true, false) as CheckButton
			if not _check(is_instance_valid(picker) and is_instance_valid(open) and is_instance_valid(toggle), "actual setup controls"):
				quit(1)
				return
			_check(picker.item_count == 5 and not toggle.button_pressed, "five cases and reset default")
			_check(not picker.get_global_rect().intersects(open.get_global_rect()) and open.get_global_rect().end.y <= 648.0, "setup control geometry")
			picker.select(index)
			toggle.button_pressed = enabled
			open.pressed.emit()
			await process_frame
			_check(deck.phase == "card" and deck.route.active.id == expected[index], "real selected card")
			_check(deck.review_case_index == index and deck.route.history.is_empty() and deck._safe(), "isolated fixture, no synthetic history")
			if index <= 1:
				var options: Array = deck.route.options(deck.state)
				_check(options.size() == (4 if enabled else 3), "market choice count")
				_check(options[0].gold == (-3 if enabled and index == 1 else -6), "real price")
				_check(deck.choose_event("pass"), "normal resolver")
				if deck.phase == "travel":
					for child in deck.screen.get_children():
						if child.has_method("_finish"):
							child._finish()
				for frame in range(4):
					await process_frame
				_check(deck.phase == "done" and deck.route.history.size() == 1, "single case terminates after travel")
			elif index == 2:
				_check(is_instance_valid(deck.formation) == enabled, "granary opt-in")
			else:
				_check(int(deck.route.combat_card().fight.time) == (10 if enabled and index == 4 else 8), "horn effective time")
			deck._show_start()
	await process_frame
	_check(deck.start_review(3, 713, false, "knight") and deck.phase == "offer" and deck.review_case_index == -1 and deck.route.offered.size() == 2, "ordinary F6 route unchanged")
	deck.free()
	await process_frame
	print("ROAD_REVIEW_CASE: %d/%d checks" % [checks - failures, checks])
	if failures == 0:
		print("ROAD_REVIEW_CASE_PASS")
	quit(1 if failures else 0)
