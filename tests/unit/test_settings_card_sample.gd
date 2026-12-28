extends GutTest

const SETTINGS := preload("res://scripts/ui/player_settings.gd")


func test_card_sample_tracks_scale_and_returns_to_short_text() -> void:
	# Keep this test independent of the player's saved settings.
	var prefs := SETTINGS.new()
	autofree(prefs)
	var panel := Control.new()
	add_child_autofree(panel)
	var sample := prefs._label(panel, "", Rect2(45, 426, 510, 27), 18, SETTINGS.BONE)
	sample.clip_text = true
	var note := Label.new()
	var swap := Button.new()
	swap.toggle_mode = true
	panel.add_child(note)
	panel.add_child(swap)
	for scale_percent in [100, 110, 120, 100]:
		prefs.percent = scale_percent
		prefs._refresh_sample(sample, note, swap)
		var expected := roundi(18.0 * scale_percent / 100.0)
		assert_eq(sample.get_theme_font_size("font_size"), expected)
		assert_true(note.text.contains("%d пикс." % expected))
		assert_eq(swap.text, "Длинный пример")
		var short_text := sample.text
		swap.button_pressed = true
		prefs._refresh_sample(sample, note, swap)
		var actual := sample.get_theme_font_size("font_size")
		assert_true(sample.text.length() > short_text.length())
		assert_between(actual, 18, expected)
		assert_eq(note.text.contains("ширин"), actual < expected)
		assert_eq(swap.text, "Короткий пример")
		swap.button_pressed = false
		prefs._refresh_sample(sample, note, swap)
		assert_eq(sample.text, short_text)
		assert_eq(sample.get_theme_font_size("font_size"), expected)
