extends RefCounted
## Isolated print proofs. Call on a fully dealt, resting offer only.
## All variants keep the original Art surface and the physical lift's node list.
const SKIN := preload("res://scripts/ui/card_ds3_skin.gd")
const FONT := preload("res://scripts/ui/misdeal_typography.gd")
const MARKS := preload("res://scripts/ui/tarot_type_marks.gd")
const INK := Color("211308")
const BONE := Color("ffe8b7")
const GOLD := Color("ffcf75")
const PIGMENTS := {"БОЙ":"74251b", "БОСС":"29121a", "ЭЛИТА":"49223c", "СОБЫТИЕ":"184539"}
static var _papers := {}
static var _marks := {}

static func _plate(vector: String, w: int, h: int) -> Image:
	var src := '<svg xmlns="http://www.w3.org/2000/svg" width="%d" height="%d" viewBox="0 0 %d %d">%s</svg>' % [w*3, h*3, w, h, vector]
	var img := Image.new()
	var error := img.load_svg_from_string(src)
	assert(error == OK)
	img.convert(Image.FORMAT_RGBA8)
	return img

static func _trim(v: String, tone: String, foot: bool) -> String:
	var gold := "e6b666"
	var svg := ""
	if v == "A":
		svg += '<g stroke="#%s" fill="none" stroke-width=".95"><path d="M9 27H176 M42 10l-3 6 3 6 M143 10l3 6-3 6"/><path stroke-width="1.6" d="M9 212v76m167-76v76"/></g>' % tone
		if foot:
			svg += '<path stroke="#%s" stroke-width="1.2" d="M17 298h151M31 325h123"/>' % tone
	elif v == "B":
		svg += '<path fill="#%s" d="M7 36V13L13 6H172L178 13V36L169 31H16Z"/>' % tone
		svg += '<g fill="none" stroke="#%s" stroke-width=".8"><path d="M10 27V14L15 9H38M147 9H170L175 14V27M42 12V26M143 12V26"/><path d="M12 29H173" stroke-width="1.4"/></g>' % gold
		if foot:
			svg += '<path fill="#%s" d="M7 298H178V316L166 330H19L7 316Z"/><path stroke="#%s" fill="none" stroke-width=".9" d="M10 301H175M10 314L21 327H164L175 314"/>' % [tone,gold]
	else:
		# A dark binding with scalloped shoulders around the parchment inset.
		svg += '<path fill="#201519" fill-rule="evenodd" d="M4 15L13 4H172L181 15V323L172 334H13L4 323ZM10 33H175V287Q168 287 168 296H17Q17 287 10 287Z"/>'
		svg += '<path fill="none" stroke="#c99b53" d="M7 16L15 7H170L178 16V322L170 331H15L7 322ZM9 33H176V289Q170 289 170 298H15Q15 289 9 289Z M44 10L41 19L44 28 M138 10L141 19L138 28"/>'
		for flip in ["", "translate(185 0) scale(-1 1)"]:
			svg += '<g transform="%s" fill="none" stroke="#e6b963" stroke-width=".85"><path d="M8 293L13 298H8Z M10 320q6 1 9 8L10 326Z M12 29H39"/></g>' % flip
	return svg

