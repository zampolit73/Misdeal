extends "res://tests/unit/archive_ui_case.gd"

const ARCHIVE := preload("res://scripts/core/wizard_archive.gd")
const SCREEN := preload("res://scenes/archive/wizard_archive.tscn")
var profile: RefCounted
var screen: Control


func before_each() -> void:
	profile = ARCHIVE.new()
	screen = SCREEN.instantiate() as Control
	screen.opens_over_table = true
	screen._archive = profile


func _labels(page: Control, id: String) -> void:
	assert_eq(page._title.get_line_count(),page._title.get_visible_line_count(),id)
	assert_lte(page._description.get_content_height(),int(page._description.size.y),id+" "+page._description.text)


func test_each_catalogued_creature_can_rest_alert_and_attack() -> void:
	var ids: Array = ARCHIVE.ENEMY_IDS + ARCHIVE.ARMORY_ENEMY_IDS + ARCHIVE.KENNELS_ENEMY_IDS + ARCHIVE.ACT2_ENEMY_IDS
	for id in ids: profile.enemies[id] = true
	var snapshot := var_to_bytes(profile.enemies)
	add_child_autofree(screen)
	screen._tabs[1].pressed.emit()
	var book: Control = screen._bestiary
	var stage: Control = book._stage
	assert_eq(stage.POSES.data.keys().size(),42)
	assert_eq(book._page_count,4)
	for i in ids.size():
		if i>0 and i%12==0: book._next.pressed.emit()
		book._slots[i%12].pressed.emit()
		await get_tree().process_frame
		var actor: Dictionary = stage.actors[stage.choice]
		var id: String = ids[i]
		_labels(book,id)
		assert_eq(int(actor.i),i,id)
		assert_eq(actor.atlas,stage.POSES.data[id].atlas,id)
		assert_eq(actor.base,stage.points[stage.choice],id)
		assert_eq(actor.sprite.get_width(),int(actor.w)*6,id)
		assert_eq(stage.gated,id in ["bone_warden","gart"])
		var poses := {}
		for pair: Array in actor.motion.rest:
			poses[pair[0]] = true
		assert_gt(poses.size(),1,id+" idle")
		assert_gt(actor.motion.alert.size(),1,id+" alert")
		assert_gt(actor.attack.size(),1,id+" attack")
		for cel: Array in actor.attack:
			assert_lt(int(cel[1]),floori(float(actor.sprite.get_height())/actor.h)*6,id+" bounds")
		book._replay.pressed.emit()
		assert_false(stage.gated)
		assert_almost_eq(stage.age,0.86,0.001)
	screen._tabs[0].pressed.emit()
	assert_false(stage.is_processing())
	screen._tabs[1].pressed.emit()
	assert_eq(book._page,3)
	assert_eq(book._selected,5)
	assert_eq(var_to_bytes(profile.enemies),snapshot)


func test_unknown_slots_never_mount_art_or_replay_and_rapid_switches_are_safe() -> void:
	profile.enemies = {"gart":true,"kennels_handler":true}
	for id in RunState.ARTIFACT_PATHS: profile.relics[id] = true
	add_child_autofree(screen)
	var relic: Control = screen._reliquary
	for i in 25:
		if i==13: relic._next.pressed.emit()
		relic._buttons[i%13].pressed.emit()
		await get_tree().process_frame
		_labels(relic,relic._ids[i])
		assert_true(relic._stage.items[i%13].get_size().x>0)
	for i in [2,0,1,3,0,1]: screen._tabs[i].pressed.emit()
	assert_eq(screen._active_tab,1)
	assert_false(relic._stage.is_processing())
	var book: Control = screen._bestiary
	assert_true(book._stage.actors[0].is_empty())
	assert_false(book._replay.visible)
	assert_true(book._stage._atlases.is_empty())
	for i in [2,1,3,2,3]: book._show_page(i)
	assert_eq(book._title.text,"Гарт")
	assert_eq(int(book._stage.actors[book._selected].i),41)
	assert_true(book._stage.gated)
	book._slots[0].pressed.emit()
	assert_false(book._stage.gated)
	assert_false(book._replay.visible)
	assert_true(book._stage.actors[0].is_empty())
	assert_false(book._slots[5].visible)
	assert_eq(book._slots[5].accessibility_name,"")
	assert_eq(profile.enemies.size(),2)


func test_tab_audio_releases_replaced_playbacks_and_can_play_again() -> void:
	add_child_autofree(screen)
	var playbacks: Array[WeakRef] = []
	for tab in [2, 0, 2, 0]:
		screen._tabs[tab].pressed.emit()
		var voice := SoundDirector._feedback
		assert_true(voice.has_stream_playback())
		playbacks.append(weakref(voice.get_stream_playback()))
	await _release_archive_feedback()
	for playback in playbacks:
		assert_null(playback.get_ref(), "The mixer must release even interrupted tab sounds")
	screen._tabs[2].pressed.emit()
	assert_true(SoundDirector._feedback.has_stream_playback())


func test_archive_types_and_emblems_stay_local_and_fit_all_four_tabs() -> void:
	add_child_autofree(screen)
	var style := preload("res://scripts/ui/archive_style.gd")
	var tiles := {}
	for i in 4:
		var tab: Button = screen._tabs[i]
		tab.pressed.emit()
		var label: Label = screen._tab_captions[i]
		var art := tab.get_node("Insignia") as TextureRect
		assert_eq(art.mouse_filter, Control.MOUSE_FILTER_IGNORE)
		assert_eq(art.texture.atlas, style.ICONS)
		tiles[art.texture.region] = true
		assert_eq(label.get_theme_font("font"), style.TYPE.face(true))
		assert_lte(label.get_theme_font("font").get_string_size(label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 21).x, label.size.x - 2)
		assert_eq(label.get_theme_constant("outline_size"), 1)
	assert_eq(tiles.size(), 4)
	var relic: Control = screen._reliquary
	assert_eq(relic._description.get_theme_font("normal_font"), style.TYPE.face())
	var plain: Label = screen.RELIQUARY.caption(screen, Rect2(0, 0, 100, 25), "HUD", 16, Color.WHITE)
	assert_eq(plain.get_theme_font("font"), style.TYPE.face())
	assert_false(plain.has_theme_constant_override("outline_size"))
	var trials: Control = screen._challenges
	for i in trials._entries.size():
		trials._select(i)
		await get_tree().process_frame
		_check_trial_copy(trials)
	trials.open_collection()
	for page in trials._achievement_page_count():
		trials._show_achievement_page(page)
		for i in trials._collection_entries.size():
			trials._select_collection(i)
			await get_tree().process_frame
			_check_trial_copy(trials)


func _check_trial_copy(trials: Control) -> void:
	var title: Label = trials._title
	assert_eq(title.get_line_count(), title.get_visible_line_count(), title.text)
	for label: RichTextLabel in [trials._effect, trials._condition]:
		assert_lte(label.get_content_height(), int(label.size.y), title.text + " · " + label.text)
