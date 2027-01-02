extends SceneTree
## Run with --fixed-fps 30 and an isolated XDG_DATA_HOME under /tmp.
## Headless exercises both full decks. A window records representative live PNGs.
const BATTLE := "res://scenes/battle/battle.tscn"
const ROAD := "res://scenes/dev/act2_southern_road_deck.tscn"
const TRIO := ["knight", "ranger", "mage"]
const CAPTURES := {
	"grave_bell": TRIO, "iron_wall": TRIO, "court_of_the_mute": TRIO,
	"bone_warden": ["mage"], "act2_false_receipt": ["ranger", "knight"],
	"act2_watchtower_whistle": ["ranger"], "act2_gart_xiii": TRIO,
}
var output := ""
var native := false
var failed := false
var state: Node
var encounter := ""
var mounts := [0, 0]

func _initialize() -> void:
	_run.call_deferred()

func _check(ok: bool, note: String) -> bool:
	if not ok:
		failed = true
		push_error("HYBRID_FAIL %s %s" % [encounter, note])
	return ok

func _wait(frames: int) -> void:
	for i in frames:
		await process_frame
		if not native:
			RenderingServer.frame_post_draw.emit()

func _shot(label: String) -> void:
	if not native:
		return
	await RenderingServer.frame_post_draw
	var file := output.path_join(encounter + "_" + label + ".png")
	var image := root.get_texture().get_image()
	_check(image.get_size() == root.size and image.save_png(file) == OK, file)
	await process_frame

func _click(button: Button, action: String) -> bool:
	if not _check(is_instance_valid(button) and button.is_visible_in_tree() and not button.disabled, action + " enabled"):
		return false
	var box := button.get_global_transform_with_canvas() * Rect2(Vector2.ZERO, button.size)
	if not _check(Rect2(0, 0, 1280, 720).encloses(box), action + " bounds " + str(box)):
		return false
	var motion := InputEventMouseMotion.new()
	motion.position = box.get_center()
	root.push_input(motion, true)
	var hit := root.gui_get_hovered_control()
	if not _check(hit == button, action + " pointer intercepted by " + str(hit)):
		return false
	for down in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.position = motion.position
		event.global_position = event.position
		event.pressed = down
		root.push_input(event, true)
		await _wait(1)
	return true

func _edit(plan: Node, role: String) -> void:
	var ui: CanvasLayer = plan.ui
	var hud: Control = plan.hybrid
	var orders: Array = plan.plans[role].copy_orders()
	if not await _click(hud.slots[role][0], "order I"):
		return
	_check(ui.detail.visible and not hud.is_visible_in_tree() and ui.current_role() == role, "detail")
	await _shot("editor")
	if not await _click(ui.target_button, "target") or not await _click(ui.cancel_button, "cancel"):
		return
	if not await _click(ui.back_button, "back"):
		return
	_check(plan.plans[role].copy_orders() == orders, "picker round trip changed plan")
	if not await _click(hud.slots[role][1], "add II"):
		return
	_check(ui.detail.visible and ui.slot == 1 and plan.plans[role].orders.size() == 2, "second stage")
	ui.tactic.select(1)
	ui.tactic.item_selected.emit(1)
	if not await _click(ui.back_button, "save"):
		return
	_check(plan.plans[role].orders[1].tactic == "defense", "second order saved")
	if not await _click(ui.open_plan_button, "matrix"):
		return
	_check(ui.overview.visible, "full order board")
	if not await _click(ui.field_button, "field"):
		return
	_check(ui.field.visible and plan.plans[role].orders[1].tactic == "defense", "field round trip")

