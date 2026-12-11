extends Control
## Cards 2.6: reface only the two painted stack tops on the locked Table plate.
## Original tray, stock edges and scene lighting stay in the authored background.
const STOCK := preload("res://scripts/ui/tarot_card_stock.gd")
const DECK := [Vector2(119, 379), Vector2(231, 379), Vector2(198, 516), Vector2(62, 516)]
const DISCARD := [Vector2(1047, 381), Vector2(1157, 381), Vector2(1216, 505), Vector2(1081, 507)]
const GRID := 12
var shared_back: Texture2D

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	shared_back = STOCK.back_texture()
	queue_redraw()

func _draw() -> void:
	if shared_back == null:
		return
	_project(DECK)
	_project(DISCARD)

# Project a rectangle onto a measured quadrilateral (homography), then
# tessellate to keep the engraved rings aligned instead of a diagonal seam.
func _project(corners: Array) -> void:
	var a: Vector2 = corners[0]
	var b: Vector2 = corners[1]
	var c: Vector2 = corners[2]
	var d: Vector2 = corners[3]
	var dx := b - c
	var dy := d - c
	var delta := a - b + c - d
	var det := dx.cross(dy)
	if absf(det) < 0.001:
		return
	var g := delta.cross(dy) / det
	var h := dx.cross(delta) / det
	var u_axis := b * (1.0 + g) - a
	var v_axis := d * (1.0 + h) - a
	# Opaque stock covers the obsolete ink; original side layers remain.
	draw_colored_polygon(PackedVector2Array(corners), Color("#2c241b"))
	for y in range(GRID):
		for x in range(GRID):
			var uv := PackedVector2Array([
				Vector2(x, y) / GRID, Vector2(x + 1, y) / GRID,
				Vector2(x + 1, y + 1) / GRID, Vector2(x, y + 1) / GRID
			])
			var points := PackedVector2Array()
			for p in uv:
				points.append((a + u_axis * p.x + v_axis * p.y) / (1.0 + g * p.x + h * p.y))
			draw_polygon(points, PackedColorArray([Color(0.86, 0.79, 0.72, 1.0)]), uv, shared_back)
