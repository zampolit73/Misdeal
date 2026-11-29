extends SceneTree
const SCENE := preload("res://scenes/dev/act2_gateway_storyboard.tscn")
const STORY := preload("res://scripts/dev/act2_gateway_storyboard.gd")
var checks := 0
var failures := 0

func _initialize() -> void:
	call_deferred("_verify")

func check(condition: bool, label: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		push_error(label)

func _verify() -> void:
	var page = SCENE.instantiate()
	root.add_child(page)
	await process_frame
	page.playing = false
	check(page.missing.is_empty(), "Missing source artwork: %s" % [page.missing])
	check(page.textures.size() == STORY.SOURCES.size(), "Exact source count")
	check(STORY.recap_text(["knight"], "") == "Из замка вышли только те, кто дошёл до последней карты.", "Neutral solo")
	check(STORY.recap_text(["ranger","mage"], "rescue_blood").contains("идёт рядом"), "Committed rescue")
	check(STORY.recap_text(["ranger","mage"], "rescue_gold").contains("идёт рядом"), "Committed rescue gold")
	check(not STORY.recap_text(["ranger"], "rescue_gold").contains("идёт рядом"), "No false companion")
	check(STORY.recap_text(["ranger"], "leave_lost").contains("без него"), "Committed loss")
	check(not STORY.recap_text(["ranger","mage"], "leave_lost").contains("без него"), "Reject contradictory loss")
	for f in range(STORY.FIXTURES.size()):
		page.set_fixture(f)
		for n in range(5):
			page.set_frame(n)
			await process_frame
			check(page.frame_index == n, "Frame selection")
			check(page.title_label.text.contains(STORY.TITLES[n].to_upper()), "Correct title")
			check(page.caption_label.text.length() > 0, "Nonempty caption")
			check(page.caption_label.get_minimum_size().y <= 60, "Caption height")
			check(page.note_label.get_minimum_size().x <= 1184, "Note width")
	page.set_frame(0)
	page.playing = true
	for n in range(5):
		page._process(STORY.DURATIONS[n] + 0.1)
		check(page.frame_index == mini(n + 1, 4), "Autoplay order")
	check(not page.playing, "Autoplay stops on last frame")
	page.show_fate = false
	page._toggle_fate()
	check(page.show_fate and page.frame_index == 4, "Fate reference toggle")
	page._toggle_fate()
	check(not page.show_fate, "Table reference toggle")
	page.queue_free()
	await process_frame
	print("Gateway storyboard: %s checks, %s failures" % [checks, failures])
	quit(0 if failures == 0 else 1)
