extends SceneTree
## Native Battle review and narrow controlled ability fixture at normal game time.
const SCENE := "res://scenes/dev/act2_enemy_roles_pilot.tscn"
const DECK_PATH := "res://scripts/dev/act2_deck_battle.gd"
const ROLES_PATH := "res://scripts/dev/act2_enemy_roles_pilot_battle.gd"
var DECK: Script
var ROLES: Script
const SCREEN_BOOT_BAND := Rect2(130, 442, 1060, 132)
var checks := 0
var failures := 0
var natural_healing := 0.0

func _initialize() -> void:
	call_deferred("_run")

func _check(test: bool, why: String) -> bool:
	checks += 1
	if not test:
		failures += 1
		push_error("ACT2_ENEMY_ROLES: " + why)
	return test

func _run() -> void:
	Engine.time_scale = 1.0
	DECK = load(DECK_PATH) as Script
	ROLES = load(ROLES_PATH) as Script
	var host := (load(SCENE) as PackedScene).instantiate()
	root.add_child(host)
	await process_frame
	var state: Node = root.get_node("RunState")
	var prior_ids: Array = state.ACT1_CARD_IDS.duplicate()
	for role in ["road_scout", "road_field_medic"]:
		await _review_animation(host, role)
	# Each card has a real trio battle. The #39 clock-only repeat proves the
	# full reserve (the first attempt uses no fixture). A separate controlled
	# healing probe runs only at #24 deployment, before starting Wave II.
	for id in host.card_ids():
		await _fight(host, state, id, false)
	await _fight(host, state, "act2_signal_horn", true)
	_check(natural_healing > 0.0, "real healing occurs during native Wave II")
	_check(host._safe() and prior_ids == state.ACT1_CARD_IDS and state.cards_resolved == 0 and not state.has_active_card(), "persistent paths and Act I untouched")
	host.queue_free()
	await process_frame
	for child in root.find_children("*", "AudioStreamPlayer", true, false):
		var player := child as AudioStreamPlayer
		player.stop()
		player.stream = null
	var audio_settle_until := Time.get_ticks_msec() + 500
	while Time.get_ticks_msec() < audio_settle_until:
		await process_frame
	print("ACT2_ENEMY_ROLES: %d checks, %d failures; natural healing %.2f" % [checks, failures, natural_healing])
	quit(1 if failures else 0)

func _review_animation(host: Control, role: String) -> void:
	var title: String = host.ROLE_TITLES[role]
	for child in host.menu.get_children():
		if child is Button and child.text == title + " · 25 КАДРОВ":
			child.pressed.emit()
			break
	await process_frame
	if not _check(is_instance_valid(host.animation_review) and not host.menu.visible and host.animation_sprites.size() == 2, "review via actual button " + role):
		return
	var frames: SpriteFrames = host.animation_sprites[0].sprite_frames
	var counts := {"idle": 4, "walk": 6, "attack": 6, "hit": 3, "death": 6}
	var signatures := {}
	for name in counts:
		_check(frames.get_frame_count(name) == counts[name] and frames.get_animation_loop(name) == (name in ["idle", "walk"]), role + " clip " + name)
		for index in counts[name]:
			var image := frames.get_frame_texture(name, index).get_image()
			var bounds := image.get_used_rect()
			_check(image.get_size() == Vector2i(96, 96) and bounds.position.x >= 2 and bounds.position.y >= 2 and bounds.end.x <= 94 and bounds.end.y == 93, role + " padded grounded frame " + name)
			var signature := hash(image.get_data())
			_check(not signatures.has(signature), role + " distinct " + name)
			signatures[signature] = true
		host._play_review_animation(name)
		for sprite in host.animation_sprites:
			_check(sprite.sprite_frames == frames and sprite.animation == name and sprite.is_playing(), "actual playback " + name)
	_check(signatures.size() == 25, "25 unique poses")
	for child in host.animation_review.get_children():
		if child is Button and child.text == "К АРЕНАМ":
			child.pressed.emit()
			break
	await process_frame
	_check(host.menu.visible and host.animation_review == null, "real back button")

func _verify_actor(actor: BattleUnit, role: String) -> void:
	_check(actor.visual_role == role and actor.uses_polished_enemy_art and actor.sprite_frames != null, "strict living atlas " + role)
	var sprite: Sprite2D = actor.art_sprite
	var transform := sprite.get_global_transform_with_canvas()
	var sole := transform * Vector2(0, actor.get_animation_sole_y() + sprite.get_rect().position.y)
	var ink: float = sprite.texture.get_image().get_used_rect().size.y * transform.y.length()
	_check(SCREEN_BOOT_BAND.grow(1.0).has_point(sole) and ink >= 90.0 and ink <= 125.0, "native sole and human height " + role)

