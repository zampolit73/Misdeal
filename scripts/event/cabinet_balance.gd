extends "res://scripts/event/cabinet_stage.gd"
## The moving hooks inherit the beam rotation. The suspended pans
## counter-rotate about each hook before adding their own damped swing.
const REACH := 1.27
var beam: Node3D
var pans: Array[Node3D] = []
var handles: Array[Node3D] = []
var weight: Node3D
var freight: Array[Node3D] = []
var chain: Array[Node3D] = []
var tax := false
var liquid: Node3D
var pass_mark: Node3D
var broken := false
var equilibrium := 0.

func build() -> void:
	tax = key=="bone_tax"
	shadow(0.,0.,2.1,1.36)
	for side: int in SIDES: shadow(side*REACH,.052,1.619,1.058)
	turn(stage,Vector3.ZERO,[.62,.006,.626,.069,.46,.107,.43,.164,.193,.21,.112,.317,.074,.873,.173,.93,.12,1.022,.035,1.142],iron if tax else brass,12,.054)
	for y: float in [.074,.158,.315,.818]:
		rim(stage,Vector3.UP*y,.574 if y<.1 else (.432 if y<.2 else .111),.022,gilt)
	beam = joint(stage,Vector3(0,.936,.008))
	box(beam,Vector3.ZERO,Vector3(2.724,.102,.116),bone if tax else brass)
	for s: int in SIDES:
		rod(beam,Vector3(s*.107,.114,0),Vector3(s*1.235,.026,0),.019,gilt)
		gem(beam,Vector3(s*1.333,0,0),.109,brass)
		for j in 7:
			box(beam,Vector3(s*(.265+.123*j),0,.062),Vector3(.013,.076 if j%2 else .045,.012),dark)
		var pan := joint(beam,Vector3(s*REACH,0,0))
		pans.append(pan)
		for j in 3:
			var a := TAU*j/3.+PI*.5
			var end := Vector3(.368*cos(a),-.582,.368*sin(a))
			rod(pan,Vector3(0,-.079,0),end,.014,steel if tax else gilt)
			for k in 4:
				gem(pan,end*(.35+.155*k),.023,brass)
		rim(pan,Vector3.DOWN*.066,.06,.017,gilt).rotation.x = PI*.5
		turn(pan,Vector3.DOWN*.677,[0.,0.,.199,.01,.344,.066,.422,.13,.4,.142,.32,.092,.17,.041,.0,.033],iron if tax else brass,16,.028)
		rim(pan,Vector3.DOWN*.55,.417,.024,gilt)
		var hook := rim(pan,Vector3(s*.328,-.449,0),.135,.026,brass)
		hook.rotation.x = PI*.5
		handles.append(hook)
		rod(pan,Vector3(.28*s,-.555,0),Vector3(s*.295,-.428,0),.023,gilt)
	seal(beam,Vector3(0,0,.14),.168,red if tax else iron).rotation.x = PI*.5
	rod(beam,Vector3(0,.009,.116),Vector3(0,-.477,.211),.021,gilt)
	gem(beam,Vector3(0,-.454,.214),.052,gilt).scale.y = 1.59
	if tax:
		_tax()
	else:
		_rations()
	embers()

func _tax() -> void:
	# A chained toll gate. The broken cuff is only presented with the scar.
	for s: int in SIDES:
		tibia(pans[0],Vector3(-.243,-.555,.126*s),Vector3(.243,-.541,-.126*s),.047)
		tibia(stage,Vector3(s*.498,.226,.203),Vector3(s*.498,.836,.203),.047)
		gem(stage,Vector3(s*.498,.85,.206),.115,bone)
		for side: int in SIDES:
			gem(stage,Vector3(s*.498+side*.046,.871,.302),.035,dark)
		gem(stage,Vector3(s*.498,.787,.294),.052,dark).scale.x = 1.42
	for i in 11:
		var link := rim(stage,Vector3.ZERO,.065,.017,steel if i!=5 else gilt)
		link.scale.x = 1.292
		link.rotation.x = PI*.5 if i%2 else .32
		chain.append(link)
	liquid = disk(pans[1],Vector3.DOWN*.575,.295,.014,red)
	pass_mark = joint(stage,Vector3.ZERO)
	for side: int in SIDES:
		var cuff := rim(pass_mark,Vector3(.117*side,0,0),.135,.036,steel)
		cuff.rotation.x = PI*.5
		cuff.rotation.y = .36*side
		gem(pass_mark,Vector3(.117*side,.128,0),.048,gilt)
	for i in 6: freight.append(coin(stage,Vector3.ZERO,.109))

