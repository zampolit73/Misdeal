extends Control
## F6-only editorial storyboard, not a run transition. No RunState dependency.
## Every picture is a directly referenced project asset. New landscape/Gart
## panels are crops of the already accepted concept, NOT production art.

const SIZE := Vector2(1280, 720)
const INK := Color("171315")
const BONE := Color("e5dbc4")
const GOLD := Color("e8cb95")
const EDGE := Color("7d6246")
const DURATIONS := [3.8, 4.5, 4.0, 5.0, 4.7] # 22.0 s
const TITLES := ["Последняя карта замка", "След забега", "Та самая дорога", "Гарт у мельницы", "Новый расклад"]
const SOURCES := {
	"warden": "res://assets/pixel/battle/arenas/arena_redraw_v2/warden.webp",
	"empty": "res://assets/pixel/battle/arenas/arena_redraw_v2/warden_empty_throne_patch.png",
	"knight": "res://assets/pixel/ui/squad_dossier_d413/knight_thumb.webp",
	"ranger": "res://assets/pixel/ui/squad_dossier_d413/ranger_thumb.webp",
	"mage": "res://assets/pixel/ui/squad_dossier_d413/mage_thumb.webp",
	"well": "res://assets/pixel/card_unification_v1/run/whispering_well_d340_approved_option1.webp",
	"bridge": "res://assets/pixel/card_unification_v1/run/rattling_bridge_d346_approved_continuous_castle.webp",
	"concept": "res://docs/act2_southern_road/concept.webp",
	"table": "res://assets/pixel/class_select/d281_clean_table_hd.webp",
	"fate": "res://assets/pixel/table/fate_spread/fate_spread_exact.webp",
}
const ROLE_NAMES := {"knight": "Рыцарь", "ranger": "Следопыт", "mage": "Маг"}
# Explicit synthetic review inputs. They do not create or load a save.
const FIXTURES := [
	{"name": "СОЛО · нейтральный исход", "roles": ["knight"], "well": ""},
	{"name": "ДУЭТ · спасённый Маг", "roles": ["ranger", "mage"], "well": "rescue_gold"},
	{"name": "СОЛО · Маг оставлен", "roles": ["ranger"], "well": "leave_lost"},
]

var textures: Dictionary = {}
var missing: Array[String] = []
var frame_index := 0
var fixture_index := 0
var clock := 0.0
var playing := true
var show_fate := false
var viewport_root: Control
var canvas: Control
var title_label: Label
var caption_label: Label
var note_label: Label
var scenario_label: Label
var step_label: Label
var play_button: Button
var heading := SystemFont.new()

func _ready() -> void:
	heading.font_names = PackedStringArray(["Georgia", "Liberation Serif", "DejaVu Serif"])
	for key: String in SOURCES:
		var path: String = SOURCES[key]
		var img := Image.new()
		var data := FileAccess.get_file_as_bytes(path)
		var result := img.load_png_from_buffer(data) if path.ends_with(".png") else img.load_webp_from_buffer(data)
		if result != OK or img.is_empty():
			missing.append(key)
		else:
			textures[key] = ImageTexture.create_from_image(img)
	viewport_root = Control.new()
	viewport_root.size = SIZE
	add_child(viewport_root)
	canvas = Control.new()
	canvas.size = SIZE
	canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	viewport_root.add_child(canvas)
	canvas.draw.connect(_paint)
	title_label = _label(Rect2(40, 18, 800, 42), 26, GOLD)
	scenario_label = _label(Rect2(800, 22, 440, 34), 16, BONE)
	scenario_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	caption_label = _label(Rect2(52, 565, 1176, 60), 25, BONE)
	caption_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	caption_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note_label = _label(Rect2(48, 632, 1184, 25), 15, GOLD)
	note_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	step_label = _label(Rect2(512, 672, 256, 32), 19, GOLD)
	step_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_button("← КАДР", Rect2(32, 668, 134, 38), func(): _step(-1))
	_button("КАДР →", Rect2(172, 668, 134, 38), func(): _step(1))
	play_button = _button("ПАУЗА", Rect2(312, 668, 132, 38), _toggle_play)
	_button("ИСХОД", Rect2(834, 668, 136, 38), func(): set_fixture((fixture_index + 1) % FIXTURES.size()))
	_button("СТОЛ / РАСКЛАД", Rect2(976, 668, 272, 38), _toggle_fate)
	resized.connect(_fit)
	_fit()
	_refresh()

