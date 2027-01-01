extends RefCounted
## CARDS 9.3 second sheet. Only the comparison driver calls these layouts.
const PROOF := preload("res://scripts/dev/cards93_study.gd")
const SKIN := PROOF.SKIN
const CREAM := Color("ffebbd")
const GOLD := Color("ffd17a")
const INK := Color("21130a")
const DARK := "171319"
const COLORS := {"БОЙ":"6d2018","ЭЛИТА":"4b2246","БОСС":"421426","СОБЫТИЕ":"174236"}
static var _cache := {}

static func _d(tone: String) -> String:
	# Edge-to-edge picture, with the title in the shadow below the subject.
	var ink := '<path d="M6 228H179V299H6Z" fill="#181419" opacity=".96"/>'
	ink += '<path fill="#171218" d="M6 5H179V23L163 35H22L6 23Z"/>'
	ink += '<path fill="#%s" d="M11 8H174L170 24L161 31H24L15 24Z"/>'%tone
	ink += '<path stroke="#e4b268" fill="none" stroke-width=".85" d="M11 9H174L170 25L161 32H24L15 25Z M44 12V29 M141 12V29 M9 30V211L23 225H162L176 211V30 M7 298H178"/>'
	ink += '<path fill="none" stroke="#97603b" d="M7 25V291L13 297H172L178 291V25"/>'
	for t in ["","translate(185 0) scale(-1 1)"]:
		ink += '<g transform="%s" fill="#eabb6e" stroke="#e6bf78" stroke-width=".9"><path fill="none" d="M10 181Q11 221 42 225M10 206L27 224M9 30L22 42L29 37 M12 218L17 224H12Z"/><path d="M10 166L12 178L10 182L8 178Z M14 33L26 36L21 39Z M10 261L12 266L10 271L8 266Z"/></g>' % t
	return ink

static func _e(tone: String) -> String:
	# Printed title above a wide woodcut, with a separate type line.
	var ink := '<g fill="none" stroke="#684019" stroke-width=".85"><path d="M12 12H173V196H12Z M9 15V195L16 202H169L176 195V15M12 63H173M12 195H173M20 232H165M51 229H134 M10 296V243 M175 296V243"/>'
	ink += '<path stroke-width="1.4" d="M13 65H172M12 193H173"/></g>'
	ink += '<g fill="#%s"><path d="M10 206H39L44 215L39 225H10L14 215ZM175 206H146L141 215L146 225H175L171 215Z"/><path d="M92.5 227L97 232L92.5 237L88 232Z"/></g>' % tone
	for t in ["","translate(185 0) scale(-1 1)"]:
		ink += '<g transform="%s" fill="#6f2e1d" stroke="#6b351d" stroke-width=".7"><path d="M9 9H35L20 12Q12 12 10 31Z M10 42Q12 60 21 60L41 63H9Z M19 222L22 226L17 224Z"/><path fill="none" d="M12 11Q29 11 21 18Q16 21 17 14M12 62Q27 60 22 55Q17 52 18 59M8 238Q13 250 10 258"/></g>'%t
	return ink

static func _f(tone: String) -> String:
	# Two pointed ribs, one roundel, and tinted lancets on either side.
	var ink := '<path d="M5 165V12L13 5H172L180 12V165H168V94Q168 53 92.5 20Q17 53 17 94V165Z" fill="#121724"/>'
	ink += '<path d="M6 146H179V222L169 232H16L6 222Z" fill="#171621"/>'
	ink += '<path d="M8 148H177V173H8Z" fill="#%s"/>' % tone
	ink += '<g fill="none" stroke="#bd8b45" stroke-width="1.2"><path d="M7 146H178 M7 175H178 M17 148V94Q17 53 92.5 20Q168 53 168 94V148 M13 146V95Q13 50 92.5 15Q172 50 172 95V146 M8 144V14L14 8H171L177 14V144 M8 180V221L16 229H169L177 221V180 M44 152V169 M141 152V169"/>'
	ink += '<path stroke="#f0cc82" stroke-width=".7" d="M19 144V94Q19 53 92.5 22Q166 53 166 94V144 M12 177H173 M19 227H166"/></g>'
	for t in ["","translate(185 0) scale(-1 1)"]:
		ink += '<g transform="%s" stroke="#d7a553" stroke-width=".9"><path fill="#254051" d="M12 65V17L17 12H75Q61 20 49 29L35 40Q21 50 12 65Z"/><path fill="#632c2b" d="M13 61V21Q26 33 17 50Z M30 13H67L44 27Q45 15 30 13Z"/>'%t
		ink += '<path fill="#152130" d="M13 17L24 28M13 47L26 34M23 12L27 26M56 12L35 27M43 13L33 24"/><circle cx="29" cy="29" r="13" fill="#261c2a"/>'
		for i in 8:
			ink += '<path transform="rotate(%d 29 29)" d="M29 29Q22 23 29 17Q36 23 29 29Z" fill="%s" stroke-width=".62"/>'%[i*45,"#8d3932" if i%2 else "#385361"]
		ink += '<circle cx="29" cy="29" r="3" fill="#c3843e"/><path fill="none" d="M10 76V140M13 115L17 122L13 131 M10 190L8 204L10 215 M10 249V288L15 293"/><path fill="#f7d07b" d="M12 85L15 90L12 95L9 90Z M12 217L19 224H12Z"/></g>'
	ink += '<path fill="#171621" d="M7 300H178V321L169 331H16L7 321Z"/><path stroke="#cea160" fill="none" d="M11 302H174M11 320L18 328H167L174 320"/>'
	return ink

