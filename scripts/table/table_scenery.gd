extends Node
## Shared presentation only. The host owns the deal, input and profile.
const TABLE_HUD := preload("res://scripts/ui/hud_visual_v2.gd")
const COUNTER_MENU := preload("res://scripts/ui/system_dialog.gd")
const COUNTER_TYPE := preload("res://scripts/ui/misdeal_typography.gd")
var menu_view := false
var player_view := false
var enabled := true
var base_visibility := {}
var table: Control
var original_positions := {}
var _elapsed := 0.0
var _bindings: Dictionary = {}

func _exit_tree() -> void:
	_bindings.clear()


func _mount(host: Control) -> void:
	table = host
	original_positions.clear()
	base_visibility.clear()
	var layers := ["ApprovedSplash"] if menu_view else ["Background", "WizardBackdrop", "TableVisual"]
	for key in layers:
		base_visibility[key] = table.get_node(key).visible
	_apply()


func _apply() -> void:
	var stage := table.get_node_or_null("DealerHall")
	if enabled and stage == null:
		var scene_script := load("res://scripts/qa/table_3d_stage.gd") as GDScript
		if scene_script == null or not scene_script.can_instantiate():
			enabled = false
			return
		stage = scene_script.new()
		stage.menu_view = menu_view
		stage.player_view = player_view
		stage.hall.furniture.folios.cache = _bindings
		stage.name = "DealerHall"
		stage.night_clock = _elapsed
		table.add_child(stage)
		if stage.body_study == null or stage.costume_surfaces != 10:
			enabled = false
	if not enabled and stage != null:
		table.remove_child(stage)
		stage.queue_free()
	if not menu_view:
		if enabled and DisplayServer.get_name() != "headless" and not stage.has_node("FateCircle"):
			_install_fate(stage,null,table.offer_buttons)
			stage.add_child(preload("res://scripts/table/ritual_marks.gd").new())
		TABLE_HUD.set_table_hall(table, enabled)
		_place_counter("DeckCount", "Колода", 286)
		_place_counter("DiscardCount", "Сброс", 994)
	for key: String in base_visibility:
		table.get_node(key).visible = false if enabled else base_visibility[key]

	# Camp stops are created before presentation selects the player's table.
	if enabled and player_view and not menu_view and stage.has_node("FateCircle"):
		var stop := table.get_node_or_null("CampStop")
		if stop != null and stop.has_method("mount_relief"):
			stop.mount_relief(stage)


func _install_fate(stage: Node, deck: Node, offers: Array[Button]) -> void:
	var script := load("res://scripts/table/fate_table_3d.gd") as GDScript
	if script != null and script.can_instantiate():
		var circle: Node3D = script.new()
		stage.add_child(circle)
		circle.install(table,deck,offers)

# The original 2D painting carries the captions. Keep the live labels and their pulses.
func _place_counter(key: String, caption: String, center: float) -> void:
	var count := table.get_node(key) as Label
	var mask := table.get_node(key+"Mask") as ColorRect
	var plate := mask.get_node_or_null("HallCaption") as Label
	if not enabled:
		if original_positions.has(key):
			count.position = original_positions[key]
			mask.position = original_positions[key+"Mask"]
		if plate != null:
			plate.free()
		return
	if plate != null:
		return
	original_positions[key] = count.position
	original_positions[key+"Mask"] = mask.position
	mask.position = Vector2(center - mask.size.x * 0.5, 628)
	count.position = Vector2(center + 45, 640) - count.size * 0.5
	plate = Label.new()
	plate.name = "HallCaption"
	plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	plate.text = caption
	plate.position = Vector2(mask.size.x * 0.5 - 76, -7)
	plate.size = Vector2(152, 38)
	plate.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	plate.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	plate.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	plate.add_theme_font_override("font", COUNTER_TYPE.face(true))
	plate.add_theme_font_size_override("font_size", 17)
	plate.add_theme_color_override("font_color", Color("e5c5a0"))
	var border := COUNTER_MENU.plate_style(COUNTER_MENU.SECONDARY)
	border.set_content_margin_all(0)
	var caption_width := COUNTER_TYPE.face(true).get_string_size(caption, HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x
	border.content_margin_left = roundf(54.0 - caption_width * 0.5)
	border.content_margin_right = 56
	plate.add_theme_stylebox_override("normal", border)
	mask.add_child(plate)
	var rule := ColorRect.new()
	rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rule.position = Vector2(97, 10)
	rule.size = Vector2(1, 18)
	rule.color = Color("99734d")
	plate.add_child(rule)
