extends Control
## The sanctuary owns visual time only. Every selection can interrupt the previous one.
enum Hall { HEROES, AWARDS, OATHS }
const ART := "res://assets/pixel/ui/challenge_sanctuary/"
const NAVE := preload(ART + "nave.webp")
const STONE := preload(ART + "arcade.webp")
const EARNED := preload(ART + "earned.webp")
const LOCKED := preload(ART + "locked.webp")
const CANDLE := preload(ART + "candle.webp")
const FX := preload("res://assets/pixel/ui/chronicle_path/effects.webp")
const ACTORS := preload("res://scripts/battle/unit_animation_library.gd")
const RELICS := preload("res://scripts/ui/artifact_art_catalog.gd")
const STYLE_X := [414, 574, 736]
const STEPS := [Vector2(614, 450), Vector2(614, 316), Vector2(614, 211), Vector2(614, 128), Vector2(614, 60)]
const DIAMETERS := [133, 104, 86, 69, 53]
const BOARD := Rect2(309, 24, 530, 504)
const ROLES := ["knight", "ranger", "mage"]
const COLORS := [Color("ff7439"), Color("76fda0"), Color("c087ff")]
const GOLD := Color("ffd689")
const PORTRAIT := Vector2(1044, 153)
const CAPACITY := 12
const MEDAL_IDS := [
	"solo_xiii", "trio_xiii", "no_last_deal", "oath_v_victory", "first_step", "four_cards",
	"eight_cards", "twelve_cards", "first_battle", "first_defeat", "first_victory", "first_relic",
	"three_relics", "six_relics", "all_relics", "ten_enemies", "all_enemies", "first_companion",
	"trio_formed", "gold_100", "first_upgrade", "first_wager", "first_hold", "last_deal_accepted"
]

const MENU := preload("res://scripts/ui/system_dialog.gd")
var _panel := MENU.plate_style(MENU.SECONDARY)
var latest_id := ""
var hall := -1
var selected := 0
var elapsed := 0.0
var styles: Array[Texture2D] = []
var oaths: Array[Texture2D] = []
var medals: Array[AtlasTexture] = []
var previous: Array[AtlasTexture] = []
var relic_icons: Array[Texture2D] = []
var _id := ""
var _earned := false
var _latest_tile := Vector2.ZERO
var _frames: Array[SpriteFrames] = []
var _statues: Dictionary = {}
var _from := Vector2(349, 505)
var _start_height := 127.0
var _clock := 0.0
var _tick := 0.0
var _transition := 1.0
var _flip := 1.0
var _zoom := 1.0
var _old_hall := -1
const POSE := [0, 1, 2, 2, 3, 4, 5]


static func center(slot: int) -> Vector2:
	return Vector2(395 + 120 * (slot % 4), 138 + floori(slot / 4.0) * 131)


static func medal(id: String, unlocked: bool) -> AtlasTexture:
	var tile := maxi(0, MEDAL_IDS.find(id))
	var result := AtlasTexture.new()
	result.atlas = EARNED if unlocked else LOCKED
	result.region = Rect2((tile % 6) * 192, floori(tile / 6.0) * 192, 192, 192)
	result.filter_clip = true
	return result


func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	clip_contents = true
	for role in ROLES:
		_frames.append(ACTORS.get_frames(role))
	visibility_changed.connect(_visibility)
	_visibility()


func _visibility() -> void:
	set_process(is_visible_in_tree())


func set_medals(items: Array[AtlasTexture], animate: bool) -> void:
	if not latest_id.is_empty():
		_latest_tile = medal(latest_id, true).region.position
	previous = medals
	medals = items
	_flip = 0.0 if animate and not previous.is_empty() else 1.0


func present(room: int, slot: int, id: String, unlocked: bool) -> void:
	if hall != room:
		_old_hall = hall
		_transition = 0.0 if hall >= 0 else 1.0
		_from = Vector2(349, 505)
		_start_height = 127.0
		if hall >= 0 and is_visible_in_tree():
			SoundDirector.play_feedback("stone-door", 1.15)
	elif room == Hall.OATHS:
		_from = _foot()
		_start_height = _height()
	hall = room
	selected = slot
	_id = id
	_earned = unlocked
	elapsed = 0.0
	queue_redraw()


func _process(delta: float) -> void:
	_tick += delta
	if _tick < 1.0 / 30.0:
		return
	var before := elapsed
	elapsed += _tick
	_clock += _tick
	_transition = minf(1, _transition + _tick / 0.48)
	_flip = minf(1, _flip + _tick / 0.5)
	_zoom = move_toward(_zoom, [1.12, 1.035, 1.0][hall] if hall >= 0 else 1.0, _tick * 0.19)
	_tick = 0
	if hall == Hall.AWARDS and before < 0.56 and elapsed >= 0.56 and _earned:
		SoundDirector.play_feedback("coins", 1.08)
	elif hall == Hall.HEROES and before < 0.88 and elapsed >= 0.88:
		SoundDirector.play_feedback(["metal", "arrow-hit", "paper"][selected], 0.92)
	elif hall == Hall.OATHS and before < 0.35 and elapsed >= 0.35:
		SoundDirector.play_feedback("stone-step", 0.92)
	queue_redraw()


