extends SceneTree
## Exercise actual F6 launch and viewport pointer input, not direct calls to
## the battle or planning controller. Native mode can additionally capture.
const HUB := "res://scenes/dev/qa_hub.tscn"
var session: Node
var entries := {}
var checks := 0
var failures := 0
var output := ""

func _initialize() -> void:
	_run.call_deferred()

func _frame() -> void:
	await process_frame
	if DisplayServer.get_name() == "headless":
		RenderingServer.frame_post_draw.emit()
	else:
		await RenderingServer.frame_post_draw

func _check(ok: bool, message: String) -> bool:
	checks += 1
	if not ok:
		failures += 1
		push_error("QA_BATTLE_INPUT_FAIL: "+message)
	return ok

func _wait_scene(path: String) -> Node:
	for i in range(300):
		await _frame()
		if is_instance_valid(current_scene) and current_scene.scene_file_path == path:
			await _frame()
			return current_scene
	return null

func _battle(scene: Node) -> Control:
	if scene.has_method("_on_fight_pressed") and "combat_plan_controller" in scene:
		return scene as Control
	for child in scene.get_children():
		var found := _battle(child)
		if found != null:
			return found
	return null

func _click(button: Button, context: String) -> bool:
	if not _check(is_instance_valid(button) and button.is_visible_in_tree() and not button.disabled,context+" visible and enabled"):
		return false
	var point := button.get_global_rect().get_center()
	var motion := InputEventMouseMotion.new()
	motion.position = point
	root.push_input(motion,true)
	await _frame()
	var hit := root.gui_get_hovered_control()
	if not _check(hit == button,context+" actual pointer reaches button, not "+str(hit)):
		return false
	var press := InputEventMouseButton.new()
	press.button_index = MOUSE_BUTTON_LEFT
	press.position = point
	press.pressed = true
	root.push_input(press,true)
	await _frame()
	var release := press.duplicate() as InputEventMouseButton
	release.pressed = false
	root.push_input(release,true)
	await _frame()
	return true

func _key(code: Key) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = true
	root.push_input(event,true)
	await _frame()

func _capture(stem: String) -> void:
	if output.is_empty():
		return
	var img := root.get_texture().get_image()
	_check(img != null and img.get_size() == Vector2i(1280,720),"native exact framebuffer")
	if img != null:
		_check(img.save_png(output.path_join(stem+".png")) == OK,"native screenshot written")

func _case(route: String, roles: Array, classic: bool, formation: int) -> void:
	var entry: Dictionary = entries[route].duplicate(true)
	entry.variant = formation
	seed(713)
	_check(session.launch_entry(entry,{"roles":roles,"gold":200,"upgrades":false,"recruitment":true}),"F6 launch "+route)
	var scene := await _wait_scene(entry.scene)
	if not _check(is_instance_valid(scene),"scene loaded "+route):
		return
	var battle := _battle(scene)
	if not _check(is_instance_valid(battle) and is_instance_valid(battle.combat_plan_controller),"real battle/planner "+route):
		return
	var ui: CanvasLayer = battle.combat_plan_controller.ui
	_check(not session.panel.visible and not session.hidden_panel,"toolbar automatically hidden, not manually toggled "+route)
	await _key(KEY_F11)
	await _key(KEY_F11)
	_check(not session.panel.visible and not session.hidden_panel,"F11 cannot re-cover battle controls")
	var stem := route.replace(":","_")+"_"+str(formation)
	if ui.field.visible:
		_capture(stem+"_field")
		if not await _click(ui.open_plan_button,route+" open plan"):
			return
	_check(ui.overview.visible,"actual overview visible")
	_capture(stem+"_overview")
	if route.begins_with("diversity34:"):
		for actor: BattleUnit in battle.units:
			if actor.team == 1:
				_check(battle.combat_plan_controller.enemy_label(actor) == actor.name_label.text,"authored target name "+route)
		if not await _click(ui.tiles[roles[0]][0],route+" order editor"):
			return
		_check(ui.detail.visible,"actual order editor")
		if not await _click(ui.target_button,route+" target picker"):
			return
		_check(ui.picker.visible,"actual target picker")
		if not await _click(ui.cancel_button,route+" target cancel"):
			return
		_check(ui.detail.visible,"cancel resumes editor")
		if not await _click(ui.back_button,route+" back to plan"):
			return
		_check(ui.overview.visible,"back to overview")
	if classic:
		var classic_button: Button
		for item in ui.overview.get_children():
			if item is Button and item.text == "Классика":
				classic_button = item
		if not await _click(classic_button,route+" classic"):
			return
		_check(battle.combat_plan_controller.using_classic,"ordinary classic preparation selected")
		_capture(stem+"_classic")
		if not await _click(battle.fight_button,route+" classic fight"):
			return
	else:
		if not await _click(ui.start_button,route+" start"):
			return
	_check(battle.combat_started,"actual combat started from pointer "+route)
	for i in range(360):
		if battle.combat_live or battle.battle_finished:
			break
		await _frame()
	_check(battle.combat_live or battle.battle_finished,"combat live after authoritative intro "+route)
	_capture(stem+"_combat")
	await _key(KEY_F9)
	var replay := await _wait_scene(entry.scene)
	if not _check(is_instance_valid(replay),"F9 reopens "+route):
		return
	var replay_battle := _battle(replay)
	_check(is_instance_valid(replay_battle) and not replay_battle.combat_started and not session.panel.visible,"replayed preparation remains accessible")
	await _key(KEY_F10)
	_check(is_instance_valid(await _wait_scene(HUB)),"F10 returns to hub "+route)

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if not args.is_empty():
		output = args[0]
		if DisplayServer.get_name() == "headless":
			quit(1)
			return
		DirAccess.make_dir_recursive_absolute(output)
	root.size = Vector2i(1280,720)
	change_scene_to_file(HUB)
	var hub := await _wait_scene(HUB)
	if hub == null:
		quit(1)
		return
	session = hub.session
	for row in hub.get_entries():
		entries[row.id] = row
	# Actual compact field view, both mechanical variants, normal Act I
	# classic mode, and a nested Battle under the Act II road controller.
	for spec in [
		["diversity34:kennels_pair_b",["knight","ranger","mage"],false,0],
		["diversity34:kennels_pair_c",["knight","ranger","mage"],false,1],
		["card:graveyard_ambush",["knight"],true,0],
		["road_battle:act2_closing_market",["knight","ranger","mage"],false,0],
	]:
		if not _check(entries.has(spec[0]),"route exists "+str(spec[0])):
			continue
		await _case(spec[0],spec[1],spec[2],spec[3])
		if failures > 0:
			break
	# Nonbattle navigation is restored without the player toggling F11.
	if failures == 0:
		var entry: Dictionary = entries["diversity32:kennels_hound_b"]
		_check(session.launch_entry(entry,{}),"nonbattle launch")
		_check(is_instance_valid(await _wait_scene(entry.scene)) and session.panel.visible,"nonbattle toolbar restored")
		await _key(KEY_F10)
		_check(is_instance_valid(await _wait_scene(HUB)),"nonbattle navigation")
	print("QA_BATTLE_INPUT_RESULT checks=%d failures=%d native=%s" % [checks,failures,not output.is_empty()])
	quit(0 if failures == 0 else 1)
