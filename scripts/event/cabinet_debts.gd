extends "res://scripts/event/cabinet_stage.gd"
## The two gambling outcomes arrive from the one roll in ActChoice.
## The upper faces are chosen for readability, never to resolve the wager.
var dice: Array[Node3D] = []
var fragments: Array[Node3D] = []
var purse: Array[Node3D] = []
var cups: Array[Node3D] = []
var contract: Node3D
var blood: Node3D
var seal_head: Node3D
var stamp: Node3D
var knots: Array[Node3D] = []
var tray := false
var cracked := false
var wager := false

const DIE_HALF_SPAN := .998
const DIE_PAD := Vector3.UP*.23
const THROW_DELAY := .027

func build() -> void:
	tray = key=="debtor_bones"
	if tray:
		_dice_tray()
	else:
		_collector()
	embers(21)
	for i in 10: purse.append(coin(stage,Vector3.ZERO,.101))

func pose() -> void:
	if tray:
		_resolve_dice()
	else:
		_collect()

func _face(die: Node3D, axis: Vector3, value: int) -> void:
	var side := joint(die,axis*.227)
	side.quaternion = Quaternion(Vector3.UP,axis)
	var black := red if value==1 else dark
	if value%2: disk(side,Vector3.ZERO,.046 if value==1 else .037,.014,black,10)
	for s: int in SIDES:
		if value>=2: disk(side,Vector3(.118*s,0.,.118*s),.037,.014,black,10)
		if value>=4: disk(side,Vector3(.118*s,0.,-.118*s),.037,.014,black,10)
		if value==6: disk(side,Vector3(.118*s,0.,0),.037,.014,black,10)

func _dice_tray() -> void:
	shadow(0.,.023,5.26,1.68)
	plinth(stage,3.56,1.198)
	box(stage,Vector3.UP*.163,Vector3(3.176,.031,1.058),hide)
	for s: int in SIDES:
		box(stage,Vector3(0,.23,s*.56),Vector3(3.435,.142,.097),wood)
		box(stage,Vector3(0,.298,s*.56),Vector3(3.429,.017,.109),brass)
		for i in 9:
			gem(stage,Vector3((i-4)*.376,.239,s*.611),.023,gilt)
		var cup := joint(stage,Vector3(s*1.907,.133,0))
		cups.append(cup)
		turn(cup,Vector3.ZERO,[.25,0.,.234,.232,.319,.59,.338,.649,.296,.656,.258,.579,.174,.055,.0,.041],hide,14,.049)
		for y: float in [.062,.481,.629]:
			rim(cup,Vector3.UP*y,.248+.12*y,.023,gilt if y>.5 else brass)
		seal(cup,Vector3(0,.325,.282),.115,iron).rotation.x = PI*.5
		var die := joint(stage,Vector3.ZERO)
		dice.append(die)
		box(die,Vector3.ZERO,Vector3.ONE*.462,bone)
		_face(die,Vector3.UP,6)
		_face(die,Vector3.DOWN,1)
		_face(die,Vector3.BACK,5)
		_face(die,Vector3.FORWARD,2)
		_face(die,Vector3.RIGHT,3)
		_face(die,Vector3.LEFT,4)
		for i in 8:
			var shard := joint(stage,Vector3.ZERO)
			fragments.append(shard)
			plate(shard,Vector3.ZERO,PackedVector2Array([Vector2(-.095,-.039),Vector2(.116,-.06),Vector2(.061,.121),Vector2(-.089,.073)]),.105,bone)
			gem(shard,Vector3(0,.035,.052),.032,dark)

func _bounce(u: float) -> float:
	if u<0.:
		return 0.
	if u<.67: return 5.97*u*(.67-u)
	if u<.891: return 8.7*(u-.67)*(.891-u)
	if u<1.: return 8.*(u-.891)*(1.-u)
	return 0.

