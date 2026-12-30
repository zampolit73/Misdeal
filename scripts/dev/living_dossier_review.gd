extends SceneTree

const DIR := "/tmp/folio/"
var dossier: Control
var state: Node

func _initialize() -> void:
	create_timer(43.0).timeout.connect(func(): quit(1))
	call_deferred("run")

func tick() -> void:
	await process_frame
	await RenderingServer.frame_post_draw

func snapshot() -> Dictionary:
	return {"party":state.party_roles.duplicate(), "hp":state.party_hp_bonus, "gold":state.gold,
		"items":state.artifact_ids.duplicate(), "upgrades":state.hero_upgrade_ids.duplicate(),
		"knight":state.get_effective_hero_stats("knight"), "ranger":state.get_effective_hero_stats("ranger"),
		"mage":state.get_effective_hero_stats("mage")}

func save_still(key: String) -> void:
	root.get_texture().get_image().save_png(DIR + key + ".png")

func press(key: Key) -> void:
	for down in [true,false]:
		var event := InputEventKey.new()
		event.keycode = key
		event.pressed = down
		root.push_input(event,true)

func click(role: String) -> void:
	var at: Vector2 = dossier.get_node("Frame/" + role + "Button").get_global_rect().get_center()
	var move := InputEventMouseMotion.new()
	move.position = at
	root.push_input(move, true)
	for down in [true, false]:
		var ev := InputEventMouseButton.new()
		ev.position = at
		ev.global_position = at
		ev.button_index = MOUSE_BUTTON_LEFT
		ev.pressed = down
		root.push_input(ev, true)
	move = InputEventMouseMotion.new()
	move.position = Vector2(50,690)
	root.push_input(move, true)

func report(role: String) -> void:
	var item := {}
	var frame := dossier.get_node("Frame")
	for key in ["HeroName","Specialization","RoleDescription","UpgradeCount","RelicCount","CommonPanel/Strength","CommonPanel/Summary0","CommonPanel/Summary1","CommonPanel/Summary2","CommonPanel/Summary3","KnightButton/RoleStatus","RangerButton/RoleStatus","MageButton/RoleStatus"]:
		item[key] = frame.get_node(key).text
	for key in ["BuildList","RelicsList","Stats"]:
		var box := frame.get_node(key) as RichTextLabel
		item[key] = box.get_parsed_text()
		print(role, " ", key, " size ", box.size, " content ", box.get_content_height())
	for key in ["Specialization","Stats","RelicSlot1","RelicSlot2","RelicSlot3"]:
		item[key+"Tip"] = frame.get_node(key).tooltip_text
	FileAccess.open(DIR+role+".json", FileAccess.WRITE).store_string(JSON.stringify(item,"  "))

func run() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	state = root.get_node("RunState")
	var fixture := load("res://scenes/dev/d413_squad_dossier_preview.tscn").instantiate() as Control
	root.add_child(fixture)
	var table := fixture.get_child(0)
	for i in 160:
		await tick()
		if table.get("squad_status") != null:
			break
	dossier = table.get("squad_status") as Control
	assert(dossier != null)
	for i in 14: await tick()
	state.add_hero_upgrade("ranger_longshot")
	state.add_hero_upgrade("mage_glass_heart")
	state.add_artifact("cracked_focus")
	state.add_artifact("blind_quiver")
	dossier.call("_select_role", "knight", false)
	await tick()
	var before := snapshot()
	for i in 264:
		match i:
			55: click("Ranger")
			127: press(KEY_3)
			201: press(KEY_1)
		await tick()
		if i in [20,98,177,254]:
			var expected := "knight" if i == 20 or i == 254 else ("ranger" if i == 98 else "mage")
			print("CHECK ",i, " ", dossier.current_role)
			assert(dossier.current_role == expected)
			report(expected)
			save_still(expected)
		root.get_texture().get_image().save_jpg(DIR + "%03d.jpg" % i, 0.963)
	assert(snapshot() == before)
	root.size = Vector2i(960, 540)
	await tick()
	state.add_hero_upgrade("knight_iron_oath")
	state.add_hero_upgrade("knight_cleaver")
	for id in ["harvest_ring", "marked_coin", "sanguine_whetstone"]: state.add_artifact(id)
	dossier.call("_select_role", "knight", false)
	for i in 5: await tick()
	var list := dossier.get_node("Frame/RelicsList") as RichTextLabel
	assert(list.get_parsed_text().contains("КРОВАВЫЙ ОСЕЛОК"))
	report("long")
	save_still("small")
	var bar := list.get_v_scroll_bar()
	print("RELIC SCROLL ", bar.visible, " ",bar.size, " ",bar.max_value)
	var cursor := list.get_global_rect().get_center()
	var move := InputEventMouseMotion.new()
	move.position = cursor
	root.push_input(move, true)
	for down in [true,false]:
		var wheel := InputEventMouseButton.new()
		wheel.button_index = MOUSE_BUTTON_WHEEL_DOWN
		wheel.position = cursor
		wheel.global_position = cursor
		wheel.pressed = down
		root.push_input(wheel, true)
	for i in 4: await tick()
	print("SCROLL WHEEL ",bar.value)
	bar.value = bar.max_value
	var build := dossier.get_node("Frame/BuildList") as RichTextLabel
	build.get_v_scroll_bar().value = build.get_v_scroll_bar().max_value
	await tick()
	save_still("end")
	assert(list.get_v_scroll_bar().value > 0.0)
	press(KEY_2)
	for i in 23:
		await tick()
		if i in [5,10,14]: save_still("turn960_%d" % i)
	assert(dossier.current_role == "ranger")
	dossier.call("_select_role","knight",false)
	for i in 4: await tick()
	press(KEY_2)
	await tick()
	press(KEY_3)
	await tick()
	press(KEY_1)
	for i in 26: await tick()
	assert(dossier.current_role=="knight")
	save_still("fast")
	state.reset_run()
	state.choose_protagonist("knight")
	dossier.call("_select_role","mage",false)
	await tick()
	report("absent")
	save_still("absent")
	state.lose_companion("mage","D413 QA")
	dossier.call("_select_role","mage",false)
	await tick()
	report("lost")
	save_still("lost")
	assert(dossier.get_node("Frame/Specialization").text == "ПОТЕРЯН")
	assert(dossier.get_node("Frame/RelicSlot1/D414ArtifactImage").texture == null)
	press(KEY_1)
	await tick()
	press(KEY_TAB)
	for i in 12: await tick()
	assert(not is_instance_valid(dossier))
	print("FOLIO_PASS")
	quit()
