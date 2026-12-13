extends RefCounted
## Cards 3.1: reference B aged, printed face; existing R3 back and B2 cut untouched.
const STOCK := preload("res://scripts/ui/tarot_card_stock.gd")
const SIZE := Vector2i(422, 676)
# Rectified material swatch and edge strips extracted from the approved B reference.
const REFERENCE_MATERIAL := preload("res://assets/pixel/ui/tarot_b2/reference_material_b32.webp")
static var _reference: Image
static var _body_font: Font
const ART_RECT := Rect2(10, 29, 191, 181)
const INK := Color("#24180f")
const BODY_INK := Color("#24180f")
static var _faces: Dictionary = {}
static var _aperture: Texture2D
static var _seal: Texture2D

static func _distance(p: Vector2, inset: float, radius: float) -> float:
	var q := p.abs() - Vector2(SIZE) * 0.5 + Vector2.ONE * (inset + radius)
	return q.max(Vector2.ZERO).length() + minf(maxf(q.x, q.y), 0.0) - radius

static func body_font() -> Font:
	if _body_font == null:
		if OS.get_environment("MISDEAL_FONT_QA") == "liberation":
			_body_font = load("res://assets/fonts/typography_qa/LiberationSerif-BoldItalic.ttf") as FontFile
			assert(_body_font != null, "Typography QA font missing")
		else:
			var system := SystemFont.new()
			system.font_names = PackedStringArray(["Georgia", "Liberation Serif", "DejaVu Serif", "Times New Roman"])
			system.font_italic = true
			system.font_weight = 700
			_body_font = system
	return _body_font

static func _reference_image() -> Image:
	if _reference == null:
		_reference = REFERENCE_MATERIAL.get_image()
		_reference.convert(Image.FORMAT_RGBA8)
		_reference.resize(SIZE.x, SIZE.y, Image.INTERPOLATE_LANCZOS)
	return _reference

# Mirror a small text-free reference patch to avoid hard tiling seams.
static func _paper_sample(ref: Image, x: int, y: int) -> Color:
	var u := posmod(x + int(y / 9), 168)
	var v := posmod(y + int(x / 7), 168)
	return ref.get_pixel(168 + mini(u, 167 - u), 296 + mini(v, 167 - v))

