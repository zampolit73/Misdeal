extends "res://scripts/qa/table_3d_stonework.gd"
## Act I. The west aumbry and the east chapel flank two open lancets.
## World-space lighting and draughts share the exterior's clock.
enum { ASHLAR, TILE, CUT, OAK, BRASS, VOLUME, LEAF, TAPER, FLAME, LIGHT, SILK, GLASS, JOURNAL, ARCHIVE, GARNET, SAND, INK }
const BAY := 6.18
const REAR := -5.96
const DECK := 2.43
const COVER := Vector2(0.87,1.02)
# Slight batter keeps the columns upright in the high-angle table camera.
const ROOM := Transform3D(Vector3.RIGHT,Vector3(0,1,-0.20),Vector3.BACK,Vector3(0,0,0.48))
var hits: Array[PackedVector3Array] = []

func build() -> void:
	name = "Scriptorium"
	begin()
	frame = ROOM
	block(Vector3(0,3,REAR-0.26),Vector3(10.39,6.5,0.48),ASHLAR,0.68)
	block(Vector3(0,-0.14,-0.4),Vector3(20,0.28,15),TILE)
	for side: float in [-1,1]:
		frame = ROOM
		block(Vector3(side*8.50,3,REAR-0.26),Vector3(2.64,6.5,0.48),ASHLAR)
		block(Vector3(side*8.97,3,-1.92),Vector3(0.48,6.5,8.5),ASHLAR)
		_bay(side)
		_pennant(side)
		frame = ROOM*Transform3D(Basis(Vector3.UP,-side*0.69),Vector3(side*7.77,0,-4.57))
		block(Vector3(0,2.71,-0.4),Vector3(2.26,5.44,0.38),ASHLAR,0.8)
		if side<0:
			_cabinet()
		else:
			_chapel()
		_column(-side*0.854,0.13,3.59,0.11)
		_column(side*0.86,0.13,3.59,0.16)
	seal(ROOM_SHADER)
	var pane := (load("res://assets/story/a1v2/approved_vitrazh_memory.png") as Texture2D).get_image()
	pane.generate_mipmaps()
	finish.set_shader_parameter("history",ImageTexture.create_from_image(pane))
	finish.set_shader_parameter("squad",load("res://assets/pixel/ui/table_navigation_v5/squad_journal.png"))
	finish.set_shader_parameter("archive",load("res://assets/pixel/ui/table_navigation_v5/archive_grimoire.png"))

func light(t: float,phase: int,focus: Vector3,found: Color) -> void:
	finish.set_shader_parameter("hours",t)
	finish.set_shader_parameter("night",float(phase))
	finish.set_shader_parameter("hovered",focus)
	finish.set_shader_parameter("restored",found.a)

func _column(x: float,z: float,h: float,r: float) -> void:
	var p := Vector3(x,0,z)
	shaft(p,r*1.08,r,h,CUT,0.85,16)
	for step: Vector4 in [Vector4(0,1.48,1.48,0.23),Vector4(0.23,1.48,1.17,0.076),
			Vector4(0.31,1.21,1.12,0.049),Vector4(0.39,1.10,1.18,0.038),
			Vector4(1.14,1.25,1.05,0.11),Vector4(1.27,1.16,1.16,0.047),
			Vector4(h-0.34,1.08,1.20,0.062),Vector4(h-0.27,1.22,1.02,0.05),
			Vector4(h-0.21,1.05,1.50,0.16),Vector4(h-0.052,1.55,1.55,0.091)]:
		shaft(p+Vector3.UP*step.x,r*step.y,r*step.z,step.w,CUT,1.25,12)
	for i: int in range(7):
		var v := Vector3.BACK.rotated(Vector3.UP,(i-3)*0.48)
		shaft(p+v*r*1.10+Vector3.UP*(h-0.225),r*0.09,r*0.34,0.16,CUT,1.45,5)

func _curve(x: float,h: float,w: float,rise: float,u: float,z: float) -> Vector3:
	return Vector3(x+w*(1-u*u),h+rise*(1.32*u-0.32*u*u),z)

