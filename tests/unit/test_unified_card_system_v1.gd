extends GutTest

const SKIN := preload("res://scripts/ui/unified_card_skin.gd")
const DEVELOP := preload("res://scripts/reward/hero_development.gd")
const TROPHY := preload("res://scripts/reward/elite_trophy.gd")
const WAGER := preload("res://scripts/reward/death_wager_view.gd")
const MERCHANT := preload("res://scripts/table/merchant_view.gd")
const FATE := preload("res://scenes/table/fate_spread_overlay.tscn")
const CHAPEL := preload("res://scripts/table/chapel_face.gd")
const C10 := preload("res://scripts/ui/chapel_card.gd")

func after_each() -> void:
	RunState.reset_run()

func test_menu_cards_share_textures_without_importing_the_live_table_renderer() -> void:
	# A first editor scan loads RunState before the table's tarot art is imported.
	var hero_skin := preload("res://scripts/class_select/class_select_card_skin.gd")
	var typography := preload("res://scripts/ui/misdeal_typography.gd")
	var dialog := preload("res://scripts/ui/system_dialog.gd")
	assert_eq(dialog.TYPOGRAPHY, typography)
	assert_eq(hero_skin.heading_font(), typography.face())
	assert_ne(hero_skin.C10.CHAPEL, CHAPEL)
	assert_eq(hero_skin.C10.CHAPEL.FACE, CHAPEL.FACE)
	assert_eq(hero_skin.C10.CHAPEL.GLASS, CHAPEL.GLASS)
	assert_eq(hero_skin.C10.CHAPEL.SEALS, CHAPEL.SEALS)

func _rest_rect(layer: Control) -> Rect2:
	return Rect2(layer.get_meta("physical_rest", layer.position), layer.size)

func _assert_face(button: Button) -> void:
	var face := button.get_node("UnifiedCardFrame") as TextureRect
	assert_eq(_rest_rect(face), Rect2(Vector2.ZERO, button.size))
	assert_eq(face.texture, CHAPEL.FACE)
	assert_true(SKIN.is_open_face(face))
	assert_true(face.get_node("PaperCut").visible)
	var aperture := button.get_node("PrintedAperture") as TextureRect
	var panel := aperture.get_node("ChapelPanel") as TextureRect
	assert_eq((aperture.texture as AtlasTexture).atlas, CHAPEL.GLASS)
	assert_eq((panel.texture as AtlasTexture).atlas, CHAPEL.GLASS)
	assert_eq(aperture.mouse_filter, Control.MOUSE_FILTER_IGNORE)
	assert_eq(panel.mouse_filter, Control.MOUSE_FILTER_IGNORE)
	assert_almost_eq(panel.position.y + panel.size.y, button.size.y, 0.01)
	var art := button.get_node("RewardArt" if button.has_node("RewardArt") else "DevelopmentArt") as TextureRect
	assert_true(_rest_rect(aperture).encloses(_rest_rect(art)))
	assert_eq(button.get_node("Title").get_theme_color("font_color"), C10.TITLE)
	assert_not_null(face.get_node_or_null("PaperStock"))
	assert_eq(face.mouse_filter, Control.MOUSE_FILTER_IGNORE)
	var cta := button.get_node("UnifiedAction") as TextureRect
	assert_true(_rest_rect(face).encloses(_rest_rect(cta)))
	assert_eq(cta.mouse_filter, Control.MOUSE_FILTER_IGNORE)
	for child in button.get_children():
		if child is Label:
			assert_true(_rest_rect(face).encloses(_rest_rect(child)), str(child.name))
			assert_false(_rest_rect(cta).intersects(_rest_rect(child)), child.text)
			assert_false(_rest_rect(art).intersects(_rest_rect(child)), child.text)
			assert_eq(child.get_visible_line_count(), child.get_line_count(), child.text)
			assert_lte(float(child.get_line_count() * child.get_line_height()), child.size.y + 1, child.text)

func test_bonus_projection_wraps_between_stat_pairs() -> void:
	var view := DEVELOP.new()
	add_child_autofree(view)
	var stats := "Макс. HP: 108.0 → 90.0\nАтак/с: 1.39 → 1.54\nМин. дистанция: 0.0 → 40.0\nСкорость: 72.0 → 97.2"
	var offers: Array[Dictionary] = [
		{"index": 0, "title": "ЗВЕРИНАЯ ТРОПА", "role": "СЛЕДОПЫТ", "art": SKIN.FRAME, "effect": "+35% ДВИЖЕНИЕ", "tooltip": "", "projection": stats},
	]
	view.build(offers, "ЕЩЁ ОДНА СТАВКА", "I", "ПКМ")
	await get_tree().process_frame
	assert_eq(view._quote.get_line_count(), 2)
	assert_eq(view._quote.get_visible_line_count(), 2)
	assert_true(view._quote.text.ends_with("Скорость: 72.0 → 97.2"))
	assert_true(view._quote.text.contains("1.54\nМин. дистанция"))


func test_development_and_wager_use_same_face_and_keep_real_selection() -> void:
	var art := SKIN.FRAME
	var view := DEVELOP.new()
	add_child_autofree(view)
	var offers: Array[Dictionary] = [
		{"index": 0, "title": "ЖЕЛЕЗНАЯ КЛЯТВА", "role": "РЫЦАРЬ", "art": art, "effect": "+65 HP  •  −15% СКОРОСТЬ АТАКИ", "tooltip": "Полные сведения"},
		{"index": 1, "title": "РАЗМАШИСТЫЙ УДАР", "role": "РЫЦАРЬ", "art": art, "effect": "45% СПЛЭШ  •  −12% СКОРОСТЬ АТАКИ", "tooltip": "Полные сведения"},
	]
	offers[0].projection = "Макс. HP: 180 → 245"
	offers[1].projection = "Радиус: 0 → 72"
	view.build(offers, "РАЗВИТИЕ", "I", "ПКМ", true)
	view.update_text("Выберите улучшение", "")
	await get_tree().process_frame
	for button in view._buttons:
		_assert_face(button)
	watch_signals(view)
	assert_eq(view._quote.text, offers[0].projection)
	view._buttons[1].mouse_entered.emit()
	assert_eq(view._quote.text, offers[1].projection)
	view._buttons[1].mouse_exited.emit()
	assert_eq(view._quote.text, offers[0].projection)
	assert_signal_not_emitted(view, "chosen")
	view._buttons[1].pressed.emit()
	assert_signal_emitted_with_parameters(view, "chosen", [1])
	view.set_locked(true, 1)
	assert_eq(view._buttons[1].get_node("UnifiedAction/Caption").text, "ВЫБРАНО")
	assert_true(view._buttons[0].disabled)
	var wager := WAGER.new()
	add_child_autofree(wager)
	var ids: Array[String] = ["gold", "artifact:dead_mans_shield", "bonus_upgrade"]
	var rewards: Array[Dictionary] = [
		{"title": "ЗОЛОТОЙ КУШ", "description": "+60 золота"},
		{"title": "ЩИТ МЕРТВЕЦА", "description": RunState.get_artifact("dead_mans_shield").description},
		{"title": "УДВОИТЬ СТАВКУ", "description": "Получить ещё один выбор развития героя.\nДоп. развитие: 0/3"}
	]
	wager.build(ids, rewards, "ВЫИГРЫШ", "", "", true)
	await get_tree().process_frame
	for button in wager._buttons:
		_assert_face(button)
	_assert_trimmed_relic(wager._buttons[1], "dead_mans_shield")
	watch_signals(wager)
	wager._buttons[0].pressed.emit()
	assert_signal_emitted_with_parameters(wager, "chosen", [0])

