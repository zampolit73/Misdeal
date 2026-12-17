extends Control

signal confirmed(index: int)
signal inspect_input(event: InputEvent, index: int)

const FEEDBACK := preload("res://scripts/reward/relic_reward_feedback.gd")
const UNIFIED := preload("res://scripts/ui/unified_card_skin.gd")
const PRINTED := preload("res://scripts/ui/tarot_printed_face.gd")
const PRINTED_MUTED := Color("#63503d")
const UI := preload("res://scripts/ui/wizard_reliquary.gd")
const ART := "res://assets/pixel/ui/reward_elite_v1/"
const LAYOUT := preload("res://assets/pixel/ui/reward_elite_v1/layout_1280x720.json")
const PLATE := preload("res://assets/pixel/ui/reward_elite_v1/runtime/artifact_reward_plate.webp")
const BONE := Color("dcc4a0")
const INK := Color("302219")

var _cards: Array[Button] = []
var _confirm: Button
var _quote: Label
var _selected := -1
var _previews: Array[Dictionary] = []
var _original_quote := ""
var _printed_pilot := false


func build(ids: Array[String], title: String, quote: String, empty_cache_art: Texture2D, printed_pilot := false) -> void:
	_printed_pilot = printed_pilot
	name = "EliteTrophy"
	z_index = 100
	size = Vector2(1280, 720)
	var design: Dictionary = LAYOUT.data
	UI.picture(self, PLATE, Rect2(Vector2.ZERO, size))
	UI.caption(self, UI.rect(design.title.rect), title, int(design.title.font_size), BONE)
	_quote = UI.caption(self, UI.rect(design.wizard_line.rect), "", int(design.wizard_line.font_size), BONE)
	_quote.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_original_quote = quote
	show_message(quote)

	var fallback := ids[0] == "elite_gold"
	var physical_slots: Array = design.visible_slot_map["0_fallback" if fallback else str(ids.size())]
	for slot: Dictionary in design.slots:
		var index := physical_slots.find(slot.index)
		if index < 0:
			UI.picture(self, _texture(slot.inactive_texture), UI.rect(slot.rect))
		else:
			_build_slot(slot, index, ids[index], empty_cache_art)

	var action: Dictionary = design.button
	_confirm = UI.hotspot(self, UI.rect(action.rect), "Забрать золото" if fallback else "Взять реликвию")
	_confirm.name = "Confirm"
	var state_names := {"normal": "idle", "hover": "hover", "pressed": "pressed", "hover_pressed": "pressed", "disabled": "disabled"}
	for state in state_names:
		var style := StyleBoxTexture.new()
		style.texture = _texture(action.textures[state_names[state]])
		_confirm.add_theme_stylebox_override(state, style)
	var focus := StyleBoxFlat.new()
	focus.draw_center = false
	focus.set_border_width_all(1)
	focus.set_expand_margin_all(-14)
	focus.border_color = Color("a9815988")
	_confirm.add_theme_stylebox_override("focus", focus)
	UI.caption(_confirm, _local(action.text_rect, _confirm.position),
		"ЗАБРАТЬ ЗОЛОТО" if fallback else "ВЗЯТЬ РЕЛИКВИЮ", int(action.font_size), BONE)
	_confirm.pressed.connect(func() -> void: confirmed.emit(_selected))
	var controls := "← →  выбрать  ·  Enter  подтвердить  ·  ПКМ / F  подробности"
	if RunState.wizard_debt_active:
		controls += "  ·  Долг остаётся"
	UI.caption(self, Rect2(388, 684, 850, 23), controls, 15 if _printed_pilot else int(design.hint.font_size), BONE)

	for index in _cards.size():
		var card := _cards[index]
		card.focus_neighbor_left = card.get_path_to(_cards[posmod(index - 1, _cards.size())])
		card.focus_neighbor_right = card.get_path_to(_cards[(index + 1) % _cards.size()])
		card.focus_neighbor_bottom = card.get_path_to(_confirm)
	_select(0, false)
	_cards[0].grab_focus()
	_fade_in(self, 0.0)
	for card in _cards:
		_fade_in(card, 0.06)


