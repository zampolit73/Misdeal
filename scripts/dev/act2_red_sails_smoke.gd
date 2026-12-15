extends SceneTree
## godot --headless --path . --script res://scripts/dev/act2_red_sails_smoke.gd

var passed := 0
var failed := 0

func _initialize() -> void:
	call_deferred("_run")

func _check(condition: bool, context: String) -> bool:
	if condition:
		passed += 1
	else:
		failed += 1
		push_error("RED_SAILS " + context)
	return condition

func _button(host: Node, text: String) -> void:
	for button in host.find_children("*", "Button", true, false):
		if button.text == text:
			button.pressed.emit()
			return
	_check(false, "missing button: " + text)

func _frames() -> void:
	for index in 4:
		await process_frame

func _check_card_art(route: Control, id: String) -> void:
	var illustration := route.screen.find_child("ActiveCardArt", true, false) as TextureRect
	var expected: Texture2D = load("res://assets/pixel/act2_southern_road/cards/%s.webp" % id)
	_check(illustration != null and expected != null and illustration.texture == expected, "exact selected card face: " + id)
	_check(expected != null and route.card.art_path == expected.resource_path, "native card resource uses shared face: " + id)

func _fight(battle: Control) -> bool:
	if not _check(is_instance_valid(battle), "native Battle instance"):
		return false
	battle.combat_plan_controller.start_planned_battle()
	var deadline := Time.get_ticks_msec() + 35000
	var saw_wave := false
	while not battle.battle_finished and Time.get_ticks_msec() < deadline:
		if battle.wave_intermission:
			saw_wave = true
			battle.fight_button.pressed.emit()
		await process_frame
	if battle.encounter.has_second_wave():
		_check(saw_wave and battle.battle_wave_index == 2, "market opens second lane")
	return _check(battle.battle_finished and root.get_node("RunState").last_battle_won, "real victory: " + battle.encounter.encounter_id)

