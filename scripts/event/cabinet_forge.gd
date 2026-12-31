extends "res://scripts/event/cabinet_stage.gd"
## Tongs pivot at their rivet. The hammer's striking face and the top
## of the stock share the same height at impact.
var hammer: Node3D
var stock: Node3D
var jaws: Array[Node3D] = []
var relics: Array[Node3D] = []
var hot: StandardMaterial3D
const AWARDS := ["dead_mans_shield","blind_quiver","cracked_focus"]

func build() -> void:
	shadow(.0,.02,4.87,1.47)
	plinth(stage,2.09,.965)
	# Drawn horn, waisted hardy and forge scale.
	plate(stage,Vector3(0,.155,0),PackedVector2Array([
		Vector2(-.714,0),Vector2(.721,0),Vector2(.521,.135),Vector2(.386,.164),
		Vector2(.41,.304),Vector2(.885,.383),Vector2(.987,.563),Vector2(-1.33,.563),
		Vector2(-1.146,.479),Vector2(-.77,.384),Vector2(-.415,.335),Vector2(-.387,.145)
	]),.597,iron)
	box(stage,Vector3(-.026,.725,0),Vector3(2.043,.061,.631),steel)
	box(stage,Vector3(0,.556,.301),Vector3(1.432,.036,.019),brass)
	for s: int in SIDES:
		for j in 4:
			gem(stage,Vector3(s*(.246+j*.14),.632,.301),.035,steel)
		var bed := joint(stage,Vector3(s*1.665,.066,-.094))
		disk(bed,Vector3.ZERO,.38,.118,iron,12)
		rim(bed,Vector3.UP*.068,.335,.037,brass)
		for j in 13:
			gem(bed,Vector3(.234*sin(2.4*j),.073+j*.009,.202*cos(2.4*j)),.101,ember if j%3==1 else dark)
	rim(stage,Vector3(1.743,.263,.321),.174,.025,gilt).rotation.x = PI*.5
	hot = finish("ff6c11",.25,1.33)
	stock = box(stage,Vector3(0,.799,.07),Vector3(.799,.086,.287),hot)
	left.position = Vector3(-.669,.808,.096)
	for s: int in SIDES:
		var arm := joint(left,Vector3(0,0,.031*s))
		jaws.append(arm)
		rod(arm,Vector3(-1.,.122*s,0.),Vector3.ZERO,.034,iron)
		rod(arm,Vector3(-1.036,.127*s,0.),Vector3(-.64,.078*s,0.),.056,hide)
		rod(arm,Vector3.ZERO,Vector3(.183,-.072*s,0.),.035,steel)
		rod(arm,Vector3(.183,-.072*s,0.),Vector3(.389,-.072*s,0.),.032,steel)
	gem(left,Vector3(0,0,.073),.074,gilt)
	hammer = joint(right,Vector3.ZERO)
	rod(hammer,Vector3(-.08,.164,0),Vector3(1.686,.164,0),.059,wood)
	box(hammer,Vector3(0,.166,0),Vector3(.339,.331,.31),iron)
	for s: int in SIDES:
		box(hammer,Vector3(0,.164+s*.14,0),Vector3(.378,.054,.352),steel)
	box(hammer,Vector3(0,.166,.155),Vector3(.109,.105,.032),brass).rotation.z = PI*.25
	for i in 11:
		disk(hammer,Vector3(.871+.076*i,.164,0),.077,.073,brass if i%5==0 else hide).rotation.z = PI*.5
	for i in 3:
		var relic := joint(stage,Vector3.ZERO)
		relics.append(relic)
		relic.hide()
		match i:
			0:
				# Dead man's kite shield with chased rim, boss and rivets.
				var edge := PackedVector2Array([Vector2(0,.533),Vector2(.435,.34),Vector2(.349,-.136),Vector2(0,-.502),Vector2(-.349,-.136),Vector2(-.435,.34)])
				plate(relic,Vector3.ZERO,edge,.116,iron)
				for n in edge.size():
					var a := Vector3(edge[n].x,edge[n].y,.062)
					var next := edge[(n+1)%edge.size()]
					rod(relic,a,Vector3(next.x,next.y,.062),.033,gilt)
					gem(relic,a,.043,steel)
				box(relic,Vector3(0,0,.068),Vector3(.069,.858,.024),steel)
				seal(relic,Vector3(0,.046,.088),.163,roles[0]).rotation.x = PI*.5
			1:
				turn(relic,Vector3.ZERO,[.134,-.497,.221,-.419,.203,.15,.235,.191,.226,.248,.147,.224],hide,12,.046)
				for y: float in [-.372,-.249,.104,.214]:
					rim(relic,Vector3.UP*y,.218,.019,brass)
				for j in 5:
					var x := (j-2)*.08
					var tip := Vector3(x*1.43,.432+sin(7.*j)*.087,0.)
					rod(relic,Vector3(x,.171,0),tip,.017,flax)
					gem(relic,tip,.045,bone).scale = Vector3(.81,2.4,.55)
				seal(relic,Vector3(0,-.048,.219),.126,roles[1]).rotation.x = PI*.5
			2:
				rim(relic,Vector3.ZERO,.416,.038,brass).rotation.x = PI*.5
				for j in 8:
					var a := TAU*j/8.
					gem(relic,Vector3(.414*cos(a),.414*sin(a),0),.046,gilt)
				gem(relic,Vector3.ZERO,.313,roles[2]).scale.y = 1.235
				for j in 4:
					rod(relic,Vector3(.046*(-1 if j%2 else 1),.29-j*.143,.294),Vector3(.046*(1 if j%2 else -1),.147-j*.143,.294),.019,dark)
	embers(32)

