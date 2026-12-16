extends "res://scripts/qa/table_3d_stonework.gd"
## Both folios use one opaque surface. Model the fittings in binding space,
## then fit them to the same stone return as their rests and pick hulls.
enum { LEATHER, SPINE, FORE_EDGE, BRASS, GOLD, STEEL, ENAMEL, RUBY, BERYL, WAX, SILK, STRAP }
const HEIGHT := 1.009
const ARMS := Vector2(-0.035,0.642)
const POLE := Vector2(-0.025,0.550)
const STAMP := Vector2(0.324,0.237)
var _squad: bool
var _fit: Callable

func bind_book(squad: bool, mount: Transform3D, fit: Callable) -> void:
	frame = mount
	_squad = squad
	_fit = fit
	_binding()
	if squad:
		_armorial()
	else:
		_astrolabe()
	_fit = Callable()

func point(p: Vector3, _uv: Vector2) -> void:
	# Tooling, patina and contact shadows stay registered across every face.
	brush.set_uv(Vector2(p.x+(2.0 if _squad else 0.0),p.y))
	brush.add_vertex(_fit.call(frame*p))

# A die profile is a sequence of (scale, relief) pairs. A zero radius
# closes a face. Leave the last radius positive for openwork and bezels.
func _die(origin: Vector2, outline: PackedVector2Array, profile: PackedVector2Array,
		kind: int, tone := 1.0) -> void:
	for layer: int in range(1,profile.size()):
		var lo := profile[layer-1]
		var hi := profile[layer]
		for i: int in range(outline.size()):
			var a := outline[i-1]
			var b := outline[i]
			if lo.x==0.0:
				var center := _raise(origin,lo.y)
				face(center,_raise(origin+hi.x*a,hi.y),_raise(origin+hi.x*b,hi.y),center,kind,tone)
				continue
			face(_raise(origin+lo.x*a,lo.y),_raise(origin+lo.x*b,lo.y),
				_raise(origin+hi.x*b,hi.y),_raise(origin+hi.x*a,hi.y),kind,tone)

func _raise(v: Vector2,z: float) -> Vector3:
	return Vector3(v.x,v.y,z)

func _circle(count: int) -> PackedVector2Array:
	var path := PackedVector2Array()
	for i: int in range(count):
		path.append(Vector2.from_angle(TAU*i/count))
	return path

func _pin(center: Vector2,r: float,z: float,kind := GOLD,tone := 1.0) -> void:
	_die(center,_circle(8),PackedVector2Array([Vector2(r,z),Vector2(r*0.77,z+r*0.51),
		Vector2(0,z+r*0.72)]),kind,tone)

func _binding() -> void:
	var board := PackedVector2Array()
	var middle := Vector2(0,HEIGHT*0.5)
	for j: int in range(4):
		var angle := PI*0.5*j
		var corner := Vector2.from_angle(angle+PI*0.25).sign()*Vector2(0.545,HEIGHT*0.5-0.026)
		for i: int in range(5):
			board.append(corner+Vector2.from_angle(angle+i*PI/8.0)*0.026)
	_die(middle,board,PackedVector2Array([Vector2(0.0,-0.198),Vector2(0.972,-0.198),Vector2(1,-0.191),
		Vector2(1,-0.168),Vector2(0.985,-0.156),Vector2(0,-0.156)]),LEATHER,0.78)
	_die(middle,board,PackedVector2Array([Vector2(0.953,-0.162),Vector2(0.944,-0.13),
		Vector2(0.948,-0.086),Vector2(0.941,-0.053),Vector2(0.954,-0.021)]),FORE_EDGE)
	_die(middle,board,PackedVector2Array([Vector2(0.944,-0.021),Vector2(0.99,-0.021),Vector2(1,-0.013),
		Vector2(1,0.005),Vector2(0.989,0.015),Vector2(0.968,0.021),Vector2(0,0.021)]),LEATHER)
	_spine()
	for sign_x: float in [-1,1]:
		for sign_y: float in [-1,1]:
			_corner(Vector2(sign_x,sign_y))

