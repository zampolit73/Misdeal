extends RefCounted
## Shared Archive finish. Use the Table faces and bronze plates, with one
## high-contrast icon per destination. All drawing stays inside live controls.
const TYPE := preload("res://scripts/ui/misdeal_typography.gd")
const ICONS := preload("res://assets/pixel/ui/archive_41/insignia.png")
const INK := Color("180d08")
const BRASS := Color("d29a53")
const IVORY := Color("ffe2a3")


static func symbol(index: int) -> AtlasTexture:
	var tile := AtlasTexture.new()
	tile.atlas = ICONS
	tile.region = Rect2((index % 2) * 96, floori(index / 2.0) * 96, 96, 96)
	tile.filter_clip = true
	return tile


static func label_style(label: Label, point: int, tint: Color, heavy: bool) -> void:
	label.add_theme_font_override("font", TYPE.face(heavy))
	label.add_theme_font_size_override("font_size", point)
	label.add_theme_color_override("font_color", tint)
	label.add_theme_color_override("font_shadow_color", INK)
	label.add_theme_constant_override("shadow_offset_x", 0)
	label.add_theme_constant_override("shadow_offset_y", 2 if point >= 23 else 1)
	if heavy and point >= 18:
		label.add_theme_color_override("font_outline_color", INK)
		label.add_theme_constant_override("outline_size", 1)


static func copy_style(label: RichTextLabel, point: int, tint: Color) -> void:
	label.add_theme_font_override("normal_font", TYPE.face())
	label.add_theme_font_size_override("normal_font_size", point)
	label.add_theme_color_override("default_color", tint)
	label.add_theme_color_override("font_shadow_color", INK)
	label.add_theme_constant_override("shadow_offset_x", 0)
	label.add_theme_constant_override("shadow_offset_y", 1)


static func fit_body(label: RichTextLabel) -> void:
	# Measure the live text including hard line breaks, then reset on every selection.
	label.add_theme_font_size_override("normal_font_size", 18)
	if label.get_content_height() > label.size.y:
		label.add_theme_font_size_override("normal_font_size", 17)
	label.scroll_to_line(0)


static func bevel(button: Button) -> void:
	var pressed := button.get_draw_mode() in [BaseButton.DRAW_PRESSED, BaseButton.DRAW_HOVER_PRESSED]
	var selected: bool = button.get_meta(&"_archive_primary", false)
	var hot := (button.has_focus() or button.is_hovered()) and not button.disabled
	var shine := IVORY if hot or selected else BRASS
	var w := button.size.x
	var y := button.size.y
	var rim := 17.0 if w > 70 else 12.0
	var light := Color(shine, 0.25 if button.disabled else (0.87 if hot else 0.61))
	var shade := Color(INK, 0.86)
	button.draw_line(Vector2(rim, 5), Vector2(w-rim, 5), shade if pressed else light, 1.0)
	button.draw_line(Vector2(rim, y-6), Vector2(w-rim, y-6), light if pressed else shade, 2.0)
	if selected:
		# A short inset at the selected edge remains visible when focus moves.
		button.draw_line(Vector2(w*0.32, y-5), Vector2(w*0.68, y-5), BRASS, 1.0)
		diamond(button, Vector2(w*0.5, y-5), 4.0, true)


static func arrow(button: Button, direction: int) -> void:
	# A split metal arrowhead, mirrored for the other page. The entire key
	# keeps the original click area even on the compact Chronicle controls.
	var mid := (button.size * 0.5).round()
	var hot := button.has_focus() or button.is_hovered()
	if button.get_draw_mode() == BaseButton.DRAW_PRESSED:
		mid.y += 1
	var scale := 0.85 if button.size.x < 40 else 1.0
	var tip := mid + Vector2(9 * direction, 0) * scale
	var top := mid + Vector2(-7 * direction, -10) * scale
	var bottom := mid + Vector2(-7 * direction, 10) * scale
	var notch := mid + Vector2(-3 * direction, 0) * scale
	var line := PackedVector2Array([top, tip, bottom, notch, top])
	var upper := Color("fff3c9") if hot else Color("ffdb8c")
	var lower := Color("d5944f") if hot else Color("a4662b")
	button.draw_polyline(line, INK, 3.0, true)
	button.draw_colored_polygon(PackedVector2Array([top, tip, notch]), Color("837063") if button.disabled else upper)
	button.draw_colored_polygon(PackedVector2Array([bottom, tip, notch]), Color("534538") if button.disabled else lower)
	button.draw_line(top, tip, Color("8a7461") if button.disabled else Color("fff1be"), 1.0, true)


static func diamond(item: CanvasItem, at: Vector2, r: float, lit: bool) -> void:
	var left := at + Vector2(-r, 0)
	var right := at + Vector2(r, 0)
	var upper := PackedVector2Array([left, at + Vector2(0, -r), right])
	var lower := PackedVector2Array([left, at + Vector2(0, r), right])
	item.draw_colored_polygon(upper, IVORY if lit else Color("624631"))
	item.draw_colored_polygon(lower, Color("c68237") if lit else Color("382319"))
	item.draw_polyline(upper, Color("fff2cd") if lit else Color("956d49"), 1.0, true)


static func track(item: CanvasItem, start: Vector2, width: float, found: int, total: int) -> void:
	if total <= 0:
		return
	var step := width / maxi(1, total - 1)
	var finish := start + Vector2(width, 0)
	item.draw_line(start, finish, INK, 4.0)
	item.draw_line(start, finish, Color("886343"), 1.0)
	if found > 1:
		item.draw_line(start, start + Vector2((found - 1) * step, 0), BRASS, 1.5)
	for i in total:
		var r := minf(step * 0.42, 4.8)
		diamond(item, start + Vector2(roundf(step*i), 0), r, i < found)