func _build_slot(slot: Dictionary, index: int, id: String, empty_cache_art: Texture2D) -> void:
	var area := UI.rect(slot.rect)
	var item := RunState.get_artifact(id) if id != "elite_gold" else null
	var title := item.title if item != null else "Опустевший тайник"
	var description := item.description if item != null else "+50 золота\nВсе известные артефакты уже у вас."
	var card := UI.hotspot(self, area, title)
	card.name = "Option%d" % index
	var preview := FEEDBACK.preview(RunState, id) if item != null else {}
	_previews.append(preview)
	card.accessibility_description = FEEDBACK.tooltip(preview) if not preview.is_empty() else title + "\n" + description
	card.tooltip_text = ""
	_cards.append(card)
	var extent := area.size
	var stock: Dictionary = {}
	if _printed_pilot:
		stock = PRINTED.textures()
		stock["face"] = PRINTED.unruled_face()
	var frame := UNIFIED.mount(card, Rect2(Vector2.ZERO, extent), 0.45, "UnifiedCardFrame", true, stock)
	var window := UNIFIED.art_rect(extent)
	var texture := empty_cache_art
	if item != null:
		texture = ArtifactArtCatalog.get_trimmed_reliquary_texture(id) if _printed_pilot else ArtifactArtCatalog.get_reliquary_texture(id)
	var art := UI.picture(card, texture, window)
	UNIFIED.fit_art(art, PRINTED.relic_safe_window(window) if _printed_pilot and item != null else window, item == null)
	if _printed_pilot:
		art.name = "RewardArt"
		var aperture := UI.picture(card, PRINTED.aperture(), window)
		aperture.name = "PrintedAperture"
		aperture.stretch_mode = TextureRect.STRETCH_SCALE
		aperture.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	UNIFIED.label(card, "Kind", ("РЕЛИКВИЯ · " + preview.role) if item != null else "НАГРАДА", Rect2(14, 8, extent.x - 28, 30), 15, PRINTED.INK if _printed_pilot else UNIFIED.INK, true)
	UNIFIED.label(card, "Title", title, Rect2(14, extent.y * 0.46, extent.x - 28, 52), 20, PRINTED.INK if _printed_pilot else UNIFIED.INK, true)
	UNIFIED.label(card, "Description", description, Rect2(16, extent.y * 0.46 + 54, extent.x - 32, extent.y * 0.54 - 96), 18 if _printed_pilot else 16, PRINTED.INK if _printed_pilot else UNIFIED.COPY)
	var status := UNIFIED.action(card, Rect2(25, extent.y - 45, extent.x - 50, 33), "ВЫБРАТЬ", 15)
	var refresh := func() -> void:
		UNIFIED.refresh(card, frame, status, _selected == index)
		status.get_node("Caption").text = "ВЫБРАНО" if _selected == index else "ВЫБРАТЬ"
		if _printed_pilot:
			status.self_modulate = Color("#795737")
			status.get_node("Caption").add_theme_color_override("font_color", PRINTED_MUTED if card.disabled and _selected != index else PRINTED.INK)
	for signal_value: Signal in [card.mouse_entered, card.mouse_exited, card.focus_entered, card.focus_exited, card.button_down, card.button_up]:
		signal_value.connect(refresh)
	UNIFIED.bind_physical_feedback(card)
	card.set_meta("refresh_style", refresh)
	refresh.call()
	card.focus_entered.connect(_select.bind(index, false))
	card.pressed.connect(_select.bind(index, true))
	card.gui_input.connect(func(event: InputEvent) -> void: inspect_input.emit(event, index))


func selected_index() -> int:
	return _selected


func restore_preview(index: int) -> void:
	if index >= 0 and index < _cards.size():
		_cards[index].grab_focus()


func show_message(message: String) -> void:
	_quote.text = message
	_quote.tooltip_text = message
	var font_size := int(LAYOUT.data.wizard_line.font_size)
	for point in range(font_size, int(LAYOUT.data.wizard_line.min_font_size) - 1, -1):
		_quote.add_theme_font_size_override("font_size", point)
		if _quote.get_line_count() * _quote.get_line_height() <= _quote.size.y:
			break


func set_locked(locked: bool) -> void:
	_confirm.disabled = locked
	for card in _cards:
		card.disabled = locked
		card.get_meta("refresh_style").call()
	if not locked:
		_select(_selected, true)


func _select(index: int, focus_confirm: bool) -> void:
	if _confirm.disabled:
		return
	_selected = index
	var preview := _previews[index]
	if preview.is_empty():
		show_message(_original_quote)
	else:
		var copy: String = preview.short
		if not preview.link.is_empty():
			copy += "\n%s · %s" % [preview.link.label, preview.link.title]
		show_message(copy)
		_quote.tooltip_text = _original_quote + "\n\n" + FEEDBACK.tooltip(preview)
	for card in _cards:
		card.get_meta("refresh_style").call()
	_confirm.focus_neighbor_top = _confirm.get_path_to(_cards[index])
	if focus_confirm:
		_confirm.grab_focus()


func _fade_in(node: Control, delay: float) -> void:
	node.modulate.a = 0.0
	create_tween().tween_property(node, "modulate:a", 1.0, 0.24).set_delay(delay)


func _local(bounds: Array, origin: Vector2) -> Rect2:
	var rect := UI.rect(bounds)
	rect.position -= origin
	return rect


func _texture(path: String) -> Texture2D:
	return load(ART + path) as Texture2D

