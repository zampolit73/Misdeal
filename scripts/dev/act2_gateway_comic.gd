extends Control
## F6 cinematic candidate. Optional validated read-only real completion context.
const STORY := preload("res://scripts/dev/act2_gateway_storyboard.gd")
const TABLE := preload("res://assets/pixel/class_select/d281_clean_table_hd.webp")
const BACKDROP := preload("res://assets/pixel/table/act2_roadside/roadside_background.webp")
const MATTE := preload("res://assets/pixel/table/act2_roadside/foreground_matte.svg")
const FOREGROUND_SHADER := preload("res://shaders/act2_roadside_foreground.gdshader")
const WIND_SHADER := preload("res://shaders/act2_roadside_wind.gdshader")
const SIZE := Vector2(1280, 720)
const FULL := Rect2(Vector2.ZERO, SIZE)
const GOLD := Color("ddbe85")
const BONE := Color("e9dfd0")
const EDGE := Color("775b4699")
const DURATIONS := [3.8, 4.5, 4.0, 5.0, 4.7]
const TITLES := ["Последняя карта замка", "След забега", "За южные ворота", "Гарт у мельницы", "Новый расклад"]
const FIXTURES := [
	{"name": "Соло · нейтрально", "roles": ["knight"], "well": ""},
	{"name": "Дуэт · спасение", "roles": ["ranger", "mage"], "well": "rescue_gold"},
	{"name": "Соло · потеря", "roles": ["ranger"], "well": "leave_lost"},
	{"name": "Трое · нейтрально", "roles": ["knight", "ranger", "mage"], "well": ""},
]
const SOURCES := {
	"warden": "res://assets/pixel/battle/arenas/arena_redraw_v2/warden.webp",
	"empty": "res://assets/pixel/battle/arenas/arena_redraw_v2/warden_empty_throne_patch.png",
	"boss": "res://assets/pixel/ui/visual_pass_v6/bone_warden_card.webp",
	"front": "res://assets/pixel/ui/card_ds3_locked/front_frame.webp",
	"back": "res://assets/pixel/ui/card_ds3_locked/card_back.webp",
	"knight": "res://assets/pixel/ui/squad_dossier_d413/knight_thumb.webp",
	"ranger": "res://assets/pixel/ui/squad_dossier_d413/ranger_thumb.webp",
	"mage": "res://assets/pixel/ui/squad_dossier_d413/mage_thumb.webp",
	"well": "res://assets/pixel/card_unification_v1/run/whispering_well_d340_approved_option1.webp",
	"castle": "res://assets/pixel/travel/ruined_castle_road/source.png",
	"road": "res://assets/pixel/intro/act2_gateway/road.webp",
	"gart": "res://assets/pixel/intro/act2_gateway/gart_mill.webp",
}
const ATLAS := "res://assets/pixel/travel/actors_hd/rear_ne.webp.b64"
const ACTOR_ROLES := ["knight", "ranger", "mage"]
const JACK_ATLAS := "res://assets/pixel/travel/actors_hd/side_jack.webp.b64"
const CEL := 288
var textures: Dictionary = {}
var rear_cels: Dictionary = {}
var missing: Array[String] = []
var jack_cel: Texture2D
var completion_review: Dictionary = {}
var player_presentation := false
var frame_index := 0
var fixture_index := 0
var clock := 0.0
var playing := true
var stage: Control
var art: Control
var table_background: TextureRect
var table_foreground: TextureRect
var wind: ShaderMaterial
var curtain: ColorRect
var heading := SystemFont.new()
var title_label: Label
var caption_label: Label
var legend: Label
var caption_panel: Panel
var summary_label: Label