func test_printed_development_keeps_real_effects_and_selection() -> void:
	var printed := preload("res://scripts/ui/tarot_printed_face.gd")
	var view := DEVELOP.new()
	add_child_autofree(view)
	var art := preload("res://scripts/ui/card_art_catalog.gd").get_upgrade_texture("knight_iron_oath")
	var offers: Array[Dictionary] = [
		{"index": 0, "title": "ЖЕЛЕЗНАЯ КЛЯТВА", "role": "РЫЦАРЬ", "art": art, "effect": "+65 HP  •  +15% ИНТЕРВАЛ АТАК", "tooltip": "Полные сведения"},
	]
	view.build(offers, "РАЗВИТИЕ", "I", "ПКМ", true)
	await get_tree().process_frame
	var button := view._buttons[0]
	var frame := button.get_node("UnifiedCardFrame") as TextureRect
	var aperture := button.get_node("PrintedAperture") as TextureRect
	var portrait := button.get_node("DevelopmentArt") as TextureRect
	assert_eq(frame.texture, CHAPEL.FACE)
	assert_ne(frame.texture, printed.rank_face(""))
	assert_true(SKIN.is_open_face(frame))
	assert_true(frame.get_node("PaperCut").visible)
	assert_true(_rest_rect(aperture).encloses(_rest_rect(portrait)))
	assert_eq(portrait.stretch_mode, TextureRect.STRETCH_KEEP_ASPECT_COVERED)
	assert_eq(portrait.texture, art)
	assert_eq(button.accessibility_description, "Полные сведения")
	assert_eq(button.get_node("Effect0").text, "+65 HP")
	assert_eq(button.get_node("Effect1").text, "+15% ИНТЕРВАЛ АТАК")
	assert_eq(button.get_node("Effect0").get_theme_color("font_color"), DEVELOP.PRINTED_POSITIVE)
	assert_eq(button.get_node("Effect1").get_theme_color("font_color"), DEVELOP.PRINTED_NEGATIVE)
	var bounds := button.get_global_rect()
	var lift := button.get_node("PhysicalCardLift")
	lift.pose(1, Vector2(0.3, 0.2))
	assert_eq(aperture.material, lift.projection)
	assert_eq(aperture.get_node("ChapelPanel").material, lift.projection)
	assert_eq(button.get_global_rect(), bounds)
	watch_signals(view)
	button.pressed.emit()
	assert_signal_emitted_with_parameters(view, "chosen", [0])
	view.set_locked(true, 0)
	assert_eq(button.get_node("UnifiedAction/Caption").text, "ВЫБРАНО")
	assert_true(button.disabled)

func _assert_trimmed_relic(button: Button, id: String) -> void:
	var art := button.get_node("RewardArt") as TextureRect
	var aperture := button.get_node("PrintedAperture") as TextureRect
	var original := ArtifactArtCatalog.get_reliquary_texture(id).get_image()
	var expected := original.get_region(original.get_used_rect())
	assert_eq(art.texture.get_image().get_data(), expected.get_data(), id + ": preserve exact visible pixels")
	var actual := _rest_rect(art)
	var safe := C10.relic_box(button.size, roundf(button.size.y * 0.47))
	assert_almost_eq(actual.position.x, safe.position.x, 0.001)
	assert_almost_eq(actual.position.y, safe.position.y, 0.001)
	assert_almost_eq(actual.size.x, safe.size.x, 0.001)
	assert_almost_eq(actual.size.y, safe.size.y, 0.001)
	assert_eq(art.stretch_mode, TextureRect.STRETCH_KEEP_ASPECT_CENTERED)
	assert_gt(art.size.y, 105.0)
	assert_true(_rest_rect(aperture).encloses(actual))
	assert_eq(button.get_node("Description").text, RunState.get_artifact(id).description)


func test_all_relics_trim_only_transparent_padding_and_fit_safe_aperture() -> void:
	var mask := CHAPEL.GLASS.get_image()
	var safe := C10.relic_box(Vector2(mask.get_size()), C10.WINDOW_Y)
	# Verify the entire inset is transparent, not just the bounding rectangle.
	var max_alpha := 0.0
	for y in range(ceili(safe.position.y), floori(safe.end.y)):
		for x in range(ceili(safe.position.x), floori(safe.end.x)):
			max_alpha = maxf(max_alpha, mask.get_pixel(x, y).a)
	assert_lt(max_alpha, 0.05, "No engraved aperture pixels obscure the safe art region")
	for id: String in RunState.ARTIFACT_PATHS:
		var original := ArtifactArtCatalog.get_reliquary_texture(id)
		var image := original.get_image()
		var used := image.get_used_rect()
		var cropped := ArtifactArtCatalog.get_trimmed_reliquary_texture(id).get_image()
		assert_eq(cropped.get_size(), used.size, id)
		assert_eq(cropped.get_data(), image.get_region(used).get_data(), id)
		assert_eq(ArtifactArtCatalog.get_reliquary_texture(id), original, "Canonical resource untouched")


func test_all_chapel_trophies_fit_long_titles_and_full_effects() -> void:
	RunState.reset_run()
	RunState.choose_protagonist("knight")
	var ids: Array[String] = []
	ids.assign(RunState.ARTIFACT_PATHS.keys())
	for offset in range(0, ids.size(), 3):
		var view := TROPHY.new()
		add_child_autofree(view)
		view.build(ids.slice(offset, offset + 3), "РЕЛИКВИИ", "", SKIN.FRAME, true)
		await get_tree().process_frame
		for index in view._cards.size():
			var card := view._cards[index]
			_assert_face(card)
			_assert_trimmed_relic(card, ids[offset + index])
			assert_gte(card.get_node("Description").get_theme_font_size("font_size"), 15)


func test_elite_selection_is_not_confirmation() -> void:
	RunState.reset_run()
	RunState.choose_protagonist("knight")
	var view := TROPHY.new()
	add_child_autofree(view)
	var ids: Array[String] = ["dead_mans_shield", "cracked_focus", "broken_crown"]
	view.build(ids, "РЕЛИКВИИ", "", SKIN.FRAME, true)
	await get_tree().process_frame
	for index in view._cards.size():
		_assert_face(view._cards[index])
		_assert_trimmed_relic(view._cards[index], ids[index])
	watch_signals(view)
	var original := view._quote.text
	view._cards[1].mouse_entered.emit()
	assert_eq(view._quote.text, view._previews[1].short)
	assert_eq(view._selected, 0)
	view._cards[1].mouse_exited.emit()
	assert_eq(view._quote.text, original)
	view._cards[1].pressed.emit()
	assert_eq(view._selected, 1)
	assert_eq(view._cards[1].get_node("UnifiedAction/Caption").text, "ВЫБРАНО")
	assert_eq(view._cards[0].get_node("UnifiedAction/Caption").text, "ВЫБРАТЬ")
	assert_false(view._cards[1].has_node("SelectedAction"))
	assert_signal_not_emitted(view, "confirmed")
	view._confirm.pressed.emit()
	assert_signal_emitted_with_parameters(view, "confirmed", [1])

