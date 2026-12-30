extends RefCounted
## Side-on figures for the narrow road between the dealer and the canopy.
## Draw adjacent coloured quads in one canvas batch. Feet, shafts and wheel
## use distance travelled in local pixels, independent of the frame rate.
const INK := Color("281c23")
const MANE := Color("382324")
const LEATHER := Color("53332a")
const BRASS := Color("ce9753")
const EDGE := Color("efbe7c")
var _surface: Control
var _tint := Color.WHITE


func _init(surface: Control) -> void:
	_surface = surface


func _quad(a: Vector2, b: Vector2, c: Vector2, d: Vector2, top: Color, bottom: Color) -> void:
	var hi := top*_tint
	var lo := bottom*_tint
	_surface.draw_primitive([a,b,c,d],[hi,hi,lo,lo],[])


func _stroke(a: Vector2, b: Vector2, width: float, end: float, tone: Color) -> void:
	var normal := (b-a).normalized().orthogonal()*0.5
	_quad(a+normal*width,b+normal*end,b-normal*end,a-normal*width,tone,tone.darkened(0.24))


func _joint(origin: Vector2, width: float, height: float, lit: Color, shade: Color) -> void:
	# A short, bevelled oval. Keep the rim and belly distinct at 540p.
	var half := Vector2(width,0)
	var high := Vector2(0,height)
	_quad(origin-half,origin-half*0.55-high,origin+half*0.58-high,origin+half,lit,lit.lerp(shade,0.45))
	_quad(origin-half,origin+half,origin+half*0.58+high,origin-half*0.55+high,lit.lerp(shade,0.45),shade)


func _step(cycle: float, stride: float, contact: float, rise: float) -> Vector2:
	# During stance the hoof travels backward at road speed. The foot
	# lifts clear of the road on its return and lands under weight.
	var t := fposmod(cycle,1.0)
	if t < contact:
		return Vector2((0.5*contact-t)*stride,0)
	var swing := (t-contact)/(1.0-contact)
	return Vector2((smoothstep(0,1,swing)-0.5)*stride*contact,-rise*sin(PI*swing))


func _leg(root: Vector2, phase: float, front: bool, near: bool, dog: bool) -> void:
	var direction := 1.0 if front else -1.0
	var factor := 0.61 if dog else 1.0
	var reach := _step(phase,29.0,0.34,6.0) if dog else _step(phase,44.0,0.56,6.5)
	var foot := Vector2(root.x+direction*factor+reach.x,reach.y)
	var heel := foot+Vector2(-1.7,-4.0)*factor
	var lift := -reach.y
	var knee := root.lerp(heel,0.54)+Vector2(direction*(1.4+lift*0.72),-1.0)*factor
	var base := Color("ad6942") if near else MANE
	if dog and near:
		base = Color("d39b61")
	_stroke(root,knee,(5.2 if front else 6.8)*factor,2.6*factor,base)
	_stroke(knee,heel,3.1*factor,2.2*factor,(Color("d39159") if dog else Color("774635")) if near else INK)
	_stroke(heel,foot-Vector2(0,1.2)*factor,2.1*factor,2.3*factor,Color("e4bb8f") if near else LEATHER)
	_stroke(foot+Vector2(-1.5,-1.2)*factor,foot+Vector2(2.4,-0.9)*factor,2.5*factor,1.8*factor,INK)


func dog(base: Vector2, scale: Vector2, distance: float, light: Color) -> void:
	_surface.draw_set_transform(base,0,scale)
	_tint = light
	var cycle := distance/29.0
	var bound := sin(TAU*cycle)
	var haunch := Vector2(-6,-11.4+1.4*bound)
	var chest := Vector2(5,-11.7-1.6*bound)
	var head := chest+Vector2(4.6,-4.1+0.5*cos(TAU*cycle))
	_joint(Vector2(0,-0.5),13,1.6,Color(0.13,0.06,0.06,0.63),Color(0.12,0.06,0.09,0.14))
	_leg(haunch,cycle+0.13,false,false,true)
	_leg(chest,cycle+0.57,true,false,true)
	var bend := haunch+Vector2(-6.5,-2.7+2.0*bound)
	var tip := bend+Vector2(-4.4,-4.1+2.1*cos(TAU*cycle))
	_stroke(haunch,bend,3.7,2.8,Color("b87541"))
	_stroke(bend,tip,2.85,1.1,Color("f3d5ab"))
	_stroke(haunch,chest,7.3,8.5,Color("c1804b"))
	_stroke(haunch+Vector2(1,-1.6),chest+Vector2(-1,-1.8),3.6,4.5,LEATHER)
	_joint(haunch,3.6,3.8,Color("e3a266"),LEATHER)
	_leg(haunch,cycle,false,true,true)
	_leg(chest,cycle+0.44,true,true,true)
	_stroke(chest,head,7.8,5.1,Color("f3d3a1"))
	_joint(head,3.8,3.3,Color("d69052"),Color("89432b"))
	_stroke(head+Vector2(1.8,1),head+Vector2(5.6,0.7),3.6,2.4,Color("ffe3b6"))
	_stroke(head+Vector2(5.3,-0.2),head+Vector2(6.2,0.3),1.5,1.1,INK)
	_stroke(head+Vector2(-1.4,-2),head+Vector2(-4.9,-3.6+2.5*bound),3.5,1.1,MANE)
	_stroke(head+Vector2(1.1,-0.6),head+Vector2(2.4,-0.9),1.4,1.0,INK)


