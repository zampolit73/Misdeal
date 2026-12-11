extends RefCounted
## Cards 3.1: reference B aged, printed face; existing R3 back and B2 cut untouched.
const STOCK := preload("res://scripts/ui/tarot_card_stock.gd")
const SIZE := Vector2i(422, 676)
const ART_RECT := Rect2(10, 29, 191, 181)
const INK := Color("#24180f")
const BODY_INK := Color("#302014")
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
	var stains := FastNoiseLite.new()
	stains.seed = 3191
	stains.frequency = 0.019
	stains.fractal_octaves = 4
	var fibers := FastNoiseLite.new()
	fibers.seed = 7297
	fibers.frequency = 0.13
	var marks := FastNoiseLite.new()
	marks.seed = 5481
	marks.frequency = 0.074
	for y in range(SIZE.y):
		for x in range(SIZE.x):
			var source := dark.get_pixel(x, y)
			var p := Vector2(x + 0.5, y + 0.5) - Vector2(SIZE) * 0.5
			var edge := _distance(p, 1.0, 15.0)
			var cloud := stains.get_noise_2d(x, y)
			var fiber := fibers.get_noise_2d(x, y * 0.70)
			var fleck := marks.get_noise_2d(x, y)
			var grain := clampf((source.r - 0.16) * 1.15, -0.07, 0.05) + cloud * 0.15 + fiber * 0.047
			var wear := 1.0 - smoothstep(2.0, 26.0 + cloud * 15.0, absf(edge))
			var paper := Color("#c6a477").lerp(Color("#664126"), wear * (0.50 + 0.25 * cloud))
			var spot := smoothstep(0.23, 0.56, fleck + cloud * 0.28)
			paper = paper.lerp(Color("#74502c"), spot * (0.21 + wear * 0.27))
			# Pale rubbed fibers on the outermost edge; broken ink instead of a glow.
			var rubbed := (1.0 - smoothstep(0.0, 4.5, absf(edge))) * smoothstep(-0.20, 0.30, fiber + fleck)
			paper = paper.lerp(Color("#dfc39a"), rubbed * 0.66)
			paper = Color(clampf(paper.r + grain,0.0,1.0), clampf(paper.g + grain * 0.8,0.0,1.0), clampf(paper.b + grain * 0.65,0.0,1.0), source.a)
			var line := 1.0 - smoothstep(0.55, 1.85, absf(_distance(p, 14.0, 11.0)))
			var printed := ink
			printed.a = source.a
			image.set_pixel(x, y, paper.lerp(printed, line * (0.75 + 0.17 * fleck)))
	# Printed lower corner flourishes; no text is baked into the face.
	var corners := Image.new()
	var corner_svg := '<svg xmlns="http://www.w3.org/2000/svg" width="422" height="676" viewBox="0 0 422 676"><g fill="none" stroke="#503219" stroke-width="1.8" stroke-linecap="round"><path d="M18 616Q33 642 65 658H18Z M20 642Q34 636 43 653 M23 625Q42 641 35 652 M42 650q12 -10 17 5"/><path d="M404 616Q389 642 357 658H404Z M402 642Q388 636 379 653 M399 625Q380 641 387 652 M380 650q-12 -10 -17 5"/></g></svg>'
	if corners.load_svg_from_string(corner_svg) == OK:
		corners.convert(Image.FORMAT_RGBA8)
		image.blend_rect(corners, Rect2i(Vector2i.ZERO, SIZE), Vector2i.ZERO)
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
	for y in range(58, 420):
		for x in range(20, 402):
			var p := Vector2(x + 0.5, y + 0.5) * 0.5
			var u := clampf(absf(p.x - 105.5) / 95.5, 0.0, 1.0)
			var curve := sqrt(maxf(0.0, 1.0 - u * u))
			var top := 29.0 + 37.0 * (1.0 - curve)
			var bottom := 210.0 - 20.0 * curve
			var distance := minf(minf(p.x - 10.0, 201.0 - p.x), minf(p.y - top, bottom - p.y))
			var cover := 1.0 - smoothstep(-0.25, 0.35, distance)
			var line := 1.0 - smoothstep(0.35, 1.15, absf(distance))
			if cover <= 0.0 and line <= 0.0:
				continue
			var c := paper.get_pixel(x, y).lerp(Color("#775233"), line * 0.88)
			c.a = maxf(cover, line * 0.8)
			image.set_pixel(x, y, c)
	# Same draw quad as Art: identical UV interpolation under projective lift.
	var cropped := image.get_region(Rect2i(20, 58, 382, 362))
	# Delicate engraved corners outside the curved image aperture.
	var ornaments := Image.new()
	var svg := '<svg xmlns="http://www.w3.org/2000/svg" width="382" height="362" viewBox="0 0 382 362"><g fill="none" stroke="#56361d" stroke-width="1.7" stroke-linecap="round"><path d="M3 66V3H64 M7 10Q27 2 42 8Q15 18 9 44Z M9 16q14 0 10 13q-14 6-10 -13 M25 9q9 13 19 1 M379 66V3H318 M375 10Q355 2 340 8Q367 18 373 44Z M373 16q-14 0-10 13q14 6 10 -13 M357 9q-9 13-19 1"/></g></svg>'
	if ornaments.load_svg_from_string(svg) == OK:
		ornaments.convert(Image.FORMAT_RGBA8)
		cropped.blend_rect(ornaments, Rect2i(Vector2i.ZERO, Vector2i(382,362)), Vector2i.ZERO)
	_aperture = ImageTexture.create_from_image(cropped)
	return _aperture

static func seal() -> Texture2D:
	if _seal == null:
		var image := Image.new()
		var svg := '<svg xmlns="http://www.w3.org/2000/svg" width="320" height="44" viewBox="0 0 160 22"><g fill="none" stroke="#805832" stroke-width="1" stroke-linecap="round"><path d="M8 11h54m36 0h54M55 11q8 -6 12 0m26 0q4 -6 12 0"/><path d="M80 3l8 8-8 8-8-8z"/><circle cx="80" cy="11" r="2.5"/></g></svg>'
		if image.load_svg_from_string(svg) == OK:
			_seal = ImageTexture.create_from_image(image)
	return _seal
