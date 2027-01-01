extends RefCounted
## CARDS 9.5. Framing proofs for the isolated offer reader only.
const G := preload("res://scripts/dev/cards94_tarot.gd")
const UI := G.UI
const INK := G.PROOF
const VARIANTS := ["1","2","3","4"]
# Enamel, lit surface, shade, glint. Zero is reserved for offers without a rating.
const PIGMENTS := [
	["242331","d4ad62","513a29","ffe8b1"],
	["16413c","55dabe","0a3c39","d8fff2"],
	["65310c","ffb535","912f05","fff3af"],
	["66132a","ff4654","7a0018","ffcab0"],
]
const FLIP := ["","translate(185 0) scale(-1 1)"]
static var _cache := {}

static func level(table: Node, b: Button) -> int:
	# The main table owns the grade. Never derive it from type, ordinal or reward.
	if not table.has_method("_risk") or not b.get_node("Hint").text.begins_with("РИСК "):
		return 0
	var card = table._get_button_card(b)
	return table._risk(card) if card!=null else 0

static func _gems(n: int, y: int) -> String:
	var p: Array = PIGMENTS[n]
	var s := '<g transform="translate(92.5 %d)">' % y
	s += '<path d="M-62 -7L-40 -14H40L62 -7L41 9L29 14H-29L-41 9Z" fill="#18171d" stroke="#ca9653" stroke-width="1.3"/>'
	s += '<path d="M-53 -5L-39 -10H39L53 -5L38 5L30 10H-30L-38 5Z" fill="#332321" stroke="#936039"/>'
	for i in 3:
		var x := (i-1)*26
		s += '<g transform="translate(%d 0)"><path fill="#171319" stroke="#f5cc86" stroke-width="1.3" d="M-12 0L0 -13L12 0L0 13Z"/>' % x
		if i<n:
			s += '<path fill="#%s" stroke="#%s" d="M-9 0L0 -10L9 0L0 10Z"/>' % [p[1],p[3]]
			s += '<path fill="#%s" d="M-9 0L-3 3L3 3L9 0L0 10Z M9 0L3 3L3 -3L0 -10Z"/>' % p[2]
			s += '<path fill="#%s" d="M-9 0L0 -10L-3 -3Z M-3 -3L0 -10L3 -3Z M-3 -3L-1 0L-3 2L-5 0Z"/>' % p[3]
		else:
			s += '<path d="M-7 0L0 -8L7 0L0 8Z" fill="#100e15" stroke="#795539"/>'
		s += '</g>'
	return s+'</g>'

static func _thorns(n: int) -> String:
	var p: Array = PIGMENTS[n]
	var s := ""
	for flip in FLIP:
		s += '<g transform="%s">' % flip
		s += '<path d="M6 251V17L17 6H60L45 12L19 18L12 57V227L24 246L60 251Z" fill="#%s" stroke="#c58b53"/>' % p[0]
		s += '<path fill="none" stroke="#%s" stroke-width="%d" d="M46 9L19 12L9 22V226Q11 245 35 249"/>' % [p[1],n+1]
		# The mirrored branches are countable on either edge. Never cover the center.
		for i in n:
			var y := 135+int((i-(n-1)*.5)*61.0)
			s += '<g transform="translate(0 %d)">' % y
			s += '<path fill="#%s" stroke="#e0b979" stroke-width="1.1" d="M7 -30Q17 -15 25 -25L19 -9L30 -4L16 3Q18 14 23 14Q16 15 8 31L5 18V-12Z"/>' % p[0]
			s += '<path fill="#%s" d="M7 21L11 -3L27 -4L14 1Z M9 -12L22 -21L15 -10L10 -6Z"/>' % p[1]
			s += '<path fill="#%s" d="M10 7L12 -4L27 -4L13 -1Z"/><path fill="#%s" d="M13 3L19 9L15 7Z M13 -5L15 -11L9 -8Z"/>' % [p[3],p[2]]
			s += '</g>'
		s += '</g>'
	return s

