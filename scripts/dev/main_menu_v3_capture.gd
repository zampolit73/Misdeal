extends SceneTree
var PREVIEW: PackedScene
var CANDIDATE: PackedScene
var SAVE: GDScript
var MEMORY: GDScript
var ARCHIVE: GDScript
const NAMES := ["ContinueButton", "StartButton", "WizardArchiveButton", "ExitButton"]
const MENU_ART_FILES := ["continue.webp", "new_game.webp", "archive.webp", "exit.webp"]
var checks := 0
var failed := 0
var frames := 0
var destination := ""

func _initialize() -> void:
	_run.call_deferred()

func _check(ok: bool, message: String) -> bool:
	checks += 1
	if not ok:
		failed += 1
		push_error("MENU_V3: " + message)
	return ok

func _capture(file: String) -> void:
	await create_timer(0.5).timeout
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	if _check(img != null and img.get_size() == Vector2i(1280, 720), file + " framebuffer"):
		if _check(img.save_png(destination.path_join(file + ".png")) == OK, file + " saved"):
			frames += 1

func _motion_frame(menu: Control, seconds: float, file: String) -> Image:
	menu.call("set_motion_time", seconds)
	await process_frame
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	_check(img.save_png(destination.path_join(file + ".png")) == OK, file + " saved")
	return img

func _changed_pixels(a: Image, b: Image, region: Rect2i) -> int:
	var count := 0
	for y in range(region.position.y, region.end.y, 2):
		for x in range(region.position.x, region.end.x, 2):
			if a.get_pixel(x, y) != b.get_pixel(x, y):
				count += 1
	return count