static func _paper(v: String, kind: String, foot: bool) -> Texture2D:
	var tone: String = PIGMENTS.get(kind,"184539")
	var key := v + tone + str(foot)
	if _papers.has(key):
		return _papers[key]
	var base: Image = SKIN.PRINTED.rank_face(kind, false).get_image()
	var img := Image.create_empty(370, 676, false, Image.FORMAT_RGBA8)
	var overlay := _plate(_trim(v, tone, foot),185,338)
	overlay.resize(370,676,Image.INTERPOLATE_LANCZOS)
	var fiber := FastNoiseLite.new()
	fiber.seed = 931
	fiber.frequency = .14
	fiber.fractal_octaves = 3
	var tint := Color({"A":"ffedc0","B":"ffe4ac","C":"f3c680"}[v])
	for y in 676:
		for x in 370:
			var c := base.get_pixel(int((x+.5)*422.0/370), y)
			var n := fiber.get_noise_2d(x,y*2)
			var rim := mini(mini(x,369-x),mini(y,675-y))
			var patch := fiber.get_noise_2d(x*.2,y*.16)
			var wear := 1.0-smoothstep(1.0,22.0+patch*16.0,rim)
			var stock := c.lerp(tint,(.36+patch*.10)*(1.0-wear))
			stock = stock.lerp(Color("5e321b"),wear*(.21+.2*patch))
			var pigment := overlay.get_pixel(x,y)
			stock = stock.lerp(pigment,pigment.a*clampf(.94+.12*n+.10*patch,.6,1.0))
			var tooth := n*.044 + patch*.038
			tooth += wear*(smoothstep(.20,.61,n+patch*.55)*.17-.05)
			img.set_pixel(x,y,Color(stock.r+tooth,stock.g+tooth,stock.b+tooth*.84,c.a))
	var texture := ImageTexture.create_from_image(img)
	_papers[key] = texture
	return texture

# Match the lower paper of the arched mask to the new stock. The upper
# engravings and the illustration inside the opening retain their source.
static func _arch(v: String, paper: Texture2D) -> Texture2D:
	var key := "arch"+v
	if _papers.has(key):
		return _papers[key]
	var img: Image = SKIN.PRINTED.aperture().get_image()
	var sheet := paper.get_image()
	var top := 30 if v=="A" else 33
	for y in range(321,362):
		for x in 382:
			var u := absf(x+.5-191.0)/191.0
			var d := y+.5-362.0+40.0*sqrt(1.0-u*u)
			if d<2.0 or x<3 or x>=379:
				continue
			var stock := sheet.get_pixel(20+int(x*330.0/382),2*top+int(y*(190-top)*2.0/362))
			img.set_pixel(x,y,img.get_pixel(x,y).lerp(stock,smoothstep(2.0,5.0,d)))
	var texture := ImageTexture.create_from_image(img)
	_papers[key] = texture
	return texture

static func _mark(v: String, kind: String, tone: String) -> Texture2D:
	var key := v + kind
	if _marks.has(key):
		return _marks[key]
	var svg := ""
	var ink := tone if v == "A" else "ffdf93"
	if v == "C":
		svg += '<path d="M4 1H32V42L18 35L4 42Z" fill="#1d0c0b"/><path d="M5 1H31V40L18 33L5 40Z" fill="#%s" stroke="#dfad62" stroke-width="1.2"/>' % tone
		svg += '<path d="M8 2V35L18 30L28 35V2" fill="none" stroke="#c29156"/><circle cx="18" cy="18" r="17.5" fill="#180f0c"/><circle cx="18" cy="17" r="16" fill="#%s" stroke="#edc17e" stroke-width="1.4"/><circle cx="18" cy="17" r="13.5" fill="none" stroke="#c58e45" stroke-width=".9"/>' % tone
	var offset := "translate(6 5)" if v == "C" else ""
	svg += '<g transform="%s" fill="none" stroke="#%s" stroke-width="2.2" stroke-linejoin="round" stroke-linecap="round">%s</g>' % [offset,ink,MARKS.MARKS.get(kind,"")]
	var tex := ImageTexture.create_from_image(_plate(svg,36 if v=="C" else 24,43 if v=="C" else 24))
	_marks[key] = tex
	return tex

static func _line(label: Label, area: Rect2, point: int, color: Color) -> void:
	SKIN.UNIFIED.style_label(label,area,point,color,true,false)
	while point > 11 and label.get_theme_font("font").get_string_size(label.text,HORIZONTAL_ALIGNMENT_LEFT,-1,point).x > area.size.x:
		point -= 1
		label.add_theme_font_size_override("font_size",point)

