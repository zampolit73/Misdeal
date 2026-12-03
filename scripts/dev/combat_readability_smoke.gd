extends SceneTree
## Fixture drives real BattleUnit attacks and compares QA A/B arithmetic.
## Separate ordinary/preview encounter instances check the isolation contract.

var checks := 0
var failures: Array[String] = []
var fx_script: Script
var unit_scene: PackedScene
var stage: Node2D
var fx: Node2D


func _initialize() -> void:
	call_deferred("_run")


func _check(value: bool, message: String) -> void:
	checks += 1
	if not value:
		failures.append(message)
		push_error(message)


func _fixture(active: bool, live := false) -> void:
	stage = Node2D.new()
	stage.position = Vector2(20.0, 96.0)
	root.add_child(stage)
	fx = fx_script.new()
	fx.name = "CombatRangedFeedback" if live else "CombatReadabilityPreview"
	stage.add_child(fx)
	fx.set_preview(active)


func _unit(resource: String, team: int, place: Vector2) -> BattleUnit:
	var unit := unit_scene.instantiate() as BattleUnit
	var data := load("res://resources/units/%s.tres" % resource) as UnitData
	unit.configure(data, team, place)
	stage.add_child(unit)
	unit.start_combat()
	unit.set_process(false) # Keep the authentic strike methods, freeze AI in the numerical fixture.
	return unit


func _close_fixture() -> void:
	stage.queue_free()
	await process_frame
	await process_frame


