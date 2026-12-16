extends "res://scripts/qa/table_3d_stonework.gd"
## The west aumbry is one opaque mesh. Coordinates here are local to the
## stone return. The parent supplies the existing Table button projections.
enum { BOARD, POST, BINDING, LEAVES, LIP, GOLD, GILT, BULLION, IRON, WINE, COAL, SEAL, RIBBON, WAX, FIRE, SHADOW }
const SQUAD := 2.43
const ARCHIVE := 1.207
const SILL := 0.608
const CROWN := 3.63
const LEAN := 0.236
const LAMP := Vector3(-0.777,1.684,0.264)
var targets: Array[PackedVector3Array] = []
var glow_point: Vector3

# The table looks down into the room. Taper the open case towards the
# inner jamb, keeping the stone arch, sill and floor contact fixed.
func _fit(a: Vector3) -> Vector3:
	var strength := smoothstep(0,0.91,a.y)*(1.0-smoothstep(CROWN,4.57,a.y))
	a.y += strength*(0.116-a.y*(0.054+0.074*a.x))
	return a

func point(p: Vector3,uv: Vector2) -> void:
	brush.set_uv(uv)
	brush.add_vertex(_fit(frame*p))

func wick_position() -> Vector3:
	return _fit(LAMP)

func build(mount: Transform3D) -> void:
	name = "Aumbry"
	transform = mount
	begin()
	_carcass()
	_tracery()
	_library()
	_folio(true)
	_folio(false)
	_candle()
	seal(BINDINGS)
	finish.set_shader_parameter("candle",wick_position())
	glow_point = mount*_fit(LAMP+Vector3.BACK*0.055)

func light(seconds: float,night: int,focus: Vector3) -> void:
	finish.set_shader_parameter("hours",seconds)
	finish.set_shader_parameter("night",float(night))
	finish.set_shader_parameter("focus",Vector2(focus.x,focus.y))

# Profile a front edge with a dark undercut, rounded bead and worn lip.
# The centre panel, stile and all mouldings use the same timber coordinates.
func _rail(x: float,y: float,z: float,width: float,scale: float) -> void:
	var section := [Vector3(-0.096,-0.059,0.43),Vector3(-0.073,-0.029,0.62),
		Vector3(-0.056,-0.021,1.18),Vector3(-0.046,-0.035,0.66),
		Vector3(-0.034,-0.021,0.54),Vector3(-0.029,-0.002,0.90),
		Vector3(0.005,0,1.22),Vector3(0.024,-0.019,1.64),
		Vector3(0.036,0.004,0.68),Vector3(0.044,0.008,1.67),
		Vector3(0.051,-0.019,1.76)]
	for i: int in range(1,section.size()):
		var a: Vector3 = section[i-1]
		var b: Vector3 = section[i]
		var low := Vector3(x,y+a.x*scale,z+a.y*scale)
		var high := Vector3(x,y+b.x*scale,z+b.y*scale)
		var edge := Vector3.RIGHT*width*0.5
		face(low-edge,low+edge,high+edge,high-edge,BOARD,b.z)

func _carcass() -> void:
	block(Vector3(-0.032,2.21,-0.175),Vector3(2.62,4.46,0.087),POST,0.25)
	block(Vector3(0,0.078,0.061),Vector3(2.56,0.16,0.571),BOARD,0.81)
	_rail(-0.061,0.101,0.368,2.43,0.89)
	for x: float in [-1.23,1.12]:
		block(Vector3(x,2.057,0.049),Vector3(0.134,4.10,0.433),POST,0.84)
		shaft(Vector3(x,0.134,0.259),0.053,0.051,3.945,POST,1.41,10)
		for y: float in [SILL,ARCHIVE,SQUAD,CROWN,4.016]:
			shaft(Vector3(x,y-0.047,0.259),0.075,0.075,0.076,POST,1.34,10)
			shaft(Vector3(x,y+0.029,0.259),0.075,0.053,0.024,GOLD,0.66,10)
	for door: int in range(4):
		var x := -0.924+door*0.577
		block(Vector3(x,0.329,0.239),Vector3(0.571,0.423,0.111),POST,0.88)
		block(Vector3(x,0.322,0.298),Vector3(0.393,0.281,0.031),POST,1.28)
		for k: float in [-1.0,1.0]:
			block(Vector3(x+0.241*k,0.329,0.306),Vector3(0.067,0.419,0.048),POST,1.12)
			block(Vector3(x,0.326+0.171*k,0.308),Vector3(0.431,0.057,0.05),BOARD,1.27)
			rod(Vector3(x+0.193*k,0.185,0.313),Vector3(x+0.193*k,0.464,0.313),0.014,BOARD,1.74)
	for y: float in [SILL,ARCHIVE,SQUAD,CROWN]:
		block(Vector3(-0.055,y-0.006,0.072),Vector3(2.409,0.109,0.465),BOARD,1.12)
		_rail(-0.065,y,0.351,2.38,1.0)