func _check_motion(menu: Control) -> void:
	menu.set_process(false)
	var first := await _motion_frame(menu, 0.0, "motion_0")
	var second := await _motion_frame(menu, 1.1, "motion_1")
	_check(_changed_pixels(first, second, Rect2i(385, 195, 130, 110)) > 0, "robe moves")
	_check(_changed_pixels(first, second, Rect2i(20, 244, 68, 80)) > 0, "candle changes")
	_check(_changed_pixels(first, second, Rect2i(30, 190, 48, 70)) > 0, "smoke changes")
	_check(_changed_pixels(first, second, Rect2i(585, 95, 130, 230)) == 0, "face and beard stay fixed")
	menu.set_process(true)

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 1 or not args[0].is_absolute_path() or DisplayServer.get_name() == "headless":
		quit(2)
		return
	destination = args[0]
	# Load dependencies only after project autoloads have entered the tree.
	await process_frame
	PREVIEW = load("res://scenes/dev/main_menu_v3_preview.tscn")
	CANDIDATE = load("res://scenes/main/main_table_candidate.tscn")
	SAVE = load("res://scripts/core/run_save_service.gd")
	MEMORY = load("res://scripts/memory/memory_profile.gd")
	ARCHIVE = load("res://scripts/core/wizard_archive.gd")
	if PREVIEW == null or CANDIDATE == null or SAVE == null or MEMORY == null or ARCHIVE == null:
		quit(1)
		return
	DirAccess.make_dir_recursive_absolute(destination)
	root.size = Vector2i(1280, 720)
	var ordinary_paths := ["user://current_run.json", "user://memory_glass.json", "user://wizard_archive.json"]
	var original := {}
	for path in ordinary_paths:
		original[path] = FileAccess.get_file_as_bytes(path) if FileAccess.file_exists(path) else null
	for mode in ["empty", "valid", "corrupt"]:
		var menu := PREVIEW.instantiate()
		if not _check(menu.get_script() != null and menu.get_script().can_instantiate(), "preview script loaded"):
			menu.free()
			quit(1)
			return
		menu.preview_mode = mode
		root.add_child(menu)
		await process_frame
		if not _check(menu.fixture_ready, "isolated profile " + mode):
			quit(1)
			return
		print("MENU_V3_MODE ", mode, " fixture_exists=", FileAccess.file_exists(menu.fixture_path))
		_check(FileAccess.file_exists(menu.fixture_path) == (mode != "empty"), "fixture file presence " + mode)
		var backdrop := menu.get_node("ApprovedSplash") as TextureRect
		_check(backdrop.texture.resource_path == "res://assets/pixel/main/menu_v3/canon_candidate.png", "new actual candidate texture")
		var resume := menu.get_node("ContinueButton") as Button
		var start := menu.get_node("StartButton") as Button
		_check(SAVE.shared.path == menu.fixture_path and SAVE.shared.path.begins_with("user://qa_menu_v3_"), "separate save")
		_check(MEMORY.shared.path.is_empty() and ARCHIVE.shared.path.is_empty(), "no real memory/archive")
		_check(resume.disabled == (mode != "valid"), "Continue eligibility")
		_check(root.gui_get_focus_owner() == (resume if mode == "valid" else start), "initial keyboard focus")
		var rects: Array[Rect2] = []
		for node_name in NAMES:
			var button := menu.get_node(node_name) as Button
			var card_rect := button.get_global_rect()
			_check(card_rect.size == Vector2(200, 228) and Rect2(0,0,1280,720).encloses(card_rect), node_name + " actual bounds")
			_check(button.get_node_or_null("UnifiedCardFrame") != null and button.get_node_or_null("MenuCardIllustration") != null, node_name + " separate face/art")
			var title := button.get_node_or_null("PrintedTitle") as Label
			var art := button.get_node_or_null("MenuCardIllustration") as TextureRect
			_check(title != null and title.text == button.text and button.get_node_or_null("UnifiedAction") == null, node_name + " printed title, no nested plate")
			_check(art != null and art.texture != null and art.size == Vector2(174, 146), node_name + " larger live illustration")
			if art != null and art.texture != null:
				_check(art.texture.resource_path == "res://assets/pixel/main/menu_v3/cards_v41/" + MENU_ART_FILES[NAMES.find(node_name)], node_name + " exact dedicated texture")
				_check(art.texture.get_size() == Vector2(348, 292), node_name + " exact 2x art dimensions")
			if title != null:
				_check(title.mouse_filter == Control.MOUSE_FILTER_IGNORE and title.get_line_count() * title.get_line_height() <= title.size.y, node_name + " title fits and cannot intercept input")
			for rect in rects:
				_check(not rect.intersects(card_rect), node_name + " no overlapping hitbox")
			rects.append(card_rect)
		var status := menu.get_node("Status") as Label
		var status_rect := status.get_global_rect()
		var lowest_card_bottom := 0.0
		for rect in rects:
			lowest_card_bottom = maxf(lowest_card_bottom, rect.end.y)
		_check(status_rect.position.y >= lowest_card_bottom + 6.0 and status_rect.end.y <= 712.0, "status safe area below cards " + mode)
		if not status.text.is_empty():
			_check(status.get_line_count() == 1 and status.get_line_height() <= status.size.y, "complete one-line status fits " + mode)
		if mode == "valid":
			_check(status.text.contains("Следопыт · Акт I · 0/12") and status.text.contains("Сохранено:") and not status.text.contains("\n"), "valid save summary retains progress and timestamp")
		elif mode == "corrupt":
			_check(status.text.contains("Сохранение повреждено"), "corrupt warning retained")
		_check(start.get_node(start.focus_neighbor_right) == menu.get_node("WizardArchiveButton"), "horizontal focus next")
		_check(start.get_node(start.focus_neighbor_left) == (resume if mode == "valid" else menu.get_node("ExitButton")), "horizontal focus skips disabled")
		await _capture(mode)
		var tagline := menu.get_node("Tagline") as Label
		var archive := menu.get_node("WizardArchiveButton") as Button
		var exit_card := menu.get_node("ExitButton") as Button
		archive.grab_focus()
		await process_frame
		_check(tagline.text == "«Я помню каждую твою сделку.»", "archive focus Wizard line " + mode)
		exit_card.mouse_entered.emit()
		_check(tagline.text == "«Уходишь? Стол будет ждать.»", "hover overrides focus " + mode)
		exit_card.mouse_exited.emit()
		_check(tagline.text == "«Я помню каждую твою сделку.»", "mouse leave restores keyboard focus line " + mode)
		start.grab_focus()
		await process_frame
		_check(tagline.text == "«Новая судьба? Тогда ставь всё на карту.»", "new game focus Wizard line " + mode)
		if mode == "valid":
			resume.grab_focus()
			await process_frame
			_check(tagline.text == "«Твоя партия ещё не окончена.»", "Continue focus Wizard line")
			await _check_motion(menu)
			var original_bytes := FileAccess.get_file_as_bytes(menu.fixture_path)
			start.grab_focus()
			start.pressed.emit()
			await process_frame
			var dialog := menu.get_node_or_null("SystemDialog") as Control
			if _check(is_instance_valid(dialog), "actual new game confirmation"):
				_check(root.gui_get_focus_owner() == dialog.get_node("Panel/CancelButton"), "safe Cancel default")
				_check(dialog.z_index > start.z_index, "modal above cards")
				_check(tagline.text == menu._wizard_greeting, "Wizard does not distract during confirmation")
				await _capture("valid_confirmation")
				dialog.get_node("Panel/CancelButton").pressed.emit()
				await process_frame
				_check(root.gui_get_focus_owner() == start, "cancel restores originating card focus")
				_check(FileAccess.get_file_as_bytes(menu.fixture_path) == original_bytes, "cancel preserves checkpoint bytes")
		var path: String = menu.fixture_path
		menu.free()
		await process_frame
		# The actual candidate scene must consume the existing isolated services,
		# never replace them or create a synthetic save by itself.
		var save_service = SAVE.shared
		var memory_service = MEMORY.shared
		var archive_service = ARCHIVE.shared
		var prior_bytes = FileAccess.get_file_as_bytes(path) if FileAccess.file_exists(path) else null
		var live := CANDIDATE.instantiate()
		if not _check(live.get_script() != null and live.get_script().can_instantiate(), "candidate script loaded"):
			live.free()
			quit(1)
			return
		root.add_child(live)
		await process_frame
		_check(SAVE.shared == save_service and MEMORY.shared == memory_service and ARCHIVE.shared == archive_service and SAVE.shared.path == path, "candidate retains existing services " + mode)
		_check((FileAccess.get_file_as_bytes(path) if FileAccess.file_exists(path) else null) == prior_bytes, "candidate open preserves save bytes " + mode)
		_check(live.get_node_or_null("PreviewCaption") == null, "candidate has no QA caption " + mode)
		var live_resume := live.get_node("ContinueButton") as Button
		var live_start := live.get_node("StartButton") as Button
		_check(live_resume.disabled == (mode != "valid"), "candidate Continue eligibility " + mode)
		_check(root.gui_get_focus_owner() == (live_resume if mode == "valid" else live_start), "candidate initial focus " + mode)
		_check((live.get_node("ApprovedSplash") as TextureRect).texture.resource_path == "res://assets/pixel/main/menu_v3/canon_candidate.png", "candidate uses approved-for-review art")
		for node_name in NAMES:
			_check(live.get_node(node_name).get_node_or_null("PrintedTitle") != null, "candidate actual printed face " + node_name)
		if mode == "valid":
			var live_status := live.get_node("Status") as Label
			_check(live_status.get_line_count() == 1 and live_status.get_global_rect().end.y <= 712.0 and live_status.text.contains("Сохранено:"), "candidate complete save summary")
			await create_timer(0.5).timeout
			await RenderingServer.frame_post_draw
			var live_img := root.get_texture().get_image()
			_check(live_img != null and live_img.get_size() == Vector2i(1280,720) and live_img.save_png(destination.path_join("candidate_valid.png")) == OK, "actual candidate frame saved")
		live.free()
		await process_frame
		for suffix in ["", ".bak", ".tmp"]:
			if FileAccess.file_exists(path + suffix):
				DirAccess.remove_absolute(path + suffix)
	for path in ordinary_paths:
		_check((FileAccess.get_file_as_bytes(path) if FileAccess.file_exists(path) else null) == original[path], "untouched ordinary profile")
	print("MENU_V3_RESULT %d/%d checks, %d/4 frames, %d failures" % [checks-failed, checks, frames, failed])
	quit(0 if failed == 0 and frames == 4 else 1)
