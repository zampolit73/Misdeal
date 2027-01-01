extends RefCounted
## Review papers. Sample only project-owned materials. Keep the cut of the same
## offer and hold the material coordinates fixed through its entire lift.
const BASE := preload("res://scripts/dev/cards93_study.gd")
const PAPER := BASE.SKIN.PRINTED
const ARCHIVE := preload("res://assets/pixel/ui/wizard_archive/parchment.webp")
const RAG := preload("res://assets/pixel/ui/cursed_deck_v2/card_face.webp")
const HIDE := preload("res://assets/pixel/ui/physical_cards_c2/bronze_face.webp")
const SIZE := Vector2i(422,676)
const STOCKS := ["a","b","c","K","L"]
const COLORS := {"a":"301a0d","b":"382315","c":"ffdd9f","K":"f9dc9b","L":"361d17"}
static var cache := {}

static func _sample(tex: Texture2D, box: Rect2i) -> Image:
	var swatch := tex.get_image().get_region(box)
	swatch.convert(Image.FORMAT_RGBA8)
	swatch.resize(SIZE.x,SIZE.y,Image.INTERPOLATE_LANCZOS)
	return swatch

static func _substrate(v: String) -> Texture2D:
	var cut := PAPER.unruled_face().get_image()
	if v=="a":
		return PAPER.unruled_face()
	var grain := _sample(RAG,Rect2i(42,50,428,668))
	var page := _sample(ARCHIVE,Rect2i(52,82,560,836))
	var calf := _sample(HIDE,Rect2i(0,0,520,908))
	var skin := v=="c" or v=="K"
	var black := Color("240e0d") if v=="c" else Color("0f1116")
	var raised := Color("772a24") if v=="c" else Color("283341")
	var base := Color("ebd7ae") if v=="b" else Color("e2c38b")
	var rim := Color("785237") if v=="b" else Color("795338")
	var paper := Image.create_empty(SIZE.x,SIZE.y,false,Image.FORMAT_RGBA8)
	for y in SIZE.y:
		var ty := mini(y,SIZE.y-1-y)
		for x in SIZE.x:
			var original := cut.get_pixel(x,y)
			if original.a<.003:
				continue
			var fibre := grain.get_pixel(x,y).g-.57
			var pulp := page.get_pixel(x,y).g-.865
			var d := float(mini(ty,mini(x,SIZE.x-1-x)))
			var c: Color
			if skin:
				# Copper-tooled brass stays above the oxblood or midnight ground.
				var hide := calf.get_pixel(x,y)
				var lit := smoothstep(1.,47.,d+fibre*19.)
				var volume := .12+lit*.48+(hide.r-.12)*2.4+fibre*1.18+pulp*.94
				c = black.lerp(raised,clampf(volume,0.,1.))
				var foil := smoothstep(.20,.35,hide.r)
				c = c.lerp(hide,foil)
				c = original.darkened(.33).lerp(c,smoothstep(.2,3.,d))
			else:
				# An unbroken full-page sample avoids repeating the old paper stain.
				var depth := 1.-smoothstep(-4.,46.,d+fibre*27.)
				var wave := pulp*.83+fibre*(.24 if v=="b" else .55)
				c = base.lerp(rim,depth*.36)+Color(wave,wave*.92,wave*.77,0)
				c = original.lerp(c,smoothstep(1.,10.,d+fibre*6.))
			c.a = original.a
			paper.set_pixel(x,y,c)
	return ImageTexture.create_from_image(paper)

static func page(v: String) -> Texture2D:
	if not cache.has(v):
		cache[v] = _substrate(v)
	return cache[v]

static func arch(v: String, area: Rect2) -> Texture2D:
	# The old arch has a baked-in strip of ochre under its lower curve.
	# Match the new fibre coordinates, retaining the original keyline and engraving.
	var id := "arch"+v+str(area)
	if cache.has(id):
		return cache[id]
	var src := PAPER.aperture().get_image()
	var sheet := page(v).get_image()
	var dim := src.get_size()
	for y in range(int(dim.y*.86),dim.y):
		for x in dim.x:
			var uv := (Vector2(x,y)+Vector2(.5,.5))/Vector2(dim)
			var u := absf(uv.x*2.-1.)
			var dist := (uv.y-1.)*181.+20.*sqrt(maxf(0.,1.-u*u))
			if dist<.9:
				continue
			var pos := Vector2i((area.position+uv*area.size)*Vector2(SIZE)/Vector2(185,338))
			var col := src.get_pixel(x,y)
			var ink := col.lerp(sheet.get_pixelv(pos),smoothstep(.9,2.3,dist))
			ink.a = col.a
			src.set_pixel(x,y,ink)
	cache[id] = ImageTexture.create_from_image(src)
	return cache[id]

