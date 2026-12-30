extends Control

signal chosen(index: int)
signal inspect_input(event: InputEvent, index: int)

const FORECAST := preload("res://scripts/reward/upgrade_forecast.gd")
var _forecast: FORECAST
const UNIFIED := preload("res://scripts/ui/unified_card_skin.gd")
const PRINTED := preload("res://scripts/ui/tarot_printed_face.gd")
const PRINTED_POSITIVE := Color("#22341a")
const PRINTED_NEGATIVE := Color("#661916")
const PRINTED_DISABLED := Color("#63503d")
const UI := preload("res://scripts/ui/wizard_reliquary.gd")
const ART := "res://assets/pixel/ui/reward_development_v1/"
const LAYOUT := preload("res://assets/pixel/ui/reward_development_v1/layout_1280x720.json")
const PLATE := preload("res://assets/pixel/ui/reward_development_v1/runtime/development_plate.webp")

var _buttons: Array[Button] = []
var _quote: Label
var _stats: Label
var _locked := false
var _picked := -1
var _printed_pilot := false


func build(offers: Array[Dictionary], title: String, stage: String, hint: String, printed_pilot := false) -> void:
	_printed_pilot = printed_pilot
	name = "HeroDevelopment"
	z_index = 100
	size = Vector2(1280, 720)
	var design: Dictionary = LAYOUT.data
	var light := Color(design.colors.light_text)
	UI.picture(self, PLATE, Rect2(Vector2.ZERO, size))
	_line(design.title, title, light)
	_line(design.stage, stage, light)
	_quote = _line(design.wizard_line, "", light)
	var strip := Panel.new()
	strip.name = "RewardRegister"
	strip.mouse_filter = MOUSE_FILTER_IGNORE
	strip.add_theme_stylebox_override("panel",FORECAST.PANEL._material(false))
	UI.put(self,strip,Rect2(354,633,899,72))
	_stats = _line(design.run_stats, "", Color("f6cf92"))
	_stats.position = Vector2(376,642)
	_stats.size = Vector2(855,25)
	var help := _line(design.footer, hint, Color("eddcc3"))
	help.position = Vector2(370,667)
	help.size = Vector2(867,26)
	help.add_theme_font_size_override("font_size",16)
	strip.z_index = 31
	_stats.z_index = 32
	help.z_index = 32
	var slots: Array = design.layout_by_offer_count.get(str(offers.size()), [])
	for slot: Dictionary in design.slots:
		var position_in_offer := slots.find(slot.index)
		if position_in_offer < 0:
			UI.picture(self, _texture(slot.inactive_texture), UI.rect(slot.rect))
		else:
			var button := _build_card(slot, offers[position_in_offer], design.colors)
			button.modulate.a = 0.0
			create_tween().tween_property(button, "modulate:a", 1.0, 0.14).set_delay(0.04*position_in_offer)
	for i in _buttons.size():
		var button := _buttons[i]
		button.focus_neighbor_left = button.get_path_to(_buttons[posmod(i - 1, _buttons.size())])
		button.focus_neighbor_right = button.get_path_to(_buttons[(i + 1) % _buttons.size()])
	if not _buttons.is_empty():
		if _printed_pilot:
			_forecast = FORECAST.new()
			add_child(_forecast)
			_forecast.arrange(offers, _buttons)
		_buttons[0].grab_focus()


