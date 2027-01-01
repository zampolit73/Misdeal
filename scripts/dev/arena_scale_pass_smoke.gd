extends SceneTree
## Production Battle instances, not stand-ins. No player-slot writes.
const PATCH := "res://assets/pixel/battle/arenas/act2_southern_road/convoy_in_ditch_road_v2.webp"
const ORIGINAL := "res://assets/pixel/battle/arenas/act2_southern_road/convoy_in_ditch.webp"
var checks := 0
var failures: Array[String] = []
var state: Node
var scene: PackedScene


func _initialize() -> void:
	call_deferred("_run")


func _check(value: bool, label: String) -> void:
	checks += 1
	if not value:
		failures.append(label)
		push_error(label)


func _party(encounter_path: String) -> void:
	state.reset_run()
	state.choose_protagonist("knight")
	state.recruit_companion("ranger", "Arena scale QA")
	state.recruit_companion("mage", "Arena scale QA")
	state.select_encounter(encounter_path)


func _battle(id: String, formation: int = 0) -> Control:
	_party("res://resources/encounters/%s.tres" % id)
	state.combat_formation_by_card[id] = formation
	var result := scene.instantiate() as Control
	result.set("isolated_encounter_review", true)
	root.add_child(result)
	return result


func _release(battle: Control) -> void:
	battle.queue_free()
	await process_frame
	await process_frame


func _check_grave_bell(formation: int) -> void:
	var battle := _battle("grave_bell", formation)
	await process_frame
	var view: TextureRect = battle.battle_backdrop
	var swing: Node2D = view.grave_bell
	_check(battle.enemy_formation_variant == formation and is_instance_valid(swing), "Belfry formation %d" % formation)
	if not is_instance_valid(swing):
		await _release(battle)
		return
	_check(view.material == null and view.living_profile_id.is_empty(), "No shared graveyard mask")
	var old: Image = view.runtime_textures[view.GRAVE_BELL_ORIGINAL].get_image()
	var plate := view.texture.get_image()
	var chapel_and_moon := Rect2i(0, 0, 940, 308)
	_check(plate.get_region(chapel_and_moon).get_data() == old.get_region(chapel_and_moon).get_data(), "Original chapel, cemetery and moon remain intact")
	_check(plate.get_region(Rect2i(418, 390, 438, 131)).get_data() != old.get_region(Rect2i(418, 390, 438, 131)).get_data(), "The new stone replaces the center emblem")
	_check((swing.position / swing.scale).is_equal_approx(Vector2(1034, 55)), "Bell remains on its old iron mount")
	_check(not swing.struck and not swing.is_processing(), "Bell rests in preparation")
	var keeper: BattleUnit
	for unit: BattleUnit in battle.units:
		if unit.visual_role == "grave_bellkeeper":
			keeper = unit
	_check(is_instance_valid(keeper), "Grave Bell keeper present")
	if is_instance_valid(keeper):
		keeper.diagnostic_heal.emit(keeper, null, 0.0)
		_check(not swing.struck, "No bell on zero healing")
		keeper.diagnostic_heal.emit(keeper, null, 12.0)
		_check(swing.struck and swing.is_processing(), "First effective heal starts motion")
		await process_frame
		await process_frame
		var age: float = swing.age
		keeper.diagnostic_heal.emit(keeper, null, 8.0)
		_check(age > 0.0 and swing.age == age, "Another recipient cannot reset the swing")
		view.set_living_paused(true)
		await process_frame
		_check(not swing.is_processing() and swing.age == age, "Bell freezes with arena pause")
		view.set_living_paused(false)
		_check(swing.is_processing(), "Swing resumes")
		view.set_living_enabled(false)
		_check(not swing.is_processing() and swing.visible, "Static mode retains the casting")
		view.set_living_enabled(true)
		if formation == 1:
			swing._process(swing.SETTLE)
			keeper.diagnostic_heal.emit(keeper, null, 6.0)
			_check(is_equal_approx(swing.age, swing.SETTLE) and not swing.is_processing(), "Settled bell stays at rest on later heals")
		view.finish_living_arena()
		_check(not swing.is_processing(), "Result stops the bell")
	var preview := preload("res://scripts/dev/grave_bell_arena_art_preview.gd").new()
	battle.add_child(preview)
	_check(preview.setup(battle,"a") and view.grave_bell == null, "Shared cemetery has no suspended bell")
	_check(preview.set_variant("b") and view.grave_bell != null, "Preview B reinstates the bell")
	_check(preview.set_variant("c") and view.grave_bell == null, "No bell over preview C")
	view.set_arena_id("graveyard", "graveyard_ambush")
	_check(view.grave_bell == null, "Ambush stays separate")
	await _release(battle)