static func footer(v: String, n: int) -> Texture2D:
	var key := "foot"+v+str(n)
	if cache.has(key):
		return cache[key]
	var gold := v=="K" or v=="c"
	var solid: String = COLORS[v]
	var branch := "cd9657" if gold else ("84432c" if v=="L" else "67432b")
	var svg := ""
	var extent := 13.0+maxi(0,n-1)*10.0
	# The sprigs end in leaves only. Count solid marks in the clear gap.
	for t in ["","translate(160 0) scale(-1 1)"]:
		svg += '<g transform="%s"><g transform="scale(%.4f 1)" fill="#%s">' % [t,(80.-extent)/66.,branch]
		svg += '<path d="M5 15Q18 4 40 11Q52 14 65 10Q52 16 37 12Q20 7 5 15Z M12 11Q15 4 25 5Q19 6 17 10 M23 9Q29 0 39 5Q29 6 30 10 M35 10Q41 2 51 6Q44 7 42 12 M47 12Q53 5 62 7Q54 9 53 13 M11 13Q19 17 25 11Q24 20 11 13 M23 12Q31 11 36 19Q27 17 23 12 M35 13Q44 12 49 20Q39 18 35 13 M48 14Q57 12 61 17Q54 19 48 14Z"/></g></g>'
	if n==0:
		svg += '<path fill="#%s" d="M73 4A9 9 0 1 1 73 18C86 21 86 2 73 4 M75 7L76 10L80 11L76 12L75 16L74 12L70 11L74 10Z"/>'%solid
	for i in n:
		var x := 80.0+(i-(n-1)*.5)*20.
		svg += '<g transform="translate(%s 11)"><path fill="#%s" d="M0 -9.8L6.8 0L0 9.8L-6.8 0Z"/><path fill="#%s" d="M0 -7V0H-4.7Z M0 7V0H4.7Z"/></g>' % [str(x),solid,("b88448" if gold else "75472a")]
	cache[key] = _aged(BASE._plate(svg,160,22))
	return cache[key]

static func crest(v: String, kind: String) -> Texture2D:
	var key := "type"+v+kind
	if cache.has(key):
		return cache[key]
	var tone: String = COLORS[v]
	var svg := '<g stroke="#%s" fill="none" stroke-width="1.8" stroke-linejoin="round" stroke-linecap="round" transform="translate(66 0)">%s</g>'%[tone,BASE.MARKS.MARKS.get(kind,"")]
	for t in ["","translate(156 0) scale(-1 1)"]:
		svg += '<path transform="%s" fill="#%s" d="M1 12L52 11L60 12L52 13Z M42 9L53 8L58 9L53 10Z M62 12L59 10L59 14Z"/>'%[t,tone]
	cache[key] = _aged(BASE._plate(svg,156,24))
	return cache[key]

static func colophon() -> Texture2D:
	if cache.has("colophon"):
		return cache.colophon
	var svg := ""
	for t in ["","translate(169 0) scale(-1 1)"]:
		svg += '<g transform="%s" fill="none" stroke="#683c23" stroke-width=".95" opacity=".87"><path d="M2 0V33H67 M5 15V30H35 M5 30Q9 10 28 25Q18 22 12 25 M7 25Q20 17 26 30 M2 6Q8 16 15 16Q8 20 5 17 M12 33Q27 25 40 30"/><path fill="#634021" stroke="none" d="M2 18L9 27L4 25Z M5 29Q12 23 20 30Q12 28 5 29 M6 17Q12 17 18 10Q17 18 6 17 M18 33L26 30L24 33Z M33 33Q42 24 57 30Q48 27 43 33Z"/></g>'%t
	cache.colophon = ImageTexture.create_from_image(BASE._plate(svg,169,35))
	return cache.colophon