func _arch(x: float,z: float,h: float,w: float,rise: float,r: float,kind: int) -> void:
	# Recessed voussoirs, chamfered reveal and outer hood mould.
	var profile := [Vector3(0,-0.23,0),Vector3(0,0,0.49),Vector3(0.21,0.11,1.72),
		Vector3(0.49,0.11,0.94),Vector3(0.57,0.04,0.34),Vector3(0.66,0.26,1.70),
		Vector3(0.86,0.26,1.02),Vector3(1.0,0.03,0.76),Vector3(1,-0.28,0.56)]
	for s: float in [-1,1]:
		for i: int in range(16):
			var u := i/16.0
			var v := (i+1)/16.0
			var tone := 0.92+0.12*sin(i*4.73+s)
			var path := func(k: Vector3,t: float) -> Vector3:
				return _curve(x,h,s*(w+k.x*r),rise+1.3*k.x*r,t,z+r*k.y)
			for j: int in range(1,profile.size()):
				var a: Vector3 = profile[j-1]
				var b: Vector3 = profile[j]
				face(path.call(a,u),path.call(a,v),path.call(b,v),path.call(b,u),kind,tone*b.z)
			var top_a := _curve(x,h,s*w,rise,u,z-0.22)
			var top_b := _curve(x,h,s*w,rise,v,z-0.22)
			face(top_a,top_b,Vector3(top_b.x,6.7,top_b.z),Vector3(top_a.x,6.7,top_a.z),ASHLAR,0.76)
	var peak := Vector3(x,h+rise+0.21*r,z+0.25*r)
	for side: float in [-1,1]:
		face(peak,peak+Vector3(side*r*0.35,0.87*r,0),peak+Vector3(0,1.26*r,r*0.12),peak+Vector3(0,0.34*r,r*0.23),kind,1.14+side*0.27)

func _bay(s: float) -> void:
	var x := BAY*s
	for side: float in [-1,1]:
		_column(x+side*1.22,REAR+0.06,3.55,0.214)
		_column(x+side*1.52,REAR+0.18,3.85,0.124)
	_arch(x,REAR+0.10,3.55,1.035,0.76,0.59,CUT)
	# Five open quatrefoils cut through the parapet.
	for i: int in range(-2,3):
		var middle := Vector3(x+0.585*i,0.71,REAR+0.25)
		for j: int in range(40):
			var edges := PackedVector3Array()
			for step: int in [j,j+1]:
				var a := TAU*step/40
				var ray := Vector3(cos(a),sin(a),0)
				var radius := 0.178+0.052*cos(4.0*a)
				var extent := 0.293/maxf(absf(ray.x),absf(ray.y))
				edges.append(middle+ray*extent)
				edges.append(middle+ray*(radius+0.028))
				edges.append(middle+ray*radius+Vector3.FORWARD*0.033)
				edges.append(middle+ray*radius+Vector3.FORWARD*0.24)
			for k: int in range(3):
				face(edges[k],edges[k+1],edges[k+5],edges[k+4],CUT,[0.84,1.34,0.40][k])
	for section: Vector3 in [Vector3(0.197,0.45,0.41),Vector3(0.371,0.09,0.55),Vector3(1.062,0.135,0.62),Vector3(1.167,0.081,0.71)]:
		block(Vector3(x,section.x,REAR+0.07),Vector3(3.12,section.y,section.z),CUT,1.12)
	_lantern(Vector3(x-s*0.46,1.211,REAR+0.13))

func _lantern(p: Vector3) -> void:
	shaft(p,0.18,0.172,0.065,BRASS,0.66,8)
	shaft(p+Vector3.UP*0.07,0.134,0.134,0.334,LIGHT,1.0,8)
	for i: int in range(6):
		var v := Vector3.RIGHT.rotated(Vector3.UP,TAU*i/6)
		shaft(p+v*0.151,0.021,0.016,0.45,BRASS,0.46,6)
	shaft(p+Vector3.UP*0.40,0.19,0.19,0.036,BRASS,0.70,8)
	shaft(p+Vector3.UP*0.434,0.18,0.052,0.124,BRASS,0.49,8)
	hoop(p+Vector3.UP*0.62,0.081,0.016,BRASS,0.74)