func _check_last_bell(formation: int) -> void:
	var battle := _battle("last_bell", formation)
	await process_frame
	var view: TextureRect = battle.battle_backdrop
	var tower: Node2D = view.last_tower
	var keepers: Array[BattleUnit] = []
	for actor: BattleUnit in battle.units:
		if actor.visual_role == "grave_bellkeeper":
			keepers.append(actor)
	_check(is_instance_valid(tower) and keepers.size() == 2, "Two keepers under the Last Bell")
	if not is_instance_valid(tower) or keepers.size() != 2:
		await _release(battle)
		return
	var first := keepers[0]
	var second := keepers[1]
	var x0 := first.position.x
	var x1 := second.position.x
	var a: Vector2 = battle._caption_shift(first)
	var b: Vector2 = battle._caption_shift(second)
	_check(is_equal_approx(x0,1040.0 if formation == 0 else 1030.0), "Back caster stays on authored x")
	_check(is_equal_approx(x1,1040.0 if formation == 0 else 1110.0), "Front caster stays on authored x")
	_check(x1 + b.x - x0 - a.x >= 140.0 if formation == 0 else (a == b and a == Vector2.ZERO), "Only aligned keepers split visually")
	battle.combat_elapsed = 1.5
	battle._project_bellkeepers()
	_check(battle._caption_shift(first) == Vector2.ZERO and battle._caption_shift(second) == Vector2.ZERO, "Combat returns to live hit positions")
	_check(first.position.x == x0 and second.position.x == x1, "Presentation never moves bodies")
	first.diagnostic_heal.emit(first,second,0.0)
	_check(tower.age < 0.0, "No motion on empty heal")
	first.diagnostic_heal.emit(first,second,8.0)
	tower._process(0.22)
	second.diagnostic_heal.emit(second,first,6.0)
	_check(is_equal_approx(tower.age,0.22) and tower.flight > 0.0, "Simultaneous heals give one response")
	view.set_living_paused(true)
	_check(not tower.is_processing() and tower.visible, "Last Bell pause")
	view.set_living_paused(false)
	tower._process(6.0)
	second.diagnostic_heal.emit(second,first,7.0)
	_check(tower.age == 0.0 and tower.flight < 0.0, "Both keepers ring, flock leaves once")
	view.set_living_enabled(false)
	first.diagnostic_heal.emit(first,second,8.0)
	_check(not tower.visible and tower.age < 0.0, "Disabled tower ignores heals")
	view.set_living_enabled(true)
	view.finish_living_arena()
	second.diagnostic_heal.emit(second,first,8.0)
	_check(not tower.is_processing() and tower.age < 0.0, "Results suppress a late strike")
	view.set_arena_id("graveyard","grave_bell")
	_check(not is_instance_valid(tower) and view.last_tower == null, "Separate cemetery bell restored")
	await _release(battle)


func _check_crypt_seal() -> void:
	var battle := _battle("crypt_guard")
	await process_frame
	var view: TextureRect = battle.battle_backdrop
	var seal := view.material as ShaderMaterial
	var guard: BattleUnit
	var thralls: Array[BattleUnit] = []
	for actor: BattleUnit in battle.units:
		if actor.team == 1 and actor.visual_role == "crypt_guard":
			guard = actor
		if actor.team == 1 and actor.visual_role == "bone_thrall":
			thralls.append(actor)
	var shader := preload("res://shaders/crypt_seal.gdshader")
	_check(seal != null and seal.shader == shader, "Guard owns the V4 gate anchors")
	_check(is_instance_valid(guard) and thralls.size() == 2, "Guard and both thralls present")
	if seal == null or seal.shader != shader or not is_instance_valid(guard) or thralls.size() != 2:
		await _release(battle)
		return
	var target: BattleUnit = battle.units[0]
	view.advance_living(0.5)
	view.cue_living_reaction(&"start")
	for thrall in thralls:
		thrall.diagnostic_attack.emit(thrall, target)
	_check(seal.get_shader_parameter("strike_at") < 0.0, "Start and thrall attacks leave the seal asleep")
	guard.diagnostic_attack.emit(guard, target)
	var strike: float = view.living_elapsed
	_check(is_equal_approx(seal.get_shader_parameter("strike_at"), strike), "Guard contact wakes the skull")
	view.advance_living(0.17)
	view.set_living_paused(true)
	var frozen: float = view.living_elapsed
	view.advance_living(2.0)
	guard.diagnostic_attack.emit(guard, target)
	_check(frozen == view.living_elapsed and is_equal_approx(seal.get_shader_parameter("strike_at"), strike), "Pause holds the recoil")
	view.set_living_paused(false)
	view.advance_living(1.25)
	guard.diagnostic_attack.emit(guard, target)
	_check(seal.get_shader_parameter("strike_at") > frozen, "Next guard contact starts a new recoil")
	view.set_living_enabled(false)
	guard.diagnostic_attack.emit(guard, target)
	_check(view.material == null and not view.is_processing(), "Motion off shows the approved V4 artwork")
	view.set_living_enabled(true)
	_check(view.material == seal and seal.get_shader_parameter("strike_at") < 0.0, "No delayed pulse when motion resumes")
	view.finish_living_arena(false)
	frozen = view.living_elapsed
	view.advance_living(1.0)
	guard.diagnostic_attack.emit(guard, target)
	_check(view.living_elapsed == frozen and seal.get_shader_parameter("strike_at") < 0.0, "Result freezes the gate")
	for other in ["bone_patrol", "defiled_laboratory", ""]:
		view.set_arena_id("crypt", other)
		var adjacent := view.material as ShaderMaterial
		_check(adjacent == null or adjacent.shader != shader, "Seal confined to Guard, checked " + other)
	view.set_arena_id("crypt", "crypt_guard")
	var fresh := view.material as ShaderMaterial
	_check(fresh != null and fresh != seal and fresh.get_shader_parameter("strike_at") < 0.0, "Reload starts with a dormant seal")
	await _release(battle)