func _launch(battle: Control, wave: int) -> void:
	var plan: Node = battle.combat_plan_controller
	var hud: Control = plan.hybrid
	var selector: CanvasLayer = battle.tempo.selector
	_check(hud.is_visible_in_tree() and hud.collapse <= 0.01 and not selector.visible, "expanded")
	var voice := hud.crown.get_node("PreparationVoice") as Label
	var line: String = battle.encounter.wave_intermission_wizard_line if wave == 2 else battle.encounter.wizard_line
	if wave == 1 and (line == battle.encounter.card_text or encounter == "act2_two_uniforms"):
		_check(not voice.text.is_empty() and voice.text != line, "separate opening and briefing")
	else:
		_check(voice.text == line, "authored line")
	_check(voice.visible == (not voice.text.is_empty()), "no empty voice")
	if voice.visible:
		var width := voice.get_theme_font("font").get_string_size(voice.text, HORIZONTAL_ALIGNMENT_LEFT, -1, voice.get_theme_font_size("font_size")).x
		_check(width <= voice.size.x and voice.get_theme_font_size("font_size") >= 15, "opening width %s" % width)
		_check(voice.mouse_filter == Control.MOUSE_FILTER_IGNORE and not voice.get_global_rect().intersects(plan.ui.field_hint.get_global_rect()), "hint stays accessible")
		_check(not voice.get_rect().intersects(hud.crown.get_node("Encounter").get_rect()), "title clear")
	var expected := {}
	for role in plan.ui.hero_roles:
		expected[role] = plan.plans[role].copy_orders()
		if not _check(hud.cards.has(role) and hud.cards[role].is_visible_in_tree(), "card " + str(role)):
			return
	await _shot("plan%d" % wave)
	if not await _click(hud.start_button, "launch"):
		return
	var folding := false
	for i in 105:
		if not folding and hud.collapse > 0.25 and hud.collapse < 0.8:
			folding = true
			if encounter == "grave_bell":
				await _shot("fold")
		if battle.combat_live and hud.collapse >= 0.99:
			break
		await _wait(1)
	if not _check(battle.combat_live and battle.battle_wave_index == wave and selector.visible, "live wave %d" % wave):
		return
	_check(not voice.is_visible_in_tree(), "opening remains off in combat")
	_check(folding and hud.is_visible_in_tree() and hud.collapse >= 0.99, "animated fold")
	for role in expected:
		if not _check(plan.executors.has(role) and plan.executors[role].orders == expected[role]
				and plan.executors[role].wave == wave, "live orders " + str(role)):
			return
		var portrait: Control = hud.cards[role]
		var hero: Node = plan.executors[role].unit()
		_check(not hero.name_label.is_visible_in_tree() and not hero.health_bar.is_visible_in_tree(), "duplicate ally captions " + role)
		_check(portrait.get_node("Pendant").is_visible_in_tree() and portrait.get_node("LiveOrder").is_visible_in_tree(), "medallion hidden " + role)
		_check(portrait._data.hero == plan.role_name(role) and portrait._data.max_hp == hero.max_hp and not portrait._health.is_empty(), "identity and HP " + role)
	if encounter in ["grave_bell", "iron_wall", "act2_false_receipt"]:
		for index in [1, 2, 0]:
			if not await _click(selector.buttons[index], "speed " + str(index)):
				return
			_check(battle.tempo.speed_index == index and selector.buttons[index].button_pressed, "speed applied")
	if native:
		await _wait(68)
		await _shot("live%d" % wave)
	if encounter == "grave_bell":
		var toggle: Button = hud.get_node("OrdersToggle")
		var ledger: Control = plan.ui.hud
		if not await _click(toggle, "show orders"):
			return
		_check(ledger.get_node("OrderRow1").is_visible_in_tree(), "expanded order list")
		_check(not ledger.get_global_rect().intersects(toggle.get_global_rect()), "order toggle covers rows")
		await _shot("orders")
		if not await _click(toggle, "fold orders"):
			return
		_check(not ledger.get_node("OrderRow1").is_visible_in_tree(), "collapsed order list")
		_check(not ledger.notice_panel.get_global_rect().intersects(toggle.get_global_rect()), "order toggle covers notification")

func _waves(battle: Control) -> void:
	# The two Iron Wall waves play naturally. Other headless cases check
	# the real transition using controlled enemy deaths, not a balance trial.
	if encounter != "iron_wall":
		for actor in battle.units:
			if actor.team == 1 and actor.alive:
				actor.take_damage(actor.hp + 10000.0)
	for i in 1500:
		if battle.wave_intermission or battle.battle_finished:
			break
		await _wait(1)
	if not _check(battle.wave_intermission, "intermission reached"):
		return
	await _wait(36)
	var plan: Node = battle.combat_plan_controller
	_check(plan.executors.is_empty() and not plan.ui.hero_roles.is_empty(), "detached first wave")
	if not battle.encounter.wave_intermission_wizard_line.is_empty():
		_check(plan.hybrid.crown.get_node("PreparationVoice").text == battle.encounter.wave_intermission_wizard_line, "intermission line")
		_check(plan.hybrid.crown.get_node("SealText").text != battle.encounter.wave_intermission_wizard_line, "no second copy")
	if not battle.encounter.second_wave_hint.is_empty() and battle.encounter.second_wave_planning_hint.is_empty():
		_check(plan.ui.field_hint.text == battle.encounter.second_wave_hint, "authored wave hint")
	var hint: String = plan.ui.field_hint.text
	plan.ui._preview_quick("hunt")
	_check(plan.ui.field_hint.text == hint and not hint.is_empty(), "no preview based on defeated enemies")
	print("HYBRID_WAVE ", encounter)
	await _launch(battle, 2)
	if failed or encounter != "iron_wall":
		return
	for i in 1800:
		if battle.battle_finished:
			break
		await _wait(1)
	await _wait(16)
	if not _check(battle.battle_finished and not plan.hybrid.is_visible_in_tree() and not battle.tempo.selector.visible, "result"):
		return
	await _shot("result")
	if not await _click(plan.review_button, "after-action report"):
		return
	if not _check(is_instance_valid(plan.review_dialog), "report opens"):
		return
	await _click(plan.review_dialog.close_button, "close report")
	_check(not is_instance_valid(plan.review_dialog) and not plan.hybrid.is_visible_in_tree(), "back to result")

