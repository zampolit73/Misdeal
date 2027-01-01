extends Control

const C10 := preload("res://scripts/ui/chapel_card.gd")
const SKIN := preload("res://scripts/ui/unified_card_skin.gd")
const STOCK := preload("res://scripts/ui/tarot_card_stock.gd")
const UI := preload("res://scripts/ui/wizard_reliquary.gd")

var pulse := 0.0
var redraw_cooldown := 0.0

# Share the same window, type hierarchy and action on all three sizes of
# reward card. The development view fills the remaining space with stat rows.
static func mount_choice(button: Button, texture: Texture2D, kind: String, title: String,
		relic: bool, development := false) -> Rect2:
	var size_px := button.size
	var frame := SKIN.mount(button, Rect2(Vector2.ZERO, size_px), SKIN.SPLIT,
		"UnifiedCardFrame", true, STOCK.textures())
	var art := UI.picture(button, texture, Rect2())
	art.name = "DevelopmentArt" if development else "RewardArt"
	var aperture := UI.picture(button, null, Rect2())
	aperture.name = "PrintedAperture"
	var base := roundf(size_px.y * (0.50 if development else 0.47))
	C10.dress(button, frame, art, aperture, base, relic)

	var margin := ceilf(size_px.x * 0.11)
	var width := size_px.x - margin * 2
	SKIN.label(button, "Role" if development else "Kind", kind,
		Rect2(margin, base + 7, width, 20), 16, C10.GOLD, true)
	# Prefer a single line. Reserve two lines only for long relic names.
	var tall := SKIN.serif(true).get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x > width
	var bounds := Rect2(margin, base + 27, width, 44 if tall else 25)
	var heading := SKIN.label(button, "Title", title, bounds, 21, C10.TITLE, true)
	heading.add_theme_constant_override("line_spacing", 0)
	var action_top := size_px.y - 68
	SKIN.action(button, Rect2(margin, action_top, width, 38), "ВЫБРАТЬ", 17, false)
	return Rect2(margin, bounds.end.y + 2, width, action_top - bounds.end.y - 5)


static func describe(button: Button, body: Rect2, description: String, points: int) -> void:
	# The shared fit measures line height without interline spacing. A fourth
	# line must fit even at rest when the lift restores the label's clipping.
	var label := SKIN.label(button, "Description", description, body, points, C10.COPY)
	label.add_theme_constant_override("line_spacing", 0)


static func refresh_choice(button: Button, selected := false) -> void:
	var plate := button.get_node("UnifiedAction") as TextureRect
	SKIN.refresh(button, button.get_node("UnifiedCardFrame"), plate, selected)
	plate.get_node("Caption").text = "ВЫБРАНО" if selected else "ВЫБРАТЬ"
	C10.action(button, plate, selected)


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	queue_redraw()

func _process(delta: float) -> void:
	pulse += delta
	redraw_cooldown -= delta
	if redraw_cooldown <= 0.0:
		redraw_cooldown = 0.06
		queue_redraw()

func _draw() -> void:
	_draw_choice_glows()
	_draw_embers()
	_draw_header_sigil()
	_draw_vignette()

func _draw_choice_glows() -> void:
	var breathe := 0.5 + 0.5 * sin(pulse * 1.8)
	var centers := [Vector2(276.0, 430.0), Vector2(640.0, 430.0), Vector2(1004.0, 430.0)]
	var colors := [
		Color(0.20, 0.46, 0.82, 0.030 + breathe * 0.010),
		Color(0.28, 0.64, 0.30, 0.030 + breathe * 0.010),
		Color(0.62, 0.34, 0.82, 0.030 + breathe * 0.010)
	]
	for index in range(centers.size()):
		draw_circle(centers[index], 180.0, colors[index])

func _draw_embers() -> void:
	for index in range(18):
		var seed := float(index + 1)
		var x := fmod(seed * 83.0 + pulse * (8.0 + float(index % 4)), maxf(1.0, size.x))
		var y := size.y - fmod(seed * 51.0 + pulse * (16.0 + float(index % 5) * 2.0), size.y + 50.0)
		draw_circle(Vector2(x, y), 1.0 + float(index % 2) * 0.5, Color(1.0, 0.24, 0.08, 0.045))

func _draw_header_sigil() -> void:
	var center := Vector2(size.x * 0.5, 88.0)
	var color := Color(0.92, 0.38, 0.18, 0.42)
	draw_arc(center, 15.0, 0.0, TAU, 24, color, 1.5)
	draw_line(center + Vector2(-24.0, 0.0), center + Vector2(24.0, 0.0), color, 1.0)
	draw_line(center + Vector2(0.0, -24.0), center + Vector2(0.0, 24.0), color, 1.0)

func _draw_vignette() -> void:
	for index in range(7):
		var inset := float(index) * 9.0
		var alpha := 0.020 + float(index) * 0.013
		draw_rect(Rect2(inset, inset, size.x - inset * 2.0, size.y - inset * 2.0), Color(0.0, 0.0, 0.0, alpha), false, 10.0)
