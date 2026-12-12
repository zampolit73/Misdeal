extends Control

signal chosen(index: int)
signal inspect_input(event: InputEvent, index: int)

const FEEDBACK := preload("res://scripts/reward/relic_reward_feedback.gd")
const UNIFIED := preload("res://scripts/ui/unified_card_skin.gd")
const PRINTED := preload("res://scripts/ui/tarot_printed_face.gd")
const PRINTED_MUTED := Color("#63503d")
const UI := preload("res://scripts/ui/wizard_reliquary.gd")
const ASSETS := "res://assets/pixel/ui/reward_death_wager_v12/"
const LAYOUT := preload(ASSETS + "layout_1280x720.json")
const PLATE := preload(ASSETS + "runtime/wager_plate.webp")
const BONE := Color("e2cbb0")
const INK := Color("332019")

var _buttons: Array[Button] = []
var _quote: Label
var _original_quote := ""
var _printed_pilot := false


func build(ids: Array[String], offers: Array[Dictionary], title: String, quote: String, hint: String, printed_pilot := false) -> Array[Texture2D]:
	_printed_pilot = printed_pilot
	name = "DeathWager"
	z_index = 100
	var design: Dictionary = LAYOUT.data
	size = Vector2(design.resolution[0], design.resolution[1])
	UI.picture(self, PLATE, Rect2(Vector2.ZERO, size))
	UI.caption(self, UI.rect(design.title.rect), title, int(design.title.font_size), BONE)
	_original_quote = quote
	_quote = _caption(self, UI.rect(design.summary.rect), quote, int(design.summary.font_size), BONE)
	_caption(self, UI.rect(design.hint.rect), hint, int(design.hint.font_size), BONE)
	var textures: Array[Texture2D] = []
	for index in ids.size():
		var slot: Dictionary = design.cards[index]
		var texture := _offer_art(ids[index], slot, design.cards[0].gold_art)
		textures.append(texture)
		_build_card(index, slot, offers[index], texture, ids[index])
	for index in _buttons.size():
		var button := _buttons[index]
		button.focus_neighbor_left = button.get_path_to(_buttons[posmod(index - 1, _buttons.size())])
		button.focus_neighbor_right = button.get_path_to(_buttons[(index + 1) % _buttons.size()])
	_buttons[0].grab_focus()
	return textures


func _build_card(index: int, slot: Dictionary, offer: Dictionary, texture: Texture2D, id: String) -> void:
	var relic := id.begins_with("artifact:")
	var preview := FEEDBACK.preview(RunState, id.get_slice(":", 1)) if relic else {}
	var area := UI.rect(slot.hit_area)
	var button := UI.hotspot(self, area, offer.title)
	button.name = "Option%d" % index
	button.accessibility_description = "%s\n\n%s" % [offer.title, offer.description]
	if not preview.is_empty():
		button.accessibility_description = FEEDBACK.tooltip(preview)
	button.tooltip_text = ""
	UNIFIED.blank_button(button)
	_buttons.append(button)
	var extent := area.size
	var stock: Dictionary = {}
	if _printed_pilot:
		stock = PRINTED.textures()
		stock["face"] = PRINTED.unruled_face()
	var frame := UNIFIED.mount(button, Rect2(Vector2.ZERO, extent), 0.45, "UnifiedCardFrame", true, stock)
	var window := UNIFIED.art_rect(extent)
	var art := UI.picture(button, texture, window)
	UNIFIED.fit_art(art, _relic_safe_window(window) if _printed_pilot and relic else window, not relic)
	if _printed_pilot:
		art.name = "RewardArt"
		var aperture := UI.picture(button, PRINTED.aperture(), window)
		aperture.name = "PrintedAperture"
		aperture.stretch_mode = TextureRect.STRETCH_SCALE
		aperture.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	UNIFIED.label(button, "Kind", ("РЕЛИКВИЯ · " + preview.get("role", "ОТРЯД")) if relic else "НАГРАДА", Rect2(14, 8, extent.x - 28, 34), 15, PRINTED.INK if _printed_pilot else UNIFIED.INK, true)
	UNIFIED.label(button, "Title", String(offer.title).to_upper(), Rect2(14, extent.y * 0.46, extent.x - 28, 52), 22, PRINTED.INK if _printed_pilot else UNIFIED.INK, true)
	UNIFIED.label(button, "Description", offer.description, Rect2(16, extent.y * 0.46 + 54, extent.x - 32, extent.y * 0.54 - 113), 17, PRINTED.INK if _printed_pilot else UNIFIED.COPY)
	var cta := UNIFIED.action(button, Rect2(25, extent.y - 54, extent.x - 50, 42), "ВЫБРАТЬ", 19)
	var refresh := func() -> void:
		UNIFIED.refresh(button, frame, cta)
		_ink_action(button, cta)
	for signal_value: Signal in [button.mouse_entered, button.mouse_exited, button.focus_entered, button.focus_exited, button.button_down, button.button_up]:
		signal_value.connect(refresh)
	refresh.call()
	UNIFIED.bind_physical_feedback(button)
	var show_preview := func() -> void:
		if not button.disabled:
			var copy: String = _original_quote if preview.is_empty() else preview.short
			if not preview.is_empty() and not preview.link.is_empty():
				copy += "\n%s · %s" % [preview.link.label, preview.link.title]
			show_message(copy)
			_quote.tooltip_text = _original_quote if preview.is_empty() else _original_quote + "\n\n" + FEEDBACK.tooltip(preview)
	button.set_meta("reward_preview", show_preview)
	button.focus_entered.connect(show_preview)
	button.mouse_entered.connect(show_preview)
	button.mouse_exited.connect(func() -> void:
		var focus := get_viewport().gui_get_focus_owner() as Button
		if not button.disabled and focus in _buttons:
			focus.get_meta("reward_preview").call())
	button.pressed.connect(func() -> void: chosen.emit(index))
	button.gui_input.connect(func(event: InputEvent) -> void: inspect_input.emit(event, index))