func _fight(host: Control, state: Node, id: String, expire_clock: bool) -> void:
	seed(713)
	if not _check(host.launch_review(id, 3), "launch " + id):
		return
	await process_frame
	var b: Control = host.battle
	var ordinary: Control = DECK.new()
	ordinary.road_card = b.road_card
	ordinary.road_facts = {}
	var original: EncounterData = ordinary._load_selected_encounter()
	ordinary.free()
	_check(b.encounter.enemy_positions == original.enemy_positions and b.encounter.second_wave_positions == original.second_wave_positions, "same authored formations")
	_check(b.encounter.enemy_unit_paths == original.enemy_unit_paths and b.encounter.second_wave_unit_paths == original.second_wave_unit_paths and b.encounter.enemy_names == original.enemy_names and b.encounter.second_wave_names == original.second_wave_names, "review and ordinary deck share the exact roster")
	_check(b.battle_backdrop.texture == load(ROLES.PILOT_PLATES[id]), "exact accepted arena")
	var scout_card := id != "act2_three_stone_knocks"
	if scout_card:
		_check(b.encounter.enemy_unit_paths == PackedStringArray([DECK.SCOUT, DECK.SHIELD]) and b.encounter.enemy_names[0] == "Дозорный", "exact scout replaces only the target crossbow")
		var scout: BattleUnit = b.objective_actor
		_verify_actor(scout, "road_scout")
		_check(is_equal_approx(scout.max_hp, 53 * state.get_enemy_hp_multiplier()) and scout.minimum_range == 75 and scout.move_speed == 90 and scout._get_attack_style() == "ranged", "scout native data and ranged feedback")
		_check(b.objective_panel.text.contains("ДОЗОРНЫЙ") and b.objective_panel.text.contains("8.0"), "same authored 8 sec clock")
	else:
		_check(b.encounter.enemy_unit_paths == PackedStringArray([DECK.SHIELD]) and b.encounter.second_wave_unit_paths == PackedStringArray([DECK.CROSSBOW, DECK.MEDIC]), "exact medic replaces only the second-wave shield")
		b.hunt_order_button.pressed.emit()
	b.combat_plan_controller.start_planned_battle()
	var deadline := Time.get_ticks_msec() + 30000
	var checked_wave := false
	var expired := false
	var wave_count := -1
	var predicted: BattleUnit
	var first_shots: Array[BattleUnit] = []
	var all_feet_inside := true
	while not b.battle_finished and Time.get_ticks_msec() < deadline:
		if expire_clock and b.combat_live and not expired:
			b.combat_elapsed = float(b.road_card.fight.time) + 0.1
			expired = true
		if b.wave_intermission:
			if not scout_card:
				var plan_ui = b.combat_plan_controller.ui
				_check(plan_ui.board_hint.text.contains("Поддержка") and plan_ui.field_hint.text == plan_ui.board_hint.text, "wave II medic advice in both views")
			elif id == "act2_signal_horn":
				var ui = b.combat_plan_controller.ui
				var roster := "арбалетчик и щитоносец" if expire_clock else "арбалетчик"
				_check(ui.board_hint.text == "Волна II · " + roster and ui.field_hint.text == ui.board_hint.text, "actual horn reserve in both views")
				var outcome := "СИГНАЛ ПОДАН" if expire_clock else "ПЕРЕХВАТ УДАЛСЯ"
				var heroes: Array[BattleUnit] = []
				for ally: BattleUnit in b.units:
					if ally.team == 0 and ally.alive:
						heroes.append(ally)
				_check(heroes.size() >= 2, "two heroes available for redeployment")
				for lead in range(mini(2, heroes.size())):
					for i in heroes.size():
						heroes[i].position = Vector2(440 - 95 * ((i + lead) % heroes.size()), 370)
					predicted = heroes[0 if lead == 0 else heroes.size() - 1]
					b._refresh_wave_briefing()
					b._update_objective()
					_check(b.objective_panel.visible and b.objective_panel.text == outcome + " · Цель арбалетчика — " + predicted.display_name, "signal outcome and aim survive clock refresh")
			b.fight_button.pressed.emit()
		if b.battle_wave_index == 2 and not checked_wave:
			checked_wave = true
			if id == "act2_signal_horn":
				_check(not b.objective_panel.visible, "first-wave clock cleared during reinforcement combat")
			var alive_enemies: Array[BattleUnit] = []
			for actor: BattleUnit in b.units:
				if actor.alive and actor.team == 1:
					alive_enemies.append(actor)
			wave_count = alive_enemies.size()
			if id == "act2_signal_horn":
				var shooter := alive_enemies[0]
				_check(shooter.visual_role == "road_deserter_crossbow" and shooter._find_preferred_enemy() == predicted, "spawn target matches horn prediction")
				shooter.diagnostic_attack.connect(func(_source: BattleUnit, victim: BattleUnit):
					if first_shots.is_empty():
						first_shots.append(victim)
				)
			if not scout_card:
				var medic: BattleUnit = alive_enemies[1]
				_verify_actor(medic, "road_field_medic")
				_check(medic.support_heal_interval == 3.0 and medic.support_heal_radius == 205 and is_equal_approx(medic.support_heal_amount, 18 * state.get_enemy_hp_multiplier()), "native medic resource and party scaling")
				_probe_healing(medic, alive_enemies[0], b)
				medic.diagnostic_heal.connect(_observe_heal)
		await process_frame
		for actor: BattleUnit in b.units:
			if actor.alive and not SCREEN_BOOT_BAND.grow(1.0).has_point(actor.get_global_transform_with_canvas() * Vector2(0, BattleUnit.FLOOR_CONTACT_Y)):
				all_feet_inside = false
	_check(all_feet_inside, "actual ground contacts in arena")
	_check(b.battle_finished, "actual combat resolves " + id)
	if id == "act2_signal_horn":
		_check(first_shots.size() == 1 and first_shots[0] == predicted, "first crossbow shot matches redeployed hero")
		_check(expired == expire_clock and b.objective_recovered != expire_clock, "signal success vs forced clock expiry")
		_check(wave_count == (2 if expire_clock else 1), "actual reserve 1 vs 2")
	elif id == "act2_three_stone_knocks":
		_check(checked_wave and wave_count == 2, "actual two-unit reserve")
	else:
		_check(b.objective_recovered, "watchtower scout intercepted naturally")
	print("ROLE_RESULT ", id, " won=", state.last_battle_won, " intercept=", b.objective_recovered, " reserve=", wave_count, " expired_fixture=", expired)
	if b.battle_finished:
		if state.last_battle_won:
			b.continue_button.pressed.emit()
		else:
			b.last_deal_refuse_button.pressed.emit()
		for frame in 4:
			await process_frame
		_check(host.battle == null and host.menu.visible, "actual result returns")
	if is_instance_valid(host.battle):
		host._return_to_menu()
	await process_frame

