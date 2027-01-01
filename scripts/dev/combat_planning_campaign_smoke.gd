extends SceneTree
## Native production-route smoke: full encounter roster, solo/duo/trio,
## special-order fallback, real combat startup, wave replanning and result.
const BATTLE_SCENE := "res://scenes/battle/battle.tscn"
const ENCOUNTERS := [
	"black_crossing", "black_lantern_road", "bone_crush", "bone_patrol",
	"bone_ritual", "bone_shepherd", "bone_swarm", "bone_warden",
	"court_of_the_mute", "crypt_guard", "death_wager", "defiled_laboratory",
	"firing_square", "funeral_procession", "gallows_volley", "grave_bell",
	"grave_crossfire", "graveyard_ambush", "iron_wall", "last_bell",
	"ossuary_gate", "threadbare_theatre"
]
var count := 0

func _initialize() -> void:
	call_deferred("_run")

func verify(condition: bool, explanation: String) -> bool:
	if condition:
		return true
	push_error("COMBAT_PLANNING_CAMPAIGN_FAIL: " + explanation)
	quit(1)
	return false

func spawn_battle(encounter_id: String, roles: Array[String]) -> Control:
	var state: Node = root.get_node("RunState")
	state.call("reset_run")
	state.call("choose_protagonist", roles[0])
	for role in roles.slice(1):
		state.call("recruit_companion", role, "Campaign Planning QA")
	state.call("select_encounter", "res://resources/encounters/%s.tres" % encounter_id)
	var battle := (load(BATTLE_SCENE) as PackedScene).instantiate() as Control
	root.add_child(battle)
	return battle

func cleanup_battle(battle: Control) -> void:
	battle.queue_free()
	await process_frame
	await process_frame

