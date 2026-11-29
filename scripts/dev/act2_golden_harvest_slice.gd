extends Control
## Fixed two-episode F6 route. Only the isolated adapters use it; no Act I
## campaign card IDs, deck changes, saved checkpoint or reward routing.
const FIGHT := preload("res://scenes/dev/act2_two_uniforms_preview.tscn")
const GART := preload("res://scenes/dev/act2_gart_bread_preview.tscn")
const TABLE := preload("res://scenes/dev/act2_roadside_table.tscn")
const RULE := preload("res://scripts/event/act2_gart_bread.gd")
const SAVE := preload("res://scripts/core/run_save_service.gd")
const MEMORY := preload("res://scripts/memory/memory_profile.gd")
const ARCHIVE := preload("res://scripts/core/wizard_archive.gd")
const SKIN := preload("res://scripts/ui/event_choice_skin.gd")
const UI := preload("res://scripts/ui/misdeal_ui_kit.gd")
const ROLE_NAMES := {"knight":"Рыцарь","ranger":"Следопыт","mage":"Маг"}

var state: Node
var stage := ""
var screen: Control
var restart_button: Button
var summary_label: Label

func _ready() -> void:
	state = get_node_or_null("/root/RunState")
	start_review()

func safe_to_preview() -> bool:
	return state != null and SAVE.instance().path.is_empty() and MEMORY.instance().path.is_empty() and ARCHIVE.instance().path.is_empty() and not state.CARD_PATHS.has("act2_two_uniforms") and not state.CARD_PATHS.has(RULE.ID)

func start_review() -> void:
	if stage not in ["", "complete", "defeated", "blocked"]:
		return
	if not safe_to_preview():
		_show_summary("blocked", "Откройте сцену отдельно через F6. Данные кампании не изменены.")
		return
	_clear_screen()
	stage = "battle"
	screen = FIGHT.instantiate() as Control
	screen.linked_route = true
	screen.linked_battle_finished.connect(_after_battle, CONNECT_DEFERRED)
	_attach_screen()

func _attach_screen() -> void:
	add_child(screen)
	screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func _clear_screen() -> void:
	if is_instance_valid(screen):
		remove_child(screen)
		screen.queue_free()
	screen = null
	restart_button = null
	summary_label = null

func _after_battle(won: bool) -> void:
	if stage != "battle" or not safe_to_preview() or won != state.last_battle_won:
		return
	if not won:
		_show_summary("defeated", "Дезертиры удержали дорогу. Встреча с Гартом не открылась.\n\nПробный отрезок закончен.")
		return
	_clear_screen()
	stage = "gart"
	screen = GART.instantiate() as Control
	screen.linked_route = true
	screen.linked_event_finished.connect(_after_gart, CONNECT_DEFERRED)
	_attach_screen()

func _after_gart() -> void:
	if stage != "gart" or not safe_to_preview() or screen.stage != "completed":
		return
	var context := RULE.story_context(state)
	if context.outcome not in RULE.CHOICES:
		return
	var text := "Два мундира · победа\nХлеб с короной · "
	if context.family_helped:
		text += "хлеб оплачен для семьи\nЗацепка: свидетель происхождения зерна в Трёх Дворах."
	else:
		text += "отряд взял паёк\nЗацепки о зерне пока нет."
	_show_summary("complete", text + "\n\n" + _party_summary())

func _party_summary() -> String:
	var health: PackedStringArray = []
	for role in state.party_roles:
		health.append("%s %s/%s HP" % [ROLE_NAMES.get(role,role), String.num(state.get_hero_current_hp(role),1), String.num(state.get_hero_max_hp(role),1)])
	return "Золото: %d\n%s" % [state.gold, "  ·  ".join(health)]

func _show_summary(next_stage: String, message: String) -> void:
	_clear_screen()
	stage = next_stage
	screen = Control.new()
	_attach_screen()
	var table := TABLE.instantiate() as Control
	screen.add_child(table)
	table.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	table.get_node("ReviewLegend").hide()
	table.set_process_unhandled_key_input(false)
	var panel := Panel.new()
	panel.add_theme_stylebox_override("panel", SKIN.plate_style())
	screen.add_child(panel)
	panel.position = Vector2(215, 290)
	panel.size = Vector2(850, 398)
	var prefix := _summary_prefix()
	var titles := {"complete":prefix + " · ОТРЕЗОК ПРОЙДЕН", "defeated":prefix + " · ПОРАЖЕНИЕ", "blocked":prefix + " · ПРОВЕРКА"}
	_label(panel, titles[next_stage], Rect2(26,22,798,55), 27, Color("ddbe85"), true)
	summary_label = _label(panel,message,Rect2(30,88,790,198),20,Color("e8d8c0"))
	_label(panel,_summary_footer(),Rect2(30,285,790,36),15,Color("c5b3a4"))
	if next_stage != "blocked":
		restart_button = Button.new()
		restart_button.text = "НАЧАТЬ ОТРЕЗОК ЗАНОВО"
		panel.add_child(restart_button)
		restart_button.position = Vector2(215,329)
		restart_button.size = Vector2(420,48)
		UI.apply_action_button(restart_button, UI.GOLD, true)
		restart_button.pressed.connect(start_review)
		restart_button.grab_focus()

func _summary_prefix() -> String:
	return "ЗОЛОТАЯ ЖАТВА"

func _summary_footer() -> String:
	return "Два эпизода · тестовый маршрут · без изменения сохранений"

func _label(parent: Control, copy: String, bounds: Rect2, point: int, ink: Color, bold: bool = false) -> Label:
	var label := Label.new()
	label.text = copy
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_override("font", SKIN.serif(bold))
	label.add_theme_font_size_override("font_size", point)
	label.add_theme_color_override("font_color", ink)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(label)
	label.position = bounds.position
	label.size = bounds.size
	return label