static func instrument(kind: String) -> Texture2D:
	# The approved R3 astronomical instrument. The central boss carries
	# the real offer's small press mark (swords, shield, crown or event).
	var key := "dial"+kind
	if cache.has(key):
		return cache[key]
	var seal := PAPER.STOCK.R3_ENGRAVING.get_image()
	seal.convert(Image.FORMAT_RGBA8)
	var die := seal.get_region(Rect2i(83,210,256,256))
	die.resize(240,240,Image.INTERPOLATE_LANCZOS)
	var svg := '<g transform="translate(84.5 46)" fill="none" stroke="#ad8052" stroke-width=".72"><circle r="38"/><circle r="35.5"/><circle r="15.5" fill="#39211e"/><circle stroke="#e0b87f" r="14"/></g>'
	for t in ["","translate(169 0) scale(-1 1)"]:
		svg += '<g transform="%s"><g stroke="#ad8052" stroke-width=".78" fill="none"><path d="M2 46H44M4 49H26 M4 43H26 M14 68Q36 68 54 25 M9 27Q32 28 56 70 M4 73Q24 60 14 26 M4 78V57 M4 36V15 M10 76Q14 56 12 40"/><path d="M26 29Q18 18 34 10 Q17 22 36 29Q30 32 26 29Z" fill="#e5b768" stroke="none"/></g>'%t
		for star in [Vector3(33,46,4.2),Vector3(43,12,2),Vector3(12,15,1.5),Vector3(24,75,2.7),Vector3(44,80,1.35),Vector3(31,62,1.5),Vector3(8,18,1),Vector3(30,83,1),Vector3(39,66,.95),Vector3(40,34,1.5)]:
			svg += '<path transform="translate(%s %s) scale(%s)" d="M0 -1.45L.26 -.25L1 0L.26 .25L0 1.45L-.26 .25L-1 0L-.26 -.25Z" fill="#f1c379"/>'%[str(star.x),str(star.y),str(star.z)]
		svg += '</g>'
	var plate := BASE._plate(svg,169,92)
	for y in die.get_height():
		for x in die.get_width():
			var c := die.get_pixel(x,y)
			if c.a<.02 or Vector2(x-120,y-120).length()<46.5:
				continue
			var p := Vector2i(x+134,y+18)
			var base := plate.get_pixelv(p)
			c = Color("f2c382").lerp(Color("b57d41"),clampf(.75-c.r,0.,1.))*Color(1,1,1,minf(c.a*1.4,1.))
			plate.set_pixelv(p,base.blend(c))
	var path: String = BASE.MARKS.MARKS.get(kind,"")
	var center := BASE._plate('<g fill="none" stroke="#ffe6ad" stroke-width="1.8" stroke-linejoin="round" stroke-linecap="round" transform="translate(72.5 34)">'+path+'</g>',169,92)
	plate.blend_rect(center,Rect2i(0,0,507,276),Vector2i.ZERO)
	cache[key] = _aged(plate)
	return cache[key]

static func edge(height: float, dark: bool) -> Texture2D:
	var key := "edge"+str(height)+str(dark)
	if cache.has(key):
		return cache[key]
	var h := roundi(height)+8
	var color := "dea96a" if dark else "372215"
	var shadow := "996235" if dark else "893722"
	var svg := '<g fill="none" stroke="#%s" stroke-width=".85"><rect x="1" y="1" width="173" height="%d"/><rect x="3.5" y="3.5" width="168" height="%d" stroke-width="1.3"/></g>'%[color,h-2,h-7]
	for t in ["","translate(175 0) scale(-1 1)","translate(0 %d) scale(1 -1)"%h,"translate(175 %d) scale(-1 -1)"%h]:
		svg += '<g transform="%s"><path d="M1 1H19L13 4L5 7L3 12L1 21Z" fill="#%s"/><path d="M0 8V0H8L5 3L2 4Z" fill="#%s"/></g>'%[t,shadow,color]
	var border := BASE._plate(svg,175,h)
	# Keep every source corner clear under the mat, including the 2:1 boss art.
	border.fill_rect(Rect2i(12,12,501,(h-8)*3),Color.TRANSPARENT)
	cache[key] = _aged(border)
	return cache[key]

# Broken ink/leaf uses the existing paper tooth, fixed in object coordinates.
static func _aged(plate: Image) -> Texture2D:
	if not cache.has("tooth"):
		cache.tooth = RAG.get_image()
	var grain: Image = cache.tooth
	for y in plate.get_height():
		for x in plate.get_width():
			var c := plate.get_pixel(x,y)
			if c.a<.02:
				continue
			var sample := grain.get_pixel(51+x%416,100+y%509).g
			var fade := clampf(.99+(sample-.6)*.66,.6,1.)
			var light := clampf(.96+(sample-.55)*.61,.72,1.09)
			plate.set_pixel(x,y,c*Color(light,light,light,fade))
	return ImageTexture.create_from_image(plate)