func _check_patrol_watch(plate: TextureRect) -> void:
	var watch := plate.material as ShaderMaterial
	var shader := preload("res://shaders/patrol_watch.gdshader")
	_check(watch != null and watch.shader == shader, "Patrol uses the gallery watch instead of the crypt mask")
	if watch == null or watch.shader != shader:
		return
	_check(watch.get_shader_parameter("source_plate") == plate.texture, "Watch samples the campaign art")
	plate.advance_living(1.5)
	plate.cue_living_reaction(&"wave")
	plate.set_living_paused(true)
	plate.cue_living_reaction(&"start")
	plate.set_living_paused(false)
	plate.set_living_enabled(false)
	plate.cue_living_reaction(&"start")
	_check(plate.material == null and not plate.is_processing(), "Motion off restores the unlit V3 gallery")
	_check(watch.get_shader_parameter("signal_start") == -1.0, "No early signal or disabled replay")
	plate.set_living_enabled(true)
	plate.cue_living_reaction(&"start")
	var first: float = plate.living_elapsed
	plate.advance_living(0.66)
	plate.cue_living_reaction(&"start")
	_check(watch.get_shader_parameter("signal_start") == first, "Signal relays only once")
	plate.set_living_paused(true)
	var frozen: float = plate.living_elapsed
	plate.advance_living(3.0)
	_check(plate.material == watch and plate.living_elapsed == frozen, "Pause holds the signal in place")
	plate.set_living_paused(false)
	plate.advance_living(2.0)
	_check(plate.living_elapsed > frozen, "Relay resumes from pause")
	plate.finish_living_arena(true)
	frozen = plate.living_elapsed
	plate.advance_living(2.0)
	_check(plate.living_elapsed == frozen and not plate.is_processing(), "No movement behind the result")
	for other in ["crypt_guard", "defiled_laboratory", ""]:
		plate.set_arena_id("crypt", other)
		var adjacent := plate.material as ShaderMaterial
		_check(adjacent == null or adjacent.shader != shader, "No Patrol watch on crypt variant " + other)
	plate.set_arena_id("crypt", "bone_patrol")
	var fresh := plate.material as ShaderMaterial
	_check(fresh != null and fresh != watch and fresh.get_shader_parameter("signal_start") == -1.0, "Fresh watch on reload")


func _check_ambush_roost() -> void:
	var battle := _battle("graveyard_ambush")
	await process_frame
	var view: TextureRect = battle.battle_backdrop
	var roost: Node2D = view.ambush_roost
	var archer: BattleUnit
	for actor: BattleUnit in battle.units:
		if actor.team == 1 and actor.visual_role == "bone_archer":
			archer = actor
	_check(is_instance_valid(roost) and is_instance_valid(archer), "Ambush owns the roost and archer")
	if not is_instance_valid(roost) or not is_instance_valid(archer):
		await _release(battle)
		return
	view.cue_living_reaction(&"start")
	view.advance_living(3.0)
	_check(not roost.startled and roost.flight < 0.0, "Planning and the lantern cue leave ravens perched")
	archer.diagnostic_attack.emit(archer, battle.units[0])
	view.advance_living(0.38)
	archer.diagnostic_attack.emit(archer, battle.units[0])
	_check(roost.startled and is_equal_approx(roost.flight, 0.38), "Only the first enemy arrow launches ravens")
	view.set_living_paused(true)
	var clock: float = roost.elapsed
	view.advance_living(1.0)
	_check(roost.elapsed == clock and is_equal_approx(roost.flight, 0.38), "Pause freezes flight and gate")
	view.set_living_paused(false)
	view.advance_living(6.0)
	_check(is_equal_approx(roost.flight, roost.FINISH), "First bird lands at chapel")
	view.set_living_enabled(false)
	_check(not roost.visible and view.material == null, "Unmodified static cemetery")
	view.set_living_enabled(true)
	_check(roost.visible and is_equal_approx(roost.flight, roost.FINISH), "Enabling motion does not replay flight")
	view.finish_living_arena(true)
	clock = roost.elapsed
	view.advance_living(1.0)
	_check(roost.elapsed == clock, "Result freezes cemetery")
	for id in ["grave_bell", "bone_shepherd", "funeral_procession", ""]:
		view.set_arena_id("graveyard", id)
		_check(view.ambush_roost == null and not is_instance_valid(roost), "No ambush birds on cemetery variant " + id)
	view.set_arena_id("graveyard", "graveyard_ambush")
	_check(view.ambush_roost != null and not view.ambush_roost.startled, "Reload restores both perches")
	await _release(battle)