static func rank_face(type_label: String, engraved_rule := true, decision := false) -> Texture2D:
	var key := type_label if type_label in ["ЭЛИТА", "БОСС"] else "ordinary"
	var cache_key := key if engraved_rule else key + "_unruled"
	if decision:
		cache_key = "decision_v64"
	if _faces.has(cache_key):
		return _faces[cache_key] as Texture2D
	var dark := (STOCK.textures()["face"] as Texture2D).get_image()
	var ref := _reference_image()
	var image := Image.create_empty(SIZE.x, SIZE.y, false, Image.FORMAT_RGBA8)
	var ink := Color("#72512e")
	if key == "ЭЛИТА":
		ink = Color("#8d5a24")
	elif key == "БОСС":
		ink = Color("#833e2e")
	var pilot := OS.get_environment("MISDEAL_CARDS51") != "0"
	var paper_base := Color("#d49b65") if pilot else Color("#c6a477")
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
			if decision:
				# Pale vellum, dry ink and a narrow rubbed lip. Retain the
				# actual cut alpha and leave the copy area free of dark blooms.
				var rim := absf(edge)
				# Grazing light on the raised cut and a reverse bevel at the ink groove.
				var side := -signf(p.x) if absf(p.x) - SIZE.x * 0.5 > absf(p.y) - SIZE.y * 0.5 else -signf(p.y)
				var ridge := 1.0 - smoothstep(0.5, 6.0, absf(rim - 4.5))
				var groove := 1.0 - smoothstep(0.3, 2.3, absf(rim - 12.0))
				var margin := 1.0 - smoothstep(3.0, 42.0 + cloud * 24.0, rim)
				var tooth := fibers.get_noise_2d(x * 1.4, y * 5.1)
				var value := cloud * 0.042 + fiber * 0.020 + tooth * 0.046
				value += side * (ridge * 0.13 - groove * 0.085)
				var vellum := Color("#dbb786").lerp(Color("#885020"), margin * (0.46 + fleck * 0.36))
				vellum = vellum.lerp(Color("#774421"), smoothstep(0.31, 0.63, fleck + cloud * 0.35) * (0.055 + margin * 0.34))
				var rule := 1.0 - smoothstep(0.42, 1.35, absf(rim - 10.0 + fiber * 0.55))
				var lip := 1.0 - smoothstep(0.6, 2.3, absf(rim - 4.0 + cloud))
				vellum = vellum.lerp(Color("#432614"), rule * (0.78 + fiber * 0.21))
				vellum = vellum.lerp(Color("#ffe0a0"), lip * (0.42 + fleck * 0.3))
				vellum = vellum.lerp(Color("#452316"), (1.0 - smoothstep(0.0, 2.5, rim)) * 0.9)
				image.set_pixel(x, y, Color(vellum.r + value, vellum.g + value, vellum.b + value * 0.88, source.a))
				continue
			var grain := clampf((source.r - 0.16) * 1.15, -0.07, 0.05) + cloud * 0.15 + fiber * 0.047
			var wear := 1.0 - smoothstep(2.0, 26.0 + cloud * 15.0, absf(edge))
			var paper := paper_base.lerp(Color("#664126"), wear * (0.50 + 0.25 * cloud))
			var spot := smoothstep(0.23, 0.56, fleck + cloud * 0.28)
			paper = paper.lerp(Color("#74502c"), spot * (0.21 + wear * 0.27))
			# Pale rubbed fibers on the outermost edge; broken ink instead of a glow.
			var rubbed := (1.0 - smoothstep(0.0, 4.5, absf(edge))) * smoothstep(-0.20, 0.30, fiber + fleck)
			paper = paper.lerp(Color("#dfc39a"), rubbed * 0.66)
			paper = Color(clampf(paper.r + grain,0.0,1.0), clampf(paper.g + grain * 0.8,0.0,1.0), clampf(paper.b + grain * 0.65,0.0,1.0), source.a)
			var line := 1.0 - smoothstep(0.55, 1.85, absf(_distance(p, 14.0, 11.0)))
			# Actual reference fibers and dark worn edge, not synthetic noise alone.
			var swatch := _paper_sample(ref, x, y)
			var material := Color(swatch.r, swatch.g, swatch.b, source.a)
			paper = paper.lerp(material, 0.32 + 0.12 * wear)
			if pilot:
				# Keep the writing field quiet and concentrate patina near the edge.
				var patina := smoothstep(0.05, 0.48, fleck + cloud * 0.48)
				paper = paper.lerp(Color("#653114", source.a), patina * (0.12 + 0.36 * wear))
				paper = paper.lerp(Color("#f6bf81", source.a), rubbed * 0.38)
			var rectangular_edge := minf(minf(float(x), float(SIZE.x - 1 - x)), minf(float(y), float(SIZE.y - 1 - y)))
			var reference_weight := 1.0 - smoothstep(11.0, 22.0, rectangular_edge)
			if y > 650 and x > 70 and x < 352:
				reference_weight = 1.0 - smoothstep(5.0, 10.0, float(SIZE.y - 1 - y))
			var reference_edge := ref.get_pixel(x, y)
			reference_edge.a = source.a
			paper = paper.lerp(reference_edge, reference_weight * 0.94)
			var printed := ink
			printed.a = source.a
			var rank_weight := 0.38 if key != "ordinary" else 0.14
			image.set_pixel(x, y, paper.lerp(printed, line * (rank_weight + 0.12 * fleck)))
	# Printed lower corner flourishes; no text is baked into the face.
	var corners := Image.new()
	var corner_svg := '<svg xmlns="http://www.w3.org/2000/svg" width="422" height="676" viewBox="0 0 422 676"><g fill="none" stroke="#3f2615" stroke-width="1.7" stroke-linecap="round" stroke-linejoin="round"><g id="corner"><path d="M19 612Q29 640 66 658H19Z M22 617Q35 630 43 644T62 654 M24 653Q24 632 35 638Q47 646 34 650Q27 646 32 643 M42 651q7 -13 16 -2 M27 628q13 -1 16 9 M24 655h20 M21 620v33"/><path d="M28 626l5 4-5 2z M45 648l7 3-5 4z" fill="#51331b"/></g><path d="M403 612Q393 640 356 658H403Z M400 617Q387 630 379 644T360 654 M398 653Q398 632 387 638Q375 646 388 650Q395 646 390 643 M380 651q-7 -13 -16 -2 M395 628q-13 -1 -16 9 M398 655h-20 M401 620v33"/><path d="M394 626l-5 4 5 2z M377 648l-7 3 5 4z" fill="#51331b"/><path d="M91 487H197M225 487H331" stroke-width="1.3"/><path d="M211 481l3 6-3 6-3-6z" fill="#3f2615"/></g></svg>'
	if pilot and engraved_rule:
		# Broken diagonal folds kept within the paper rim, away from type.
		var folds := "M7 44L33 16L38 17L48 6 M11 46L21 35 M378 8L388 19L400 21L416 39 M6 572L15 568L22 559 M11 626L34 646L39 646L64 669 M359 671L377 649L385 647L397 627L406 622L416 605 M391 646L414 619"
		corner_svg = corner_svg.replace("</svg>", '<g fill="none" stroke-linejoin="round"><path d="%s" stroke="#4c2410" stroke-width="3" opacity=".8"/><path d="%s" transform="translate(1 2)" stroke="#ffe1a4" stroke-width="1.6" opacity=".9"/></g></svg>' % [folds, folds])
	if not engraved_rule:
		# Omit the offer-only ornament at render time; never smear paper pixels.
		corner_svg = corner_svg.replace('<path d="M91 487H197M225 487H331" stroke-width="1.3"/><path d="M211 481l3 6-3 6-3-6z" fill="#3f2615"/>', "")
	if corners.load_svg_from_string(corner_svg) == OK:
		corners.convert(Image.FORMAT_RGBA8)
		image.blend_rect(corners, Rect2i(Vector2i.ZERO, SIZE), Vector2i.ZERO)
	_faces[cache_key] = ImageTexture.create_from_image(image)
	return _faces[cache_key] as Texture2D