func _build_card(slot: Dictionary, offer: Dictionary, _colors: Dictionary) -> Button:
	var area := UI.rect(slot.rect)
	var index := int(offer.index)
	var button := UI.hotspot(self, area, offer.title)
	button.name = "Option%d" % index
	button.accessibility_description = offer.tooltip
	button.tooltip_text = ""
	_buttons.append(button)

	var extent := area.size
	var stock: Dictionary = {}
	if _printed_pilot:
		stock = PRINTED.textures()
		stock["face"] = PRINTED.unruled_face()
	var frame := UNIFIED.mount(button, Rect2(Vector2.ZERO, extent), 0.45, "UnifiedCardFrame", true, stock)
	var window := UNIFIED.art_rect(extent)
	var art := UI.picture(button, offer.art, window)
	UNIFIED.fit_art(art, window)
	if _printed_pilot:
		art.name = "DevelopmentArt"
		var aperture := UI.picture(button, PRINTED.aperture(), window)
		aperture.name = "PrintedAperture"
		aperture.stretch_mode = TextureRect.STRETCH_SCALE
		aperture.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	var ink := PRINTED.INK if _printed_pilot else UNIFIED.INK
	UNIFIED.label(button, "Role", offer.role, Rect2(15, 8, extent.x - 30, 34), 15, ink, true)
	UNIFIED.label(button, "Title", offer.title, Rect2(16, extent.y * 0.46, extent.x - 32, 53), 21, ink, true)
	_build_effect(button, Rect2(16, extent.y * 0.46 + 55, extent.x - 32, extent.y * 0.54 - 115), offer.effect, slot)
	var cta := UNIFIED.action(button, Rect2(25, extent.y - 54, extent.x - 50, 42), "ВЫБРАТЬ", 19)
	var refresh := func() -> void:
		UNIFIED.refresh(button, frame, cta, _locked and _picked == index)
		cta.get_node("Caption").text = "ВЫБРАНО" if _locked and _picked == index else "ВЫБРАТЬ"
		if _printed_pilot:
			cta.self_modulate = Color("#795737")
			var ink_color := PRINTED_DISABLED if button.disabled and _picked != index else PRINTED.INK
			var backing := cta.get_node_or_null("Vermilion") as Panel
			if backing != null and backing.visible: ink_color = Color("fff0c6")
			cta.get_node("Caption").add_theme_color_override("font_color", ink_color)
	button.mouse_entered.connect(refresh)
	button.mouse_exited.connect(refresh)
	button.focus_entered.connect(refresh)
	button.focus_exited.connect(refresh)
	button.button_down.connect(refresh)
	button.button_up.connect(refresh)
	UNIFIED.bind_physical_feedback(button)
	button.set_meta("refresh_style", refresh)
	button.pressed.connect(func() -> void: chosen.emit(index))
	button.gui_input.connect(func(event: InputEvent) -> void: inspect_input.emit(event, index))
	refresh.call()
	return button


func _build_effect(button: Button, area: Rect2, effect: String, slot: Dictionary) -> void:
	var lines := effect.split("  •  ", false)
	var font_size := int(slot.effect_font_size)
	var font := UNIFIED.serif()
	for line in lines:
		while font_size > int(slot.effect_min_font_size) and font.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x > area.size.x:
			font_size -= 1
	if lines.is_empty():
		return
	var row_height := area.size.y / lines.size()
	for i in lines.size():
		var line := lines[i]
		# A longer attack interval is a penalty; a shorter interval is a benefit.
		var penalty := line.begins_with("−")
		if line.ends_with("ИНТЕРВАЛ АТАК"):
			penalty = line.begins_with("+")
		var ink := UNIFIED.NEGATIVE if penalty else UNIFIED.POSITIVE
		if _printed_pilot:
			ink = PRINTED_NEGATIVE if penalty else PRINTED_POSITIVE
		var label := UNIFIED.label(button, "Effect%d" % i, "", Rect2(area.position + Vector2(0, i * row_height), Vector2(area.size.x, row_height)), font_size, ink)
		label.add_theme_constant_override("outline_size",0)
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label.text = line


func set_locked(locked: bool, index: int = -1) -> void:
	var previous := _picked
	_locked = locked
	_picked = index
	for button in _buttons:
		button.disabled = locked
		var refresh: Callable = button.get_meta("refresh_style")
		refresh.call()
	if is_instance_valid(_forecast): _forecast.sync_lock(locked,index)
	if not locked:
		var previous_button := get_node_or_null("Option%d" % previous) as Button
		if previous_button != null:
			previous_button.grab_focus()


func update_text(quote: String, stats: String) -> void:
	_fit_line(_quote, LAYOUT.data.wizard_line, quote)
	_fit_line(_stats, {"font_size":17,"min_font_size":13}, stats)


func _line(region: Dictionary, value: String, color: Color) -> Label:
	var label := UI.caption(self, UI.rect(region.rect), "", int(region.font_size), color)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_fit_line(label, region, value)
	return label


func _fit_line(label: Label, region: Dictionary, value: String) -> void:
	var point := int(region.font_size)
	var minimum := int(region.min_font_size)
	var font := label.get_theme_font("font")
	while point > minimum and font.get_string_size(value, HORIZONTAL_ALIGNMENT_LEFT, -1, point).x > label.size.x:
		point -= 1
	label.add_theme_font_size_override("font_size", point)
	label.text = value


func _local(bounds: Array, origin: Vector2) -> Rect2:
	var rect := UI.rect(bounds)
	rect.position -= origin
	return rect


func _texture(path: String) -> Texture2D:
	return load(ART + path) as Texture2D