func _spine() -> void:
	# Raised sewing supports with a rolled headcap at either end.
	var shape := PackedVector2Array([Vector2(0.0,0.0),Vector2(0.0,0.102),
		Vector2(0.009,0.115),Vector2(0.024,0.115),Vector2(0.029,0.108)])
	for y: float in [0.105,0.293,0.714,0.902]:
		for knot: Vector2 in [Vector2(-0.036,0.108),Vector2(-0.022,0.114),Vector2(-0.012,0.126),
				Vector2(0.012,0.126),Vector2(0.022,0.114),Vector2(0.036,0.108)]:
			shape.append(knot+Vector2(y,0))
	shape.append_array(PackedVector2Array([Vector2(0.98,0.108),Vector2(0.985,0.115),
		Vector2(1,0.115),Vector2(HEIGHT,0.102),Vector2(HEIGHT,0.0)]))
	var center := Vector3(-0.557,0,-0.091)
	for i: int in range(16):
		var a := Vector3.BACK.rotated(Vector3.UP,0.23-i*0.225)
		var b := a.rotated(Vector3.UP,-0.225)
		for k: int in range(1,shape.size()):
			var s := shape[k-1]
			var t := shape[k]
			var c := center+Vector3.UP*s.x
			var d := center+Vector3.UP*t.x
			face(c+a*s.y,c+b*s.y,d+b*t.y,d+a*t.y,SPINE)

func _corner(signs: Vector2) -> void:
	# Lobed gilt chapes for the register, split lance tips for the archive.
	var seat := Vector2(0,HEIGHT*0.5)+signs*Vector2(0.505,0.439)
	var shape := PackedVector2Array()
	var half := [Vector2(0.044,0.044),Vector2(0.058,0.023),Vector2(0.058,-0.102),
		Vector2(0.041,-0.143),Vector2(0.021,-0.097),Vector2(0.024,-0.072),
		Vector2(0.005,-0.041),Vector2(-0.013,-0.038),Vector2(-0.041,-0.041)]
	if not _squad:
		half = [Vector2(0.045,0.045),Vector2(0.058,0.020),Vector2(0.057,-0.115),
			Vector2(0.028,-0.076),Vector2(0.021,-0.029),Vector2(-0.018,-0.047),Vector2(-0.066,-0.066)]
	for v: Vector2 in half:
		shape.append(signs*v)
	for i: int in range(half.size()-2,0,-1):
		shape.append(signs*Vector2(half[i].y,half[i].x))
	_die(seat,shape,PackedVector2Array([Vector2(1,0.019),Vector2(1,0.03),Vector2(0.84,0.04),
		Vector2(0,0.04)]),BRASS,0.91)
	_die(seat,_circle(12),PackedVector2Array([Vector2(0.034,0.039),Vector2(0.03,0.046),
		Vector2(0,0.046)]),STEEL,0.8)
	_pin(seat,0.021,0.046,GOLD,1.21)
	for delta: Vector2 in [Vector2(0.036,-0.084),Vector2(-0.084,0.036)]:
		_pin(seat+delta*signs,0.008,0.037,GOLD)

