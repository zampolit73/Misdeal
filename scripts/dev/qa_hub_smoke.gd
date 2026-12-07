extends SceneTree

# OPT4 native self-test: scene launcher is still completely outside the game flow.
const HUB_PATH := "res://scenes/dev/qa_hub.tscn"
const REQUIRED_GROUPS := ["ИГРА", "КАРТЫ", "СОБЫТИЯ", "TRAVEL", "БОЙ", "АНИМАЦИИ", "ИНТЕРФЕЙС", "АРХИВ"]

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var hub := (load(HUB_PATH) as PackedScene).instantiate() as Control
	if hub == null:
		_fail("QA Hub scene is not a Control")
		return
	root.add_child(hub)
	await process_frame
	if not hub.has_method("get_entries"):
		_fail("QA Hub script did not compile/load; check GDScript errors")
		return
	var entries: Array = hub.get_entries()
	if entries.size() < 70:
		_fail("QA Hub lost its authored preview entries")
		return
	var groups: Dictionary = {}
	for entry in entries:
		groups[entry["group"]] = true
		var file_path: String = entry["scene"]
		if not ResourceLoader.exists(file_path, "PackedScene"):
			_fail("QA Hub points to missing scene: " + file_path)
			return
	for required in REQUIRED_GROUPS:
		if not groups.has(required):
			_fail("QA Hub category missing: " + required)
			return
	if hub.get_node_or_null("Categories") == null or hub.get_node_or_null("DetailPanel/LaunchButton") == null:
		_fail("QA Hub navigation structure missing")
		return
	hub.call("_show_group", "БОЙ")
	await process_frame
	var list := hub.get_node("ScenePanel/SceneScroll/SceneList") as VBoxContainer
	if list.get_child_count() < 3:
		_fail("QA Hub battle category is not populated")
		return
	hub.call("_show_group", "ВСЁ")
	await process_frame
	if list.get_child_count() != hub.get_visible_entries().size():
		_fail("QA Hub current list does not match filtered entries")
		return
	hub.get_node("Search").text="Batch 02"
	hub.call("_show_group","ВСЁ")
	await process_frame
	if hub.get_visible_entries().size()!=1:
		_fail("QA Hub search must find the complete Batch02 preview")
		return
	hub.get_node("Search").text = "diversity42"
	hub.call("_show_group", "БОЙ")
	await process_frame
	var armory: Array = hub.get_visible_entries()
	if armory.size() != 3:
		_fail("Armory choice must preserve three QA comparisons")
		return
	var expected := ["diversity42:armory_original_b", "diversity42:armory_original_a", "diversity42:armory_original_c"]
	for i in range(expected.size()):
		var row: Dictionary = armory[i]
		if row["id"] != expected[i] or row["variants"].size() != 2 or ("ВЫБРАНО" in row["title"]) != (i == 0):
			_fail("Armory choice must lead with selected B, retaining A/C and both layouts")
			return
	if not "110°" in armory[0]["title"]:
		_fail("Armory owner-selected mechanic must be 110 degrees")
		return
	hub.get_node("Search").text = "diversity44"
	hub.call("_show_group", "БОЙ")
	await process_frame
	var directional: Array = hub.get_visible_entries()
	if directional.size() != 1 or directional[0].id != "diversity44:armory_contact_b" or directional[0].variants.size() != 2:
		_fail("Directional candidate must have its own route and two formations")
		return
	hub.get_node("Search").text = "diversity45"
	hub.call("_show_group", "БОЙ")
	await process_frame
	var arenas: Array = hub.get_visible_entries()
	if arenas.size() != 3:
		_fail("Armory arena comparison must retain A/B/C")
		return
	for i in range(3):
		if arenas[i].id != "diversity45:armory_arena_"+["b","a","c"][i] or arenas[i].variants.size() != 2 or ("ВЫБРАНО" in arenas[i].title) != (i == 0):
			_fail("Armory arena choice must lead with selected forge B, retaining A/C and both formations")
			return
	hub.get_node("Search").text = "diversity472"
	hub.call("_show_group", "БОЙ")
	await process_frame
	var forge: Array = hub.get_visible_entries()
	if forge.size() != 1 or forge[0].id != "diversity472:armory_forge_living" or forge[0].variants.size() != 2 or not forge[0].isolated:
		_fail("Living forge must have a separate isolated route and both formations")
		return
	hub.get_node("Search").text = "diversity49"
	hub.call("_show_group", "БОЙ")
	await process_frame
	var manual: Array = hub.get_visible_entries()
	if manual.size()!=4:
		_fail("Manual Armory campaign must have two starts and two independent resume entries")
		return
	for i in range(4):
		var row: Dictionary=manual[i]
		if row.armory_campaign_slot!=(3 if i<2 else 4) or bool(row.get("armory_campaign_resume",false)) != (i%2==1) or bool(row.get("isolated",false)):
			_fail("Manual campaign slot/resume/profile mode mismatch")
			return
		if i%2==0 and row.variants.size()!=4:
			_fail("Manual Armory start must offer both layouts and pressure fixtures")
			return
	hub.get_node("Search").text = "diversity411"
	hub.call("_show_group", "КАРТЫ")
	await process_frame
	var card_art: Array = hub.get_visible_entries()
	if card_art.size()!=1 or card_art[0].id!="diversity411:armory_card_art" or not card_art[0].isolated:
		_fail("Armory card candidates must have their own isolated gallery")
		return
	hub.get_node("Search").text = "diversity412"
	hub.call("_show_group", "БОЙ")
	await process_frame
	var registered_routes: Array = hub.get_visible_entries()
	if registered_routes.size()!=2 or registered_routes[0].id!="diversity412:armory_registered_3" or registered_routes[1].id!="diversity412:armory_registered_3_resume" or not registered_routes[0].armory_registered or not registered_routes[1].armory_registered:
		_fail("Independent registered Armory start and resume routes missing")
		return
	hub.get_node("Search").text = "diversity50"
	hub.call("_show_group", "БОЙ")
	await process_frame
	var kennels_arenas: Array = hub.get_visible_entries()
	if kennels_arenas.size()!=3:
		_fail("Kennels original role arena review needs all three exact backgrounds")
		return
	for i in range(3):
		var row: Dictionary = kennels_arenas[i]
		if row.id!="diversity50:kennels_arena_"+["b","a","c"][i] or not row.isolated or row.variants.size()!=2 or (("ВЫБРАНО" in row.title)!=(i==0)):
			_fail("Kennels arena review must lead with the owner-selected B and retain A/C and both layouts")
			return
	hub.get_node("Search").text = "diversity52"
	hub.call("_show_group", "БОЙ")
	await process_frame
	var kennels_living: Array = hub.get_visible_entries()
	if kennels_living.size()!=1 or kennels_living[0].id!="diversity52:kennels_courtyard_living" or not kennels_living[0].isolated or kennels_living[0].variants.size()!=2:
		_fail("Selected living Kennels route must be separate and retain both layouts")
		return
	hub.get_node("Search").text = "diversity55"
	hub.call("_show_group", "БОЙ")
	await process_frame
	var kennels_manual: Array = hub.get_visible_entries()
	if kennels_manual.size()!=4:
		_fail("Kennels trial requires two starts and two resume entries")
		return
	for i in range(4):
		var row: Dictionary=kennels_manual[i]
		if row.kennels_campaign_slot!=(3 if i<2 else 4) or bool(row.get("kennels_campaign_resume",false))!=(i%2==1) or bool(row.get("isolated",false)) or (i%2==0 and row.variants.size()!=4):
			_fail("Kennels campaign profile, slot/resume or pressure options invalid")
			return
	hub.get_node("Search").text = "diversity510"
	hub.call("_show_group", "БОЙ")
	await process_frame
	var kennels_registered: Array = hub.get_visible_entries()
	if kennels_registered.size()!=4:
		_fail("Registered Kennels needs two start and two resume entries")
		return
	for i in range(4):
		var row: Dictionary = kennels_registered[i]
		var expected_registered := "diversity510:kennels_registered_"+str(3 if i<2 else 4)+("_resume" if i%2==1 else "")
		if row.id!=expected_registered or not row.kennels_registered or bool(row.get("kennels_campaign_resume",false))!=(i%2==1):
			_fail("Registered Kennels route mismatch")
			return
	hub.get_node("Search").text = "diversity58"
	hub.call("_show_group","БОЙ")
	await process_frame
	var kennels_pressure: Array = hub.get_visible_entries()
	if kennels_pressure.size() != 2:
		_fail("Kennels tuning requires two separate pressure routes")
		return
	for i in range(2):
		var percent := 25 if i == 0 else 50
		var row: Dictionary = kennels_pressure[i]
		if row.id != "diversity58:kennels_hp_"+str(percent) or not row.isolated or row.variants.size()!=2:
			_fail("Kennels pressure route missing or not isolated")
			return
	print("OPT4_QA_HUB_PASS: ", entries.size(), " live F6 routes; all categories, paths and controls valid")
	hub.queue_free()
	await process_frame
	quit(0)

func _fail(message: String) -> void:
	push_error("OPT4_QA_HUB_FAIL: " + message)
	quit(1)
