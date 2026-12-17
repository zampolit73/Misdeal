extends SceneTree
## Real native scene fixture; no claim of native window visual approval.

const SCENES := ["res://scenes/dev/act2_arena_pilot.tscn", "res://scenes/dev/act2_arena_mills_pilot.tscn", "res://scenes/dev/act2_arena_red_sails_pilot.tscn", "res://scenes/dev/act2_arena_stone_road_pilot.tscn", "res://scenes/dev/act2_arena_free_fair_pilot.tscn", "res://scenes/dev/act2_arena_city_pilot.tscn", "res://scenes/dev/act2_arena_gart_pilot.tscn"]
const PILOT := "res://scripts/dev/act2_arena_pilot_battle.gd"
const DECK := "res://scripts/dev/act2_deck_battle.gd"
# Authored at the native 1280×720 Battle canvas, not UnitsLayer-local origins.
const SCREEN_BOOT_BAND := Rect2(130, 442, 1060, 132)
var checks := 0
var failures := 0

func _initialize() -> void:
	call_deferred("_run")

func _check(test: bool, why: String) -> bool:
	checks += 1
	if not test:
		failures += 1
		push_error("ACT2_ARENA_PILOT: " + why)
	return test

func _run() -> void:
	var state := root.get_node("RunState")
	var prior_ids: Array = state.ACT1_CARD_IDS.duplicate()
	var pilot := load(PILOT) as Script
	var deck := load(DECK) as Script
	Engine.time_scale = 4.0
	var scenes := [SCENES.back()] if "--gart-only" in OS.get_cmdline_user_args() else SCENES
	for scene in scenes:
		# Balance fixtures must use normal game time; accelerated combat changes
		# hit-stop/attack feedback timing. Fixed-fps CLI can speed wall time only.
		Engine.time_scale = 1.0 if scene.ends_with("act2_arena_gart_pilot.tscn") else 4.0
		var host := (load(scene) as PackedScene).instantiate()
		root.add_child(host)
		await process_frame
		await _review(host, pilot, deck, state)
		host.queue_free()
		await process_frame
	_check(prior_ids == state.ACT1_CARD_IDS and state.cards_resolved == 0 and not state.has_active_card(), "Act I unchanged")
	Engine.time_scale = 1.0
	# Fixed-fps may finish simulation faster than the real audio mixer.
	for child in root.find_children("*", "AudioStreamPlayer", true, false):
		var player := child as AudioStreamPlayer
		player.stop()
		player.stream = null
	var audio_settle_until := Time.get_ticks_msec() + 500
	while Time.get_ticks_msec() < audio_settle_until:
		await process_frame
	print("ACT2_ARENA_PILOT: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)

func _review(host: Control, pilot: Script, deck: Script, state: Node) -> void:
	if host.review_batch == 7:
		await _verify_animation_review(host, pilot, deck)
	for id in host.card_ids():
		var configs := [Vector3i(1, 0, 0), Vector3i(2, 0, 0), Vector3i(3, 0, 0)]
		if id == "act2_guard_change":
			configs.append_array([Vector3i(1, 1, 0), Vector3i(2, 1, 0), Vector3i(3, 1, 0)])
		if id == "act2_signal_horn":
			# Extra trio fixture: expire only the objective clock once combat is
			# live. The authored units still fight and the full reserve arrives.
			configs.append(Vector3i(3, 0, 1))
		if id == "act2_gart_xiii":
			configs.append_array([Vector3i(1, 0, 2), Vector3i(2, 0, 2), Vector3i(3, 0, 2), Vector3i(3, 0, 3)])
		for config in configs:
			var count: int = config.x
			var variant: int = config.y
			var expired_fixture: bool = config.z == 1
			var deserters_left: bool = config.z == 2
			var spread_fixture: bool = config.z == 3
			if id == "act2_gart_xiii":
				seed(713)
			if not _check(host.launch_review(id, count, variant, deserters_left), "launch " + id):
				continue
			await process_frame
			var b: Control = host.battle
			var card: Dictionary = b.road_card
			var legacy: Control = deck.new()
			legacy.road_card = card
			legacy.road_facts = b.road_facts.duplicate()
			var original: EncounterData = legacy._load_selected_encounter()
			legacy.free()
			var expected_wave_paths := original.second_wave_unit_paths.duplicate()
			if id == "act2_gart_xiii":
				_check(original.second_wave_names[0] == "Гарт" and expected_wave_paths[0] == deck.GART_UNIT, "ordinary deck and pilot share the same Gart resource")
			var exact := load(pilot.PILOT_PLATES[id]) as Texture2D
			_check(exact != null and exact.get_size() == Vector2(1280, 720), "asset size")
			_check(b.battle_backdrop.texture == exact, "exact backdrop loaded")
			_check(b.encounter.encounter_id == id, "encounter identity")
			_check(b.encounter.enemy_unit_paths == original.enemy_unit_paths and b.encounter.enemy_positions == original.enemy_positions and b.encounter.enemy_names == original.enemy_names, "same source formation and roster")
			_check(b.encounter.second_wave_unit_paths == expected_wave_paths and b.encounter.second_wave_positions == original.second_wave_positions and b.encounter.second_wave_names == original.second_wave_names, "same wave")
			_check(b.units.size() == count + original.enemy_unit_paths.size(), "complete roster")
			if id == "act2_gart_xiii":
				_check(card == host.RUN.BOSS and b.road_facts.has("deserters_left") == deserters_left, "exact XIII and route facts")
				_check(b.encounter.enemy_names == PackedStringArray(["Щитоносец", "Арбалетчик"]), "shield and crossbow first")
				var expected_names := PackedStringArray(["Гарт"] if deserters_left else ["Гарт", "Арбалетчик"])
				_check(b.encounter.second_wave_names == expected_names, "Gart and optional escort second")
			_check(b.encounter.alternate_enemy_positions == original.alternate_enemy_positions and b.enemy_formation_variant == variant, "authored formation variant")
			if id == "act2_guard_change":
				_check(b.encounter.get_formation_count() == 2 and b.encounter.get_enemy_positions_for_formation(0) != b.encounter.get_enemy_positions_for_formation(1), "both guard formations distinct")
			var floor: Rect2 = pilot.PILOT_FLOOR
			_check(b._get_combat_bounds() == floor, "continuous floor")
			var units_to_canvas: Transform2D = b.units_layer.get_global_transform_with_canvas()
			var contact_offset := Vector2(0, BattleUnit.FLOOR_CONTACT_Y)
			var boot_band := Rect2(units_to_canvas * (floor.position + contact_offset), units_to_canvas.basis_xform(floor.size))
			_check(boot_band.is_equal_approx(SCREEN_BOOT_BAND), "same native screen boot band")
			_check(b._get_placement_regions() == [b.PLAYER_PLACEMENT_BOUNDS.intersection(floor)], "same native deployment")
			_check(deck.APPROVED_ARENAS.has(id) and deck.APPROVED_ARENAS[id].plate == pilot.PILOT_PLATES[id], "all accepted backgrounds route to full deck")
			for region in b._get_placement_regions():
				_check(floor.encloses(region), "placement on floor")
			var enemies: Array[BattleUnit] = []
			for actor in b.units:
				_check(floor.has_point(actor.position), "spawn origin in floor: " + actor.visual_role)
				var boot: Vector2 = actor.get_global_transform_with_canvas() * contact_offset
				var sprite: Sprite2D = actor.art_sprite
				var sprite_transform := sprite.get_global_transform_with_canvas()
				var sprite_sole := sprite_transform * Vector2(0, actor.get_animation_sole_y() + sprite.get_rect().position.y)
				_check(SCREEN_BOOT_BAND.grow(1.0).has_point(sprite_sole), "visible spawn soles on painted floor")
				_check(absf(sprite_sole.y - boot.y) <= 1.0, "sprite sole contact matches actor contact")
				var ink_height: float = sprite.texture.get_image().get_used_rect().size.y * sprite_transform.y.length()
				_check(ink_height >= 90.0 and ink_height <= 125.0, "preserve native human sprite height")
				if actor.team == 1:
					enemies.append(actor)
					_check(actor.uses_polished_enemy_art, "existing human atlas")
			if id == "act2_guard_change":
				var expected := original.get_enemy_positions_for_formation(variant)
				for i in enemies.size():
					var projected: Vector2 = b._project_spawn_on_floor(expected[i])
					_check(enemies[i].position.is_equal_approx(projected), "guard native formation placement")
			if card.fight.has("target"):
				_check(b.objective_actor == enemies[int(card.fight.target)], "unchanged objective actor")
				_check(b.objective_panel.text.contains("%.1f" % float(card.fight.time)), "authored objective duration unchanged")
			else:
				_check(b.objective_actor == null, "no new objective")
			_check(state.cards_resolved == 0 and not state.has_active_card() and host._safe(), "no campaign progression")
			if count == 3 or id == "act2_gart_xiii":
				b.combat_plan_controller.start_planned_battle()
				var deadline := Time.get_ticks_msec() + (60000 if id == "act2_gart_xiii" else 30000)
				var wave_seen := false
				var wave_spawn_count := -1
				var clock_expired := false
				var gart_actor: BattleUnit
				var wave_one_hp := 0.0
				var gart_arrival_seen := false
				var all_feet_inside := true
				while not b.battle_finished and Time.get_ticks_msec() < deadline:
					if expired_fixture and b.combat_live and not clock_expired:
						b.combat_elapsed = float(card.fight.time) + 0.1
						clock_expired = true
					if b.wave_intermission:
						if not wave_seen:
							if id == "act2_gart_xiii":
								var ui = b.combat_plan_controller.ui
								_check(ui.board_hint.text.contains("топор") and ui.field_hint.text == ui.board_hint.text, "axe warning in both views")
							wave_one_hp = _party_hp(b)
							if spread_fixture:
								b.formation_order_button.pressed.emit()
								var positions := {"knight": Vector2(510, 365), "ranger": Vector2(410, 406), "mage": Vector2(360, 334)}
								for hero: BattleUnit in b.units:
									if hero.team == 0 and hero.alive and positions.has(hero.visual_role):
										hero.position = hero._clamp_to_placement_regions(positions[hero.visual_role])
										hero.z_index = int(hero.position.y)
						wave_seen = true
						b.fight_button.pressed.emit()
					if b.battle_wave_index == 2 and wave_spawn_count < 0:
						wave_spawn_count = 0
						for actor in b.units:
							if actor.alive and actor.team == 1:
								wave_spawn_count += 1
								if id == "act2_gart_xiii" and actor.display_name == "Гарт":
									gart_arrival_seen = true
									gart_actor = actor
									_check(is_equal_approx(actor.max_hp, 340.0 * state.get_enemy_hp_multiplier()) and is_equal_approx(actor.damage, 22.0 * state.get_enemy_damage_multiplier()), "Gart uses authored stats and existing party scaling")
									_check(is_equal_approx(actor.splash_radius, 72.0) and is_equal_approx(actor.splash_damage_multiplier, 0.45) and actor.has_enrage_phase and not actor.is_boss, "wide axe and human-sized opt-in phase")
									_check(floor.has_point(actor.position), "Gart arrives on safe floor")
									_check(actor.visual_role == "gart" and actor.uses_polished_enemy_art and actor.sprite_frames != null, "unique living Gart atlas")
									_check(is_equal_approx(actor.attack_interval, 1.0) and is_equal_approx(actor.attack_range, 60.0) and is_equal_approx(actor.move_speed, 78.0) and is_equal_approx(actor.body_radius, 24.0), "Gart quicker movement and reach but unchanged collision size")
									var sprite: Sprite2D = actor.art_sprite
									var sole := sprite.get_global_transform_with_canvas() * Vector2(0, actor.get_animation_sole_y() + sprite.get_rect().position.y)
									_check(SCREEN_BOOT_BAND.grow(1.0).has_point(sole), "Gart visible boots on floor")
									var ink: float = sprite.texture.get_image().get_used_rect().size.y * sprite.get_global_transform_with_canvas().y.length()
									_check(ink >= 90.0 and ink <= 125.0, "Gart native human height")
					await process_frame
					for actor in b.units:
						if actor.alive and not SCREEN_BOOT_BAND.grow(1.0).has_point(actor.get_global_transform_with_canvas() * contact_offset):
							all_feet_inside = false
				_check(all_feet_inside, "live actor ground contacts remain in screen boot band throughout combat")
				if original.has_second_wave():
					_check(wave_seen and b.battle_wave_index == 2, "actual intermission and second wave")
					var expected_wave := expected_wave_paths
					if card.fight.get("quiet_wave", false) and b.objective_recovered:
						expected_wave = expected_wave.slice(0, 1)
					_check(b.encounter.second_wave_unit_paths == expected_wave and wave_spawn_count == expected_wave.size(), "authored reserve size and actual arrivals")
					if id == "act2_gart_xiii":
						_check(gart_arrival_seen and wave_spawn_count == (1 if deserters_left else 2), "actual Gart arrival and escort branch")
					if is_instance_valid(gart_actor):
						_check(gart_actor.enraged and is_equal_approx(gart_actor.damage, 22.0 * state.get_enemy_damage_multiplier() * 1.25) and is_equal_approx(gart_actor.attack_interval, 0.82), "Gart enrages once in actual battle")
						_check(not b.boss_reinforcements_spawned, "no Bone Warden phase reinforcements")
						_check(wave_one_hp > _party_hp(b), "Gart inflicts actual party attrition")
						if spread_fixture:
							_check(state.last_battle_won and b.tactical_order == "formation", "spread formation can beat escorted Gart")
						print("GART_BALANCE count=", count, " deserters_left=", deserters_left, " spread=", spread_fixture, " before_wave2=", wave_one_hp, " after=", _party_hp(b), " won=", state.last_battle_won)
					if id == "act2_signal_horn":
						_check(b.objective_recovered != expired_fixture, "signal intercept and expired-clock branch")
						_check(not expired_fixture or clock_expired, "deadline-expiry fixture activated")
				_check(b.battle_finished, "real battle resolves: " + id)
				if b.battle_finished:
					print("PILOT_REAL_RESULT ", id, " formation=", variant, " won=", state.last_battle_won, " objective=", b.objective_recovered, " reserve=", wave_spawn_count, " expired_fixture=", expired_fixture, " deserters_left=", deserters_left)
					if state.last_battle_won:
						b.continue_button.pressed.emit()
					else:
						b.last_deal_refuse_button.pressed.emit()
					for frame in 4:
						await process_frame
					_check(host.battle == null and host.menu.visible, "result returns to selector")
			if is_instance_valid(host.battle):
				host._return_to_menu()
			await process_frame
	_check(host._safe(), "persistent paths remain empty")


func _verify_animation_review(host: Control, pilot: Script, deck: Script) -> void:
	var original := load(deck.SHIELD) as UnitData
	var candidate := load(pilot.GART_UNIT) as UnitData
	_check(candidate.max_hp == 340.0 and candidate.damage == 22.0 and candidate.has_enrage_phase and candidate.enrage_threshold == 0.5, "authored human commander balance")
	for key in ["body_radius", "separation_padding", "separation_strength", "visual_scale", "is_boss", "show_enemy_name"]:
		_check(original.get(key) == candidate.get(key), "unchanged human scale/collision " + key)
	for child in host.menu.get_children():
		if child is Button and child.text.begins_with("АНИМАЦИИ ГАРТА"):
			child.pressed.emit()
			break
	await process_frame
	if not _check(is_instance_valid(host.animation_review) and not host.menu.visible and host.animation_sprites.size() == 2, "animation review opens from actual button"):
		return
	var frames: SpriteFrames = host.animation_sprites[0].sprite_frames
	var counts := {"idle": 4, "walk": 6, "attack": 6, "hit": 3, "death": 6}
	var signatures: Dictionary = {}
	for name in counts:
		_check(frames.get_frame_count(name) == counts[name], "exact " + name + " pose count")
		_check(frames.get_animation_loop(name) == (name in ["idle", "walk"]), "correct loop " + name)
		for index in counts[name]:
			var image := frames.get_frame_texture(name, index).get_image()
			var bounds := image.get_used_rect()
			_check(image.get_size() == Vector2i(96, 96) and bounds.position.x >= 2 and bounds.position.y >= 2 and bounds.end.x <= 94 and bounds.end.y == 93, "padded common ground contact " + name)
			var fingerprint := hash(image.get_data())
			_check(not signatures.has(fingerprint), "distinct frame " + name)
			signatures[fingerprint] = true
		host._play_review_animation(name)
		for sprite in host.animation_sprites:
			_check(sprite.sprite_frames == frames and sprite.animation == name and sprite.is_playing(), "actual animation playback " + name)
	_check(signatures.size() == 25, "all 25 genuinely different cells")
	_check(not host.launch_review("act2_gart_xiii", 3), "no battle launched over animation review")
	for child in host.animation_review.get_children():
		if child is Button and child.text == "К АРЕНЕ XIII":
			child.pressed.emit()
			break
	await process_frame
	_check(host.menu.visible and host.animation_review == null and host.animation_sprites.is_empty(), "animation review returns through actual back button")


func _party_hp(battle: Control) -> float:
	var total := 0.0
	for hero: BattleUnit in battle.units:
		if hero.team == 0 and hero.alive:
			total += hero.hp
	return total