func _run() -> void:
	# Standalone SceneTree scripts register RunState before Battle is loaded.
	# This mirrors the existing native D291/D306 regression runners.
	if root.get_node_or_null("RunState") == null:
		var state := (load("res://scripts/core/run_state.gd") as Script).new() as Node
		state.name = "RunState"
		root.add_child(state)
	# Every authored battle uses one campaign controller, never the QA wrapper.
	for encounter_id in ENCOUNTERS:
		var battle := spawn_battle(encounter_id, ["knight"])
		await process_frame
		if not verify((battle.warden_intro != null) == (encounter_id == "bone_warden"), encounter_id + " intro scope mismatch"): return
		if battle.warden_intro != null:
			var skip := InputEventKey.new()
			skip.keycode = KEY_ESCAPE
			skip.pressed = true
			root.push_input(skip)
			if not verify(not battle.combat_started, "Skip must only open planning"): return
		var driver: Node = battle.combat_plan_controller
		if not verify(driver != null, encounter_id + " has no campaign planner"): return
		if not verify(driver.ui != null, encounter_id + " planner UI missing"): return
		if driver.ui.field.visible:
			var frame_top: float = driver.ui.preparation.position.y - 5.0
			for unit in battle.units:
				if not verify(unit.global_position.y + 56.0 <= frame_top, encounter_id + " compact view covers a unit"): return
			driver.ui.open_plan_button.pressed.emit()
			if not verify(driver.ui.overview.visible and not driver.ui.field.visible, encounter_id + " cannot open plan from field"): return
			driver.ui.field_button.pressed.emit()
			if not verify(driver.ui.field.visible and not driver.ui.overview.visible, encounter_id + " cannot clear the deployment view"): return
			driver.ui.open_plan_button.pressed.emit()
		if not verify(driver.ui.overview.visible, encounter_id + " overview missing"): return
		if not verify(driver.ui.field_button.is_visible_in_tree(), encounter_id + " field navigation always available"): return
		var original_orders: Array = driver.plans.knight.copy_orders()
		driver.ui.field_button.pressed.emit()
		if not verify(driver.ui.field.visible and not driver.ui.overview.visible and not battle.combat_started, encounter_id + " field navigation is safe"): return
		driver.ui.open_plan_button.pressed.emit()
		if not verify(driver.ui.overview.visible and driver.plans.knight.copy_orders() == original_orders, encounter_id + " field roundtrip preserves orders"): return
		if not verify(driver.ui.board_hint.get_global_rect().end.x <= driver.ui.field_button.get_global_rect().position.x, encounter_id + " hint does not overlap field control"): return
		if not verify(driver.plans.has("knight") and driver.plans.size() == 1, encounter_id + " solo roles wrong"): return
		if encounter_id == "bone_warden":
			var hint: Label = driver.ui.board_hint
			if not verify(hint.text == battle.encounter.planning_hint and hint.tooltip_text == battle.encounter.planning_hint_detail and hint.tooltip_text.contains("50% HP"), "Warden scoped advice missing"): return
			if not verify(driver.plans.knight.orders.size() == 1 and driver.plans.knight.orders[0].tactic == "assault", "Warden advice must not apply new orders"): return
		elif encounter_id == "last_bell":
			var hint: Label = driver.ui.board_hint
			if not verify(hint.text == battle.encounter.planning_hint and hint.tooltip_text.contains("6 с"), "Last Bell scoped advice missing"): return
			if not verify(hint.get_theme_font("font").get_string_size(hint.text, HORIZONTAL_ALIGNMENT_LEFT, -1, hint.get_theme_font_size("font_size")).x <= 401.0, "Last Bell hint must fit narrow ribbon"): return
			if not verify(driver.plans.knight.orders.size() == 1 and driver.plans.knight.orders[0].tactic == "assault", "Advice must not apply new orders"): return
			driver.show_setup()
			if not verify(hint.text == driver.ui.fallback_message and hint.tooltip_text == driver.ui.fallback_message, "Reset notice retains precedence"): return
		else:
			if not verify(driver.ui.board_hint.text == "Нажмите на приказ, чтобы изменить его." and driver.ui.board_hint.tooltip_text.contains("У каждого героя свой план"), encounter_id + " default planning guidance missing"): return
		if not verify(driver.first_wave_enemies.size() >= 1, encounter_id + " enemy roster empty"): return
		if not verify(driver.ui.preparation.position.y >= 559.0, encounter_id + " panel outside lower strip"): return
		count += 1
		await cleanup_battle(battle)

	# Verify all party sizes and live executor ownership against real battle.
	for party in [["knight"], ["ranger"], ["mage"], ["knight", "mage"], ["knight", "ranger", "mage"]]:
		var roles: Array[String] = []
		roles.assign(party)
		var battle := spawn_battle("grave_bell", roles)
		await process_frame
		var driver: Node = battle.combat_plan_controller
		if not verify(driver.plans.size() == roles.size(), "wrong party planning count"): return
		# The approved ribbon is presentation-only: one shared lower dock, a
		# translucent gradient, distinct stage materials and intact edit flow.
		var view: CanvasLayer = driver.ui
		if view.field.visible:
			view.open_plan_button.pressed.emit()
		var dock := view.preparation.get_theme_stylebox("panel") as StyleBoxTexture
		if not verify(dock != null and dock.texture is GradientTexture2D, "ribbon dock fades into the arena"): return
		var fade: Gradient = dock.texture.gradient
		if not verify(fade.sample(0.0).a < fade.sample(1.0).a and fade.sample(1.0).a < 1.0, "dock is translucent at both ends"): return
		var strike := view.start_button.get_theme_stylebox("normal") as StyleBoxTexture
		var hover := view.start_button.get_theme_stylebox("hover") as StyleBoxTexture
		var disabled := view.start_button.get_theme_stylebox("disabled") as StyleBoxTexture
		if not verify(strike != null and strike.texture is ImageTexture and hover != null and disabled != null, "B engraved primary texture"): return
		if not verify(strike.modulate_color != hover.modulate_color and strike.modulate_color != disabled.modulate_color, "B primary state feedback"): return
		var objective: Panel = battle.side_objective_panel
		if not verify(objective.visible and objective.position == Vector2(32, 145) and objective.size == Vector2(250, 108), "B compact live objective in planning"): return
		var rule := objective.get_node("D307WizardBody") as Label
		var reward := objective.get_node("D312WizardReward") as Label
		if not verify(not Rect2(rule.position, rule.size).intersects(Rect2(reward.position, reward.size)), "B objective copy must not overlap reward"): return
		var ribbon_role: String = roles[0]
		driver.resize_plan(ribbon_role, 2)
		view.refresh_board()
		var filled: Button = view.tiles[ribbon_role][0]
		var empty: Button = view.tiles[ribbon_role][2]
		if not verify(empty.visible and view.tile_stages[ribbon_role][2].visible, "visible add-stage numeral"): return
		if not verify(filled.get_theme_stylebox("normal").texture != empty.get_theme_stylebox("normal").texture, "filled versus dashed add stage"): return
		if not verify(filled.get_theme_stylebox("normal").texture != filled.get_theme_stylebox("hover").texture, "hover has distinct material"): return
		if not verify(view.tile_headings[ribbon_role][0].get_theme_color("font_color").r > 0.8, "gold copy on dark stage"): return
		for row in roles:
			for tile in view.tiles[row]:
				if not verify(tile.get_global_rect().end.x <= 1280.0 and tile.get_global_rect().end.y <= 720.0, "stage within viewport"): return
		filled.pressed.emit()
		if not verify(view.detail.visible and view.current_role() == ribbon_role, "order opens native editor"): return
		view.target_button.pressed.emit()
		if not verify(view.picker.visible and driver.picking_target, "target picker remains reachable"): return
		view.cancel_button.pressed.emit()
		if not verify(view.detail.visible and not driver.picking_target, "target cancel returns to editor"): return
		view.back_button.pressed.emit()
		empty.pressed.emit()
		if not verify(view.detail.visible and driver.plans[ribbon_role].orders.size() == 3, "add stage opens editor"): return
		view.back_button.pressed.emit()
		view.remove_buttons[ribbon_role].pressed.emit()
		if not verify(view.overview.visible and driver.plans[ribbon_role].orders.size() == 2, "remove stage preserves overview"): return
		driver.plans[roles[0]].resize_orders(2)
		driver.plans[roles[0]].orders[0].condition = "time"
		driver.plans[roles[0]].orders[0].limit = 2
		view.start_button.pressed.emit()
		await create_timer(1.4).timeout
		if not verify(battle.combat_started and battle.combat_live, "normal battle failed to start"): return
		for role in roles:
			if not verify(driver.executors.has(role), "missing executor " + role): return
			if not verify(driver.executors[role].unit().plan_executor == driver.executors[role], "executor not attached"): return
		await cleanup_battle(battle)

	# The exceptional one-use order remains reachable from the classic view.
	var classic := spawn_battle("bone_patrol", ["knight"])
	await process_frame
	var classic_driver: Node = classic.combat_plan_controller
	root.get_node("RunState").set("sacrifice_order_ready", true)
	classic.sacrifice_order_unlocked = true
	classic_driver.return_to_hub()
	if not verify(classic_driver.using_classic and classic.assault_order_button.visible, "classic fallback inaccessible"): return
	if not verify(classic.sacrifice_order_button.visible, "special order inaccessible"): return
	classic_driver.show_planning()
	if not verify(not classic_driver.using_classic and classic_driver.ui.overview.visible, "cannot return to planning"): return
	await cleanup_battle(classic)

	# Actual low-floor trio is the largest V4 footprint.
	var court := spawn_battle("court_of_the_mute", ["knight", "ranger", "mage"])
	await process_frame
	var court_ui: CanvasLayer = court.combat_plan_controller.ui
	if not verify(court_ui.field.visible and not court_ui.overview.visible, "Court default must expose the low deployment floor"): return
	var court_top: float = court_ui.preparation.position.y - 5.0
	for unit in court.units:
		if not verify(unit.global_position.y + 56.0 <= court_top, "Court player/enemy markers remain visible"): return
	court_ui.open_plan_button.pressed.emit()
	if not verify(court_ui.overview.visible and court_ui.tiles.size() == 3, "Court offers the full trio plan"): return
	court_ui.field_button.pressed.emit()
	if not verify(court_ui.field.visible and not court_ui.overview.visible, "Court can clear the floor again"): return
	await cleanup_battle(court)

	# The existing Iron Wall encounter must preserve re-planning for survivors.
	var waves := spawn_battle("iron_wall", ["knight", "ranger", "mage"])
	await process_frame
	var wave_driver: Node = waves.combat_plan_controller
	wave_driver.plans.knight.resize_orders(2)
	wave_driver.plans.knight.orders[0].condition = "time"
	wave_driver.plans.knight.orders[0].limit = 12
	wave_driver.plans.knight.orders[1].tactic = "hunt"
	wave_driver.start_planned_battle()
	await create_timer(1.4).timeout
	if not verify(waves.combat_live, "iron wall intro failed"): return
	# Controlled transition via the actual executor (not a natural timed run).
	wave_driver.ui.update_live(0.0)
	var wave_executor: RefCounted = wave_driver.executors.knight
	if not verify(wave_executor.advance("time"), "wave I controlled order change failed"): return
	wave_driver.ui.update_live(0.0)
	if not verify(wave_driver.ui.hud.notice_panel.visible and wave_driver.ui.notice_text.contains("II Охота"), "wave I transition must be visible"): return
	var first: Array[BattleUnit] = []
	for unit in waves.units:
		if unit.team == 1 and unit.alive:
			first.append(unit)
	for enemy in first:
		if enemy.alive:
			enemy.take_damage(enemy.hp + 10000.0)
		await process_frame
	if not verify(waves.wave_intermission, "iron wall wave break did not begin"): return
	if not verify(wave_driver.ui.hud_stages.is_empty() and wave_driver.ui.notice_text.is_empty() and wave_driver.ui.notice_time == 0.0 and not wave_driver.ui.hud.notice_panel.visible and not wave_driver.ui.hud.visible, "wave I HUD state must clear at intermission"): return
	if not verify(wave_driver.ui.field.visible and wave_driver.hybrid.visible and wave_driver.ui.open_plan_button.is_visible_in_tree(), "wave break did not offer replanning"): return
	for hero in waves.units:
		if hero.team == 0 and hero.alive:
			if not verify(hero.plan_executor == null, "stale wave-I executor blocks classic wave-II orders"): return
	wave_driver.return_to_hub()
	if not verify(wave_driver.using_classic, "cannot choose classic commands between waves"): return
	wave_driver.show_planning()
	if not verify(not wave_driver.using_classic and wave_driver.ui.overview.visible, "cannot replan after classic wave selection"): return
	wave_driver.start_planned_battle()
	await create_timer(1.4).timeout
	if not verify(waves.battle_wave_index == 2 and waves.combat_live, "wave II did not begin"): return
	wave_driver.ui.update_live(0.0)
	if not verify(wave_driver.ui.hud_stages.get("knight", -1) == 0 and wave_driver.ui.notice_text.is_empty() and not wave_driver.ui.hud.notice_panel.visible, "wave II starts at I without a false transition"): return
	print("UX07_WAVE_HUD_PASS: real wave I transition, intermission reset, wave II initial stage")
	# This run ends mid-wave, before the usual end-of-battle ambience fade.
	waves.process_mode = Node.PROCESS_MODE_DISABLED
	var voices: Array[AudioStreamPlayer] = []
	voices.assign(waves.find_children("*", "AudioStreamPlayer", true, false))
	await root.get_node("SoundDirector").release_for_exit(voices)
	await cleanup_battle(waves)

	print("COMBAT_PLANNING_CAMPAIGN_NATIVE_PASS: %d encounters + solo/duo/trio + special fallback + two-wave handoff" % count)
	quit(0)