func _pennant(s: float) -> void:
	var center := Vector3(4.01*s,3.8,REAR+0.29)
	rod(center-Vector3.RIGHT*0.55,center+Vector3.RIGHT*0.55,0.037,BRASS)
	var grid := PackedVector3Array()
	var coords := PackedVector2Array()
	for i: int in range(41):
		for j: int in range(17):
			var u := i/40.0
			var v := j/16.0
			var tear := 0.375*absf(2*u-1)+0.072*sin(6.0*PI*u)+0.09*sin(99*u+s)
			if i in [12,13,33]: tear += 0.21
			var p := center+Vector3((u-0.5)*0.84,-2.01*v-tear*pow(v,4.0),0.032*sin(27*u)+0.015*cos(43*u))
			grid.append(p)
			coords.append(Vector2(u,v))
			if i>0 and j>0:
				var k := grid.size()-1
				face(grid[k-18],grid[k-17],grid[k],grid[k-1],SILK,s,
					PackedVector2Array([coords[k-18],coords[k-17],coords[k],coords[k-1]]))

func _hit(x: float,y: float,z: float,w: float,h: float) -> void:
	var corners := PackedVector3Array()
	for a: float in [-1,1]:
		for b: float in [-1,1]:
			corners.append(frame*Vector3(x+a*w*0.5,y+b*h*0.5,z))
	hits.append(corners)

func _candle(x: float,y: float,z: float,h: float) -> void:
	var foot := Vector3(x,y,z)
	shaft(foot,0.063,0.054,h,TAPER)
	for i: int in range(4):
		shaft(foot+Vector3.BACK.rotated(Vector3.UP,i*1.24)*0.051+Vector3.UP*h*0.52,0.009,0.018,h*0.49,TAPER,0.72,5)
	var wick := foot+Vector3.UP*h
	shaft(wick,0.039,0.002,0.157,FLAME,1,7)
	shaft(wick,0.055,0.042,0.062,FLAME,1.3,8)

func _chapel() -> void:
	block(Vector3(0,0.65,0.01),Vector3(1.88,1.35,0.54),ASHLAR)
	for y: float in [0.17,1.19,1.29]:
		block(Vector3(0,y,0.1),Vector3(1.88,0.098,0.65),CUT,1.28)
	_arch(0,0.03,3.41,0.681,0.86,0.196,CUT)
	for side: float in [-1,1]:
		shaft(Vector3(side*0.71,1.33,0.09),0.061,0.055,2.13,BRASS,0.72)
		_candle(side*0.616,1.34,0.32,0.26)
		_candle(side*0.483,1.34,0.29,0.156)
	var start := Vector3(0,1.322,-0.064)
	var left := start-Vector3.RIGHT*0.688
	var right := start+Vector3.RIGHT*0.688
	for i: int in range(17):
		var u := i/16.0
		var a := _curve(0,3.41,-0.688,0.86,u,start.z)
		var b := _curve(0,3.41,0.688,0.86,u,start.z)
		if i == 16:
			face(left,right,a,a,GLASS)
		else:
			face(left,right,b,a,GLASS)
		left = a
		right = b
	_hit(0,2.785,0.0,1.40,2.90)