func _rations() -> void:
	weight = joint(stage,Vector3.ZERO)
	turn(weight,Vector3.ZERO,[.196,0.,.226,.063,.169,.224,.11,.258,.0,.26],iron,7,.071)
	rim(weight,Vector3.UP*.29,.098,.028,brass).rotation.x = PI*.5
	rim(weight,Vector3.UP*.096,.215,.012,gilt)
	# A measure of grain with a rough linen neck on the right.
	turn(pans[1],Vector3.DOWN*.639,[0.,.002,.22,.027,.254,.113,.203,.243,.237,.28,.179,.269,.153,.226],flax,11,.065)
	rim(pans[1],Vector3.DOWN*.418,.221,.019,hide)
	for i in 27:
		var r := .178*sqrt(i/27.)
		gem(pans[1],Vector3(r*cos(2.4*i),-.327-r*.4,r*sin(2.4*i)),.039,gilt if i%4 else bone).scale.x = .662
	for i in 8: freight.append(coin(stage,Vector3.ZERO,.104))

func pose() -> void:
	var pull := smoothstep(.217,.812,t)
	var impact := .431 if outcome=="force" else .593
	var since := maxf(0.,t-impact)
	var jolt := sin(22.*since)*exp(-5.31*since)
	var tilt := .064 if tax else .102
	match outcome:
		"fair": tilt *= 1.-pull
		"silence","gold","blood": tilt -= .212*pull
		"scar","force": tilt -= .056*pull
		"passed": tilt += .031*beat(.271,.531,1.054)
	beam.rotation.z = tilt+(.05*jolt if not outcome.is_empty() else .013*sin(age*2.37))
	equilibrium = beam.rotation.z
	for i in 2:
		pans[i].rotation.z = -beam.rotation.z+.087*jolt*(1-2*i)
		pans[i].rotation.x = .021*sin(2.71*age+i)+.098*jolt
	if tax:
		_toll(pull)
	else:
		_meal(pull)
	if outcome!="fair": hold(0,handles[0],Vector3(0.,0.,-.135))
	hold(1,handles[1],Vector3(0.,0.,-.135))
	cue("swing","metal",.281,-21.,.76)

func _toll(pull: float) -> void:
	broken = outcome=="force" and t>=.44
	var gate := smoothstep(.56,.946,t) if not outcome.is_empty() else 0.
	for i in chain.size():
		var x := (i-5)*.1
		var pos := Vector3(x,.799-.21*(1.-4.*x*x),.346)
		if broken:
			var d := clampf((t-.44)/.398,0.,1.)
			var s := -1 if i<5 else 1
			pos.x = lerpf(x,.51*s,d)+.17*s*sin(PI*d)
			pos.y = lerpf(pos.y,.791-.129*(5-abs(i-5)),d*d)
			chain[i].rotation.z = d*PI*.5
		else:
			pos.y -= (.489-.068*absf(x))*gate
		chain[i].position = pos
	liquid.visible = outcome=="blood" and pull>0.
	liquid.scale = Vector3.ONE*maxf(.001,pull)
	pass_mark.visible = outcome=="scar" and pull>0.
	pass_mark.position = Vector3(.0,.193+.504*pull,.471)
	pass_mark.scale = Vector3.ONE*maxf(.001,smoothstep(0.,.56,pull))
	for i in freight.size():
		var token := freight[i]
		var u := smoothstep(.25+i*.034,.512+i*.043,t)
		token.visible = outcome=="gold" and u>0.
		if token.visible:
			token.position = beam.transform*pans[1].transform*Vector3(.11*(1-2*(i%2)),-.599+.045*floorf(i*.5)+.52*(1.-u*u),.065)
			token.rotation.x = TAU*u
			token.scale = Vector3.ONE*maxf(.001,smoothstep(0.,.158,u))
	if outcome=="force":
		burst(Vector3(0,.694,.375),.428,.938)
		cue("snap","metal",.441,-9.,1.157)
	elif outcome=="gold": cue("pay","coins",.517,-15.,.966)
	else: cue("release","metal",.676,-15.,.719)
	if outcome=="blood": tint = Color("ff4433")
	if outcome=="scar": tint = Color("89c6ff")

func _meal(pull: float) -> void:
	var base := beam.transform*pans[0].transform*Vector3(0,-.626,.011)
	var take := outcome=="fair"
	var move := smoothstep(.334,.976,t) if take else 0.
	weight.position = base.lerp(Vector3(-1.981,.008,.198),move)
	weight.position.y += .528*beat(.239,.541,.937) if take else 0.
	weight.rotation.z = -.141*sin(PI*move)
	if take:
		hold(0,weight,Vector3.UP*.395,.465)
		cue("stone","wood-step",.963,-11.,.816)
	for i in freight.size():
		var u := smoothstep(.254+i*.038,.642+i*.046,t)
		var token := freight[i]
		token.visible = outcome=="silence" and u>0.
		token.position = Vector3(1.016,.428,.05).lerp(Vector3(.558+.221*(i%2),.023+.045*floorf(i*.5),.476),u)
		token.position.y += .191*sin(u*PI)
		token.rotation.x = PI*u
		token.scale = Vector3.ONE*maxf(.001,smoothstep(0.,.25,u))
	if outcome=="silence": cue("bribe","coins",.578,-12.,1.02)
	if outcome=="fair": cue("ration","paper",.664,-15.,.715)
	glow = .662+.296*pull