# Each rib follows a cubic from spring to cusp. Small rolled fillets run
# along the broad oak ribs and follow the same silhouette at a distance.
func _rib(a: Vector2,b: Vector2,c: Vector2,d: Vector2,r: float,z: float,kind: int,tone: float) -> void:
	var n := 11 if r>0.023 else 7
	var last := Vector3(a.x,a.y,z)
	for i: int in range(1,n+1):
		var u := a.bezier_interpolate(b,c,d,float(i)/n)
		var next := Vector3(u.x,u.y,z)
		rod(last,next,r,kind,tone)
		last = next

func _tracery() -> void:
	# Shadowed back, scribed to the inside of the stone hood.
	for s: float in [-1,1]:
		var peak := Vector3(0,4.973,-0.026)
		var heel := Vector3(0,3.972,-0.026)
		var prev := Vector3(1.149*s,3.972,-0.026)
		for i: int in range(1,11):
			var u := i/10.0
			var q := Vector3(1.149*s*(1-u*u),lerpf(heel.y,peak.y,1.32*u-0.32*u*u),peak.z)
			face(heel,prev,q,q,SHADOW)
			prev = q
		var a := Vector2(s*1.176,3.957)
		var b := Vector2(s*1.151,4.482)
		var c := Vector2(s*0.536,4.881)
		var d := Vector2(0,4.982)
		_rib(a,b,c,d,0.064,0.149,POST,1.06)
		_rib(a,b,c,d,0.016,0.212,BOARD,1.76)
		_rib(a*Vector2(0.924,1),b,c*Vector2(0.868,0.978),d-Vector2(0,0.077),0.014,0.188,GOLD,1.03)
		a = Vector2(s*1.13,3.985)
		b = Vector2(s*1.03,4.558)
		c = Vector2(s*0.344,4.694)
		d = Vector2(0,4.117)
		_rib(a,b,c,d,0.032,0.178,BOARD,1.61)
		_rib(a,b,c,d,0.012,0.209,GILT,0.99)
		_rib(Vector2(s*1.096,4.049),Vector2(s*0.948,4.322),Vector2(s*0.792,4.329),Vector2(s*0.721,4.217),0.021,0.199,GOLD,0.98)
		_rib(Vector2(s*0.721,4.217),Vector2(s*0.68,4.446),Vector2(s*0.269,4.432),Vector2(0,4.105),0.022,0.20,GOLD,1.13)
		_rib(Vector2(0,4.20),Vector2(0.48*s,4.45),Vector2(0.476*s,4.807),Vector2(0,4.906),0.030,0.17,BOARD,1.54)
		_rib(Vector2(0,4.20),Vector2(0.48*s,4.45),Vector2(0.476*s,4.807),Vector2(0,4.906),0.011,0.199,GILT,0.92)
		# Pierced quatrefoil. The four lobes leave open shadow
		# between the inner carving and the rolled edge of the arch.
		var lower := Vector2(0,4.335)
		var joint := Vector2(0.118*s,4.482)
		var neck := Vector2(0.111*s,4.657)
		var peak_tip := Vector2(0,4.788)
		_rib(lower,Vector2(0.092*s,4.328),Vector2(0.153*s,4.399),joint,0.017,0.193,GOLD,1.16)
		_rib(joint,Vector2(0.288*s,4.413),Vector2(0.282*s,4.739),neck,0.017,0.193,GOLD,1.23)
		_rib(neck,Vector2(0.143*s,4.743),Vector2(0.069*s,4.79),peak_tip,0.017,0.193,GOLD,1.01)
		_rib(Vector2(0.009*s,4.019),Vector2(s*0.049,4.172),Vector2(s*0.164,4.162),Vector2(s*0.162,4.103),0.021,0.226,GILT,1.32)
	shaft(Vector3(0,3.961,0.219),0.004,0.063,0.115,GILT,1.3,7)
	shaft(Vector3(0,4.076,0.219),0.064,0.014,0.074,GOLD,1.23,7)

