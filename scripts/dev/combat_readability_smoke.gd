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


func _unit(resource: String, team: int, place: Vector2, polished := false) -> BattleUnit:
	var unit := unit_scene.instantiate() as BattleUnit
	var data := load("res://resources/units/%s.tres" % resource) as UnitData
	unit.configure(data, team, place)
	unit.use_polished_enemy_art = polished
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
	await _warden_anticipation()
	await _marionette_anticipation()
	await _priest_anticipation()
	await _bell_anticipation()
	await _thrall_anticipation()
	await _guard_anticipation()
	await _campaign_ranged_roles()
	await _qa_routes()
	print("COMBAT_READABILITY: ", checks - failures.size(), "/", checks)
	quit(0 if failures.is_empty() else 1)

func _guard_anticipation() -> void:
	var dt := 1.0 / 60.0
	_fixture(true, true)
	var guard := _unit("crypt_guard", 1, Vector2(520, 330), true)
	var knight := _unit("knight", 0, Vector2(300, 330))
	var reach := guard.attack_range + knight.body_radius
	var hp := knight.hp
	var row: Array[Texture2D] = []
	for i in 6:
		row.append(guard.sprite_frames.get_frame_texture("attack", i))
	guard.target = knight
	guard.attack_cooldown = 0.06
	guard._process(dt)
	_check(guard.art_sprite.texture not in row, "Guard: no distant swing")
	knight.position = guard.position - Vector2(reach + 6.0, 0)
	guard._process(dt)
	_check(guard.visual_moving and guard.art_sprite.texture == row[1], "Guard: lift while closing")
	_check(guard.attack_cooldown == 0.06 and knight.hp == hp, "Guard: no cooldown advance on approach")
	guard.apply_hit_stop(0.028)
	guard._process(dt)
	_check(guard.art_sprite.texture == row[1], "Guard: freeze existing lift")
	knight.position.x -= 90.0
	guard._process(dt)
	_check(guard.art_sprite.texture not in row, "Guard: release after escape")
	knight.position = guard.position - Vector2(reach - 2.0, 0)
	guard.attack_cooldown = 0.033
	guard.apply_hit_stop(0.01)
	guard._process(dt)
	_check(guard.art_sprite.texture not in row, "Guard: cannot begin while frozen")
	guard._process(dt)
	_check(guard.art_sprite.texture == row[2] and knight.hp == hp, "Guard: hold above shield")
	var remaining := guard.attack_cooldown
	guard._play_hit_feedback(knight.global_position, "knight")
	guard.apply_hit_stop(0.045)
	for frozen in 3:
		guard._process(dt)
		_check(guard.frame_state == "hit" and guard.hit_flash_time > 0 and guard.art_sprite.texture == row[2], "Guard: keep flash and high pose")
		_check(guard.attack_cooldown == remaining and knight.hp == hp, "Guard: no premature damage")
	guard._process(dt)
	_check(guard.art_sprite.texture == row[3] and knight.hp < hp, "Guard: contact on damage")
	var after := knight.hp
	for i in 10:
		guard._process(dt)
	_check(guard.art_sprite.texture == row[0] and knight.hp == after, "Guard: settle without a repeat hit")
	await _close_fixture()

	_fixture(true, true)
	guard = _unit("crypt_guard", 1, Vector2(520, 330), true)
	knight = _unit("knight", 0, Vector2(440, 330))
	guard.target = knight
	guard.attack_cooldown = 0.16
	guard._process(dt)
	_check(guard.art_sprite.texture == row[1], "Guard: first pose in range")
	knight.alive = false
	guard.apply_hit_stop(0.01)
	guard._process(dt)
	_check(guard.art_sprite.texture not in row, "Guard: death cancels preparation even during hit-stop")
	await _close_fixture()