func _ready() -> void:
	heading.font_names = PackedStringArray(["Georgia", "Liberation Serif", "DejaVu Serif"])
	for key: String in SOURCES:
		var path: String = SOURCES[key]
		var img := Image.new()
		var bytes := FileAccess.get_file_as_bytes(path)
		var result := img.load_png_from_buffer(bytes) if path.ends_with(".png") else img.load_webp_from_buffer(bytes)
		if result != OK or img.is_empty():
			missing.append(key)
		else:
			textures[key] = ImageTexture.create_from_image(img)
	_load_rear_cels()
	_load_jack_cel()
	stage = Control.new()
	stage.size = SIZE
	stage.clip_contents = true
	stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(stage)
	art = Control.new()
	art.size = SIZE
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage.add_child(art)
	art.draw.connect(_paint)
	wind = ShaderMaterial.new()
	wind.shader = WIND_SHADER
	wind.set_shader_parameter("backdrop_offset_px", 40.0)
	wind.set_shader_parameter("muted_palette", true)
	wind.set_shader_parameter("motion_strength", 1.0)
	table_background = _layer(BACKDROP, wind)
	var front_mat := ShaderMaterial.new()
	front_mat.shader = FOREGROUND_SHADER
	front_mat.set_shader_parameter("source_matte", MATTE)
	table_foreground = _layer(TABLE, front_mat)
	curtain = ColorRect.new()
	curtain.size = SIZE
	curtain.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage.add_child(curtain)
	var panel := Panel.new()
	caption_panel = panel
	panel.position = Vector2(32, 608)
	panel.size = Vector2(1216, 96)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style := StyleBoxFlat.new()
	style.bg_color = Color("131012e8")
	style.border_color = EDGE
	style.set_border_width_all(1)
	panel.add_theme_stylebox_override("panel", style)
	stage.add_child(panel)
	title_label = _label(Rect2(54, 615, 1172, 28), 19, GOLD)
	caption_label = _label(Rect2(54, 644, 1172, 51), 25, BONE)
	caption_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	summary_label = _label(Rect2(54, 643, 1172, 55), 18, GOLD)
	summary_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	summary_label.hide()
	legend = _label(Rect2(18, 10, 1244, 24), 15, BONE)
	legend.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	legend.add_theme_color_override("font_outline_color", Color("100e0e"))
	legend.add_theme_constant_override("outline_size", 5)
	resized.connect(_fit)
	_fit()
	_refresh()

func _load_rear_cels() -> void:
	var atlas := Image.new()
	var bytes := Marshalls.base64_to_raw(FileAccess.get_file_as_string(ATLAS).strip_edges())
	if atlas.load_webp_from_buffer(bytes) != OK or atlas.get_width() < CEL or atlas.get_height() < CEL * 3:
		missing.append("rear_ne")
		return
	# First original HD rear-ne cel from each of the existing three role rows.
	for row in ACTOR_ROLES.size():
		var crop := atlas.get_region(Rect2i(0, row * CEL, CEL, CEL))
		var used := crop.get_used_rect()
		if used.size == Vector2i.ZERO:
			missing.append(ACTOR_ROLES[row] + "_rear")
		else:
			rear_cels[ACTOR_ROLES[row]] = ImageTexture.create_from_image(crop.get_region(used))

func _load_jack_cel() -> void:
	var atlas := Image.new()
	var bytes := Marshalls.base64_to_raw(FileAccess.get_file_as_string(JACK_ATLAS).strip_edges())
	if atlas.load_webp_from_buffer(bytes) != OK or atlas.get_size() != Vector2i(CEL * 6, CEL * 2):
		missing.append("side_jack")
		return
	var crop := atlas.get_region(Rect2i(0, CEL, CEL, CEL))
	var used := crop.get_used_rect()
	if used.size == Vector2i.ZERO:
		missing.append("jack_walk")
		return
	jack_cel = ImageTexture.create_from_image(crop.get_region(used))

## Only the validated bridge supplies this copy, before the scene enters the tree.
func configure_completion(presentation: Dictionary) -> void:
	completion_review = presentation.duplicate(true)

# Production uses the same validated context and timeline without QA copy.
func enable_player_presentation() -> void:
	player_presentation = true
	_refresh()

func _active_context() -> Dictionary:
	return FIXTURES[fixture_index] if completion_review.is_empty() else completion_review

func shows_jack() -> bool:
	return bool(_active_context().get("jack", false)) and current_roles().has("ranger")

func _layer(tex: Texture2D, mat: ShaderMaterial) -> TextureRect:
	var item := TextureRect.new()
	item.texture = tex
	item.material = mat
	item.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	item.stretch_mode = TextureRect.STRETCH_SCALE
	item.size = SIZE
	item.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage.add_child(item)
	return item

func _label(area: Rect2, font_size: int, tint: Color) -> Label:
	var label := Label.new()
	label.position = area.position
	label.size = area.size
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_override("font", heading)
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", tint)
	stage.add_child(label)
	return label

func _fit() -> void:
	var factor := minf(size.x / SIZE.x, size.y / SIZE.y)
	stage.scale = Vector2.ONE * factor
	stage.position = (size - SIZE * factor) / 2.0

