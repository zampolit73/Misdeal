extends "res://scripts/event/cabinet_stage.gd"
## The dispatch, letter and shutter share one hinged mail coffer.
var lid: Node3D
var letter: Node3D
var flap: Node3D
var wings: Array[Node3D] = []
var tail: Array[Node3D] = []
var legs: Array[Node3D] = []
var seal_key: Node3D
var march: Node3D
var flight := 0.
const PERCH := Vector3(1.253,.748,-.063)
const PAPER := Vector3(-.647,.416,.037)

func build() -> void:
	shadow(-.694,.025,2.873,1.554)
	shadow(1.236,.025,1.95,1.437)
	left.position = Vector3(-.73,0.,0.)
	plinth(left,1.978,1.01)
	for i in 4:
		box(left,Vector3(0,.174+i*.056,.031),Vector3(1.584,.054,.693),flax if i%2 else bone).rotation.y = -.052+i*.034
	for s: int in SIDES:
		box(left,Vector3(.862*s,.312,0.),Vector3(.093,.34,.872),wood)
		box(left,Vector3(0,.306,.387*s),Vector3(1.761,.317,.081),hide)
		box(left,Vector3(.677*s,.306,.441),Vector3(.128,.339,.034),brass)
		for i in 3:
			gem(left,Vector3(.677*s,.206+.108*i,.47),.029,gilt)
	lid = joint(left,Vector3(0,.486,-.412))
	for i in 6:
		box(lid,Vector3(0,.031,.071+.142*i),Vector3(1.875,.074,.144),wood if i%2 else hide)
	for x: float in [-.842,-.652,.652,.842]:
		box(lid,Vector3(x,.086,.424),Vector3(.079,.04,.879),brass)
		for i in 4:
			gem(lid,Vector3(x,.113,.105+i*.208),.026,gilt)
	rim(lid,Vector3(-.591,.176,.581),.12,.024,gilt).rotation.x = PI*.5
	# The brass hasp closes across the escutcheon.
	seal_key = joint(lid,Vector3(0,.038,.852))
	box(seal_key,Vector3(0,-.115,0),Vector3(.223,.268,.042),brass)
	rim(seal_key,Vector3(0,-.128,.052),.085,.026,iron).rotation.x = PI*.5
	seal(left,Vector3(0,.324,.461),.112,dark).rotation.x = PI*.5
	letter = joint(stage,PAPER)
	box(letter,Vector3.ZERO,Vector3(1.223,.039,.599),bone)
	for j in 5:
		box(letter,Vector3(-.139,.022,-.187+j*.096),Vector3(.601+.181*sin(j*1.98),.01,.015),hide)
	march = joint(letter,Vector3(.346,.032,-.042))
	for s: int in SIDES:
		rod(march,Vector3(.128*s,.0,.036),Vector3(0.,.0,.232),.027,red)
	rod(march,Vector3(0.,0.,-.172),Vector3(0.,0.,.232),.024,red)
	flap = joint(letter,Vector3(0,.037,-.292))
	box(flap,Vector3(0.,.0,.271),Vector3(1.238,.032,.547),bone)
	# The inside of the folded page carries the march order and a tally.
	for j in 4:
		var width: float = [.738,.591,.783,.471][j]
		box(flap,Vector3(-.505+.5*width,-.019,.137+j*.092),Vector3(width,.009,.017),hide)
	for j in 3:
		rod(flap,Vector3(.334+.067*j,-.022,.166),Vector3(.351+.067*j,-.022,.402),.013,red)
	for s: int in SIDES:
		rod(flap,Vector3(.589*s,.023,.016),Vector3(0.,.023,.334),.013,flax)
	seal(flap,Vector3(0,.027,.341),.114,red)
	# Ribs, feet, a beaked skull and separate flight feathers on each wing.
	right.position = PERCH
	disk(stage,Vector3(1.253,.069,-.061),.478,.127,brass,13)
	turn(stage,Vector3(1.253,.127,-.061),[.364,0.,.243,.072,.109,.126,.084,.243,.202,.281,.21,.33,.0,.34],wood,9,.046)
	rod(stage,Vector3(.862,.449,-.061),Vector3(1.651,.449,-.061),.061,gilt)
	var skull := gem(right,Vector3(.241,.231,.046),.152,bone)
	skull.scale.x = 1.14
	gem(right,Vector3(.315,.248,.17),.054,dark)
	gem(right,Vector3(.327,.254,.203),.023,ember)
	plate(right,Vector3(.36,.205,.059),PackedVector2Array([Vector2(0,.039),Vector2(.193,-.076),Vector2(-.02,-.061)]),.136,brass)
	tibia(right,Vector3(.057,.062,0),Vector3(.224,.203,.016),.054)
	tibia(right,Vector3(-.249,.03,0),Vector3(.126,.097,0),.047)
	for i in 5:
		var rib := rim(right,Vector3(i*.081-.189,-.02,.0),.105+.039*sin(.735*i),.018,bone)
		rib.rotation.z = PI*.5
	for s: int in SIDES:
		var leg := joint(right,Vector3(s*.112,-.092,.013))
		legs.append(leg)
		rod(leg,Vector3.ZERO,Vector3(0,-.146,0),.024,brass)
		rod(leg,Vector3(0,-.146,0),Vector3(0,-.166,.118),.022,gilt)
		var wing := joint(right,Vector3(.027,.099,.092*s))
		wings.append(wing)
		tibia(wing,Vector3.ZERO,Vector3(-.188,.057,s*.372),.035)
		for j in 7:
			var quill := gem(wing,Vector3(-.127-.074*j,.018*j,s*(.183+.059*j)),.058,bone if j%2 else flax)
			quill.scale = Vector3(4.478-.121*j,.478,1.02)
			quill.rotation.y = s*(.826-.099*j)
		var plume := gem(right,Vector3(-.362,.092,.074*s),.069,bone)
		plume.scale.x = 3.015
		plume.rotation.z = -.258
		tail.append(plume)
	embers(11)