func _resolve_dice() -> void:
	wager = outcome.begins_with("gamble")
	var won := outcome=="gamble_success"
	var split := outcome=="break"
	var safe := outcome=="safe"
	cracked = split and t>=.633
	for k in 2:
		var s := 2*k-1
		var cup := cups[k]
		var raise_by := beat(.226+.024*k,.408+.039*k,.992)
		var glide := smoothstep(.217,.909,t)
		cup.position = Vector3(s*1.907,.133,-.051)
		if wager:
			cup.rotation.z = s*.19*beat(.751,.882,1.073)
			cup.position.y += absf(cup.rotation.z)*.32
		elif safe:
			cup.position.y += .35*raise_by
			cup.position.z -= .167*glide
			cup.rotation.z = s*.26*raise_by
		elif not split:
			cup.rotation.z = s*.17*beat(.274,.474,.964)
			cup.position.y += absf(cup.rotation.z)*.268
		var die := dice[k]
		var u := clampf((t-.349-THROW_DELAY*k)/.713,0.,1.)
		var progress := 1.-pow(1.-u,1.63)
		var flight := _bounce(u)
		var x := s*DIE_HALF_SPAN
		die.visible = not cracked
		die.position = Vector3(x,.414,0.)
		die.rotation = Vector3(0.,.231*s,0.)
		if wager:
			die.position = Vector3(lerpf(x,s*.445,progress),.414+flight,.143*sin(PI*progress)*s)
			var end := (-PI*.5*k if won else PI)
			die.rotation.x = (TAU*s+end)*progress
			die.rotation.y += TAU*progress*s
			die.rotation.z = PI*2.*progress
			# Keep all eight corners above the leather even between rebounds.
			var axes := die.basis
			die.position.y = .182+flight+.231*(absf(axes.x.y)+absf(axes.y.y)+absf(axes.z.y))
		elif split:
			die.position.x = s*lerpf(DIE_HALF_SPAN,.246,smoothstep(.226,.643,t))
			die.position.y += .055*beat(.29,.516,.644)
		_dice_hand(k,die,cup,split)
	for i in fragments.size():
		var shard := fragments[i]
		shard.visible = cracked
		if not cracked: continue
		var u := clampf((t-.633)/(.436+.011*(i%4)),0.,1.)
		var s := -1 if i<8 else 1
		shard.position = Vector3(s*(.174+u*(.213+.145*(i%8))),.25+.396*4.*u*(1.-u),.327*sin(i*2.4)*u)
		shard.rotation = Vector3(PI*(.5+u*2.),4.56*i,0)
	var reward := 10 if won else (6 if split else (4 if safe else 0))
	for i in purse.size():
		var u := smoothstep(.687+.028*i,1.067+.032*i,t)
		purse[i].visible = i<reward and u>0.
		purse[i].position = Vector3((i%2-.5)*.243,.206+.049*floorf(i/2.)+.297*(1.-u),.283)
		purse[i].rotation.x = TAU*u
		purse[i].scale = Vector3.ONE*maxf(.001,smoothstep(0.,.37,u))
	if wager or split:
		burst(Vector3(0,.429,.169),.635 if split else .812,.94)
		cue("bone","wood-step",.632 if split else .786,-10.,1.37)
		cue("roll","wood-step",.957,-16.,1.16)
	if reward>0: cue("coins","coins",.963,-13.,.934)
	if outcome=="gamble_failure":
		tint = Color("fb2821")
		glow = .715+1.467*beat(.682,.937,2.192)
	elif won: glow = .712+1.21*beat(.694,.953,1.483)

# Keep one continuous index target between the last die contact and
# the first cup contact. Chasing a spinning face or falling back to the
# dealer's idle pose here would flick the wrist under the rim.
func _dice_hand(k: int, die: Node3D, cup: Node3D, split: bool) -> void:
	var s := 2*k-1
	var rim_point := Vector3(-s*.303,.649,.017)
	if not wager and not split:
		hold(k,cup,rim_point,.414,.198,1.103)
		return
	# Lift ahead of the upward spin, staggered just like the two throws.
	# On a smash keep pushing until the shards actually appear.
	var release := .633 if split else .260+THROW_DELAY*k
	var catch_at := .966 if split else .751
	if t>=catch_at:
		hold(k,cup,rim_point,.414,catch_at,1.103)
		return
	if t<=release:
		hold(k,die,DIE_PAD,.425,.191,release)
		return
	var start := die.to_global(DIE_PAD) if split else stage.to_global(Vector3(s*DIE_HALF_SPAN,.413,0.)+DIE_PAD)
	var u := clampf((t-release)/(catch_at-release),0.,1.)
	# Lead the arc just enough for the palm to clear the spinning corners.
	if wager: u += .30*u*(1.-u)
	var travel := smoothstep(0.,1.,u)
	# The arc has zero slope at both contacts.
	var lift := 16.*u*u*(1.-u)*(1.-u)
	var target := start.lerp(cup.to_global(rim_point),travel)
	if split:
		target += Vector3(0.,.237,-.118)*lift
	else:
		target += Vector3(s*.265,.382,-.361)*lift
	var pressure := lerpf(.425,.414,travel)-.292*lift
	hands.reach(k,1.,target,pressure,.89-.095*lift,.216)