func _fit() -> void:
	var scale_factor := minf(size.x / SIZE.x, size.y / SIZE.y)
	viewport_root.scale = Vector2.ONE * scale_factor
	viewport_root.position = (size - SIZE * scale_factor) * 0.5

func _label(area: Rect2, font_size: int, tint: Color) -> Label:
	var item := Label.new()
	item.position = area.position
	item.size = area.size
	item.mouse_filter = Control.MOUSE_FILTER_IGNORE
	item.add_theme_font_override("font", heading)
	item.add_theme_font_size_override("font_size", font_size)
	item.add_theme_color_override("font_color", tint)
	viewport_root.add_child(item)
	return item

func _button(copy: String, area: Rect2, action: Callable) -> Button:
	var b := Button.new()
	b.text = copy
	b.position = area.position
	b.size = area.size
	b.add_theme_font_override("font", heading)
	b.add_theme_font_size_override("font_size", 16)
	b.add_theme_color_override("font_color", GOLD)
	for state in ["normal", "hover", "pressed", "focus"]:
		var style := StyleBoxFlat.new()
		style.bg_color = Color("352728") if state != "normal" else Color("221c1c")
		style.border_color = GOLD if state == "focus" else EDGE
		style.set_border_width_all(1)
		style.set_corner_radius_all(3)
		b.add_theme_stylebox_override(state, style)
	b.pressed.connect(action)
	viewport_root.add_child(b)
	return b

static func recap_text(roles: Array, well: String) -> String:
	if well in ["rescue", "rescue_blood", "rescue_gold"] and roles.has("mage"):
		return "Ты вытащил Мага из колодца. Теперь он идёт рядом."
	if well == "leave_lost" and not roles.has("mage"):
		return "Ты оставил Мага в колодце. Дальше — без него."
	return "Из замка вышли только те, кто дошёл до последней карты."

func set_fixture(index: int) -> void:
	fixture_index = posmod(index, FIXTURES.size())
	clock = 0.0
	_refresh()

func set_frame(index: int) -> void:
	frame_index = clampi(index, 0, TITLES.size() - 1)
	clock = 0.0
	_refresh()

func _step(delta: int) -> void:
	playing = false
	set_frame(frame_index + delta)

func _toggle_play() -> void:
	playing = not playing
	if playing and frame_index == 4 and clock >= DURATIONS[4]:
		set_frame(0)
	_refresh()

func _toggle_fate() -> void:
	playing = false
	show_fate = not show_fate
	set_frame(4)

func _process(delta: float) -> void:
	if not playing:
		return
	clock += delta
	if clock >= DURATIONS[frame_index]:
		if frame_index == TITLES.size() - 1:
			playing = false
			_refresh()
		else:
			set_frame(frame_index + 1)

func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	match event.keycode:
		KEY_LEFT: _step(-1)
		KEY_RIGHT: _step(1)
		KEY_1: set_fixture(0)
		KEY_2: set_fixture(1)
		KEY_3: set_fixture(2)
		KEY_SPACE, KEY_P: _toggle_play()
		KEY_R:
			playing = true
			show_fate = false
			set_frame(0)
		KEY_F: _toggle_fate()
		KEY_ESCAPE:
			playing = false
			set_frame(4)
		_: return
	get_viewport().set_input_as_handled()