# Alternate text grids (decisions, development) keep B paper and edge but
# need to place their own rules. Never mutate the cached canonical offer face.
static func unruled_face() -> Texture2D:
	return rank_face("", false)

static func textures() -> Dictionary:
	var result := STOCK.textures().duplicate()
	result["face"] = rank_face("")
	return result

# A real transparent arched aperture over the unmodified live Art node.
# It follows the C1.7 projection like other printed texture layers.
static func aperture() -> Texture2D:
	if _aperture != null:
		return _aperture
	var engraved := OS.get_environment("MISDEAL_CARDS51") != "0"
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
			# A dark keyline backed by a narrow ochre bevel on the paper side.
			# Preserve the aperture boundary and all transparent interior pixels.
			if engraved and distance <= 0.0:
				line = 1.0 - smoothstep(0.6, 1.65, -distance)
			if cover <= 0.0 and line <= 0.0:
				continue
			var c := paper.get_pixel(x, y).lerp(Color("#51331b"), line * 0.93)
			# Dark printed spandrels, with light engraved ornament, as on the reference.
			if p.y < top and p.y >= 29.5 and p.x > 11.0 and p.x < 200.0:
				c = c.lerp(Color("#302015"), smoothstep(0.0, 1.3, top - p.y) * 0.92)
			if engraved and distance <= 0.0:
				var bevel := 1.0 - smoothstep(0.15, 0.85, absf(distance + 1.85))
				c = c.lerp(Color("#271609"), line)
				c = c.lerp(Color("#dcaa64"), bevel * 0.88)
			c.a = maxf(cover, line * 0.9)
			image.set_pixel(x, y, c)
	# Same draw quad as Art: identical UV interpolation under projective lift.
	var cropped := image.get_region(Rect2i(20, 58, 382, 362))
	# Delicate engraved corners outside the curved image aperture.
	var ornaments := Image.new()
	var svg := '<svg xmlns="http://www.w3.org/2000/svg" width="382" height="362" viewBox="0 0 382 362"><g fill="none" stroke="#c19a60" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><path d="M3 71V3H101 M6 64Q17 20 84 6 M7 8Q33 3 55 8 M9 15q16 -8 26 2q5 11 -7 13q-10 2 -10 -7q4 -5 8 0 M32 7q14 2 17 12q-1 9 -11 9 M8 39q4 -17 14 -11q10 9 0 17q-8 4 -8 -3 M9 56q12 -11 10 -19 M43 12q13 -8 20 -4 M18 12l3 3-4 5-3-4z"/><path d="M379 71V3H281 M376 64Q365 20 298 6 M375 8Q349 3 327 8 M373 15q-16 -8 -26 2q-5 11 7 13q10 2 10 -7q-4 -5 -8 0 M350 7q-14 2 -17 12q1 9 11 9 M374 39q-4 -17 -14 -11q-10 9 0 17q8 4 8 -3 M373 56q-12 -11 -10 -19 M339 12q-13 -8 -20 -4 M364 12l-3 3 4 5 3-4z"/></g></svg>'
	if engraved:
		svg = svg.replace("#c19a60", "#d8ab68").replace('stroke-width="1.8"', 'stroke-width="2.35"')
	if ornaments.load_svg_from_string(svg) == OK:
		ornaments.convert(Image.FORMAT_RGBA8)
		cropped.blend_rect(ornaments, Rect2i(Vector2i.ZERO, Vector2i(382,362)), Vector2i.ZERO)
	_aperture = ImageTexture.create_from_image(cropped)
	return _aperture