func _cabinet() -> void:
	_arch(0,0.10,4.02,0.754,0.97,0.183,CUT)
	block(Vector3(0,2.27,-0.143),Vector3(1.66,4.54,0.082),OAK,0.32)
	for y: float in [0.135,0.585,1.207,DECK,3.63]:
		block(Vector3(0,y,0.075),Vector3(1.66,0.086,0.49),OAK,1.27)
		block(Vector3(0,y+0.018,0.327),Vector3(1.66,0.014,0.028),BRASS,0.94)
		block(Vector3(0,y-0.053,0.287),Vector3(1.63,0.028,0.057),OAK,0.84)
	for side: float in [-1,1]:
		block(Vector3(0.79*side,2.12,0.068),Vector3(0.081,4.13,0.42),OAK,1.22)
		block(Vector3(0.37*side,0.36,0.21),Vector3(0.721,0.36,0.133),OAK)
		hoop(Vector3(0.195*side,0.365,0.319),0.047,0.013,BRASS)
		for n: int in range(8):
			var u := n/7.0
			rod(Vector3(0,4.06,0.22),Vector3(side*(0.12+0.57*u),4.65-0.53*u*u,0.16),0.012,BRASS,0.85)
	hoop(Vector3(0,4.319,0.19),0.142,0.017,BRASS)
	for side: float in [-1,1]:
		hoop(Vector3(0.285*side,4.20,0.21),0.106,0.015,BRASS,0.89)
	# The cloth is caught up beside the cabinet, clear of the two bindings.
	var cloth := PackedVector3Array()
	for i: int in range(19):
		var u := i/18.0
		for j: int in range(17):
			var v := j/16.0
			cloth.append(Vector3(-1.23+u*(0.79-0.434*v),5.42-3.06*v+0.63*u*v,0.46+0.052*sin(u*26)))
			if i>0 and j>0:
				var k := cloth.size()-1
				face(cloth[k-18],cloth[k-17],cloth[k],cloth[k-1],SILK,2.0,PackedVector2Array(
					[Vector2(u-1.0/18,v-0.0625),Vector2(u-1.0/18,v),Vector2(u,v),Vector2(u,v-0.0625)]))

	# Folios and little bundles of letters occupy the darker recesses.
	for i: int in range(12):
		var x := -0.682+i*0.124
		var h := 0.29+0.141*(1+sin(33.2*i))
		_spine(x,3.68,h,i)
		if i<2 or i>9: _spine(x,DECK+0.045,h*1.65,i+3)
		if i<4: _spine(x,1.25,h*1.49,i+7)
	_tome(0.014,DECK+0.046,JOURNAL)
	_tome(0.23,1.25,ARCHIVE)
	_candle(-0.48,1.25,0.282,0.33)
	_hourglass(Vector3(-0.471,0.64,0.118))
	for i: int in range(3):
		var p := Vector3(0.201,0.67+0.095*i,0.123+0.025*sin(4.3*i))
		block(p,Vector3(0.73-0.08*i,0.079,0.285),LEAF,0.57)
		block(p+Vector3(0.076,0,0),Vector3(0.049,0.089,0.295),VOLUME,0.8)
		shaft(p+Vector3(0.076,-0.038,0.143),0.044,0.04,0.078,GARNET,0.95,8)

func _hourglass(p: Vector3) -> void:
	shaft(p,0.155,0.151,0.045,BRASS)
	shaft(p+Vector3.UP*0.447,0.15,0.154,0.044,BRASS)
	for s: float in [-1,1]:
		shaft(p+Vector3.RIGHT*s*0.131,0.019,0.017,0.46,BRASS)
	shaft(p+Vector3.UP*0.046,0.116,0.017,0.192,SAND,0.95,10)
	shaft(p+Vector3.UP*0.238,0.017,0.116,0.205,SAND,0.72,10)

func _spine(x: float,y: float,h: float,i: int) -> void:
	var z := 0.051+0.023*sin(14*i)
	block(Vector3(x,y+h/2,z),Vector3(0.114,h,0.238),VOLUME,0.48+0.28*cos(i*2.5))
	for v: float in [0.16,0.75,0.84]:
		block(Vector3(x,y+h*v,z+0.12),Vector3(0.115,0.019,0.014),BRASS,0.46)