func test_merchant_purchase_plate_displays_real_price_and_disabled_reason() -> void:
	RunState.reset_run()
	RunState.choose_protagonist("knight")
	RunState.gold = 100
	RunState.camp_stop = {"slot": 8, "stock": ["relic/dead_mans_shield", "heal"], "sold": []}
	var view := MERCHANT.new()
	add_child_autofree(view)
	view.build("ТОРГОВЕЦ", "")
	await get_tree().process_frame
	var offer: Dictionary = view._offers["relic/dead_mans_shield"]
	assert_eq(offer.plate.texture, MERCHANT.PRICE_SEAL)
	assert_eq(offer.card.get_node("UnifiedCardFrame").texture, CHAPEL.FACE)
	assert_eq(offer.card.get_node("ChapelArch").texture.atlas, CHAPEL.GLASS)
	assert_eq(offer.price.get_global_rect(), offer.button.get_global_rect())
	var lit: Color = offer.plate.self_modulate
	assert_true(offer.price.visible)
	RunState.gold = 0
	view.refresh()
	assert_true(offer.button.disabled)
	assert_true(offer.status.visible)
	assert_false(offer.status.text.is_empty())
	assert_eq(offer.plate.texture, MERCHANT.PRICE_SEAL)
	assert_lt(offer.plate.self_modulate.get_luminance(), lit.get_luminance())
	assert_eq(offer.status.get_global_rect(), offer.button.get_global_rect())

func test_future_and_empty_held_miniatures_do_not_reveal_art() -> void:
	RunState.reset_run()
	RunState.choose_protagonist("knight")
	var spread := FATE.instantiate()
	add_child_autofree(spread)
	await get_tree().process_frame
	for slot in spread.slot_panels:
		assert_null(slot.get_node("Art").texture)
		assert_eq(slot.get_node("DS3CardFrame").texture, SKIN.face(SKIN.MINI_SPLIT, true))
		assert_false(slot.get_node("DS3CardFrame/PaperCut").visible, "Unknown cards retain the old silhouette")
	assert_eq(spread.get_node("Frame/HeldPanel/DS3SidebarFrame").texture, SKIN.face(SKIN.MINI_SPLIT, true))
	assert_false(spread.boss_panel.visible)
	assert_false(spread.get_node("Frame/HeldPanel/DS3SidebarArtWell").visible)
	assert_eq(spread.get_node("Frame/DiscardPanel/CardLayer/DS3SidebarFrame").texture, SKIN.CARD_BACK)
	assert_false(spread.get_node("Frame/DiscardPanel/CardLayer/DS3SidebarFrame/PaperCut").visible)
	assert_null(spread.get_node("Frame/DiscardPanel/CardLayer/Art").texture)
	for slot in spread.slot_panels:
		assert_false(slot.get_node("DS3ArtWell").visible)
		assert_false(slot.get_node("DS3CardPrintedAperture").visible)

func test_fate_chapel_marks_use_base_tier_only_for_graded_fights() -> void:
	RunState.reset_run()
	RunState.choose_protagonist("knight")
	assert_eq(CHAPEL.spread_grade(RunState, "bone_patrol"), 1)
	assert_eq(CHAPEL.spread_grade(RunState, "iron_wall"), 2)
	assert_eq(CHAPEL.spread_grade(RunState, "death_wager"), 3)
	for id: String in ["ash_rest", "act2_two_uniforms", "act2_gart_xiii", RunState.BOSS_CARD_ID, ""]:
		assert_eq(CHAPEL.spread_grade(RunState, id), 0, id)

func _assert_chapel_mini(host: Control, art: TextureRect, title: Label, card_id: String, sidebar := false) -> void:
	var prefix := "DS3Sidebar" if sidebar else "DS3Card"
	var face := host.get_node(prefix + "Frame") as TextureRect
	var arch := host.get_node(prefix + "PrintedAperture") as TextureRect
	var seal := arch.get_node("PrintedFooterSeal") as TextureRect
	assert_eq(face.texture, CHAPEL.FACE)
	assert_true(SKIN.is_open_face(face))
	assert_true(arch.visible)
	assert_eq(arch.texture, CHAPEL.GLASS)
	assert_eq(arch.get_rect(), face.get_rect())
	var window := CHAPEL.spread_art(face.get_rect())
	assert_true(art.get_rect().is_equal_approx(window))
	assert_true(art.texture is AtlasTexture)
	var crop := art.texture as AtlasTexture
	assert_eq(crop.region, CHAPEL.crop_region(crop.atlas.get_size(), card_id, window.size.aspect()))
	assert_eq(seal.texture, CHAPEL.SEALS[CHAPEL.spread_grade(RunState, card_id)])
	assert_eq(seal.mouse_filter, Control.MOUSE_FILTER_IGNORE)
	assert_true(seal.get_rect().is_equal_approx(CHAPEL.spread_seal(Rect2(Vector2.ZERO, face.size))))
	assert_eq(title.get_visible_line_count(), title.get_line_count(), title.text)
	assert_lte(title.get_line_count(), 2, title.text)
	assert_lte(title.position.y + title.size.y, arch.position.y + seal.position.y, title.text)

func test_fate_chapel_known_to_unknown_refresh_preserves_privacy() -> void:
	RunState.reset_run()
	RunState.choose_protagonist("knight")
	RunState.resolved_card_ids.append("graveyard_ambush")
	RunState.cards_resolved = 1
	RunState.rejected_card_ids.append("bone_patrol")
	RunState.held_card_id = "grave_bell"
	RunState.held_card_return_at = 3
	var spread := FATE.instantiate()
	add_child_autofree(spread)
	await get_tree().process_frame
	var slot: Panel = spread.slot_panels[0]
	var frame := slot.get_node("DS3CardFrame") as TextureRect
	var art := slot.get_node("Art") as TextureRect
	var aperture := slot.get_node("DS3CardPrintedAperture") as TextureRect
	_assert_chapel_mini(slot, art, slot.get_node("CardTitle"), "graveyard_ambush")
	_assert_chapel_mini(spread.get_node("Frame/HeldPanel"), spread.held_art, spread.held_title, "grave_bell", true)
	_assert_chapel_mini(spread.discard_card_layer, spread.discard_art, spread.discard_title, "bone_patrol", true)
	var seal := aperture.get_node("PrintedFooterSeal") as TextureRect
	var lift := slot.get_node("PhysicalCardLift")
	lift.pose(1, Vector2(0.4, 0.3))
	assert_eq(lift.mode, 1)
	assert_eq(seal.material, lift.projection)
	RunState.reset_run()
	spread.refresh()
	assert_eq(frame.texture, SKIN.face(SKIN.MINI_SPLIT, true))
	assert_false(SKIN.is_open_face(frame))
	assert_null(art.texture)
	assert_false(aperture.visible)
	assert_null(seal.texture)
	assert_null(seal.material)
	assert_eq(lift.mode, 0)
	assert_false(frame.get_node("PaperCut").visible)
	assert_null(spread.get_node("Frame/HeldPanel/Art").texture)
	assert_null(spread.get_node("Frame/DiscardPanel/CardLayer/Art").texture)
	assert_false(spread.boss_panel.visible)

func test_fate_chapel_both_bosses_and_road_journal() -> void:
	RunState.reset_run()
	RunState.choose_protagonist("knight")
	RunState.cards_resolved = 12
	var spread := FATE.instantiate()
	add_child_autofree(spread)
	await get_tree().process_frame
	_assert_chapel_mini(spread.boss_panel, spread.boss_art, spread.boss_title, RunState.BOSS_CARD_ID)
	var road := preload("res://scripts/core/act2_southern_road_run.gd")
	var history := []
	var artwork := {}
	for card: Dictionary in road.CATALOG.data:
		if not card.has("art_path"):
			continue
		history.append({"id": card.id, "title": card.title, "result": "Пройдено"})
		artwork[card.id] = load(card.art_path)
		if history.size() == 12:
			break
	spread.road_view = {"history": history, "art": artwork, "rejected": 10,
		"boss_art": load(road.BOSS.art_path), "boss_won": true}
	spread.refresh()
	for i in range(12):
		var slot: Panel = spread.slot_panels[i]
		var art := slot.get_node("Art") as TextureRect
		_assert_chapel_mini(slot, art, slot.get_node("CardTitle"), history[i].id)
		assert_eq((art.texture as AtlasTexture).atlas, artwork[history[i].id])
		assert_eq(slot.get_node("CardTitle").text, history[i].title)
	_assert_chapel_mini(spread.boss_panel, spread.boss_art, spread.boss_title, road.BOSS_ID)
	assert_eq(spread.boss_art.texture.atlas, spread.road_view.boss_art)
	assert_null(spread.held_art.texture)
	assert_null(spread.discard_art.texture)
	spread.road_view.history.clear()
	spread.road_view.boss_won = false
	spread.refresh()
	assert_false(spread.boss_panel.visible)
	assert_null(spread.boss_art.texture)
	assert_null(spread.boss_panel.get_node("DS3CardPrintedAperture/PrintedFooterSeal").texture)

