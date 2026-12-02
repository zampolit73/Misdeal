extends Control

# Objective B keeps the existing Wizard crest, not its old banner/frame.
# Fixed logical size avoids a texture-dependent Control minimum size.
const DESIGN_SIZE := Vector2(60, 60)
const CREST_REGION := Rect2i(13, 32, 66, 66)
const GILT := Color("#bd8c56")
static var _crest: ImageTexture
var art_texture: Texture2D

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2.ZERO
	if _crest == null and art_texture != null:
		var source := art_texture.get_image()
		if source != null and Rect2i(Vector2i.ZERO, source.get_size()).encloses(CREST_REGION):
			var image := source.get_region(CREST_REGION)
			image.convert(Image.FORMAT_RGBA8)
			for y in range(image.get_height()):
				for x in range(image.get_width()):
					var color := image.get_pixel(x, y)
					color.a *= clampf(32.0 - Vector2(x - 32.5, y - 32.5).length(), 0.0, 1.0)
					image.set_pixel(x, y, color)
			_crest = ImageTexture.create_from_image(image)
	queue_redraw()

func _draw() -> void:
	var center := DESIGN_SIZE * 0.5
	draw_circle(center, 26, Color(0.065, 0.041, 0.026, 0.86), true, -1, true)
	if _crest != null:
		draw_texture_rect(_crest, Rect2(Vector2(4, 4), Vector2(52, 52)), false)
	else:
		# Readable native fallback on art-less checkouts.
		var hood := PackedVector2Array([Vector2(17, 44), Vector2(21, 23), Vector2(30, 13), Vector2(39, 23), Vector2(43, 44), Vector2(17, 44)])
		draw_polyline(hood, GILT, 1.5, true)
		draw_arc(Vector2(30, 30), 7, 0.0, TAU, 24, GILT, 1, true)
	draw_arc(center, 26.0, 0.0, TAU, 48, GILT, 1.1, true)
	for direction in [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]:
		var tip: Vector2 = center + direction * 29
		var side: Vector2 = direction.orthogonal() * 2.2
		draw_colored_polygon(PackedVector2Array([tip, tip - direction * 5 + side, tip - direction * 3, tip - direction * 5 - side]), GILT)
