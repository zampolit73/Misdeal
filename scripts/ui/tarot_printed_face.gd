extends RefCounted
## Cards 3.0 B: light engraved tarot face. Shared R3 back and B2 cut are untouched.
const STOCK := preload("res://scripts/ui/tarot_card_stock.gd")
const SIZE := Vector2i(422, 676)
const ART_RECT := Rect2(12, 32, 187, 156)
const INK := Color("#352419")
const BODY_INK := Color("#493322")
static var _faces: Dictionary = {}
static var _aperture: Texture2D
static var _seal: Texture2D

static func _distance(p: Vector2, inset: float, radius: float) -> float:
	var q := p.abs() - Vector2(SIZE) * 0.5 + Vector2.ONE * (inset + radius)
	return q.max(Vector2.ZERO).length() + minf(maxf(q.x, q.y), 0.0) - radius

static func rank_face(type_label: String) -> Texture2D:
	var key := type_label if type_label in ["ЭЛИТА", "БОСС"] else "ordinary"
	if _faces.has(key):
		return _faces[key] as Texture2D
	var dark := (STOCK.textures()["face"] as Texture2D).get_image()
	var image := Image.create_empty(SIZE.x, SIZE.y, false, Image.FORMAT_RGBA8)
	var ink := Color("#72512e")
	if key == "ЭЛИТА":
		ink = Color("#8d5a24")
	elif key == "БОСС":
		ink = Color("#833e2e")
	for y in range(SIZE.y):
		for x in range(SIZE.x):
			var source := dark.get_pixel(x, y)
			var p := Vector2(x + 0.5, y + 0.5) - Vector2(SIZE) * 0.5
			var edge := _distance(p, 1.0, 15.0)
			var grain := clampf((source.r - 0.16) * 1.55, -0.09, 0.07)
			var wear := 1.0 - smoothstep(2.0, 28.0, absf(edge))
			var paper := Color("#d0b183").lerp(Color("#90623b"), wear * 0.54)
			paper = Color(clampf(paper.r + grain,0,1), clampf(paper.g + grain * 0.8,0,1), clampf(paper.b + grain * 0.65,0,1), source.a)
			var line := 1.0 - smoothstep(0.6, 1.8, absf(_distance(p, 14.0, 11.0)))
			var printed := ink
			printed.a = source.a
			image.set_pixel(x, y, paper.lerp(printed, line * 0.84))
	_faces[key] = ImageTexture.create_from_image(image)
	return _faces[key] as Texture2D

static func textures() -> Dictionary:
	var result := STOCK.textures().duplicate()
	result["face"] = rank_face("")
	return result

# A real transparent arched aperture over the unmodified live Art node.
# It follows the C1.7 projection like other printed texture layers.
static func aperture() -> Texture2D:
	if _aperture != null:
		return _aperture
	var paper := rank_face("").get_image()
	var image := Image.create_empty(SIZE.x, SIZE.y, false, Image.FORMAT_RGBA8)
	for y in range(62, 378):
		for x in range(22, 400):
			var p := Vector2(x + 0.5, y + 0.5) * 0.5
			var u := clampf(absf(p.x - 105.5) / 93.5, 0.0, 1.0)
			var curve := sqrt(maxf(0.0, 1.0 - u * u))
			var top := 32.0 + 21.0 * (1.0 - curve)
			var bottom := 188.0 - 13.0 * curve
			var distance := minf(minf(p.x - 12.0, 199.0 - p.x), minf(p.y - top, bottom - p.y))
			var cover := 1.0 - smoothstep(-0.25, 0.35, distance)
			var line := 1.0 - smoothstep(0.35, 1.15, absf(distance))
			if cover <= 0.0 and line <= 0.0:
				continue
			var c := paper.get_pixel(x, y).lerp(Color("#775233"), line * 0.88)
			c.a = maxf(cover, line * 0.8)
			image.set_pixel(x, y, c)
	# Same draw quad as Art: identical UV interpolation under projective lift.
	_aperture = ImageTexture.create_from_image(image.get_region(Rect2i(24, 64, 374, 312)))
	return _aperture

static func seal() -> Texture2D:
	if _seal == null:
		var image := Image.new()
		var svg := '<svg xmlns="http://www.w3.org/2000/svg" width="320" height="44" viewBox="0 0 160 22"><g fill="none" stroke="#805832" stroke-width="1" stroke-linecap="round"><path d="M8 11h54m36 0h54M45 11q10 -10 22 0m26 0q12 -10 22 0M45 11q10 10 22 0m26 0q12 10 22 0"/><path d="M80 3l8 8-8 8-8-8z"/><circle cx="80" cy="11" r="2.5"/></g></svg>'
		if image.load_svg_from_string(svg) == OK:
			_seal = ImageTexture.create_from_image(image)
	return _seal
