extends SceneTree
## Shared deck rules through native review battles at normal game time.
const SCENE := "res://scenes/dev/act2_enemy_diversity.tscn"
const DECK_PATH := "res://scripts/dev/act2_deck_battle.gd"
const ROLES_PATH := "res://scripts/dev/act2_arena_pilot_battle.gd"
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
		push_error("ACT2_DIVERSITY: " + why)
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
	for role in ["road_spearman", "road_cutthroat"]:
		await _review_animation(host, role)
	for id in host.card_ids():
		await _fight(host, state, id)
	await _fight(host, state, "act2_guard_change", 1)
	# Narrow solo and duo probes: no full party-size matrix.
	await _fight(host, state, "act2_broken_signpost", 0, 1)
	await _fight(host, state, "act2_false_pass", 0, 1)
	await _fight(host, state, "act2_night_collectors", 0, 2)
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
	print("ACT2_DIVERSITY: %d checks, %d failures" % [checks, failures])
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

func _fight(host: Control, state: Node, id: String, formation := 0, party_count := 3) -> void:
	seed(713)
	if not _check(host.launch_review(id, party_count, formation), "launch " + id):
		return
	await process_frame
	var b: Control = host.battle
	var expected := {
		"act2_broken_signpost": [[DECK.CROSSBOW, DECK.SPEARMAN], []],
		"act2_night_collectors": [[DECK.CUTTHROAT, DECK.SHIELD], []],
		"act2_water_gate": [[DECK.SPEARMAN], [DECK.CROSSBOW]],
		"act2_convoy_in_ditch": [[DECK.CLEAVER, DECK.SHIELD], []],
		"act2_sealed_granary": [[DECK.SHIELD, DECK.MEDIC, DECK.CROSSBOW], []],
		"act2_guard_change": [[DECK.SHIELD, DECK.CROSSBOW, DECK.BANNER], []],
		"act2_false_pass": [[DECK.CROSSBOW, DECK.CUTTHROAT], []],
	}
	_check(b.encounter.enemy_unit_paths == PackedStringArray(expected[id][0]) and b.encounter.second_wave_unit_paths == PackedStringArray(expected[id][1]), "exact roster")
	_check(b.battle_backdrop.texture == load(ROLES.PILOT_PLATES[id]), "accepted arena")
	_check(is_instance_valid(b.role_notice) and not b.role_notice.text.is_empty(), "counterplay visible before combat")
	var spear := _find_role(b, "road_spearman")
	var cutthroat := _find_role(b, "road_cutthroat")
	var medic := _find_role(b, "road_field_medic")
	var knight := _find_role(b, "knight", 0)
	var ranger := _find_role(b, "ranger", 0)
	var mage := _find_role(b, "mage", 0)
	var max_spear_reach := [0.0]
	if spear != null:
		_verify_actor(spear, "road_spearman")
		_check(spear.attack_range == 96 and spear.minimum_range == 55 and spear._get_attack_style() == "melee", "long native melee range")
		spear.diagnostic_attack.connect(func(attacker: BattleUnit, target: BattleUnit):
			max_spear_reach[0] = maxf(max_spear_reach[0], attacker.global_position.distance_to(target.global_position)))
	if cutthroat != null:
		_verify_actor(cutthroat, "road_cutthroat")
		_check(cutthroat.move_speed == 112 and cutthroat.attack_range == 45, "fast close range")
		# Controlled exact positions; restore before the real fight.
		if ranger != null:
			var old_knight := knight.position
			var old_ranger := ranger.position
			knight.position = cutthroat.position + Vector2(-250, 0)
			ranger.position = cutthroat.position + Vector2(-160, 0)
			if mage != null:
				var old_mage := mage.position
				mage.position = cutthroat.position + Vector2(-200, 0)
				_check(cutthroat._find_preferred_enemy() == ranger, "cutthroat seeks nearest ranged hero")
				mage.position = cutthroat.position + Vector2(-150, 0)
				_check(cutthroat._find_preferred_enemy() == mage, "mage chosen when closer")
				mage.position = old_mage
			else:
				_check(cutthroat._find_preferred_enemy() == ranger, "duo ranged target")
			knight.position = cutthroat.position + Vector2(-101, 0)
			_check(cutthroat._find_preferred_enemy() == ranger, "no interception at 101 px")
			knight.position.x += 1
			if id == "act2_false_pass":
				b._update_pass_notice()
				_check(b.role_notice.text.begins_with("ГОЛОВОРЕЗ → " + knight.display_name), "preview follows interception at 100 px")
			_check(cutthroat._find_preferred_enemy() == knight, "nearby knight intercepts")
			knight.position = old_knight
			ranger.position = old_ranger
		else:
			_check(cutthroat._find_preferred_enemy() == knight, "solo fallback targets knight")
	var heal_total := [0.0]
	if medic != null:
		var shield := _find_role(b, "royal_deserter_shield")
		_check(medic.is_support_role(), "medic is real support")
		var old_hp := shield.hp
		var old_pos := shield.position
		var old_cd := medic.support_cooldown
		shield.position = medic.position + Vector2(-60, 0)
		shield.hp -= 20
		medic.support_cooldown = 0
		medic._process_support(0.0)
		_check(is_equal_approx(shield.hp, old_hp - 2), "native heal on shield (controlled probe)")
		shield.hp = old_hp
		shield.health_bar.value = old_hp
		shield.position = old_pos
		medic.support_cooldown = old_cd
		medic.diagnostic_heal.connect(func(_source: BattleUnit, _recipient: BattleUnit, amount: float): heal_total[0] += amount)
	var ally: BattleUnit
	var original_interval := 0.0
	if id == "act2_guard_change":
		ally = _find_role(b, "road_deserter_crossbow")
		original_interval = ally.attack_interval
		_check(b.encounter.alternate_enemy_positions.size() == 3 and is_instance_valid(b.banner_actor), "both formations and banner exist")
		var shield := _find_role(b, "royal_deserter_shield")
		var old_pos := shield.position
		var base_interval := shield.attack_interval
		var preview: String = b.role_notice.text
		_check(preview.contains(ally.display_name) and not preview.contains(shield.display_name) and b.banner_intervals.is_empty(), "only crossbow in opening preview, no early bonus")
		shield.position = b.banner_actor.position - Vector2(185, 0)
		b._update_banner()
		b._update_banner()
		_check(b.banner_links.size() == 2 and b.role_notice.text.contains(shield.display_name) and b.role_notice.text.contains(ally.display_name), "edge includes both named recipients")
		var notice: Label = b.role_notice
		_check(notice.get_theme_font("font").get_string_size(notice.text, HORIZONTAL_ALIGNMENT_LEFT, -1, notice.get_theme_font_size("font_size")).x <= 750, "two names fit banner line")
		_check(is_equal_approx(shield.attack_interval, base_interval * 0.8), "no stacking on second update")
		shield.position.x -= 1
		b._update_banner()
		_check(not b.banner_links.has(shield) and not b.role_notice.text.contains(shield.display_name) and is_equal_approx(shield.attack_interval, base_interval), "186 px restores interval and clears shield name and link")
		var old_ally_pos := ally.position
		ally.position = b.banner_actor.position - Vector2(220, 0)
		b._update_banner()
		_check(b.banner_intervals.is_empty() and b.role_notice.text.contains("нет союзников"), "no stale beneficiaries when both leave range")
		ally.position = old_ally_pos
		b._clear_banner()
		shield.position = old_pos
		b._guard_banner_notice(true)
		_check(b.role_notice.text == preview and b.banner_links.is_empty() and is_equal_approx(ally.attack_interval, original_interval), "restore pre-combat state")
	if id in ["act2_night_collectors", "act2_convoy_in_ditch"]:
		_check(b.objective_actor.visual_role == "royal_deserter_shield" and int(b.road_card.fight.target) == 1, "original target preserved")
		_check(b.objective_panel.text.contains("11.0" if id == "act2_night_collectors" else "9.0"), "original time unchanged")
		var carrier := "Сборщик" if id == "act2_night_collectors" else "Носильщик"
		_check(b.objective_actor.display_name == carrier and b.objective_panel.text.contains(carrier.to_upper()) and b.encounter.planning_hint.contains(carrier), "carrier identified consistently")
		var ring: Line2D = b._intercept_ring
		_check(ring.visible and ring.get_parent() == b.objective_actor, "deployment marks the actual carrier")
		var count := ring.points.size()
		var limit := float(b.road_card.fight.time)
		b.combat_elapsed = limit / 2.0
		b._update_objective()
		_check(ring.visible and ring.points.size() < count, "carrier countdown follows clock")
		b.combat_elapsed = limit
		b._update_objective()
		_check(not ring.visible and not b.objective_recovered, "expired clock removes ring without credit")
		b.combat_elapsed = 0
		b._update_objective()
		_check(not b.objective_panel.get_global_rect().intersects(b.role_notice.get_global_rect()), "warnings don't overlap")
	b.combat_plan_controller.start_planned_battle()
	var deadline := Time.get_ticks_msec() + 30000
	var ranged_target_seen := false
	var knight_target_seen := false
	var banner_seen := false
	var medic_clock_seen := false
	var wave_two := false
	while not b.battle_finished and Time.get_ticks_msec() < deadline:
		if id == "act2_sealed_granary" and b.combat_live and is_instance_valid(medic) and medic.alive and not medic_clock_seen:
			b._process_role_effects(0.0)
			medic_clock_seen = b.medic_actor == medic and b.role_notice.text.contains(b._objective_seconds(medic.support_cooldown) + " сек.")
		if is_instance_valid(cutthroat) and cutthroat.alive and is_instance_valid(cutthroat.target):
			if cutthroat.target.visual_role in ["ranger", "mage"]:
				ranged_target_seen = true
			elif cutthroat.target.visual_role == "knight":
				knight_target_seen = true
		if is_instance_valid(ally) and b.banner_intervals.has(ally) and not banner_seen:
			banner_seen = true
			_check(is_equal_approx(ally.attack_interval, original_interval * 0.8), "banner speeds ranged ally")
		if b.wave_intermission:
			b.fight_button.pressed.emit()
		if b.battle_wave_index == 2:
			wave_two = true
		await process_frame
	_check(b.battle_finished, "real fight resolves")
	if id == "act2_sealed_granary":
		_check(medic_clock_seen and b.encounter.planning_hint.contains("Поддержка"), "live granary cooldown and targeting advice")
		if state.last_battle_won:
			_check(b.role_notice.text.contains("ЛЕКАРЬ ПАЛ"), "medic countdown stops on death")
	if spear != null:
		_check(max_spear_reach[0] > 75.0, "native spear strike beyond usual melee range")
	if cutthroat != null:
		_check(ranged_target_seen if party_count > 1 else knight_target_seen, "native cutthroat selects valid role")
	if id == "act2_guard_change":
		_check(banner_seen and b.banner_intervals.is_empty() and is_equal_approx(ally.attack_interval, original_interval), "banner applied and removed")
	if id == "act2_water_gate":
		_check(wave_two, "unchanged second wave")
	print("ACT2_DIVERSITY_RESULT ", id, " party=", party_count, " formation=", formation, " won=", state.last_battle_won, " reach=", max_spear_reach[0], " backline=", ranged_target_seen, " heal=", heal_total[0], " banner=", banner_seen)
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

func _find_role(b: Control, role: String, team := 1) -> BattleUnit:
	for actor: BattleUnit in b.units:
		if actor.alive and actor.team == team and actor.visual_role == role:
			return actor
	return null
