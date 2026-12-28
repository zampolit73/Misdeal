extends Control
## A read-only timeline. Controls stay live while the hero walks.
const ANIM := preload("res://scripts/battle/unit_animation_library.gd")
const SKIN := preload("res://scripts/class_select/class_select_card_skin.gd")
const FX := preload("res://assets/pixel/ui/chronicle_path/effects.webp")
const CARDS := ["—", "I", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX", "X", "XI", "XII", "XIII"]
const POINTS := [
	Vector2(135, 302), Vector2(203, 253), Vector2(302, 229), Vector2(386, 254),
	Vector2(440, 296), Vector2(522, 319), Vector2(611, 292), Vector2(694, 281),
	Vector2(784, 314), Vector2(873, 290), Vector2(957, 262), Vector2(1047, 261), Vector2(1142, 214)
]
const STEP := 0.42
const PAUSE := 0.23
const FOOT := Vector2(0, -27)
const AMBER := Color("ffb04a")
const BLOOD := Color("ff5233")
const IVORY := Color("ffe4b5")
enum Result { PENDING, WON, LOST }

var _frames: SpriteFrames
var _party: Array[SpriteFrames] = []
var _stop := -1
var _result := Result.PENDING
var _elapsed := 0.0
var _arrival := 0.0
var _clock := 0.0
var _delta := 0.0
var _font: Font = SKIN.heading_font()


func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	visibility_changed.connect(func() -> void: set_process(is_visible_in_tree()))
	set_process(is_visible_in_tree())


func present(record: Dictionary) -> void:
	_elapsed = 0.0
	_party.clear()
	_stop = -1
	queue_redraw()
	if record.is_empty():
		return
	for role in record.party.slice(0, 3):
		_party.append(ANIM.get_frames(role))
	if int(record.card) == 0:
		return
	_stop = clampi(int(record.card) - 1, 0, POINTS.size() - 1)
	_arrival = _time_at(_stop)
	_result = Result.LOST
	if record.has("road_summary") and not record.act2.finished:
		_result = Result.PENDING
	elif record.won:
		_result = Result.WON if _stop == 12 else Result.PENDING
	_frames = ANIM.get_frames(record.role)


func finish() -> void:
	_elapsed = _arrival + 1.0
	queue_redraw()


func _time_at(index: int) -> float:
	return 0.3 + index * STEP + (PAUSE if index > 2 else 0.0) + (PAUSE if index > 6 else 0.0)


func _process(delta: float) -> void:
	_delta += delta
	if _delta < 1.0 / 30.0:
		return
	_clock += _delta
	if _stop >= 0:
		var old := _elapsed
		_elapsed += _delta
		if old < _arrival and _elapsed >= _arrival and _result != Result.PENDING:
			SoundDirector.play_feedback("coins" if _result == Result.WON else "armor-fall", 0.86)
	_delta = 0.0
	queue_redraw()


func _tile(index: int, at: Vector2, extent: Vector2, tint := Color.WHITE) -> void:
	var source := Vector2(index % 4, floori(index / 4.0)) * 128.0
	draw_texture_rect_region(FX, Rect2(at - extent * 0.5, extent), Rect2(source, Vector2(128, 128)), tint)


func _air() -> void:
	for wick in [Vector2(48, 230), Vector2(1232, 245)]:
		var t: float = _clock + wick.x
		var pulse := sin(t * 9.4) * 0.12 + sin(t * 16.1) * 0.09 + sin(t * 4.2) * 0.16
		var tip: Vector2 = wick + Vector2(sin(5.1 * t) * 1.9, -13.0 - 6.0 * pulse)
		_tile(0, tip, Vector2.ONE * (169.0 + 46 * pulse), Color(1, 0.44, 0.09, 0.57 + 0.26 * pulse))
		_tile(0, tip, Vector2.ONE * 53, Color(1, 0.75, 0.26, 0.72))
		_tile(2, tip, Vector2(35, 43 + pulse * 19))
	for start in [Vector2(136, 344), Vector2(1138, 118), Vector2(202, 110)]:
		_tile(0, start, Vector2(96, 82), Color(1, 0.47, 0.14, 0.22 + 0.09 * sin(_clock * 3.8 + start.x)))
		for i in 6:
			var k := fmod(_clock * 0.17 + i / 6.0 + start.x, 1.0)
			var drift := Vector2(54 * k + 8 * sin(7 * k + _clock), -92 * k)
			_tile(1, start + drift, Vector2(30, 20) * (1 + 3 * k), Color(1, 0.88, 0.7, 0.18 * sin(PI * k)))
	for i in 14:
		var ripple := Vector2(513 + (i * 17 % 97), 190 + (i * 13 % 36))
		_tile(0, ripple, Vector2(15, 3), Color(1, 0.92, 0.7, 0.25 + 0.23 * sin(i + _clock * 3.6)))
	for i in 28:
		var phase := fmod(i * 0.713 + _clock * 0.09, 1.0)
		var mote := Vector2((i * 231) % 1276 + 15 * sin(_clock + i), 373 - 270 * phase)
		_tile(11, mote, Vector2.ONE * 9, Color(AMBER, sin(phase * PI) * 0.8))


func _point(i: int, f: float) -> Vector2:
	var p: Vector2 = POINTS[i]
	return p.cubic_interpolate(POINTS[i + 1], POINTS[maxi(0, i - 1)], POINTS[mini(12, i + 2)], f)


func _trail() -> Vector2:
	var foot: Vector2 = POINTS[0]
	for i in (POINTS.size() - 1):
		var line := PackedVector2Array()
		var portion := clampf(1.0 - (_time_at(i + 1) - _elapsed) / STEP, 0, 1) if i < _stop else 0.0
		for j in 17:
			line.append(_point(i, j / 16.0))
		draw_polyline(line, Color("341809"), 8.0, true)
		for j in range(0, 16, 2):
			draw_line(line[j], line[j + 1], IVORY, 2.5, true)
		if portion <= 0:
			continue
		foot = _point(i, portion)
		var lit := line.slice(0, floori(16 * portion) + 1)
		lit.append(foot)
		draw_polyline(lit, Color("ad4215"), 6, true)
		draw_polyline(lit, Color("ffd16d"), 3, true)
	return foot + FOOT


func _seal(i: int, final: bool) -> void:
	var point: Vector2 = POINTS[i]
	var tile := 5 if i <= _stop and _elapsed >= _time_at(i) else 4
	var size_px := 67.0
	if final:
		var age := _elapsed - _arrival
		var color := BLOOD if _result == Result.LOST else AMBER
		tile = 6 if _result == Result.LOST else (7 if _result == Result.WON else 5)
		size_px = 87.0 + 16.0 * sin(PI * clampf(age * 3.5, 0, 1))
		_tile(0, point, Vector2.ONE * (120 + 13 * sin(4 * _clock)), Color(color, 0.8))
		if _result == Result.LOST:
			var fissure := PackedVector2Array([point, point + Vector2(2, 29), point + Vector2(-11, 40),
				point + Vector2(-6, 47), point + Vector2(-19, 62)])
			draw_polyline(fissure, Color("35180a"), 5, true)
			draw_polyline(fissure, Color("ff7445"), 1.2, true)
	_tile(tile, point, Vector2.ONE * size_px)
	var font_size := 21 if final else 17
	var numeral: String = CARDS[i + 1]
	var width := _font.get_string_size(numeral, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	draw_string(_font, point + Vector2(-width * 0.5, font_size * 0.34), numeral,
		HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, Color("321709") if tile in [4, 7] else IVORY)


func _actor(frames: SpriteFrames, feet: Vector2, extent: float, state: StringName, index: int) -> void:
	if frames == null:
		return
	var texture := frames.get_frame_texture(state, index % frames.get_frame_count(state))
	draw_texture_rect(texture, Rect2(feet + Vector2(-0.5, -89.0 / 96.0) * extent, Vector2.ONE * extent), false)


func _traveller(feet: Vector2) -> void:
	var age := _elapsed - _arrival
	var idle := _elapsed < 0.3 or age >= 0
	for pause in [2, 6]:
		var offset := _elapsed - _time_at(pause)
		idle = idle or (offset >= 0 and offset < PAUSE)
	var state := "idle" if idle else "walk"
	var frame := int(_clock * (5.0 if idle else 10.0))
	var tint := BLOOD if _result == Result.LOST else AMBER
	_tile(3, feet + Vector2(0, 2), Vector2(83, 83))
	if age >= 0 and _result != Result.PENDING:
		_tile(0, feet - Vector2(0, 41), Vector2.ONE * 162, Color(tint, 0.6))
		if _result == Result.LOST:
			state = "hit" if age < 0.26 else "death"
			frame = mini(2, int(age * 12)) if state == "hit" else mini(3, int((age - 0.26) * 9))
		else:
			state = "attack"
			frame = mini(2, int(age * 8.0))
		for j in 18:
			var k := fmod(age * 0.62 + j * 0.351, 1.0)
			var pos := feet + Vector2(58 * sin(j * 7.6 + k * 2), -125 * k)
			_tile(11, pos, Vector2.ONE * (12 + j % 8), Color(tint, sin(PI * k)))
	_actor(_frames, feet, 138, state, frame)
	if _result == Result.WON and age > 0.2:
		_tile(11, feet + Vector2(8, -115), Vector2.ONE * (36 + 12 * sin(_clock * 5)), IVORY)


func _draw() -> void:
	_air()
	for i in _party.size():
		var pos := Vector2(511 + (i - (_party.size() - 1) * 0.5) * 74, 498)
		_actor(_party[i], pos, 92, "idle", int(_clock * 4 + i))
	if _stop < 0:
		return
	var feet := _trail()
	for i in POINTS.size():
		_seal(i, i == _stop and _elapsed >= _arrival)
	_traveller(feet)
	var badge := 8 if _result == Result.LOST else (9 if _result == Result.WON else 10)
	_tile(badge, Vector2(454, 53), Vector2.ONE * 64)
