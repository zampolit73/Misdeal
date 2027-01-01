extends RefCounted
## Small leaded lights for the study viewer. All painting data lives elsewhere.
const STUDY := preload("res://scripts/dev/cards93_study.gd")
const STOCK := preload("res://scripts/dev/cards97_stock.gd")
const ARCADE := preload("res://assets/pixel/ui/challenge_sanctuary/arcade.webp")
const TRIPTYCH := preload("res://assets/pixel/ui/development_a1/glass.webp")
const RAG := STOCK.RAG
const MIRROR := ["","translate(185 0) scale(-1 1)"]
const LEAD := "180f13"
const RUBY := "b12328"
const AMBER := "ee9835"
const HONEY := "ffce6d"
const BLUE := "345dad"
const JADE := "198075"
const IVY := "769242"
static var cache := {}

static func _path(d: String, pigment: String, w: float=1.4) -> String:
	return '<path d="%s" fill="#%s" stroke="#%s" stroke-width="%s" stroke-linejoin="round"/>'%[d,pigment,LEAD,str(w)]

static func _came(d: String, w: float=1.1, pigment: String=LEAD) -> String:
	return '<path d="%s" stroke="#%s" stroke-width="%s" fill="none" stroke-linecap="round" stroke-linejoin="round"/>'%[d,pigment,str(w)]

static func _ring(r: float, pigment: String, line: String, w: float) -> String:
	return '<circle r="%s" fill="#%s" stroke="#%s" stroke-width="%s"/>'%[str(r),pigment,line,str(w)]

# Each lobe is an individual pane like the eight-part rose in the hall.
static func _rose(x: float,y: float,r: float,tone: String, small := false) -> String:
	var s := '<g transform="translate(%s %s) scale(%s)">'%[str(x),str(y),str(r/40.)]
	s += _ring(40,"100e19","211318",2.7)
	s += _ring(38.7,"261524","c1894a",1.2)
	s += _ring(36.7,tone,"130f15",1.7)
	for i in 8:
		s += '<g transform="rotate(%s)">'%str(45*i)
		s += _path("M0 -37L11 -34L13 -27L5 -23L-7 -25L-9 -34Z",tone if i%2 else "822039",1.5)
		s += _path("M0 -6C-3 -10 -12 -14 -10 -23Q-10 -30 0 -35Q10 -30 10 -23C12 -14 3 -10 0 -6Z",AMBER if i%2 else RUBY,2.2)
		s += _path("M0 -7Q-3 -13 -6 -17L0 -26L6 -17Q3 -13 0 -7Z",RUBY if i%2 else AMBER,1.3)
		if not small:
			s += _came("M-8 -15Q-2 -17 0 -13Q2 -17 8 -15 M0 -26V-35")
			s += _ring_at(0,-26,3.9,HONEY)
			s += _ring_at(4,-22,2.5,"ffab38")
			s += _ring_at(-4,-22,2.5,"ffab38")
			s += _path("M8 -33L12 -36L16 -30L12 -26Z",HONEY,1.5)
		s += '</g>'
	s += _ring(9.3,"dc690e","180e15",2.)
	s += _ring(6.6,"ffde77","74351b",1.3)
	s += _path("M0 -8L1.7 -2L6 0L1.8 2L0 8L-1.8 2L-6 0L-1.7 -2Z","ffefb2",.83)
	return s+'</g>'

static func _ring_at(x: float,y: float,r: float,pigment: String) -> String:
	return '<g transform="translate(%s %s)">'%[str(x),str(y)]+_ring(r,pigment,LEAD,1.35)+'</g>'