func _tome(x: float,y: float,kind: int) -> void:
	var previous := frame
	frame *= Transform3D(Basis(Vector3.RIGHT,-0.202),Vector3(x,y+0.025,0.257))
	var w := COVER.x/2
	var h := COVER.y
	block(Vector3(0,h/2,-0.091),Vector3(w*1.91,h*0.97,0.134),LEAF)
	for z: float in [0,-0.18]:
		block(Vector3(0,h/2,z),Vector3(w*2,h,0.039),VOLUME)
	shaft(Vector3(-w,0,-0.085),0.098,0.098,h,VOLUME,1.16)
	for yy: float in [0.08,0.184,0.79,0.94]:
		shaft(Vector3(-w,yy,-0.085),0.108,0.108,0.031,BRASS)
	# Correct for perspective in the two existing, obliquely painted covers.
	var uvs := PackedVector2Array([Vector2(0.642,0.674),Vector2(0.919,0.601),Vector2(0.68,0.03),Vector2(0.34,0.13)])
	if kind == ARCHIVE:
		uvs = PackedVector2Array([Vector2(0.087,0.625),Vector2(0.49,0.73),Vector2(0.607,0.089),Vector2(0.218,0.013)])
	face(Vector3(-w,0,0.026),Vector3(w,0,0.026),Vector3(w,h,0.026),Vector3(-w,h,0.026),kind,1.0,uvs)
	for xx: float in [-w,w]:
		rod(Vector3(xx,0,0.03),Vector3(xx,h,0.03),0.014,BRASS,1.27)
		for yy: float in [0.055,h-0.055]:
			block(Vector3(xx*0.87,yy,0.052),Vector3(0.072,0.082,0.024),BRASS,1.36)
	if kind == JOURNAL:
		block(Vector3(0.292,0.31,0.063),Vector3(0.312,0.107,0.066),VOLUME)
		hoop(Vector3(0.184,0.31,0.114),0.049,0.019,BRASS,1.52)
	else:
		hoop(Vector3(0.035,0.344,0.049),0.15,0.023,GARNET,1.21)
	_hit(-0.029,0.52,0.04,1.073,1.09)
	frame = previous

