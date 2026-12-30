extends "res://scripts/event/cabinet_stage.gd"
## The lookout's fire is out. Only the broken promise burns.
var cup: Node3D
var loops: Array[Node3D] = []
var halves: Array[Node3D] = []
var torn := false
var hoist := 0.
const REST := Vector3(.0,.119,.398)

func build() -> void:
	shadow(0.,-.052,3.492,1.548)
	shadow(1.745,.003,1.576,1.147)
	# Socket, wrought staff, empty spurs and an iron basket with a loose bail.
	disk(stage,Vector3(0,.033,-.236),.467,.066,dark,12)
	turn(stage,Vector3(0,.057,-.236),[.311,0.,.293,.076,.12,.107,.079,.413,.16,.46,.208,.511,.0,.514],wood,10,.065)
	for y: float in [.129,.234,.414,.514]:
		rim(stage,Vector3(0,y,-.236),.279 if y<.18 else .114,.023,brass)
	for s: int in SIDES:
		rod(stage,Vector3(0,.283,-.236),Vector3(s*.408,.583,-.236),.047,iron)
		gem(stage,Vector3(s*.408,.601,-.236),.058,gilt)
	cup = joint(stage,Vector3.ZERO)
	turn(cup,Vector3.ZERO,[.157,.012,.433,.062,.604,.223,.619,.311,.545,.316,.49,.174,.341,.116,.0,.102],iron,12,.038)
	for j in 14:
		var a := TAU*j/14.
		var v := Vector3(sin(a),0,cos(a))
		rod(cup,v*.376+Vector3.UP*.061,v*.62+Vector3.UP*.318,.021,brass)
		gem(cup,v*.622+Vector3.UP*.272,.037,gilt)
		gem(cup,v*.343+Vector3.UP*(.199+.042*cos(j*9.)),.137,dark if j%3 else iron).scale.y = .803
	rim(cup,Vector3.UP*.317,.607,.033,brass)
	rim(cup,Vector3.UP*.075,.425,.023,steel)
	for s: int in SIDES:
		var loop := rim(cup,Vector3(.747*s,.218,.009),.182,.034,brass)
		loop.rotation.x = PI*.5
		loops.append(loop)
		# Both pieces use the same torn edge samples, so they mate at rest.
		var half := joint(stage,Vector3.ZERO)
		halves.append(half)
		var outline := PackedVector2Array([Vector2(s*1.007,-.284),Vector2(s*.987,.305)])
		for j in 13: outline.append(Vector2(.047*sin(j*4.31),.308-.049*j))
		plate(half,Vector3.ZERO,outline,.024,bone)
		for j in 4:
			box(half,Vector3(.558*s,.139-.096*j,.017),Vector3(.466+.163*cos(j*6.81),.019,.01),hide)
		rod(half,Vector3(.964*s,-.286,.0),Vector3(.964*s,.31,0.),.046,flax)
		var wax := PackedVector2Array()
		for j in 11:
			var a := PI*j/10.
			wax.append(Vector2(.176*s*sin(a),.176*cos(a)))
		plate(half,Vector3(0,-.056,.038),wax,.064,red)
		rod(half,Vector3(.048*s,.011,.08),Vector3(.109*s,-.118,.08),.015,gilt)
	embers(32)

func pose() -> void:
	var tear := outcome=="truth"
	var salvage := outcome=="salvage"
	var idle := outcome.is_empty()
	var grip := smoothstep(.208,.468,t) if tear else 0.
	var rip := smoothstep(.531,.808,t) if tear else 0.
	var drop := smoothstep(.856,1.337,t)
	torn = rip>.96
	var set_down := smoothstep(.441,1.011,t) if salvage else 0.
	hoist = beat(.222,.496,.989) if not idle and not tear else 0.
	cup.position = Vector3(0,.559,-.232).lerp(Vector3(1.952,.016,.061),set_down)
	cup.position.y += (.544 if salvage else .342)*hoist
	cup.rotation.z = .064*hoist*sin(9.*t)
	for i in 2:
		var half := halves[i]
		var s := 2*i-1
		half.position = REST+Vector3(.649*s*rip,grip*.687,.079*grip)
		half.position.y -= .676*rip*drop
		half.rotation = Vector3(-1.43+1.366*grip-1.36*rip*drop,.27*s*rip,.24*s*rip*(1.-drop))
	if salvage:
		cup.position.x *= .827
		# Release the far bail before it leaves the left arm's reach.
		hold(0,loops[0],Vector3(0,0,-.184),.47,.19,.791,.18,.368)
		hold(1,loops[1],Vector3(0,0,-.184),.47,.201,1.047)
		cue("socket","metal",.36,-14.,.811)
		cue("land","wood-step",1.007,-13.,.792)
	elif tear:
		for i in 2:
			var s := 2*i-1
			hold(i,halves[i],Vector3(.938*s,.216,.049),.38,.195,.927)
		burst(Vector3(0,.814,.455),.563,.797)
		cue("rent","paper",.548,-9.,.749)
		cue("wax","wood-step",.661,-17.,1.389)
	else:
		for i in 2: hold(i,loops[i],Vector3(0,0,-.184))
		cue("cold","metal",.529,-20.,.63)
	tint = Color("9ebcdb").lerp(Color("ff882f"),beat(.463,.642,1.46) if tear else 0.)
	glow = .671+(.83*beat(.529,.695,1.319) if tear else 0.)