static func _marquetry() -> String:
	var s := ""
	for t in MIRROR:
		s += '<g transform="%s">'%t
		s += _path("M7 32H79Q17 37 8 82Z","52101a",2.2)
		s += _path("M8 33H53Q36 38 24 50L9 66Z",RUBY)
		s += _path("M10 35L29 35L12 53Z",AMBER)
		s += _path("M8 52L16 48L10 73Z",AMBER)
		s += _path("M19 36L46 33L34 43L21 49Z",BLUE)
		s += _path("M33 39L48 33L66 33L38 39Z",HONEY)
		s += _came("M9 41L19 36L24 45L28 35 M9 56L15 58 M43 35L50 38 M12 49L8 48",1.05)
		s += _rose(19,43,10.4,"723546",true)
		s += _came("M8 80Q17 36 79 33M8 70V32H70",.94,"ecbb6d")
		# Short ruby and honey inlays under the two sides of the print.
		s += _path("M7 177Q10 197 26 209L42 203Q24 206 7 222Z","71182a")
		s += _path("M7 183L16 199L21 210L11 215L7 210Z",RUBY)
		s += _path("M8 195L18 205L11 212L7 204Z",AMBER)
		s += _path("M10 216L22 206L36 204L18 211Z",HONEY,1.)
		s += _came("M8 179V221Q21 207 45 203",1.1,"c89754")
		s += '</g>'
	return s

# Green and amber lancets inside the carved arch from the sanctuary.
static func _chapel() -> String:
	var s := ""
	for t in MIRROR:
		s += '<g transform="%s">'%t
		s += _path("M17 108C24 87 32 72 57 65Q79 57 93 74V87Q45 87 17 108Z","133934")
		s += _path("M18 105Q31 76 47 70L44 92Z",JADE)
		s += _path("M25 98Q32 83 48 80L40 93Z","88a345")
		s += _path("M40 94Q42 67 63 64Q55 80 59 90Z",AMBER)
		s += _path("M55 90Q52 75 65 62Q82 71 78 87Z",JADE)
		s += _path("M60 89Q59 79 65 73Q72 79 72 88Z",IVY)
		s += _path("M74 87Q76 73 88 72L93 87Z",AMBER)
		s += _came("M27 89L33 91L35 81 M46 76L55 78L57 71 M55 83L74 81 M66 59V75 M75 77L82 83",1.)
		s += _ring_at(65,77,3.2,HONEY)
		s += _came("M17 109Q40 86 92.5 86",3.6,"1e100d")
		s += _came("M17 108Q40 85 92.5 85",1.05,"edb961")
		s += '</g>'
	s += _rose(92.5,79,11.5,"1e4c54",true)
	# A four-lobed small window at the keystone.
	for i in 4:
		s += '<g transform="translate(92.5 45) rotate(%s)">'%str(90*i)
		s += _path("M0 1C-15 -7 -7 -15 0 -14C7 -15 15 -7 0 1Z",RUBY,1.45)
		s += _path("M0 0L-4 -7L0 -12L4 -7Z",AMBER,1.)
		s += '</g>'
	s += _ring_at(92.5,45,4.1,HONEY)
	return s

static func _cathedral(h: float) -> String:
	var s := ""
	var y := 159.-h*.5
	var bottom := 159.+h*.5
	for t in MIRROR:
		s += '<g transform="%s">'%t
		s += '<g transform="translate(0 0) scale(1 %s)">'%str((y-1.)/106.)
		s += _path("M8 105V15L15 8H93V105Z","24356a",2.5)
		s += _path("M8 15H73Q10 46 9 88Z","671b2a",2.)
		s += _path("M10 13L38 10L14 41Z",RUBY)
		s += _path("M16 38L37 13H58L30 51Z",BLUE)
		s += _path("M10 82Q12 38 67 11Q21 46 24 86Z","d37425",2.)
		s += _path("M12 95C21 45 41 30 73 16L38 104H10Z","0e214f")
		s += _path("M10 105V84L23 74L30 105Z",BLUE)
		s += _path("M23 105V67L34 53L45 69V105Z",RUBY,2.2)
		s += _path("M29 105V75L34 64L39 75V105Z",AMBER)
		s += _path("M44 105V58Q53 86 74 104Z",BLUE)
		s += _path("M52 105L56 91L75 105Z",RUBY)
		s += _came("M10 25L45 15M11 37L28 51 M24 22L35 34M39 26L41 10 M9 88L24 91 M23 82H45 M23 94H45 M34 64V105 M45 74L62 91L46 93M64 89L64 104",1.5)
		s += _ring_at(34,82,3.5,"ffe3a1")
		s += _rose(22,23,11,"223565",true)
		s += _came("M8 105V15L15 8H93M11 89V16L17 11H63",1.05,"dca360")
		s += '</g>'
		s += '<g transform="translate(0 %s)">'%str(bottom)
		s += _path("M8 1H93V7Q72 12 33 11L9 7Z",BLUE)
		for i in 6:
			var px := 13+i*14
			s += '<g transform="translate(%s 0)">'%str(px)
			s += _path("M-7 9Q-7 2 0 2Q7 2 7 9Q0 4 -7 9Z",RUBY if i%2 else AMBER,1.1)+'</g>'
		s += '</g></g>'
	s += _rose(92.5,4.+(y-4.)*.5,44.7,BLUE)
	s += _came("M8 %sH177 M8 %sH177"%[str(y-.85),str(bottom+.85)],1.45,"e1af6f")
	return s

