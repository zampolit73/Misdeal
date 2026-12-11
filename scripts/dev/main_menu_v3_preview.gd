extends "res://scripts/main.gd"
## F6-only prototype. Same production menu actions, isolated synthetic profile.
const CARD_SKIN := preload("res://scripts/ui/unified_card_skin.gd")
const CARD_ART := preload("res://scripts/ui/card_art_catalog.gd")
const SAVE := preload("res://scripts/core/run_save_service.gd")
const MEMORY := preload("res://scripts/memory/memory_profile.gd")
const CARD_NAMES := ["ContinueButton", "StartButton", "WizardArchiveButton", "ExitButton"]
const ART_IDS := ["faceless_card", "ossuary_gate", "blood_ledger", "rattling_bridge"]
const MENU_ART: Array[Texture2D] = [
	preload("res://assets/pixel/main/menu_v3/cards_v41/continue.webp"),
	preload("res://assets/pixel/main/menu_v3/cards_v41/new_game.webp"),
	preload("res://assets/pixel/main/menu_v3/cards_v41/archive.webp"),
	preload("res://assets/pixel/main/menu_v3/cards_v41/exit.webp"),
]
@export var dedicated_card_art := true
const CARD_SIZE := Vector2(200, 228)
const CLEAN_TABLE := preload("res://assets/pixel/class_select/d281_clean_table_hd.webp")
const TABLE_MOTION := preload("res://shaders/main_menu_v3_motion_preview.gdshader")
const CANON_TABLE := preload("res://assets/pixel/main/menu_v3/canon_candidate.png")
const CANON_MOTION := preload("res://shaders/main_menu_v3_canon_motion.gdshader")
@export var canonical_art_preview := true
const LOGO_KEY := preload("res://shaders/main_menu_v3_logo_key.gdshader")
@export var motion_preview := true
@export var printed_card_preview := true
var _motion_material: ShaderMaterial
var _motion_seconds := 0.0
@export_enum("empty", "valid", "corrupt") var preview_mode: String = "valid"
var fixture_path := ""
var fixture_ready := false
var _menu_caption: Label
var _wizard_greeting := ""
var _wizard_hover_index := -1
var _wizard_focus_index := -1
const WIZARD_LINES := [
	"«Твоя партия ещё не окончена.»",
	"«Новая судьба? Тогда ставь всё на карту.»",
	"«Я помню каждую твою сделку.»",
	"«Уходишь? Стол будет ждать.»",
]

func _ready() -> void:
	if not OS.is_debug_build():
		queue_free()
		return
	_prepare_isolated_profile()
	if not fixture_ready:
		push_error("MENU_V3: isolated profile setup failed")
		return
	super._ready()
	_apply_table_layout()

func _prepare_isolated_profile() -> void:
	# Do not open any real save, memory, or archive path, even when launched
	# directly from the editor. Fresh unique synthetic slot per preview.
	SAVE.shared = SAVE.new()
	MEMORY.shared = MEMORY.new()
	ARCHIVE.shared = ARCHIVE.new()
	fixture_path = "user://qa_menu_v3_%s_%s.json" % [str(OS.get_process_id()), str(Time.get_ticks_usec())]
	SAVE.shared.path = fixture_path
	RunState.reset_run()
	# Choosing a protagonist writes a checkpoint automatically. Only the
	# valid fixture may do so; empty must have no file at all.
	if preview_mode == "valid":
		RunState.choose_protagonist("ranger")
		RunState.get_offer_cards()
		fixture_ready = SAVE.shared.write_slot(RunState)
	elif preview_mode == "corrupt":
		var file := FileAccess.open(fixture_path, FileAccess.WRITE)
		if file != null:
			file.store_string("invalid synthetic checkpoint")
			file.close()
			fixture_ready = true
	else:
		fixture_ready = not FileAccess.file_exists(fixture_path)

func _process(delta: float) -> void:
	if is_instance_valid(_motion_material):
		set_motion_time(_motion_seconds + delta)

func set_motion_time(seconds: float) -> void:
	_motion_seconds = seconds
	if is_instance_valid(_motion_material):
		_motion_material.set_shader_parameter("motion_seconds", seconds)

