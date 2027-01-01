extends RefCounted
## Review-only refinement of V2. All three variants share the stone and live art.
const GLASS := preload("res://scripts/dev/cards98_glass.gd")
const INK := GLASS.STUDY
const SILL := "M17 232C21 222 48 213 92.5 213S164 222 168 232"
# Open the tympanum all the way to the two shoulders of the original arch.
# A shallower sill lets the whole height fit without tightening the portrait.
const OPEN_AREA := Rect2(16,60,153,147)
const VAULT := "M17 109C24 84 45 62 60 62Q79 61 92.5 74Q106 61 125 62C140 62 161 84 168 109"
# The traced crown is 48.2 units below the top of a 185 x 338 card.
# Mirror the two handles along the same horizontal tangent at the crown.
const ROUND_VAULT := "M17 109C22.9 74.75 55.4 48.2 92.5 48.2C129.6 48.2 162.1 74.75 168 109"
const ROUND_AREA := Rect2(16,48,153,147)
static var panes := {}
static var seals := {}

# One garnet quatrefoil, with its own lead setting. The two lancets below
# are cut from the same sheet of blue-grey glass.
static func _lancets() -> String:
	var s := ""
	for t in GLASS.MIRROR:
		s += '<g transform="%s">'%t
		s += GLASS._path("M17 108C25 86 41 68 65 63Q80 62 92.5 76V87C64 87 36 95 17 109Z","37434b",1.6)
		s += GLASS._path("M28 100Q38 78 63 65Q50 78 51 92Z","465e68",1.35)
		s += GLASS._path("M51 91Q51 75 65 64Q80 73 80 87Z","526f77",1.4)
		s += GLASS._path("M65 64Q78 73 80 87L65 88Z","465962",1.3)
		s += GLASS._came("M17 109C36 95 64 87 92.5 87",3.1,"151415")
		s += GLASS._came("M17 109C36 95 64 87 92.5 87",.88,"ad9066")
		s += '</g>'
	return s

static func opening(v: String) -> Rect2:
	if v=="s":
		return ROUND_AREA
	return OPEN_AREA if v=="r" else Rect2(16,85,153,150)

static func _rose(rounded: bool) -> String:
	var mount := "translate(92.5 34) scale(.67)" if rounded else "translate(92.5 45) scale(.93)"
	var s := '<g transform="%s">'%mount
	s += GLASS._ring(14.9,"211c1a","8b7051",.85)
	for i in 4:
		s += '<g transform="rotate(%s)">'%str(90*i)
		s += GLASS._path("M0 0C-14 -8 -5 -13 0 -13C5 -13 14 -8 0 0Z","712932",1.15)
		s += GLASS._path("M0 -2Q-5 -6 -4 -9L0 -12L4 -9Q3 -5 0 -2Z","91383a",.56)
		s += GLASS._came("M-4 -10Q-1 -13 3 -11",.76,"bb785e")+'</g>'
	return s+GLASS._ring(2.7,"d8b885","43261e",1.1)+'</g>'

