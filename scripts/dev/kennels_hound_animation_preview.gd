extends Control
## D238 isolated review. No production animation role, unit data, or combat state changes.
const LIBRARY := preload("res://scripts/battle/unit_animation_library.gd")
const ATLAS := "res://assets/pixel/units/qa_combat_diversity_kennels/hound_b.webp.b64"
const BACKDROP := preload("res://assets/pixel/battle/arenas/qa_combat_diversity_kennels/b.webp")
const ROLE := "qa_kennels_hound_b"
const HANDLER_ATLAS := "res://assets/pixel/units/qa_combat_diversity_kennels/handler_b.webp.b64"
const HANDLER_ROLE := "qa_kennels_handler_b"
@export var handler_variant := false
const STATES := ["idle", "walk", "attack", "hit", "death"]
const COUNTS := [4, 6, 6, 3, 6]
const LABELS := ["Ожидание", "Ходьба", "Укус", "Получение удара", "Смерть"]
# Exact current stand-in art display multiplier, not a mechanical body size.
const NATIVE_SCALE := 1.25 * 0.84 * 1.049
const HANDLER_NATIVE_SCALE := 1.25 * 1.0 * 1.259
var sprites: Array[AnimatedSprite2D] = []
var frames: SpriteFrames
var state_index := 1
var paused := false
var caption: Label

static func load_candidate(for_handler: bool = false) -> SpriteFrames:
	var path := HANDLER_ATLAS if for_handler else ATLAS
	if not FileAccess.file_exists(path):
		return null
	var image := Image.new()
	var raw := Marshalls.base64_to_raw(FileAccess.get_file_as_string(path).strip_edges())
	if raw.is_empty() or image.load_webp_from_buffer(raw) != OK or image.get_size() != Vector2i(576, 480):
		return null
	image.convert(Image.FORMAT_RGBA8)
	if not LIBRARY._all_authored_deck_frames_visible(image) or not LIBRARY._all_authored_deck_frames_distinct(image) or not LIBRARY._all_authored_deck_frames_padded(image) or not LIBRARY._unused_deck_cells_clear(image):
		return null
	# Reuse exact shared clip/tile contract without publishing a new role to
	# the production cache or modifying the existing enemy's frame identity.
	return LIBRARY._create_frames(HANDLER_ROLE if for_handler else ROLE, ImageTexture.create_from_image(image), false, false, false)

