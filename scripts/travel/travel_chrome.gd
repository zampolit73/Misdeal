extends RefCounted
## Shared Act I and II cinematic captions and skip control.
const TYPE := preload("res://scripts/ui/misdeal_typography.gd")
const UI := preload("res://scripts/ui/misdeal_ui_kit.gd")

# The setting affects only the already settled vignette, never its result.
const SETTINGS := "user://journey.cfg"
const ROUTINE := ["gravedigger_shop", "candle_seller", "borrowed_boots", "ash_rest"]
const QUIET := ["passed", "pass", "leave", "untouched", "leave_lost"]

# Dedicated film captures need every branch in a fresh process. Do not
# overwrite the player's preference to exercise those routes.
static var full_capture := false

static func all_scenes() -> bool:
	if full_capture: return true
	var preferences := ConfigFile.new()
	# Respect explicit opt-outs, including files containing only repeat history.
	if preferences.load(SETTINGS) != OK: return true
	return preferences.get_value("journey", "all", true) == true

static func should_show(id: String, action: String) -> bool:
	if all_scenes(): return true
	if id == "ash_rest" and action not in ["knight", "ranger", "mage"]: return true
	if id in ROUTINE: return false
	return not (action in QUIET and id in ["lost_purse", "curse_forge", "debtor_bones", "act2_carters_in_ditch"])

# Only repeated, non-story outcomes may play faster. Record a full
# viewing, never a skip. Companions, rituals and consequences stay intact.
const REPEATS := {
	"lost_purse":["safe","greedy","all_in"],
	"rattling_bridge":["careful","rush_success","rush_failure","scavenge"],
	"false_weights":["fair","silence"], "unsent_letters":["release","read"],
	"banner_seamstress":["bandages","standard"], "last_signal":["salvage"],
}
static func repeat_key(ctx: Dictionary) -> String:
	var id := str(ctx.get("resolved_card_id", ""))
	var action := str(ctx.get("visual_action", ctx.get("outcome_id", "")))
	if full_capture or action not in REPEATS.get(id, []): return ""
	return id + "_" + action

static func pace(key: String) -> float:
	if key.is_empty() or all_scenes(): return 1.0
	var prefs := ConfigFile.new()
	if prefs.load(SETTINGS) == OK and prefs.get_value("seen", key, false) == true: return 1.35
	return 1.0

static func remember(key: String) -> void:
	if key.is_empty() or full_capture: return
	var prefs := ConfigFile.new()
	var status := prefs.load(SETTINGS)
	if status not in [OK, ERR_FILE_NOT_FOUND] or prefs.has_section_key("seen", key): return
	prefs.set_value("seen", key, true)
	prefs.save(SETTINGS)

static func _set_mode(toggle: Button, value: bool) -> void:
	toggle.set_pressed_no_signal(value)
	toggle.text = "СЦЕНЫ · ВСЕ" if value else "СЦЕНЫ · ВАЖНЫЕ"
	toggle.tooltip_text = "Показывать и короткие бытовые сцены после покупок, отдыха и ремонта." if not value else "Пропускать покупки и ремонт. Знакомые дорожные сцены идут быстрее, сюжетные — целиком."

static func _change_mode(value: bool, toggle: Button) -> void:
	var preferences := ConfigFile.new()
	preferences.load(SETTINGS)
	preferences.set_value("journey", "all", value)
	if preferences.save(SETTINGS) == OK:
		_set_mode(toggle, value)
	else:
		_set_mode(toggle, not value)
		toggle.tooltip_text = "Не удалось сохранить настройку сцен."

# The bridge has a single safe line below the last traveller. On other
# roads the copy can wrap. The Act II result can replace the title mid-shot.
static func set_caption(label: Label, value: String) -> void:
	if label.text == value:
		return
	label.text = value
	if not label.has_meta("road_rows"):
		return
	_fit_lines(label, 20, label.get_meta("road_rows"))


static func _fit_lines(label: Label, point: int, rows: int) -> void:
	var font := label.get_theme_font("font")
	while point > 13:
		var extent := font.get_multiline_string_size(label.text, HORIZONTAL_ALIGNMENT_LEFT, label.size.x - 4, point)
		if extent.y <= rows * ceilf(font.get_height(point)) and extent.y <= label.size.y:
			break
		point -= 1
	label.add_theme_font_size_override("font_size", point)


