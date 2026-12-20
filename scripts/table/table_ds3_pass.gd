extends RefCounted

const UI_MOTION := preload("res://scripts/ui/ui_motion.gd")

# D289: staged Design System 3 pilot for the REAL two-offer cursed table.
# Peripheral UI chrome ONLY. Never mutate cards, their positions, Fate Spread,
# offer state, saved run logic, battlefield controls, or user interactions.
const MENU := preload("res://scripts/ui/system_dialog.gd")
const TYPOGRAPHY := preload("res://scripts/ui/misdeal_typography.gd")
const HUD := preload("res://scripts/ui/hud_visual_v2.gd")
const WAGER_VISUAL := preload("res://scripts/table/wizard_wager_visual.gd")

static func apply(scene: Control, progress_override := "", condition_override := "") -> void:
	for path in ["FateSpreadButton", "Cards/HoldAButton", "Cards/HoldBButton", "WagerOverlay/Root/WagerPanel/AcceptButton", "WagerOverlay/Root/WagerPanel/RefuseButton"]:
		UI_MOTION.bind_button(scene.get_node(path) as Button)
	# The DS2 system and scene nodes run first. This one screen opts in last.
	HUD.apply_table(scene, progress_override, condition_override)

	var spread := scene.get_node("FateSpreadButton") as Button
	spread.text = "Расклад судьбы"
	spread.accessibility_name = "Расклад судьбы, R"
	spread.position.y = 247
	_skin_action(spread, true)
	_add_shortcut(spread)
	for path in ["Cards/HoldAButton", "Cards/HoldBButton"]:
		var hold := scene.get_node(path) as Button
		hold.text = "Удержать"
		_skin_action(hold, false)

	# D290 screenshot QA: the approved painterly Table is a legacy composite
	# containing a STATIC "КОЛОДА 22" inscription. The old mask began at x166,
	# leaving the baked number visible beside the LIVE value (e.g. 22 / 37).
	# Extend the matte only over that baked number, NOT over "КОЛОДА" lettering.
	# Preserve the real DeckCount label, its position and RunState updates.
	var deck_mask := scene.get_node("DeckCountMask") as ColorRect
	deck_mask.position.x = 148.0
	deck_mask.size.x = 70.0
	deck_mask.color = Color(0.035, 0.018, 0.016, 0.985)

	# Scattered tabletop labels are counters, NOT more interactive buttons.
	for counter_path in ["DeckCount", "DiscardCount"]:
		var counter := scene.get_node(counter_path) as Label
		counter.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		counter.add_theme_font_override("font", TYPOGRAPHY.face(true))
		counter.add_theme_color_override("font_color", Color("f6d193"))
		counter.add_theme_font_size_override("font_size", 18)
	var lore_hint := scene.get_node("CardInspectHint") as Label
	if OS.get_environment("MISDEAL_CARDS51") != "0":
		# The table shadow sits at z=1 and can reach the reading prompt.
		lore_hint.z_index = 3
	lore_hint.add_theme_color_override("font_color", Color(0.82, 0.72, 0.61, 0.96))

	# The approved V1 plate owns only the modal presentation.
	WAGER_VISUAL.apply(scene)

# Use the same cut bronze contours as the HUD. Explicit content margins
# keep the texture corners from consuming the short button's text box.
static func _skin_action(button: Button, primary: bool) -> void:
	button.size.y = 37
	button.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	for state in ["normal", "hover", "pressed", "hover_pressed", "disabled"]:
		var plate := MENU.plate_style(MENU.PRIMARY if primary else MENU.SECONDARY)
		plate.set_content_margin_all(0)
		plate.content_margin_left = 7
		plate.content_margin_right = 41 if primary else 7
		match state:
			"hover":
				plate.modulate_color = Color(1.32, 1.24, 1.12)
			"pressed", "hover_pressed":
				plate.modulate_color = Color(0.74, 0.69, 0.65)
			"disabled":
				plate.modulate_color = Color(0.62, 0.62, 0.62)
		button.add_theme_stylebox_override(state, plate)
	var focus := StyleBoxFlat.new()
	focus.draw_center = false
	focus.border_color = Color("ffe1a4")
	focus.set_border_width_all(2)
	focus.set_corner_radius_all(7)
	button.add_theme_stylebox_override("focus", focus)
	button.add_theme_font_override("font", TYPOGRAPHY.face(true))
	button.add_theme_font_size_override("font_size", 19 if primary else 16)
	button.add_theme_color_override("font_color", Color("ffe4ad") if primary else Color("eed6b4"))
	for state in ["font_hover_color", "font_pressed_color", "font_hover_pressed_color", "font_focus_color"]:
		button.add_theme_color_override(state, Color("fff3d6"))
	button.add_theme_color_override("font_disabled_color", Color("c2b198"))


static func _add_shortcut(button: Button) -> void:
	var key := Label.new()
	key.name = "ShortcutKey"
	key.text = "R"
	key.mouse_filter = Control.MOUSE_FILTER_IGNORE
	key.position = Vector2(button.size.x - 57, 7)
	key.size = Vector2(25, 23)
	key.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	key.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	key.add_theme_font_override("font", TYPOGRAPHY.face(true))
	key.add_theme_font_size_override("font_size", 15)
	key.add_theme_color_override("font_color", Color("f8d899"))
	var rim := StyleBoxFlat.new()
	rim.bg_color = Color("1a0e0c")
	rim.border_color = Color("b18351")
	rim.set_border_width_all(1)
	rim.set_corner_radius_all(3)
	key.add_theme_stylebox_override("normal", rim)
	button.add_child(key)