# Curved spine with raised cords. The stock behind the spine catches the
# candle at a much lower value than the gilt bindings on the two usable books.
func _volume(x: float,y: float,z: float,w: float,h: float,tone: float,laid := false) -> void:
	var saved := frame
	frame *= Transform3D(Basis(Vector3.BACK,-PI*0.5 if laid else 0.0),Vector3(x,y,z))
	block(Vector3(0,h*0.5,-0.143),Vector3(w*0.94,h*0.958,0.214),LEAVES,0.72)
	for s: float in [-1,1]:
		block(Vector3(s*w*0.461,h*0.5,-0.127),Vector3(w*0.078,h,0.253),BINDING,tone)
	var radius := w*0.5
	for i: int in range(6):
		var a := Vector3(cos(i*PI/6.0),0,0.573*sin(i*PI/6.0))
		var b := Vector3(cos((i+1)*PI/6.0),0,0.573*sin((i+1)*PI/6.0))
		var up := Vector3.UP*h
		face(a*radius,b*radius,b*radius+up,a*radius+up,BINDING,tone)
		face(a*radius+up,b*radius+up,up,up,BINDING,tone)
		for fraction: float in [0.115,0.763,0.899]:
			var base := up*fraction
			var half_band := Vector3.UP*minf(0.011,h*0.018)
			var p := a*(radius+0.009)+base
			var q := b*(radius+0.009)+base
			face(p-half_band,q-half_band,q+half_band,p+half_band,LIP,tone)
	frame = saved

func _row(x: float,y: float,widths: Array,heights: Array,z: float) -> void:
	for i: int in range(widths.size()):
		var width: float = widths[i]
		_volume(x+width*0.5,y+0.049,z+0.033*cos(7.91*i),width,heights[i],1.0+0.42*sin(i*8.86+2.4*y))
		x += width+0.007

func _library() -> void:
	_row(-1.139,CROWN,[0.143,0.152,0.099,0.178,0.096],[0.391,0.477,0.464,0.429,0.347],0.150)
	_row(0.36,CROWN,[0.145,0.212,0.124,0.148],[0.386,0.447,0.327,0.366],0.145)
	_volume(-0.404,3.755,0.177,0.151,0.735,1.26,true)
	_volume(-0.361,3.904,0.126,0.143,0.668,1.01,true)
	_row(-1.148,SQUAD,[0.126,0.125,0.159],[1.013,0.976,0.89],0.098)
	_row(0.761,SQUAD,[0.127,0.147],[0.747,0.814],0.143)
	_row(-1.151,ARCHIVE,[0.149,0.151,0.137,0.152],[0.867,1.014,0.973,0.938],0.073)
	_volume(-0.593,1.316,0.135,0.119,0.306,1.13,true)
	_volume(-0.55,1.426,0.112,0.096,0.24,0.83,true)
	_row(-1.157,SILL,[0.130,0.152,0.118,0.119],[0.45,0.464,0.398,0.416],0.159)
	for i: int in range(3):
		_volume(-0.575+i*0.043,0.74+0.154*i,[0.186,0.138,0.216][i],0.15,0.943-0.039*i,[1.23,0.76,1.32][i],true)
		_volume(0.462-0.032*i,0.736+0.144*i,0.105+0.021*i,0.142,0.536,0.68+0.18*i,true)

func _disc(p: Vector3,r: float,h: float,kind: int,tone: float,segments := 14) -> void:
	var before := frame
	frame *= Transform3D(Basis(Vector3.RIGHT,PI*0.5),p)
	shaft(Vector3.ZERO,r,r*0.862,h*0.79,kind,tone,segments)
	shaft(Vector3.UP*h*0.79,r*0.86,r*0.53,h*0.209,kind,tone*1.16,segments)
	frame = before

