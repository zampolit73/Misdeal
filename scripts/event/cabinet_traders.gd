extends "res://scripts/event/cabinet_stage.gd"
## Three role-bound purchases. The shop hands over the actual sealed lesson.
## The candle seller burns the corresponding taper down inside its socket.
var scrolls: Array[Node3D] = []
var candles: Array[Node3D] = []
var flames: Array[Node3D] = []
var handles: Array[Node3D] = []
var heights := [.463,.532,.384]
var bell: Node3D
var clasp: Node3D
var change: Array[Node3D] = []
const PIVOT := Vector3(.155,.514,-.367)
const REST := Vector3(1.742,.171,.019)

func build() -> void:
	shadow(.09,0,4.59,1.55)
	if key=="gravedigger_shop":
		_shop()
	else:
		_stall()
	# A small tray of tender. The receipt owns the actual amount.
	for i in 6:
		change.append(coin(stage,Vector3.ZERO,.106))

func pose() -> void:
	var idx := ROLES.find(outcome)
	var purchase := idx>=0
	if key=="gravedigger_shop":
		_lesson(idx)
	else:
		_snuff(idx)
	for i in change.size():
		var token := change[i]
		var drop := smoothstep(.31+.034*i,.67+.04*i,t)
		token.visible = purchase and payment>0 and drop>.001
		if token.visible:
			token.position = Vector3(-1.68+.229*(i%2),.024+.044*floorf(i/2.),.35-.215*(i%2))
			token.position.y += .416*(1.-drop)
			token.rotation.x = PI*drop
			token.scale = Vector3.ONE*smoothstep(0.,.21,drop)
	if purchase: cue("pay","coins",.661,-17.,1.09)

func _shop() -> void:
	# Ironbound ossuary. The lid slats rotate about the back hinges.
	plinth(stage,2.556,.958)
	box(stage,Vector3(.155,.268,-.314),Vector3(2.077,.422,.109),wood)
	for s: int in SIDES:
		var x := .155+.986*s
		box(stage,Vector3(x,.33,0),Vector3(.112,.386,.733),wood)
		disk(stage,Vector3(x,.457,0),.073,.192,brass,8)
		box(stage,Vector3(x,.37,.371),Vector3(.166,.372,.063),brass)
		for y: float in [.25,.483]:
			gem(stage,Vector3(x,y,.419),.037,gilt)
	for i in 3:
		box(stage,Vector3(.155,.204+.09*i,.337),Vector3(1.947,.086,.088),wood if i%2 else hide)
		var tube := joint(stage,Vector3.ZERO)
		scrolls.append(tube)
		# Twin dowels with endcaps, a folded vellum core and a wax seal.
		box(tube,Vector3.ZERO,Vector3(.32,.573,.135),bone)
		for s: int in SIDES:
			var x := s*.174
			disk(tube,Vector3(x,0,0),.094,.588,bone)
			for end: int in SIDES:
				disk(tube,Vector3(x,end*.302,0),.104,.042,brass)
				gem(tube,Vector3(x,end*.334,0),.045,gilt)
		for j in 5:
			box(tube,Vector3(0,.186-j*.061,.071),Vector3(.118+.019*(j%3),.012,.011),hide)
		box(tube,Vector3(0,-.042,0),Vector3(.526,.119,.197),roles[i])
		seal(tube,Vector3(0,-.042,.119),.112,red).rotation.x = PI*.5
		rod(tube,Vector3(-.174,.314,0),Vector3(.174,.314,0),.032,gilt)
	left.position = PIVOT
	for i in 7:
		var u := (i-3)*.352
		var p := Vector3(0,-.14+.415*cos(u),.37+.423*sin(u))
		box(left,p,Vector3(2.139,.082,.158),wood if i%3 else hide).rotation.x = u
		for x: float in [-.945,-.576,.576,.945]:
			var rail := p+Vector3(0,.043*cos(u),.043*sin(u))
			box(left,rail+Vector3.RIGHT*x,Vector3(.087,.042,.158),brass).rotation.x = u
			if i%2==0: gem(left,rail+Vector3(x,.024,.015),.029,gilt)
	for s: int in SIDES:
		tibia(left,Vector3(-.332,.33,.37+s*.168),Vector3(.332,.33,.37-s*.168),.036)
	clasp = seal(left,Vector3(0,.067,.794),.139,iron)
	clasp.rotation.x = PI*.5
	rim(left,Vector3(-.851,.286,.649),.103,.026,gilt).rotation.x = PI*.5
	shadow(1.62,.21,1.,1.24)
	shadow(-1.58,.19,.91,.83)
	# Loose keys and a tag beside the chest.
	rim(stage,Vector3(-1.646,.053,-.22),.144,.022,brass)
	for i in 2:
		rod(stage,Vector3(-1.645,.053,-.193),Vector3(-1.91-.09*i,.054,.29-.18*i),.024,brass)
		box(stage,Vector3(-1.86-.09*i,.053,.29-.18*i),Vector3(.109,.065,.072),gilt)

func _lesson(idx: int) -> void:
	var take := idx>=0
	var open := smoothstep(.21,.518,t)
	left.rotation.x = -(.241+.941*open if take else .241*(1.-open))
	clasp.rotation.z = .61*smoothstep(.21,.43,t)
	for i in 3:
		var tube := scrolls[i]
		var u := smoothstep(.494,.978,t) if i==idx else 0.
		var lift := beat(.395,.644,1.009) if i==idx else 0.
		tube.position = Vector3(.155+.617*(i-1),.464,.058).lerp(Vector3(1.623,.325,.218),u)
		tube.position.y += .526*lift
		tube.rotation = Vector3(-.1+.152*u,.055-.37*u,-.236*lift)
	hold(0,left,Vector3(-.851,.389,.649))
	if take:
		hold(1,scrolls[idx],Vector3(0,.341,.016),.438,.447,1.133,.374)
		light_at = scrolls[idx].position+Vector3(0,.591,.422)
		burst_note(idx)
		cue("page","paper",.502,-13.,.824)
	else:
		hold(1,left,Vector3(.949,.233,.704),.38,.2,.944)
		cue("lock","metal",.489,-14.,.78)
	cue("hinge","wood-step",.266,-19.,.702)