func set_fixture(index: int) -> void:
	if not completion_review.is_empty():
		return
	fixture_index = posmod(index, FIXTURES.size())
	playing = true
	set_frame(0)

func set_frame(index: int) -> void:
	frame_index = clampi(index, 0, DURATIONS.size() - 1)
	# Manual browsing presents the completed reveal, not its opening black fade.
	clock = 0.0 if playing else (2.2 if frame_index == 2 else 0.8)
	_refresh()

func step(delta: int) -> void:
	playing = false
	set_frame(frame_index + delta)

func toggle_play() -> void:
	if not playing and frame_index == 4 and clock >= DURATIONS[4]:
		playing = true
		set_frame(0)
	else:
		playing = not playing
		_refresh()

func _process(delta: float) -> void:
	if not playing:
		return
	clock += delta
	while clock >= DURATIONS[frame_index]:
		if frame_index == 4:
			clock = DURATIONS[4]
			playing = false
			break
		clock -= DURATIONS[frame_index]
		frame_index += 1
	_refresh()

func current_roles() -> Array:
	return _active_context().roles

func confirmed_well() -> bool:
	var fixture: Dictionary = _active_context()
	return (fixture.well in ["rescue", "rescue_blood", "rescue_gold"] and fixture.roles.has("mage")) or (fixture.well == "leave_lost" and not fixture.roles.has("mage"))

func _refresh() -> void:
	var fixture: Dictionary = _active_context()
	var lines := [
		"Страж пал. Последняя карта замка перевёрнута.",
		STORY.recap_text(fixture.roles, fixture.well),
		"По этой дороге ушла моя армия.",
		"«Держи, — сказал Гарт. — Хлеб твой. Не короля».",
		"«Ты помнишь, куда ушёл обоз. А они помнят, что в нём было».",
	]
	title_label.text = "АКТ II   ·   %s   ·   %d/5" % [TITLES[frame_index].to_upper(), frame_index + 1]
	caption_label.text = lines[frame_index]
	var real := not completion_review.is_empty()
	legend.text = "←/→ — кадры · P — пауза · Esc — пропустить" if player_presentation else "%s  |  %s←/→ кадр · P пауза · R заново · H скрыть" % [fixture.name, "" if real else "1–4 исход · "]
	var landing := real and frame_index == 4
	caption_panel.position.y = 560 if landing else 608
	caption_panel.size.y = 144 if landing else 96
	title_label.position.y = 568 if landing else 615
	caption_label.position.y = 597 if landing else 644
	summary_label.visible = landing
	if landing:
		summary_label.text = "%s\n%s" % [fixture.summary, fixture.health]
		if not player_presentation:
			summary_label.text += "  ·  Снимок на выходе из I акта, новая колода ещё не запущена."
	table_background.visible = frame_index == 4
	table_foreground.visible = frame_index == 4
	wind.set_shader_parameter("elapsed", clock)
	var alpha := 0.0
	if playing:
		alpha = 1.0 - smoothstep(0.0, 0.28, clock)
		if frame_index < 4:
			alpha = maxf(alpha, smoothstep(DURATIONS[frame_index] - 0.24, DURATIONS[frame_index], clock))
	curtain.color = Color(0, 0, 0, alpha)
	art.queue_redraw()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		step(1)
	elif event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_1: set_fixture(0)
			KEY_2: set_fixture(1)
			KEY_3: set_fixture(2)
			KEY_4: set_fixture(3)
			KEY_LEFT: step(-1)
			KEY_RIGHT, KEY_SPACE: step(1)
			KEY_P: toggle_play()
			KEY_R:
				playing = true
				set_frame(0)
			KEY_H: legend.visible = not legend.visible
			KEY_ESCAPE:
				playing = false
				set_frame(4)
			_: return
	else:
		return
	get_viewport().set_input_as_handled()

func _picture(key: String, dst: Rect2, tint := Color.WHITE, fit := false) -> void:
	var tex: Texture2D = textures.get(key)
	if tex == null:
		return
	if fit:
		var amount := minf(dst.size.x / tex.get_width(), dst.size.y / tex.get_height())
		var dims := tex.get_size() * amount
		dst = Rect2(dst.position + (dst.size - dims) * 0.5, dims)
	art.draw_texture_rect(tex, dst, false, tint)