func _star(p: Vector3,r: float,points: int,kind: int,tone: float) -> void:
	for i: int in range(points*2):
		var a := Vector3.UP.rotated(Vector3.BACK,i*PI/points)*r*(1.0 if i%2==0 else 0.36)
		var b := Vector3.UP.rotated(Vector3.BACK,(i+1)*PI/points)*r*(1.0 if i%2==1 else 0.36)
		face(p+a,p+b,p+Vector3.BACK*0.028,p+Vector3.BACK*0.028,kind,tone*(1.36 if i%2==0 else 0.78))

func _armorial() -> void:
	var c := Vector3(-0.027,0.630,0.054)
	var outline := [Vector2(-0.271,0.191),Vector2(-0.235,-0.052),Vector2(-0.158,-0.153),
		Vector2(0,-0.234),Vector2(0.158,-0.153),Vector2(0.235,-0.052),Vector2(0.271,0.191)]
	for i: int in range(outline.size()):
		var a: Vector2 = outline[i]
		var b: Vector2 = outline[(i+1)%outline.size()]
		var u := c+Vector3(a.x,a.y,0)
		var v := c+Vector3(b.x,b.y,0)
		face(u,v,c,c,WINE,1.36)
		rod(u,v,0.018,GILT,1.40)
	rod(c+Vector3(0,-0.173,0.019),c+Vector3(0,0.239,0.019),0.018,GILT,1.53)
	rod(c+Vector3(-0.213,0.06,0.019),c+Vector3(0.213,0.06,0.019),0.018,GILT,1.56)
	for i: int in range(3):
		var boss := Vector3(-0.305+i*0.304,0.219,0.032)
		_disc(boss,0.132,0.033,IRON,0.79)
		hoop(boss+Vector3.BACK*0.037,0.116,0.010,GOLD,0.91)
		_disc(boss+Vector3.BACK*0.032,0.107,0.049,BULLION if i==0 else IRON,1.04,18)
		_disc(boss+Vector3.BACK*0.079,0.047,0.016,GILT if i==0 else IRON,1.03,12)
	block(Vector3(0.491,0.506,0.039),Vector3(0.193,0.144,0.039),GOLD,0.94)
	_star(Vector3(0.44,0.506,0.073),0.126,6,GILT,1.49)

func _grimoire() -> void:
	var c := Vector3(-0.023,0.563,0.045)
	hoop(c,0.214,0.010,GILT,0.94)
	_star(c,0.228,8,GILT,1.31)
	for i: int in range(8):
		var direction := Vector3.UP.rotated(Vector3.BACK,TAU*i/8.0)
		var reach := 0.334 if i%2==0 else 0.211
		rod(c+direction*0.094,c+direction*reach,0.016,GILT,1.36)
		_disc(c+direction*(reach+0.037),0.019,0.009,GOLD,1.4,6)
	var p := Vector3(0.33,0.214,0.051)
	for i: int in [-1,1]:
		var end := p+Vector3(i*0.097,-0.287,0.070)
		var a := Vector3(0.052,0.018*i,0)
		face(p-a,p+a,end+a,end-a,RIBBON,1.11)
	_disc(p,0.149,0.037,SEAL,0.85)
	hoop(p+Vector3.BACK*0.048,0.117,0.023,SEAL,1.17)
	_disc(p+Vector3.BACK*0.036,0.098,0.022,SEAL,0.88)
	_star(p+Vector3.BACK*0.055,0.088,6,SEAL,1.06)

