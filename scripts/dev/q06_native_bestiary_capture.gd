extends SceneTree

var failures: Array[String] = []
var observations: Array[Dictionary] = []
var output := ""


func _initialize() -> void:
	call_deferred("_run")


func _check(ok: bool, message: String) -> void:
	if not ok:
		failures.append(message)
		push_error("Q06_BESTIARY_FAIL: " + message)


func _capture(bestiary: Control, id: String, name: String, expected: String) -> void:
	var index: int = bestiary._enemy_ids.find(id)
	_check(index >= 0, "Missing identity " + id)
	if index < 0:
		return
	bestiary._show_page(floori(float(index) / bestiary._page_size))
	bestiary._slots[index % bestiary._page_size].pressed.emit()
	await process_frame
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	_check(image != null and image.get_size() == Vector2i(1280, 720), name + " native frame")
	if image != null:
		_check(image.save_png(output.path_join(name + ".png")) == OK, name + " save")
	_check(bestiary._title.text == expected, name + " title")
	_check((bestiary._portrait.texture != null) == (expected != "Неизвестный противник"), name + " portrait visibility")
	observations.append({"frame": name, "title": bestiary._title.text, "count": bestiary._count.text, "description": bestiary._description.text})


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 1 or DisplayServer.get_name() == "headless":
		quit(1)
		return
	output = args[0]
	root.size = Vector2i(1280, 720)
	var archive: GDScript = load("res://scripts/core/wizard_archive.gd")
	var profile: RefCounted = archive.new()
	archive.shared = profile
	profile.enemies = {"bone_warden": true}
	var screen := (load("res://scenes/archive/wizard_archive.tscn") as PackedScene).instantiate() as Control
	screen.opens_over_table = true
	root.add_child(screen)
	current_scene = screen
	await process_frame
	if screen._tabs.size() < 2:
		push_error("Q06_BESTIARY_FAIL: Archive tabs unavailable")
		quit(1)
		return
	screen._tabs[1].pressed.emit()
	var bestiary: Control = screen._bestiary
	_check(bestiary._count.text == "Встречено 1 / 26", "Act I unchanged")
	await _capture(bestiary, "bone_warden", "act1", "Костяной надзиратель")
	profile.enemies = {"gart": true, "road_field_medic": true}
	var before: Dictionary = profile.enemies.duplicate(true)
	bestiary.set_collection(profile.enemies, "")
	_check(bestiary._count.text == "Встречено 2 / 37", "Act II group")
	await _capture(bestiary, "gart", "gart", "Гарт")
	await _capture(bestiary, "royal_deserter_shield", "locked", "Неизвестный противник")
	_check(profile.enemies == before, "Browsing must not unlock")
	for id in archive.ACT2_ENEMY_IDS:
		profile.enemies[id] = true
	bestiary.set_collection(profile.enemies, "")
	for id in archive.ACT2_ENEMY_IDS:
		var data := load("res://resources/units/%s.tres" % id) as UnitData
		_check(data != null, id + " resource")
		if data != null:
			_check(bestiary._idle_portrait(data) != null, id + " actual art")
	var medic := load("res://resources/units/road_field_medic.tres") as UnitData
	await _capture(bestiary, "road_field_medic", "act2_roles", medic.unit_name)
	var file := FileAccess.open(output.path_join("observations.json"), FileAccess.WRITE)
	if file == null:
		quit(1)
		return
	file.store_string(JSON.stringify({"failures": failures, "observations": observations}, "\t"))
	file.close()
	screen.queue_free()
	await process_frame
	archive.shared = null
	if failures.is_empty():
		print("Q06_BESTIARY_CAPTURE_PASS")
	quit(0 if failures.is_empty() else 1)