func _check_ossuary_echo(formation: int) -> void:
	var battle := _battle("ossuary_gate", formation)
	await process_frame
	var view: TextureRect = battle.battle_backdrop
	var vigil: Node2D = view.ossuary_vigil
	var bell: BattleUnit
	for actor: BattleUnit in battle.units:
		if actor.team == 1 and actor.visual_role == "grave_bellkeeper":
			bell = actor
	_check(battle.enemy_formation_variant == formation and is_instance_valid(vigil) and is_instance_valid(bell), "Gate choir and keeper")
	if not is_instance_valid(vigil) or not is_instance_valid(bell):
		await _release(battle)
		return
	view.cue_living_reaction(&"start")
	view.advance_living(1.2)
	bell.diagnostic_heal.emit(bell, null, 0.0)
	_check(vigil.age < 0.0, "Start and zero heal keep sockets dark")
	bell.diagnostic_heal.emit(bell, null, 7.0)
	view.advance_living(0.42)
	bell.diagnostic_heal.emit(bell, null, 4.0)
	_check(is_equal_approx(vigil.age, 0.42), "A group heal rings once")
	view.set_living_paused(true)
	var clock: float = vigil.elapsed
	view.advance_living(1.1)
	_check(vigil.elapsed == clock and is_equal_approx(vigil.age, 0.42), "Freeze choir and hanging fires")
	view.set_living_paused(false)
	view.advance_living(3.3)
	_check(vigil.age < 0.0, "Light leaves the stone")
	view.set_living_enabled(false)
	bell.diagnostic_heal.emit(bell, null, 5.0)
	_check(not vigil.visible and view.material == null and vigil.age < 0.0, "Static V2")
	view.set_living_enabled(true)
	bell.diagnostic_heal.emit(bell, null, 8.0)
	_check(vigil.visible and vigil.age == 0.0, "Second independent strike")
	view.finish_living_arena(true)
	clock = vigil.elapsed
	view.advance_living(1.2)
	_check(vigil.elapsed == clock, "Victory stops the lamps")
	view.set_arena_id("ossuary", "death_wager")
	_check(not is_instance_valid(vigil) and view.ossuary_vigil == null, "No choir at the betting table")
	view.set_arena_id("ossuary", "")
	_check(view.ossuary_vigil == null, "Generic ossuary has no choir")
	view.set_arena_id("ossuary", "ossuary_gate")
	_check(view.ossuary_vigil != null and view.ossuary_vigil.age < 0.0, "Gate reload starts dark")
	await _release(battle)


func _check_iron_wall(formation: int) -> void:
	var battle := _battle("iron_wall", formation)
	await process_frame
	var view: TextureRect = battle.battle_backdrop
	var works: Node2D = view.iron_works
	_check(battle.enemy_formation_variant == formation and works != null, "Iron Wall encounter only")
	if not is_instance_valid(works):
		await _release(battle)
		return
	_check(view.texture == view.runtime_textures.get("res://assets/pixel/battle/arenas/iron_wall_v1.webp") and view.living_profile_id == "iron_wall", "Original paving and flame mask")
	view.advance_living(6.0)
	_check(works.age < 0.0 and not works.released, "No timed release in first wave")
	view.cue_living_reaction(&"wave")
	_check(not works.released, "Fire reaction alone does not raise the gate")
	view.start_living_wave_two()
	view.advance_living(1.7)
	view.start_living_wave_two()
	_check(works.released and is_equal_approx(works.age,1.7), "One lift per battle")
	view.set_living_paused(true)
	var clock: float = works.elapsed
	view.advance_living(1.1)
	_check(clock == works.elapsed and is_equal_approx(works.age,1.7), "Bellows and gate freeze together")
	view.set_living_paused(false)
	view.advance_living(3.4)
	_check(works.age < 0.0, "Grate settled after the drop")
	view.set_living_enabled(false)
	_check(not works.visible and view.material == null, "Static original wall")
	view.set_living_enabled(true)
	view.finish_living_arena(true)
	clock = works.elapsed
	view.advance_living(1.0)
	_check(clock == works.elapsed and works.visible, "No result animation leak")
	view.set_arena_id("iron_wall","")
	_check(not is_instance_valid(works) and view.iron_works == null, "Shared wall fallback has no machinery")
	await _release(battle)