func _wheel(hub: Vector2, angle: float) -> void:
	var last := Vector2.RIGHT.rotated(angle)
	for i in range(1,25):
		var spoke := Vector2.RIGHT.rotated(angle+TAU*i/24.0)
		if i%3==0:
			_stroke(hub,hub+spoke*12.6,1.8,1.45,Color("bc8751"))
		var sheen := 0.51-0.44*spoke.y
		_stroke(hub+last*12.1,hub+spoke*12.1,2.9,2.9,LEATHER.lerp(BRASS,sheen))
		_stroke(hub+last*13.25,hub+spoke*13.25,1.12,1.12,INK.lerp(Color("dfbd94"),sheen))
		last = spoke
	_joint(hub,3.9,3.7,BRASS,INK)
	_joint(hub,2,2,EDGE,MANE)


func _cart(art: Dictionary, distance: float, bounce: float) -> void:
	var bed := Vector2(-81,-35+0.6*bounce)
	var hub := Vector2(-64,-13)
	_joint(Vector2(-56,0),39,3.0,Color(0.13,0.06,0.04,0.63),Color(0.13,0.06,0.04,0.12))
	_stroke(bed+Vector2(3,16),Vector2(11,-20),3.4,1.4,BRASS)
	var grain: Texture2D = art.grain
	for pos: Vector2 in [Vector2(3,-5),Vector2(16,-7),Vector2(9,-14)]:
		_surface.draw_texture_rect(grain,Rect2(bed+pos,Vector2(19,15)),false,_tint*Color(1.1,1.01,0.85))
	# Crop above the painted axle. The facing wheel turns independently.
	_surface.draw_texture_rect_region(art.cart,Rect2(bed,Vector2(48,18)),Rect2(0,0,318,119),_tint)
	_stroke(bed+Vector2(1,17),bed+Vector2(46,17),2.0,2.0,LEATHER)
	_wheel(hub,distance/13.0)
	_surface.draw_texture_rect_region(art.driver,Rect2(bed+Vector2(31,-20),Vector2(25,23)),Rect2(0,0,234,215),_tint)
	_stroke(bed+Vector2(45,2),bed+Vector2(50,12),4.4,3.5,MANE)
	_stroke(bed+Vector2(49,12),bed+Vector2(54,13),3.8,2.0,INK)