func test_fate_readout_larger_without_moving_slots_or_revealing_unknowns() -> void:
	RunState.reset_run()
	RunState.choose_protagonist("knight")
	var spread := FATE.instantiate()
	add_child_autofree(spread)
	await get_tree().process_frame
	assert_eq(spread.subtitle.get_theme_font_size("font_size"), 16)
	assert_eq(spread.counts_label.get_theme_font_size("font_size"), 15)
	assert_eq(spread.phase_label.get_theme_font_size("font_size"), 14)
	assert_eq(spread.held_status.get_theme_font_size("font_size"), 14)
	assert_eq(spread.discard_status.get_theme_font_size("font_size"), 14)
	assert_eq(spread.close_button.get_theme_font_size("font_size"), 14)
	for index in range(12):
		assert_eq(spread.slot_panels[index].get_node("Roman").get_theme_font_size("font_size"), 14)
		assert_null(spread.slot_panels[index].get_node("Art").texture)
	for slot in [4, 8, 12]:
		RunState.cards_resolved = slot
		spread.refresh()
		for label: Label in [spread.subtitle, spread.counts_label, spread.phase_label, spread.held_status, spread.discard_status]:
			var font := label.get_theme_font("font")
			var point := label.get_theme_font_size("font_size")
			assert_lte(font.get_string_size(label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, point).x, label.size.x + 0.01, label.text)
			assert_lte(font.get_height(point), label.size.y + 0.01, label.text)


func test_fate_printed_arc_painter_order_and_roman_reset() -> void:
	RunState.reset_run()
	RunState.choose_protagonist("knight")
	var spread := FATE.instantiate()
	add_child_autofree(spread)
	await get_tree().process_frame
	var geometry := preload("res://scripts/table/fate_spread_geometry.gd")
	for index in range(12):
		var slot: Panel = spread.slot_panels[index]
		assert_eq(slot.size, geometry.SLOT_SIZE)
		assert_eq(slot.position, geometry.SLOT_CENTERS[index] - geometry.SLOT_SIZE * 0.5)
	# On both arcs, the higher neighbour is painted last to protect its title.
	for pair in [[3, 4], [4, 5], [9, 8], [10, 9]]:
		assert_gt(spread.slot_panels[pair[0]].get_index(), spread.slot_panels[pair[1]].get_index())
	var fourth: Label = spread.slot_panels[3].get_node("Roman")
	var fifth: Label = spread.slot_panels[4].get_node("Roman")
	assert_eq(fourth.position, Vector2(-4.0, -14.0))
	assert_eq(fifth.position, Vector2(-55.0, 18.0))
	for index in range(5):
		RunState.resolved_card_ids.append("graveyard_ambush")
	RunState.cards_resolved = 5
	spread.refresh()
	assert_eq(fourth.position, Vector2(103.0, 38.0))
	assert_eq(fifth.position, Vector2(103.0, 38.0))
	RunState.reset_run()
	spread.refresh()
	assert_eq(fourth.position, Vector2(-4.0, -14.0))
	assert_eq(fifth.position, Vector2(-55.0, 18.0))
	assert_null(spread.slot_panels[3].get_node("Art").texture)


func test_c2_face_assets_and_gold_action() -> void:
	assert_eq(SKIN.FRAME.resource_path, "res://assets/pixel/ui/physical_cards_c2/bronze_face.webp")
	assert_eq(SKIN.CARD_BACK.resource_path, "res://assets/pixel/ui/cursed_deck_v2/card_back.webp")
	assert_eq(SKIN.UNKNOWN.resource_path, "res://assets/pixel/ui/cursed_deck_v2/card_unknown.webp")
	assert_eq(SKIN.FRAME.get_size(), Vector2(520, 908))
	assert_eq(SKIN.CARD_BACK.get_size(), Vector2(512, 768))
	assert_eq(SKIN.UNKNOWN.get_size(), Vector2(512, 768))
	assert_ne(SKIN.FRAME, SKIN.UNKNOWN)
	assert_ne(SKIN.CARD_BACK, SKIN.UNKNOWN)
	var idle := SKIN.button_texture("idle").get_image()
	assert_lt(idle.get_pixel(128, 24).a, 0.01, "Unadorned central printed action")
	assert_gt(idle.get_pixel(128, 1).a, 0.3, "Thin printed rule is visible")
	assert_ne(SKIN.button_texture("idle"), SKIN.button_texture("hover"))
	assert_ne(SKIN.button_texture("pressed"), SKIN.button_texture("disabled"))
	var button := Button.new()
	add_child_autofree(button)
	button.size = Vector2(272, 338)
	var frame := SKIN.mount(button, Rect2(Vector2.ZERO, button.size))
	var action := SKIN.action(button, Rect2(20, 286, 232, 39))
	assert_eq(action.get_node("Caption").get_theme_color("font_color"), SKIN.GOLD)
	SKIN.refresh(button, frame, action, true)
	assert_true(frame.get_node("PaperFocus").visible)
	assert_eq(action.texture, SKIN.button_texture("pressed"))


func _contrast(foreground: Color, background: Color) -> float:
	var light := foreground.srgb_to_linear().get_luminance()
	var dark := background.srgb_to_linear().get_luminance()
	return (maxf(light, dark) + 0.05) / (minf(light, dark) + 0.05)


func test_c2_copy_contrast_and_semantic_colors_on_actual_face() -> void:
	var image := SKIN.FRAME.get_image()
	for point in [Vector2i(260, 70), Vector2i(260, 470), Vector2i(260, 635), Vector2i(260, 810)]:
		var paper := image.get_pixelv(point)
		assert_gt(paper.a, 0.97, "Copy area stays effectively opaque")
		# The physical stock is rendered beneath the slightly translucent edge/ink.
		var surface := SKIN.stock_style(false, Vector2(260, 454)).bg_color.blend(paper)
		assert_eq(surface.a, 1.0)
		for pigment in [SKIN.GOLD, SKIN.COPY, SKIN.MUTED, SKIN.POSITIVE, SKIN.NEGATIVE, SKIN.DISABLED]:
			assert_gt(_contrast(pigment, surface), 4.5, "Readable face at %s: %s" % [point, pigment])
	var spread := FATE.instantiate()
	RunState.choose_protagonist("knight")
	RunState.resolved_card_ids.append("graveyard_ambush")
	RunState.cards_resolved = 1
	add_child_autofree(spread)
	await get_tree().process_frame
	var title := spread.slot_panels[0].get_node("CardTitle") as Label
	assert_eq(title.get_theme_color("font_color"), Color("ead9b9"))
	assert_eq(spread.slot_panels[0].get_node("DS3CardFrame").texture, CHAPEL.FACE)
	assert_true(spread.slot_panels[0].get_node("DS3CardPrintedAperture").visible)
	assert_true(spread.slot_panels[0].get_node("DS3CardFrame/PaperCut").visible)