func _image(tex: Texture2D, at: Vector2, extent: Vector2, tint := Color.WHITE) -> void:
	draw_texture_rect(tex, Rect2(at - extent * 0.5, extent), false, tint)


func _fx(index: int, at: Vector2, extent: Vector2, tint: Color) -> void:
	var src := Vector2(index % 4, floori(index / 4.0)) * 128
	draw_texture_rect_region(FX, Rect2(at - extent * 0.5, extent), Rect2(src, Vector2.ONE * 128), tint)


func _fire(at: Vector2, scale_factor: float) -> void:
	var t := _clock * 7.0 + at.x
	var pulse := 1.0 + 0.14 * sin(t) + 0.08 * cos(2.31 * t)
	var tip := at + Vector2(sin(t) * 1.6, -10 * pulse) * scale_factor
	_fx(0, tip, Vector2.ONE * 132 * scale_factor * pulse, Color(1, 0.44, 0.09, 0.48))
	_fx(2, tip, Vector2(36, 36 * pulse) * scale_factor, Color.WHITE)


func _ring(at: Vector2, radius: float, color := GOLD) -> void:
	draw_arc(at, radius, 0, TAU, 64, color, 1.8, true)
	draw_arc(at, radius + 4, 0, TAU, 64, Color(color, 0.54), 1, true)
	for i in 2:
		var p := at + Vector2.RIGHT.rotated(_clock * 1.66 + PI * i) * radius
		_fx(11, p, Vector2.ONE * 32, color)


func _air() -> void:
	var origin := Vector2(640, 277)
	_image(NAVE, origin, size * _zoom)
	for p in [Vector2(72, 412), Vector2(286, 331), Vector2(382, 242), Vector2(452, 183), Vector2(500, 137), Vector2(542, 109)]:
		for sign_x in [-1, 1]:
			_fire(origin + (p - origin) * Vector2(sign_x, 1) * _zoom, p.y / 354.0)
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.03, 0.01, 0.01, 0.14))
	if hall == Hall.AWARDS:
		for i in 2:
			var h := 111 - i * 19
			var pos := Vector2(112 + i * 94, 544 - h * 0.5)
			_image(CANDLE, pos, Vector2(h * 0.5, h))
			var ignition := clampf((_transition - i * 0.35) * 2.5, 0, 1)
			if ignition > 0:
				_fire(pos - Vector2(0, h * 0.44), ignition * 0.77)
	for i in 70:
		var k := fmod(i * 0.63 + _clock * (0.047 + (i % 5) * 0.016), 1.0)
		var pos := Vector2((i * 347) % 1280 + 17 * sin(_clock + i), (1.0 - k) * 550)
		_fx(11, pos, Vector2.ONE * (6 + i % 8), Color(GOLD, sin(PI * k) * 0.86))


func _actor(role: int, foot: Vector2, height: float, anim: String, frame: int, stone := false, flip := false) -> void:
	var frames := _frames[role]
	if frames == null:
		return
	var art := frames.get_frame_texture(anim, frame % frames.get_frame_count(anim))
	if stone:
		if not _statues.has(art):
			var gray := art.get_image()
			if gray.is_compressed():
				gray.decompress()
			gray.adjust_bcs(1.25, 1.05, 0.0)
			_statues[art] = ImageTexture.create_from_image(gray)
		art = _statues[art]
	var extent := height * 96.0 / 73
	draw_set_transform(foot.round(), 0, Vector2(-1 if flip else 1, 1))
	draw_texture_rect(art, Rect2(Vector2(-0.5, -89.0 / 96) * extent, Vector2.ONE * extent),
		false, Color("afbfd3") if stone else Color.WHITE)
	draw_set_transform(Vector2.ZERO)


func _heroes() -> void:
	for i in styles.size():
		var foot := Vector2(STYLE_X[i], 432)
		var seal := Vector2(foot.x, 174)
		var active := selected == i
		var age := elapsed - 0.48
		var state := "idle"
		var frame := 0
		if active:
			_fx(0, foot - Vector2(0, 62), Vector2(180, 278), Color(COLORS[i], 0.48))
			_ring(seal, 48)
			if age >= 0 and age < 0.98:
				state = "attack"
				frame = POSE[mini(6, int(age * 7.14))]
			elif age >= 0.98:
				frame = int(_clock * 4)
		_image(styles[i], seal, Vector2(98, 108) if active else Vector2(82, 90))
		_fx(0, foot, Vector2(142, 24), Color.BLACK)
		_actor(i, foot, 158, state, frame, not active or not _earned or elapsed < 0.26, i == 2)
		if active:
			if elapsed < 0.53:
				_fx(0, foot - Vector2(0, elapsed * 318), Vector2(148, 38), Color(COLORS[i], 0.85))
			if state == "attack" and frame in [2, 3]:
				var offset: Vector2 = [Vector2(10, -173), Vector2(51, -122), Vector2(-47, -165)][i]
				var point := foot + offset
				_fx(11, point, Vector2.ONE * 66, COLORS[i].lightened(0.42))
				if i == 2:
					draw_arc(point, 12 + 37 * age, 0, TAU, 36, COLORS[i], 1.4, true)


