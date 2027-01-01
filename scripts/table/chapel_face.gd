extends RefCounted
## Chapel V2.3. Apply after binding the live print, including on reused slots.
const SKIN := preload("res://scripts/ui/card_ds3_skin.gd")
const UI := SKIN.UNIFIED
const FACE := preload("res://assets/pixel/ui/chapel_v23/face.webp")
const GLASS := preload("res://assets/pixel/ui/chapel_v23/arch.webp")
const GLINT := preload("res://assets/pixel/ui/chapel_v23/glint.webp")
const PAPER := preload("res://assets/pixel/ui/chapel_v23/paper.webp")
const SEALS := [
	preload("res://assets/pixel/ui/chapel_v23/seal_0.webp"),
	preload("res://assets/pixel/ui/chapel_v23/seal_1.webp"),
	preload("res://assets/pixel/ui/chapel_v23/seal_2.webp"),
	preload("res://assets/pixel/ui/chapel_v23/seal_3.webp")
]
const AREA := Rect2(16, 48, 153, 147)
# Horizontal focal points in the unmodified illustration. Unlisted works
# are composed around the middle. The full reader keeps the entire image.
const CENTERS := {
	"black_crossing": 0.665, "bone_patrol": 0.46, "chained_prisoner": 0.37,
	"cursed_armory": 0.57, "cursed_kennels": 0.574, "graveyard_ambush": 0.41,
	"jack": 0.34, "last_signal": 0.402, "lost_purse": 0.388,
	"act2_borrowed_bed": 0.635, "act2_closing_market": 0.607,
	"act2_false_pass": 0.378, "act2_fisher_smokehouse": 0.305,
	"act2_gart_last_offer": 0.628, "act2_gart_xiii": 0.362,
	"act2_grain_ledger": 0.532, "act2_guard_change": 0.332,
	"act2_horseshoe_on_door": 0.367, "act2_hunter_shelter": 0.362,
	"act2_marked_contractor": 0.661, "act2_pine_marks": 0.26,
	"act2_price_of_protection": 0.655, "act2_rope_under_bridge": 0.63,
	"act2_salt_for_flour": 0.39, "act2_sealed_granary": 0.3,
	"act2_snare_on_trail": 0.69, "act2_three_stone_knocks": 0.28,
	"act2_two_captains_yard": 0.67, "act2_watchtower_whistle": 0.267,
	"act2_wheel_wager": 0.647, "act2_white_dust": 0.26
}

class Light extends Node:
	var lift: Node
	var pane: TextureRect

	func _process(_delta: float) -> void:
		var elevation := clampf(lift.elevation, 0.0, 1.0)
		var tilt: Vector2 = lift.angles
		pane.self_modulate.a = clampf(0.87 * elevation + tilt.x * 0.7 + tilt.y * 0.43, 0.0, 0.96)


static func _window(button: Button) -> void:
	var arch := button.get_node("PrintedAperture") as TextureRect
	if arch.has_node("Glass"):
		return
	arch.texture = null
	UI.place(arch, Rect2(Vector2.ZERO, button.size))
	var glass := SKIN._new_art(arch, "Glass", GLASS, button.size)
	var glint := SKIN._new_art(glass, "Reflection", GLINT, button.size)
	glint.self_modulate.a = 0.0
	var lift := button.get_node_or_null("TableCardLift")
	if lift == null:
		lift = button.get_node_or_null("PhysicalCardLift")
	if lift != null:
		var light := Light.new()
		light.name = "WindowLight"
		light.lift = lift
		light.pane = glint
		button.add_child(light)


static func _portrait(art: TextureRect, id: String) -> void:
	# Keep Art.texture intact for live motion and the full-size lore reader.
	UI.fit_art(art, AREA, true)
	art.self_modulate.a = 0.0
	var portrait := art.get_node_or_null("Portrait") as TextureRect
	if portrait == null:
		portrait = SKIN._new_art(art, "Portrait", null, AREA.size)
	if art.texture == null:
		portrait.texture = null
		return
	var crop := AtlasTexture.new()
	crop.atlas = art.texture
	crop.region = crop_region(art.texture.get_size(), id, AREA.size.aspect())
	portrait.texture = crop


static func crop_region(full: Vector2, id: String, aspect: float) -> Rect2:
	var width := minf(full.x, roundf(full.y * aspect))
	var height := minf(full.y, roundf(full.x / aspect))
	var center := float(CENTERS.get(id, 0.5)) * full.x
	var left := roundf(center - width * 0.5)
	if id == "death_wager":
		left -= 7.0
	return Rect2(clampf(left, 0.0, full.x - width), roundf((full.y - height) * 0.5), width, height)


# The physical sheet and the flat journal have different fixed footprints.
# Keep the window registered to the arch. Give the small type a wider band.
static func spread_art(box: Rect2) -> Rect2:
	var ratio := box.size / Vector2(185, 338)
	return Rect2(box.position + AREA.position * ratio, AREA.size * ratio)


static func spread_title(box: Rect2) -> Rect2:
	return Rect2(box.position + box.size * Vector2(0.095, 0.631), box.size * Vector2(0.81, 0.197))


static func spread_seal(box: Rect2) -> Rect2:
	return Rect2(box.position + box.size * Vector2(0.13, 0.839), box.size * Vector2(0.74, 0.075))


static func spread_grade(state: Node, id: String) -> int:
	# History stores no snapshot of party health or the wizard's mark.
	# Only ordinary Act I fights have a printed risk on their deal.
	if id.is_empty() or id.begins_with("act2_") or id == state.BOSS_CARD_ID:
		return 0
	var card: RunCardData = state.get_card(id)
	return clampi(card.tier + 1, 1, 3) if card != null and card.resolution_type == "combat" else 0


static func apply(button: Button, grade: int) -> void:
	if not button.has_node("PrintedOfferRule"):
		return
	button.set_meta("chapel_v23", true)
	button.set_meta("frame_grade", grade)
	button.set_meta("reading_stock", PAPER)
	for key in ["Type", "TarotTypeMark", "Description", "Hint", "DS3Roman", "DS3ArtWell", "PrintedWear", "PrintedOfferRule"]:
		button.get_node(key).hide()
	var frame := button.get_node("DS3CardFrame") as TextureRect
	frame.texture = FACE
	frame.set_meta("open_face", FACE)
	_window(button)
	_portrait(button.get_node("Art"), button.get_meta("card_id"))
	var title := button.get_node("Title") as Label
	# Forget the previous slot's compressed line before sizing its replacement.
	title.remove_meta("offer_regular")
	title.remove_meta("offer_text_width")
	title.scale.x = 1.0
	UI.style_label(title, Rect2(24, 221, 137, 54), 20, Color("ead9b9"), true)
	title.add_theme_constant_override("line_spacing", -2)
	SKIN.fit_table_copy(title, 20, 15, 2)
	var seal := button.get_node("PrintedFooterSeal") as TextureRect
	seal.texture = SEALS[grade]
	UI.place(seal, Rect2(24, 286, 137, 22))
	seal.show()


static func swap_notice(button: Button, active: bool) -> void:
	if not button.has_meta("chapel_v23"):
		SKIN.update_printed_footer(button)
		return
	button.get_node("PrintedFooterSeal").visible = not active
	var hint := button.get_node("Hint") as Label
	hint.visible = active
	if active:
		UI.style_label(hint, Rect2(18, 282, 149, 27), 15, Color("ead9b9"), true, false)