func _collector() -> void:
	shadow(0.,0.,4.883,1.59)
	# A standing cup and a brass signet press, framing a debt bond.
	left.position = Vector3(-1.324,.0,.046)
	turn(left,Vector3.ZERO,[.391,.009,.376,.068,.144,.164,.069,.213,.066,.363,.215,.459,.376,.536,.431,.786,.412,.816,.355,.794,.283,.575,.101,.518,.0,.518],brass,12,.047)
	for y: float in [.081,.304,.494,.799]:
		rim(left,Vector3.UP*y,.423 if y>.6 else (.334 if y<.1 else (.261 if y>.45 else .105)),.024,gilt)
	rim(left,Vector3(-.398,.631,0),.187,.041,gilt).rotation.x = PI*.5
	seal(left,Vector3(0,.632,.392),.112,red).rotation.x = PI*.5
	blood = disk(left,Vector3.UP*.756,.349,.021,red)
	# Leather writing board. Both rollers rest on its upper face at y=.080.
	box(stage,Vector3(.012,.04,.124),Vector3(1.735,.080,1.023),hide)
	box(stage,Vector3(.012,.045,.632),Vector3(1.62,.012,.014),brass)
	for s: int in SIDES:
		box(stage,Vector3(.012+s*.786,.081,.124),Vector3(.039,.009,.986),brass)
		gem(stage,Vector3(.012+s*.785,.08,.587),.025,gilt)
	contract = joint(stage,Vector3(.012,.121,.124))
	box(contract,Vector3.ZERO,Vector3(1.47,.063,.833),bone)
	for s: int in SIDES:
		rod(contract,Vector3(-.739,.036,.377*s),Vector3(.739,.036,.377*s),.077,flax)
		for j in 4:
			box(contract,Vector3(.39*s,.038,.117*j-.216),Vector3(.384-.055*(j%3),.01,.023),hide)
	seal_head = seal(contract,Vector3.UP*.056,.208,red)
	for j in 9:
		var link := rim(contract,Vector3(.142*(j-4),.116,.205+.076*cos((j-4)*.68)),.085,.019,steel)
		link.scale.x = 1.37
		link.rotation.x = j%2*1.19
		knots.append(link)
	right.position = Vector3(1.343,.006,0.)
	disk(stage,Vector3(1.343,.054,0),.36,.106,iron)
	turn(right,Vector3.ZERO,[.264,.0,.283,.058,.254,.124,.126,.174,.093,.357,.17,.518,.15,.601,.072,.667,.0,.68],hide,8,.045)
	for y: float in [.052,.103,.193,.477,.622]:
		rim(right,Vector3.UP*y,.268 if y<.11 else .142,.024,gilt)
	stamp = disk(right,Vector3.ZERO,.268,.041,gilt)
	seal(right,Vector3(0,.543,.172),.089,iron).rotation.x = PI*.5

func _collect() -> void:
	var refusal := outcome=="refuse"
	var pull := smoothstep(.236,.491,t)*(1.-smoothstep(.781,1.051,t))
	var strike := beat(.474,.618,.777)
	var lock := smoothstep(.605,.947,t)
	var raise_by := beat(.279,.516,1.018)
	left.rotation.z = -.155*raise_by
	left.position.y = .075*raise_by
	var aim := Vector3(.012,.219,.124)
	right.position = Vector3(1.343,.133,0).lerp(aim,pull)
	right.position.y += .557*pull-.537*strike
	right.rotation.z = -.169*pull*(1.-strike)
	hold(0,left,Vector3(-.446,.805,0))
	hold(1,right,Vector3(0,.692,0),.513)
	blood.visible = outcome=="blood"
	blood.scale = Vector3.ONE*maxf(.001,smoothstep(.236,.564,t))
	blood.position.y = .763-.18*lock
	# The seal faces the reader. Pivot around the near roll after the press
	# clears it so the scroll rests on the same point as it rises.
	var angle := .824*smoothstep(.729,1.053,t) if refusal else 0.
	contract.rotation.x = angle
	contract.position.y = .121+.377*sin(angle)+.036*(1.-cos(angle))
	contract.position.z = .124+.377*(1.-cos(angle))-.036*sin(angle)
	for i in knots.size():
		var s := -1 if i<4 else 1
		var link := knots[i]
		link.position.x = .142*(i-4)+s*.331*lock if not refusal else .142*(i-4)
		link.position.y = .116+.158*beat(.611,.754,.951) if not refusal else .116
		link.visible = refusal or lock<.994
	seal_head.scale = Vector3.ONE*(1.+.337*lock if refusal else 1.-.672*lock)
	if refusal:
		tint = Color("de45ff")
		glow = .738+1.246*lock
		burst(Vector3(.011,.339,.256),.616,1.13)
	elif outcome=="blood": tint = Color("ff4231")
	for i in purse.size():
		var u := smoothstep(.243+.036*i,.539+.032*i,t)
		purse[i].visible = outcome=="gold" and u>0.
		purse[i].position = left.transform*Vector3(.132*cos(i*2.4),.683+.033*(i/4.)+.457*(1.-u*u),.135*sin(i*2.4))
		purse[i].scale = Vector3.ONE*maxf(.001,smoothstep(0.,.37,u))
		purse[i].rotation.x = TAU*u
	if outcome=="gold": cue("dues","coins",.465,-14.,.928)
	cue("seal","wood-step",.618,-10.,.757)
	cue("chain","metal",.708,-14.,1.191)
