extends "res://tests/unit/archive_ui_case.gd"

const SCENE := preload("res://scenes/archive/wizard_archive.tscn")
const ARCHIVE := preload("res://scripts/core/wizard_archive.gd")
const VISUAL := preload("res://scripts/ui/wizard_archive_visual_v3.gd")

var profile: RefCounted
var _previous: RefCounted


func before_each() -> void:
	_previous = ARCHIVE.shared
	profile = ARCHIVE.new()
	ARCHIVE.shared = profile


func after_each() -> void:
	ARCHIVE.shared = _previous


func _open() -> Control:
	var screen := SCENE.instantiate() as Control
	screen.opens_over_table = true
	add_child_autofree(screen)
	return screen


func _assert_page(screen: Control, index: int) -> void:
	var plate: TextureRect = screen._plate
	var header := screen.get_node("ArchiveHeader") as TextureRect
	assert_eq(header.texture.atlas,screen.CABINET.WOOD)
	assert_eq(header.mouse_filter,Control.MOUSE_FILTER_IGNORE)
	assert_eq(screen._transition.mouse_filter,Control.MOUSE_FILTER_IGNORE)
	if index <= 1:
		assert_eq(plate.texture,screen.CABINET.WOOD)
		assert_null(plate.material)
	else:
		assert_eq(plate.texture,screen.CHRONICLE.PLATE if index==2 else screen.CHALLENGES.PLATE)
	for i in range(4):
		var button: Button = screen._tabs[i]
		var style := button.get_theme_stylebox("normal") as StyleBoxTexture
		var expected := VISUAL.MENU.PRIMARY if i == index else VISUAL.MENU.SECONDARY
		assert_eq(style.texture, VISUAL.MENU.plate_style(expected).texture)
		assert_false(button.get_theme_stylebox("focus").draw_center)
	assert_eq(screen._active_tab, index)


func test_partial_profile_real_artwork_and_four_native_pages() -> void:
	profile.relics = {"dead_mans_shield": true, "harvest_ring": true}
	profile.enemies = {"bone_warden": true, "skeleton": true}
	profile.history = {
		"win": {"role": "knight", "party": ["knight"], "relics": ["dead_mans_shield"], "won": true,
			"date": "2026-11-26T20:25:00", "card": 13, "style": "", "oath": 0, "last_deal": false},
		"loss": {"role": "ranger", "party": ["ranger"], "relics": [], "won": false,
			"date": "2026-11-25T20:25:00", "card": 7, "style": "", "oath": 0, "last_deal": true},
	}
	var before := [profile.relics.duplicate(true), profile.enemies.duplicate(true), profile.history.duplicate(true)]
	var screen := _open()
	await get_tree().process_frame
	_assert_page(screen, 0)
	var relic: Control = screen._reliquary
	assert_eq(relic._buttons.size(), 13)
	assert_eq(relic._page_count, 2)
	assert_eq(relic._count.text, "Найдено 2 / 25")
	var shield_index: int = relic._ids.find("dead_mans_shield")
	relic._buttons[shield_index].pressed.emit()
	assert_eq(relic._title.text, RunState.get_artifact("dead_mans_shield").title)
	assert_eq(relic._description.text, RunState.get_artifact("dead_mans_shield").description)
	assert_null(relic._stage.material, "Do not regrade actual relic art")
	assert_eq(relic._description.get_theme_color("default_color"), VISUAL.COPY)
	var unknown: int = relic._buttons.size() - 1
	relic._buttons[unknown].pressed.emit()
	assert_eq(relic._status.text, "НИША ЗАКРЫТА")
	screen._tabs[1].pressed.emit()
	_assert_page(screen, 1)
	var bestiary: Control = screen._bestiary
	assert_eq(bestiary._count.text, "Встречено 2 / 26")
	bestiary._slots[ARCHIVE.ENEMY_IDS.find("bone_warden")].pressed.emit()
	assert_eq(bestiary._title.text, "Костяной надзиратель")
	assert_null(bestiary._stage.material)
	bestiary._next.pressed.emit()
	assert_eq(bestiary._page_label.text, "2 / 3")
	screen._tabs[2].pressed.emit()
	_assert_page(screen, 2)
	var chronicle: Control = screen._chronicle
	assert_eq(chronicle._outcome.text, "ПОБЕДА")
	assert_eq(chronicle._outcome.get_theme_color("font_color"), VISUAL.GOLD)
	chronicle._rows[1].pressed.emit()
	assert_eq(chronicle._outcome.text, "ПОРАЖЕНИЕ")
	assert_eq(chronicle._outcome.get_theme_color("font_color"), VISUAL.DEFEAT)
	assert_true(chronicle._last_deal.text.ends_with("использована"))
	screen._tabs[3].pressed.emit()
	_assert_page(screen, 3)
	var challenges: Control = screen._challenges
	assert_eq(challenges._buttons.size(), 8)
	assert_eq(challenges._status.text, "ОТКРЫТО")
	assert_eq(challenges._condition.get_theme_color("default_color"), VISUAL.COPY)
	assert_null(challenges._seal.material)
	challenges._navigation[2].pressed.emit()
	challenges._buttons.back().pressed.emit()
	assert_eq(challenges._status.text, "ЗАКРЫТО")
	screen._tabs[0].pressed.emit()
	_assert_page(screen, 0)
	assert_eq(screen._reliquary._selected, unknown)
	assert_eq([profile.relics, profile.enemies, profile.history], before, "Browsing must be read-only")


