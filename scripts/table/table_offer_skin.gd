extends RefCounted

# D274 approved two-card parchment face. Only the live Table offer Buttons use it.
const PAPER_SHADER: Shader = preload("res://shaders/table_offer_parchment.gdshader")
const ENGRAVING_SCRIPT: Script = preload("res://scripts/table/table_offer_engraving.gd")
const ART_FRAME_ASSET := preload("res://scripts/table/table_offer_frame_asset.gd")
const DS3_CARD := preload("res://scripts/ui/card_ds3_skin.gd")
const CARD_SIZE := Vector2(272.0, 338.0)
const LEFT_CARD_POSITION := Vector2(349.0, 329.0)
const RIGHT_CARD_POSITION := Vector2(659.0, 329.0)
const SINGLE_CARD_POSITION := Vector2(504.0, 329.0)
const LEFT_CARD_ROTATION := -0.010
const RIGHT_CARD_ROTATION := 0.010
const PAIR_GAP := 41.0

# Both acts use the same table center. A lone offer stays in its original slot.
static func offer_origin(slot: Vector2, width: float) -> Vector2:
	var origin := slot + Vector2((CARD_SIZE.x - width) * 0.5, 0)
	if OS.get_environment("MISDEAL_CARDS51") != "0" and slot != SINGLE_CARD_POSITION:
		var center := SINGLE_CARD_POSITION.x + CARD_SIZE.x * 0.5
		origin.x = center + PAIR_GAP * 0.5 if slot.x > SINGLE_CARD_POSITION.x else center - PAIR_GAP * 0.5 - width
	return origin

const BRONZE := Color("#a66b3d")

# Presentation-only short copy for the printed Act I face. Canonical card
# resources remain immutable; the full reader still uses card_text.
const PRINTED_PREVIEWS := {
	"lost_purse": "Монеты в кошеле. Мёртвая рука сжимается.",
	"whispering_well": "Чёрная вода шепчет знакомыми голосами.",
	"bone_warden": "Удар по площади. Подкрепление при 50% здоровья.",
	"gravedigger_shop": "По одному боевому секрету на героя.",
	"ash_rest": "Тёплый пепел хранит следы былых спутников.",
	"wizard_tithe": "Золото, кровь или долг волшебнику.",
}

static func authored_printed_preview(card: RunCardData) -> String:
	return String(PRINTED_PREVIEWS.get(card.card_id, card.card_preview))