func _awards() -> void:
	for i in medals.size():
		var p := center(i)
		var phase := clampf((_flip - i * 0.042) * 2.0, 0, 1)
		var coin := previous[i] if phase < 0.5 and i < previous.size() else medals[i]
		var active := i == selected
		var d := 103.0 if active else 91.0
		if active:
			_ring(p, 50)
			p.y -= 4 * sin(PI * minf(elapsed * 3.0, 1.0))
		_image(coin, p, Vector2(d * maxf(0.045, absf(cos(phase * PI))), d))
		if not latest_id.is_empty() and coin.atlas == EARNED and coin.region.position == _latest_tile:
			var flash := 29 + 8 * sin(_clock * 4)
			_fx(11, p + Vector2(32, -31), Vector2.ONE * flash, GOLD)
	if _earned and elapsed < 0.56:
		var k := smoothstep(0.09, 0.56, elapsed)
		var p := center(selected).lerp(PORTRAIT, k) - Vector2(0, sin(PI * k) * 66)
		_fx(0, p, Vector2.ONE * 162, Color(GOLD, 0.44))
		_image(medals[selected], p, Vector2(maxf(0.08, absf(cos(k * TAU))), 1) * lerpf(103, 164, k))
	if _id == "trio_xiii" and _earned:
		for i in 3:
			var k := smoothstep(0.28 + i * 0.08, 0.99 + i * 0.08, elapsed)
			var x := PORTRAIT.x + (i - 1) * 89 + (1 - k) * (42 if i == 2 else -42)
			_actor([1, 0, 2][i], Vector2(x, 497), 85, "walk" if k < 1 else "idle", int(_clock * (9 if k < 1 else 4)), false, i == 2)
	elif _id == "solo_xiii":
		_actor(0, Vector2(PORTRAIT.x, 497), 90, "idle", int(_clock * 4), not _earned)
	elif _id == "three_relics" and _earned:
		for i in relic_icons.size():
			var p := Vector2(PORTRAIT.x + (i - 1) * 96, 454)
			var k := smoothstep(0.35 + i * 0.1, 0.87 + i * 0.1, elapsed)
			_ring(p, 39)
			var tex := relic_icons[i]
			_image(tex, p, tex.get_size() * (k * 68.0 / maxf(tex.get_width(), tex.get_height())))


func _foot() -> Vector2:
	var end: Vector2 = STEPS[selected] + Vector2(-148 + selected * 20, 33)
	return _from.lerp(end, smoothstep(0, 0.84, elapsed))


func _height() -> float:
	return lerpf(_start_height, 115.0 - selected * 13, smoothstep(0, 0.84, elapsed))


func _stairs() -> void:
	for i in oaths.size():
		var pos: Vector2 = STEPS[i]
		if i > 0:
			draw_line(STEPS[i-1], pos, Color("c28e4c"), 2, true)
	for i in oaths.size():
		var pos: Vector2 = STEPS[i]
		var d: float = DIAMETERS[i]
		if selected == i:
			_fx(0, pos, Vector2.ONE * d * 2, Color(GOLD, 0.41))
			_ring(pos, d * 0.49)
			d *= 1.07
		_image(oaths[i], pos, Vector2(d, d * 1.08))
	_actor(0, _foot(), _height(), "walk" if elapsed < 0.84 else "idle", int(_clock * (9 if elapsed < 0.84 else 4)))


func _draw() -> void:
	_air()
	if hall < 0:
		return
	draw_style_box(_panel, Rect2(853, 24, 382, 504))
	for room in [Hall.HEROES, Hall.AWARDS]:
		if room != hall and (room != _old_hall or _transition >= 1):
			continue
		var split := 1.0 - smoothstep(0, 1, _transition)
		var top := split if hall == room else 0.0
		var portion := 1.0 - split if hall == room else split
		if portion > 0:
			var region := Rect2(4 + room * 887, 4 + top * 879, 878, 879 * portion)
			draw_texture_rect_region(STONE, Rect2(309, 24 + top * 504, 530, 504 * portion), region)
	match hall:
		Hall.HEROES: _heroes()
		Hall.AWARDS: _awards()
		Hall.OATHS: _stairs()
	if _transition < 1:
		var y := 528.0 - 504 * smoothstep(0, 1, _transition)
		draw_line(Vector2(309, y), Vector2(839, y), GOLD, 4)
		_fx(0, Vector2(574, y), Vector2(578, 60), Color(GOLD, 0.64))
	_ring(PORTRAIT, 74)
	_fx(11, PORTRAIT + Vector2.RIGHT.rotated(_clock) * 72, Vector2.ONE * 36, GOLD)
	for y in [320, 395]:
		draw_line(Vector2(910, y), Vector2(1178, y), Color("ae7847"), 1.4)
		draw_rect(Rect2(1041, y-3, 6, 6), GOLD)