func test_empty_profile_and_return_to_table() -> void:
	var screen := _open()
	assert_eq(screen._reliquary._count.text, "Найдено 0 / 25")
	screen._tabs[2].pressed.emit()
	assert_true(screen._chronicle._empty.visible)
	assert_false(screen._chronicle._details.visible)
	screen._tabs[3].pressed.emit()
	assert_eq(screen._challenges._count.text, "Открыто 0 / 32")
	assert_eq(screen._challenges._status.text, "ЗАКРЫТО")
	var event := InputEventKey.new()
	event.keycode = KEY_ESCAPE
	event.pressed = true
	screen._unhandled_key_input(event)
	assert_true(screen.is_queued_for_deletion())


func test_all_twenty_five_relics_share_unique_alpha_v2_art() -> void:
	var art := preload("res://scripts/ui/artifact_art_catalog.gd")
	var paths: Dictionary = {}
	for id: String in RunState.ARTIFACT_PATHS:
		var picture := art.get_reliquary_texture(id)
		assert_not_null(picture, id)
		if picture == null:
			continue
		assert_eq(picture.get_size(), Vector2(384, 384), "V2 silhouette: " + id)
		assert_eq(picture, art.get_texture(id), "Every surface shares the canonical icon")
		var image := picture.get_image()
		assert_true(image.detect_alpha() != Image.ALPHA_NONE, "Alpha: " + id)
		assert_eq(image.get_pixel(0, 0).a, 0.0, "Transparent corner: " + id)
		assert_eq(image.get_pixel(383, 383).a, 0.0)
		assert_true(image.get_used_rect().size.x > 90 and image.get_used_rect().size.y > 90)
		assert_true(image.get_used_rect().size.x <= 344 and image.get_used_rect().size.y <= 344)
		var expected_path := art.RELIC_V2_ROOT + id + ".webp"
		assert_eq(picture.resource_path, expected_path)
		var digest := FileAccess.get_sha256(expected_path)
		assert_false(paths.has(digest), "Unique asset per ID")
		paths[digest] = true
	assert_eq(paths.size(), 25)
	assert_null(art.get_reliquary_texture("invalid_relic"))
	assert_null(art.get_texture("invalid_relic"))


func test_full_reliquary_displays_real_art_and_keeps_discovery_state() -> void:
	for id: String in RunState.ARTIFACT_PATHS:
		profile.relics[id] = true
	var screen := _open()
	var relic: Control = screen._reliquary
	assert_eq(relic._count.text, "Найдено 25 / 25")
	for page in range(relic._page_count):
		relic._show_page(page)
		for index in range(relic._page_size):
			var global_index: int = page * relic._page_size + index
			if global_index >= relic._ids.size():
				assert_true(relic._buttons[index].disabled)
				assert_false(relic._buttons[index].visible)
				continue
			relic._buttons[index].pressed.emit()
			assert_eq(relic._title.text, RunState.get_artifact(relic._ids[global_index]).title)
			assert_not_null(relic._stage.items[index])
			assert_eq(relic._status.text, "НАЙДЕНО")
	assert_eq(profile.relics.size(), 25)


func test_second_page_keeps_unknown_names_hidden_and_navigation_works() -> void:
	profile.relics["ash_chalice"] = true
	var screen := _open()
	var relic: Control = screen._reliquary
	relic._next.pressed.emit()
	assert_eq(relic._page, 1)
	assert_eq(relic._page_label.text, "2 / 2")
	assert_eq(relic._title.text, RunState.get_artifact("ash_chalice").title)
	relic._buttons[0].pressed.emit()
	assert_eq(relic._title.text, "Неизвестная реликвия")
	assert_eq(relic._buttons[0].accessibility_name, "Скрытая реликвия")
	relic._previous.pressed.emit()
	assert_eq(relic._page, 0)


func test_act2_bestiary_reuses_combat_art_and_hides_undiscovered_enemies() -> void:
	profile.enemies = {"gart": true, "road_field_medic": true}
	var before: Dictionary = profile.enemies.duplicate(true)
	var screen := _open()
	screen._tabs[1].pressed.emit()
	var bestiary: Control = screen._bestiary
	assert_eq(bestiary._count.text, "Встречено 2 / 37")
	var index: int = bestiary._enemy_ids.find("gart")
	bestiary._show_page(floori(float(index) / bestiary._page_size))
	bestiary._slots[index % bestiary._page_size].pressed.emit()
	assert_eq(bestiary._title.text, "Гарт")
	assert_not_null(bestiary._stage.actors[bestiary._selected].sprite)
	assert_true(bestiary._description.text.contains("50%"))
	index = bestiary._enemy_ids.find("royal_deserter_shield")
	bestiary._show_page(floori(float(index) / bestiary._page_size))
	bestiary._slots[index % bestiary._page_size].pressed.emit()
	assert_eq(bestiary._title.text, "Неизвестный противник")
	assert_true(bestiary._stage.actors[bestiary._selected].is_empty())
	assert_eq(profile.enemies, before)
	for id in ARCHIVE.ACT2_ENEMY_IDS:
		var data := load("res://resources/units/%s.tres" % id) as UnitData
		assert_not_null(data, id)
		if data != null:
			assert_not_null(bestiary._idle_portrait(data), id)