const ROOM_SHADER := """
shader_type spatial;
render_mode unshaded,cull_disabled;
uniform sampler2D history : source_color,filter_linear_mipmap,repeat_disable;
uniform sampler2D squad : source_color,filter_linear,repeat_disable;
uniform sampler2D archive : source_color,filter_linear,repeat_disable;
uniform float hours;
uniform float night;
uniform vec3 hovered;
uniform float restored;
varying vec3 p;
varying vec3 n;
float hash(vec2 s){
	vec3 v=fract(s.xyx*vec3(0.1031,0.1030,0.0973));
	v+=dot(v,v.yzx+33.33);
	return fract((v.x+v.y)*v.z);
}
float grain(vec2 s){
	vec2 k=floor(s);
	vec2 f=fract(s);
	f=f*f*(3.0-2.0*f);
	return mix(mix(hash(k),hash(k+vec2(1,0)),f.x),mix(hash(k+vec2(0,1)),hash(k+vec2(1)),f.x),f.y);
}
float pool(vec3 d){return exp(-dot(d,d));}
float line(float x,float w){return 1.0-smoothstep(w,w+0.011,abs(x));}
void vertex(){
	if(abs(UV2.x-10.0)<0.2){
		float wind=0.45+night*0.28+step(3.9,night)*0.70;
		float t=hours*(1.25+night*0.44)+UV2.y;
		float edge=UV.y*UV.y;
		float curl=sin(t-UV.y*5.0+UV.x*3.0);
		VERTEX.z+=edge*wind*(0.108*curl+0.047*sin(2.3*t+UV.x*8.1));
		VERTEX.x+=edge*wind*(0.059*sin(t*0.93-UV.y*3.9)+0.012*curl);
		VERTEX.y+=edge*wind*0.043*curl;
	}
	if(abs(UV2.x-8.0)<0.1){
		VERTEX.x+=0.014*sin(hours*8.1+VERTEX.x*17.0)*(1.0-UV.y);
	}
	p=vec3(VERTEX.xy,VERTEX.z+0.20*VERTEX.y-0.48);
	n=NORMAL;
}
void fragment(){
	float mat=UV2.x;
	float value=UV2.y;
	vec3 q=vec3(abs(p.x),p.yz);
	float t=hours;
	float flicker=0.95+0.091*sin(t*5.83+sign(p.x))+0.067*cos(t*9.37+sign(p.x)*2.63)+0.042*sin(t*14.2);
	float lamp=pool((q-vec3(5.72,1.43,-5.80))*vec3(1.61,1.69,1.14));
	float taper=pool((p-vec3(-8.00,1.63,-4.03))*vec3(1.61,1.50,1.51))
		+pool((p-vec3(7.58,1.61,-4.39))*vec3(1.19,1.50,1.20));
	float glow=(lamp+taper)*flicker;
	float moon=pool((q-vec3(6.14,2.32,-6.0))*vec3(0.63,0.36,1.12));
	float crisis=smoothstep(1.4,4.2,night);
	vec3 amber=vec3(0.34,0.145,0.034);
	vec3 blue=mix(vec3(0.048,0.088,0.154),vec3(0.20,0.040,0.023),crisis);
	vec3 normal=normalize(n);
	vec2 st=abs(n.x)>0.70?p.zy:p.xy;
	if(abs(n.y)>0.85||abs(mat-1.0)<0.25) st=p.xz;
	float fine=hash(floor((st+0.14*p.zy)*95.0));
	float mineral=grain(st*4.2);
	float chip=grain(st*23.4);
	float grit=0.69+0.26*mineral+0.21*chip+0.13*fine;
	vec3 col=vec3(0.0);
	if(mat<2.5){
		bool floor_tile=mat>0.5&&mat<1.5;
		vec2 grid=st/(floor_tile?vec2(1.31,1.03):vec2(1.02,0.421));
		grid+=vec2(chip,mineral)*0.022;
		grid.x+=0.50*mod(floor(grid.y),2.0)+hash(vec2(1,floor(grid.y)))*0.15;
		float stone=hash(floor(grid));
		vec2 joints=min(fract(grid),1.0-fract(grid));
		float d=min(joints.x,joints.y*(floor_tile?0.84:0.45));
		float nick=smoothstep(0.64,0.91,chip)*smoothstep(0.41,0.72,mineral);
		float crack=1.0-smoothstep(0.015,0.032,abs(grain(st*7.5)-0.53));
		d-=0.024*nick+0.007*(fine-0.5);
		float bevel=smoothstep(0.001,0.023,d);
		float upper=step(0.5,fract(grid.y));
		float rim=smoothstep(0.009,0.018,d)*(1.0-smoothstep(0.020,0.038,d));
		float age=grit*(0.79+0.28*stone)*(1.0-0.38*nick-0.18*crack*step(mineral,0.41));
		if(mat>1.5){
			age=grit*(0.95+0.11*stone)*(1.0-0.39*nick-0.24*crack*step(mineral,0.47));
			bevel=0.84+0.16*bevel;
		}
		float lit=0.57+0.50*abs(dot(normal,normalize(vec3(-0.79*sign(p.x),0.41,0.43))));
		vec3 stone_color=vec3(0.129,0.121,0.157)*lit+blue*moon*0.64+amber*glow*1.07;
		if(mat>1.5) stone_color+=vec3(0.065,0.048,0.029)*pow(lit,4.0);
		if(floor_tile){
			vec2 ray=vec2(q.x-6.23+(p.z+5.8)*0.35,p.z+4.27);
			float path=exp(-0.29*ray.y*ray.y-1.39*ray.x*ray.x);
			float worn=grain(st*vec2(5.6,19.0));
			float scuff=0.65+0.23*worn+0.28*mineral;
			stone_color=vec3(0.070,0.080,0.132)+blue*(0.36+path*1.68)*scuff;
			stone_color+=vec3(0.16,0.083,0.036)*pool(vec3((q.x-7.1)*1.25,0.0,(q.z+3.71)*1.52))*flicker*scuff;
			// Distorted reflection follows the colours and state of the actual mosaic.
			vec2 pane=vec2((p.x-6.84+0.54*(p.z+3.9))*0.70,(p.z+3.86)*0.34);
			vec3 glass=texture(history,vec2(0.5+pane.x,pane.y)+vec2(chip,worn)*0.052).rgb;
			float pool_glass=pool(vec3(2.03*pane.x,1.73*(pane.y-0.42),0.0));
			stone_color+=glass*pool_glass*(0.58+restored*0.18+hovered.z*0.24)*scuff;
			stone_color*=smoothstep(4.04,5.27,length(p.xz))*(0.54+0.46*smoothstep(-5.72,-5.08,p.z));
		}
		col=value*stone_color*age*(0.35+0.65*bevel);
		col+=vec3(0.084,0.073,0.065)*rim*(0.26+0.56*upper)*age;
	}else if(mat<7.5){
		float timber=grain(st*vec2(55.0,3.5)+mineral*1.15);
		float polish=0.42+0.38*abs(normal.z)+0.37*abs(normal.y);
		float warmth=0.89+0.63*glow;
		if(mat<3.5) col=vec3(0.185,0.075,0.032)*(0.38+timber*0.96+0.34*fine);
		else if(mat<4.5) col=vec3(0.51,0.27,0.093)*(0.59+0.78*pow(abs(normal.y),3.0)+0.44*chip);
		else if(mat<5.5) col=vec3(0.31,0.092,0.043)*(0.63+0.47*timber);
		else if(mat<6.5) col=vec3(0.55,0.337,0.159)*(0.82+0.18*sin(424.0*p.y));
		else col=vec3(0.81,0.39,0.109);
		col=(col*warmth*grit*value*polish+amber*glow*0.19);
	}else if(mat<9.5){
		col=vec3(1.0,0.47,0.064)*value*1.12*flicker;
		if(mat>8.5){
			float core=pool((q-vec3(5.72,1.437,-5.67))*vec3(11.6,7.9,3.78));
			col=vec3(0.25,0.096,0.024)+vec3(1.78,1.11,0.50)*core*flicker;
		}
	}else if(mat<10.5){
		vec2 k=vec2(UV.x-0.5,(UV.y-0.315)*2.78);
		float ring=line(length(k)-0.225,0.017);
		float rays=max(line(k.x,0.016),line(k.y,0.017))*step(abs(k.x),0.40);
		rays=max(rays,line(abs(k.x)-0.052,0.009)*step(abs(sin(k.y*24.0)),0.41)*step(0.24,k.y));
		float stitch=line(abs(k.x)-0.447,0.009);
		float ink=max(max(ring,rays),max(stitch,line(abs(k.x)+abs(k.y)-0.080,0.014)));
		float fold=0.77+0.14*sin(27.0*UV.x)+0.075*cos(43.0*UV.x);
		float worn=0.68+0.32*chip+0.12*fine;
		if(value>1.5) ink=0.0;
		col=mix(vec3(0.305,0.028,0.038),vec3(0.73,0.394,0.139),ink*worn)*fold;
		col*=worn*(0.93-0.32*UV.y+0.045*night);
	}else if(mat<11.5){
		float u=dot(p.xz-vec2(7.811,-4.619),vec2(0.771,0.637))/1.376;
		vec2 uv=vec2(0.5+u,(4.27-p.y)/2.95);
		col=texture(history,uv).rgb;
		col*=vec3(0.89,0.80,0.80)*(0.81+0.35*restored+0.37*hovered.z);
		col+=amber*taper*0.22*flicker;
	}else if(mat<13.5){
		col=mat<12.5?texture(squad,UV).rgb:texture(archive,UV).rgb;
		col=col*(0.92+0.24*glow+0.50*(mat<12.5?hovered.x:hovered.y))+amber*0.038;
	}else if(mat<14.5){
		col=vec3(0.72,0.043,0.027)*grit*value;
	}else{
		col=vec3(0.70,0.44,0.21)*value*grit*(0.61+0.46*abs(normal.y));
	}
	// Warm grazing light catches the nearest stone edges and shelf.
	vec3 candle=(p-vec3(-8.00,1.65,-4.06))*vec3(2.2,2.3,1.85);
	vec3 east=(p-vec3(7.81,1.63,-4.57))*vec3(1.28,2.59,1.52);
	col+=vec3(0.205,0.077,0.014)*flicker*(pool(candle)+pool(east));
	// Candle spill falls across the sill. Recesses under the mouldings stay dark.
	float sill=pool((p-vec3(7.77,1.40,-4.31))*vec3(1.38,3.15,1.57));
	float shelf=pool((p-vec3(-7.65,1.14,-4.18))*vec3(1.14,1.43,1.25));
	col+=flicker*vec3(0.19,0.077,0.016)*(sill+0.48*shelf);
	if(mat<2.5){
		float edge=smoothstep(0.0,0.32,min(abs(p.y-1.04),abs(p.y-3.50)));
		float carving=pool((q-vec3(6.18,2.52,-5.85))*vec3(0.51,0.26,1.46));
		col*=1.0-0.43*(1.0-edge)*carving;
		col*=1.0-0.43*smoothstep(3.96,5.54,p.y);
		if(mat<0.5) col*=0.66+0.34*smoothstep(0.0,0.63,p.y);
	}
	ALBEDO=col;
}
"""