func _exercise(battle: Control, roles: Array) -> void:
	await _wait(2)
	if encounter == "bone_warden":
		var skip := InputEventKey.new()
		skip.keycode = KEY_ESCAPE
		skip.pressed = true
		root.push_input(skip, true)
		await _wait(2)
	var plan: Node = battle.combat_plan_controller
	if not _check(battle._registered_encounter_id() == encounter and is_instance_valid(plan) and is_instance_valid(plan.hybrid), "planner on registered battle"):
		return
	_check(plan.hybrid.cards.size() == roles.size() and plan.plans.size() == roles.size(), "party size")
	if encounter in ["grave_bell", "act2_false_receipt"]:
		await _edit(plan, roles[0])
		if failed:
			return
	if encounter == "grave_bell":
		plan.PRESETS.apply(plan.plans, "staged")
		plan.ui.refresh()
		await _wait(2)
	await _launch(battle, 1)
	if not failed and battle.encounter.has_second_wave() and (not native or encounter == "iron_wall"):
		await _waves(battle)

func _case(id: String, road_card: Dictionary = {}) -> void:
	if failed or (native and not CAPTURES.has(id)):
		return
	encounter = id
	var roles: Array = CAPTURES.get(id, TRIO)
	if native:
		root.size = Vector2i(960, 540) if id in ["act2_false_receipt", "bone_warden", "court_of_the_mute"] else Vector2i(1280, 720)
		await _wait(2)
	seed(713)
	state.reset_run()
	_check(state.choose_protagonist(roles[0]), "protagonist")
	for role in roles.slice(1):
		_check(state.recruit_companion(role, "Hybrid QA"), "companion")
	var host: Control
	var battle: Control
	if road_card.is_empty():
		var card: Resource = state.get_card(id)
		state.active_card_id = id
		state.select_encounter(card.target_path)
		state.combat_formation_by_card[id] = 0
		var scene := "res://scenes/battle/cursed_armory/battle.tscn" if id == "cursed_armory" else BATTLE
		host = load(scene).instantiate()
		root.add_child(host)
		battle = host
	else:
		host = load(ROAD).instantiate()
		root.add_child(host)
		host.route.setup(713)
		host.route.active = road_card
		host._show_card()
		host.start_battle()
		battle = host.battle
	if _check(is_instance_valid(battle), "battle mounted"):
		await _exercise(battle, roles)
		if not failed:
			mounts[0 if road_card.is_empty() else 1] += 1
			print("HYBRID_CASE ", id, " ", roles, " ", root.size)
	for player in host.find_children("*", "AudioStreamPlayer", true, false):
		player.stop()
		player.stream = null
	host.queue_free()
	await _wait(2)

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.is_empty() or not args[0].is_absolute_path() or not OS.get_user_data_dir().simplify_path().begins_with("/tmp/"):
		push_error("Use a separate /tmp profile and pass an absolute output folder")
		quit(2)
		return
	output = args[0]
	DirAccess.make_dir_recursive_absolute(output)
	native = DisplayServer.get_name() != "headless"
	state = root.get_node("RunState")
	var ids: Array = state.ACT1_CARD_IDS.duplicate()
	ids.append(state.BOSS_CARD_ID)
	for id in ids:
		var card: Resource = state.get_card(id)
		if card.resolution_type == "combat":
			await _case(id)
	var route: Script = load("res://scripts/core/act2_southern_road_run.gd")
	var cards: Array = route.CATALOG.data.duplicate()
	cards.append(route.BOSS)
	for card: Dictionary in cards:
		if card.has("fight"):
			await _case(card.id, card)
	await root.get_node("SoundDirector").release_for_exit()
	var until := Time.get_ticks_msec() + 250
	while Time.get_ticks_msec() < until:
		await process_frame
	_check(mounts == ([4, 3] if native else [23, 22]), "roster " + str(mounts))
	if not failed:
		print("HYBRID_PASS native=", native, " act1=", mounts[0], " act2=", mounts[1])
	quit(1 if failed else 0)