func test_protagonist_cards_share_chapel_stock_and_stable_click_area() -> void:
	RunState.reset_run()
	var scene := load("res://scenes/class_select/class_select.tscn").instantiate() as Control
	add_child_autofree(scene)
	await get_tree().process_frame
	var button := scene.get_node("Frame/Cards/Ranger") as Button
	var frame := button.get_node("UnifiedCardFrame") as TextureRect
	assert_eq(frame.texture, CHAPEL.FACE)
	for hero in ["Knight", "Ranger", "Mage"]:
		var option := scene.get_node("Frame/Cards/" + hero)
		assert_eq(option.get_node("ChapelArch").texture.atlas, CHAPEL.GLASS)
		assert_true(option.get_node("ChapelArch").get_rect().encloses(option.get_node("ChosenSeal").get_rect()))
	assert_not_null(frame.get_node_or_null("PaperStock"))
	var before := button.get_global_rect()
	var rest_z := button.z_index
	var lift := button.get_node("PhysicalCardLift")
	var expected_tilt: Vector2 = lift.target_angles(SKIN.pointer_tilt(button))
	var old_material := frame.material
	button.mouse_entered.emit()
	await get_tree().create_timer(0.25).timeout
	assert_eq(button.get_global_rect(), before, "The clickable hitbox stays fixed")
	assert_almost_eq(lift.elevation, 1.0, 0.01)
	assert_gt(float(lift.projection.get_shader_parameter("face_scale")), 1.0)
	assert_lt(lift.angles.distance_to(expected_tilt), 0.005)
	assert_eq(frame.material, lift.projection)
	assert_true(lift.cast_shadow.visible)
	assert_false(lift.stock.visible)
	assert_eq(button.z_index, maxi(rest_z, SKIN.PHYSICAL_Z_INDEX))
	var stock := frame.get_node("PaperStock") as Panel
	var raised_stock := stock.get_theme_stylebox("panel") as StyleBoxFlat
	assert_gt(raised_stock.shadow_size, 0)
	button.button_down.emit()
	await get_tree().create_timer(0.13).timeout
	assert_almost_eq(lift.elevation, -1.0, 0.01)
	assert_lt(float(lift.projection.get_shader_parameter("face_scale")), 1.0)
	assert_lt(float(lift.projection.get_shader_parameter("height_px")), 0.0)
	assert_lt(lift.angles.length(), 0.005)
	button.mouse_exited.emit()
	await get_tree().create_timer(0.25).timeout
	assert_eq(frame.position, Vector2.ZERO)
	assert_eq(frame.scale, Vector2.ONE)
	assert_eq(frame.rotation, 0.0)
	assert_eq(button.z_index, rest_z)
	assert_eq(frame.material, old_material)
	assert_false(lift.cast_shadow.visible)
	assert_true(lift.stock.visible)
	# The previously selected card remains raised above neutral cards when
	# pointer feedback ends, without selecting a protagonist.
	button.pressed.emit()
	button.mouse_entered.emit()
	await get_tree().create_timer(0.25).timeout
	assert_eq(button.z_index, SKIN.PHYSICAL_Z_INDEX)
	button.mouse_exited.emit()
	await get_tree().create_timer(0.25).timeout
	assert_eq(button.z_index, 15)
	assert_false(RunState.has_chosen_protagonist())

func test_ds3_table_faces_use_stock_without_replacing_live_art() -> void:
	var ds3 := preload("res://scripts/ui/card_ds3_skin.gd")
	var button := Button.new()
	add_child_autofree(button)
	var art := TextureRect.new()
	art.name = "Art"
	art.texture = SKIN.CARD_BACK
	button.add_child(art)
	for key in ["Title", "Type", "Description", "Hint", "Mark"]:
		var label := Label.new()
		label.name = key
		button.add_child(label)
	assert_true(ds3.apply_table(button, false, true))
	var frame := button.get_node("DS3CardFrame") as TextureRect
	var stock := preload("res://scripts/ui/tarot_card_stock.gd")
	var printed := preload("res://scripts/ui/tarot_printed_face.gd")
	var pilot := OS.get_environment("MISDEAL_CARDS51") != "0"
	assert_eq(frame.texture, printed.rank_face("", not pilot))
	assert_eq(button.has_node("PrintedOfferRule"), pilot)
	if pilot:
		var rule := button.get_node("PrintedOfferRule") as TextureRect
		assert_eq(rule.mouse_filter, Control.MOUSE_FILTER_IGNORE)
		assert_not_null(rule.texture)
		var heading := button.get_node("Title") as Label
		var regular := heading.get_theme_font("font")
		for id in ["funeral_procession", "chained_prisoner", "firing_square"]:
			var title: String = RunState.get_card(id).title
			heading.text = title
			ds3.fit_table_copy(heading, 22, 15, 2)
			assert_eq(heading.text, title)
			assert_eq(heading.get_line_count(), 2, id)
			assert_eq(heading.get_visible_line_count(), 2, id)
			var space := title.find(" ")
			assert_eq(heading.get_character_bounds(0).position.y, heading.get_character_bounds(space - 1).position.y, id)
			assert_eq(heading.get_character_bounds(space + 1).position.y, heading.get_character_bounds(title.length() - 1).position.y, id)
		heading.text = "Последнее предложение Гарта"
		ds3.fit_table_copy(heading, 18, 15, 2)
		assert_true(heading.get_line_count() <= 2, "Gart lines=%s size=%s point=%s" % [heading.get_line_count(), heading.size, heading.get_theme_font_size("font_size")])
		assert_eq(heading.get_visible_line_count(), heading.get_line_count())
		assert_eq(heading.text, "Последнее предложение Гарта")
		heading.text = "Крипта"
		ds3.fit_table_copy(heading, 18, 15, 2)
		heading.size.x = 148.0
		heading.text = "Последнее предложение Гарта"
		ds3.fit_table_copy(heading, 18, 15, 2)
		assert_eq(heading.get_line_count(), 2)
		assert_almost_eq(heading.size.x * heading.scale.x, 148.0, 0.01)
		heading.text = "Крипта"
		ds3.fit_table_copy(heading, 18, 15, 2)
		assert_eq(heading.scale.x, 1.0)
		assert_eq(heading.size.x, 148.0)
		assert_eq(heading.get_theme_font("font"), regular)
		assert_eq(heading.get_theme_font_size("font_size"), 18)
		assert_eq(rule.get_rect().get_center(), Vector2(92.5, 245))
	var aperture := button.get_node("PrintedAperture") as TextureRect
	assert_eq(aperture.get_rect(), art.get_rect())
	assert_eq(aperture.texture, printed.aperture())
	assert_eq(aperture.mouse_filter, Control.MOUSE_FILTER_IGNORE)
	assert_true(SKIN.is_open_face(frame))
	assert_eq(frame.size, Vector2(185 if pilot else 211, 338))
	assert_eq(frame.get_node("PaperCut/EndGrain").texture, stock.textures()["cut"])
	assert_eq(ds3.table_back_texture(), stock.back_texture())
	assert_not_null(frame.get_node_or_null("PaperStock"))
	assert_eq(art.texture, SKIN.CARD_BACK)
	assert_eq(button.get_node("Art"), art)
	assert_eq(frame.mouse_filter, Control.MOUSE_FILTER_IGNORE)