func _armorial() -> void:
	var shield := PackedVector2Array()
	var edge := [Vector2(0,0.254),Vector2(0.069,0.221),Vector2(0.135,0.216),
		Vector2(0.208,0.221),Vector2(0.263,0.241),Vector2(0.248,0.025),
		Vector2(0.23,-0.056),Vector2(0.192,-0.122),Vector2(0.132,-0.174),
		Vector2(0.061,-0.221),Vector2(0,-0.271)]
	for v: Vector2 in edge:
		shield.append(v)
	for i: int in range(edge.size()-2,0,-1):
		shield.append(Vector2(-edge[i].x,edge[i].y))
	_die(ARMS,shield,PackedVector2Array([Vector2(1.06,0.02),Vector2(1.04,0.041),
		Vector2(0.98,0.046),Vector2(0,0.046)]),BRASS,0.48)
	_die(ARMS,shield,PackedVector2Array([Vector2(1,0.044),Vector2(0.965,0.06),
		Vector2(0.901,0.06),Vector2(0.883,0.052)]),GOLD,1.21)
	_die(ARMS,shield,PackedVector2Array([Vector2(0.886,0.046),Vector2(0.886,0.053),
		Vector2(0.80,0.06),Vector2(0,0.06)]),ENAMEL)
	for i: int in [0,3,5,7,10,13,15,17]:
		_pin(ARMS+shield[i]*0.932,0.009,0.059,BRASS,0.82)
	# A single flared, bevelled cross set into the red enamel.
	var cross_shape := PackedVector2Array()
	for i: int in range(4):
		var reach := 0.187 if i!=3 else 0.252
		if i==1: reach = 0.132
		for v: Vector2 in [Vector2(0.03,-0.03),Vector2(reach-0.036,-0.025),
				Vector2(reach,-0.047),Vector2(reach,0.047),Vector2(reach-0.036,0.025)]:
			cross_shape.append(v.rotated(PI*0.5*i))
	var heart := ARMS+Vector2(0,0.063)
	_die(heart,cross_shape,PackedVector2Array([Vector2(1,0.056),Vector2(1,0.077),
		Vector2(0.88,0.091),Vector2(0,0.091)]),GOLD,1.28)
	_jewel(heart,0.056,0.091,RUBY,4)
	for i: int in range(3):
		_medallion(Vector2((i-1)*0.299,0.207),i==0)
	# Leather strap returns around the fore edge between the boards.
	block(Vector3(0.515,0.519,0.035),Vector3(0.126,0.143,0.028),STRAP)
	block(Vector3(0.573,0.519,-0.076),Vector3(0.024,0.143,0.24),STRAP)
	for y: float in [0.468,0.570]:
		_pin(Vector2(0.546,y),0.011,0.049)
	var clasp := Vector2(0.426,0.519)
	_die(clasp,_circle(18),PackedVector2Array([Vector2(0.095,0.021),Vector2(0.108,0.051),
		Vector2(0.094,0.063),Vector2(0,0.063)]),BRASS,0.71)
	_flower(clasp,0.125,6,0.063,0.048,GOLD)
	_jewel(clasp,0.04,0.108,RUBY,8)

func _medallion(center: Vector2, gilt: bool) -> void:
	var circle := _circle(32)
	_die(center,circle,PackedVector2Array([Vector2(0.133,0.02),Vector2(0.135,0.036),
		Vector2(0.126,0.055),Vector2(0.12,0.057),Vector2(0.112,0.048),
		Vector2(0,0.048)]),BRASS,1.12 if gilt else 0.67)
	var metal := GOLD if gilt else STEEL
	_die(center,circle,PackedVector2Array([Vector2(0.112,0.046),Vector2(0.104,0.065),
		Vector2(0.082,0.071),Vector2(0.073,0.064),Vector2(0,0.064)]),metal,1.0)
	_flower(center,0.077,8,0.064,0.027,metal)
	_pin(center,0.028,0.09,metal,1.24)

func _flower(center: Vector2,r: float,count: int,z: float,h: float,kind: int) -> void:
	var top := _raise(center,z+h)
	for i: int in range(count):
		var v := Vector2.from_angle(TAU*i/count+PI*0.5)*r
		var tip := _raise(center+v,z)
		for side: float in [-1,1]:
			var root := _raise(center+v.rotated(side*PI/count)*0.47,z)
			face(tip,root,top,top,kind,1.24 if side>0 else 0.73)

func _jewel(center: Vector2,r: float,z: float,kind: int,count: int) -> void:
	var facets := _circle(count)
	_die(center,facets,PackedVector2Array([Vector2(r,z-0.004),Vector2(r*0.82,z+0.014),
		Vector2(0,z+0.014)]),GOLD,1.19)
	_die(center,facets,PackedVector2Array([Vector2(r*0.72,z+0.014),Vector2(r*0.40,z+0.032),
		Vector2(0,z+0.032)]),kind)