func _run() -> void:
	state = root.get_node("RunState")
	scene = load("res://scenes/battle/battle.tscn") as PackedScene
	for formation in [0, 1]:
		await _check_grave_bell(formation)
		await _check_last_bell(formation)
		await _check_iron_wall(formation)
		await _check_ossuary_echo(formation)
	await _check_crypt_seal()
	await _check_ambush_roost()
	var approved := "res://assets/pixel/battle/arenas/scale_v3/"
	_party("res://resources/encounters/cursed_armory.tres")
	state.active_card_id = "cursed_armory"
	var armory := load("res://scenes/battle/cursed_armory/battle.tscn").instantiate() as Control
	root.add_child(armory)
	await process_frame
	var forge: TextureRect = armory.battle_backdrop
	_check(forge.get_node_or_null("IronWallWorks") == null, "Cursed Armory never receives Iron Wall machinery")
	_check(armory.directional_ready and forge.texture.resource_path == approved + "armory.webp", "Campaign loads Armory V3")
	var fire := forge.material as ShaderMaterial
	_check(fire != null and fire.get_shader_parameter("fire_offset_y") == 25.0, "Fire follows the new grate")
	forge.set_living_enabled(false)
	_check(forge.material == null and forge.texture.resource_path == approved + "armory.webp", "Static mode keeps V3")
	forge.set_living_enabled(true)
	_check(forge.material == fire, "Restore the aligned fire")
	_check(fire.get_shader_parameter("cursed_wall") == true, "Only the registered campaign wall carries the weapons")
	var suit: Node2D = armory.armory_hazard
	suit.start()
	suit.phase = suit.WARN
	suit.remaining = suit.WARNING_SECONDS * 0.5
	armory._sync_cursed_wall(0.016)
	_check(fire.get_shader_parameter("sweep") == Vector2(0.5, -1.0), "The hanging swords follow the exact warning")
	forge.set_living_paused(true)
	suit.remaining = 0.0
	armory._sync_cursed_wall(0.2)
	_check(fire.get_shader_parameter("sweep") == Vector2(0.5, -1.0), "Paused blades hold their angle")
	forge.set_living_paused(false)
	suit.stop()
	armory._sync_cursed_wall(0.05)
	var released: Vector2 = fire.get_shader_parameter("sweep")
	_check(released.y < 0.0 and released.x > 0.0 and released.x < 0.5, "Cancelled warning settles without a strike")
	armory._sync_cursed_wall(0.5)
	_check(fire.get_shader_parameter("sweep") == Vector2(0.0, -1.0), "Swords return to rest")
	suit.start()
	suit.phase = suit.RECOVER
	suit.remaining = suit.RECOVERY_SECONDS - 0.25
	armory._sync_cursed_wall(0.016)
	_check(fire.get_shader_parameter("sweep") == Vector2(0.0, 0.25), "Impact is timed by recovery")
	suit.stop()
	armory._sync_cursed_wall(2.0)
	_check(fire.get_shader_parameter("sweep") == Vector2(0.0, -1.0), "Recovery leaves no stale glow")
	await _release(armory)

	var laboratory := _battle("defiled_laboratory")
	await process_frame
	var actual: Image = laboratory.battle_backdrop.texture.get_image()
	var expected := Image.new()
	_check(expected.load_webp_from_buffer(FileAccess.get_file_as_bytes(approved + "laboratory.webp")) == OK, "Laboratory V2 decodes")
	_check(actual.get_size() == Vector2i(1280, 720) and actual.get_data() == expected.get_data(), "Campaign selects Laboratory V2 pixels")
	await _release(laboratory)

	var crossroads := _battle("grave_crossfire")
	await process_frame
	var backdrop: TextureRect = crossroads.battle_backdrop
	var road_art := Image.new()
	_check(road_art.load_webp_from_buffer(FileAccess.get_file_as_bytes("res://assets/pixel/battle/arenas/grave_crossfire_v1.webp")) == OK, "Crossroads V1 decodes")
	_check(road_art.get_size() == Vector2i(1280, 720), "Crossroads native dimensions")
	var new_plate := backdrop.texture
	_check(new_plate.get_image().get_data() == road_art.get_data(), "Campaign selects Crossroads V1")
	_check(backdrop.living_profile_id == "grave_crossfire" and backdrop.material != null, "Crossroads keeps valley haze and firelight")
	backdrop.set_living_enabled(false)
	_check(backdrop.material == null and backdrop.texture == new_plate, "Static Crossroads keeps V1")
	backdrop.set_living_enabled(true)
	_check(backdrop.material.get_shader_parameter("source_plate") == new_plate, "V1 and animated plate agree")
	backdrop.set_arena_id("grave_crossfire")
	_check(backdrop.texture != new_plate, "Original Crossroads available in isolation")
	backdrop.set_arena_id("grave_crossfire", "grave_crossfire")
	_check(backdrop.texture == new_plate and backdrop.material.get_shader_parameter("source_plate") == new_plate, "Crossroads restores V1")
	await _release(crossroads)

	var terrace := Image.new()
	_check(terrace.load_webp_from_buffer(FileAccess.get_file_as_bytes("res://assets/pixel/battle/arenas/gallows_volley_v1.webp")) == OK, "Gallows V1 decodes")
	_check(terrace.get_size() == Vector2i(1280, 720), "Gallows native dimensions")
	for formation in [0, 1]:
		var volley := _battle("gallows_volley", formation)
		await process_frame
		var gallows: TextureRect = volley.battle_backdrop
		var pavement := gallows.texture
		_check(volley.enemy_formation_variant == formation, "Gallows formation %d" % formation)
		_check(pavement.get_image().get_data() == terrace.get_data(), "Gallows V1 campaign pixels %d" % formation)
		_check(gallows.living_profile_id == "gallows" and gallows.material != null, "Gallows keeps ropes, mist and braziers")
		gallows.set_living_enabled(false)
		_check(gallows.material == null and gallows.texture == pavement, "Static Gallows keeps V1")
		gallows.set_living_enabled(true)
		_check(gallows.material.get_shader_parameter("source_plate") == pavement, "Animated Gallows uses V1")
		gallows.set_arena_id("gallows")
		_check(gallows.texture != pavement, "Original Gallows available in isolation")
		var upper := Rect2i(0, 0, 1280, 360)
		_check(gallows.texture.get_image().get_region(upper).get_data() == terrace.get_region(upper).get_data(), "Gallows upper painting and anchors preserved")
		gallows.set_arena_id("gallows", "gallows_volley")
		_check(gallows.texture == pavement and gallows.material.get_shader_parameter("source_plate") == pavement, "Gallows restores V1")
		await _release(volley)

	var pasture := Image.new()
	_check(pasture.load_webp_from_buffer(FileAccess.get_file_as_bytes("res://assets/pixel/battle/arenas/bone_shepherd_v1.webp")) == OK, "Pasture V1 decodes")
	_check(pasture.get_size() == Vector2i(1280, 720), "Pasture V1 native dimensions")
	for formation in [0, 1]:
		var shepherd := _battle("bone_shepherd", formation)
		await process_frame
		var field: TextureRect = shepherd.battle_backdrop
		_check(field.texture.get_image().get_data() == pasture.get_data(), "Pasture V1 campaign pixels %d" % formation)
		_check(field.material == null, "No graveyard light mask on the pasture")
		_check(shepherd.shepherd_whistle_controller != null, "Whistle still bound")
		var wind: Node2D = field.pasture
		var whistle: BoneShepherdWhistleController = shepherd.shepherd_whistle_controller
		_check(is_instance_valid(wind) and wind.whistle == whistle, "Pasture reads its own live encounter")
		if is_instance_valid(wind) and whistle != null:
			field.set_living_paused(true)
			_check(not wind.is_processing() and wind.visible, "Pause holds the pasture")
			field.set_living_paused(false)
			field.set_living_enabled(false)
			_check(not wind.visible and not wind.is_processing(), "Motion off leaves the original pixels")
			field.set_living_enabled(true)
			_check(wind.visible and wind.is_processing(), "Wind resumes")
			whistle.start_whistle()
			whistle.advance_battle(whistle.data.initial_delay)
			whistle.advance_battle(whistle.data.warning_seconds * 0.5)
			wind._process(0.01)
			_check(is_equal_approx(wind.warning, 0.5) and wind.swing < 0.0, "Warning alone cannot strike the bell")
			if formation == 0:
				whistle.stop_whistle()
				wind._process(0.5)
				_check(wind.warning == 0.0 and wind.swing < 0.0, "Interrupted warning fades without a strike")
			else:
				whistle.advance_battle(whistle.data.warning_seconds)
				wind._process(0.01)
				_check(whistle.rush_count == 1 and wind.swing == 0.0, "Committed rush triggers the swing")
				wind._process(0.1)
				_check(wind.swing > 0.0, "A single rush never retriggers each frame")
			field.finish_living_arena()
			_check(not wind.is_processing(), "Result freezes the field")
			field.set_arena_id("graveyard", "graveyard_ambush")
			_check(not is_instance_valid(wind) and field.pasture == null, "No pasture effects leak onto Ambush")
		await _release(shepherd)

	for id in ["threadbare_theatre", "firing_square", "court_of_the_mute"]:
		for formation in [0, 1]:
			var battle := _battle(id, formation)
			await process_frame
			var arena := battle._get_combat_bounds() as Rect2
			var enemies: Array[Node2D] = []
			for unit in battle.units:
				_check(arena.has_point(unit.position), "%s feet inside original field" % id)
				if unit.team == 1:
					enemies.append(unit)
			if id == "threadbare_theatre":
				_check(battle.units.any(func(u: Node) -> bool: return u.visual_role == "knight" and u.position.x >= 250.0), "Knight away from painted ladder")
				_check(enemies.all(func(u: Node2D) -> bool: return u.position.x <= 1055.0), "Theatre right units clear the machine")
				var rig: Node2D = battle.battle_backdrop.theatre_loft
				var control: ThreadTetherController = battle.thread_tether_controller
				_check(is_instance_valid(rig) and rig.controller == control, "Theatre mounted on approved plate")
				if is_instance_valid(rig):
					var facade: TextureRect = battle.battle_backdrop
					var feet := control.marionettes[0].position
					_check(control.shift.x == (-146.0 if formation == 0 else 0.0), "Only Curtain splits the silhouettes")
					control.project_cast(1.4)
					_check(control.shift == Vector2.ZERO and feet == control.marionettes[0].position, "Only the canvas moved")
					control.start_threads()
					facade.advance_living(0.65)
					_check(rig.pulls == Vector2.ONE and control.connections_made == 2, "Both bars are pulled by live tethers")
					facade.set_living_paused(true)
					var frozen: float = rig.clock
					facade.advance_living(1.0)
					_check(rig.clock == frozen, "Pause holds rig")
					facade.set_living_paused(false)
					control.marionettes[0].position.x -= 380
					control.refresh_links()
					facade.advance_living(0.5)
					_check(rig.pulls == Vector2.DOWN and control.connections_broken == 1, "Only the released bar recoils")
					control.stop_threads()
					facade.advance_living(0.5)
					_check(rig.pulls == Vector2.ZERO, "Free bars after release")
					facade.set_living_enabled(false)
					_check(not rig.visible, "Static stage")
					facade.set_living_enabled(true)
					facade.finish_living_arena(false)
					frozen = rig.clock
					facade.advance_living(1.0)
					_check(rig.visible and rig.clock == frozen, "Final curtain stays put")
					facade.set_arena_id("threadbare_theatre","")
					_check(not is_instance_valid(rig) and facade.theatre_loft == null, "No rig on fallback art")
			elif id == "firing_square":
				_check(enemies.all(func(u: Node2D) -> bool: return u.position.x <= 1060.0), "Square right edge clear")
				_check(battle.encounter.second_wave_positions[1].x == 1040.0, "Square reserve uses safe right slot")
			else:
				var ys: Array[float] = []
				for u in enemies:
					ys.append(u.position.y)
				_check(ys.size() == 4 and float(ys.max()) - float(ys.min()) >= 34.0, "Court enemy ranks no longer share one depth")
			await _release(battle)

	for id in ["ossuary_gate", "death_wager", "bone_patrol"]:
		var battle := _battle(id)
		await process_frame
		var plate: TextureRect = battle.battle_backdrop
		var parapet := plate.get_node_or_null("OssuaryForegroundParapet") as Polygon2D
		if id == "death_wager":
			_check(parapet == null, "Wager keeps the front steps clear")
			_check(plate.material == null, "No ossuary shader on Wager")
			var wager := Image.new()
			_check(wager.load_webp_from_buffer(FileAccess.get_file_as_bytes("res://assets/pixel/battle/arenas/death_wager_v1.webp")) == OK, "Wager V1 decodes")
			_check(wager.get_size() == Vector2i(1280, 720), "Wager V1 native dimensions")
			_check(plate.texture.get_image().get_data() == wager.get_data(), "Wager V1 exact campaign pixels")
			var gallery: Node2D = plate.wager_gallery
			_check(is_instance_valid(gallery), "Wager mounts its own gallery")
			if is_instance_valid(gallery):
				_check(gallery.toss_age < 0.0, "No stake before combat")
				plate.cue_living_reaction(&"wave")
				_check(gallery.toss_age < 0.0, "A wave cannot toss the coin")
				plate.cue_living_reaction(&"start")
				_check(gallery.toss_age == 0.0, "Combat places the stake")
				gallery._process(0.25)
				plate.cue_living_reaction(&"start")
				_check(gallery.toss_age == 0.25, "The wager cannot restart")
				plate.set_living_paused(true)
				_check(not gallery.is_processing() and gallery.visible, "Pause freezes a visible coin")
				plate.set_living_paused(false)
				_check(gallery.is_processing(), "Unpause continues the toss")
				plate.set_living_enabled(false)
				_check(not gallery.visible and not gallery.is_processing(), "Motion off restores the painted hall")
				plate.set_living_enabled(true)
				_check(gallery.toss_age < 0.0 and gallery.visible, "No late toss after re-enabling")
				plate.finish_living_arena(true)
				_check(not gallery.is_processing(), "Result freezes the gallery")
				plate.set_arena_id("ossuary","ossuary_gate")
				_check(not is_instance_valid(gallery) and plate.wager_gallery == null, "No gallery on the Gate")
		elif id == "bone_patrol":
			var patrol := Image.new()
			_check(patrol.load_webp_from_buffer(FileAccess.get_file_as_bytes("res://assets/pixel/battle/arenas/bone_patrol_v3.webp")) == OK, "Patrol V3 decodes")
			_check(patrol.get_size() == Vector2i(1280, 720), "Patrol uses the native gallery")
			_check(plate.texture.get_image().get_data() == patrol.get_data(), "Patrol V3 exact campaign pixels")
			_check_patrol_watch(plate)
			_check(parapet == null, "unrelated arena has no foreground pass")
		else:
			_check(parapet != null and parapet.visible, "%s foreground present" % id)
			if parapet != null:
				_check(parapet.texture == plate.texture and parapet.uv == parapet.polygon, "foreground projects the exact source pixels")
				_check(parapet.z_index == 1100 and parapet.use_parent_material, "foreground above units, lit consistently")
				_check(not Geometry2D.triangulate_polygon(parapet.polygon).is_empty(), "foreground triangulates")
				_check(Geometry2D.is_point_in_polygon(Vector2(1126, 501), parapet.polygon), "parapet peak occludes")
				_check(not Geometry2D.is_point_in_polygon(Vector2(630, 525), parapet.polygon), "center of playable surface remains visible")
		await _release(battle)

	var warden := _battle("bone_warden")
	await process_frame
	var intro: CanvasLayer = warden.warden_intro
	_check(intro != null, "Warden still enters through authored throne intro")
	if intro != null:
		intro.skip()
		await process_frame
		_check(not warden.combat_started and warden.battle_backdrop.texture != null, "Warden returns to empty-throne planning unchanged")
	await _release(warden)

	var run: Script = load("res://scripts/core/act2_southern_road_run.gd")
	var road: Script = load("res://scripts/dev/act2_deck_battle.gd")
	var card: Dictionary = {}
	for row in run.CATALOG.data:
		if row.id == "act2_convoy_in_ditch":
			card = row
	var updated := Image.new()
	var old := Image.new()
	_check(updated.load_webp_from_buffer(FileAccess.get_file_as_bytes(PATCH)) == OK, "new Convoy road decodes")
	_check(old.load_webp_from_buffer(FileAccess.get_file_as_bytes(ORIGINAL)) == OK, "original Convoy road decodes")
	_check(updated != null and old != null and updated.get_size() == Vector2i(1280, 720), "road revision on exact original canvas")
	var top := Rect2i(0, 0, 1280, 324)
	var lower := Rect2i(0, 674, 1280, 46)
	var middle := Rect2i(0, 420, 1280, 150)
	if updated != null and old != null:
		updated.convert(Image.FORMAT_RGB8)
		old.convert(Image.FORMAT_RGB8)
		_check(updated.get_region(top).get_data() == old.get_region(top).get_data(), "Convoy landscape and cart bitwise unchanged")
		_check(updated.get_region(lower).get_data() == old.get_region(lower).get_data(), "Convoy front frame bitwise unchanged")
		_check(updated.get_region(middle).get_data() != old.get_region(middle).get_data(), "Convoy road actually revised")
	_party("")
	var convoy := scene.instantiate() as Control
	convoy.set_script(road)
	convoy.set("road_card", card)
	convoy.set("road_facts", {})
	root.add_child(convoy)
	await process_frame
	_check(convoy.battle_backdrop.texture.resource_path == PATCH, "real Convoy selects new road")
	_check(convoy._get_combat_bounds() == Rect2(110, 310, 1060, 132), "Convoy gameplay geometry unchanged")
	await _release(convoy)
	print("ARENA_SCALE_PASS: ", checks - failures.size(), "/", checks)
	quit(0 if failures.is_empty() else 1)