func pose() -> void:
	var send := outcome=="release"
	var read := outcome=="read"
	var lock := outcome=="passed"
	var opening := smoothstep(.216,.474,t)
	var close := smoothstep(1.392,1.945,t)
	var open := .215+(.946*opening*(1.-close) if send or read else -.215*opening)
	lid.rotation.x = -open
	seal_key.rotation.x = -.218-.571*opening if not lock else -.218*(1.-opening)
	hold(0,lid,Vector3(-.591,.294,.581),.39,.202,1.053)
	var show := smoothstep(.409,.977,t)*(1.-smoothstep(1.232,1.788,t)) if read else 0.
	flight = smoothstep(.891,1.926,t) if send else 0.
	var beat_wing := sin(24.*t)*smoothstep(.572,.905,t) if send else 0.
	right.position = PERCH+Vector3(8.75*flight*flight,.992*flight+.094*beat_wing,.218*flight)
	right.rotation.y = -.232*flight+.097*sin(2.673*age)
	right.visible = flight<.998
	for i in 2:
		wings[i].rotation.x = (1-2*i)*(.214+.057*cos(4.73*age)+.917*beat_wing)
		tail[i].rotation.z = -.258+beat_wing*.191
		legs[i].rotation.x = -.129*flight
	if send:
		var draw := smoothstep(.413,.911,t)
		letter.position = PAPER.lerp(right.transform*Vector3(0,-.352,.068),draw)
		letter.position.y += .387*sin(draw*PI)
		letter.scale = Vector3.ONE*(1.-.418*draw)
		letter.rotation.z = -.21*sin(PI*draw)-.114*flight
		letter.visible = right.visible
		hold(1,letter,Vector3(.551,.062,.206),.346,.4,.9,.342)
		cue("wings","paper",.911,-12.,1.13)
		cue("wings2","paper",1.211,-16.,1.32)
	elif read:
		# Clear the rim before turning the inked face toward the camera.
		letter.position = PAPER+Vector3(.862,.438,.284)*show
		letter.position.y += .178*sin(PI*show)
		letter.rotation.x = .961*show
		flap.rotation.x = -2.895*show
		hold(1,letter,Vector3(.561,.059,-.023),.386,.405,1.124,.342,.262)
		cue("open","paper",.558,-10.,.83)
		cue("fold","paper",1.389,-15.,.76)
	else:
		hold(1,lid,Vector3(.842,.121,.613),.398,.216,1.06,.216,.306)
		cue("click","metal",.508,-10.,.91)
	cue("box","wood-step",.308,-16.,.739)
	light_at = Vector3(.22*show,1.397,.849)
	glow = .706+.34*show