static func plate(v: String) -> Array:
	if panes.has(v):
		return panes[v]
	var open := v!="q"
	var rounded := v=="s"
	var top := ROUND_VAULT if rounded else VAULT
	var base := 194 if rounded else 206
	var ledge := "M17 %dQ92.5 %d 168 %d"%[base,base-9,base]
	var frame := GLASS._stone()
	var reflection := Image.create_empty(555,1014,false,Image.FORMAT_RGBA8)
	var glass := INK._plate(("" if open else _lancets())+_rose(rounded),185,338)
	var rim := top+" "+ledge if open else SILL
	var bead := INK._plate(GLASS._came(rim,2.8,"151211")+GLASS._came(rim,.85,"977d59"),185,338)
	var hole: Image
	if open:
		var mask := top+"V%dQ92.5 %d 17 %dZ"%[base,base-9,base]
		hole = INK._plate('<path d="'+mask+'" fill="#ffffff"/>',185,338)
	var grain := GLASS.RAG.get_image()
	# Close the previous mount behind the raised rose with dark stone.
	# Mask only the old quatrefoil. Keep the original carved gable.
	var infill: Image
	if rounded:
		infill = INK._plate('<path d="M18 110Q25 72 46 55L92.5 22L139 55Q160 72 167 110Z" fill="#fff"/>',185,338)
	var cloud := FastNoiseLite.new()
	cloud.seed = 9081
	cloud.frequency = .054
	for y in frame.get_height():
		for x in frame.get_width():
			var stone := frame.get_pixel(x,y)
			var field := y>=((base-6)*3 if open else 637) and y<962 and x>=51 and x<504
			if stone.a<.005 and not (open and field):
				continue
			# Quieter metal and a low, even black-paper field below the arch.
			var l := stone.get_luminance()
			var c := Color(l*1.02,l,l*.97,stone.a).lerp(stone,.56)*Color(.78,.77,.77,1.)
			if rounded and y<330 and y>65:
				var a := infill.get_pixel(x,y).a
				if a>0.:
					var value := .09+cloud.get_noise_2d(x,y)*.035+(grain.get_pixel(48+x%416,y+46).g-.58)*.24
					c = c.lerp(Color(value*.94,value,value*1.08,c.a),a*.95)
			if field:
				var texture := grain.get_pixel(48+x%416,77+y%600).g-.58
				var value := clampf(.085+texture*.22+(l-.07)*.047,.045,.135)
				c = Color(value*1.06,value,value*.98,1. if open else stone.a)
			if open:
				c.a *= 1.-hole.get_pixel(x,y).a
			frame.set_pixel(x,y,c)
	# A separate reflection surface covers translucent panes only, never the stone.
	for y in range(63,330):
		for x in range(45,510):
			var p := glass.get_pixel(x,y)
			if p.a<.001:
				continue
			if p.v>.21 and p.s>.12 and (p.b>=p.r or p.g<p.r*.56):
				var fleck := grain.get_pixel(48+x%416,77+y).g-.58
				var bevel := .15 if glass.get_pixel(x-2,y-2).v<.19 else 0.
				var a := clampf(.94+cloud.get_noise_2d(x*.78,y)*.37+fleck*.51+bevel,.52,1.34)
				p *= Color(a,a,a,1.)
				var light := p.lerp(Color("f1d7af") if p.r>p.b else Color("dbe9e4"),.28)
				light.a = p.a*clampf(.42+.18*fleck+.12*sin((x+y)*.026),.28,.59)
				reflection.set_pixel(x,y,light)
			frame.set_pixel(x,y,frame.get_pixel(x,y).blend(p))
	frame.blend_rect(bead,Rect2i(45,130,465,578),Vector2i(45,130))
	panes[v] = [ImageTexture.create_from_image(frame),ImageTexture.create_from_image(reflection)]
	return panes[v]

static func seal(grade: int) -> Texture2D:
	if seals.has(grade):
		return seals[grade]
	var s := ""
	if grade==0:
		# Keep the original crescent for ungraded offers. Exclude both sprigs.
		var src := GLASS.STOCK.footer("K",0).get_image()
		var moon := src.get_region(Rect2i((src.get_width() >> 1)-36,0,72,src.get_height()))
		var sheet := Image.create_empty(411,66,false,Image.FORMAT_RGBA8)
		sheet.blit_rect(moon,Rect2i(0,0,72,moon.get_height()),Vector2i(169,0))
		seals[grade] = ImageTexture.create_from_image(sheet)
	else:
		for i in grade:
			var x := 68.5+(i-(grade-1)*.5)*21.
			s += '<g transform="translate(%s 11)">'%str(x)
			s += '<path fill="#f0d397" d="M0 -8.5L5.8 0L0 8.5L-5.8 0Z"/>'
			s += '<path fill="#bf9558" d="M0 -6.7V0H-4.3Z M0 6.7V0H4.3Z"/></g>'
		seals[grade] = GLASS.STOCK._aged(INK._plate(s,137,22))
	return seals[grade]
