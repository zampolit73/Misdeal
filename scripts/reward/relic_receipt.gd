extends Control
## A post-claim receipt, not a reward selection or a second game transaction.
signal continued

const UI := preload("res://scripts/ui/wizard_reliquary.gd")
const SKIN := preload("res://scripts/ui/unified_card_skin.gd")
const MENU := preload("res://scripts/ui/system_dialog.gd")

var _continue: Button
var _art: TextureRect
var _panel: Panel
var _done := false


func build(data: Dictionary, owned_count: int, saved: bool) -> void:
	name = "RelicReceipt"
	z_index = 310
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var scrim := ColorRect.new()
	scrim.name = "Scrim"
	scrim.color = Color(0.025, 0.017, 0.015, 0.78)
	scrim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(scrim)
	scrim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_panel = Panel.new()
	_panel.name = "ReceiptPlate"
	_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	var style := MENU.plate_style(MENU.SECONDARY)
	style.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_TILE
	style.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_TILE
	_panel.add_theme_stylebox_override("panel", style)
	UI.put(self, _panel, Rect2(220, 78, 840, 564))
	_copy(_panel, "Seal", "◆  РЕЛИКВИЯ ПОЛУЧЕНА  ◆", Rect2(42, 25, 756, 39), 23, SKIN.GOLD, true)
	_rule(Rect2(45, 75, 750, 1))
	# Muted reflected light on the pedestal, not a rarity aura. All artwork is
	# the same canonical C cutout; no crop of the silhouette or new media.
	var light_texture := GradientTexture2D.new()
	var gradient := Gradient.new()
	gradient.offsets = PackedFloat32Array([0.0, 0.48, 1.0])
	gradient.colors = PackedColorArray([Color(0.64, 0.36, 0.16, 0.32), Color(0.45, 0.24, 0.10, 0.10), Color(0, 0, 0, 0)])
	light_texture.gradient = gradient
	light_texture.fill = GradientTexture2D.FILL_RADIAL
	light_texture.fill_from = Vector2(0.5, 0.5)
	light_texture.fill_to = Vector2(1.0, 0.5)
	light_texture.width = 256
	light_texture.height = 256
	var light := UI.picture(_panel, light_texture, Rect2(30, 88, 330, 330))
	light.name = "ReflectedLight"
	var icon := ArtifactArtCatalog.get_reliquary_texture(data.id)
	var shadow := UI.picture(_panel, icon, Rect2(45, 117, 300, 300))
	shadow.modulate = Color(0.03, 0.015, 0.01, 0.55)
	shadow.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	shadow.name = "ItemShadow"
	_art = UI.picture(_panel, icon, Rect2(40, 104, 310, 310))
	_art.name = "RelicArt"
	_art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_art.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_copy(_panel, "Owner", data.role, Rect2(45, 414, 300, 27), 17, SKIN.GOLD, true)
	_copy(_panel, "Collection", "Реликвий в забеге: %d" % owned_count, Rect2(45, 445, 300, 26), 16, SKIN.MUTED)
	_rule(Rect2(367, 97, 1, 354))
	_copy(_panel, "RelicTitle", data.title, Rect2(384, 93, 410, 64), 27, SKIN.GOLD, true)
	_copy(_panel, "Effect", data.description, Rect2(386, 161, 406, 92), 19, SKIN.COPY)
	_rule(Rect2(389, 259, 400, 1))
	_copy(_panel, "ImpactHeading", data.headline, Rect2(386, 264, 406, 24), 15, SKIN.GOLD, true)
	var rows: Array = data.rows
	if rows.is_empty():
		_copy(_panel, "Impact", data.impact, Rect2(386, 292, 406, 93), 18, SKIN.COPY)
	else:
		var row_height := 93.0 / rows.size()
		for index in rows.size():
			var row: Dictionary = rows[index]
			var ink := SKIN.POSITIVE if row.direction == 1 else (SKIN.NEGATIVE if row.direction == -1 else SKIN.COPY)
			_copy(_panel, "Impact%d" % index, row.text, Rect2(386, 292 + row_height * index, 406, row_height), 16, ink)
	if not data.link.is_empty():
		var ink := SKIN.GOLD if data.link.conflict else SKIN.POSITIVE
		_copy(_panel, "LinkTitle", "%s · %s" % [data.link.label, data.link.title], Rect2(385, 392, 408, 28), 15, ink, true)
		_copy(_panel, "LinkDetail", data.link.text, Rect2(385, 420, 408, 48), 15, SKIN.COPY)
	_rule(Rect2(45, 479, 750, 1))
	_copy(_panel, "SaveStatus", "Прогресс сохранён." if saved else "Не удалось сохранить. Прогресс пока только в текущем забеге.",
		Rect2(40, 490, 410, 49), 15, SKIN.MUTED if saved else SKIN.NEGATIVE)
	_continue = UI.hotspot(_panel, Rect2(468, 490, 326, 50), "Продолжить")
	_continue.name = "Continue"
	UI.VISUAL.style_button(_continue, true)
	_copy(_continue, "Caption", "ПРОДОЛЖИТЬ  ›", Rect2(Vector2.ZERO, _continue.size), 20, SKIN.BONE, true)
	_continue.pressed.connect(_advance)
	_continue.grab_focus()
	# Stable input rectangles; only the item and reflection animate. No RNG.
	_art.pivot_offset = _art.size * 0.5
	_art.scale = Vector2(0.84, 0.84)
	_art.position.y += 12
	_art.modulate.a = 0.0
	shadow.modulate.a = 0.0
	light.modulate.a = 0.0
	var reveal := create_tween().set_parallel(true)
	reveal.tween_property(_art, "scale", Vector2.ONE, 0.43).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	reveal.tween_property(_art, "position:y", 104.0, 0.43).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	reveal.tween_property(_art, "modulate:a", 1.0, 0.26)
	reveal.tween_property(shadow, "modulate:a", 0.55, 0.32)
	reveal.tween_property(light, "modulate:a", 1.0, 0.38)


func _advance() -> void:
	if _done:
		return
	_done = true
	_continue.disabled = true
	continued.emit()


func _rule(area: Rect2) -> void:
	var line := ColorRect.new()
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	line.color = Color("8e69485e")
	UI.put(_panel, line, area)


func _copy(host: Control, node_name: String, value: String, bounds: Rect2, points: int, ink: Color, strong := false) -> Label:
	return SKIN.label(host, node_name, value, bounds, points, ink, strong)