func burst_note(idx: int) -> void:
	var strength := smoothstep(.494,.966,t)
	tint = Color("ffbd89").lerp(roles[idx].albedo_color,.72*strength)
	glow = .62+.394*strength

func _stall() -> void:
	plinth(stage,2.858,.887)
	for i in 3:
		var foot := joint(stage,Vector3((i-1)*.794,.162,0))
		turn(foot,Vector3.ZERO,[.298,0.,.274,.073,.132,.112,.131,.168,.276,.219,.28,.25,.18,.237,.0,.232],brass,13,.039)
		rim(foot,Vector3.UP*.238,.273,.022,gilt)
		for j in 8:
			var a := j*PI*.25
			gem(foot,Vector3(.23*sin(a),.04,.23*cos(a)),.038,roles[i])
		var stick := joint(foot,Vector3.UP*.239)
		candles.append(stick)
		turn(stick,Vector3.ZERO,[.183,0.,.187,.137,.165,.66,.182,.982,.154,1.,.096,.94,0.,.927],roles[i],9,.034)
		for j in 9:
			var a := j*TAU/9
			gem(stick,Vector3(.174*sin(a),.84+.07*sin(9.*j),.174*cos(a)),.036,roles[i]).scale.y = 4.62+sin(8.*j)*2.
		var fire := joint(foot,Vector3.ZERO)
		flames.append(fire)
		rod(fire,Vector3.DOWN*.036,Vector3.UP*.065,.018,dark)
		turn(fire,Vector3.UP*.039,[0.,0.,.05,.013,.063,.078,.037,.147,.002,.221],flame)
		gem(fire,Vector3(0,.085,.042),.044,ember)
	# End handles and a hinged bell snuffer.
	for s: int in SIDES:
		var ring := rim(stage,Vector3(1.32*s,.279,.031),.156,.035,brass)
		ring.rotation.x = PI*.5
		handles.append(ring)
	bell = joint(right,Vector3.ZERO)
	turn(bell,Vector3.ZERO,[.14,0.,.168,.003,.126,.123,.063,.211,.017,.214],iron,10,.06)
	rim(bell,Vector3.UP*.017,.163,.016,gilt)
	gem(bell,Vector3.UP*.241,.052,brass)
	rod(bell,Vector3(.008,.212,0),Vector3(.795,.409,0),.031,brass)
	rod(bell,Vector3(.46,.327,0),Vector3(.774,.408,0),.057,hide)
	gem(bell,Vector3(.806,.411,0),.059,gilt)
	disk(stage,Vector3(REST.x,.075,0),.232,.15,brass,10)
	shadow(REST.x,.031,.896,.89)
	embers()

# Short acceleration and braking, with a steady sweep between the wicks.
func _sweep(start: float, finish_time: float) -> float:
	var u := clampf((t-start)/(finish_time-start),0.,1.)
	const RAMP := .215
	if u<RAMP: return u*u/(2.*RAMP*(1.-RAMP))
	if u>1.-RAMP: return 1.-(1.-u)*(1.-u)/(2.*RAMP*(1.-RAMP))
	return (u-.5*RAMP)/(1.-RAMP)

func _snuff(idx: int) -> void:
	var take := idx>=0
	var carry := _sweep(.184,.526)*(1.-_sweep(.696,1.076)) if take else 0.
	var spent := smoothstep(.51,.912,t) if take else 0.
	var target := Vector3((idx-1)*.794,.405+float(heights[maxi(0,idx)])*(1.-.855*spent),0.)
	bell.position = REST.lerp(target,carry)
	if take:
		# A single sweep around the other wicks. At either end both
		# offsets have zero velocity relative to the socket or stand.
		var bow := 4.*carry*(1.-carry)
		bell.position.y += (.53 if idx!=2 else .417)*bow
		# The return starts lower once the selected taper has melted.
		# Give the untouched wax on the centre candle extra clearance.
		bell.position.z += (.422+(.135*spent if idx==0 else 0.))*bow
	for i in 3:
		var h := float(heights[i])*(1.-.912*spent if i==idx else 1.)
		candles[i].scale.y = h
		flames[i].position.y = .234+h*.98
		flames[i].visible = i!=idx or t<.526
		flames[i].rotation.z = .108*sin(age*9.+i)-.46*beat(.28,.548,1.17)
		flames[i].scale.y = .93+.102*sin(age*17.+4.*i)
	hold(0,handles[0],Vector3(0.,0.,-.156))
	if take:
		hold(1,bell,Vector3(.54,.409,0),.48,.184,1.076,.184,.234,true)
		burst_note(idx)
		burst(target,.542,.58)
		cue("brass","metal",.506,-18.,1.367)
		cue("tray","wood-step",1.032,-20.,.987)
		light_at = target+Vector3(0,.188,.45)
	else:
		# Turn down the tray by its carrying hoops without consuming any wax.
		var lower := beat(.212,.569,.989)
		for i in 2:
			handles[i].rotation.x = PI*.5-.98*lower
		hold(1,handles[1],Vector3(0.,0.,-.156))
		cue("fold","metal",.55,-21.,.79)