func _thrall_anticipation() -> void:
	var dt := 1.0 / 60.0
	_fixture(true, true)
	var thrall := _unit("bone_thrall", 1, Vector2(520, 330), true)
	var knight := _unit("knight", 0, Vector2(300, 330))
	var reach := thrall.attack_range + knight.body_radius
	var hp := knight.hp
	var row: Array[Texture2D] = []
	for i in 6:
		row.append(thrall.sprite_frames.get_frame_texture("attack", i))
	thrall.target = knight
	thrall.attack_cooldown = 0.045
	thrall._process(dt)
	_check(thrall.art_sprite.texture not in row, "Thrall: no distant swing")
	knight.position = thrall.position - Vector2(reach + 12.0, 0)
	thrall._process(dt)
	_check(thrall.visual_moving and thrall.art_sprite.texture == row[1], "Thrall: draw back on the last step")
	_check(thrall.attack_cooldown == 0.045 and knight.hp == hp, "Thrall: approach cannot advance damage")
	thrall._play_hit_feedback(knight.global_position, "knight")
	thrall.apply_hit_stop(0.02)
	thrall._process(dt)
	_check(thrall.art_sprite.texture == row[1] and thrall.hit_flash_time > 0.0, "Thrall: keep the raised arm and flash on a frozen step")
	knight.position.x -= 90.0
	thrall._process(dt)
	_check(thrall.art_sprite.texture not in row, "Thrall: break the hold when the target escapes")
	knight.position = thrall.position - Vector2(reach - 2.0, 0)
	thrall.attack_cooldown = 0.163
	for i in 9:
		thrall._process(dt)
		var pose := 1 if i < 3 else (2 if i < 7 else 3)
		_check(thrall.art_sprite.texture == row[pose] and knight.hp == hp, "Thrall: windup without early damage, tick %d" % i)
		if i == 5:
			var remaining := thrall.attack_cooldown
			thrall._play_hit_feedback(knight.global_position, "knight")
			thrall.apply_hit_stop(0.028)
			for frozen in 2:
				thrall._process(dt)
				_check(thrall.frame_state == "hit" and thrall.art_sprite.texture == row[2], "Thrall: hold through hit-stop")
				_check(thrall.attack_cooldown == remaining and knight.hp == hp, "Thrall: no contact during hit-stop")
	thrall._process(dt)
	_check(thrall.art_sprite.texture == row[4] and knight.hp < hp, "Thrall: full reach on damage")
	var after := knight.hp
	for i in 7:
		thrall._process(dt)
	_check(thrall.art_sprite.texture == row[5] and knight.hp == after, "Thrall: recover without a second hit")
	await _close_fixture()

	_fixture(true, true)
	thrall = _unit("bone_thrall", 1, Vector2(520, 330), true)
	knight = _unit("knight", 0, Vector2(460, 330))
	thrall.target = knight
	thrall.attack_cooldown = 0.09
	thrall._process(dt)
	_check(thrall.art_sprite.texture == row[2], "Thrall: claw above shoulder")
	knight.alive = false
	thrall._process(dt)
	_check(thrall.target == null and thrall.art_sprite.texture not in row, "Thrall: cancel after target death")
	await _close_fixture()

	for polished in [false, true]:
		_fixture(not polished, true)
		thrall = _unit("bone_thrall", 1, Vector2(520, 330), polished)
		knight = _unit("knight", 0, Vector2(460, 330))
		thrall.target = knight
		thrall.attack_cooldown = 0.05
		thrall._play_hit_feedback(knight.global_position, "knight")
		thrall._process(dt)
		_check(thrall.art_sprite.texture == thrall.sprite_frames.get_frame_texture("hit", 0), "Thrall: leave legacy and disabled feedback alone")
		await _close_fixture()


