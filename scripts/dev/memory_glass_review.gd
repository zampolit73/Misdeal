extends SceneTree
## Disposable native captures of the campaign Table and the real memory modal.
const PROFILE := preload("res://scripts/memory/memory_profile.gd")
const TABLE := "res://scenes/table/table.tscn"
var table: Control
var nav: Control
var viewer: Control
var profile: RefCounted
var compact := false
var before := false
var catalog := PROFILE.catalog()
var expected: Array[String] = []


func _initialize() -> void:
	var data := OS.get_environment("XDG_DATA_HOME").simplify_path()
	if OS.get_environment("MISDEAL_MEMORY_REVIEW") != "1" or not data.is_absolute_path() \
			or not data.contains("memory") or not OS.get_user_data_dir().begins_with(data + "/"):
		printerr("Memory review requires a disposable XDG_DATA_HOME containing memory.")
		quit(2)
		return
	compact = "--compact" in OS.get_cmdline_user_args()
	before = "--before" in OS.get_cmdline_user_args()
	DirAccess.make_dir_recursive_absolute("/tmp/review")
	create_timer(65.0).timeout.connect(func(): quit(1))
	call_deferred("_review")


func _frames(count: int) -> void:
	for i in count:
		await process_frame
		await RenderingServer.frame_post_draw


func _mark(tag: String, capture := false) -> void:
	print("MEMORY_FRAME ", Engine.get_frames_drawn(), " ", tag)
	if capture:
		var prefix := "compact_" if compact else ("before_" if before else "after_")
		var result := root.get_texture().get_image().save_png("/tmp/review/" + prefix + tag + ".png")
		assert(result == OK)


func _key(code: Key) -> void:
	for down in [true, false]:
		var event := InputEventKey.new()
		event.keycode = code
		event.pressed = down
		root.push_input(event, true)


func _point(at: Vector2) -> void:
	var event := InputEventMouseMotion.new()
	event.position = at
	event.global_position = at
	root.push_input(event, true)


func _click(at: Vector2) -> void:
	_point(at)
	for down in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.position = at
		event.global_position = at
		event.pressed = down
		root.push_input(event, true)


func _seed(count: int) -> void:
	expected.clear()
	if count == 8:
		expected.assign(["SG01", "SG03", "SG04", "SG06", "SG13", "SG17", "SG21", "SG02"])
	else:
		for i in count:
			expected.append("SG%02d" % (i + 1))
	profile.unlocked.assign(expected)
	profile.pending = 1 if count > 0 and not before else 0


func _open(by_button := false) -> void:
	assert(table.can_open_table_modal())
	_mark("open_%d" % expected.size())
	if by_button:
		_click(nav.button.get_global_rect().get_center())
	else:
		_key(KEY_M)
	await _frames(2)
	assert(table.has_table_modal())
	viewer = nav.viewer
	assert(is_instance_valid(viewer))
	_point(Vector2(5, 5))
	await _frames(15 if not before else 6)
	if not before and not expected.is_empty():
		assert(viewer.selected_id == expected.back())


func _exit_reader() -> void:
	_key(KEY_ESCAPE)
	await _frames(5)
	assert(not table.has_table_modal() and table.can_open_table_modal())
	assert(profile.unlocked == expected and profile.path.is_empty())
	_mark("closed_%d" % expected.size())


func _select(number: int, hold: int) -> void:
	var item: Dictionary = catalog[number - 1]
	viewer._select(item)
	await _frames(hold)
	assert(viewer.selected_id == item.id and viewer.title_label.text == item.title_ru)
	assert(viewer.reader.get_parsed_text().strip_edges() == item.memory_ru)
	assert(viewer.reader.get_content_height() <= viewer.reader.size.y)
	assert(viewer._line.position.y+viewer._line.size.y <= viewer.list.position.y)
	assert(profile.unlocked == expected)
	_mark(item.id, compact or number == 2 or number == 17)