func _folio(squad: bool) -> void:
	var x := 0.043 if squad else 0.309
	var shelf := SQUAD if squad else ARCHIVE
	var cover := WINE if squad else COAL
	var lean := Basis(Vector3.RIGHT,-LEAN)
	var toe := Vector3(x,shelf+0.050+0.198*sin(LEAN),0.284)
	for side: float in [-1,1]:
		var foot := Vector3(x+side*0.393,shelf+0.05,0.317)
		block(foot+Vector3.UP*0.032,Vector3(0.079,0.068,0.044),GOLD,0.98)
		var pad := toe+lean*Vector3(side*0.393,0.707,-0.205)
		rod(Vector3(foot.x,foot.y,-0.091),pad,0.026,POST,0.77)
	frame = Transform3D(lean,toe)
	var w := 0.571
	var h := 1.009
	block(Vector3(0,0.504,-0.089),Vector3(1.096,0.972,0.141),LEAVES,1.06)
	for z: float in [-0.18,0.0]:
		block(Vector3(0,h*0.5,z),Vector3(2*w,h,0.035),cover,0.91)
	shaft(Vector3(-w,0,-0.091),0.107,0.107,h,cover,1.1,16)
	for y: float in [0.082,0.216,0.765,0.913]:
		shaft(Vector3(-w,y,-0.091),0.119,0.118,0.025,GOLD,0.85,14)
	face(Vector3(-w,0,0.019),Vector3(w,0,0.019),Vector3(w,h,0.019),Vector3(-w,h,0.019),cover,1.0)
	for s: float in [-1,1]:
		for y: float in [0.018,h-0.018]:
			var corner := Vector3(s*0.554,y,0.029)
			var u := Vector3(-0.156*s,0,0)
			var v := Vector3(0,0.144 if y<0.5 else -0.144,0)
			face(corner,corner+u,corner+v,corner+v,GOLD,1.12)
			rod(corner+u,corner+v,0.014,GOLD,1.2)
			_disc(corner+0.205*(u+v),0.022,0.018,GILT,1.3,7)
	if squad:
		_armorial()
	else:
		_grimoire()
	var hull := PackedVector3Array()
	for u: float in [-0.655,0.591]:
		for v: float in [0.046,0.954]:
			hull.append(transform*_fit(frame*Vector3(u,v,0.044)))
	targets.append(hull)
	frame = Transform3D.IDENTITY

func _candle() -> void:
	var base := Vector3(LAMP.x,ARCHIVE+0.049,LAMP.z)
	# A hollowed crown, with a lip worn down on the side of the runnels.
	shaft(base,0.128,0.111,0.018,WAX,0.72,18)
	var rim := PackedVector3Array()
	for i: int in range(18):
		var angle := TAU*i/18.0
		var ray := Vector3.BACK.rotated(Vector3.UP,angle)
		var h := 0.342+0.018*sin(3.0*angle)+0.009*cos(7.0*angle)-0.019*ray.z
		rim.append(base+ray*(0.091+0.004*sin(5.0*angle))+Vector3.UP*h)
		if i%2==0:
			var length := 0.054+0.118*(0.5+0.5*sin(i*4.315))
			var tip := rim[i]-Vector3.UP*length
			shaft(tip,0.009,0.018,length-0.004,WAX,1.05,7)
	for i: int in range(18):
		var a := rim[i]
		var b := rim[(i+1)%18]
		var low_a := Vector3(a.x,base.y,a.z)
		var low_b := Vector3(b.x,base.y,b.z)
		var well := base+Vector3.UP*0.306
		face(low_a,low_b,b,a,WAX,0.95)
		face(a,b,well,well,WAX,1.08)
	for i: int in range(3):
		var drop := Vector3(base.x+0.056*(i-1),base.y+0.011,0.367)
		var length: float = [0.116,0.184,0.144][i]
		rod(drop,drop-Vector3.BACK*0.086,0.019,WAX,0.88)
		var tip := drop-Vector3.UP*length
		shaft(tip,0.010,0.018,length,WAX,0.96,8)
		shaft(tip-Vector3.UP*0.014,0.015,0.010,0.020,WAX,1.02,8)
		shaft(tip-Vector3.UP*0.028,0.003,0.015,0.014,WAX,1.02,8)
	shaft(base+Vector3.UP*0.304,0.011,0.006,0.102,SHADOW,0.3,7)
	# The widest part sits just above the wick. Keep the base fixed in wind.
	shaft(LAMP-Vector3.UP*0.042,0.006,0.023,0.036,FIRE,1.0,9)
	shaft(LAMP-Vector3.UP*0.006,0.023,0.024,0.051,FIRE,1.0,9)
	shaft(LAMP+Vector3.UP*0.045,0.024,0.011,0.069,FIRE,1.0,9)
	shaft(LAMP+Vector3.UP*0.114,0.011,0.001,0.081,FIRE,1.0,9)