func _astrolabe() -> void:
	var ring := _circle(64)
	_die(POLE,ring,PackedVector2Array([Vector2(0.273,0.02),Vector2(0.27,0.035),
		Vector2(0.259,0.037),Vector2(0.25,0.027),Vector2(0.218,0.027),
		Vector2(0.213,0.037),Vector2(0.207,0.035),Vector2(0.206,0.021)]),BRASS,1.04)
	# The alternating facets meet on a raised ridge, so the two halves of
	# each pointer trade highlights as the view moves across the case.
	for i: int in range(8):
		var v := Vector2.from_angle(i*TAU/8)
		var major := i%2==0
		var reach := 0.376 if major else 0.245
		var base := 0.061 if major else 0.039
		var peak := 0.098 if major else 0.076
		var c := POLE+v*0.047
		var tip := _raise(POLE+v*reach,0.043)
		var ridge := _raise(c,peak)
		for s: float in [-1,1]:
			var root := _raise(c+v.orthogonal()*s*base,0.044)
			var knee := _raise(c+v*0.092+v.orthogonal()*s*base*0.48,0.044)
			var value := (1.52 if s>0 else 0.88)*(1.0 if major else 0.77)
			face(root,knee,tip,ridge,GOLD,value)
			face(tip,knee,knee-Vector3.BACK*0.023,tip-Vector3.BACK*0.023,BRASS,0.58)
			face(knee,root,root-Vector3.BACK*0.023,knee-Vector3.BACK*0.023,BRASS,0.62)
		var bearing := POLE+v*(0.407 if major else 0.314)
		_pin(bearing,0.025 if major else 0.018,0.021,BRASS,1.32)
	_die(POLE,_circle(24),PackedVector2Array([Vector2(0.088,0.043),Vector2(0.09,0.078),
		Vector2(0.079,0.103),Vector2(0,0.103)]),BRASS)
	_jewel(POLE,0.074,0.103,BERYL,10)
	_seal()

func _seal() -> void:
	for s: float in [-1,1]:
		var line := Vector2(-0.81 if s<0 else 0.31,-1.0).normalized()
		var crosswise := Vector2(-line.y,line.x)
		var length := 0.227
		var widths := PackedFloat32Array([-1,-0.76,-0.11,0.67,1])
		var depths := PackedFloat32Array([0.032,0.04,0.053,0.036,0.043])
		for i: int in range(1,widths.size()):
			var a := STAMP+crosswise*(s*0.021+widths[i-1]*0.046)
			var b := STAMP+crosswise*(s*0.021+widths[i]*0.046)
			var end_a := a+line*(length-0.025*(1.0-absf(widths[i-1])))
			var end_b := b+line*(length-0.025*(1.0-absf(widths[i])))
			face(_raise(a,0.029),_raise(b,0.029),_raise(end_b,depths[i]),
				_raise(end_a,depths[i-1]),SILK,1.29 if i==1 or i==4 else 0.88)
	var spill := PackedVector2Array()
	for i: int in range(48):
		var a := TAU*i/48
		var lobes := 1.0+0.068*sin(5*a)+0.033*cos(7*a+0.5)+0.025*cos(11*a)
		spill.append(Vector2.from_angle(a)*lobes)
	_die(STAMP,spill,PackedVector2Array([Vector2(0.153,0.021),Vector2(0.155,0.041),
		Vector2(0.149,0.062),Vector2(0.135,0.078),Vector2(0.12,0.08),
		Vector2(0.094,0.058),Vector2(0,0.058)]),WAX)
	_die(STAMP,_circle(40),PackedVector2Array([Vector2(0.114,0.054),Vector2(0.111,0.083),
		Vector2(0.104,0.084),Vector2(0.099,0.072),Vector2(0.093,0.073),
		Vector2(0.089,0.078),Vector2(0,0.078)]),WAX,0.84)
	_flower(STAMP,0.085,8,0.078,0.023,WAX)
	_pin(STAMP,0.022,0.099,WAX,1.31)