func _apply_table_layout() -> void:
	# New canon-based clean plate, not recovered A. D281 remains selectable.
	# The original logo and live card/action nodes are retained.
	if motion_preview:
		approved_splash.texture = CANON_TABLE if canonical_art_preview else CLEAN_TABLE
		_motion_material = ShaderMaterial.new()
		_motion_material.shader = CANON_MOTION if canonical_art_preview else TABLE_MOTION
		approved_splash.material = _motion_material
		$Logo.position = Vector2(24, 12)
		var logo_material := ShaderMaterial.new()
		logo_material.shader = LOGO_KEY
		$Logo.material = logo_material
		$Logo.size = Vector2(260, 116)
	var scrim := ColorRect.new()
	scrim.name = "PreviewTableShade"
	scrim.color = Color(0.06, 0.025, 0.02, 0.0 if motion_preview and canonical_art_preview else (0.20 if motion_preview else 0.75))
	add_child(scrim)
	CARD_SKIN.place(scrim, Rect2(0, 387, 1280, 333))
	move_child(scrim, approved_splash.get_index() + 1)
	var resume := get_node("ContinueButton") as Button
	_wizard_greeting = "«Ты ведь не думал, что наша партия окончена?»" if not resume.disabled else "«Садись. Проклятая партия уже разложена.»"
	$Tagline.text = _wizard_greeting
	$Tagline.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	$Tagline.size = Vector2(390, 60)
	$Tagline.position = Vector2(49, 220)
	if motion_preview:
		$Tagline.position = Vector2(430, 326)
		$Tagline.size = Vector2(420, 60)
		if canonical_art_preview:
			$Tagline.position = Vector2(320, 411)
			$Tagline.size = Vector2(640, 34)
	status_label.position = Vector2(80, 642)
	status_label.size = Vector2(1120, 46)
	status_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	status_label.add_theme_font_size_override("font_size", 16)
	if motion_preview and canonical_art_preview:
		# The inherited two-line summary extended past the 720px viewport.
		# Keep every field on one line in the safe strip below the cards.
		status_label.text = status_label.text.replace("\n", "   ·   ")
		status_label.position = Vector2(80, 686)
		status_label.size = Vector2(1120, 26)
		status_label.add_theme_font_size_override("font_size", 14)
	_menu_caption = CARD_SKIN.label(self, "PreviewCaption", "V3 · КАНДИДАТ АРТА" if motion_preview and canonical_art_preview else ("V3 · ПРОБА АНИМАЦИИ · ВРЕМЕННЫЙ АРТ" if motion_preview else "V3 · ПРОТОТИП КОМПОНОВКИ · ВРЕМЕННЫЙ АРТ"), Rect2(815, 14, 445, 28), 14, CARD_SKIN.MUTED)
	var ordered: Array[Button] = []
	for i in CARD_NAMES.size():
		var button := get_node(CARD_NAMES[i]) as Button
		_mount_card(button, i)
		if not button.disabled:
			ordered.append(button)
	for i in ordered.size():
		var button := ordered[i]
		var previous := button.get_path_to(ordered[posmod(i - 1, ordered.size())])
		var next := button.get_path_to(ordered[(i + 1) % ordered.size()])
		button.focus_neighbor_left = previous
		button.focus_neighbor_right = next
		button.focus_neighbor_top = previous
		button.focus_neighbor_bottom = next
		button.focus_previous = previous
		button.focus_next = next
	if resume.disabled:
		start_button.grab_focus()
	else:
		resume.grab_focus()
	# Initial automatic focus must not replace the opening greeting.
	_wizard_focus_index = -1
	_wizard_hover_index = -1
	_refresh_wizard_line()

func _set_menu_status(message: String, warning := false) -> void:
	# Also preserve later error/status updates in the isolated preview.
	var display_message := message.replace("\n", "   ·   ") if motion_preview and canonical_art_preview else message
	super._set_menu_status(display_message, warning)