func _run() -> void:
	fx_script = load("res://scripts/battle/combat_readability_preview.gd")
	unit_scene = load("res://scenes/battle/unit.tscn")
	for role in ["knight", "ranger", "mage"]:
		var observations: Array[Array] = []
		for mode in [false, true]:
			seed(20261203)
			_fixture(mode)
			var left := _unit(role, 0, Vector2(280, 320))
			var target := _unit("royal_deserter_shield", 1, Vector2(325 if role == "knight" else 520, 320))
			left.target = target
			left.attack_cooldown = 0.10
			left._readability_windup(target)
			_check(fx.windups.has(left.get_instance_id()) == mode, role + ": wind-up QA-only")
			if mode:
				_check(left.art_sprite.texture == left.sprite_frames.get_frame_texture("attack", {"knight": 4, "ranger": 3, "mage": 1}[role]), role + ": authored wind-up pose")
				_check(fx.windups[left.get_instance_id()].target == target.position, role + ": actual current target")
				left.target = null
				left._readability_windup(target)
				_check(fx.windups.is_empty(), role + ": dropped target clears the cue")
				left.target = target
				left._readability_windup(target)
			var before := target.hp
			var splash: BattleUnit = null
			if role == "mage":
				splash = _unit("royal_deserter_shield", 1, Vector2(520, 345))
			var splash_before := splash.hp if splash != null else 0.0
			left._attack_target()
			observations.append([before - target.hp, left.attack_cooldown, left.hit_stop_time, splash_before - splash.hp if splash != null else 0.0, randi()])
			_check(target.hp < before, role + ": damage is synchronous")
			_check(fx.windups.is_empty(), role + ": aim erased at contact")
			var long_trace_count := 0
			for node in stage.get_children():
				if node is Line2D and node.get_point_count() == 2 \
						and node.get_point_position(0).distance_to(node.get_point_position(1)) > 90.0:
					long_trace_count += 1
			_check(long_trace_count == (1 if role == "mage" and not mode else 0), role + ": long trace only in original Mage A")
			_check(fx.marks.size() == ((2 if splash != null else 1) if mode else 0), role + ": one cue per actual victim in B")
			if mode:
				_check(fx.marks[0].role == role and fx.marks[0].target == target.position, role + ": contact is attached to the actual hit")
				_check(left.art_sprite.texture == left.sprite_frames.get_frame_texture("attack", {"knight": 5, "ranger": 4, "mage": 2}[role]), role + ": impact pose displayed on hit")
				if role in ["mage", "ranger"]:
					_check(fx.marks[0].hit and not fx.marks[0].secondary, role + ": damage drives primary contact")
					var offset: Vector2 = fx.marks[0].release - left.position
					_check(offset.x > 10.0 and (offset.y < -25.0 if role == "mage" else absf(offset.y) < 28.0), role + ": release from painted prop, not unit center")
				if splash != null:
					_check(fx.marks[1].secondary and fx.marks[1].target == splash.position, "Mage: splash cinders are local and have no second release")
				fx._process(0.35)
				_check(fx.marks.is_empty(), role + ": feedback expires")
			await _close_fixture()
		_check(observations[0] == observations[1], role + ": A/B damage, cooldown, hit-stop and RNG equal")

	for mode in [false, true]:
		_fixture(mode)
		var gart := _unit("gart", 1, Vector2(470, 340))
		var main := _unit("knight", 0, Vector2(420, 340))
		var edge := _unit("ranger", 0, Vector2(420, 412)) # Exactly radius 72.
		var outside := _unit("mage", 0, Vector2(420, 413))
		var friendly := _unit("royal_deserter_shield", 1, Vector2(423, 345))
		gart.target = main
		gart.attack_cooldown = 0.26
		gart._readability_windup(main)
		if mode:
			_check(fx.windups.has(gart.get_instance_id()), "Gart: distinct early wind-up")
			var tell: Dictionary = fx.windups[gart.get_instance_id()]
			_check(tell.target == main.position and is_equal_approx(tell.radius, 72.0), "Gart: wind-up tracks the actual primary and radius")
			_check(gart.art_sprite.rotation > 0.06, "Gart: leans away before a leftward strike")
			_check(gart.art_sprite.texture == gart.sprite_frames.get_frame_texture("attack", 1), "Gart: actual axe-up pose, not low recovery")
			var sole_y := (gart.get_animation_sole_y() - 48.0) * gart.base_sprite_scale.y
			var boot := Vector2(0.0, sole_y)
			_check((gart.art_sprite.position + boot.rotated(gart.art_sprite.rotation)).is_equal_approx(gart._art_rest_position() + boot), "Gart: lean stays planted")
			gart.target = null
			gart._readability_windup(main)
			_check(is_zero_approx(gart.art_sprite.rotation) and fx.windups.is_empty(), "Gart: losing the target clears prep")
			gart.target = main
		else:
			_check(is_zero_approx(gart.art_sprite.rotation), "Gart: stock version does not lean")
		var primary_before := main.hp
		var edge_before := edge.hp
		var outside_before := outside.hp
		var ally_before := friendly.hp
		gart._attack_target()
		_check(is_equal_approx(primary_before - main.hp, 22.0), "Gart: original primary damage")
		_check(is_equal_approx(edge_before - edge.hp, 9.9), "Gart: real inclusive splash boundary")
		_check(outside.hp == outside_before and friendly.hp == ally_before, "Gart: outside/own side stay untouched")
		_check(fx.marks.size() == (1 if mode else 0), "Gart: one mark only when enabled")
		if mode:
			var mark: Dictionary = fx.marks[0]
			_check(mark.target == main.position and is_equal_approx(mark.radius, 72.0), "Gart: contact records the resolved primary")
			_check(mark.hits == PackedVector2Array([main.position, edge.position]), "Gart: marks include only actual damage")
			_check(gart.art_sprite.texture == gart.sprite_frames.get_frame_texture("attack", 3), "Gart: authored downstroke matches contact")
			_check(gart.art_sprite.rotation < -0.36, "Gart: downstroke leans toward the same target")
			fx.set_preview(false)
			gart.hit_stop_time = 0.045
			gart._process(0.0)
			_check(is_zero_approx(gart.art_sprite.rotation) and not gart.attack_animating, "Gart: V resets the strike silhouette")
			_check(fx.windups.is_empty() and fx.marks.is_empty(), "V cleanup has no residue")
		await _close_fixture()

	var run := root.get_node("RunState")
	for mode in [false, true]:
		run.reset_run()
		run.choose_protagonist("knight")
		run.select_encounter("res://resources/encounters/last_bell.tres")
		var battle := (load("res://scenes/battle/battle.tscn") as PackedScene).instantiate() as Control
		battle.set("combat_readability_preview", mode)
		battle.set("isolated_encounter_review", true)
		root.add_child(battle)
		await process_frame
		_check(battle.has_node("UnitsLayer/CombatReadabilityPreview") == mode, "real Last Bell: only QA attaches the comparison layer")
		_check(battle.has_node("UnitsLayer/CombatRangedFeedback") != mode, "real Last Bell: ordinary setup attaches one ranged layer")
		if not mode:
			var live := battle.get_node("UnitsLayer/CombatRangedFeedback")
			var key := InputEventKey.new()
			key.keycode = KEY_V
			key.pressed = true
			root.push_input(key)
			_check(live.enabled, "real Last Bell: V does not disable ordinary combat")
		battle.queue_free()
		await process_frame
		await process_frame
	await _campaign_ranged_roles()
	await _qa_routes()
	print("COMBAT_READABILITY: ", checks - failures.size(), "/", checks)
	quit(0 if failures.is_empty() else 1)