static func prepare(button: Button) -> void:
	# D315: visual source of truth is the user-approved DS3 card sheet.
	# DS2 is a safe fallback only when optional binaries fail to import.
	if DS3_CARD.apply_table(button, false, true):
		return
	button.custom_minimum_size = CARD_SIZE
	button.size = CARD_SIZE
	button.clip_contents = true
	if button.has_node("ParchmentFace"):
		return
	var paper := ColorRect.new()
	paper.name = "ParchmentFace"
	paper.position = Vector2(4.0, 4.0)
	paper.size = CARD_SIZE - Vector2(8.0, 8.0)
	paper.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var paper_material := ShaderMaterial.new()
	paper_material.shader = PAPER_SHADER
	paper.material = paper_material
	button.add_child(paper)
	button.move_child(paper, 0)
	var mount := _strip(button, "IllustrationMount", Vector2(8.0, 8.0), Vector2(256.0, 152.0), Color("#3d281a"))
	button.move_child(mount, 1)
	var action := _strip(button, "ChooseFace", Vector2(18.0, 302.0), Vector2(236.0, 29.0), Color("#66231d"))
	button.move_child(action, 2)
	var top_edge := _strip(button, "ChooseEdgeTop", Vector2(18.0, 302.0), Vector2(236.0, 2.0), BRONZE)
	button.move_child(top_edge, 3)
	var bottom_edge := _strip(button, "ChooseEdgeBottom", Vector2(18.0, 329.0), Vector2(236.0, 2.0), BRONZE)
	button.move_child(bottom_edge, 4)
	var divider := _strip(button, "InscriptionDivider", Vector2(42.0, 216.0), Vector2(188.0, 1.0), Color("#a77a50"))
	button.move_child(divider, 5)
	var art := button.get_node("Art") as TextureRect
	_set_rect(art, Vector2(12.0, 12.0), Vector2(248.0, 144.0))
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	var title := button.get_node("Title") as Label
	_set_rect(title, Vector2(16.0, 161.0), Vector2(240.0, 44.0))
	title.add_theme_font_size_override("font_size", 18)
	title.add_theme_color_override("font_color", Color("#332119"))
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	title.clip_text = true
	var category := button.get_node("Type") as Label
	_set_rect(category, Vector2(20.0, 202.0), Vector2(232.0, 17.0))
	category.add_theme_font_size_override("font_size", 11)
	category.add_theme_color_override("font_color", Color("#5b4531"))
	var description := button.get_node("Description") as Label
	_set_rect(description, Vector2(22.0, 223.0), Vector2(228.0, 74.0))
	description.add_theme_font_size_override("font_size", 13)
	description.add_theme_color_override("font_color", Color("#3b2a22"))
	description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	description.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	description.clip_text = true
	var choose := button.get_node("Hint") as Label
	_set_rect(choose, Vector2(22.0, 306.0), Vector2(228.0, 22.0))
	choose.add_theme_font_size_override("font_size", 14)
	choose.add_theme_color_override("font_color", Color("#ffe1aa"))
	choose.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	choose.clip_text = true
	var mark := button.get_node("Mark") as Label
	_set_rect(mark, Vector2(20.0, 18.0), Vector2(230.0, 25.0))
	mark.add_theme_font_size_override("font_size", 12)
	mark.clip_text = true
	for data in [["CornerTL", Vector2(7.0, 157.0)], ["CornerTR", Vector2(243.0, 157.0)], ["CornerBL", Vector2(7.0, 301.0)], ["CornerBR", Vector2(243.0, 301.0)]]:
		var ornament := Label.new()
		ornament.name = String(data[0])
		ornament.text = "◆"
		ornament.position = data[1]
		ornament.size = Vector2(22.0, 22.0)
		ornament.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ornament.add_theme_color_override("font_color", BRONZE)
		ornament.add_theme_font_size_override("font_size", 12)
		button.add_child(ornament)

	# Engraved bronze outline and artwork mount detailing. Neither layer
	# owns input; selection remains on the original whole-card Button.
	var inner_frame := Panel.new()
	inner_frame.name = "InnerEngravedFrame"
	inner_frame.position = Vector2(8.0, 8.0)
	inner_frame.size = Vector2(256.0, 322.0)
	inner_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var edge_style := StyleBoxFlat.new()
	edge_style.draw_center = false
	edge_style.border_width_left = 1
	edge_style.border_width_top = 1
	edge_style.border_width_right = 1
	edge_style.border_width_bottom = 1
	edge_style.border_color = Color(0.58, 0.35, 0.19, 0.65)
	inner_frame.add_theme_stylebox_override("panel", edge_style)
	button.add_child(inner_frame)
	_strip(button, "ArtRimTop", Vector2(10.0, 10.0), Vector2(252.0, 2.0), Color("#aa794b"))
	_strip(button, "ArtRimBottom", Vector2(10.0, 158.0), Vector2(252.0, 2.0), Color("#aa794b"))
	_strip(button, "ActionHairline", Vector2(33.0, 299.0), Vector2(206.0, 1.0), Color("#a37a4a"))
	var glow := _strip(button, "ChooseGleam", Vector2(34.0, 304.0), Vector2(204.0, 1.0), Color(0.87, 0.63, 0.36, 0.48))
	var engraving := Control.new()
	engraving.name = "OfferEngraving"
	engraving.size = CARD_SIZE
	engraving.mouse_filter = Control.MOUSE_FILTER_IGNORE
	engraving.set_script(ENGRAVING_SCRIPT)
	button.add_child(engraving)
	button.mouse_entered.connect(_set_hover_visual.bind(button, true))
	button.mouse_exited.connect(_set_hover_visual.bind(button, false))
	# D278: a real transparent WebP border, extracted from authored art.
	# Existing paper/art/title/type/description/CTA stay editable and live.
	var frame_texture: Texture2D = ART_FRAME_ASSET.get_texture()
	if frame_texture != null:
		var frame_art := TextureRect.new()
		frame_art.name = "IllustratedFrame"
		frame_art.position = Vector2.ZERO
		frame_art.size = CARD_SIZE
		frame_art.texture = frame_texture
		frame_art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		frame_art.stretch_mode = TextureRect.STRETCH_SCALE
		frame_art.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		frame_art.mouse_filter = Control.MOUSE_FILTER_IGNORE
		button.add_child(frame_art)
		# Replace the D277 procedural fittings; never stack two sets of filigree.
		for name in ["OfferEngraving", "InnerEngravedFrame", "ArtRimTop", "CornerTL", "CornerTR", "CornerBL", "CornerBR"]:
			var old_detail: CanvasItem = button.get_node_or_null(name) as CanvasItem
			if old_detail != null:
				old_detail.visible = false