func _ready() -> void:
	frames = load_candidate(handler_variant)
	if frames == null:
		_label("QA FAIL · Атлас кандидата недоступен", Vector2(40,40), Vector2(1200,60), 24)
		push_error("KENNELS_HOUND_ATLAS_FAIL")
		return
	var background := TextureRect.new()
	background.texture = BACKDROP
	background.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	background.stretch_mode = TextureRect.STRETCH_SCALE
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(background)
	var veil := ColorRect.new()
	veil.color = Color(0.035,0.03,0.025,0.7)
	veil.position = Vector2(36,20)
	veil.size = Vector2(1208,680)
	veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(veil)
	_label("КОСТЯНОЙ ПСАРЬ · B · 25 КАДРОВ" if handler_variant else "КОСТЯНАЯ ГОНЧАЯ · B · 25 КАДРОВ", Vector2(45,32), Vector2(1190,49), 28)
	_label("КАНДИДАТ QA · двор B — не выбран · обе стороны одновременно", Vector2(45,79), Vector2(1190,35), 16)
	if handler_variant:
		_label("×3 · хват дубинки, цепь и шаг", Vector2(40,115), Vector2(790,32), 18)
		_label("×1 · боевой масштаб", Vector2(862,115), Vector2(366,32), 16)
		for side in range(2):
			var x := 224.0 if side == 0 else 634.0
			var native_x := 950.0 if side == 0 else 1134.0
			_add_actor(Vector2(x,531), HANDLER_NATIVE_SCALE * 3.0, side == 1)
			_add_actor(Vector2(native_x,531), HANDLER_NATIVE_SCALE, side == 1)
			_label("ВПРАВО →" if side == 0 else "← ВЛЕВО", Vector2(x-90,535), Vector2(180,27), 14)
			_label("→" if side == 0 else "←", Vector2(native_x-40,535), Vector2(80,27), 14)
	else:
		_label("×3 · проверка лап, пасти и силуэта", Vector2(45,115), Vector2(1190,30), 18)
		# Sprite y offsets put every authored sole on the exact same comparison line.
		for side in range(2):
			var x := 330.0 if side == 0 else 950.0
			_add_actor(Vector2(x,410), NATIVE_SCALE * 3.0, side == 1)
			_add_actor(Vector2(x,558), NATIVE_SCALE, side == 1)
			_label("ВПРАВО →" if side == 0 else "← ВЛЕВО", Vector2(x-130,422), Vector2(260,28), 14)
		_label("×1 · фактический коэффициент боевого спрайта", Vector2(45,453), Vector2(1190,30), 16)
	caption = _label("", Vector2(45,569), Vector2(1190,27), 15)
	for i in range(STATES.size()):
		_button(_state_label(i), Vector2(54+i*236,602), Vector2(220,40)).pressed.connect(play_state.bind(i))
	_button("◀ Кадр", Vector2(295,650), Vector2(210,34)).pressed.connect(step_frame.bind(-1))
	_button("Пауза / play", Vector2(535,650), Vector2(210,34)).pressed.connect(toggle_pause)
	_button("Кадр ▶", Vector2(775,650), Vector2(210,34)).pressed.connect(step_frame.bind(1))
	play_state(1)
	print("KENNELS_HANDLER_ATLAS_READY: 25 authored cells / 5 clear / both facings / native and 3x" if handler_variant else "KENNELS_HOUND_ATLAS_READY: 25 authored cells / 5 clear / both facings / native and 3x")

func _add_actor(ground: Vector2, magnification: float, flipped: bool) -> void:
	var actor := AnimatedSprite2D.new()
	actor.sprite_frames = frames
	actor.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	actor.position = ground - Vector2(0, (92.5-48.0)*magnification)
	actor.scale = Vector2.ONE * magnification
	actor.flip_h = flipped
	add_child(actor)
	sprites.append(actor)

func _label(title: String, pos: Vector2, dimensions: Vector2, font_size: int) -> Label:
	var label := Label.new()
	label.text = title
	label.position = pos
	label.size = dimensions
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_color_override("font_color", Color(0.93,0.82,0.66))
	label.add_theme_font_size_override("font_size",font_size)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(label)
	return label

func _button(title: String, pos: Vector2, dimensions: Vector2) -> Button:
	var button := Button.new()
	button.text = title
	button.position = pos
	button.size = dimensions
	add_child(button)
	return button

func play_state(index: int) -> void:
	assert(index >= 0 and index < STATES.size())
	state_index = index
	paused = false
	for actor in sprites:
		actor.stop()
		actor.play(STATES[index])
	_update_caption()

func toggle_pause() -> void:
	paused = not paused
	for actor in sprites:
		if paused:
			actor.pause()
		else:
			actor.play(STATES[state_index])
	_update_caption()

func step_frame(delta: int) -> void:
	paused = true
	var next := posmod(sprites[0].frame + delta, COUNTS[state_index])
	for actor in sprites:
		actor.pause()
		actor.set_frame_and_progress(next,0.0)
	_update_caption()

func _state_label(index: int) -> String:
	return "Удар дубинкой" if handler_variant and index == 2 else LABELS[index]

func _update_caption() -> void:
	caption.text = "%s · %d/%d · %s · F9 повтор / F10 хаб" % [_state_label(state_index), sprites[0].frame+1, COUNTS[state_index], "Пауза" if paused else "Проигрывание"]

func _process(_delta: float) -> void:
	if is_instance_valid(caption):
		_update_caption()