func _run() -> void:
	var scene := load("res://scenes/dev/act2_red_sails_slice.tscn") as PackedScene
	if not _check(scene != null, "F6 scene parses"):
		quit(1)
		return
	var rules := load("res://scripts/event/act2_red_sails_rules.gd")
	var gart := load("res://scripts/event/act2_gart_bread.gd")
	var state := root.get_node("RunState")
	var original_deck: Array = state.ACT1_CARD_IDS.duplicate()
	var route := scene.instantiate()
	root.add_child(route)
	Engine.time_scale = 4.0
	await _frames()
	route.screen.party_picker.select(2)
	route.screen.card_preview.pressed.emit()
	await _frames()
	var opening: Control = route.screen.review_battle
	if not await _fight(opening):
		quit(1)
		return
	opening.continue_button.pressed.emit()
	await _frames()
	_button(route.screen, "ОТВЕТИТЬ")
	await _frames()
	route.screen.choice_buttons[gart.FAMILY].pressed.emit()
	await _frames()
	route.screen.continue_button.pressed.emit()
	await _frames()
	_button(route.screen, "К ИТОГУ")
	await _frames()
	if not _check(route.stage == "red_card" and route.card.card_id == rules.LEDGER, "linked opening passes to ledger"):
		quit(1)
		return
	_check_card_art(route, rules.LEDGER)
	_check(state.get_event_outcome(gart.ID) == gart.FAMILY, "actual family outcome")
	_check(not state.has_event_outcome(rules.LEDGER), "lead is not proof")
	_check(rules.price(state, rules.LEDGER, "check") == 5, "lead changes price")
	var gold: int = state.gold
	route.option_buttons["check"].pressed.emit()
	_check(state.gold == gold - 5 and state.get_event_outcome(rules.LEDGER) == rules.PROOF, "document committed once")
	_check(rules.resolve(state, rules.LEDGER, "check").is_empty(), "duplicate ledger choice rejected")
	_check(route.screen.plate != null and route.screen.actors.size() == 3, "ledger Travel uses full existing party")
	route.screen._finish()
	await _frames()
	_check(route.card.card_id == rules.HEALER, "healer opens")
	_check_card_art(route, rules.HEALER)
	var amounts: Dictionary = rules.healing_preview(state)
	var before_hp: Dictionary = {}
	for role in state.party_roles:
		before_hp[role] = state.get_hero_current_hp(role)
	route.option_buttons["treat"].pressed.emit()
	_check(state.gold == gold - 15, "healer real gold")
	for role in state.party_roles:
		_check(is_equal_approx(state.get_hero_current_hp(role), before_hp[role] + amounts[role]), "exact party HP")
	route.screen._finish()
	await _frames()
	for id in [rules.RECEIPT, rules.MARKET]:
		_check(route.card.card_id == id, "ordered card: " + id)
		_check_card_art(route, id)
		_button(route.screen, "РАССТАВИТЬ ОТРЯД")
		await _frames()
		var battle: Control = route.battle
		_check(battle.battle_backdrop.texture != null, "correct arena texture available")
		var backdrop: TextureRect = battle.battle_backdrop
		var plate := "closing_market_v5.webp" if id == rules.MARKET else "false_receipt_v5.webp"
		_check(backdrop.texture.resource_path == "res://assets/pixel/battle/arenas/act2_southern_road/" + plate, "approved V5 battle plate")
		_check(backdrop.texture.get_size() == Vector2(1280, 720), "V5 plate dimensions")
		if id == rules.MARKET:
			_check(battle.market_motion_preview and backdrop.material is ShaderMaterial, "market QA starts with animated backdrop")
			var authored_plate := backdrop.texture
			var bounds: Rect2 = battle._get_combat_bounds()
			var screen: Sprite2D = battle.market_screen
			_check(screen.texture == authored_plate and screen.region_rect == Rect2(866, 75, 225, 44), "wave screen samples the approved awning")
			var screen_pose := screen.transform
			battle.set_market_motion(false)
			_check(backdrop.material == null and backdrop.texture == authored_plate, "A/B shows unchanged source market plate")
			battle.set_market_motion(true)
			_check(backdrop.material is ShaderMaterial and backdrop.texture == authored_plate, "A/B restores only the market material")
			_check(battle._get_combat_bounds() == bounds and screen.transform == screen_pose and not screen.use_parent_material, "market floor and wave screen untouched")
			var time_before: float = battle.market_motion_elapsed
			battle._advance_market_motion(0.3)
			_check(battle.market_motion_elapsed > time_before, "market animation clock advances")
			paused = true
			time_before = battle.market_motion_elapsed
			battle._advance_market_motion(0.3)
			_check(battle.market_motion_elapsed == time_before, "market animation obeys pause")
			paused = false
		else:
			_check(not battle.market_motion_preview, "crossing has no market pilot")
		for actor in battle.units:
			if actor.team == 1:
				for anim in ["idle", "walk", "attack", "hit", "death"]:
					var expected: int = {"idle":4,"walk":6,"attack":6,"hit":3,"death":6}[anim]
					_check(actor.sprite_frames.get_frame_count(anim) == expected, "exact original human cycle " + anim)
		if not await _fight(battle):
			quit(1)
			return
		battle.continue_button.pressed.emit()
		await _frames()
		_check(state.has_event_outcome(id), "registered battle consequence")
		_check(state.gold == gold - 15, "gold carried through battle")
		route.screen._finish()
		await _frames()
	_check(route.stage == "complete", "summary reached")
	_check(state.ACT1_CARD_IDS == original_deck and state.cards_resolved == 0 and not state.has_active_card(), "Act I pool and progress preserved")

	# Exercise alternate legal choices with the same RunState and genuine Gart commit.
	state.reset_run()
	state.choose_protagonist("knight")
	state.gold = 30
	gart.resolve(state, gart.TAKE)
	_check(rules.price(state, rules.LEDGER, "check") == 14, "ordinary search price after ration")
	_check(rules.resolve(state, rules.LEDGER, "wagons").outcome == rules.WAGONS, "hire wagons instead of obtaining proof")
	var prior_hp: float = state.get_hero_current_hp("knight")
	_check(rules.resolve(state, rules.HEALER, "fund").outcome == "infirmary_supplied", "fund future infirmary")
	_check(is_equal_approx(state.get_hero_current_hp("knight"), prior_hp) and state.gold == 8, "funding does not heal")
	Engine.time_scale = 1.0
	print("ACT2_RED_SAILS: %d passed, %d failed" % [passed, failed])
	route.queue_free()
	await _frames()
	# Fixed-FPS runs can finish while the last sound is still playing.
	await root.get_node("SoundDirector").release_for_exit()
	OS.delay_msec(160)
	await process_frame
	quit(1 if failed or passed < 35 else 0)