# Carved frame from the sanctuary, empty caption band from the A1 triptych.
# Keep the hero above that band outside the sample area.
static func _stone() -> Image:
	var wall := ARCADE.get_image().get_region(Rect2i(282,6,326,864))
	var altar := TRIPTYCH.get_image().get_region(Rect2i(110,0,554,940))
	var frame := Image.create_empty(555,1014,false,Image.FORMAT_RGBA8)
	var cut := STOCK.PAPER.unruled_face().get_image()
	cut.resize(555,1014)
	for i in 1014:
		var y := (i+.5)/3.
		for j in 555:
			var x := (j+.5)/3.
			var edge := minf(x,185.-x)
			if edge<2.6 or y<2.8 or y>335.2:
				continue
			var f := clampf((92.5-edge)/75.5,0.,1.)
			var first := 87.+22.*pow(f,2.6)
			var last := 213.+11.*f*f+8.*pow(f,8.)
			if edge>=17. and y>first and y<last:
				continue
			var col: Color
			if edge<17. or y<=first:
				var sx := (edge-2.6)*54./14.4 if edge<17. else 54.+(edge-17.)*110./75.5
				var sy := (y-3.)*2.56
				if y>121.:
					sy = 302.+(y-121.)*2.15
				if y>298.:
					sy = 682.+(y-298.)*4.68
				col = wall.get_pixel(clampi(int(sx),0,163),clampi(int(sy),0,863))
			else:
				var sx := clampi(roundi(276.-193.*f),82,276)
				var start := 575.+39.*pow(f,6.)
				var sy := lerpf(start,777.,(y-last)/(319.-last))
				col = altar.get_pixel(sx,clampi(roundi(sy),520,910))
			col.a = cut.get_pixel(j,i).a
			frame.set_pixel(j,i,col)
	return frame

static func _sill() -> String:
	var s := _came("M17 233Q20 213 92.5 213Q165 213 168 233",3.4,"20110c")
	s += _came("M17 233Q20 213 92.5 213Q165 213 168 233",1.1,"e3a559")
	for t in MIRROR:
		s += '<g transform="%s">'%t
		s += _came("M17 108V230M14 114V213",1.,"b78454")
		s += _path("M17 233V213Q32 207 48 216Q28 218 17 233Z",JADE)
		s += _path("M17 213V223L27 216Z",AMBER,1.)
		s += _came("M24 229Q25 222 41 219 M18 105Q29 91 46 91",.85,"dfad68")
		s += '</g>'
	return s

static func plate(v: String,h: float,n: int) -> Array:
	var key := v+str(roundi(h*100.))+(str(n) if v=="p" else "")
	if cache.has(key):
		return cache[key]
	var s := _marquetry() if v=="m" else (_chapel()+_sill() if v=="n" else (_vigil(n) if v=="p" else _cathedral(h)))
	var paint := STUDY._plate(s,185,338)
	var output := _stone() if v=="n" else Image.create_empty(555,1014,false,Image.FORMAT_RGBA8)
	var flare := Image.create_empty(555,1014,false,Image.FORMAT_RGBA8)
	var salt := RAG.get_image()
	var clouds := FastNoiseLite.new()
	clouds.seed = 9081
	clouds.frequency = .061
	clouds.fractal_octaves = 4
	for y in 1014:
		for x in 555:
			var c := paint.get_pixel(x,y)
			if c.a<.005:
				continue
			var p := Vector2i(x,y)
			var grain := salt.get_pixel(48+x%416,77+y%600).g-.58
			var cloud := clouds.get_noise_2d(x*.8,y*1.1)
			var scatter := (.79 if v=="o" or v=="n" else .91)+cloud*.48+grain*.79
			var pane := c.v>.29 and c.s>.43
			if v=="p" and y>=791 and x>111 and x<444 and (n==0 or x>int(129+99*n)):
				pane = false
			if pane:
				var low := paint.get_pixel(x-2,y-2).v
				var high := paint.get_pixel(x+2,y+2).v
				var edge := .27 if low<.24 else (-.17 if high<.24 else 0.)
				var l := clampf(.93*scatter+edge,.37,1.37)
				c = c*Color(l,l,l,1.)
				c = c.lerp(Color(1.,.88,.62,c.a),clampf((grain-.066)*1.2,0.,.15))
				var glint := c.lerp(Color(1.,.82,.59),.24)
				glint = glint*Color(1.44,1.51,1.42,1.)
				glint.a = c.a*clampf(.8+cloud*.38+grain,.3,1.)
				flare.set_pixelv(p,glint)
			else:
				c = c*Color(scatter,scatter,scatter,1.)
			output.set_pixelv(p,output.get_pixelv(p).blend(c))
	cache[key] = [ImageTexture.create_from_image(output),ImageTexture.create_from_image(flare)]
	return cache[key]

