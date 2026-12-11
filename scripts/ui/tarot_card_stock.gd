extends RefCounted
## B2 approved warm aged paper direction; procedural approximation of the owner-selected preview. No card art.
const EXTENT := Vector2i(422, 676)
static var _textures: Dictionary = {}
const R3_ENGRAVING := preload("res://assets/pixel/ui/tarot_b2/r3_engraving.svg")
static var _back: Texture2D
static var _rank_faces: Dictionary = {}

static func _distance(p: Vector2, inset: float, radius: float) -> float:
	var half := Vector2(EXTENT) * 0.5 - Vector2.ONE * inset
	var q := p.abs() - half + Vector2.ONE * radius
	return q.max(Vector2.ZERO).length() + minf(maxf(q.x, q.y), 0.0) - radius

static func _noise(x: int, y: int) -> float:
	return float((x * 31337 + y * 6971 + x * y * 17) & 255) / 255.0 - 0.5

static func textures() -> Dictionary:
	if not _textures.is_empty():
		return _textures
	var w := EXTENT.x
	var h := EXTENT.y
	var face := PackedByteArray()
	var cut := PackedByteArray()
	var light := PackedByteArray()
	face.resize(w * h * 4)
	cut.resize(face.size())
	light.resize(face.size())
	var center := Vector2(w, h) * 0.5
	var clouds := FastNoiseLite.new()
	clouds.seed = 7319
	clouds.frequency = 0.027
	var fibers := FastNoiseLite.new()
	fibers.seed = 4823
	fibers.frequency = 0.15
	for y in range(h):
		for x in range(w):
			var p := Vector2(x + 0.5, y + 0.5) - center
			var edge := _distance(p, 1.0, 15.0)
			var alpha := clampf(0.5 - edge, 0.0, 1.0)
			var index := (y * w + x) * 4
			var grain := _noise(x, y)
			var cloud := clouds.get_noise_2d(x, y)
			var fiber := fibers.get_noise_2d(x, y * 0.55)
			var variation := cloud * 0.040 + fiber * 0.012 + grain * 0.014
			var shade := 1.0 - 0.08 * clampf(p.length() / center.length(), 0.0, 1.0)
			var paper := Color(0.169, 0.140, 0.110) * shade + Color(variation, variation * 0.84, variation * 0.64)
			var rim := 1.0 - smoothstep(0.7, 1.8, absf(_distance(p, 10.0, 10.0)))
			var bronze := Color(0.50, 0.365, 0.224) * (0.87 + cloud * 0.19 + grain * 0.12)
			var worn := (1.0 - smoothstep(0.0, 15.0, absf(edge))) * (0.28 + 0.10 * cloud)
			paper = paper.lerp(Color(0.29, 0.20, 0.12), worn)
			paper = paper.lerp(bronze, rim)
			face[index] = roundi(clampf(paper.r, 0.0, 1.0) * 255.0)
			face[index + 1] = roundi(clampf(paper.g, 0.0, 1.0) * 255.0)
			face[index + 2] = roundi(clampf(paper.b, 0.0, 1.0) * 255.0)
			face[index + 3] = roundi(alpha * 255.0)
			cut[index] = 255
			cut[index + 1] = 255
			cut[index + 2] = 255
			cut[index + 3] = face[index + 3]
			var edge_light := alpha * (1.0 - smoothstep(0.0, 2.5, absf(edge))) * clampf(0.65 - (p.x / w + p.y / h), 0.0, 1.0)
			light[index] = 255
			light[index + 1] = 255
			light[index + 2] = 255
			light[index + 3] = roundi(edge_light * 255.0)
	_textures = {
		"face": ImageTexture.create_from_image(Image.create_from_data(w, h, false, Image.FORMAT_RGBA8, face)),
		"cut": ImageTexture.create_from_image(Image.create_from_data(w, h, false, Image.FORMAT_RGBA8, cut)),
		"light": ImageTexture.create_from_image(Image.create_from_data(w, h, false, Image.FORMAT_RGBA8, light))
	}
	return _textures

# Exact selected engraving on the same deterministic B2 paper.
# One cached texture for every card; no ID, ordinal or run input.
static func back_texture() -> Texture2D:
	if _back == null:
		var face_texture := textures()["face"] as Texture2D
		var paper := face_texture.get_image()
		var engraving := R3_ENGRAVING.get_image()
		engraving.convert(Image.FORMAT_RGBA8)
		engraving.resize(EXTENT.x, EXTENT.y, Image.INTERPOLATE_LANCZOS)
		paper.convert(Image.FORMAT_RGBA8)
		paper.blend_rect(engraving, Rect2i(Vector2i.ZERO, EXTENT), Vector2i.ZERO)
		_back = ImageTexture.create_from_image(paper)
	return _back

# Rarity is printed ink on the open face only. Preserve every alpha pixel,
# the underlying paper, exact artwork and the common R3 back.
static func rank_face(type_label: String) -> Texture2D:
	var base := textures()["face"] as Texture2D
	if type_label not in ["ЭЛИТА", "БОСС"]:
		return base
	if not _rank_faces.has(type_label):
		var image := base.get_image()
		image.convert(Image.FORMAT_RGBA8)
		var center := Vector2(EXTENT) * 0.5
		var ink := Color("#a18155") if type_label == "ЭЛИТА" else Color("#a05e48")
		for y in range(EXTENT.y):
			for x in range(EXTENT.x):
				var p := Vector2(x + 0.5, y + 0.5) - center
				var distance := absf(_distance(p, 10.0, 10.0))
				var amount := 1.0 - smoothstep(0.7, 1.8, distance)
				if amount <= 0.0:
					continue
				var old := image.get_pixel(x, y)
				var tint := ink * (0.95 + _noise(x, y) * 0.12)
				tint.a = old.a
				image.set_pixel(x, y, old.lerp(tint, amount * 0.86))
		_rank_faces[type_label] = ImageTexture.create_from_image(image)
	return _rank_faces[type_label] as Texture2D
