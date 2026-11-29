extends SceneTree
## godot --headless --path . --script res://scripts/dev/act2_golden_harvest_slice_smoke.gd
var passed := 0
var failed := 0

func _initialize() -> void:
	call_deferred("_run")

func check(ok: bool, message: String) -> void:
	if ok:
		passed += 1
	else:
		failed += 1
		push_error("GOLDEN_HARVEST_SLICE " + message)

func _button_with_text(host: Node, copy: String) -> Button:
	for button in host.find_children("*", "Button", true, false):
		if button.text == copy:
			return button
	return null

func _run() -> void:
	var ROUTE := load("res://scenes/dev/act2_golden_harvest_slice.tscn") as PackedScene
	var RULE := load("res://scripts/event/act2_gart_bread.gd")
	var SAVE := load("res://scripts/core/run_save_service.gd")
	var MEMORY := load("res://scripts/memory/memory_profile.gd")
	var ARCHIVE := load("res://scripts/core/wizard_archive.gd")
	var state := root.get_node("RunState")
	var original_deck: Array = state.ACT1_CARD_IDS.duplicate()
	var services := [SAVE.instance(), MEMORY.instance(), ARCHIVE.instance()]
	# Must refuse a persistent launch without resetting any campaign fields.
	var original: Dictionary = SAVE.new().snapshot(state).state
	services[0].path = "user://blocked_slice_smoke_should_not_exist.json"
	var blocked := ROUTE.instantiate()
	root.add_child(blocked)
	check(blocked.stage == "blocked", "persistent launch blocked")
	check(SAVE.new().snapshot(state).state == original, "blocked launch keeps state")
	check(not FileAccess.file_exists(services[0].path), "blocked launch never writes")
	blocked.queue_free()
	services[0].path = ""
	await process_frame
	var route := ROUTE.instantiate()
	root.add_child(route)
	await process_frame
	check(route.stage == "battle" and route.safe_to_preview(), "starts on test table")
	var selector: Control = route.screen
	var table: Control = selector.get_child(0)
	check(table.muted_palette and table.get_node("OriginalD281Foreground").texture == table.SOURCE, "exact accepted table composition")
	var card_bounds: Rect2 = selector.card_preview.get_global_rect()
	var panel_bounds: Rect2 = selector.menu.get_child(1).get_global_rect()
	check(Rect2(0,0,1280,720).encloses(card_bounds) and Rect2(0,0,1280,720).encloses(panel_bounds) and not card_bounds.intersects(panel_bounds), "card and selectors fit native 1280x720")
	Engine.time_scale = 4.0
	var completed_routes := 0
	# One complete natural battle, one controlled victory for the other branch,
	# plus a controlled defeat. No claims that controlled results were simulated.
	for spec in [[3,1,RULE.FAMILY,true],[2,0,RULE.TAKE,false],[1,0,"",false]]:
		var preview: Control = route.screen
		preview.party_picker.select(spec[0]-1)
		preview.formation_picker.select(spec[1])
		preview.card_preview.pressed.emit()
		await process_frame
		var battle: Control = preview.review_battle
		check(is_instance_valid(battle), "card opens native battle")
		if not is_instance_valid(battle):
			break
		check(state.gold == preview.START_GOLD and state.party_roles.size() == spec[0], "single start fixture")
		check(not state.has_event_outcome(RULE.ID), "new attempt clears old outcome")
		check(not state.has_active_card() and battle.enemy_formation_variant == spec[1], "isolated battle and formation")
		for role in state.party_roles:
			check(is_equal_approx(state.get_hero_current_hp(role),state.get_hero_max_hp(role)-preview.START_MISSING_HP), "starting wounds")
		var party: Array = state.party_roles.duplicate()
		if spec[3]:
			battle.combat_plan_controller.start_planned_battle()
			var deadline := Time.get_ticks_msec()+45000
			while not battle.battle_finished and Time.get_ticks_msec() < deadline:
				await process_frame
			check(battle.battle_finished and state.last_battle_won, "natural trio victory")
			if not battle.battle_finished or not state.last_battle_won:
				break
		elif spec[2] == "":
			battle._finish_battle(false)
		else:
			# Known wounds/downed actor exercise the exact production health transition.
			for actor in battle.units:
				if actor.team == 0 and actor.visual_role != "jack":
					actor.hp = 9.0 if actor.visual_role == "knight" else 0.0
					if actor.hp <= 0.0:
						actor.alive = false
			battle._finish_battle(true)
		var expected_hp := {}
		for actor in battle.units:
			if actor.team == 0 and actor.visual_role != "jack":
				var maximum: float = state.get_hero_max_hp(actor.visual_role)
				var recorded: float = actor.hp if actor.alive and actor.hp > 0.0 else maximum * state.DOWNED_HP_FRACTION
				expected_hp[actor.visual_role] = minf(minf(recorded, maximum)+maximum*state.VICTORY_HEAL_FRACTION,maximum)
		var old_gold: int = state.gold
		await create_timer(0.35,true,false,true).timeout
		if spec[2] == "":
			check(battle.last_deal_refuse_button.visible and battle.last_deal_refuse_button.text == "ДАЛЬШЕ", "isolated defeat button")
			battle.last_deal_refuse_button.pressed.emit()
			for i in range(4):
				await process_frame
			check(route.stage == "defeated" and not state.has_event_outcome(RULE.ID), "defeat ends route without Gart")
			check(not state.last_deal_pending and not state.run_failed and state.gold == old_gold, "no campaign defeat/reward")
		else:
			check(battle.continue_button.visible and battle.continue_button.text == "ДАЛЬШЕ", "victory continue button")
			battle.continue_button.pressed.emit()
			battle.continue_button.pressed.emit() # deferred duplicate must not heal twice
			for i in range(4):
				await process_frame
			check(route.stage == "gart" and route.screen.stage == "intro", "victory opens native Gart scene")
			if route.stage != "gart":
				break
			var event: Control = route.screen
			check(state.party_roles == party and state.gold == old_gold, "same party and gold")
			check(not event.reset_review(), "linked event will not re-seed")
			for role in party:
				check(is_equal_approx(state.get_hero_current_hp(role),expected_hp[role]), "actual battle HP carried once")
			var reply := _button_with_text(event, "ОТВЕТИТЬ")
			check(reply != null, "native intro button")
			if reply == null:
				break
			reply.pressed.emit()
			await process_frame
			check(event.stage == "choices" and event.choice_buttons.size() == 2, "existing choice cards")
			check(event.choice_buttons[RULE.TAKE].get_node("ChoiceArt").texture.atlas == event.PLATE, "exact existing Gart art")
			event.choice_buttons[spec[2]].pressed.emit()
			event.choice_buttons[spec[2]].pressed.emit()
			await process_frame
			check(event.stage == "result" and state.get_event_outcome(RULE.ID) == spec[2], "one stable result")
			var expected_gold: int = old_gold - (RULE.FAMILY_GOLD if spec[2] == RULE.FAMILY else 0)
			check(state.gold == expected_gold, "actual gold delta")
			for role in party:
				var hp: float = minf(expected_hp[role]+RULE.RATION_HP,state.get_hero_max_hp(role)) if spec[2] == RULE.TAKE else expected_hp[role]
				check(is_equal_approx(state.get_hero_current_hp(role),hp), "actual choice HP")
			event.continue_button.pressed.emit()
			await process_frame
			check(event.stage == "consequence", "branch consequence")
			var finish := _button_with_text(event, "К ИТОГУ")
			check(finish != null, "native finish button")
			if finish == null:
				break
			finish.pressed.emit()
			finish.pressed.emit()
			for i in range(4):
				await process_frame
			check(route.stage == "complete" and state.get_event_outcome(RULE.ID) == spec[2], "summary without losing outcome")
			var context: Dictionary = RULE.story_context(state)
			check(context.family_helped == (spec[2] == RULE.FAMILY), "summary reflects later witness")
			check(route.summary_label.text.contains("Золото: %d" % expected_gold), "summary actual gold")
		check(state.ACT1_CARD_IDS == original_deck and not state.has_active_card() and state.cards_resolved == 0, "Act I untouched")
		for service in services:
			check(service.path.is_empty(), "no persistence")
		completed_routes += 1
		if not is_instance_valid(route.restart_button):
			break
		route.restart_button.pressed.emit()
		await process_frame
		check(route.stage == "battle", "replay via real button")
	check(completed_routes == 3, "all three routes exercised")
	Engine.time_scale = 1.0
	print("ACT2_GOLDEN_HARVEST_SLICE: %d passed, %d failed." % [passed,failed])
	route.queue_free()
	await process_frame
	await create_timer(0.5,true,false,true).timeout
	quit(1 if failed or passed < 60 else 0)