# Glints are visual feedback on the existing whole-card Button. These
# callbacks never select a card or alter RunState.
static func _set_hover_visual(button: Button, hovering: bool) -> void:
	var face := button.get_node_or_null("ChooseFace") as ColorRect
	var gleam := button.get_node_or_null("ChooseGleam") as ColorRect
	if face == null or gleam == null:
		return
	if hovering and not button.disabled:
		face.color = Color("#8b3025")
		gleam.color = Color(1.0, 0.78, 0.46, 0.88)
	else:
		face.color = Color("#66231d")
		gleam.color = Color(0.87, 0.63, 0.36, 0.48)
	var frame_art := button.get_node_or_null("IllustratedFrame") as TextureRect
	if frame_art != null:
		frame_art.modulate = Color(1.0, 0.99, 0.93) if hovering and not button.disabled else Color(0.95, 0.93, 0.87)


static func short_description(original: String, max_copy: int = 100) -> String:
	var plain := original.replace("\n", " ").strip_edges()
	if plain.length() <= max_copy:
		return plain
	var clipped := plain.substr(0, max_copy)
	var word_end := clipped.rfind(" ")
	if word_end >= maxi(12, int(max_copy * 0.5)):
		clipped = clipped.substr(0, word_end)
	return clipped.strip_edges() + "…"

static func style_hold_button(button: Button) -> void:
	# Stay visible above a hovered card, which raises to z_index=20.
	button.z_index = 40
	var idle := StyleBoxFlat.new()
	idle.bg_color = Color("#1c1112")
	idle.border_width_left = 2
	idle.border_width_right = 2
	idle.border_width_top = 2
	idle.border_width_bottom = 2
	idle.border_color = BRONZE
	idle.shadow_color = Color(0.0, 0.0, 0.0, 0.65)
	idle.shadow_size = 4
	var hovered := idle.duplicate() as StyleBoxFlat
	hovered.bg_color = Color("#431d17")
	hovered.border_color = Color("#dfb77e")
	button.add_theme_stylebox_override("normal", idle)
	button.add_theme_stylebox_override("hover", hovered)
	button.add_theme_stylebox_override("pressed", hovered)
	button.add_theme_stylebox_override("disabled", idle.duplicate() as StyleBoxFlat)
	button.add_theme_color_override("font_color", Color("#f2d4a5"))
	button.add_theme_color_override("font_hover_color", Color("#fff0d3"))
	button.add_theme_color_override("font_disabled_color", Color("#a6a09c"))
	button.add_theme_font_size_override("font_size", 12)