func horse(base: Vector2, scale: Vector2, distance: float, mounted: bool, art: Dictionary, light: Color) -> void:
	_surface.draw_set_transform(base,0,scale)
	_tint = light
	var cycle := distance/44.0
	var beat := TAU*cycle
	var bob := 1.15*cos(2*beat+0.6)
	var croup := Vector2(-15,-29+bob)
	var shoulder := Vector2(13,-29+0.85*sin(2*beat))
	var poll := shoulder+Vector2(10,-18+1.75*sin(beat+0.78))
	var nose := poll+Vector2(12,11+1.3*cos(beat))
	var coat := Color("9d5837") if not mounted else Color("865345")
	var rim := Color("dc9054") if not mounted else Color("e6ae7e")
	_joint(Vector2(0,0),31,3.7,Color(0.10,0.04,0.04,0.67),Color(0.11,0.07,0.05,0.08))
	if not mounted:
		_cart(art,distance,bob)
	_leg(croup,cycle+0.5,false,false,false)
	_leg(shoulder,cycle,true,false,false)
	var tail := croup+Vector2(-14,-1.0+2*cos(beat))
	_stroke(croup+Vector2(-3,-5),tail,5.3,4.7,MANE)
	for i in 3:
		var end := tail+Vector2(-5-2*i+2*sin(beat+i*1.2),14-i*3+1.7*cos(beat))
		_stroke(tail+Vector2(0,i-1),end,3.7,0.63,INK if i==1 else MANE)
	_stroke(croup,shoulder,19,21,coat)
	_joint(croup,9.8,10.8,rim,LEATHER)
	_joint(shoulder,9.4,10.3,rim,LEATHER)
	_stroke(croup+Vector2(0,-8.6),shoulder+Vector2(0,-8.4),2.6,2.1,rim)
	_stroke(croup+Vector2(3,6.6),shoulder+Vector2(-3.0,7.3),3.4,3.8,LEATHER)
	_leg(croup,cycle,false,true,false)
	_leg(shoulder,cycle+0.5,true,true,false)
	_stroke(croup+Vector2(-5,-4),croup+Vector2(0,5),5.1,1.9,coat)
	_stroke(shoulder,poll,15.6,7.8,coat)
	_stroke(shoulder+Vector2(-5,-5),poll-Vector2(3,1),6.2,3.2,MANE)
	for i in 6:
		var crest := poll.lerp(shoulder,float(i)/7.0)-Vector2(2.8+0.43*i,1.8)
		_stroke(crest,crest+Vector2(-5.7-1.4*sin(beat+i),2.3),2.6,0.55,INK)
	_stroke(poll+Vector2(3,0),shoulder+Vector2(5,-2),1.7,1.1,rim)
	_joint(poll+Vector2(2,2.3),5.4,5.2,rim,LEATHER)
	_stroke(poll+Vector2(3,1),nose,8.2,5.4,coat)
	_stroke(poll+Vector2(5,0),nose+Vector2(0,-1.9),1.7,1.3,EDGE)
	_stroke(poll-Vector2(2,1),poll+Vector2(-3,-7.4),3.0,0.5,MANE)
	_stroke(poll+Vector2(1,0),poll+Vector2(2.7,-6),3.5,0.6,coat)
	_joint(nose,3.8,3.0,LEATHER,INK)
	_stroke(poll+Vector2(3.2,1.0),poll+Vector2(5.7,1.6),1.9,1.0,INK)
	_stroke(nose-Vector2(4,0),nose+Vector2(0,-3.5),1.2,1.4,BRASS)
	_stroke(poll-Vector2(1,3),nose-Vector2(3,0),1.1,1.3,MANE)
	_stroke(shoulder+Vector2(-2,-11),shoulder+Vector2(5,4),3.0,2.7,INK)
	_stroke(shoulder+Vector2(-1,-10),shoulder+Vector2(6,4),1.0,1.0,BRASS)
	var hand := Vector2(-32.0,-40+0.6*bob)
	if mounted:
		var hip := Vector2(0,-38+bob*0.76)
		_quad(hip+Vector2(-15,-2),hip+Vector2(8,-2),hip+Vector2(9,13),hip+Vector2(-12,14),Color("963d30"),Color("4d2128"))
		_stroke(hip+Vector2(-12,14),hip+Vector2(9,13),1.2,1.2,BRASS)
		_stroke(hip,hip+Vector2(8,8),7.5,5.7,LEATHER)
		_stroke(hip+Vector2(8,8),hip+Vector2(5,20),5.1,3.7,INK)
		_stroke(hip+Vector2(4,20),hip+Vector2(11,20),3.3,2.3,INK)
		var hem := hip+Vector2(-22,-1+3*cos(beat))
		var clasp := hip-Vector2(4,18)
		var fold := hip+Vector2(-13,5+sin(beat))
		_quad(clasp,hip,hip+Vector2(-16,7),hem,Color("a1412f"),Color("491e2b"))
		_stroke(clasp,fold,2.4,4.4,Color("812e29"))
		_stroke(clasp,hem,1.8,0.7,Color("b95833"))
		_stroke(hem,fold,0.86,1.28,BRASS)
		_surface.draw_texture_rect_region(art.driver,Rect2(hip+Vector2(-8,-26),Vector2(28,29)),Rect2(0,0,234,242),_tint)
		hand = hip+Vector2(13.5,-7.8)
	else:
		_stroke(Vector2(-35,-19),shoulder+Vector2(-1,1),2.0,2.0,BRASS)
	var sag := hand.lerp(nose,0.53)+Vector2(0,5.1+sin(beat))
	_stroke(hand,sag,1.1,1.1,MANE)
	_stroke(sag,nose,1.1,1.1,MANE)
	_joint(nose-Vector2(3,0),1.7,1.7,EDGE,BRASS)