func _press(button: Button, id: String, frames: int) -> void:
	var point := button.get_global_rect().get_center()
	_point(point)
	await _frames(2 if compact else 6)
	_click(point)
	await _frames(2 if compact else 6)
	_point(Vector2(5,5))
	await _frames(2 if compact else frames-12)
	assert(viewer.selected_id == id and profile.unlocked == expected)
	_mark("pressed_"+id,true)


func _glass(number: int, xy: Vector2) -> void:
	var pane: Rect2 = viewer.art.get_global_rect()
	var at := pane.get_center() + (xy - Vector2(561, 701)) * minf(pane.size.x / 1122., pane.size.y / 1402.)
	_point(at)
	await _frames(2 if compact else 10)
	_click(at)
	await _frames(4 if compact else 20)
	assert(viewer.selected_id == "SG%02d" % number)
	assert(profile.unlocked == expected)
	_mark("click_%d" % number, true)


func _review() -> void:
	var state := root.get_node("RunState")
	var save: RefCounted = load("res://scripts/core/run_save_service.gd").instance()
	save.path = ""
	PROFILE.shared = PROFILE.new()
	profile = PROFILE.instance()
	state.reset_run()
	assert(state.choose_protagonist("knight"))
	assert(state.recruit_companion("ranger", "QA"))
	assert(state.recruit_companion("mage", "QA"))
	_seed(0 if compact else (24 if before else 8))
	table = load(TABLE).instantiate() as Control
	root.add_child(table)
	current_scene = table
	nav = table.get_node("MemoryTable")
	await _frames(4)
	for i in 150:
		if table.can_open_table_modal():
			break
		await _frames(1)
	await _frames(4 if compact else 25)
	_mark("table", true)
	if before:
		await _open()
		await _select(2, 73)
		await _select(17, 47)
		await _exit_reader()
	else:
		if compact:
			await _open()
			await _glass(2, Vector2(920, 181))
			assert(viewer.title_label.text == "Нераскрытая память")
			await _exit_reader()
			_seed(8)
			await _frames(3)
		await _open()
		_mark("insertion", true)
		await _frames(24 if compact else 78)
		_mark("partial", true)
		await _glass(13, Vector2(157, 599))
		await _frames(2 if compact else 28)
		await _glass(24, Vector2(651, 1028))
		assert(viewer.title_label.text == "Нераскрытая память")
		assert(not viewer.reader.text.contains(catalog[23].memory_ru))
		await _frames(2 if compact else 15)
		await _glass(2, Vector2(920, 181))
		_point(Vector2(5, 5))
		viewer._open_zoom()
		await _frames(3 if compact else 13)
		viewer._native_zoom()
		for i in (2 if compact else 7):
			_key(KEY_DOWN)
			await _frames(2)
		_mark("native", true)
		await _frames(2 if compact else 25)
		viewer._fit_zoom()
		await _frames(3 if compact else 16)
		_key(KEY_ESCAPE)
		await _frames(3)
		assert(not is_instance_valid(viewer.zoom_layer) and viewer.selected_id == "SG02")
		await _exit_reader()
		_seed(24)
		await _frames(5 if compact else 31)
		_mark("table_complete", true)
		await _open(true)
		await _frames(36 if compact else 69)
		_mark("complete", true)
		if compact:
			for number in range(1, 25):
				await _select(number, 3)
		for pair in [["ranger","SG17"],["mage","SG21"],["knight","SG13"]]:
			await _press(viewer.tabs[pair[0]],pair[1],62)
		await _press(viewer.tabs["chronicle"],"SG01",48)
		await _press(viewer.fragments["SG02"],"SG02",102)
		await _press(viewer.fragments["SG06"],"SG06",61)
		await _press(viewer.fragments["SG02"],"SG02",58)
		assert(viewer.reader.get_parsed_text().strip_edges() == catalog[1].memory_ru)
		_mark("SG02",true)
		_mark("story_end")
		viewer._full_closure()
		await _frames(5)
		assert(viewer.reader.text.contains("Канцлер"))
		_mark("closure", compact)
		await _exit_reader()
	await _frames(5 if compact else 20)
	_mark("return", true)
	print("MEMORY_PASS ", root.size, " before=", before, " compact=", compact)
	quit()