func test_printed_trial_descriptions_fit_full_bounds_and_restore_short_copy() -> void:
	var ds3 := preload("res://scripts/ui/card_ds3_skin.gd")
	var button := Button.new()
	add_child_autofree(button)
	var art := TextureRect.new()
	art.name = "Art"
	art.texture = SKIN.CARD_BACK
	button.add_child(art)
	for key in ["Title", "Type", "Description", "Hint", "Mark"]:
		var label := Label.new()
		label.name = key
		button.add_child(label)
	assert_true(ds3.apply_table(button, false, true))
	var body := button.get_node("Description") as Label
	var original_position := body.position
	var original_size := body.size
	var original_font := body.get_theme_font("font")
	var card_paths := [
		"res://resources/cards/cursed_armory.tres",
		"res://resources/cards/cursed_kennels.tres",
		"res://resources/cards/qa_combat_diversity/armory_trial.tres",
		"res://resources/cards/qa_combat_diversity/kennels_trial.tres",
	]
	for path: String in card_paths:
		var card := load(path) as RunCardData
		assert_not_null(card)
		var copy := card.card_preview if not card.card_preview.is_empty() else card.card_text
		body.text = copy
		ds3.fit_table_copy(body, 16, 13, 3)
		var point := body.get_theme_font_size("font_size")
		var bounds := body.get_theme_font("font").get_multiline_string_size(copy, HORIZONTAL_ALIGNMENT_CENTER, body.size.x, point)
		assert_lte(bounds.y, body.size.y, path + " full description bounds")
		assert_lte(body.get_line_count(), 3, path)
		assert_eq(body.get_visible_line_count(), body.get_line_count(), path)
		assert_eq(body.text, copy, path)
		assert_eq(body.position, original_position, path)
		assert_almost_eq(body.size.x * body.scale.x, original_size.x, 0.01, path)
		assert_eq(body.size.y, original_size.y, path)
		assert_between(point, 13, 16, path)
		body.text = "Крипта"
		ds3.fit_table_copy(body, 16, 13, 3)
		assert_eq(body.get_theme_font_size("font_size"), 16)
		assert_eq(body.size, original_size)
		assert_eq(body.scale.x, 1.0)
		assert_eq(body.get_theme_font("font"), original_font)


func test_printed_previews_do_not_mutate_canonical_cards() -> void:
	var skin := preload("res://scripts/table/table_offer_skin.gd")
	var expected := {
		"lost_purse": "Монеты в кошеле. Мёртвая рука сжимается.",
		"whispering_well": "Чёрная вода шепчет знакомыми голосами.",
		"bone_warden": "Удар по площади. Подкрепление при 50% здоровья.",
		"gravedigger_shop": "По одному боевому секрету на героя.",
		"ash_rest": "Тёплый пепел хранит следы былых спутников.",
		"wizard_tithe": "Золото, кровь или долг волшебнику.",
	}
	for id: String in expected:
		var card := load("res://resources/cards/%s.tres" % id) as RunCardData
		assert_not_null(card)
		var original := card.card_text
		assert_eq(skin.authored_printed_preview(card), expected[id])
		assert_true(skin.authored_printed_preview(card).length() <= 56)
		assert_eq(card.card_text, original)
		assert_eq(card.card_preview, "")

func test_nonpilot_table_preserves_dark_stock_and_live_hint() -> void:
	var ds3 := preload("res://scripts/ui/card_ds3_skin.gd")
	var stock := preload("res://scripts/ui/tarot_card_stock.gd")
	var button := Button.new()
	add_child_autofree(button)
	var art := TextureRect.new()
	art.name = "Art"
	art.texture = SKIN.CARD_BACK
	button.add_child(art)
	for key in ["Title", "Type", "Description", "Hint", "Mark"]:
		var label := Label.new()
		label.name = key
		button.add_child(label)
	assert_true(ds3.apply_table(button))
	assert_false(button.has_node("PrintedAperture"))
	assert_false(button.has_node("PrintedFooterSeal"))
	assert_eq(button.get_node("DS3CardFrame").texture, stock.rank_face(""))
	assert_eq(button.size, Vector2(211, 338))
	assert_eq(art.texture, SKIN.CARD_BACK)
	assert_eq(art.stretch_mode, TextureRect.STRETCH_KEEP_ASPECT_CENTERED)
	ds3.update_table_type(button, "БОСС")
	assert_eq(button.get_node("DS3CardFrame").texture, stock.rank_face("БОСС"))
	ds3.update_printed_footer(button)
	assert_true(button.get_node("Hint").visible)

func test_continuous_pointer_motion_only_retargets_lean_and_shadow_tracks_contact() -> void:
	var button := Button.new()
	add_child_autofree(button)
	button.size = Vector2(260, 454)
	var frame := SKIN.mount(button, Rect2(Vector2.ZERO, button.size))
	var layers := SKIN.prepare_physical_layers(button, ["UnifiedCardFrame"])
	var stock := frame.get_node("PaperStock") as Panel
	var style := stock.get_theme_stylebox("panel") as StyleBoxFlat
	var rest_shadow := style.shadow_size
	var cut := frame.get_node("PaperCut/EndGrain") as TextureRect
	var rest_cut := cut.position
	var hitbox := button.get_global_rect()
	var lift := button.get_node("PhysicalCardLift")
	SKIN.animate_physical_layers(button, layers, true, false, Vector2(-1, 0))
	var elevation_tween: Tween = lift._elevation_tween
	var shadow_tween: Tween = stock.get_meta("physical_shadow")
	assert_eq(style.shadow_size, rest_shadow, "The shadow does not jump when lift begins")
	# Simulated cursor sweep faster than the full hover duration.
	for i in 8:
		SKIN.animate_physical_layers(button, layers, true, false, Vector2(lerpf(-1.0, 1.0, float(i) / 7.0), 0))
		assert_eq(lift._elevation_tween, elevation_tween)
		assert_eq(stock.get_meta("physical_shadow"), shadow_tween)
		await get_tree().create_timer(0.025).timeout
	assert_almost_eq(lift.elevation, 1.0, 0.01)
	assert_eq(style.shadow_size, 12)
	assert_gt(cut.position.y, rest_cut.y, "Lift reveals more of the real cut")
	assert_eq(stock.get_theme_stylebox("panel"), style, "Reuse one stock style")
	await get_tree().create_timer(0.12).timeout
	assert_lt(lift.angles.distance_to(lift.target_angles(Vector2(1, 0))), 0.005)
	SKIN.animate_physical_layers(button, layers, false, true)
	await get_tree().create_timer(0.12).timeout
	assert_eq(style.shadow_size, 3, "Pressed card makes a tight contact shadow")
	assert_lt(cut.position.y, rest_cut.y)
	assert_gt(cut.position.y, 0.0, "Stock remains solid when pressed")
	assert_lt(float(lift.projection.get_shader_parameter("height_px")), 0.0)
	assert_eq(button.get_global_rect(), hitbox)
	SKIN.reset_physical_layers(button, layers)
	assert_eq(style.shadow_size, rest_shadow)
	assert_eq(cut.position, rest_cut)
	assert_eq(frame.position, Vector2.ZERO)
	assert_eq(frame.rotation, 0.0)
	assert_eq(frame.scale, Vector2.ONE)
	assert_eq(button.get_global_rect(), hitbox)