func _bell_anticipation() -> void:
	var dt := 1.0 / 60.0
	_fixture(true, true)
	var bell := _unit("grave_bellkeeper", 1, Vector2(520, 330), true)
	var mage := _unit("mage", 0, Vector2(210, 330))
	var reach := bell.attack_range + mage.body_radius
	var hp := mage.hp
	var row: Array[Texture2D] = []
	for i in 6:
		row.append(bell.sprite_frames.get_frame_texture("attack", i))
	bell.target = mage
	bell.attack_cooldown = 0.065
	bell._process(dt)
	_check(bell.art_sprite.texture not in row, "Bell: no remote anticipation")
	mage.position = bell.position - Vector2(reach + 9.0, 0)
	bell._process(dt)
	_check(bell.visual_moving and bell.art_sprite.texture == row[1], "Bell: begin the swing on the last step")
	_check(is_equal_approx(bell.attack_cooldown, 0.065) and mage.hp == hp, "Bell: approach preserves cooldown and health")
	bell.apply_hit_stop(0.01)
	bell._process(dt)
	_check(bell.art_sprite.texture == row[1] and bell.attack_cooldown == 0.065, "Bell: hold the last approaching step during hit-stop")
	mage.position.x -= 70.0
	bell._process(dt)
	_check(bell.art_sprite.texture not in row, "Bell: target escaped")
	mage.position = bell.position - Vector2(bell.minimum_range + mage.body_radius - 12.0, 0)
	var start := bell.position.x
	bell._process(dt)
	_check(bell.position.x > start and bell.art_sprite.texture not in row, "Bell: retreat is not a cast")
	var ally := _unit("bone_thrall", 1, bell.position + Vector2(90, 0), true)
	ally.hp -= 24.0
	var wounded := ally.hp
	bell.support_cooldown = 0.01
	mage.position = bell.position - Vector2(reach - 2.0, 0)
	bell._process(dt)
	_check(bell.art_sprite.texture == row[2] and mage.hp == hp, "Bell: lift before damage")
	_check(ally.hp == wounded + bell.support_heal_amount and bell.support_cooldown == bell.support_heal_interval, "Bell: heal during the lift")
	bell._play_hit_feedback(mage.global_position, "ranger")
	bell.apply_hit_stop(0.025)
	var remaining := bell.attack_cooldown
	for i in 2:
		bell._process(dt)
		_check(bell.frame_state == "hit" and bell.hit_flash_time > 0.0 and bell.art_sprite.texture == row[2], "Bell: preserve lift and hit feedback while frozen")
		_check(bell.attack_cooldown == remaining and mage.hp == hp, "Bell: hit-stop cannot advance the strike")
	for i in 2:
		bell._process(dt)
		_check(bell.art_sprite.texture == row[2] and mage.hp == hp, "Bell: hold lift until contact")
	bell._process(dt)
	_check(bell.art_sprite.texture == row[3] and mage.hp < hp, "Bell: extend on the damage tick")
	var after := mage.hp
	for i in 7:
		bell._process(dt)
	_check(bell.art_sprite.texture == row[4] and mage.hp == after, "Bell: lower the bell without a second hit")
	await _close_fixture()

	_fixture(true, true)
	bell = _unit("grave_bellkeeper", 1, Vector2(520, 330), true)
	mage = _unit("mage", 0, Vector2(370, 330))
	bell.target = mage
	bell.attack_cooldown = 0.14
	bell._process(dt)
	_check(bell.art_sprite.texture == row[1], "Bell: stationary gather")
	mage.alive = false
	bell._process(dt)
	_check(bell.target == null and bell.art_sprite.texture not in row, "Bell: clear lift on lost target")
	await _close_fixture()

	for polished in [false, true]:
		_fixture(not polished, true)
		bell = _unit("grave_bellkeeper", 1, Vector2(520, 330), polished)
		mage = _unit("mage", 0, Vector2(370, 330))
		bell.target = mage
		bell.attack_cooldown = 0.06
		bell._play_hit_feedback(mage.global_position, "ranger")
		bell._process(dt)
		_check(bell.art_sprite.texture != bell.sprite_frames.get_frame_texture("attack", 2), "Bell: leave legacy and disabled feedback alone")
		await _close_fixture()


func _priest_anticipation() -> void:
	var dt := 1.0 / 60.0
	_fixture(true, true)
	var priest := _unit("funeral_priest", 1, Vector2(520, 330), true)
	var mage := _unit("mage", 0, Vector2(260, 330))
	var reach := priest.attack_range + mage.body_radius
	var hp := mage.hp
	var row: Array[Texture2D] = []
	for i in 6:
		row.append(priest.sprite_frames.get_frame_texture("attack", i))
	priest.target = mage
	priest.attack_cooldown = 0.065
	priest._process(dt)
	_check(priest.art_sprite.texture not in row, "Priest: no remote anticipation")
	mage.position = priest.position - Vector2(reach + 7.0, 0)
	priest._process(dt)
	_check(priest.visual_moving and priest.art_sprite.texture == row[1], "Priest: gather chain on the last step")
	_check(is_equal_approx(priest.attack_cooldown, 0.065) and mage.hp == hp, "Priest: approach preserves cooldown and health")
	mage.position.x -= 70.0
	priest._process(dt)
	_check(priest.art_sprite.texture not in row, "Priest: target escaped")
	mage.position = priest.position - Vector2(priest.minimum_range + mage.body_radius - 12.0, 0)
	var start := priest.position.x
	priest._process(dt)
	_check(priest.position.x > start and priest.art_sprite.texture not in row, "Priest: retreat is not a cast")
	mage.position = priest.position - Vector2(reach - 2.0, 0)
	priest._process(dt)
	_check(priest.art_sprite.texture == row[2] and mage.hp == hp, "Priest: lift before damage")
	priest._play_hit_feedback(mage.global_position, "ranger")
	priest.apply_hit_stop(0.025)
	var remaining := priest.attack_cooldown
	for i in 2:
		priest._process(dt)
		_check(priest.frame_state == "hit" and priest.hit_flash_time > 0.0 and priest.art_sprite.texture == row[2], "Priest: preserve lift and hit feedback while frozen")
		_check(priest.attack_cooldown == remaining and mage.hp == hp, "Priest: hit-stop cannot advance the strike")
	for i in 2:
		priest._process(dt)
		_check(priest.art_sprite.texture == row[2] and mage.hp == hp, "Priest: hold lift until contact")
	priest._process(dt)
	_check(priest.art_sprite.texture == row[3] and mage.hp < hp, "Priest: extend on the damage tick")
	var after := mage.hp
	for i in 7:
		priest._process(dt)
	_check(priest.art_sprite.texture == row[4] and mage.hp == after, "Priest: lower the censer without a second hit")
	await _close_fixture()

	_fixture(true, true)
	priest = _unit("funeral_priest", 1, Vector2(520, 330), true)
	mage = _unit("mage", 0, Vector2(400, 330))
	priest.target = mage
	priest.attack_cooldown = 0.14
	priest._process(dt)
	_check(priest.art_sprite.texture == row[1], "Priest: stationary gather")
	mage.alive = false
	priest._process(dt)
	_check(priest.target == null and priest.art_sprite.texture not in row, "Priest: clear lift on lost target")
	await _close_fixture()

	for polished in [false, true]:
		_fixture(not polished, true)
		priest = _unit("funeral_priest", 1, Vector2(520, 330), polished)
		mage = _unit("mage", 0, Vector2(400, 330))
		priest.target = mage
		priest.attack_cooldown = 0.06
		priest._play_hit_feedback(mage.global_position, "ranger")
		priest._process(dt)
		_check(priest.art_sprite.texture != priest.sprite_frames.get_frame_texture("attack", 2), "Priest: leave legacy and disabled feedback alone")
		await _close_fixture()


