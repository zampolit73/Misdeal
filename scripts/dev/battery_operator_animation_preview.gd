extends "res://scripts/dev/armory_plate_animation_preview.gd"
## Selected A role galleries. No live role registration.
@export var sentry_variant := false
const VALIDATED_ATLASES := preload("res://assets/pixel/units/qa_combat_diversity_battery/validated_atlas_receipts.json")
const OPERATOR_ATLAS := "res://assets/pixel/units/qa_combat_diversity_battery/operator_a.webp.b64"
const OPERATOR_ROLE := "qa_battery_operator_a"
const OPERATOR_SCALE := 1.25 * 1.005
const SENTRY_ATLAS := "res://assets/pixel/units/qa_combat_diversity_battery/sentry_a.webp.b64"
const SENTRY_ROLE := "qa_battery_sentry_a"
const SENTRY_SCALE := 1.25 * 1.081
const BATTERY_BACKDROP := preload("res://assets/pixel/battle/arenas/qa_combat_diversity_battery/b.webp")

# These two authored packs are immutable after construction. Do not cache
# a failed validation; repeat the strict check if an asset could not load.
static var _operator_pack: SpriteFrames
static var _sentry_pack: SpriteFrames

static func load_operator_candidate() -> SpriteFrames:
	if _operator_pack == null:
		_operator_pack = _load_strict_candidate(OPERATOR_ATLAS,VALIDATED_ATLASES.data.operator)
	return _operator_pack

static func load_sentry_candidate() -> SpriteFrames:
	if _sentry_pack == null:
		_sentry_pack = _load_strict_candidate(SENTRY_ATLAS,VALIDATED_ATLASES.data.sentry)
	return _sentry_pack

func _ready() -> void:
	frames = load_sentry_candidate() if sentry_variant else load_operator_candidate()
	var role_scale := SENTRY_SCALE if sentry_variant else OPERATOR_SCALE
	if frames == null:
		_label("QA FAIL · Атлас часового недоступен" if sentry_variant else "QA FAIL · Атлас расчётчика недоступен", Vector2(40,40), Vector2(1200,60), 24)
		push_error(_atlas_prefix() + "_ATLAS_FAIL")
		return
	var background := TextureRect.new()
	background.texture = BATTERY_BACKDROP
	background.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	background.stretch_mode = TextureRect.STRETCH_SCALE
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(background)
	var veil := ColorRect.new()
	veil.color = Color(0.035,0.03,0.025,0.65)
	veil.position = Vector2(36,20)
	veil.size = Vector2(1208,680)
	veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(veil)
	_label("ЧАСОВОЙ · A · 25 КАДРОВ" if sentry_variant else "РАСЧЁТЧИК · A · 25 КАДРОВ", Vector2(45,20), Vector2(1190,36), 28)
	_label("Вариант A выбран · удар мечом · арена B · QA" if sentry_variant else "Вариант A выбран · обычный выстрел · арена B · QA", Vector2(45,56), Vector2(1190,20), 16)
	for side in range(2):
		var flipped := side == 0
		var x := 345.0 if flipped else 935.0
		var native_x := 550.0 if flipped else 730.0
		_add_actor(Vector2(x,LARGE_GROUND), role_scale * 3.0, flipped)
		_add_actor(Vector2(native_x,SMALL_GROUND), role_scale, flipped)
		_label("← ВЛЕВО · ×3" if flipped else "ВПРАВО · ×3 →", Vector2(x-80,LARGE_GROUND+4.0), Vector2(160,25), 15)
		_label("← ×1" if flipped else "×1 →", Vector2(native_x-70,SMALL_GROUND+1.0), Vector2(140,21), 13)
	caption = _label("", Vector2(45,597), Vector2(1190,22), 15)
	for i in range(STATES.size()):
		_button(_state_label(i), Vector2(54+i*236,620), Vector2(220,37)).pressed.connect(play_state.bind(i))
	_button("◀ Кадр", Vector2(54,665), Vector2(210,34)).pressed.connect(step_frame.bind(-1))
	_button("Пауза / play", Vector2(278,665), Vector2(210,34)).pressed.connect(toggle_pause)
	_button("Кадр ▶", Vector2(502,665), Vector2(210,34)).pressed.connect(step_frame.bind(1))
	play_state(1)
	print(_atlas_prefix() + "_ATLAS_READY: 25 authored cells / 5 clear / both facings / native and 3x")

func candidate_role() -> String:
	return SENTRY_ROLE if sentry_variant else OPERATOR_ROLE

func _atlas_prefix() -> String:
	return "BATTERY_SENTRY" if sentry_variant else "BATTERY_OPERATOR"

func _state_label(index: int) -> String:
	return ("Удар мечом" if sentry_variant else "Выстрел арбалета") if index == 2 else LABELS[index]