const MATERIAL := """
shader_type spatial;
render_mode unshaded,cull_disabled;
uniform float hours;
uniform float night;
uniform vec2 focus;
uniform vec3 hinges;
uniform float rise;
varying float interest;
uniform vec3 candle;
varying vec3 p;
varying vec3 normal_case;
varying vec3 to_eye;
float hash(vec2 k){
	vec3 a=fract(k.xyx*vec3(0.1031,0.1030,0.0973));
	a+=dot(a,a.yzx+33.33);
	return fract((a.x+a.y)*a.z);
}
float grain(vec2 k){
	vec2 i=floor(k);
	vec2 u=fract(k);
	u=u*u*(3.0-2.0*u);
	return mix(mix(hash(i),hash(i+vec2(1,0)),u.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1)),u.x),u.y);
}
float roll(float d,float w){return exp(-d*d*w);}
// Fade small tooled details instead of flashing thin lines at table scale.
float impression(float d,float half_width,float pixel){
	float pad=max(0.0006,pixel*0.62);
	return 1.0-smoothstep(half_width-pad,half_width+pad,abs(d));
}

// Gilt rules and intaglio are filtered by the projected size of the book.
float linework(float d,float width,float px){
	return min(1.0,2.0*width/px)*impression(d,width,px);
}
float ellipse(vec2 d,vec2 radii,float width,float px){
	return linework((length(d/radii)-1.0)*min(radii.x,radii.y),width,px);
}
float cuts(vec2 d,float count,float inner,float outer,float width,float px){
	float r=length(d);
	float a=atan(d.y,d.x+0.00001);
	return linework(r*sin(count*0.5*a)*2.0/count,width,px)
		*smoothstep(inner-px,inner+px,r)*(1.0-smoothstep(outer-px,outer+px,r));
}
float gilding(vec2 q,vec2 delta,float squad,float px){
	vec2 edge=vec2(0.571,0.5045)-abs(q-vec2(0.0,0.5045));
	float border=min(edge.x,edge.y);
	float fillet=linework(border-0.046,0.004,px)+linework(border-0.057,0.0014,px);
	fillet+=linework(border-0.100,0.002,px);
	// Repeated blind stamps terminate under the chapes.
	float along=edge.x<edge.y?q.y+0.007:q.x;
	float tooth=abs(fract(along/0.057+0.5)-0.5)*0.057;
	fillet+=0.71*linework(abs(border-0.078)+tooth-0.015,0.0026,px);
	// Paired leaf scrolls pressed in each corner.
	vec2 e=edge-vec2(0.11);
	float arc=ellipse(e-vec2(0.029,0.066),vec2(0.029,0.066),0.0029,px);
	arc+=ellipse(e.yx-vec2(0.029,0.066),vec2(0.029,0.066),0.0029,px);
	arc+=ellipse(e-vec2(0.076),vec2(0.028),0.003,px);
	arc+=linework(abs(e.x-e.y)+abs(e.x+e.y-0.15)-0.026,0.0034,px);
	float r=length(delta);
	float decoration=0.0;
	if(squad>0.5){
		vec2 fan=delta*vec2(1.0,1.13);
		decoration=cuts(fan,72.0,0.224,0.33,0.0014,px)+cuts(fan,24.0,0.232,0.349,0.0025,px);
		decoration*=smoothstep(0.097,0.129,border)*smoothstep(0.321,0.4,q.y);
		decoration+=linework(length(vec2(abs(abs(q.x)-0.15)-0.15,q.y-0.207))-0.145,0.003,px);
	}else{
		vec2 orbit=vec2(delta.x+delta.y,delta.x-delta.y)*0.7071;
		decoration=ellipse(orbit,vec2(0.394,0.174),0.0022,px);
		decoration+=ellipse(orbit,vec2(0.174,0.394),0.0022,px);
		decoration+=0.72*cuts(delta,64.0,0.275,0.291,0.0021,px);
		decoration+=cuts(delta,16.0,0.274,0.31,0.003,px);
		decoration+=linework(r-0.313,0.0024,px)+linework(r-0.181,0.002,px);
		decoration+=cuts(delta,32.0,0.111,0.172,0.0017,px);
	}
	return min(1.0,fillet+arc+decoration);
}
void vertex(){
	float upper=step(1.0,UV.x);
	vec2 binding=vec2(upper,1.0-upper);
	interest=smoothstep(0.0,1.0,dot(binding,focus));
	if(interest>0.0){
		// Undo the linear part of _fit at the two shelf heights before
		// rotating. Reapply it so both ends stay seated on the same rail.
		float taper=0.946-0.074*VERTEX.x;
		vec2 pivot=vec2(dot(binding,hinges.xy),hinges.z);
		vec2 relative=vec2((VERTEX.y-0.116)/taper,VERTEX.z)-pivot;
		float a=rise*interest;
		mat2 turn=mat2(vec2(cos(a),sin(a)),vec2(-sin(a),cos(a)));
		vec2 swung=pivot+turn*relative;
		VERTEX.yz=vec2(0.116+taper*swung.x,swung.y);
		NORMAL.yz=turn*NORMAL.yz;
	}
	p=VERTEX;
	normal_case=NORMAL;
	to_eye=(inverse(MODEL_MATRIX)*vec4(CAMERA_POSITION_WORLD,1.0)).xyz-p;
}
void fragment(){
	float mat=UV2.x;
	float squad=step(1.0,UV.x);
	vec2 q=UV-vec2(squad*2.0,0.0);
	vec2 d=q-mix(vec2(-0.025,0.55),vec2(-0.035,0.642),squad);
	float px=max(0.0001,max(length(dFdx(q)),length(dFdy(q))));
	float fine=1.0-smoothstep(0.002,0.009,px);
	vec3 eye=normalize(to_eye);
	vec3 n=normalize(normal_case);
	if(dot(n,eye)<0.0) n=-n;
	float t=hours;
	float pulse=0.95+0.091*sin(t*5.83-1.0)+0.067*cos(t*9.37-2.63)+0.042*sin(t*14.2);
	vec3 ray=candle+vec3(0.023*sin(6.3*t),0.039,0.068)-p;
	vec3 l=normalize(ray);
	float fire=pulse*(1.0-0.72*squad)/(1.0+3.6*dot(ray,ray));
	float grain1=grain(q*7.1);
	float cloud=grain(q*16.0+vec2(grain1,0.3));
	float grain2=mix(0.5,grain(q*69.0+cloud),1.0-smoothstep(0.006,0.021,px));
	float pore=mix(0.5,grain(q*277.0+vec2(1.8*grain2,grain1)),fine);
	float tooth=0.65*grain1+0.35*grain2;
	vec3 warm=vec3(1.0,0.517,0.17);
	vec3 moon=mix(vec3(0.68,0.81,1.0),vec3(1.0,0.45,0.25),smoothstep(1.5,4.0,night));
	float view=abs(dot(n,eye));
	float edge=1.0-view;
	float exposure=clamp(0.83+0.19*n.y-0.23*n.x+0.22*n.z,0.34,1.26);
	float flicker=pow(max(0.0,dot(n,normalize(l+eye))),22.0);
	float sky=pow(max(0.0,dot(n,normalize(eye+vec3(-0.26,0.96,0.66)))),19.0);
	float key=pow(max(0.0,dot(n,normalize(eye+vec3(0.71,0.32,0.76)))),14.0);
	vec3 color=vec3(0.0);
	float r=length(d);
	float depth=min(0.571-abs(q.x),0.5045-abs(q.y-0.5045));
	vec2 boss=vec2(abs(abs(q.x)-0.1495)-0.1495,q.y-0.207);
	if(mat<1.5){
		vec3 hide=mix(vec3(0.073,0.09,0.108),vec3(0.331,0.036,0.022),squad);
		float wear=smoothstep(0.58,0.88,grain2*0.49+grain1*0.23+0.28*cloud);
		hide*=0.46+0.22*grain1+0.31*cloud+0.25*grain2+0.29*pore;
		float broken=abs(pore-0.5);
		hide*=1.0-0.214*smoothstep(0.156,0.41,broken);
		hide+=vec3(0.089,0.054,0.031)*wear;
		float tooling=0.0;
		if(mat<0.5){
			tooling=gilding(q,d,squad,px);
			float gouge=linework(depth-0.092,0.008,px)+linework(depth-0.039,0.007,px);
			hide*=1.0-0.52*gouge;
			float rim=1.0-smoothstep(0.005,0.035,depth);
			hide+=vec3(0.27,0.14,0.05)*(wear+0.16)*rim;
			hide*=1.0-0.37*roll(q.x+0.533,6000.0);
		}else{
			float cord=abs(abs(q.y-0.5035)-0.3045)-0.094;
			hide*=0.86+0.29*roll(cord,1021.0);
			hide*=1.0-0.41*roll(abs(cord)-0.032,9300.0);
			tooling=linework(abs(cord)-0.044,0.003,px)+linework(cord,0.005,px);
			tooling+=linework(abs(q.y-0.505)+abs(q.x+0.618)*2.0-0.105,0.004,px);
		}
		color=hide*exposure+moon*(0.012+0.045*edge+0.073*sky)*(0.62+pore)+warm*fire*0.14;
		color+=vec3(0.228,0.146,0.101)*key*(0.08+tooth*0.35);
		color=mix(color,vec3(0.779,0.465,0.196)*(0.53+0.39*cloud+0.26*pore),tooling*(0.24+0.43*grain2));
		// Attachment shadows live under the actual castings.
		if(squad>0.5){
			float shield=1.0-smoothstep(0.203,0.31,length((d+vec2(0,0.02))*vec2(0.96,1.05)));
			float medals=1.0-smoothstep(0.116,0.173,length(boss+vec2(0.006,0.011)));
			float clasp=1.0-smoothstep(0.085,0.15,length(q-vec2(0.44,0.509)));
			color*=1.0-0.85*max(shield,max(medals,clasp));
		}else{
			color*=1.0-0.81*(1.0-smoothstep(0.13,0.205,length(q-vec2(0.34,0.231))));
			color*=1.0-0.64*roll(r-0.239,880.0);
			color*=1.0-0.56*cuts(d+vec2(-0.01,0.006),4.0,0.04,0.372,0.03,px);
		}
	}else if(mat<2.5){
		float pages=grain(vec2(p.y*5.0,(p.z+0.251*q.y)*354.0));
		color=vec3(0.548,0.335,0.176)*(0.54+0.61*pages)*exposure;
	}else if(mat<5.5){
		vec3 brass=vec3(0.551,0.294,0.108);
		vec3 gold=vec3(0.852,0.515,0.163);
		vec3 steel=vec3(0.193,0.176,0.172);
		vec3 metal=mat<3.5?brass:(mat<4.5?gold:steel);
		float polish=0.49+0.26*cloud+0.32*grain2+0.23*pore;
		float brush_marks=mix(0.5,grain(vec2(q.x*81.0,q.y*481.0+q.x*72.0)),fine);
		polish*=0.88+0.22*brush_marks;
		float bounce=0.51+0.21*dot(n,normalize(vec3(-0.5,0.58,0.83)))+0.25*grain1;
		vec3 reflected=reflect(-eye,n);
		float window=roll(reflected.y-0.673,48.0)+0.39*roll(reflected.y+0.19,130.0);
		// Broken window highlights and a darker band reflected off the shelf.
		float sweep=dot(q,vec2(0.82,0.38))+0.23*reflected.x+0.013*(cloud-0.5);
		float gleam=roll(sweep-0.23,59.0)+0.76*roll(sweep+0.20,149.0);
		float hall=0.94-0.41*roll(sweep-0.006,180.0)-0.35*roll(sweep-0.44,243.0);
		color=metal*polish*(bounce+0.16*edge+0.11*key+0.39*fire)*hall;
		color+=mix(vec3(0.42,0.292,0.139),vec3(0.154,0.141,0.129),step(4.5,mat))*gleam*polish;
		color+=mix(vec3(1.0,0.753,0.392),moon,step(4.5,mat))*(0.30*sky+0.19*window+0.054*key+0.17*gleam*sky);
		color+=warm*(fire*flicker*1.34+0.11*edge);
		if(squad<0.5){
			float marks=cuts(d,96.0,0.229,0.25,0.0019,px)+cuts(d,32.0,0.218,0.252,0.003,px);
			if(mat<3.5) color*=1.0-0.88*min(1.0,marks);
		}else if(q.y<0.35){
			float dist=length(boss);
			float side_glint=roll(boss.y-0.056+0.36*boss.x,851.0);
			color*=0.92+0.19*boss.y/0.135-0.56*roll(dist-0.076,25487.0)-0.52*roll(dist-0.113,58000.0);
			color+=mix(vec3(0.54,0.372,0.169),vec3(0.19,0.179,0.172),step(4.5,mat))*side_glint*polish;
			float milling=cuts(boss,32.0,0.084,0.102,0.0028,px);
			color*=1.0-0.51*milling;
		}
	}else if(mat<6.5){
		float pattern=cuts(d,40.0,0.031,0.313,0.002,px);
		color=vec3(0.539,0.042,0.021)*(0.32+0.38*cloud+0.52*roll(r,55.0)+0.24*pattern);
		color+=vec3(0.19,0.074,0.044)*roll(d.y-0.091-0.22*d.x,161.0);
		float relief=min(abs(d.x-0.009),abs(d.y-0.057));
		color*=0.46+0.54*smoothstep(0.022,0.063,relief);
	}else if(mat<8.5){
		vec2 facet=d/0.055;
		if(mat<7.5) facet=q.x>0.3?(q-vec2(0.426,0.519))/0.029:(d-vec2(0.0,0.063))/0.04;
		vec3 glass=mat<7.5?vec3(0.68,0.027,0.012):vec3(0.047,0.245,0.272);
		float flash=roll(length(facet+vec2(0.33,-0.39)),41.0);
		float caustic=roll(length(facet-vec2(0.08,-0.44)),3.4);
		color=glass*(0.19+0.45*abs(n.x)+0.21*n.y+caustic*1.53);
		color+=vec3(0.98,0.883,0.73)*(0.31*sky+0.24*flicker+0.064*key+0.86*flash);
	}else if(mat<9.5){
		float rim=length(q-vec2(0.324,0.237));
		color=vec3(0.524,0.026,0.016)*(0.56+0.29*cloud+0.25*grain2)*exposure;
		color*=1.0-0.68*roll(rim-0.097,30083.0);
		float seal_crease=cuts(q-vec2(0.324,0.237),8.0,0.018,0.078,0.003,px);
		color*=0.88+0.39*roll(rim-0.126,1935.0)-0.31*seal_crease;
		color+=vec3(0.38,0.113,0.045)*roll(rim-0.11,52061.0)*(0.28+0.57*cloud);
		color+=vec3(0.62,0.143,0.071)*(0.51*sky+0.57*flicker+0.27*key+0.12*edge);
	}else if(mat<10.5){
		color=vec3(0.481,0.017,0.024)*(0.76+0.36*cloud+0.23*pore+0.39*sky);
	}else{
		color=vec3(0.225,0.028,0.011)*(0.53+grain2)*exposure;
		color+=warm*linework(abs(q.y-0.519)-0.057,0.003,px)*0.54;
	}
	float emphasis=interest;
	float rim_light=0.73+0.27*smoothstep(0.0,0.156,depth);
	float contact=0.68+0.32*smoothstep(0.0,0.114,q.y);
	color*=UV2.y*contact*rim_light*(1.02+0.089*fire);
	color+=moon*0.042*edge;
	// One passing reflection during the existing, reversible focus swing.
	float strike=roll(q.x+0.38*(q.y-0.49)-1.82*(interest-0.49),34.0);
	float moving=4.0*interest*(1.0-interest)*strike;
	float fittings=step(2.5,mat)*(1.0-step(5.5,mat));
	float seal=step(8.5,mat)*(1.0-step(9.5,mat));
	color+=vec3(1.0,0.74,0.36)*moving*(0.026+0.36*fittings+0.14*seal);
	color*=1.0+emphasis*(0.24+0.095*fittings);
	color+=emphasis*warm*(0.039+0.103*edge+0.073*key);
	ALBEDO=min(color,vec3(0.8))+vec3(0.195)*(1.0-exp(-max(color-vec3(0.8),vec3(0.0))*5.1));
}
"""
