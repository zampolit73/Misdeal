extends SceneTree
const DIR := "/tmp/vellum/"
var state: Node
var scene: Control
var sheet: Control

func _initialize() -> void:
	create_timer(65).timeout.connect(func(): quit(1))
	call_deferred("run")

func tick() -> void:
	await process_frame
	await RenderingServer.frame_post_draw

func snap(name: String) -> void:
	root.get_texture().get_image().save_png(DIR+name+".png")

func move(i: int) -> void:
	var event := InputEventMouseMotion.new()
	event.position = sheet.get_node("Option%d"%i).get_global_rect().get_center() if i>=0 else Vector2(50,661)
	event.global_position = event.position
	root.push_input(event,true)

func key(code: Key) -> void:
	for down in [true,false]:
		var event := InputEventKey.new()
		event.keycode = code
		event.pressed = down
		root.push_input(event,true)

func open(roles: int, ids: Array[String]) -> void:
	if is_instance_valid(scene):
		scene.queue_free()
		await tick()
	state.reset_run()
	state.choose_protagonist("knight")
	if roles >= 2: state.recruit_companion("ranger","review")
	if roles >= 3: state.recruit_companion("mage","review")
	state.active_card_id = "grave_bell"
	state.gold = 37
	state.current_major_upgrade_offer_ids.assign(ids)
	assert(state.is_major_upgrade_due_for_active_card())
	scene = load("res://scenes/reward/reward.tscn").instantiate() as Control
	root.add_child(scene)
	sheet = scene.get_node("HeroDevelopment")
	move(-1)
	print("OFFER ", scene.reward_mode, " ", scene.option_ids)
	assert(scene.reward_mode == "major_upgrade")

func read_cards(label: String) -> void:
	var info := {}
	for i in 3:
		var option := sheet.get_node_or_null("Option%d"%i) as Button
		if option == null: continue
		var content := [scene.option_ids[i],option.accessibility_description]
		for path in ["Role","Title","Effect0","Effect1","Effect2"]:
			var line := option.get_node_or_null(path) as Label
			if line != null: content.append(line.text)
		info[i] = content
	FileAccess.open(DIR+label+".json",FileAccess.WRITE).store_string(JSON.stringify(info,"  "))

func run() -> void:
	state = root.get_node("RunState")
	await tick()
	await open(3,["knight_executioner","ranger_longshot","mage_glass_heart"])
	for i in 154:
		match i:
			33: move(0)
			65: move(1)
			99: move(2)
			133: move(-1)
		await tick()
		if i == 28:
			snap("ready")
			read_cards("offer")
		if i == 90:
			snap("ranger")
			assert(sheet.get_node("Forecast").get("_shown") == 1)
		if i == 121:
			snap("mage")
			assert(sheet.get_node("Forecast").get("_shown") == 2)
		root.get_texture().get_image().save_jpg(DIR+"%03d.jpg"%i,0.95)
	assert(state.hero_upgrade_ids.is_empty())
	assert(state.gold==37)
	sheet.get_node("Option1").grab_focus()
	for i in 8: await tick()
	snap("keyboard")
	assert(sheet.get_node("Forecast").get("_shown") == 1)
	key(KEY_F)
	for i in 10: await tick()
	snap("detail")
	print("DETAIL ",is_instance_valid(scene.get("_details")))
	assert(is_instance_valid(scene.get("_details")))
	key(KEY_ESCAPE)
	for i in 12: await tick()
	root.size = Vector2i(960,540)
	await tick()
	await open(1,["knight_iron_oath","knight_executioner","knight_cleaver"])
	for i in 26: await tick()
	snap("solo")
	read_cards("solo")
	await open(3,["knight_cleaver","ranger_beast_trail","mage_wildfire"])
	for i in 26: await tick()
	snap("long")
	read_cards("long")
	await open(2,["knight_iron_oath","ranger_arrowstorm"])
	for i in 26: await tick()
	snap("pair")
	read_cards("pair")
	await open(1,["knight_executioner"])
	for i in 26: await tick()
	snap("single")
	read_cards("single")
	sheet.set_locked(true,0)
	for i in 5: await tick()
	snap("locked")
	assert(sheet.get_node("Option0").disabled)
	sheet.set_locked(false)
	assert(not sheet.get_node("Option0").disabled)
	assert(state.hero_upgrade_ids.is_empty())
	state.current_bonus_upgrade_offer_ids.assign(["knight_cleaver"])
	scene.call("_setup_bonus_upgrade_reward")
	for i in 12: await tick()
	assert(scene.reward_mode == "bonus_upgrade")
	assert(scene.get_node("HeroDevelopment/Forecast").get("_shown") == 0)
	assert(state.hero_upgrade_ids.is_empty() and state.gold == 37)
	snap("bonus")
	await open(3,["knight_iron_oath","ranger_arrowstorm","mage_overload"])
	for i in 16: await tick()
	move(2)
	for i in 10: await tick()
	snap("overload")
	state.last_battle_won = true
	current_scene = scene
	var last := sheet.get_node("Option2") as Button
	last.pressed.emit()
	for i in 6: await tick()
	print("CLAIM ",state.hero_upgrade_ids)
	assert(state.hero_upgrade_ids.size()==1 and state.has_hero_upgrade("mage_overload"))
	for i in 132:
		await tick()
		if current_scene != null and current_scene != scene: break
	assert(current_scene != null and current_scene != scene)
	print("ROUTE ", current_scene.scene_file_path)
	assert(current_scene.scene_file_path == "res://scenes/table/table.tscn")
	# Allow the table transition and its entry audio to finish before teardown.
	for i in 130:
		await tick()
		if i > 44 and current_scene.call("can_open_table_modal"): break
	assert(current_scene.call("can_open_table_modal"))
	assert(state.hero_upgrade_ids.size()==1 and state.has_hero_upgrade("mage_overload"))
	snap("return")
	print("TABLE_READY")
	call_deferred("finish_capture")

func finish_capture() -> void:
	for i in 36: await tick()
	unload_current_scene()
	for i in 36: await tick()
	await root.get_node("SoundDirector").release_for_exit()
	print("SPREAD_PASS")
	quit()