static func _seal(n: int) -> String:
	var p: Array = PIGMENTS[n]
	var s := '<g transform="translate(92.5 25)">'
	s += '<path d="M-55 -16L-13 -19V7L-47 -1L-40 -7ZM55 -16L13 -19V7L47 -1L40 -7Z" fill="#%s" stroke="#d4984d"/>' % p[0]
	s += '<path d="M-43 -13L-17 -15V0L-38 -3L-34 -7ZM43 -13L17 -15V0L38 -3L34 -7Z" fill="#%s"/>' % p[1]
	s += '<circle r="23.5" fill="#20151e" stroke="#efc276" stroke-width="1.7"/>'
	for j in 16:
		s += '<path transform="rotate(%s)" fill="#e0ae5b" d="M0 -25L2 -21L0 -19L-2 -21Z"/>' % str(j*22.5)
	s += '<circle r="19.8" fill="#%s" stroke="#%s" stroke-width="2"/><circle r="16.8" fill="none" stroke="#e4b670" stroke-width=".7"/>' % [p[0],p[1]]
	# Draw the numeral as a single engraving, so it moves with the upper border.
	for j in n:
		var x := (j-(n-1)*.5)*8.5
		s += '<path transform="translate(%s 0)" fill="#ffedba" d="M-4 -9H4V-7L2 -6V6L4 7V9H-4V7L-2 6V-6L-4 -7Z"/>' % str(x)
	return s+'</g>'

static func _wide(tone: String, rare: bool, n: int, height: float) -> String:
	# The horizon separates the sun from the nameplate. Nothing overlaps the art.
	var y := 139.0-height*.5
	var floor_y := y+height
	var s := '<path fill="#141927" fill-rule="evenodd" d="M5 14L14 5H171L180 14V218H5ZM10 %sH175V%sH10Z"/>' % [str(y-1.0),str(floor_y+1.0)]
	s += '<path fill="none" stroke="#d4a565" stroke-width="1.2" d="M8 215V16L16 8H169L177 16V215Z M9 %sH176 M9 %sH176"/>' % [str(y-1.5),str(floor_y+1.5)]
	s += '<path d="M13 12H172V%sH13Z" fill="#182338" stroke="#89623b"/>' % str(y-6.0)
	# Compass roses and lunar phases on the original dark-blue binding.
	s += '<g transform="translate(92.5 48)"><circle r="34" fill="#1b1d2c" stroke="#c18b50"/><circle r="30" fill="none" stroke="#8d6539"/>'
	for j in 32:
		s += '<path transform="rotate(%s)" d="M0 -14L2 -14L0 -%dL-2 -14Z" fill="#%s"/>' % [str(j*11.25),32 if j%4==0 else (24 if j%2==0 else 19),"f9ce79" if j%2==0 else "b88553"]
	s += '<circle r="14" fill="#d29247" stroke="#f7d084"/><circle r="11" fill="#efc775"/><path fill="#4f2e20" d="M-10 0Q0 -10 10 0Q0 10 -10 0Z"/><circle r="3.7" fill="#f7d684"/><circle r="2.3" fill="#182131"/></g>'
	for t in FLIP:
		s += '<g transform="%s"><path fill="#%s" stroke="#b89358" d="M13 13H51L32 19L19 30L13 47Z"/>' % [t,tone]
		s += '<path fill="none" stroke="#b18c53" stroke-width=".8" d="M13 63Q52 81 92 48M18 35Q41 14 70 22M13 74L43 68L62 75"/>'
		s += '<path fill="#e8c988" d="M38 30A12 12 0 1 0 48 48Q31 49 38 30Z M18 16L20 19L23 20L20 22L18 26L16 22L14 20L16 19Z"/>'
		for star in [[53,30,3],[21,56,3],[53,61,4],[35,60,1.5],[28,28,1.6],[44,20,1.3],[52,46,1.4],[25,72,1.7],[62,21,1.7],[68,72,2.3]]:
			s += '<path transform="translate(%s %s) scale(%s)" fill="#f1cd87" d="M0 -1.4L.27 -.3L1 0L.27 .3L0 1.4L-.27 .3L-1 0L-.27 -.3Z"/>' % [str(star[0]),str(star[1]),str(star[2])]
		s += '</g>'
	if n>0:
		s += _gems(n,207)
	else:
		s += '<path fill="#e8bc74" d="M19 205L80 204L86 206L80 208ZM166 205L105 204L99 206L105 208ZM92.5 199L98 206L92.5 213L87 206Z"/>'
	if rare:
		s += '<path d="M5 222H180V321L170 331H15L5 321Z" fill="#17182a"/><path d="M8 225H177V319L168 328H17L8 319Z" fill="none" stroke="#eabf73"/>'
	s += '<g transform="translate(92.5 302)" fill="#%s">' % ("edc175" if rare else tone)
	for t in ["","scale(-1 1)"]:
		s += '<path transform="%s" d="M8 0Q34 -4 63 1Q41 1 8 0M17 0Q31 -1 36 -9Q26 -9 17 0M28 0Q42 0 48 -7Q35 -6 28 0M23 0Q37 1 42 7Q32 7 23 0M10 0Q21 1 29 9Q17 8 10 0Z"/>' % t
	return s+'<path d="M0 -10L2 -2L12 0L2 2L0 10L-2 2L-12 0L-2 -2Z"/></g>'