# The arrangement stays constant. Only the flame-shaped inner panes carry risk.
static func _lamp(x: float,h: float,on: bool) -> String:
	var s := '<g transform="translate(%s 322) scale(1 %s)">'%[str(x),str(h/51.)]
	s += _path("M-15 0V-27Q-15 -42 0 -51Q15 -42 15 -27V0Z","120d15",1.5)
	s += _came("M-15 0V-27Q-15 -42 0 -51Q15 -42 15 -27V0ZM-13 0V-27Q-13 -40 0 -48Q13 -40 13 -27V0",.84,"c99251" if on else "896445")
	s += _path("M-11 -1V-27Q-11 -39 0 -45Q11 -39 11 -27V-1Z","a11f23" if on else "2b2530")
	s += _path("M-10 -22L0 -39L10 -22L0 -4Z","ff9524" if on else "292c3b",1.1)
	s += _came("M-10 -34L10 -21M10 -34L-10 -21M-11 -16H11 M-11 -8L11 -16 M11 -8L-11 -16",1.15)
	if on:
		s += _path("M0 -5C-13 -10 -3 -20 -3 -27L0 -24Q3 -27 1 -34Q17 -11 0 -5Z","ffe073",1.24)
		s += '<path d="M0 -7Q-7 -11 2 -22Q7 -11 0 -7Z" fill="#fff6d7"/>'
	else:
		s += _ring_at(0,-18,2.8,"514149")
	return s+'</g>'

static func _vigil(n: int) -> String:
	var s := ""
	for t in MIRROR:
		s += '<g transform="%s">'%t
		s += _came("M11 198V19L20 10H93 M9 199V18L19 8H93",1.55,"c48843")
		s += '<g transform="translate(0 3) scale(1 .75)">'
		s += _path("M11 68V17L20 9H80Q17 17 11 68Z","351229")
		s += _path("M13 56L14 17L53 12L39 19L27 27Z",RUBY)
		s += _path("M13 40L22 13L34 14L23 30Z",AMBER)
		s += _path("M11 59L13 36L23 31Z",BLUE)
		s += _came("M11 67Q17 17 78 10",1.3,"f1b059")
		s += '</g>'
		s += _rose(22,20,10.4,"4b1130",true)
		s += _path("M10 172Q23 194 59 192L29 201L10 201Z",RUBY)
		s += _came("M11 192L19 187L24 201",1.1,"bc6e33")
		s += _came("M11 197Q61 194 93 196 M13 259H93",1.08,"d1a15b")
		s += _path("M14 319V273L21 264H66Q19 267 36 316L25 321Z","672126")
		s += _path("M18 306Q19 274 41 268Q24 287 32 313Z",RUBY)
		s += _path("M20 286L29 288L20 310Z",AMBER)
		s += _came("M16 276L26 282L31 269 M14 304L33 299L16 290 M33 314L17 313",1.4)
		s += _rose(24,314,8.3,"642126",true)
		s += _came("M15 270Q26 257 66 264 M12 322H93",.86,"da9958")
		s += '</g>'
	if n>0:
		for j in 3:
			s += _lamp(92.5+(j-1)*33.,56. if j==1 else 49.,j<n)
	return s