static func _strip(host: Control, strip_name: String, at: Vector2, dimensions: Vector2, pigment: Color) -> ColorRect:
	var line := ColorRect.new()
	line.name = strip_name
	line.position = at
	line.size = dimensions
	line.color = pigment
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	host.add_child(line)
	return line

static func _set_rect(target: Control, at: Vector2, dimensions: Vector2) -> void:
	target.position = at
	target.size = dimensions

# Orthographic half-turn, with a nonzero spine at the edge-on pose.
static func _printed_turn(button: Button, phase: float, size_factor: float, revealing: bool) -> void:
	var angle := PI * phase
	DS3_CARD.show_deal_back(button, (phase < 0.5) == revealing)
	button.scale = Vector2(maxf(absf(cos(angle)), 0.022), 1.0) * size_factor

# Move the complete clickable offer with the art, including the landing pose
# of the deal tween. The authored 2D coordinates remain the source of truth.
const CUT_PAPER := preload("res://scripts/table/fate_table_paper.gd")
const HALL_SCALE := 0.76
const HALL_SHIFT := Vector2(0,62)

static func seat(button: Button, progress := 1.0) -> void:
	if button.has_meta("fate_seated"):
		button.position += HALL_SHIFT*progress
		button.scale *= lerpf(1.0,HALL_SCALE,progress)

static func set_seated(button: Button, active: bool) -> void:
	if button.has_meta("fate_seated") == active:
		return
	CUT_PAPER.attach(button,active)
	if active:
		button.set_meta("fate_seated",true)
		seat(button)
	else:
		button.remove_meta("fate_seated")
		button.position -= HALL_SHIFT
		button.scale /= HALL_SCALE

static func _printed_deal_step(t: float, button: Button, rest: Vector2, from_angle: float, to_angle: float) -> void:
	var progress := 1.0 - pow(1.0 - t, 2.4)
	var source := Vector2(165, 485) - button.size * 0.5
	button.position = source.lerp(rest, progress) - Vector2(0, 42 * sin(PI * t))
	button.rotation = lerpf(from_angle, to_angle, progress)
	_printed_turn(button, smoothstep(0.25, 0.92, t), lerpf(0.69, 1.0, progress), true)
	seat(button,progress)
	if button.has_meta("fate_seated"):
		# Land before the existing tween ends. Static friction absorbs
		# the last lateral slip and a smaller pitch rebound.
		var slide := smoothstep(0.62,0.84,t)*(1.0-smoothstep(0.84,1.0,t))
		var contact := clampf((t-0.78)/0.22,0.0,1.0)
		button.position += Vector2(-9,5)*slide
		button.rotation += 0.027*sin(PI*contact)*(1.0-contact)
		button.scale.y *= 1.0-0.035*sin(PI*contact*2.0)*(1.0-contact)

static func _printed_discard_step(t: float, button: Button, start: Vector2, from_angle: float) -> void:
	var target := Vector2(1130, 479) - button.size * 0.5
	var progress := smoothstep(0.0, 1.0, t)
	button.position = start.lerp(target, progress) - Vector2(0, 37 * sin(PI * t))
	button.rotation = lerpf(from_angle, 0.13, progress)
	_printed_turn(button, smoothstep(0.03, 0.83, t), lerpf(HALL_SCALE if button.has_meta("fate_seated") else 1.0, 0.68, progress), false)

static func animate_choice(button: Button, tween: Tween, selected: bool) -> void:
	if selected:
		var center := offer_origin(SINGLE_CARD_POSITION, button.size.x)
		tween.tween_property(button, "position", center - Vector2(0, 17), 0.29).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		tween.tween_property(button, "rotation", 0.0, 0.22)
		tween.tween_property(button, "scale", Vector2.ONE * 1.08, 0.28).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	else:
		tween.tween_method(_printed_discard_step.bind(button, button.position, button.rotation), 0.0, 1.0, 0.30)
		tween.tween_property(button, "modulate:a", 0.0, 0.06).set_delay(0.24)
