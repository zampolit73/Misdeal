extends "res://scripts/dev/kennels_hound_animation_preview.gd"
## Owner-selected B design. Wider QA-only cel contract for the complete poleaxe;
## no registration in the shared production atlas library.
const PLATE_ATLAS := "res://assets/pixel/units/qa_combat_diversity_armory/plate_b.webp.b64"
const PLATE_ROLE := "qa_armory_plate_b"
const PLATE_BACKDROP := preload("res://assets/pixel/battle/arenas/arena_redraw_v2/iron_wall.webp")
const CELL := Vector2i(160, 104)
const SOLE_Y := 100
const PLATE_SCALE := 1.25 * 1.08 * 1.043
const FPS := [2.7, 7.0, 16.0, 12.0, 10.0]
const LARGE_GROUND := 449.0
const SMALL_GROUND := 576.0

static func load_plate_candidate() -> SpriteFrames:
	if not FileAccess.file_exists(PLATE_ATLAS):
		return null
	var image := Image.new()
	var raw := Marshalls.base64_to_raw(FileAccess.get_file_as_string(PLATE_ATLAS).strip_edges())
	if raw.is_empty() or image.load_webp_from_buffer(raw) != OK or image.get_size() != CELL * Vector2i(6, 5):
		return null
	image.convert(Image.FORMAT_RGBA8)
	var texture := ImageTexture.create_from_image(image)
	var result := SpriteFrames.new()
	result.remove_animation("default")
	var fingerprints: Dictionary = {}
	for row in range(STATES.size()):
		var state: String = STATES[row]
		result.add_animation(state)
		result.set_animation_speed(state, FPS[row])
		result.set_animation_loop(state, row < 2)
		for col in range(6):
			var region := Rect2i(Vector2i(col, row) * CELL, CELL)
			var cel := image.get_region(region)
			var bounds := cel.get_used_rect()
			if col >= COUNTS[row]:
				if bounds.has_area():
					return null
				continue
			if not bounds.has_area() or bounds.position.x < 2 or bounds.position.y < 2 or bounds.end.x > CELL.x - 2 or bounds.end.y != SOLE_Y + 1:
				return null
			var hashing := HashingContext.new()
			hashing.start(HashingContext.HASH_SHA256)
			hashing.update(cel.get_data())
			var fingerprint := hashing.finish().hex_encode()
			if fingerprints.has(fingerprint):
				return null
			fingerprints[fingerprint] = true
			var tile := AtlasTexture.new()
			tile.atlas = texture
			tile.region = Rect2(region)
			tile.filter_clip = true
			result.add_frame(state, tile)
	return result if fingerprints.size() == 25 else null

func _ready() -> void:
	frames = load_plate_candidate()
	if frames == null:
		_label("QA FAIL · Атлас доспехов недоступен", Vector2(40,40), Vector2(1200,60), 24)
		push_error("ARMORY_PLATE_ATLAS_FAIL")
		return
	var background := TextureRect.new()
	background.texture = PLATE_BACKDROP
	background.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	background.stretch_mode = TextureRect.STRETCH_SCALE
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(background)
	var veil := ColorRect.new()
	veil.color = Color(0.035, 0.03, 0.025, 0.75)
	veil.position = Vector2(36, 20)
	veil.size = Vector2(1208, 680)
	veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(veil)
	_label("ПУСТЫЕ ДОСПЕХИ · B · 25 КАДРОВ", Vector2(45,20), Vector2(1190,36), 28)
	_label("Вариант B выбран · новая анимация QA · временный фон Оружейной", Vector2(45,56), Vector2(1190,20), 16)
	# Ground lines are fixed at both scales. The enlarged pair is separated
	# horizontally; use the outer-facing layout to keep long poleaxes apart.
	for side in range(2):
		var flipped := side == 0
		var x := 345.0 if flipped else 935.0
		var native_x := 550.0 if flipped else 730.0
		_add_actor(Vector2(x,LARGE_GROUND), PLATE_SCALE * 3.0, flipped)
		_add_actor(Vector2(native_x,SMALL_GROUND), PLATE_SCALE, flipped)
		_label("← ВЛЕВО · ×3" if flipped else "ВПРАВО · ×3 →", Vector2(x-80,453), Vector2(160,25), 15)
		_label("← ×1" if flipped else "×1 →", Vector2(native_x-70,577), Vector2(140,21), 13)
	caption = _label("", Vector2(45,597), Vector2(1190,22), 15)
	for i in range(STATES.size()):
		_button(_state_label(i), Vector2(54+i*236,620), Vector2(220,37)).pressed.connect(play_state.bind(i))
	_button("◀ Кадр", Vector2(54,665), Vector2(210,34)).pressed.connect(step_frame.bind(-1))
	_button("Пауза / play", Vector2(278,665), Vector2(210,34)).pressed.connect(toggle_pause)
	_button("Кадр ▶", Vector2(502,665), Vector2(210,34)).pressed.connect(step_frame.bind(1))
	play_state(1)
	print("ARMORY_PLATE_ATLAS_READY: 25 authored cells / 5 clear / both facings / native and 3x")

func _add_actor(ground: Vector2, magnification: float, flipped: bool) -> void:
	var actor := AnimatedSprite2D.new()
	actor.sprite_frames = frames
	actor.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	actor.position = ground - Vector2(0, (SOLE_Y + 0.5 - CELL.y / 2.0) * magnification)
	actor.scale = Vector2.ONE * magnification
	actor.flip_h = flipped
	add_child(actor)
	sprites.append(actor)

func _state_label(index: int) -> String:
	return "Замах секирой" if index == 2 else LABELS[index]