# Shared inset for transparent object art. Stay clear of the engraved corners
# and curved lower aperture edge while using more of the printable window.
static func relic_safe_window(window: Rect2) -> Rect2:
	return Rect2(window.position + window.size * Vector2(0.10, 0.14), window.size * Vector2(0.80, 0.72))


static func seal() -> Texture2D:
	if _seal == null:
		var image := Image.new()
		var svg := '<svg xmlns="http://www.w3.org/2000/svg" width="320" height="44" viewBox="0 0 160 22"><g fill="none" stroke="#382417" stroke-width="1.25" stroke-linecap="round" stroke-linejoin="round"><path d="M9 15Q20 3 41 11T65 12 M9 15Q21 19 33 13 M20 11q12 -8 19 -3 M27 14q12 7 21 2 M39 10q12 -8 20 0 M47 16q10 -5 14 -3 M151 15Q140 3 119 11T95 12 M151 15Q139 19 127 13 M140 11q-12 -8 -19 -3 M133 14q-12 7 -21 2 M121 10q-12 -8 -20 0 M113 16q-10 -5 -14 -3"/><circle cx="80" cy="11" r="8.3"/><path d="M81 5A6 6 0 1 1 76 16A7.5 7.5 0 0 0 81 5Z" fill="#382417" stroke-width=".7"/><path d="M65 11l3 -2 3 2-3 2z M95 11l-3 -2-3 2 3 2z" fill="#382417"/></g></svg>'
		if OS.get_environment("MISDEAL_CARDS51") != "0":
			svg = _moon_seal_svg()
		if image.load_svg_from_string(svg) == OK:
			_seal = ImageTexture.create_from_image(image)
	return _seal

# A short, separate quad follows the projection of the adjacent glyphs.
# The full paper quad interpolates between distant corners during lift.
static var _offer_rule: Texture2D
static func offer_rule() -> Texture2D:
	if _offer_rule == null:
		var image := Image.new()
		var svg := '<svg xmlns="http://www.w3.org/2000/svg" width="288" height="20" viewBox="0 0 144 10"><path fill="#321b0e" d="M0 5L58 4L64 5L58 6Z M144 5L86 4L80 5L86 6Z M72 0L73.5 3.5L78 5L73.5 6.5L72 10L70.5 6.5L66 5L70.5 3.5Z"/></svg>'
		if image.load_svg_from_string(svg) == OK:
			_offer_rule = ImageTexture.create_from_image(image)
	return _offer_rule

# Small transparent ink plates avoid generating four full parchment stocks per rank.
const FOLDS := [
	"M8 47L22 32L25 32L48 6 M10 51L20 39 M6 512L17 506 M352 669L367 657L370 651L386 645L415 602 M389 651L412 623",
	"M360 6L384 20L391 20L416 50 M378 8L402 25 M6 612L19 628L27 629L50 662 M8 646L26 664 M415 566L405 554",
	"M7 70L17 54L18 45L35 27L39 18L58 6 M8 62L14 50 M391 8L415 31 M8 637L38 669 M342 670L375 654L389 636L416 617",
	"M7 32L30 7 M341 7L362 15L366 21L382 24L416 60 M400 32L410 46 M6 597L26 624L35 627L46 648L72 670 M389 670L414 643"
]
static var _wear: Dictionary = {}

