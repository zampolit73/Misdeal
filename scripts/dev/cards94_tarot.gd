extends RefCounted
## Study only. P = revised chronicle / rose window. G = title-only tarot.
const BASE := preload("res://scripts/dev/cards93_layouts.gd")
const PROOF := BASE.PROOF
const SKIN := PROOF.SKIN
const UI := SKIN.UNIFIED
const CREAM := Color("ffedc6")
const INK := Color("23150e")
# Focal points in the original live painting, not in the printed aperture.
const PORTRAIT := {
	"bone_patrol": .46, "death_wager": .50, "act2_grain_ledger": .533,
	"act2_closing_market": .672, "act2_gart_xiii": .37,
}
static var _plates := {}

static func _chronicle(tone: String, has_prize: bool) -> String:
	var svg := '<path fill="none" stroke="#532b13" d="M10 148V18L18 10H167L175 18V148 M13 147V19L19 13H166L172 19V147 M12 175H173 M14 229H171 M29 226H156"/>'
	svg += '<path fill="#%s" d="M8 146H177V173H8Z"/>' % tone
	svg += '<path fill="none" stroke="#eac078" d="M9 148H176 M9 171H176 M44 152V168 M141 152V168"/>'
	if has_prize:
		svg += '<path fill="#%s" d="M8 299H177V319L167 330H18L8 319Z"/><path fill="none" stroke="#deab64" d="M10 302H175M12 318L21 327H164L173 318"/>' % tone
	for t in ["", "translate(185 0) scale(-1 1)"]:
		svg += '<g transform="%s"><path fill="#%s" d="M10 11H44Q16 17 11 45ZM11 142Q19 139 19 129Q22 142 39 144H11Z"/><path fill="none" stroke="#ebc383" d="M12 12H35Q13 16 12 33ZM13 14Q24 17 17 22Q12 24 15 18"/><path fill="#7b4822" d="M8 175L19 175Q9 184 9 201ZM13 228Q13 217 9 209V230H31Z"/></g>' % [t,tone]
	return svg

static func _tarot(tone: String, rare: bool) -> String:
	# Gilded sky. Keep the upper field quiet around the protagonists.
	var night := "171829" if rare else "211b1a"
	var svg := '<path fill="#%s" fill-rule="evenodd" d="M5 16L16 5H169L180 16V254H5ZM12 64Q12 36 35 27Q93 9 150 27Q173 36 173 64V248H12Z"/>' % night
	svg += '<path stroke="#dca962" fill="none" d="M8 251V17L17 8H168L177 17V251Z M13 247V63Q13 37 36 28Q93 10 149 28Q172 37 172 63V247Z M10 248V63Q10 34 35 25Q93 6 150 25Q175 34 175 63V248Z"/>'
	for t in ["","translate(185 0) scale(-1 1)"]:
		svg += '<g transform="%s"><path fill="#%s" stroke="#b88141" stroke-width=".65" d="M11 19L20 11H59Q16 17 11 50Z M12 219Q15 243 47 247H12Z"/>' % [t,tone]
		svg += '<path fill="#efcc8b" d="M21 13L23 19L28 21L23 22L21 29L19 22L14 21L19 19Z M13 33L15 35L13 38L11 35Z M32 12L34 14L32 16L30 14Z M8 102L11 113L8 123L5 113Z M19 235L20 239L24 241L20 242L19 246L17 242L14 241L17 239Z"/>'
		svg += '<path fill="none" stroke="#e0ba79" stroke-width=".9" d="M15 230Q14 243 37 245 M8 77V94 M8 133V215 M26 15Q34 11 44 11"/></g>'
	svg += '<g transform="translate(92.5 18)"><circle r="12" fill="#201b20" stroke="#ce9649"/>'
	for i in 16:
		svg += '<path transform="rotate(%s)" fill="#e6bf79" d="M-1.25 5L0 %dL1.25 5Z"/>' % [str(i*22.5),17 if i%4==0 else (10 if i%2 else 13)]
	svg += '<circle r="5.25" fill="#edc483"/><path d="M0 -4L1 0L0 4L-1 0Z" fill="#733519"/></g>'
	if rare:
		svg += '<path fill="#17182a" d="M6 250H179V320L169 331H16L6 320Z"/><path fill="none" stroke="#dab368" d="M9 252H176V319L167 328H18L9 319Z M17 255H168"/>'
	else:
		svg += '<path fill="none" stroke="#643c22" d="M10 256H175M12 261V306M173 261V306M24 258H161"/>'
	var filigree := "e9bf75" if rare else tone
	svg += '<g transform="translate(92.5 319)" fill="#%s"><path d="M0 -6L2 -2L9 0L2 2L0 6L-2 2L-9 0L-2 -2Z"/>' % filigree
	for t in ["","scale(-1 1)"]:
		svg += '<g transform="%s"><path d="M12 0L54 -1L60 0L54 1Z M14 0Q19 -1 25 -6Q24 -1 14 0M22 0Q30 0 36 -5Q35 0 22 0 M20 0Q27 1 31 5Q25 5 20 0M36 0L43 -4L41 0Z"/></g>' % t
	return svg+'</g>'