static func _frame(v: String, kind: String, n: int, h: float) -> Texture2D:
	var key := [v,kind,n,h]
	if _cache.has(key):
		return _cache[key]
	var rare := kind in ["ЭЛИТА","БОСС"]
	var tone: String = G.BASE.COLORS.get(kind,"174236")
	var svg := _wide(tone,rare,n,h) if v=="4" else G._tarot(tone,rare)
	if n>0:
		match v:
			"1": svg += _gems(n,19)
			"2": svg += _thorns(n)
			"3": svg += _seal(n)
	var plate := INK._plate(svg,185,338)
	var paper := G.SKIN.PRINTED.unruled_face().get_image()
	paper.resize(555,1014,Image.INTERPOLATE_BILINEAR)
	for y in plate.get_height():
		for x in range(14,541):
			var c := plate.get_pixel(x,y)
			if c.a>.01:
				var grain := (paper.get_pixel(x,y).g-.55)*(.15 if c.r<.5 else .42)
				plate.set_pixel(x,y,Color(c.r+grain,c.g+grain,c.b+grain*.8,c.a))
	_cache[key] = ImageTexture.create_from_image(plate)
	return _cache[key]

static func apply(b: Button, which: String, rating: int) -> void:
	assert(which in VARIANTS and rating>=0 and rating<=3)
	G.apply(b,"G")
	b.set_meta("frame_grade",rating)
	if rating==0 and which!="4":
		return
	var opening := b.get_node("PrintedAperture") as TextureRect
	for band in opening.get_children():
		band.free()
	var art := b.get_node("Art") as TextureRect
	var h := 165.0/art.texture.get_size().aspect()
	var cuts := [0,52,188,255,309,338]
	if which=="4":
		# Scale uniformly from the live source. No crop, squeeze or duplicated edges.
		var area := Rect2(10,139.0-h*.5,165,h)
		art.get_node("Portrait").free()
		art.self_modulate.a = 1
		UI.place(b.get_node("DS3ArtWell"),area)
		UI.fit_art(art,area,false)
		var title := b.get_node("Title") as Label
		UI.style_label(title,Rect2(14,228,157,62),23,G.CREAM if b.get_node("Type").text in ["ЭЛИТА","БОСС"] else G.INK,true)
		G.SKIN.fit_table_copy(title,23,15,2)
		cuts = [0,83,193,223,292,338]
	G.BASE._bands(opening,_frame(which,b.get_node("Type").text,rating,h),cuts)