func _marionette_anticipation() -> void:
	var dt := 1.0 / 60.0
	_fixture(true, true)
	var puppet := _unit("bone_marionette", 1, Vector2(480, 330), true)
	var mage := _unit("mage", 0, Vector2(300, 330))
	var reach := puppet.attack_range + mage.body_radius
	var hp := mage.hp
	var row: Array[Texture2D] = []
	for i in 6:
		row.append(puppet.sprite_frames.get_frame_texture("attack", i))
	puppet.target = mage
	puppet.attack_cooldown = 0.03
	puppet._process(dt)
	_check(puppet.art_sprite.texture not in row, "Marionette: no distant threat")
	mage.position = puppet.position - Vector2(reach + 11.0, 0)
	puppet._process(dt)
	_check(puppet.visual_moving and puppet.art_sprite.texture == row[1], "Marionette: lift knee on the last step")
	_check(is_equal_approx(puppet.attack_cooldown, 0.03) and mage.hp == hp, "Marionette: movement does not advance contact")
	puppet._play_hit_feedback(mage.global_position, "mage", true)
	puppet.apply_hit_stop(0.02)
	puppet._process(dt)
	_check(puppet.hit_flash_time > 0.0 and puppet.frame_state == "hit" and puppet.art_sprite.texture == row[1], "Marionette: retain step through impact freeze")
	puppet._process(dt)
	mage.position.x -= 120.0
	puppet._process(dt)
	_check(puppet.art_sprite.texture not in row, "Marionette: break approach when target moves away")
	mage.position = puppet.position - Vector2(reach - 1.0, 0)
	puppet.attack_cooldown = 0.153
	puppet._play_hit_feedback(mage.global_position, "ranger")
	for i in 9:
		puppet._process(dt)
		var pose := 1 if i < 2 else (2 if i < 5 else 4)
		_check(puppet.art_sprite.texture == row[pose] and mage.hp == hp, "Marionette: preparation through recoil, tick %d" % i)
	puppet._process(dt)
	_check(puppet.art_sprite.texture == row[5] and mage.hp < hp, "Marionette: full reach coincides with damage")
	var after := mage.hp
	for i in 8:
		puppet._process(dt)
	_check(puppet.art_sprite.texture == row[3] and mage.hp == after, "Marionette: retract once without another hit")
	puppet._play_hit_feedback(mage.global_position, "mage")
	puppet._process(dt)
	_check(puppet.frame_state == "hit" and puppet.art_sprite.texture not in row, "Marionette: later recoil owns its pose")
	await _close_fixture()

	_fixture(true, true)
	puppet = _unit("bone_marionette", 1, Vector2(480, 330), true)
	mage = _unit("mage", 0, Vector2(415, 330))
	puppet.target = mage
	puppet.attack_cooldown = 0.1
	puppet._process(dt)
	_check(puppet.art_sprite.texture == row[2], "Marionette: crouch with a valid target")
	mage.alive = false
	puppet._process(dt)
	_check(puppet.target == null and puppet.art_sprite.texture not in row, "Marionette: clear cancelled attack on lost target")
	await _close_fixture()

	for polished in [false, true]:
		_fixture(not polished, true)
		puppet = _unit("bone_marionette", 1, Vector2(480, 330), polished)
		mage = _unit("mage", 0, Vector2(415, 330))
		puppet.target = mage
		puppet.attack_cooldown = 0.06
		puppet._process(dt)
		_check(puppet.art_sprite.texture != puppet.sprite_frames.get_frame_texture("attack", 4), "Marionette: preserve legacy and disabled feedback")
		await _close_fixture()