static func _road_text(composition: Node, narration: String, wizard_line: String, near_bridge: bool) -> Array[Label]:
	var spoken := not wizard_line.is_empty()
	var rows := 1 if near_bridge else (2 if spoken else 3)
	var baseline := 662 if near_bridge else (618 if spoken else 628)
	var height := 28 if near_bridge else (55 if spoken else 78)
	var caption := _text(composition, "", Vector2(110, baseline), Vector2(1060, height), 20)
	caption.add_theme_font_override("font", TYPE.face())
	caption.add_theme_color_override("font_color", Color("f5e8d0"))
	caption.set_meta("road_rows", rows)
	set_caption(caption, narration)
	var wizard := _text(composition, wizard_line, Vector2(96, 691 if near_bridge else 676), Vector2(1088, 28 if near_bridge else 34), TYPE.WIZARD_SIZE)
	wizard.visible = spoken
	if spoken:
		TYPE.style_voice(wizard)
		_fit_lines(wizard, TYPE.WIZARD_SIZE, 1)
	return [caption, wizard]


static func build(composition: Node, scene_title: String, narration: String, wizard_line: String, finish: Callable, near_bridge := false, camp := false) -> Dictionary:
	var gradient := Gradient.new()
	gradient.set_color(0,Color(0.016,0.018,0.025,0))
	gradient.set_color(1,Color(0.016,0.018,0.025,0.88))
	if not camp:
		gradient.add_point(0.54, Color(0.03, 0.019, 0.014, 0.68))
	var texture := GradientTexture2D.new()
	texture.gradient = gradient
	texture.width = 2
	texture.height = 128
	texture.fill_from = Vector2(0,0)
	texture.fill_to = Vector2(0,1)
	var scrim := TextureRect.new()
	scrim.name = "NarrativeGradient"
	scrim.texture = texture
	scrim.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	scrim.position = Vector2(0,584)
	scrim.size = Vector2(1280,136)
	scrim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	composition.add_child(scrim)
	var caption: Label
	var wizard: Label
	if camp:
		# The camp vignettes retain their original subtitle track.
		caption = _text(composition, narration, Vector2(160,622), Vector2(960,52), UI.TYPE_SECTION)
		var serif := SystemFont.new()
		serif.font_names = PackedStringArray(["Georgia","Liberation Serif","DejaVu Serif","Times New Roman"])
		caption.add_theme_font_override("font",serif)
		wizard = _text(composition, wizard_line, Vector2(180,682), Vector2(920,24), UI.TYPE_META)
		wizard.add_theme_color_override("font_color",UI.TEXT_SECONDARY)
	else:
		var lines := _road_text(composition, narration, wizard_line, near_bridge)
		caption = lines[0]
		wizard = lines[1]
		wizard.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	caption.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	wizard.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	# Keep the chapter readable against snow, birches and bright skies.
	var shade := Gradient.new()
	shade.set_color(0, Color("100c09bf"))
	shade.set_color(1, Color("100c0900"))
	var falloff := GradientTexture2D.new()
	falloff.gradient = shade
	falloff.fill_from = Vector2(0,0.17)
	falloff.fill_to = Vector2(0,1)
	var band := TextureRect.new()
	band.name = "ChapterShade"
	band.position = Vector2.ZERO
	band.size = Vector2(1280,108)
	band.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	band.texture = falloff
	band.mouse_filter = Control.MOUSE_FILTER_IGNORE
	composition.add_child(band)
	var title := _text(composition, scene_title,Vector2(52,34),Vector2(778,28),UI.TYPE_BODY)
	title.add_theme_color_override("font_color",UI.TEXT)
	title.add_theme_color_override("font_outline_color",Color(0.018,0.014,0.012,0.96))
	title.add_theme_constant_override("outline_size",4)
	var skip_button := Button.new()
	title.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	var mode := Button.new()
	mode.name = "JourneyPace"
	mode.toggle_mode = true
	mode.position = Vector2(864,30)
	mode.size = Vector2(196,34)
	UI.apply_action_button(mode,UI.AGED_BRONZE,false)
	mode.add_theme_font_size_override("font_size", UI.TYPE_CAPTION)
	composition.add_child(mode)
	_set_mode(mode, all_scenes())
	mode.toggled.connect(_change_mode.bind(mode))
	skip_button.text = "К СТОЛУ · ESC"
	skip_button.position = Vector2(1072,30)
	skip_button.size = Vector2(164,34)
	UI.apply_action_button(skip_button,UI.AGED_BRONZE,false)
	skip_button.modulate.a = 0.78
	skip_button.add_theme_font_size_override("font_size",UI.TYPE_CAPTION)
	composition.add_child(skip_button)
	skip_button.pressed.connect(finish)
	return {"caption": caption, "wizard": wizard, "title": title, "skip": skip_button}

static func _text(composition: Node, value: String, pos: Vector2, dimensions: Vector2, points: int) -> Label:
	var label := Label.new()
	label.text = value
	label.position = pos
	label.size = dimensions
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size",points)
	label.add_theme_color_override("font_color",UI.TEXT)
	label.add_theme_color_override("font_shadow_color",Color(0.01,0.01,0.02,0.95))
	label.add_theme_constant_override("shadow_offset_y",2)
	label.add_theme_constant_override("shadow_outline_size",2)
	composition.add_child(label)
	return label