func _campaign_ranged_roles() -> void:
	var subjects := {
		"mage": "spell", "grave_bellkeeper": "spell", "funeral_priest": "spell",
		"plague_alchemist": "spell", "ash_scrivener": "spell", "threadbare_puppeteer": "spell",
		"mute_magistrate": "spell", "ranger": "arrow", "bone_archer": "arrow",
		"lantern_archer": "arrow", "road_deserter_crossbow": "arrow", "road_scout": "arrow",
		"road_firepot": "", "gart": "", "knight": "",
	}
	for role in subjects:
		var observations: Array[Array] = []
		for mode in [false, true]:
			seed(20312026)
			_fixture(mode, true)
			var hero: bool = role in ["mage", "ranger", "knight"]
			var actor := _unit(role, 0 if hero else 1, Vector2(220 if hero else 450, 320))
			var target := _unit("skeleton" if hero else "knight", 1 if hero else 0, Vector2(450 if hero else 220, 320))
			actor.target = target
			actor._update_unit_facing()
			var hp := target.hp
			actor._attack_target()
			observations.append([hp - target.hp, actor.attack_cooldown, actor.hit_stop_time, randi()])
			_check(target.hp < hp, role + ": same-frame damage in campaign fixture")
			_check(fx.windups.is_empty(), role + ": no QA-only focus marks in production")
			_check(fx.marks.size() == (1 if mode and subjects[role] != "" else 0), role + ": correct live profile")
			if mode and subjects[role] != "":
				_check(fx.marks[0].family == subjects[role] and fx.marks[0].hit
						and fx.marks[0].target == target.position, role + ": one local cue for the correct physical target")
				for node in stage.get_children():
					if node is Line2D and node.get_point_count() == 2:
						_check(node.get_point_position(0).distance_to(node.get_point_position(1)) < 90.0, role + ": no connecting beam")
				var decor := fx.get_node("LocalRangedInk") as Node2D
				_check(not decor.z_as_relative and decor.z_index < 1100, role + ": live marks stay under foreground parapet")
				fx._process(0.26)
				_check(fx.marks.is_empty() and not fx.is_processing(), role + ": expired and idle")
			await _close_fixture()
		_check(observations[0] == observations[1], role + ": production/original damage, cooldown, hit-stop and RNG equal")


func _qa_routes() -> void:
	var hub_path := "res://scenes/dev/qa_hub.tscn"
	_check(change_scene_to_file(hub_path) == OK, "F6 hub mounts")
	for frame in 20:
		await process_frame
		if is_instance_valid(current_scene) and is_instance_valid(current_scene.get("session")):
			break
	var hub := current_scene
	var session: Node = hub.get("session") if is_instance_valid(hub) else null
	_check(is_instance_valid(session), "F6 QA profile available")
	if not is_instance_valid(session):
		return
	var rows: Array = hub.get_entries()
	var party := {"roles":["knight","ranger","mage"],"gold":200,"seed":713}
	for id in ["card:last_bell", "road_battle:act2_gart_xiii"]:
		var selected: Dictionary = {}
		for candidate in rows:
			if candidate.id == id:
				selected = candidate
				break
		_check(not selected.is_empty(), "F6 route exists: "+id)
		if selected.is_empty():
			return
		if not session.launch_entry(selected, party):
			_check(false, "F6 real route failed: "+id)
			return
		for frame in 20:
			await process_frame
			if is_instance_valid(current_scene) and current_scene.scene_file_path == selected.scene:
				break
		var battle: Control = current_scene if id == "card:last_bell" else current_scene.get("battle")
		_check(is_instance_valid(battle) and battle.has_node("UnitsLayer/CombatReadabilityPreview"), "F6 opens actual pilot: "+id)
		if is_instance_valid(battle) and battle.has_node("UnitsLayer/CombatReadabilityPreview"):
			var overlay := battle.get_node("UnitsLayer/CombatReadabilityPreview")
			var key := InputEventKey.new()
			key.keycode = KEY_V
			key.pressed = true
			root.push_input(key)
			_check(not overlay.enabled, "F6 native V disables pilot: "+id)
			root.push_input(key)
			_check(overlay.enabled, "F6 native V enables pilot: "+id)
		session.return_to_hub()
		for frame in 20:
			await process_frame
			if is_instance_valid(current_scene) and current_scene.scene_file_path == hub_path:
				break
