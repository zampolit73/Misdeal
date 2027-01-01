extends SceneTree
## Paired presentation study. Only in-memory profile data, no campaign or autoloads.
const PROFILE := preload("res://scripts/memory/memory_profile.gd")
const BASE := preload("res://scripts/memory/memory_viewer.gd")
const STUDY := preload("res://scripts/dev/memory_panels.gd")
const LETTERS := ["A", "B", "C", "D"]
const SHOTS := [[2,108], [12,72], [24,39], [17,72]]
var catalog := PROFILE.catalog()
var compact := false
var viewer: Control
var code := ""
var before: Array[String] = []


func _initialize() -> void:
	if OS.get_environment("MISDEAL_PANELS_REVIEW") != "1" or not OS.get_environment("XDG_DATA_HOME").contains("memory-panels"):
		quit(2)
		return
	compact = "--compact" in OS.get_cmdline_user_args()
	DirAccess.make_dir_recursive_absolute("/tmp/review")
	create_timer(65.0).timeout.connect(func(): quit(3))
	call_deferred("_review")


func _frames(n: int) -> void:
	for i in n:
		await process_frame
		await RenderingServer.frame_post_draw


func _mount(index: int) -> void:
	code = LETTERS[index]
	if index == 0:
		viewer = BASE.new()
	else:
		viewer = STUDY.new()
		viewer.variant = index
	viewer.profile = PROFILE.new()
	for item in catalog:
		if compact or item.id != "SG24":
			viewer.profile.unlocked.append(item.id)
	before.assign(viewer.profile.unlocked)
	# Make SG02 the first visible selection without creating a new reward.
	root.add_child(viewer)
	viewer._select(catalog[1])
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
	var motion := InputEventMouseMotion.new()
	motion.position = Vector2.ZERO
	root.push_input(motion, true)


func _verify(item: Dictionary) -> void:
	assert(viewer.selected_id == item.id)
	assert(viewer.profile.path.is_empty() and viewer.profile.unlocked == before)
	assert(viewer.group == item.group)
	if before.has(item.id):
		assert(viewer.title_label.text.to_lower() == str(item.title_ru).to_lower())
		assert(viewer.reader.get_parsed_text().strip_edges().contains(item.memory_ru))
	else:
		assert(not viewer.title_label.text.to_lower().contains(str(item.title_ru).to_lower()))
		assert(not viewer.reader.get_parsed_text().contains(item.memory_ru))
		assert(not viewer.full_button.visible)
		if code != "A":
			assert(viewer._inscription.position.y + viewer._inscription.get_line_height()*viewer._inscription.get_line_count() < viewer.section_label.position.y)
	if code != "A":
		assert(viewer.reader.get_content_height() <= viewer.reader.size.y)
	print("PANEL_OK ", code, " ", item.id, " ", viewer.reader.get_content_height(), "/", viewer.reader.size.y)


func _capture(item: Dictionary) -> void:
	var prefix := "compact_" if compact else "large_"
	var path := "/tmp/review/" + prefix + code + "_" + str(item.id) + ".png"
	var snapshot := root.get_texture().get_image()
	assert(snapshot.get_size() == root.size)
	var error := snapshot.save_png(path)
	assert(error == OK)


func _compact_pass() -> void:
	for item in catalog:
		viewer._select(item)
		var capture: bool = item.id in ["SG02","SG12","SG17","SG24"]
		await _frames(14 if capture else 2)
		_verify(item)
		if capture:
			_capture(item)
	for key in viewer.tabs:
		viewer.tabs[key].pressed.emit()
		await _frames(2)
		assert(viewer.group == key)
		var ending: String = viewer._sequence.back().id
		viewer.fragments[ending].pressed.emit()
		await _frames(2)
		assert(viewer.selected_id == ending)
		viewer.closure_button.pressed.emit()
		await _frames(2)
		assert(viewer.title_label.text == "Целая история" and not viewer.reader.get_parsed_text().is_empty())
	viewer.full_button.pressed.emit()
	await _frames(2)
	assert(viewer.title_label.text == "Когда стекло стало целым" and not viewer.reader.get_parsed_text().is_empty())
	print("PANEL_NAV_OK ",code)
	viewer._select(catalog[1])
	viewer.next.pressed.emit()
	assert(viewer.selected_id == "SG03")
	viewer.previous.pressed.emit()
	assert(viewer.selected_id == "SG02")
	viewer.zoom_button.pressed.emit()
	await _frames(2)
	assert(is_instance_valid(viewer.zoom_layer))
	viewer._native_zoom()
	assert(is_equal_approx(viewer.zoom_image.scale.x, 1.0))
	var escape := InputEventKey.new()
	escape.pressed = true
	escape.keycode = KEY_ESCAPE
	root.push_input(escape, true)
	await _frames(2)
	assert(not is_instance_valid(viewer.zoom_layer))
	_verify(catalog[1])


func _film_pass() -> void:
	for shot in SHOTS:
		var item: Dictionary = catalog[int(shot[0])-1]
		if item.id != "SG02":
			viewer._select(item)
		print("PANEL_FRAME ", Engine.get_frames_drawn(), " ", code, " ", item.id)
		await _frames(28)
		_verify(item)
		_capture(item)
		await _frames(int(shot[1])-28)


func _review() -> void:
	assert(catalog.size() == 24)
	assert(root.size == (Vector2i(960,540) if compact else Vector2i(1280,720)))
	for index in LETTERS.size():
		_mount(index)
		if compact:
			await _compact_pass()
		else:
			await _film_pass()
		assert(viewer.profile.unlocked == before and viewer.profile.path.is_empty())
		viewer.close()
		root.remove_child(viewer)
	print("PANELS_PASS ", root.size, " frame=", Engine.get_frames_drawn())
	quit()