func _refresh() -> void:
	var fixture: Dictionary = FIXTURES[fixture_index]
	title_label.text = "АКТ II · " + TITLES[frame_index].to_upper()
	scenario_label.text = fixture.name
	step_label.text = "%d / 5  ·  F6" % (frame_index + 1)
	play_button.text = "ПАУЗА" if playing else "ИГРАТЬ"
	var lines := [
		"Страж пал. Последняя карта замка перевёрнута.",
		recap_text(fixture.roles, fixture.well),
		"По этой дороге ушла моя армия.",
		"«Держи, — сказал Гарт. — Хлеб твой. Не короля».",
		"«Ты помнишь, куда ушёл обоз. А они помнят, что в нём было».",
	]
	var notes := [
		"Оригинальная арена XIII + утверждённый слой пустого трона. Без новой отрисовки.",
		"Оригинальные портреты D413; место события показано только при подтверждённом исходе (QA-вариант).",
		"Слева: оригинальный замок. Справа: поля из утверждённого концепта. Черновой монтаж.",
		"Фрагмент утверждённого концепта Гарта. Новый полноценный кадр ещё не создан.",
		"Оригинальный %s; новое окружение будет отдельным слоем. Не финальный стол II." % ("Расклад" if show_fate else "Волшебник и стол"),
	]
	caption_label.text = lines[frame_index]
	note_label.text = notes[frame_index]
	canvas.queue_redraw()

func _rect(area: Rect2, color: Color) -> void:
	canvas.draw_rect(area, color)

func _picture(key: String, dst: Rect2, region := Rect2()) -> void:
	var tex: Texture2D = textures.get(key)
	_rect(dst, Color("100e0f"))
	if tex == null:
		canvas.draw_rect(dst, Color("a45b52"), false, 2)
		return
	if region.size == Vector2.ZERO:
		region = Rect2(Vector2.ZERO, tex.get_size())
	var ratio := minf(dst.size.x / region.size.x, dst.size.y / region.size.y)
	var fitted := region.size * ratio
	var centered := Rect2(dst.position + (dst.size - fitted) * 0.5, fitted)
	canvas.draw_texture_rect_region(tex, centered, region)
	canvas.draw_rect(dst, EDGE, false, 1.0)

func _paint() -> void:
	_rect(Rect2(Vector2.ZERO, SIZE), INK)
	var large := Rect2(34, 70, 1212, 478)
	var fixture: Dictionary = FIXTURES[fixture_index]
	match frame_index:
		0:
			# Source-registered position from production AuthoredBackdrop.
			var dest := Rect2(215, 70, 850, 478.125)
			_picture("warden", dest)
			var factor := dest.size.x / 1280.0
			var patch: Texture2D = textures.get("empty")
			if patch != null:
				canvas.draw_texture_rect(patch, Rect2(dest.position + Vector2(487, 0) * factor, patch.get_size() * factor), false)
		1:
			var roles: Array = fixture.roles
			var has_memory: bool = fixture.well in ["rescue_blood", "rescue_gold", "leave_lost"]
			var width := 330.0
			var start := 640.0 - width * roles.size() * 0.5
			if has_memory:
				_picture("well", Rect2(45, 110, 445, 375))
				width = minf(330, 700.0 / roles.size())
				start = 515.0 + (700.0 - width * roles.size()) * 0.5
			for i in roles.size():
				var role: String = roles[i]
				var area := Rect2(start + i * width + 8, 100, width - 16, 390)
				_picture(role, area)
				canvas.draw_string(heading, area.position + Vector2(14, 375), ROLE_NAMES[role], HORIZONTAL_ALIGNMENT_LEFT, area.size.x - 28, 23, GOLD)
		2:
			_picture("bridge", Rect2(34, 70, 590, 478))
			# Approved new fields only; crop excludes concept party and old castle.
			_picture("concept", Rect2(642, 70, 604, 478), Rect2(252, 0, 335, 216))
		3:
			# Crop excludes concept's baked adventurer trio. Actual party is not redrawn.
			_picture("concept", large, Rect2(403, 176, 430, 292))
		4:
			_picture("fate" if show_fate else "table", large)
	canvas.draw_rect(Rect2(34, 557, 1212, 98), Color("211c19"), true)
	canvas.draw_rect(Rect2(34, 557, 1212, 98), EDGE, false, 1.0)