func _mount_card(button: Button, index: int) -> void:
	CARD_SKIN.blank_button(button)
	# Preserve native Button.text and action signals; draw only the separate
	# card labels, with no duplicate painted text or overlapping click target.
	for style in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_disabled_color", "font_hover_pressed_color"]:
		button.add_theme_color_override(style, Color.TRANSPARENT)
	# Native text remains accessible, but must not inflate the card minimum.
	button.add_theme_font_size_override("font_size", 1)
	button.position = Vector2(168 + index * 248, 451 if motion_preview and canonical_art_preview else 405)
	button.size = CARD_SIZE
	var frame := CARD_SKIN.mount(button, Rect2(Vector2.ZERO, CARD_SIZE), 0.60)
	var picture := TextureRect.new()
	picture.name = "MenuCardIllustration"
	picture.texture = MENU_ART[index] if dedicated_card_art else CARD_ART.get_run_card_texture(ART_IDS[index])
	button.add_child(picture)
	CARD_SKIN.fit_art(picture, Rect2(13, 14, 174, 146) if printed_card_preview else Rect2(13, 14, 174, 128), printed_card_preview)
	var action: TextureRect
	var caption: Label
	if printed_card_preview:
		# One continuous printed face, not a smaller button on top of a card.
		# Dedicated 2x art matches the printed window; legacy art is reversible.
		var rule := ColorRect.new()
		rule.name = "PrintedRule"
		rule.color = Color("927047")
		button.add_child(rule)
		CARD_SKIN.place(rule, Rect2(24, 166, 152, 1))
		caption = CARD_SKIN.label(button, "PrintedTitle", button.text, Rect2(12, 173, 176, 43 if not button.disabled else 29), 19 if index == 2 else 21, CARD_SKIN.GOLD, true)
		caption.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	else:
		action = CARD_SKIN.action(button, Rect2(12, 146, 176, 58), button.text, 20)
		caption = action.get_node("Caption") as Label
		caption.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		caption.size = Vector2(176, 58)
	button.accessibility_description = button.text
	if button.disabled:
		button.accessibility_description += ". Нет доступного сохранения."
		picture.modulate = Color(0.50, 0.50, 0.50)
		CARD_SKIN.label(button, "DisabledReason", "НЕТ СОХРАНЕНИЯ", Rect2(10, 203, 180, 18), 11, CARD_SKIN.DISABLED)
	else:
		CARD_SKIN.bind_physical_feedback(button, [], "mini")
		button.mouse_entered.connect(_wizard_hover_entered.bind(index))
		button.mouse_exited.connect(_wizard_hover_exited.bind(index))
		button.focus_entered.connect(_wizard_focus_entered.bind(index))
		button.focus_exited.connect(_wizard_focus_exited.bind(index))
	if printed_card_preview:
		var refresh := func() -> void:
			var highlighted := (button.has_focus() or button.is_hovered()) and not button.disabled
			CARD_SKIN.shade_frame(frame, 0.87 if button.disabled else (1.06 if highlighted else 1.0), highlighted)
			caption.add_theme_color_override("font_color", CARD_SKIN.DISABLED if button.disabled else CARD_SKIN.GOLD)
		for signal_value: Signal in [button.mouse_entered, button.mouse_exited, button.focus_entered, button.focus_exited, button.button_down, button.button_up]:
			signal_value.connect(refresh)
		refresh.call()
	else:
		CARD_SKIN.bind_action(button, frame, action)

func _wizard_hover_entered(index: int) -> void:
	_wizard_hover_index = index
	_refresh_wizard_line()

func _wizard_hover_exited(index: int) -> void:
	if _wizard_hover_index == index:
		_wizard_hover_index = -1
	_refresh_wizard_line()

func _wizard_focus_entered(index: int) -> void:
	_wizard_focus_index = index
	_refresh_wizard_line()

func _wizard_focus_exited(index: int) -> void:
	if _wizard_focus_index == index:
		_wizard_focus_index = -1
	_refresh_wizard_line()

func _refresh_wizard_line() -> void:
	var dialog := get_node_or_null("SystemDialog")
	if is_instance_valid(dialog) and not dialog.is_queued_for_deletion():
		$Tagline.text = _wizard_greeting
		return
	var index := _wizard_hover_index if _wizard_hover_index >= 0 else _wizard_focus_index
	if index == 1 and start_button.text == "В QA HUB":
		$Tagline.text = "«Вернёмся к испытаниям.»"
	else:
		$Tagline.text = WIZARD_LINES[index] if index >= 0 and index < WIZARD_LINES.size() else _wizard_greeting

func _on_start_button_pressed() -> void:
	super._on_start_button_pressed()
	var dialog := get_node_or_null("SystemDialog") as Control
	if is_instance_valid(dialog):
		# The existing physical card controller raises the focused card.
		# A real modal must be painted above those temporary card layers.
		dialog.z_index = 100
		_refresh_wizard_line()

func _exit_tree() -> void:
	# Keep the isolated singleton profile during actual scene routing so
	# the normal game never picks up a real slot during this preview process.
	# The unique fixture is intentionally isolated; no ordinary save is touched.
	pass