func pose() -> void:
	var idx := AWARDS.find(outcome)
	var forged := idx>=0
	var swing := beat(.226,.469,.609)
	var rebound := beat(.61,.729,1.013)
	var shift := smoothstep(.625,.962,t)
	hammer.position = Vector3(.072+.825*shift,.842+.366*swing+.19*rebound-.069*shift,.054)
	hammer.rotation.z = -.215*swing+.067*rebound+.174*shift
	left.position.x = -.669-(.514 if forged else .794)*shift
	left.position.y = .808+.116*beat(.59,.776,1.019)
	for i in 2: jaws[i].rotation.z = (.126*shift+.046*beat(.199,.277,.425))*(1-2*i)
	stock.visible = not forged or t<.692
	hot.emission_energy_multiplier = 1.34+2.61*beat(.507,.628,.968)
	if forged:
		var lift := smoothstep(.659,1.069,t)
		var trophy := relics[idx]
		trophy.visible = lift>.001
		trophy.position = Vector3(-.114,.812+.51*lift,.18+.204*lift)
		trophy.rotation = Vector3(-1.38*(1.-lift),.45*(1.-lift)+.16*sin(t*4.)*lift,-.249*lift if idx==1 else 0.)
		trophy.scale = Vector3.ONE*(.066+.89*lift)
		# Keep the palm on the moving handle through the rebound.
		hold(1,hammer,Vector3(1.192,.236,0),.507,.218,1.013,.218,.294,true)
	else:
		# The abandoned hammer strikes on its own. Both hands draw the tongs clear.
		var pull := smoothstep(.222,.549,t)
		left.position.x = -.669-.74*pull
		hold(1,stage,Vector3(1.743,.437,.321),.29)
	# The tongs settle just after the hammer. Finish before Tarot at 1.32 s.
	hold(0,left,Vector3(-.763,.151,.016),.487,.196,1.024,.196,.282,true)
	burst(Vector3(.04,.877,.134),.604,1.48)
	cue("strike","metal",.598,-8.,.817)
	if forged: cue("temper","metal",.899,-17.,1.493)
	tint = Color("ff7936")
	glow = .976+.133*sin(age*13.)+2.26*beat(.558,.63,.963)
	light_at = Vector3(-.108,1.306,.469)