func test_open_card_cut_uses_face_silhouette_not_a_second_rectangle() -> void:
	var button := Button.new()
	add_child_autofree(button)
	button.size = Vector2(260, 454)
	var hitbox := button.get_global_rect()
	var frame := SKIN.mount(button, Rect2(Vector2.ZERO, button.size))
	var paper := frame.get_node("PaperCut") as Control
	var bottom := paper.get_node("EndGrain") as TextureRect
	var core := paper.get_node("PaperCore") as TextureRect
	var seam := paper.get_node("FaceSeam") as TextureRect
	assert_eq(SKIN.FRAME.get_image().get_size(), Vector2i(520, 908), "Deriving masks cannot resize approved art")
	assert_eq(frame.texture, SKIN.FRAME)
	assert_true(paper.show_behind_parent)
	assert_eq(bottom.mouse_filter, Control.MOUSE_FILTER_IGNORE)
	assert_eq(core.mouse_filter, Control.MOUSE_FILTER_IGNORE)
	assert_eq(seam.mouse_filter, Control.MOUSE_FILTER_IGNORE)
	assert_eq(bottom.size, frame.size)
	assert_eq(bottom.texture, core.texture)
	assert_eq(core.texture, seam.texture)
	assert_gt(bottom.position.y, core.position.y)
	assert_gt(core.position.y, seam.position.y)
	assert_gt(bottom.position.y + bottom.size.y, frame.size.y, "Actual cut is exposed below the face")
	assert_gt(bottom.position.x + bottom.size.x, frame.size.x, "Actual cut is exposed on the side")
	var alpha := bottom.texture.get_image()
	assert_lt(alpha.get_pixel(0, 0).a, 0.1, "Rounded transparent corner, not a solid box")
	assert_gt(alpha.get_pixel(130, 227).a, 0.99)
	var focus := frame.get_node("PaperFocus") as TextureRect
	var light := focus.texture.get_image()
	assert_lt(light.get_pixel(130, 227).a, 0.05, "No glow over art/copy")
	SKIN.set_face_texture(frame, SKIN.UNKNOWN)
	assert_false(paper.visible)
	SKIN.set_face_texture(frame, SKIN.FRAME)
	assert_true(paper.visible)
	assert_eq(button.get_global_rect(), hitbox)

func test_read_only_miniature_lifts_only_revealed_face() -> void:
	var row := HBoxContainer.new()
	add_child_autofree(row)
	var host := Panel.new()
	host.custom_minimum_size = Vector2(100, 140)
	row.add_child(host)
	var frame := SKIN.mount(host, Rect2(Vector2.ZERO, Vector2(100, 140)))
	var art := TextureRect.new()
	host.add_child(art)
	SKIN.place(art, Rect2(10, 10, 80, 80))
	SKIN.bind_face_preview(host, frame, [frame, art], "mini", true)
	await get_tree().process_frame
	var lift := host.get_node("PhysicalCardLift")
	var bounds := host.get_global_rect()
	assert_eq(row.get_child_count(), 1, "Shadow never adds a layout slot")
	host.mouse_entered.emit()
	await get_tree().create_timer(0.25).timeout
	assert_almost_eq(lift.elevation, 1.0, 0.01)
	assert_eq(art.material, lift.projection)
	assert_eq(host.get_global_rect(), bounds)
	SKIN.set_face_texture(frame, SKIN.face(SKIN.MINI_SPLIT, true))
	assert_eq(lift.mode, 0)
	assert_null(art.material)
	host.mouse_entered.emit()
	assert_eq(lift.mode, 0, "Unknown face never projects")
	assert_false(lift.cast_shadow.visible)


func test_all_nine_development_cards_use_unique_approved_game_art() -> void:
	var catalog := preload("res://scripts/ui/card_art_catalog.gd")
	var unification := preload("res://scripts/ui/card_unification_v1.gd")
	assert_eq(unification.UPGRADES_V2.size(), catalog.UPGRADE_INDEX.size())
	var images: Dictionary = {}
	for id in catalog.UPGRADE_INDEX:
		assert_true(unification.UPGRADES_V2.has(id), "Missing V2 override: " + id)
		var selected_path: String = unification.UPGRADES_V3.get(id, unification.UPGRADES_V2[id])
		var path: String = unification.ROOT.path_join(selected_path)
		assert_true(FileAccess.file_exists(path), path)
		var texture: Texture2D = catalog.get_upgrade_texture(id)
		assert_not_null(texture, id)
		if texture == null:
			continue
		assert_eq(texture.get_size(), Vector2(608, 388), "No legacy atlas fallback: " + id)
		var image := texture.get_image()
		var original := Image.new()
		assert_eq(original.load_webp_from_buffer(FileAccess.get_file_as_bytes(path)), OK)
		assert_eq(image.get_data(), original.get_data(), "Exact live art: " + id)
		var digest := FileAccess.get_sha256(path)
		assert_false(images.has(digest), "Unique picture for each skill")
		images[digest] = true
	assert_eq(images.size(), 9)


func test_merchant_reprices_unsold_relics_after_key_purchase() -> void:
	RunState.reset_run()
	RunState.choose_protagonist("knight")
	RunState.gold = 200
	RunState.camp_stop = {"slot": 8, "stock": ["relic/usurer_key", "relic/iron_rosary", "heal"], "sold": []}
	var stops := preload("res://scripts/core/run_camp_stops.gd")
	var view := MERCHANT.new()
	add_child_autofree(view)
	view.build("ТОРГОВЕЦ", "")
	await get_tree().process_frame
	assert_eq(view._offers["relic/usurer_key"].price.text, "50 ЗОЛОТА")
	assert_eq(view._offers["relic/iron_rosary"].price.text, "50 ЗОЛОТА")
	assert_true(stops.apply(RunState, "relic/usurer_key"))
	view.refresh()
	assert_eq(view._offers["relic/usurer_key"].status.text, "Куплено")
	assert_eq(view._offers["relic/iron_rosary"].price.text, "40 ЗОЛОТА")
	assert_eq(view._offers["heal"].price.text, "25 ЗОЛОТА")
	assert_not_null(view._offers["relic/iron_rosary"].art.texture)


func test_selected_knight_v3_files_and_v2_fallback_are_exact() -> void:
	var catalog := preload("res://scripts/ui/card_art_catalog.gd")
	var unification := preload("res://scripts/ui/card_unification_v1.gd")
	var approved := {
		"knight_iron_oath": "1b5c9ed4da15271d59dee74363a327f39bf2f6c2dceec9016def9f66561c1880",
		"knight_executioner": "65d9780810499006bdc16d3efa1b789bd9d8eca9b43febf16b6bd70088863eaa",
		"knight_cleaver": "9f4df52c122a763c7cc084e90571e78bb368816dec0cbada63e72e2a68060c9d",
	}
	assert_eq(unification.UPGRADES_V3.size(), approved.size())
	for id in approved:
		var path: String = unification.ROOT.path_join(unification.UPGRADES_V3[id])
		assert_eq(FileAccess.get_sha256(path), approved[id], "Exact selected panel: " + id)
		var selected := catalog.get_upgrade_texture(id)
		assert_not_null(selected, id)
		# Simulate a missing/invalid V3 result without modifying the assets.
		unification._texture_cache[path] = null
		var fallback := catalog.get_upgrade_texture(id)
		unification._texture_cache[path] = selected
		var original := Image.new()
		var old_path: String = unification.ROOT.path_join(unification.UPGRADES_V2[id])
		assert_eq(original.load_webp_from_buffer(FileAccess.get_file_as_bytes(old_path)), OK)
		assert_eq(fallback.get_image().get_data(), original.get_data(), "Original V2 retained: " + id)
		assert_eq(catalog.get_upgrade_texture(id), selected)


