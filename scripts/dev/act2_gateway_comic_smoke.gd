extends SceneTree
const COMIC := preload("res://scripts/dev/act2_gateway_comic.gd")
const SCENE := preload("res://scenes/dev/act2_gateway_comic.tscn")
var checks := 0
var failures := 0

func _initialize() -> void:
	call_deferred("_verify")

func check(condition: bool, message: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		push_error(message)

func _verify() -> void:
	var page = SCENE.instantiate()
	root.add_child(page)
	await process_frame
	page.playing = false
	check(page.missing.is_empty(), "No missing artwork: %s" % [page.missing])
	check(page.textures.size() == COMIC.SOURCES.size(), "All twelve still textures loaded")
	for key: String in COMIC.SOURCES:
		check(page.textures.has(key), "Source loads: " + key)
		if page.textures.has(key):
			check(page.textures[key].get_width() > 0 and page.textures[key].get_height() > 0, "Dimensions: " + key)
	check(page.rear_cels.size() == 3, "Original HD role cels")
	for role: String in COMIC.ACTOR_ROLES:
		check(page.rear_cels.has(role), "Rear cel: " + role)
		if page.rear_cels.has(role):
			check(page.rear_cels[role].get_width() <= 288 and page.rear_cels[role].get_height() <= 288, "Cel bounds: " + role)
	for key in ["road", "gart", "warden"]:
		check(page.textures[key].get_size() == Vector2(1280, 720), "Full screen dimensions " + key)
	check(page.table_foreground.texture == COMIC.TABLE, "Full Keeper portrait on the D281 table")
	check(page.table_background.texture == COMIC.BACKDROP, "Approved roadside backdrop")
	check(page.table_foreground.material.shader == COMIC.FOREGROUND_SHADER, "Existing foreground shader")
	check(page.table_foreground.material.get_shader_parameter("source_matte") == COMIC.MATTE, "Exact matte")
	check(page.wind.shader == COMIC.WIND_SHADER, "Existing wind shader")
	check(page.wind.get_shader_parameter("muted_palette") == true, "Player accepted muted palette")
	check(is_equal_approx(page.wind.get_shader_parameter("backdrop_offset_px"), 40.0), "Approved backdrop alignment")
	var expected_counts := [1, 2, 1, 3]
	var expected_lines := [
		"Из замка вышли только те, кто дошёл до последней карты.",
		"Ты вытащил Мага из колодца. Теперь он идёт рядом.",
		"Ты оставил Мага в колодце. Дальше — без него.",
		"Из замка вышли только те, кто дошёл до последней карты.",
	]
	for i in COMIC.FIXTURES.size():
		page.set_fixture(i)
		check(page.playing and page.frame_index == 0 and page.clock == 0, "Fixture restarts at frame one")
		page.playing = false
		check(page.current_roles().size() == expected_counts[i], "Real fixture size")
		check(page.current_roles() == COMIC.FIXTURES[i].roles, "Exact fixture roles")
		check(page.confirmed_well() == (i in [1, 2]), "Confirmed event gate")
		for role in page.current_roles():
			check(page.rear_cels.has(role), "All displayed roles have existing rear cel")
		for frame in 5:
			page.set_frame(frame)
			check(page.frame_index == frame, "Frame selection")
			check(page.title_label.text.ends_with("%d/5" % (frame + 1)), "Title frame number")
			check(not page.caption_label.text.is_empty(), "Native caption exists")
			check(page.table_background.visible == (frame == 4), "Backdrop only on final frame")
			check(page.table_foreground.visible == (frame == 4), "Foreground only on final frame")
			check(is_zero_approx(page.curtain.color.a), "Manual preview no blackout")
			if frame == 1:
				check(page.caption_label.text == expected_lines[i], "Exact confirmed/neutral recap")
			if frame == 2:
				check(page.clock > 1.7, "Manual road frame reveals fields")
			await process_frame
	page.playing = false
	page.set_frame(0)
	page.step(-1)
	check(page.frame_index == 0, "Previous clamps")
	page.step(1)
	check(page.frame_index == 1 and not page.playing, "Manual step pauses")
	page.set_frame(4)
	page.step(1)
	check(page.frame_index == 4, "Next clamps")
	var before: float = page.clock
	page._process(2.0)
	check(page.clock == before, "Paused timeline frozen")
	page.set_fixture(0)
	var sum := 0.0
	for duration in COMIC.DURATIONS:
		sum += duration
	check(is_equal_approx(sum, 22.0), "22 second runtime")
	page._process(3.81)
	check(page.frame_index == 1 and page.clock < 0.02, "Frame delta carried forward")
	page._process(4.5)
	check(page.frame_index == 2, "Road transition")
	page._process(4.0)
	check(page.frame_index == 3, "Gart transition")
	page._process(5.0)
	check(page.frame_index == 4 and page.table_foreground.visible, "Table transition")
	page._process(5.0)
	check(not page.playing and page.frame_index == 4, "End holds on table")
	check(is_equal_approx(page.clock, COMIC.DURATIONS[4]), "End clock clamps")
	page.toggle_play()
	check(page.playing and page.frame_index == 0, "Replay after end")
	for key in ["knight", "ranger", "mage", "well"]:
		var frame: Rect2 = page._recap_frame(key, 54.0, 424.0)
		var art: Rect2 = frame.grow(-9)
		var source: Vector2 = page.textures[key].get_size()
		check(is_equal_approx(art.size.aspect(), source.aspect()), "Recap frame fits exact original aspect: " + key)
		check(frame.position.y >= 83 and frame.end.y <= 575, "Recap frame stays clear of caption: " + key)
	page.configure_completion({"name":"Реальная победа · только чтение","roles":["ranger"],"well":"","summary":"Следопыт · Золото: 55","health":"Следопыт 134.2 HP"})
	page.playing = false
	page.set_frame(4)
	check(page.legend.text.contains("только чтение") and page.summary_label.text.contains("Снимок"), "F6 retains diagnostic copy")
	page.enable_player_presentation()
	check(not page.legend.text.contains("только чтение") and page.legend.text.contains("Esc"), "Player only sees controls")
	check(page.summary_label.text == "Следопыт · Золото: 55\nСледопыт 134.2 HP", "Player sees carried build and HP without QA copy")
	page.queue_free()
	await process_frame
	print("ACT2_GATEWAY_COMIC_SMOKE: %d/%d" % [checks - failures, checks])
	quit(0 if failures == 0 else 1)