static func _ink(kind: String, tarot: bool, prize: bool) -> Texture2D:
	var key := kind + str(tarot) + str(prize)
	if _plates.has(key):
		return _plates[key]
	var tone: String = BASE.COLORS.get(kind,"174236")
	var svg := _tarot(tone,kind in ["ЭЛИТА","БОСС"]) if tarot else _chronicle(tone,prize)
	var image := PROOF._plate(svg,185,338)
	var stock := SKIN.PRINTED.unruled_face().get_image()
	stock.resize(555,1014,Image.INTERPOLATE_BILINEAR)
	for y in image.get_height():
		for x in range(14,541):
			var c := image.get_pixel(x,y)
			if c.a > .01:
				var grain := (stock.get_pixel(x,y).g-.55)*(.15 if c.r<.5 else .42)
				image.set_pixel(x,y,Color(c.r+grain,c.g+grain,c.b+grain*.8,c.a))
	_plates[key] = ImageTexture.create_from_image(image)
	return _plates[key]

static func _portrait(b: Button, opening: Rect2) -> void:
	var art := b.get_node("Art") as TextureRect
	var size := art.texture.get_size()
	var w := minf(size.x,roundf(size.y*opening.size.x/opening.size.y))
	var center := float(PORTRAIT.get(b.get_meta("card_id",""),.5))
	var plate := AtlasTexture.new()
	plate.atlas = art.texture
	plate.region = Rect2(clampf(roundf(center*size.x-w*.5),0,size.x-w),0,w,size.y)
	# Keep the full ViewportTexture and original Art node available to inspection.
	art.self_modulate.a = 0
	var picture := TextureRect.new()
	picture.name = "Portrait"
	picture.texture = plate
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	art.add_child(picture)
	UI.place(picture,Rect2(Vector2.ZERO,opening.size))

static func apply(b: Button, v: String) -> void:
	# Act II seats the deckle and folded corner AFTER physical feedback was
	# bound. Project both as part of this pilot instead of leaving a blank
	# rectangle in the original slot. Act I already walks all children.
	if b.has_node("PhysicalCardLift") and b.has_meta("fate_seated"):
		var planes: Array = b.get_node("PhysicalCardLift").get("_layers")
		for part in ["Deckle","Fold"]:
			var edge := b.get_node_or_null(part)
			if edge!=null and not planes.has(edge):
				planes.append(edge)
	var kind: String = b.get_node("Type").text
	var rare := kind in ["ЭЛИТА","БОСС"]
	var tarot := v=="G"
	var prize: bool = b.get_node("Hint").visible
	var tone := Color(BASE.COLORS.get(kind,"174236"))
	if rare and not tarot:
		BASE.apply(b,"F")
		var heading := b.get_node("Title") as Label
		SKIN.fit_table_copy(heading,20 if kind=="БОСС" else 21,15,2)
		heading.add_theme_color_override("font_color",Color("ffda94"))
		return
	var frame := b.get_node("DS3CardFrame") as TextureRect
	frame.texture = SKIN.PRINTED.rank_face(kind,false)
	frame.set_meta("open_face",frame.texture)
	var opening := Rect2(10,14,165,236) if tarot else Rect2(12,12,161,135)
	for key in ["Art","DS3ArtWell"]:
		UI.place(b.get_node(key),opening)
	var ink := b.get_node("PrintedAperture") as TextureRect
	ink.texture = null
	UI.place(ink,Rect2(0,0,185,338))
	BASE._bands(ink,_ink(kind,tarot,prize),[0,52,188,255,309,338] if tarot else [0,146,174,231,298,338])
	var title := b.get_node("Title") as Label
	UI.style_label(title,Rect2(15,260,155,54) if tarot else Rect2(14,176,157,48),
		22, CREAM if rare else (INK if tarot else tone),true)
	title.add_theme_constant_override("line_spacing",-3)
	SKIN.fit_table_copy(title,20 if kind=="БОСС" else (23 if tarot else 22),15,2)
	b.get_node("PrintedOfferRule").hide()
	if tarot:
		for key in ["Type","DS3Roman","Description","TarotTypeMark","Hint","PrintedFooterSeal"]:
			b.get_node(key).hide()
		_portrait(b,opening)
		return
	PROOF._line(b.get_node("DS3Roman"),Rect2(13,149,28,22),15,CREAM)
	PROOF._line(b.get_node("Type"),Rect2(46,149,93,22),16,CREAM)
	var mark := b.get_node("TarotTypeMark") as TextureRect
	mark.texture = PROOF._mark("B",kind,tone.to_html(false))
	mark.self_modulate = Color.WHITE
	UI.place(mark,Rect2(147,150,20,20))
	var desc := b.get_node("Description") as Label
	UI.style_label(desc,Rect2(14,233,157,62),17,INK,true)
	desc.add_theme_constant_override("line_spacing",-2)
	SKIN.fit_table_copy(desc,17,13,3)
	PROOF._footer(b,"C" if prize else "A",tone)
