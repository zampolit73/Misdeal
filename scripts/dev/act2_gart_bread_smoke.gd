extends SceneTree
## godot --headless --path . --script res://scripts/dev/act2_gart_bread_smoke.gd
var passed := 0
var failed := 0

func _initialize() -> void:
	call_deferred("_run")

func check(ok: bool, message: String) -> void:
	if ok:
		passed += 1
	else:
		failed += 1
		push_error("GART_BREAD " + message)

func _run() -> void:
	var state := root.get_node("RunState")
	var deck: Array = state.ACT1_CARD_IDS.duplicate()
	var rule := load("res://scripts/event/act2_gart_bread.gd")
	var pack := load("res://scenes/dev/act2_gart_bread_preview.tscn") as PackedScene
	check(pack != null,"scene loads")
	if pack == null:
		quit(1)
		return
	var screen: Control = pack.instantiate()
	root.add_child(screen)
	await process_frame
	check(screen.safe_to_preview(),"persistent services disabled")
	if screen.stage != "intro":
		quit(1)
		return
	# Distinct branches, caps, no-gold restriction, single resolution across native UI pages.
	for fixture in [[1,0,30.0,rule.TAKE],[2,35,26.0,rule.FAMILY],[3,15,7.0,rule.TAKE],[3,15,0.0,rule.FAMILY]]:
		var launched: bool = screen.reset_review(fixture[0],fixture[1],fixture[2])
		check(launched and screen.stage == "intro","fixture reset")
		await process_frame
		var prior: Dictionary = state.hero_current_hp.duplicate(true)
		var before_gold: int = state.gold
		check(rule.story_context(state).outcome == "","no invented outcome")
		screen.show_choices()
		await process_frame
		check(screen.stage == "choices" and screen.choice_buttons.size() == 2,"native choice page")
		check(screen.choice_buttons[rule.FAMILY].disabled == (before_gold < rule.FAMILY_GOLD),"gold availability")
		check(screen.choice_buttons[rule.TAKE].get_node("ChoiceArt").texture.atlas == screen.PLATE,"exact old source crop")
		if before_gold < rule.FAMILY_GOLD:
			check(not screen.resolve_choice(rule.FAMILY),"no gold cannot pay")
			check(state.gold == before_gold and not state.has_event_outcome(rule.ID),"rejection is atomic")
		var choice: String = fixture[3]
		screen.choice_buttons[choice].pressed.emit()
		await process_frame
		check(screen.stage == "result" and screen.continue_button.visible,"native result")
		check(state.get_event_outcome(rule.ID) == choice,"recorded stable outcome")
		var new_gold: int = before_gold - (rule.FAMILY_GOLD if choice == rule.FAMILY else 0)
		check(state.gold == new_gold,"exact gold effect")
		for role in state.party_roles:
			var expected: float = minf(prior[role] + rule.RATION_HP,state.get_hero_max_hp(role)) if choice == rule.TAKE else prior[role]
			check(is_equal_approx(state.get_hero_current_hp(role),expected),"true HP delta/cap")
		var context: Dictionary = rule.story_context(state)
		check(context.family_helped == (choice == rule.FAMILY),"family branch")
		check((context.grain_source_lead == "three_yards_miller_witness") == (choice == rule.FAMILY),"different later story context")
		var after_hp: Dictionary = state.hero_current_hp.duplicate(true)
		check(not screen.resolve_choice(choice) and rule.resolve(state,choice).is_empty(),"double resolution blocked")
		check(state.hero_current_hp == after_hp and state.gold == new_gold,"no duplicate spending/healing")
		screen.continue_button.pressed.emit()
		await process_frame
		check(screen.stage == "consequence","story consequence scene")
		check(screen.safe_to_preview() and state.ACT1_CARD_IDS == deck and not state.has_active_card(),"Act I unchanged")
	print("ACT2_GART_BREAD_SMOKE: %d passed, %d failed." % [passed,failed])
	screen.queue_free()
	await process_frame
	quit(1 if failed else 0)
