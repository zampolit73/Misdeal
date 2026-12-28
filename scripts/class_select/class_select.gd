extends Control

const SCENE_ROUTER := preload("res://scripts/core/scene_router.gd")
const CARD_SKIN := preload("res://scripts/class_select/class_select_card_skin.gd")
const CHARTER := preload("res://scripts/core/run_charter.gd")
const ARCHIVE := preload("res://scripts/core/wizard_archive.gd")
const UI := preload("res://scripts/ui/misdeal_ui_kit.gd")
const START := preload("res://scripts/class_select/starting_stats.gd")
const HERO_ROLES: Array[String] = ["knight", "ranger", "mage"]
const CLASS_SUMMARY := {
	"knight": "Большой запас здоровья",
	"ranger": "Частые дальние атаки",
	"mage": "Урон по площади",
}
const WIZARD_DEFAULT := "— Начнём с простого. Выбери ту версию себя, которой ещё доверяешь."
const WIZARD_REACTIONS := {
	"knight": "— Этот всё ещё верит, что сталь решает больше, чем страх.",
	"ranger": "— Всегда ищет выход. Даже там, где я предусмотрел только вход.",
	"mage": "— Любопытный ум. Жаль, что он редко думает о последствиях."
}

# Keep the original source-backed class values, not mock-up numbers.
const UNIT_TILE_SIZE: float = 96.0
const UNIT_SHEET_PARTS: Array[String] = [
	"res://assets/pixel/units/combat_units_v3/part_00.txt",
	"res://assets/pixel/units/combat_units_v3/part_01.txt",
	"res://assets/pixel/units/combat_units_v3/part_02.txt",
	"res://assets/pixel/units/combat_units_v3/part_03.txt",
	"res://assets/pixel/units/combat_units_v3/part_04.txt",
	"res://assets/pixel/units/combat_units_v3/part_05.txt",
	"res://assets/pixel/units/combat_units_v3/part_06.txt",
	"res://assets/pixel/units/combat_units_v3/part_07.txt",
	"res://assets/pixel/units/combat_units_v3/part_08.txt",
	"res://assets/pixel/units/combat_units_v3/part_09.txt",
]

@onready var knight_button: Button = $Frame/Cards/Knight
@onready var ranger_button: Button = $Frame/Cards/Ranger
@onready var mage_button: Button = $Frame/Cards/Mage
@onready var knight_portrait: TextureRect = $Frame/Cards/Knight/Portrait
@onready var ranger_portrait: TextureRect = $Frame/Cards/Ranger/Portrait
@onready var mage_portrait: TextureRect = $Frame/Cards/Mage/Portrait
@onready var confirm_button: Button = $Frame/ConfirmButton
@onready var wizard_line: Label = $Frame/WizardLine

var unit_sheet_texture: Texture2D
var selected_role := ""
var hovered_role := ""
var choosing := false
var card_buttons: Dictionary = {}
var _style_picker: OptionButton
var _oath_picker: OptionButton
var _charter_description: Label
var _inspect: Button
var _sheet: Control
var _preview: Dictionary = {}


func _ready() -> void:
	CARD_SKIN.prepare_screen(self)
	card_buttons = {
		"knight": knight_button,
		"ranger": ranger_button,
		"mage": mage_button
	}
	for role in HERO_ROLES:
		var button: Button = card_buttons[role]
		CARD_SKIN.prepare(button)
		(button.get_node("Description") as Label).text = CLASS_SUMMARY[role]
		button.pressed.connect(_select_role.bind(role))
		button.mouse_entered.connect(_on_card_hover.bind(role, true))
		button.mouse_exited.connect(_on_card_hover.bind(role, false))
	confirm_button.pressed.connect(_confirm_choice)
	CARD_SKIN.prepare_confirm(confirm_button)
	confirm_button.disabled = true
	_setup_charter()
	_refresh_cards()
	call_deferred("_animate_cards_in")


func _select_role(role: String) -> void:
	if choosing or not card_buttons.has(role):
		return
	# A click only marks the card. It must NOT start a run.
	if selected_role != role:
		selected_role = role
		_refresh_style_picker()
	wizard_line.text = WIZARD_REACTIONS.get(role, WIZARD_DEFAULT)
	confirm_button.disabled = false
	_refresh_cards()


