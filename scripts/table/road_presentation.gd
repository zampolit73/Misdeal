extends "res://scripts/table/table_scenery.gd"
## Presentation only. The road deck owns offers, input, payments and checkpoints.
## Keep the same rig through card reveals. Suspend it during Travel and combat.
const View := preload("res://scripts/table/table_presentation.gd")
const Bindings := preload("res://scripts/table/road_folios.gd")
const Country := preload("res://scripts/table/road_country.gd")
var country: Country
var slot := 1
var stage: Node3D
var _folios: Bindings
var _books: Array[Button] = []
var _nav_rects: Dictionary = {}
var _paint: Control
var _landscape: CanvasLayer
var _horizon: TextureRect
var _progress := ""
var _conditions := ""
var _offers: Array[Button] = []


func _ready() -> void:
	enabled = View.preferred()


func _clear_fate() -> void:
	if stage != null and stage.has_node("FateCircle"):
		stage.get_node("FateCircle").free()

func leave_screen() -> void:
	_clear_fate()
	table = null
	_paint = null
	_offers.clear()
	_books.clear()
	_nav_rects.clear()
	original_positions.clear()
	if stage != null:
		stage.hide()
		stage.process_mode = Node.PROCESS_MODE_DISABLED
		stage.inspected = -1
		_landscape.hide()


func present(paint: Control, remaining: int, rejected: int, chrome: Control = null,
		progress := "", conditions := "", stop_slot := 1) -> void:
	slot = stop_slot
	table = chrome
	_paint = paint
	_progress = progress
	_conditions = conditions
	if table != null:
		for key in ["SquadButton", "ArchiveGrimoire", "MemoryWindow"]:
			var nav := table.get_node(key) as Button
			_nav_rects[key] = nav.get_rect()
			if key != "MemoryWindow":
				_books.append(nav)
		for child in table.get_parent().get_children():
			if child is Button and child.has_meta("card_id"):
				_offers.append(child)
				child.mouse_entered.connect(_look.bind(_offers.size()-1))
				child.focus_entered.connect(_look.bind(_offers.size()-1))
				child.mouse_exited.connect(_look.bind(-1))
				child.focus_exited.connect(_look.bind(-1))
	_apply_view(remaining, rejected)


func _create_stage() -> bool:
	var script := load("res://scripts/qa/table_3d_stage.gd") as GDScript
	if script == null or not script.can_instantiate():
		return false
	stage = script.new(true)
	stage.name = "RoadDealer"
	stage.player_view = true
	add_child(stage)
	if stage.body_study == null or stage.costume_surfaces != 10:
		stage.free()
		stage = null
		return false
	_folios = Bindings.new()
	_folios.build()
	stage.add_child(_folios)
	stage.bind_road_contacts(Bindings.CENTER, Bindings.SIZE, Bindings.ANGLE)
	_landscape = CanvasLayer.new()
	_landscape.layer = -1
	add_child(_landscape)
	_horizon = TextureRect.new()
	_horizon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_horizon.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_horizon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_landscape.add_child(_horizon)
	_horizon.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	country = Country.new()
	stage.add_child(country)
	country.install(stage,_horizon,_paint.get_node("RoadsideBackground").texture)
	return true


func _apply_view(remaining: int, rejected: int) -> void:
	if enabled and stage == null and not _create_stage():
		enabled = false
		push_warning("Road dealer unavailable. Keeping the painted table.")
	if stage != null:
		stage.visible = enabled
		stage.process_mode = Node.PROCESS_MODE_INHERIT if enabled else Node.PROCESS_MODE_DISABLED
		_landscape.visible = enabled
		if enabled:
			country.visit(slot)
			stage.set_piles(remaining, rejected)
			if table != null:
				stage.selected = -1
				stage.inspected = -1
				stage.gesture_age = 2.0
				for i in _offers.size():
					if _offers[i].has_focus() or _offers[i].is_hovered():
						_look(i)
	_clear_fate()
	if enabled and table != null:
		_install_fate(stage,get_parent(),_offers)
	_paint.visible = not enabled
	if table == null:
		return
	table.get_node("Background").visible = not enabled
	TABLE_HUD.set_table_hall(table, enabled, _progress, _conditions, ^"..")
	_place_counter("DeckCount", "Колода", 286)
	_place_counter("DiscardCount", "Сброс", 994)
	_navigation()


func _navigation() -> void:
	var glass := table.get_node("MemoryWindow") as Button
	if enabled:
		table.add_to_group("road_table_hud")
		glass.position = Vector2(1075, 81)
		glass.size = Vector2(253, 236)
		glass.scale = Vector2(0.755, 0.755)
		glass.tooltip_text = glass.accessibility_name
		# Keep the fitted run conditions and their tooltip clear of the left tie.
		var conditions := table.get_node("HudPanel/RunConditions") as Label
		if conditions.visible:
			conditions.position.x = glass.position.x - conditions.size.x - 12.0
	else:
		if table.is_in_group("road_table_hud"):
			table.remove_from_group("road_table_hud")
		glass.position = _nav_rects["MemoryWindow"].position
		glass.size = _nav_rects["MemoryWindow"].size
		glass.scale = Vector2.ONE
		glass.tooltip_text = ""
	for button in _books:
		# Keep the original actions, focus order and keyboard shortcuts.
		button.modulate.a = 0.0 if enabled else 1.0
		button.tooltip_text = button.accessibility_name if enabled else ""
		if not enabled:
			var rect: Rect2 = _nav_rects[String(button.name)]
			button.position = rect.position
			button.size = rect.size
	if enabled:
		_folios.follow(stage.camera, _books, 0.0)


func _process(delta: float) -> void:
	if enabled and stage != null and stage.visible:
		country.advance(delta)
		_folios.finish.set_shader_parameter("hours",stage.clock)
		_folios.follow(stage.camera, _books, delta)


func _look(index: int) -> void:
	if enabled and stage != null and _offers.size() == 2:
		stage._look(index)


func accepted(id: String) -> void:
	if enabled and stage != null and _offers.size() == 2:
		for i in _offers.size():
			if _offers[i].get_meta("card_id") == id:
				stage.selected = i
				stage.gesture_age = 0.0
				return


func toggle() -> void:
	if table == null or SceneTransition._busy:
		return
	enabled = not enabled
	_apply_view(table.get_node("DeckCount").text.to_int(), table.get_node("DiscardCount").text.to_int())
	View.remember(enabled)