func _warden_anticipation() -> void:
	# Real movement, recovery, cooldown and contact in a deterministic live fixture.
	var dt := 1.0 / 60.0
	_fixture(true, true)
	var boss := _unit("bone_warden", 1, Vector2(480, 330), true)
	var hero := _unit("mage", 0, Vector2(300, 330))
	var reach := boss.attack_range + hero.body_radius
	var raised := boss.sprite_frames.get_frame_texture("attack", 0)
	var overhead := boss.sprite_frames.get_frame_texture("attack", 1)
	var contact := boss.sprite_frames.get_frame_texture("attack", 3)
	var hp := hero.hp
	boss.target = hero
	boss.attack_cooldown = 0.06
	boss._process(dt)
	_check(boss.art_sprite.texture not in [raised, overhead], "Warden: no remote threat")
	hero.position = boss.position - Vector2(reach + 2.5, 0)
	boss._process(dt)
	_check(boss.visual_moving and boss.art_sprite.texture == raised, "Warden: raise on final approach")
	_check(is_equal_approx(boss.attack_cooldown, 0.06) and hero.hp == hp, "Warden: approach never consumes cooldown or damage")
	hero.position.x -= 100.0
	boss._process(dt)
	_check(boss.art_sprite.texture not in [raised, overhead], "Warden: revoke on retreat")
	hero.position = boss.position - Vector2(reach - 2.0, 0)
	boss.attack_cooldown = 0.18
	boss._play_hit_feedback(hero.global_position, "mage", true)
	boss.apply_hit_stop(0.02)
	boss._process(dt)
	_check(boss.frame_state == "hit" and boss.hit_flash_time > 0.0 and boss.art_sprite.texture == raised, "Warden: hit feedback keeps the raised staff")
	_check(is_equal_approx(boss.attack_cooldown, 0.18) and boss.rim_sprite.texture == raised, "Warden: freeze and outline follow preparation")
	boss._process(dt)
	for i in 6:
		boss._process(dt)
	_check(boss.art_sprite.texture == overhead and hero.hp == hp, "Warden: second pose before damage")
	for i in 4:
		boss._process(dt)
	_check(boss.art_sprite.texture == overhead and hero.hp == hp, "Warden: no premature arc")
	boss._process(dt)
	_check(boss.art_sprite.texture == contact and hero.hp < hp, "Warden: contact coincides with HP loss")
	_check(is_equal_approx(boss.attack_cooldown, boss.attack_interval), "Warden: real interval restored")
	await _close_fixture()

	_fixture(true, true)
	boss = _unit("bone_warden", 1, Vector2(480, 330), true)
	hero = _unit("knight", 0, Vector2(435, 330))
	boss.target = hero
	boss.attack_cooldown = 0.07
	boss._process(dt)
	_check(boss.visual_moving and boss.art_sprite.texture == overhead, "Warden: separation cannot mask the impending swing")
	hero.alive = false
	boss._process(dt)
	_check(boss.target == null and boss.art_sprite.texture not in [raised, overhead], "Warden: revoke on lost target")
	await _close_fixture()

	for polished in [false, true]:
		_fixture(not polished, true)
		boss = _unit("bone_warden", 1, Vector2(480, 330), polished)
		hero = _unit("knight", 0, Vector2(405, 330))
		boss.target = hero
		boss.attack_cooldown = 0.15
		boss._process(dt)
		_check(boss.art_sprite.texture != boss.sprite_frames.get_frame_texture("attack", 0), "Warden: legacy art and disabled live feedback stay unchanged")
		await _close_fixture()

	_fixture(true, true)
	var gart := _unit("gart", 1, Vector2(480, 330), true)
	hero = _unit("knight", 0, Vector2(410, 330))
	gart.target = hero
	for cel in [1, 2]:
		gart.attack_cooldown = 0.30 if cel == 1 else 0.12
		gart._readability_windup(hero)
		_check(gart.art_sprite.texture == gart.sprite_frames.get_frame_texture("attack", cel), "Gart: retained live preparation " + str(cel))
	await _close_fixture()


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