func _setup_charter() -> void:
	var archive := ARCHIVE.instance()
	var highest: int = archive.highest_oath()
	var keys := $Frame/ChoiceKeys as Label
	keys.text = "Стрелки   Выбор героя      ·      Enter   Принять"
	keys.position = Vector2(200, 686)
	keys.size = Vector2(550, 28)
	_inspect = Button.new()
	_inspect.name = "InspectStats"
	_inspect.text = "Характеристики  ·  F"
	_inspect.position = Vector2(780, 685)
	_inspect.size = Vector2(271, 30)
	$Frame.add_child(_inspect)
	UI.apply_action_button(_inspect, UI.BRONZE)
	_inspect.add_theme_font_override("font", CARD_SKIN.heading_font())
	_inspect.add_theme_font_size_override("font_size", 17)
	_inspect.pressed.connect(_show_stats)
	for x in [180, 849]:
		var caption := Label.new()
		caption.text = "СТИЛЬ" if x == 180 else "КЛЯТВА"
		caption.mouse_filter = Control.MOUSE_FILTER_IGNORE
		$Frame.add_child(caption)
		CARD_SKIN._label(caption, Rect2(x, 581, 251, 21), 14, CARD_SKIN.BONE)
	_charter_description = Label.new()
	_charter_description.name = "CharterDescription"
	_charter_description.position = Vector2(65, 645)
	_charter_description.size = Vector2(1150, 39)
	_charter_description.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_charter_description.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_charter_description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_charter_description.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_charter_description.add_theme_font_size_override("font_size", 15)
	$Frame.add_child(_charter_description)
	UI.apply_screen_copy(_charter_description, UI.PARCHMENT_WARM)
	_charter_description.add_theme_font_override("font", CARD_SKIN.heading_font())
	_style_picker = _charter_picker("StartingStyle", Vector2(180, 603))
	_style_picker.item_selected.connect(func(index: int) -> void:
		_style_picker.tooltip_text = _style_picker.get_popup().get_item_tooltip(index)
		_refresh_charter_description())
	_oath_picker = _charter_picker("WizardOath", Vector2(849, 603))
	for rank in CHARTER.OATHS.size():
		_oath_picker.add_item(CHARTER.OATHS[rank][0], rank)
		_oath_picker.get_popup().set_item_tooltip(rank, CHARTER.OATHS[rank][1])
		_oath_picker.set_item_disabled(rank, rank > highest)
	_oath_picker.tooltip_text = CHARTER.OATHS[0][1]
	_oath_picker.item_selected.connect(func(index: int) -> void:
		_oath_picker.tooltip_text = CHARTER.OATHS[index][1]
		_refresh_charter_description())
	_refresh_style_picker()


func _charter_picker(picker_name: String, location: Vector2) -> OptionButton:
	var picker := OptionButton.new()
	picker.name = picker_name
	picker.position = location
	picker.size = Vector2(251, 36)
	$Frame.add_child(picker)
	UI.apply_action_button(picker, UI.BRONZE)
	CARD_SKIN.prepare_action(picker, 18)
	return picker


func _refresh_style_picker() -> void:
	if _style_picker == null:
		return
	_style_picker.clear()
	_style_picker.add_item("Классический стиль")
	_style_picker.set_item_metadata(0, "")
	_style_picker.tooltip_text = "Альтернативный стиль открывается после победы этого героя над XIII."
	if not selected_role.is_empty():
		var choice: Array = CHARTER.STYLES[selected_role]
		_style_picker.add_item(choice[1])
		_style_picker.set_item_metadata(1, choice[0])
		_style_picker.get_popup().set_item_tooltip(1, choice[2])
		_style_picker.set_item_disabled(1, not ARCHIVE.instance().style_unlocked(selected_role))
	_style_picker.select(0)
	_refresh_charter_description()


func _refresh_charter_description() -> void:
	_inspect.disabled = selected_role.is_empty()
	for role in HERO_ROLES:
		var style := String(_style_picker.get_selected_metadata()) if role == selected_role else ""
		var stats := START.preview(role, style)
		_preview[role] = stats
		var card: Button = card_buttons[role]
		var readout := card.get_node("Stats") as Label
		readout.text = "%d HP · %s урона" % [roundi(stats.hp), START.number(stats.damage)]
		readout.add_theme_color_override("font_color", Color("ffdc9d"))
		card.tooltip_text = "На старте в одиночку: " + readout.text + "\nБаза: %d HP · %d урона" % [roundi(stats.base_hp), roundi(stats.base_damage)]
		card.accessibility_description = card.tooltip_text
	var lines := PackedStringArray()
	if _style_picker.selected > 0:
		lines.append(String(CHARTER.STYLES[selected_role][2]))
	if _oath_picker.get_selected_id() > 0:
		lines.append(String(CHARTER.OATHS[_oath_picker.get_selected_id()][1]))
	if lines.is_empty():
		lines.append("На картах учтён бонус одиночки. Двоих других героев можно встретить в пути.")
	_charter_description.text = "\n".join(lines)
	$Frame/Rule.hide()
	# Refit after a scale change or long combinations of style and oath.
	_charter_description.add_theme_font_size_override("font_size", 16)
	_charter_description.size = Vector2(1150, 39)


func _show_stats() -> void:
	if selected_role.is_empty() or choosing or is_instance_valid(_sheet):
		return
	var sheet := START.new()
	_sheet = sheet
	add_child(sheet)
	sheet.present(_preview[selected_role], _style_picker.text, _style_picker.selected > 0, _oath_picker.get_selected_id())