static func _overlay(v: String, kind: String) -> Texture2D:
	var tone: String = COLORS.get(kind,"174236")
	var key := v+tone
	if _cache.has(key):
		return _cache[key]
	var svg := _d(tone) if v=="D" else (_e(tone) if v=="E" else _f(tone))
	var img := PROOF._plate(svg,185,338)
	var stock := SKIN.PRINTED.unruled_face().get_image()
	stock.resize(555,1014,Image.INTERPOLATE_BILINEAR)
	for y in img.get_height():
		var py := float(y)/3.0
		for x in range(17,538):
			var c := img.get_pixel(x,y)
			if v=="D" and py>116 and py<230 and x>=18 and x<537:
				var shadow := Color("171319")
				shadow.a = smoothstep(117,192,py)*.98
				c = shadow.blend(c)
			if c.a<.01:
				continue
			var tooth := stock.get_pixel(x,y).g-.56
			var strength := .18 if c.r<.5 else .47
			img.set_pixel(x,y,Color(c.r+strength*tooth,c.g+strength*tooth,c.b+strength*tooth*.8,c.a))
	var tex := ImageTexture.create_from_image(img)
	_cache[key] = tex
	return tex

static func apply(b: Button, v: String) -> void:
	var kind: String = b.get_node("Type").text
	var tone := Color(COLORS.get(kind,"174236"))
	var frame := b.get_node("DS3CardFrame") as TextureRect
	frame.texture = SKIN.PRINTED.rank_face(kind,false)
	frame.set_meta("open_face",frame.texture)
	var opening: Rect2 = {"D":Rect2(6,12,173,216),"E":Rect2(12,64,161,131),"F":Rect2(9,13,167,141)}[v]
	for key in ["Art","DS3ArtWell"]:
		SKIN.UNIFIED.place(b.get_node(key),opening)
	var ink := b.get_node("PrintedAperture") as TextureRect
	ink.texture = null
	SKIN.UNIFIED.place(ink,Rect2(0,0,185,338))
	# The physical lift projects the four corners of each quad. Give the
	# ornament around each line a matching baseline throughout the tilt.
	var print_layer := _overlay(v,kind)
	var cuts: Array = {"D":[0,38,115,169,229,299,338], "E":[0,62,197,234,299,338], "F":[0,144,175,233,299,338]}[v]
	_bands(ink,print_layer,cuts)
	var row: int = {"D":20,"E":215,"F":160}[v]
	PROOF._line(b.get_node("DS3Roman"),Rect2(13,row-11,28,22),15,CREAM)
	PROOF._line(b.get_node("Type"),Rect2(46,row-11,93,22),16,tone if v=="E" else CREAM)
	var mark := b.get_node("TarotTypeMark") as TextureRect
	mark.texture = PROOF._mark("B",kind,tone.to_html(false))
	mark.self_modulate = Color.WHITE
	SKIN.UNIFIED.place(mark,Rect2(147,row-10,20,20))
	var title := b.get_node("Title") as Label
	var y: int = {"D":174,"E":14,"F":178}[v]
	SKIN.UNIFIED.style_label(title,Rect2(14,y,157,48),22,tone if v=="E" else CREAM,true)
	title.add_theme_constant_override("line_spacing",-3)
	# Leave room for the lower corners on a long second line.
	SKIN.fit_table_copy(title,20 if kind=="БОСС" and v!="F" else 22,15,2)
	var desc := b.get_node("Description") as Label
	var lower := 231 if v=="D" else 235
	SKIN.UNIFIED.style_label(desc,Rect2(14,lower,157,60),17,Color("f4dbb6") if v=="D" else INK,true)
	desc.add_theme_font_override("font",PROOF.FONT.face(true,false))
	desc.add_theme_constant_override("line_spacing",-2)
	SKIN.fit_table_copy(desc,17,13,3)
	var rule := b.get_node("PrintedOfferRule") as TextureRect
	rule.visible = v=="D"
	rule.self_modulate = Color(4,5,6)
	SKIN.UNIFIED.place(rule,Rect2(28,221,129,8))
	PROOF._footer(b,"C" if v=="F" else "A",tone)
	if v!="F" and b.get_node("Hint").visible:
		b.get_node("Hint").position.y -= 3

static func _bands(ink: TextureRect, print_layer: Texture2D, cuts: Array) -> void:
	for i in range(1,cuts.size()):
		var y0: int = cuts[i-1]
		var height: int = cuts[i]-y0
		var band := TextureRect.new()
		band.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		band.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		var tile := AtlasTexture.new()
		tile.atlas = print_layer
		tile.region = Rect2(0,y0*3,555,height*3)
		band.texture = tile
		ink.add_child(band)
		SKIN.UNIFIED.place(band,Rect2(0,y0,185,height))
