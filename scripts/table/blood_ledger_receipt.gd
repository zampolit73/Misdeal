extends RefCounted
## One-shot presentation for the completed blood deal. No save fields or grants.

const TRANSFER := &"blood_ledger_table_receipt"
const ART := preload("res://scripts/ui/artifact_art_catalog.gd")
const SKIN := preload("res://scripts/ui/event_choice_skin.gd")


static func consume(table: Control) -> void:
	var root := table.get_tree().root
	if not root.has_meta(TRANSFER):
		return
	var deal: Dictionary = root.get_meta(TRANSFER)
	root.remove_meta(TRANSFER)
	var icon: Texture2D = ART.get_texture(deal.artifact) if not String(deal.artifact).is_empty() else null
	var receipt := Panel.new()
	receipt.name = "BloodLedgerReceipt"
	receipt.mouse_filter = Control.MOUSE_FILTER_IGNORE
	receipt.position = Vector2(365, 109)
	receipt.size = Vector2(550, 79 + 17 * deal.hp.size())
	receipt.z_index = 12
	var paper := StyleBoxFlat.new()
	paper.bg_color = Color("161210f7")
	paper.border_color = Color("725145")
	paper.set_border_width_all(1)
	paper.border_width_left = 3
	paper.shadow_color = Color(0, 0, 0, 0.48)
	paper.shadow_size = 6
	paper.shadow_offset = Vector2(0, 4)
	receipt.add_theme_stylebox_override("panel", paper)
	table.add_child(receipt)

	if icon != null:
		var relic := TextureRect.new()
		relic.name = "Relic"
		relic.texture = icon
		relic.position = Vector2(14, (receipt.size.y - 72) * 0.5)
		relic.size = Vector2(72, 72)
		relic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		relic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		relic.mouse_filter = Control.MOUSE_FILTER_IGNORE
		receipt.add_child(relic)

	var x := 98.0 if icon != null else 20.0
	_line(receipt, "Title", "КРОВАВАЯ КНИГА · ОПЛАЧЕНО КРОВЬЮ", Rect2(x, 10, 530 - x, 18), 13, Color("dfaa98"), true)
	_line(receipt, "Reward", deal.reward, Rect2(x, 30, 530 - x, 24), 19, Color("edcf98"), true)
	_line(receipt, "HPTitle", "МАКС. HP ПОСЛЕ СДЕЛКИ", Rect2(x, 58, 530 - x, 15), 12, Color("c6b4a4"), false)
	_line(receipt, "HP", "\n".join(deal.hp), Rect2(x, 74, 530 - x, 17 * deal.hp.size()), 15, Color("efe1cd"), false)

	receipt.modulate.a = 0.0
	var motion := receipt.create_tween()
	motion.tween_property(receipt, "modulate:a", 1.0, 0.20)
	motion.tween_interval(8.0)
	motion.tween_property(receipt, "modulate:a", 0.0, 0.30)
	motion.tween_callback(receipt.queue_free)


static func _line(parent: Control, id: String, copy: String, bounds: Rect2, point: int, ink: Color, bold: bool) -> void:
	var label := Label.new()
	label.name = id
	label.text = copy
	label.position = bounds.position
	label.size = bounds.size
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_override("font", SKIN.serif(bold))
	label.add_theme_font_size_override("font_size", point)
	label.add_theme_color_override("font_color", ink)
	label.add_theme_constant_override("line_spacing", 0)
	label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	parent.add_child(label)