func _on_card_hover(role: String, entered: bool) -> void:
	if choosing:
		return
	hovered_role = role if entered else ("" if hovered_role == role else hovered_role)
	if not selected_role.is_empty() and hovered_role.is_empty():
		wizard_line.text = WIZARD_REACTIONS.get(selected_role, WIZARD_DEFAULT)
	elif hovered_role.is_empty():
		wizard_line.text = WIZARD_DEFAULT
	else:
		wizard_line.text = WIZARD_REACTIONS.get(hovered_role, WIZARD_DEFAULT)
	_refresh_cards()


func _refresh_cards() -> void:
	for role in HERO_ROLES:
		var button: Button = card_buttons[role]
		var active := role == selected_role
		var preview := role == hovered_role
		var stats := button.get_node("Stats") as Label
		var desc := button.get_node("Description") as Label
		# Keep all three classes comparable before and after selection.
		stats.visible = true
		desc.visible = true
		CARD_SKIN.set_state(button, active, preview)
		CARD_SKIN.UNIFIED.set_rest_z_index(button, 15 if active else 0)


func _animate_cards_in() -> void:
	for i in range(HERO_ROLES.size()):
		var card: Button = card_buttons[HERO_ROLES[i]]
		card.pivot_offset = card.size * 0.5
		card.modulate.a = 0.0
		var tween := create_tween()
		tween.tween_property(card, "modulate:a", 1.0, 0.26).set_delay(float(i) * 0.07)


func _input(event: InputEvent) -> void:
	if is_instance_valid(_sheet):
		return
	if _style_picker != null:
		var focus := get_viewport().gui_get_focus_owner()
		if _style_picker.get_popup().visible or _oath_picker.get_popup().visible:
			return
		if focus in [_style_picker, _oath_picker] and not (event is InputEventKey and event.keycode == KEY_F):
			return
	if choosing or not (event is InputEventKey):
		return
	var key := event as InputEventKey
	if not key.pressed or key.echo:
		return
	if key.keycode == KEY_F and not selected_role.is_empty():
		get_viewport().set_input_as_handled()
		_show_stats()
		return
	if key.keycode == KEY_LEFT or key.keycode == KEY_RIGHT:
		var index := HERO_ROLES.find(selected_role)
		if index == -1:
			index = 0 if key.keycode == KEY_RIGHT else HERO_ROLES.size() - 1
		else:
			index = posmod(index + (1 if key.keycode == KEY_RIGHT else -1), HERO_ROLES.size())
		hovered_role = ""
		_select_role(HERO_ROLES[index])
		get_viewport().set_input_as_handled()
	elif (key.keycode == KEY_ENTER or key.keycode == KEY_KP_ENTER) and not selected_role.is_empty():
		if _inspect.has_focus():
			return
		get_viewport().set_input_as_handled()
		_confirm_choice()


func _confirm_choice() -> void:
	if choosing or selected_role.is_empty() or is_instance_valid(_sheet):
		return
	# RunState is updated ONLY after explicit confirmation.
	var style := String(_style_picker.get_selected_metadata()) if _style_picker != null else ""
	var oath := _oath_picker.get_selected_id() if _oath_picker != null else 0
	if not RunState.choose_protagonist(selected_role, style, oath):
		return
	choosing = true
	_inspect.disabled = true
	_style_picker.disabled = true
	_oath_picker.disabled = true
	confirm_button.disabled = true
	for role in HERO_ROLES:
		(card_buttons[role] as Button).disabled = true
	wizard_line.text = "— Вот так ты это помнишь, — говорит Волшебник."
	var chosen_button: Button = card_buttons[selected_role]
	for role in HERO_ROLES:
		var button: Button = card_buttons[role]
		var tween := create_tween()
		if button == chosen_button:
			button.z_index = 25
			tween.tween_property(button, "modulate", Color(1.05, 1.03, 1.0), 0.15)
		else:
			tween.tween_property(button, "modulate", Color(0.78, 0.75, 0.74), 0.15)
	await get_tree().create_timer(0.28).timeout
	SCENE_ROUTER.change_to(self, "res://scenes/table/table.tscn")


func _get_unit_sheet_texture() -> Texture2D:
	if unit_sheet_texture != null:
		return unit_sheet_texture

	var encoded := ""
	for part_path in UNIT_SHEET_PARTS:
		if not FileAccess.file_exists(part_path):
			push_error("Missing combat atlas part on class select: %s" % part_path)
			return null
		encoded += FileAccess.get_file_as_string(part_path).strip_edges()

	var bytes := Marshalls.base64_to_raw(encoded)
	if bytes.is_empty():
		push_error("Class select could not decode combat atlas base64.")
		return null

	var image := Image.new()
	var error := image.load_png_from_buffer(bytes)
	if error != OK:
		push_error("Class select could not decode combat atlas PNG: %s" % error_string(error))
		return null

	unit_sheet_texture = ImageTexture.create_from_image(image)
	return unit_sheet_texture