const BINDINGS := """
shader_type spatial;
render_mode unshaded,cull_disabled;
uniform float hours;
uniform float night;
uniform vec2 focus;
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
void vertex(){
	float flame=step(13.5,UV2.x)*(1.0-step(14.5,UV2.x));
	float high=smoothstep(0.0,0.174,VERTEX.y-candle.y);
	VERTEX.x+=flame*high*(0.026*sin(hours*6.3)+0.015*cos(hours*9.39));
	VERTEX.y+=flame*high*0.022*sin(hours*13.8);
	p=VERTEX;
	normal_case=NORMAL;
	to_eye=(inverse(MODEL_MATRIX)*vec4(CAMERA_POSITION_WORLD,1.0)).xyz-p;
}
void fragment(){
	float mat=UV2.x;
	float tone=UV2.y;
	float t=hours;
	float pulse=0.95+0.091*sin(t*5.83-1.0)+0.067*cos(t*9.37-2.63)+0.042*sin(t*14.2);
	vec3 n=normalize(normal_case);
	vec3 eye=normalize(to_eye);
	if(dot(n,eye)<0.0) n=-n;
	vec3 ray=candle+vec3(0.023*sin(6.3*t),0.039,0.068)-p;
	vec3 l=normalize(ray);
	float mapped=(p.y-0.116)/(0.946-0.074*p.x);
	float height=mix(p.y,mapped,smoothstep(0.24,0.91,p.y)*(1.0-smoothstep(3.18,4.27,p.y)));
	float alcove=0.38+0.63*smoothstep(-0.117,0.328,p.z);
	float light=1.0/(1.0+13.6*dot(ray,ray));
	float barrier=1.0-0.76*smoothstep(2.387,2.518,height);
	barrier*=0.14+0.86*smoothstep(1.150,1.277,height);
	float fire=pulse*light*barrier;
	float edge=1.0-abs(dot(n,eye));
	float recess=min(min(abs(height-3.573),abs(height-2.362)),min(abs(height-1.15),abs(height-0.556)));
	float timber_shadow=1.0-0.71*roll(recess,57.0)*(1.0-smoothstep(0.13,0.342,p.z));
	float diffuse=0.37+0.63*max(0.0,dot(n,l));
	vec3 gold=vec3(1.0,0.52,0.17);
	vec3 sky=mix(vec3(0.18,0.21,0.30),vec3(0.35,0.14,0.095),smoothstep(1.5,4.0,night));
	vec2 st=vec2(p.x+0.48*p.z,p.y+0.38*p.z);
	float cloud=grain(st*5.71);
	float fine=grain(st*111.0);
	float hide=grain(st*40.0+vec2(cloud,0.64));
	float lustre=0.0;
	float ash=0.89+0.165*hide+0.055*fine;
	float facing=max(0.0,dot(n,normalize(vec3(-0.69,0.4,0.64))));
	float beam=pow(max(dot(n,normalize(eye+l)),0.0),14.0);
	vec3 base=vec3(0.03,0.015,0.009);
	if(mat<1.5){
		vec2 board=mat<0.5?st:st.yx;
		float bend=grain(board*vec2(2.1,7.28));
		float fibres=grain(board*vec2(5.0,68.4)+vec2(0.0,bend*1.65+0.44*cloud));
		float annual=sin(156.1*board.y+4.0*bend+3.2*cloud);
		float rub=smoothstep(0.19,0.362,p.z)*smoothstep(0.25,0.80,cloud);
		base=vec3(0.223,0.099,0.048)*(0.58+0.43*fibres+0.075*annual+0.149*cloud);
		base+=vec3(0.063,0.042,0.016)*rub;
		lustre=0.09+0.24*rub;
	}else if(mat<4.5){
		base=mix(vec3(0.126,0.074,0.048),vec3(0.317,0.119,0.047),smoothstep(0.57,1.53,tone));
		base*=0.49+0.47*facing+0.24*cloud+0.17*hide;
		if(mat>2.5&&mat<3.5) base=vec3(0.45,0.286,0.152)*(0.72+0.21*grain(st*vec2(11.0,252.0)));
		if(mat>3.5) base=mix(base,vec3(0.431,0.233,0.098),0.61);
		lustre=0.18+0.31*cloud;
	}else if(mat<8.5){
		vec3 bronze=mix(vec3(0.411,0.212,0.079),vec3(0.94,0.563,0.202),smoothstep(0.25,0.79,cloud));
		base=bronze*(0.48+0.27*fine+0.22*hide);
		if(mat>5.5) base+=vec3(0.118,0.055,0.011);
		if(mat>7.5) base=vec3(0.254,0.199,0.157)*(0.63+0.56*cloud);
		lustre=mat<5.5?0.63:1.02;
	}else if(mat<10.5){
		vec2 margin=min(UV,1.0-UV);
		float dist=min(margin.x,margin.y);
		float border=1.0-step(0.01,abs(tone-1.0));
		float rules=border*(roll(dist-0.059,11900.0)+0.52*roll(dist-0.082,33000.0));
		float stitches=0.5+0.5*sin((UV.x+UV.y)*190.0);
		rules+=border*0.73*roll(dist-0.029,15000.0)*stitches;
		// Small blind-stamped diamonds inside the ruled edge.
		float seam=margin.x<margin.y?UV.y:UV.x;
		float diamond=abs(fract(seam*14.0)-0.5)+abs(dist-0.112)*13.0;
		float tooling=roll(diamond-0.265,94.0)*border*smoothstep(0.095,0.145,max(margin.x,margin.y));
		rules+=tooling*(mat<9.5?0.31:0.89);
		float scuff=(1.0-smoothstep(0.0,0.08,dist))*smoothstep(0.25,0.83,hide);
		float center=roll(UV.x-0.46,6.0)*roll(UV.y-0.4,4.0);
		base=mat<9.5?vec3(0.352,0.068,0.034):vec3(0.147,0.131,0.112);
		base*=0.49+0.25*cloud+0.14*hide+0.57*center;
		base+=vec3(0.323,0.159,0.059)*(0.32*scuff*border+rules*(0.34+0.37*hide));
		lustre=0.16+0.17*cloud+0.39*rules;
	}else if(mat<12.5){
		base=(mat<11.5?vec3(0.498,0.025,0.012):vec3(0.47,0.015,0.014))*(0.44+0.48*facing+0.29*cloud);
		lustre=0.45;
	}else if(mat<13.5){
		base=vec3(0.976,0.696,0.427);
		lustre=0.26;
	}
	float top=0.51+0.49*smoothstep(3.46,4.07,p.y);
	float warm=0.40+0.47*max(0.0,n.z)+0.21*facing;
	vec3 illumination=vec3(1.02,0.935,0.814)*warm+sky*0.64;
	illumination+=gold*fire*(2.6*diffuse+0.89);
	illumination+=gold*0.075*top;
	vec3 color=base*tone*illumination*ash;
	float glint=pow(max(0.0,dot(n,normalize(vec3(-0.38,0.47,1.0)))),11.0);
	color+=lustre*(vec3(0.11,0.093,0.075)*(glint+0.38*edge)+gold*(fire*beam*1.41+0.10*edge));
	color*=alcove*timber_shadow;
	color+=gold*fire*(0.066+0.089*beam);
	if(mat>12.5&&mat<13.5){
		float wax=smoothstep(-0.31,-0.069,p.y-candle.y);
		color=base*(0.27+0.44*facing+0.09*hide)*vec3(0.91,0.76,0.68)+gold*pulse*wax*(0.57+0.36*facing);
	}
	if(mat>13.5&&mat<14.5){
		float tip=smoothstep(0.019,0.196,p.y-candle.y);
		color=mix(vec3(1.74,1.13,0.57),vec3(1.32,0.31,0.036),tip)*pulse;
		color=mix(color,vec3(0.33,0.18,0.24),1.0-smoothstep(-0.043,-0.006,p.y-candle.y));
	}
	if(mat>14.5) color=vec3(0.028,0.011,0.006);
	// Contact at the raised fittings, spine, shelf lips and carved oak.
	float under_rail=roll(max(recess-0.036,0.0),52.0);
	float shadow=1.0-under_rail*(0.62-0.38*smoothstep(0.071,0.256,p.z));
	float along=1.0-0.44*smoothstep(0.811,1.211,abs(p.x+0.037));
	float foot=0.43+0.57*smoothstep(0.32,1.26,p.y);
	if(mat<4.5) color*=foot*shadow*along;
	if(mat<1.5) color*=0.71+0.23*smoothstep(-0.97,-0.03,n.y);
	if(mat>4.5&&mat<8.5){
		float key=pow(max(0.0,dot(n,normalize(vec3(-0.27,0.82,0.63)))),7.0);
		color=color*vec3(0.62,0.59,0.55)*(0.64+0.31*cloud+0.13*fine)+vec3(0.38,0.228,0.113)*key;
		color+=vec3(0.29,0.19,0.091)*roll(st.y-2.875,105.0)*glint;
	}
	if(mat>8.5&&mat<10.5){
		vec2 cover=UV-vec2(0.520,0.386);
		float shield=roll(length(cover*vec2(1.0,0.84)),11.0);
		float contact=roll(length((UV-vec2(0.782,0.792))*vec2(1.00,0.9)),32.0);
		float heel=roll(UV.y-0.811,100.0)*roll(UV.x-0.51,4.0);
		if(abs(tone-1.0)<0.02){
			color*=1.0-(mat<9.5?0.41*shield+0.61*heel:0.58*contact);
			color*=0.94-0.47*smoothstep(0.687,1.0,UV.x);
		}
		color*=0.56+0.44*smoothstep(0.0,0.164,recess);
	}
	if(mat<12.5){
		color*=1.0-0.35*smoothstep(3.62,4.14,p.y);
		color*=1.0-0.25*roll(p.x-0.78,5.0);
		color+=vec3(0.113,0.036,0.003)*fire;
	}
	// Candle skims the exposed crown of the laid volumes. Upper medal
	// bosses and worn cover corners catch small, localized glints.
	float high_spot=pow(max(0.0,dot(n,normalize(vec3(-0.34,0.58,0.78)))),9.0);
	if(mat<4.5){
		float polish=roll(p.x+0.21,5.9)*roll(height-0.925,21.0);
		float upright=roll(p.x+0.926,20.0)*roll(height-2.62,1.12);
		float stripe=roll(abs(n.y)-0.42,5.6);
		if(mat>1.5){
			color+=vec3(0.39,0.20,0.063)*polish*(0.18+0.82*stripe)*ash;
			// Preserve a contact line between stacked leather spines.
			float stacks=step(-0.568,p.x)*(1.0-smoothstep(1.123,1.2,height));
			float crown=roll(n.y-0.42,14.0)*smoothstep(0.08,0.24,p.z);
			color+=vec3(0.18,0.095,0.061)*crown*stacks*pulse;
			color*=1.0-stacks*0.73*smoothstep(0.48,0.96,abs(n.y));
			color+=vec3(0.16,0.106,0.061)*upright*pow(max(0.0,n.z),6.0)*ash;
		}else{
			color+=vec3(0.071,0.031,0.009)*roll(height-0.366,8.0)*smoothstep(0.30,0.344,p.z);
			color+=vec3(0.092,0.053,0.021)*smoothstep(0.331,0.352,p.z)*roll(height-1.20,4.56);
		}
	}
	if(mat>4.5&&mat<8.5){
		color*=1.0+0.12*smoothstep(3.91,4.23,p.y);
		float pendant=roll(p.y-4.072,85.0)*roll(p.x,43.0);
		color+=vec3(0.312,0.133,0.016)*pendant;
		if(height>2.461&&height<3.534){
			color*=1.04+0.194*smoothstep(2.86,2.94,height);
			color+=vec3(0.310,0.211,0.085)*high_spot;
			if(mat>7.5) color*=vec3(0.69,0.76,0.84);
		}
	}
	if(mat>8.5&&mat<10.5){
		float mark=abs(UV.y-0.272)-0.11;
		float shade=roll(mark,350.0)*roll(UV.x-0.154,202.0);
		color+=vec3(0.062,0.033,0.017)*shade*hide;
	}
	// Broken pools on the rounded spines and oblique shelf edge.
	float wick_line=roll(p.x-candle.x,12.0);
	if(mat<4.5){
		float reflection=roll(height-1.234,290.0)*smoothstep(0.29,0.35,p.z);
		float bindings=roll(height-1.71,5.8)*pow(max(n.z,0.0),3.0);
		color+=vec3(0.41,0.176,0.047)*pulse*wick_line*(reflection+bindings*0.86)*ash;
	}
	float interest=height>2.426?focus.x:focus.y;
	if((mat>8.5&&mat<12.5)||(mat>4.5&&mat<8.5&&height>1.23&&height<3.556)){
		color=color*(1.0+0.41*interest)+gold*interest*0.114;
	}
	ALBEDO=color*(0.52+0.48*smoothstep(0.014,0.22,p.y));
}
"""