func _paint() -> void:
	art.draw_rect(FULL, Color("151113"))
	match frame_index:
		0: _paint_last_card()
		1: _paint_recap()
		2: _paint_road()
		3: _picture("gart", FULL, Color(0.91, 0.94, 0.97))
		4: pass # Exact layered roadside preview, rendered above this canvas.

func _paint_last_card() -> void:
	_picture("warden", FULL)
	var patch: Texture2D = textures.get("empty")
	if patch != null:
		art.draw_texture_rect(patch, Rect2(Vector2(487, 0), patch.get_size()), false)
	var progress := clampf((clock - 1.45) / 0.85, 0.0, 1.0)
	var width := 230.0 * maxf(0.015, absf(cos(progress * PI)))
	var rect := Rect2(1005.0 - width / 2.0, 174, width, 324)
	if progress < 0.5:
		art.draw_rect(rect, Color("120e0e"))
		_picture("boss", Rect2(rect.position + Vector2(width * 0.12, 31), Vector2(width * 0.76, 189)))
		_picture("front", rect)
		if width > 100.0:
			art.draw_string(heading, rect.position + Vector2(0, 252), "XIII", HORIZONTAL_ALIGNMENT_CENTER, width, 24, Color("2c1716"))
	else:
		_picture("back", rect)

func _paint_recap() -> void:
	var roles := current_roles()
	_picture("castle", FULL, Color(0.36, 0.32, 0.32))
	var left := 54.0
	if confirmed_well():
		var well_area := _recap_frame("well", 50.0, 440.0)
		art.draw_rect(well_area, Color("130f11"))
		_picture("well", well_area.grow(-9), Color.WHITE, true)
		art.draw_rect(well_area, EDGE, false, 2)
		left = 506.0
	var available := 1230.0 - left
	var width := minf(440.0, available / roles.size())
	var start := left + (available - width * roles.size()) / 2.0
	for i in roles.size():
		var area := _recap_frame(roles[i], start + i * width + 8, width - 16)
		art.draw_rect(area, Color("100e10"))
		_picture(roles[i], area.grow(-9), Color.WHITE, true)
		art.draw_rect(area, EDGE, false, 2.0)

# Match the source artwork's aspect ratio instead of letterboxing a 4:3
# portrait in a fixed tall rectangle. The original source stays uncropped.
func _recap_frame(key: String, x: float, width: float) -> Rect2:
	var tex: Texture2D = textures.get(key)
	var ratio := float(tex.get_height()) / float(tex.get_width()) if tex != null else 0.75
	var height := (width - 18.0) * ratio + 18.0
	return Rect2(x, 329.0 - height * 0.5, width, height)

func _paint_road() -> void:
	var reveal := smoothstep(0.7, 1.7, clock)
	_picture("castle", FULL)
	_picture("road", FULL, Color(0.91, 0.94, 0.97, reveal))
	if reveal <= 0.0:
		return
	var roles := current_roles()
	# Authorial blocking on the new road only. Original cel pixels retained.
	for i in range(roles.size() - 1, -1, -1):
		var tex: Texture2D = rear_cels.get(roles[i])
		if tex == null:
			continue
		var feet := Vector2(570 + i * 98, 588 - i * 51)
		var height := 152.0 - i * 20.0
		var dims := tex.get_size() * (height / tex.get_height())
		art.draw_set_transform(feet + Vector2(0, -2), 0.0, Vector2(2.2, 0.45))
		art.draw_circle(Vector2.ZERO, 13.0, Color(0.06, 0.04, 0.03, reveal * 0.28))
		art.draw_set_transform(Vector2.ZERO)
		art.draw_texture_rect(tex, Rect2(feet - Vector2(dims.x * 0.5, dims.y), dims), false, Color(0.86, 0.83, 0.80, reveal))

	# Reuse Jack's exact approved HD side walk cel. At the same road depth
	# his withers are roughly half the human stature, not a fourth party hero.
	if shows_jack() and jack_cel != null:
		var ranger_index := current_roles().find("ranger")
		var feet := Vector2(626 + ranger_index * 98, 603 - ranger_index * 51)
		var height := (152.0 - ranger_index * 20.0) * 0.53
		var dims := jack_cel.get_size() * (height / jack_cel.get_height())
		art.draw_texture_rect(jack_cel, Rect2(feet - Vector2(dims.x * 0.5, dims.y), dims), false, Color(0.86, 0.83, 0.80, reveal))