func test_all_three_selected_knight_cards_are_in_real_major_and_bonus_rewards() -> void:
	var catalog := preload("res://scripts/ui/card_art_catalog.gd")
	RunState.reset_run()
	RunState.choose_protagonist("knight")
	RunState.active_card_id = "bone_patrol"
	seed(713)
	var reward := load("res://scenes/reward/reward.tscn").instantiate() as Control
	add_child_autofree(reward)
	await get_tree().process_frame
	assert_eq(reward.reward_mode, "major_upgrade")
	var before := RunState.hero_upgrade_ids.duplicate()
	for mode in ["major_upgrade", "bonus_upgrade"]:
		if mode == "bonus_upgrade":
			reward._setup_bonus_upgrade_reward()
			await get_tree().process_frame
		assert_eq(reward.reward_mode, mode)
		var shown: Array[String] = []
		for button: Button in reward._development._buttons:
			var index := int(String(button.name).trim_prefix("Option"))
			var id: String = reward.option_ids[index]
			var expected := catalog.get_upgrade_texture(id)
			assert_eq(reward.upgrade_portraits[index].texture, expected)
			if mode == "major_upgrade":
				var ids := {"knight_executioner": 0, "knight_iron_oath": 3, "knight_cleaver": 6}
				var glass := reward._development.get_node("SmokedGlass") as TextureRect
				assert_true(glass.is_visible_in_tree())
				assert_eq(glass.texture, preload("res://assets/pixel/ui/development_a1/glass.webp"))
				assert_eq((glass.material as ShaderMaterial).shader, preload("res://scripts/reward/smoked_glass.gdshader"))
				assert_eq(button.get_meta("glass_id"), ids[id])
				assert_eq(button.get_node("Title").text, RunState.get_hero_upgrade(id).title)
				var inspect := InputEventKey.new()
				inspect.keycode = KEY_F
				inspect.pressed = true
				button.grab_focus()
				button.gui_input.emit(inspect)
				var reader := reward.get("_details") as Control
				assert_not_null(reader)
				if is_instance_valid(reader):
					assert_eq(reader.get_node("Frame/LoreArt").texture, expected)
					reader.call("close")
					await get_tree().process_frame
			else:
				assert_true(button.get_children().any(func(node):
					return node is TextureRect and node.texture == expected and node.visible
				), mode + " displays the real selected art: " + id)
			shown.append(id)
		shown.sort()
		assert_eq(shown, ["knight_cleaver", "knight_executioner", "knight_iron_oath"])
	assert_eq(RunState.hero_upgrade_ids, before, "Presenting pictures grants nothing")


func test_selected_knight_art_tracks_the_real_shop_and_well_offer() -> void:
	var catalog := preload("res://scripts/ui/card_art_catalog.gd")
	RunState.reset_run()
	RunState.choose_protagonist("knight")
	RunState.lose_companion("mage", "QA")
	RunState.lose_companion("ranger", "QA")
	RunState.gold = 200
	var seen: Array[String] = []
	for i in 3:
		var expected_id := RunState.get_next_extra_hero_upgrade_id("knight")
		assert_false(expected_id.is_empty())
		var expected := catalog.get_upgrade_texture(expected_id)
		RunState.active_card_id = "gravedigger_shop"
		var shop := load("res://scenes/event/act_choice.tscn").instantiate() as Control
		add_child_autofree(shop)
		await get_tree().process_frame
		var choice := shop.get_node("Panel/Choices/ChoiceA") as Button
		assert_eq(choice.get_meta("choice_upgrade_id"), expected_id)
		assert_eq(choice.get_node("ChoiceArt").texture, expected)
		shop.queue_free()
		await get_tree().process_frame
		RunState.active_card_id = "whispering_well"
		var well := load("res://scenes/event/whispering_well.tscn").instantiate() as Control
		add_child_autofree(well)
		await get_tree().process_frame
		assert_eq(well.accept_art.texture, expected, "Actual fallback gift: " + expected_id)
		well.queue_free()
		await get_tree().process_frame
		seen.append(expected_id)
		assert_eq(RunState.add_next_extra_hero_upgrade("knight"), expected_id)
	seen.sort()
	assert_eq(seen, ["knight_cleaver", "knight_executioner", "knight_iron_oath"])

func test_offer_pair_centers_and_stable_wear() -> void:
	var layout := preload("res://scripts/table/table_offer_skin.gd")
	var printed := preload("res://scripts/ui/tarot_printed_face.gd")
	var pilot := OS.get_environment("MISDEAL_CARDS51") != "0"
	var width := 185.0 if pilot else 211.0
	var left := layout.offer_origin(layout.LEFT_CARD_POSITION, width)
	var right := layout.offer_origin(layout.RIGHT_CARD_POSITION, width)
	assert_eq(right.x - left.x - width, 41.0 if pilot else 99.0)
	assert_eq(left.x + right.x + width, 1280.0)
	assert_eq(layout.offer_origin(layout.SINGLE_CARD_POSITION, width).x + width * 0.5, 640.0)
	var purse := printed.wear_for("lost_purse")
	assert_not_null(purse)
	assert_ne(purse, printed.wear_for("whispering_well"))
	assert_eq(purse, printed.wear_for("lost_purse"))

func test_paper_washes_vary_independently_of_folds_and_spare_live_copy() -> void:
	var printed := preload("res://scripts/ui/tarot_printed_face.gd")
	var seen := {}
	for variant in range(8):
		var layer := Image.create_empty(422, 676, false, Image.FORMAT_RGBA8)
		printed._stain_edges(layer, variant)
		assert_true(layer.get_used_rect().has_area())
		assert_false(layer.get_region(Rect2i(29, 0, 364, 676)).get_used_rect().has_area())
		assert_false(layer.get_region(Rect2i(20, 58, 382, 362)).get_used_rect().has_area())
		var signature := hash(layer.get_data())
		assert_false(seen.has(signature))
		seen[signature] = true
	assert_eq(seen.size(), 8)

func test_engraving_keeps_live_art_clear_and_seal_centered() -> void:
	var printed := preload("res://scripts/ui/tarot_printed_face.gd")
	var aperture := printed.aperture().get_image()
	var seal := printed.seal().get_image()
	assert_eq(aperture.get_size(), Vector2i(382, 362))
	assert_false(aperture.get_region(Rect2i(4, 80, 374, 238)).get_used_rect().has_area())
	assert_eq(seal.get_size(), Vector2i(320, 44))
	assert_lt(absf(seal.get_used_rect().get_center().x - 160), 2.0)
	assert_true(seal.get_region(Rect2i(10, 4, 110, 36)).get_used_rect().has_area())
	assert_true(seal.get_region(Rect2i(200, 4, 110, 36)).get_used_rect().has_area())
	assert_eq(seal.get_pixel(0, 0).a, 0.0)

func test_table_offer_edge_and_shadow_follow_lift_press_and_reset() -> void:
	var button := Button.new()
	add_child_autofree(button)
	button.size = Vector2(185, 338)
	var marker := Control.new()
	marker.name = "PrintedOfferRule"
	button.add_child(marker)
	var frame := SKIN.mount(button, Rect2(Vector2.ZERO, button.size))
	var lift := preload("res://scripts/table/table_card_lift.gd").new()
	button.add_child(lift)
	lift.setup(button, SKIN, frame, [], "table", true)
	var edge := frame.get_node("PaperCut/EndGrain") as Control
	var hitbox := button.get_global_rect()
	var rest := edge.position
	lift.pose(1, Vector2.RIGHT)
	await get_tree().create_timer(0.35).timeout
	assert_gt(edge.position.y, rest.y)
	var spread := lift.cast_style.shadow_size
	var right := lift.cast_shadow.position.x
	lift.pose(1, Vector2.LEFT)
	await get_tree().create_timer(0.25).timeout
	if OS.get_environment("MISDEAL_CARDS51") != "0":
		assert_lt(lift.cast_shadow.position.x, right)
		assert_almost_eq(edge.position.y, 5.4, 0.01)
	lift.pose(-1)
	await get_tree().create_timer(0.25).timeout
	assert_lt(lift.cast_style.shadow_size, spread)
	assert_lt(edge.position.y, rest.y)
	lift.pose(0)
	await get_tree().create_timer(0.35).timeout
	assert_eq(edge.position, rest)
	assert_eq(button.get_global_rect(), hitbox)
	assert_false(lift.cast_shadow.visible)
	assert_true(lift.stock.visible)
