extends SceneTree
## Shared deck rules through four native review battles at normal game time.
const SCENE := "res://scenes/dev/act2_enemy_roles_batch2.tscn"
const DECK_PATH := "res://scripts/dev/act2_deck_battle.gd"
const ROLES_PATH := "res://scripts/dev/act2_enemy_roles_batch2_battle.gd"
var DECK: Script
var ROLES: Script
const SCREEN_BOOT_BAND := Rect2(130, 442, 1060, 132)
var checks := 0
var failures := 0


func _initialize() -> void:
	call_deferred("_run")

func _check(test: bool, why: String) -> bool:
	checks += 1
	if not test:
		failures += 1
		push_error("ACT2_ROLES_BATCH2: " + why)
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
	for role in ["road_trapper", "road_cleaver", "road_firepot", "road_banner"]:
		await _review_animation(host, role)
	for id in host.card_ids():
		await _fight(host, state, id)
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
	print("ACT2_ROLES_BATCH2: %d checks, %d failures" % [checks, failures])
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

func _fight(host: Control, state: Node, id: String) -> void:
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
	var role: String = {"act2_snare_on_trail": "road_trapper", "act2_sack_under_canvas": "road_cleaver", "act2_burning_hay": "road_firepot", "act2_two_captains_yard": "road_banner"}[id]
	var wave_two := role == "road_firepot"
	var expected := {
		"act2_snare_on_trail": [[DECK.TRAPPER, DECK.SHIELD], []],
		"act2_sack_under_canvas": [[DECK.CLEAVER, DECK.SHIELD], []],
		"act2_burning_hay": [[DECK.SHIELD], [DECK.FIREPOT]],
		"act2_two_captains_yard": [[DECK.SHIELD, DECK.BANNER], [DECK.CROSSBOW, DECK.CROSSBOW]],
	}
	var expected_first := PackedStringArray(expected[id][0])
	var expected_second := PackedStringArray(expected[id][1])
	_check(b.encounter.enemy_positions == original.enemy_positions and b.encounter.second_wave_positions == original.second_wave_positions, "same authored formations")
	_check(b.encounter.enemy_unit_paths == expected_first and b.encounter.second_wave_unit_paths == expected_second and original.enemy_unit_paths == expected_first and original.second_wave_unit_paths == expected_second, "exact ordinary and review slot roster")
	_check(b.battle_backdrop.texture == load(ROLES.PILOT_PLATES[id]), "exact accepted arena")
	var actor: BattleUnit = _find_role(b, role)
	if not wave_two:
		if _check(actor != null, "first wave role " + role):
			_verify_actor(actor, role)
			if role == "road_cleaver":
				_check(actor.attack_interval == 1.95 and actor.splash_radius == 0.0, "slow heavy single-target attack")
	if role == "road_trapper":
		var center: Vector2 = b.trap_marker.position - Vector2(0, BattleUnit.FLOOR_CONTACT_Y)
		_check(center == ROLES.TRAP_CENTER, "rope centered at foot contact")
		for index in [0, 12, 24, 36]:
			var edge: Vector2 = b.trap_marker.polygon[index]
			_check(b._inside_trap(center + edge), "rope cardinal edge included")
			_check(not b._inside_trap(center + edge + edge.normalized()), "one pixel outside rope")
		_check(not b._inside_trap(center + Vector2(55, 22)), "ellipse excludes bounding box corners")
	var snare_seen := false
	var banner_seen := false
	var firepot_seen := false
	var victims := {}
	var strike_victims := {}
	var splash_peak := [0]
	var trap_fixture := false
	var arming_seen := false
	var ready_seen := false
	var hero: BattleUnit
	var banner_ally: BattleUnit
	var original_interval := 0.0
	if role == "road_banner":
		for unit: BattleUnit in b.units:
			if unit.alive and unit.team == 1 and unit != actor:
				banner_ally = unit
				original_interval = unit.attack_interval
				break
		_check(actor.is_support_role(), "native support classification")
		b.hunt_order_button.pressed.emit()
	b.combat_plan_controller.start_planned_battle()
	var deadline := Time.get_ticks_msec() + 30000
	while not b.battle_finished and Time.get_ticks_msec() < deadline:
		if b.wave_intermission:
			if role == "road_banner":
				_check(b.banner_links.is_empty() and b.banner_intervals.is_empty() and is_equal_approx(banner_ally.attack_interval, original_interval), "Yard removes aura before reserve")
				_check(b.role_notice.visible and b.role_notice.text.contains("арбалетчик"), "Yard projects new targets during intermission")
			b.fight_button.pressed.emit()
			if role == "road_banner":
				_check(not b.role_notice.visible, "Yard clears projection when wave two starts")
		if role == "road_trapper" and b.combat_live:
			if not arming_seen and b.combat_elapsed >= 0.5:
				arming_seen = true
				_check(not b.trap_armed and b.role_notice.text.contains("взведётся"), "arming countdown before 1.2s")
			if not ready_seen and b.combat_elapsed >= ROLES.TRAP_ARM_TIME:
				ready_seen = true
				_check(b.trap_armed and b.combat_elapsed < ROLES.TRAP_ARM_TIME + 0.1, "armed on time")
			if b.trap_hits == 0 and b.combat_elapsed >= 2.2 and not trap_fixture:
				for unit: BattleUnit in b.units:
					if unit.alive and unit.team == 0:
						unit.position = ROLES.TRAP_CENTER
						trap_fixture = true
						break
			if is_instance_valid(b.snared) and not snare_seen:
				hero = b.snared
				snare_seen = true
				_check(b.role_notice.text.contains(hero.display_name) and b.role_notice.text.contains("−45%") and b.role_notice.text.contains("1,8"), "named snare impact and duration")
				_check(is_equal_approx(hero.wave_move_speed_multiplier, b.snared_factor * ROLES.TRAP_SLOW), "native single-target slow")
		if role == "road_banner" and not banner_seen and b.banner_intervals.has(banner_ally):
			banner_seen = true
			_check(is_equal_approx(banner_ally.attack_interval, original_interval * ROLES.BANNER_INTERVAL_FACTOR), "exact allied interval factor")
			_check(not b.banner_intervals.has(actor), "banner never buffs self")
		if wave_two and b.battle_wave_index == 2 and not firepot_seen:
			actor = _find_role(b, role)
			if actor != null:
				firepot_seen = true
				_check(not b.role_notice.visible, "no reserve or deployment warning after firepot arrives")
				_verify_actor(actor, role)
				_check(actor.splash_radius == 72 and is_equal_approx(actor.splash_damage_multiplier, 0.55) and actor._get_attack_style() == "ranged", "firepot native ranged splash")
				actor.diagnostic_attack.connect(func(_attacker: BattleUnit, _target: BattleUnit): strike_victims.clear())
				actor.diagnostic_damage.connect(func(_attacker: BattleUnit, victim: BattleUnit, amount: float):
					if amount > 0.0:
						victims[victim.get_instance_id()] = amount
						strike_victims[victim.get_instance_id()] = amount
						splash_peak[0] = maxi(splash_peak[0], strike_victims.size()))
				# Controlled spacing fixture: the native fight and hit logic run as usual.
				var hero_index := 0
				for unit: BattleUnit in b.units:
					if unit.alive and unit.team == 0:
						unit.position = Vector2(620, 375 + hero_index * 24)
						hero_index += 1
		await process_frame
	_check(b.battle_finished, "actual native combat resolves")
	if role == "road_trapper":
		_check(arming_seen and ready_seen, "both trap stages observed")
		_check(snare_seen and b.trap_hits == 1 and b.snared == null and not b.trap_marker.visible, "one trap; expires and cleans up")
		if is_instance_valid(hero):
			_check(is_equal_approx(hero.wave_move_speed_multiplier, b.snared_factor), "original movement restored")
	if role == "road_banner":
		_check(banner_seen and b.banner_intervals.is_empty() and b.banner_links.is_empty(), "aura observed and cleared")
		_check(is_equal_approx(banner_ally.attack_interval, original_interval), "ally interval restored")
	if wave_two:
		_check(firepot_seen, "real second wave")
		_check(splash_peak[0] >= 2, "actual single attack hits multiple clustered heroes")
	print("ROLE_BATCH2_RESULT ", id, " won=", state.last_battle_won, " trap=", b.trap_hits, " trap_fixture=", trap_fixture, " banner_peak=", b.banner_peak, " firepot_victims=", victims.size(), " single_strike_peak=", splash_peak[0])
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

func _find_role(b: Control, role: String) -> BattleUnit:
	for actor: BattleUnit in b.units:
		if actor.alive and actor.team == 1 and actor.visual_role == role:
			return actor
	return null