func _probe_healing(medic: BattleUnit, ally: BattleUnit, battle: Control) -> void:
	# Controlled ability probe at wave spawn: restore all mutated state before
	# the first combat frame. This is not evidence of natural healing in battle.
	var hero: BattleUnit
	for actor: BattleUnit in battle.units:
		if actor.team == 0 and actor.alive:
			hero = actor
			break
	var pos := ally.position
	var hp := ally.hp
	var cooldown := medic.support_cooldown
	var medic_hp := medic.hp
	var hero_hp := hero.hp
	ally.position = medic.position + Vector2(-60, 0)
	ally.hp = ally.max_hp - medic.support_heal_amount - 5
	medic.hp = medic.max_hp - 5
	hero.hp = hero.max_hp - 5
	medic.support_cooldown = 0.0
	medic._process_support(0.0)
	_check(is_equal_approx(ally.hp, ally.max_hp - 5), "wounded nearby ally receives exact heal")
	_check(is_equal_approx(medic.hp, medic.max_hp - 5) and is_equal_approx(hero.hp, hero.max_hp - 5), "no self or opponent healing")
	medic._process_support(0.1)
	_check(is_equal_approx(ally.hp, ally.max_hp - 5), "cooldown prevents duplicate healing")
	ally.position = medic.position + Vector2(-medic.support_heal_radius - 10, 0)
	medic.support_cooldown = 0.0
	medic._process_support(0.0)
	_check(is_equal_approx(ally.hp, ally.max_hp - 5), "no out-of-radius heal")
	_check(hero._find_hunt_enemy() == medic, "native Hunt prefers living support")
	ally.position = pos
	ally.hp = hp
	ally.health_bar.value = hp
	medic.hp = medic_hp
	medic.health_bar.value = medic_hp
	hero.hp = hero_hp
	hero.health_bar.value = hero_hp
	medic.support_cooldown = cooldown

func _observe_heal(_source: BattleUnit, _recipient: BattleUnit, amount: float) -> void:
	natural_healing += amount