static func wear_for(id: String) -> Texture2D:
	var variant := (id.hash() >> 1) % 8
	var index := variant % FOLDS.size()
	if not _wear.has(variant):
		var image := Image.new()
		var svg := '<svg xmlns="http://www.w3.org/2000/svg" width="422" height="676"><g fill="none" stroke-linejoin="round"><path d="%s" stroke="#4c2410" stroke-width="3" opacity=".8"/><path d="%s" transform="translate(1 2)" stroke="#ffe1a4" stroke-width="1.6" opacity=".9"/></g></svg>' % [FOLDS[index], FOLDS[index]]
		if image.load_svg_from_string(svg) != OK:
			return null
		_stain_edges(image, variant)
		_wear[variant] = ImageTexture.create_from_image(image)
	return _wear[variant]

# Local, reproducible washes. Only touch the margins, never the live type,
# transparent cut corners or illustration. No calls to the run's RNG.
static func _stain_edges(image: Image, variant: int) -> void:
	var noise := FastNoiseLite.new()
	noise.seed = 5309 + variant * 137
	noise.frequency = 0.083
	noise.fractal_octaves = 3
	var rng := RandomNumberGenerator.new()
	rng.seed = 4761 + 913 * variant
	for i in range(10):
		var left := (i + variant) % 2 == 0
		var cx := rng.randi_range(10, 23)
		var cy := rng.randi_range(428, 611)
		var rx := rng.randi_range(13, 28)
		var ry := rng.randi_range(12, 31)
		if i < 2:
			cy = 24
			ry = 21
		elif i < 4:
			cy = rng.randi_range(120, 375)
		for y in range(maxi(9, cy - ry), mini(644, cy + ry)):
			var limit := 19 if y < 420 else 29
			for x in range(5, limit):
				var u := x if left else SIZE.x - 1 - x
				if y < 42 and _distance(Vector2(u, y) - Vector2(SIZE) * 0.5, 4, 24) >= 0:
					continue
				var d := Vector2(float(x - cx) / rx, float(y - cy) / ry).length()
				var grain := noise.get_noise_2d(u, y)
				var edge := d + grain * 0.55
				var rim := 1.0 - smoothstep(0.0, 0.16, absf(edge - 0.72))
				var wash := 1.0 - smoothstep(0.42, 0.94, edge)
				var fade := 1.0 - smoothstep(limit - 8.0, limit, x)
				var ink := Color(0.28, 0.105, 0.036, (wash * 0.32 + rim * 0.34) * fade)
				image.set_pixel(u, y, ink.blend(image.get_pixel(u, y)))

# The paired sprays share a single carving. Mirror only the foliage, keeping
# the crescent asymmetric and its inner counter transparent to the parchment.
static func _moon_seal_svg() -> String:
	var spray := '<path d="M7 15C27 2 42 19 64 10M24 10Q33 9 40 15M45 13Q55 8 60 10" fill="none" stroke="#301a0d" stroke-width="1.6"/>'
	spray += '<path d="M9 14Q12 7 21 7Q18 11 9 14 M18 10Q24 2 35 5Q29 5 27 9Z M29 10Q33 4 44 5Q37 6 36 11Z M37 12Q44 5 51 7Q45 8 43 13Z M48 12Q54 4 61 6L55 10Z M12 13Q21 18 28 13Q21 21 12 13 M23 11Q31 11 35 18Q27 17 23 11 M35 13Q44 13 49 20Q41 19 35 13 M47 14Q57 12 60 17Q51 18 47 14 M64 11L67 8L70 11L67 14Z"/>'
	return '<svg xmlns="http://www.w3.org/2000/svg" width="320" height="44" viewBox="0 0 160 22" fill="#301a0d">' + spray + '<g transform="translate(160 0) scale(-1 1)">' + spray + '</g><path d="M72 5C80 -4 92 3 90 13C88 23 76 24 71 16C78 21 86 16 85 10C84 4 78 2 72 5Z M75 7L76 10L79 11L76 12L75 15L74 12L71 11L74 10Z"/></svg>'