func show_message(message: String) -> void:
	_quote.text = message
	var summary: Dictionary = LAYOUT.data.summary
	_fit(_quote, int(summary.font_size), float(summary.rect[3]))


func set_locked(locked: bool, selected := -1) -> void:
	for index in _buttons.size():
		var button := _buttons[index]
		button.disabled = locked
		var cta := button.get_node("UnifiedAction") as TextureRect
		UNIFIED.refresh(button, button.get_node("UnifiedCardFrame"), cta, locked and index == selected)
		cta.get_node("Caption").text = "ВЫБРАНО" if locked and index == selected else "ВЫБРАТЬ"
		_ink_action(button, cta, locked and index == selected)
	if not locked:
		_buttons[maxi(0, selected)].grab_focus()


func _offer_art(id: String, slot: Dictionary, gold_art: String) -> Texture2D:
	if id.begins_with("artifact:"):
		var texture := ArtifactArtCatalog.get_reliquary_texture(id.get_slice(":", 1))
		if texture == null:
			return null
		var image := texture.get_image()
		var used := image.get_used_rect()
		return ImageTexture.create_from_image(image.get_region(used)) if used.has_area() else texture
	return load(ASSETS + (slot.upgrade_art if id == "bonus_upgrade" else gold_art)) as Texture2D


func _caption(parent: Control, area: Rect2, text: String, points: int, ink: Color) -> Label:
	var label := UI.caption(parent, area, "", points, ink)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.clip_text = true
	label.add_theme_constant_override("line_spacing", -2)
	label.text = text
	_fit(label, points, area.size.y)
	return label


func _fit(label: Label, points: int, height: float) -> void:
	for font_size in range(points, 11, -1):
		label.add_theme_font_size_override("font_size", font_size)
		if label.get_minimum_size().y <= height:
			break
	label.size.y = height


func _outline(color: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.draw_center = false
	style.set_border_width_all(1)
	style.set_corner_radius_all(9)
	style.set_expand_margin_all(-2)
	style.border_color = color
	return style


func _local(coordinates: Array, origin: Vector2) -> Rect2:
	var area := UI.rect(coordinates)
	area.position -= origin
	return area


func _ink_action(button: Button, plate: TextureRect, selected := false) -> void:
	if not _printed_pilot:
		return
	plate.self_modulate = Color("#795737")
	plate.get_node("Caption").add_theme_color_override("font_color", PRINTED_MUTED if button.disabled and not selected else PRINTED.INK)


# Transparent relic silhouettes stay entirely inside the curved aperture.
func _relic_safe_window(window: Rect2) -> Rect2:
	return Rect2(window.position + window.size * Vector2(0.12, 0.20), window.size * Vector2(0.76, 0.64))