static func _footer(btn: Button, v: String, accent: Color) -> void:
	var hint := btn.get_node("Hint") as Label
	var seal := btn.get_node("PrintedFooterSeal") as TextureRect
	seal.position = Vector2(27.5,303)
	seal.size.x = 130
	seal.self_modulate = Color(4.0,4.7,5.1) if v=="C" else Color.WHITE
	if not hint.visible:
		return
	hint.remove_theme_stylebox_override("normal")
	var y := 299 if v == "A" else 301
	var base := INK if v=="A" else BONE
	var impact := accent if v=="A" else GOLD
	var message := hint.text
	var terms := message.split(" · ")
	if message.begins_with("ЗА ПОБЕДУ "):
		terms = PackedStringArray(["ЗА ПОБЕДУ",message.trim_prefix("ЗА ПОБЕДУ ")])
	if terms.size() != 2:
		_line(hint,Rect2(15,y,155,26),17,impact)
		return
	# Keep the live hint text as the sole source. Its children share its lift.
	_line(hint,Rect2(13,y,159,26),12,Color.TRANSPARENT)
	var risk := message.begins_with("РИСК ")
	var cut := 76 if risk else 86
	var price := Label.new()
	price.name = "Stakes"
	hint.add_child(price)
	price.text = terms[0]
	_line(price,Rect2(2,0,cut-5,26),18 if risk else 15,impact if risk else base)
	var payout := Label.new()
	payout.name = "Payout"
	hint.add_child(payout)
	payout.text = terms[1]
	_line(payout,Rect2(cut+4,0,154-cut,26),15 if risk else 18,base if risk else impact)
	var rule := ColorRect.new()
	rule.name = "Divider"
	rule.color = impact
	hint.add_child(rule)
	SKIN.UNIFIED.place(rule,Rect2(cut,5,1,16))

static func apply(btn: Button, v: String) -> void:
	assert(v in ["A","B","C"] and not btn.has_meta("proof"))
	btn.set_meta("proof",v)
	var kind: String = btn.get_node("Type").text
	var tone: String = PIGMENTS.get(kind,"184539")
	var frame := btn.get_node("DS3CardFrame") as TextureRect
	frame.texture = _paper(v,kind,btn.get_node("Hint").visible)
	frame.set_meta("open_face",frame.texture)
	var top := 30 if v=="A" else 33
	btn.get_node("PrintedAperture").texture = _arch(v,frame.texture)
	var window := Rect2(10,top,165,190-top)
	for key in ["Art","PrintedAperture","DS3ArtWell"]:
		SKIN.UNIFIED.place(btn.get_node(key),window)
	var hdr := Color(tone) if v=="A" else BONE
	_line(btn.get_node("Type"),Rect2(45,5 if v=="A" else 7,95,24),16,hdr)
	_line(btn.get_node("DS3Roman"),Rect2(12,5 if v=="A" else 7,29,24),15,INK if v=="A" else GOLD)
	var mark := btn.get_node("TarotTypeMark") as TextureRect
	mark.texture = _mark(v,kind,tone)
	mark.self_modulate = Color.WHITE
	SKIN.UNIFIED.place(mark,Rect2(140,10,33,40) if v=="C" else Rect2(149,7 if v=="A" else 9,20,20))
	var title := btn.get_node("Title") as Label
	var body := btn.get_node("Description") as Label
	SKIN.UNIFIED.style_label(title,Rect2(13,181,159,48),22,Color(tone) if v=="A" else INK,true)
	title.add_theme_constant_override("line_spacing",-3)
	SKIN.fit_table_copy(title,22,15,2)
	var rule := btn.get_node("PrintedOfferRule") as TextureRect
	rule.position.y = 227
	rule.size.y = 8
	SKIN.UNIFIED.style_label(body,Rect2(14,234,157,60),18,INK,true)
	body.add_theme_font_override("font",FONT.face(true,v=="A"))
	body.add_theme_constant_override("line_spacing",-2)
	SKIN.fit_table_copy(body,16 if v=="A" else 17,13,3)
	_footer(btn,v,Color(tone))
