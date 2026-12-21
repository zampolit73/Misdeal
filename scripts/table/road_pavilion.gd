extends Node3D
## One pavilion for the four stops. The camera may lean but the frame stays put.
const Jig := preload("res://scripts/table/road_workshop.gd")
const OUTLINE := [Vector2(0,170),Vector2(96,135),Vector2(151,139),Vector2(191,155),
	Vector2(219,159),Vector2(259,151),Vector2(282,128),Vector2(309,127),
	Vector2(351,145),Vector2(385,148),Vector2(430,130),Vector2(440,126),
	Vector2(476,140),Vector2(507,140),Vector2(547,115),Vector2(579,126),
	Vector2(614,116),Vector2(640,103)]
const SKIRT := [Vector2(-22,233),Vector2(4,221),Vector2(52,181),Vector2(97,130),
	Vector2(147,85),Vector2(184,77),Vector2(216,73),Vector2(308,87),
	Vector2(436,102),Vector2(535,118),Vector2(562,78),Vector2(590,34),Vector2(608,0)]
const ARCH := [145.0,244.0,352.0,435.0,546.0,640.0,739.0,845.0,982.0,1094.0]
var finish := ShaderMaterial.new()
var rotor: MeshInstance3D
var lamp: MeshInstance3D
var harvest: Node3D
var _j := Jig.new()
var _motion := Vector4.ZERO
var _speed := Vector4.ZERO
var _train := Vector2.ZERO
var _train_speed := Vector2.ZERO
var _debt := 0.0
var _rng := RandomNumberGenerator.new()


func build(pose: Transform3D, silk: Texture2D) -> void:
	transform = pose
	_rng.seed = 712045
	finish.shader = Shader.new()
	finish.shader.code = """
shader_type spatial;
render_mode cull_disabled, unshaded;
uniform sampler2D silk : source_color, filter_linear, repeat_disable;
uniform sampler2D boards : source_color, filter_linear_mipmap, repeat_enable;
uniform vec4 sway;
uniform vec2 train;
uniform float hours;
uniform vec3 weather = vec3(1.0);
uniform float dusk;
uniform float sunlight = 1.0;
varying vec3 local;
varying float ridge;
varying float edge_distance;
void vertex(){
	float kind=UV2.x;
	float flex=UV2.y;
	float x=UV.x*1280.0;
	float wave=sin(x*0.021+hours*1.86);
	ridge=0.0;
	edge_distance=0.0;
	if(kind==1.0 || kind==7.0){
		// Use the same travelling wave at the valance and at the tassel roots.
		float pin=kind==1.0?flex:1.0;
		float breath=sin(0.009*x-hours*1.37);
		VERTEX.y+=pin*(2.0*wave+1.35*sway.x+0.7*breath);
		VERTEX.x+=pin*(2.1*sway.x+0.6*breath);
		VERTEX.z+=pin*(3.6*wave+4.5*sway.x);
		if(kind==7.0){
			float swing=5.4*sway.w+1.7*sin(0.14*x+hours*2.7);
			VERTEX.x+=flex*swing;
			VERTEX.y+=flex*swing*swing/58.0;
		}
	}else if(kind==2.0){
		float right=step(0.5,UV.x);
		float drop=smoothstep(204.0,550.0,UV.y*720.0);
		float shoulder=mix(sway.y,sway.z,right);
		float hem=mix(train.x,train.y,right);
		float wind=mix(shoulder,hem,drop);
		float phase=COLOR.r*19.1+right*0.64+0.92*drop;
		float curl=sin(phase+0.47*wind+0.25*sin(phase*0.53+hours*1.6));
		float billow=sin(8.0*drop-2.15*hours+right*1.6);
		float lift=flex*(10.4*wind+2.6*billow);
		VERTEX.x+=lift+flex*1.8*curl;
		VERTEX.y+=flex*(0.021*lift*lift+1.5*billow);
		VERTEX.z+=flex*(6.5*wind+4.1*billow+2.8*curl);
		ridge=sin(phase)+0.17*flex*curl;
		edge_distance=(1.0-COLOR.r)*(97.0+39.0*drop);
	}else if(kind==4.0){
		VERTEX.x+=flex*(sway.x*4.2+2.7*sin(x*0.036+hours*2.5+0.03*VERTEX.z));
	}
	local=VERTEX;
}
float fleck(vec2 p){
	vec3 q=fract(vec3(p.xyx)*vec3(0.103,0.107,0.113));
	q+=dot(q,q.yzx+33.33);
	return fract((q.x+q.y)*q.z);
}
void fragment(){
	vec2 p=UV*vec2(1280.0,720.0);
	float k=UV2.x;
	vec3 c=COLOR.rgb;
	float dust=fleck(floor(p*1.2));
	if(k>0.5 && k<2.5){
		vec3 dye=texture(silk,UV).rgb;
		if(k>1.5){
			// The source narrows to just 52 cloth pixels under the tie.
			// Remap the full return to a continuous strip inside the left
			// wing. Blend colours above it, never UVs across the painted sky.
			float x=min(p.x,1280.0-p.x);
			float spread=smoothstep(190.0,513.0,p.y);
			float s=clamp((x+22.0)/(97.0+38.0*spread),0.0,1.0);
			float sy=clamp(220.0+0.856*(p.y-202.0),222.0,539.0);
			float sx=mix(23.0*(1.0-smoothstep(226.0,357.0,sy))+1.5,
				76.0+0.133*(sy-222.0),s);
			vec3 pleat=texture(silk,vec2(sx,sy)/vec2(1280.0,720.0)).rgb;
			// The cords cover the transition into the gathered strip.
			vec3 shoulder=texture(silk,vec2(9.0+46.0*s,65.0+0.43*p.y)/vec2(1280.0,720.0)).rgb;
			dye=mix(dye,shoulder,smoothstep(79.0,111.0,p.y));
			dye=mix(dye,pleat,smoothstep(162.0,182.0,p.y));
		}
		// Clip the last sky pixels at the hand-traced embroidered scallops.
		if(k<1.5 && dye.b>dye.r*0.94 && dye.g>0.18) discard;
		vec3 n=normalize(cross(dFdx(local),dFdy(local)));
		n*=sign(n.z);
		float pile=pow(1.0-clamp(abs(n.z),0.0,1.0),0.82);
		float sheen=max(0.0,dot(n,normalize(vec3(0.94,0.30,0.29))));
		float stitch=smoothstep(0.21,0.66,dye.g);
		vec3 velvet=mix(dye,vec3(dot(dye,vec3(0.26,0.63,0.11))),0.21);
		c=velvet*(0.70+0.17*sheen+0.12*dust);
		c+=vec3(0.123,0.068,0.049)*(0.3+0.7*sheen)*pile;
		c+=vec3(0.17,0.112,0.044)*stitch*(0.29+0.71*sheen);
		// The low sun reaches the inside through the thin folds. The
		// embroidered hem, overlapping cloth and the leather tie stay dense.
		float day=1.0-smoothstep(0.67,1.0,dusk);
		float direct=sunlight*day*(0.58+0.42*smoothstep(580.0,1080.0,p.x));
		float thin=(1.0-stitch)*(0.62+0.38*dust)*smoothstep(0.035,0.39,dye.r);
		vec3 transmitted=mix(vec3(0.39,0.091,0.026),vec3(0.48,0.053,0.013),dusk);
		float swing=0.026*sway.y+0.008*sin(2.8*hours);
		vec2 lamp_gap=(p-vec2(141.0+115.0*swing,208.0))/vec2(109.0,132.0);
		float wick=0.94+0.036*sin(6.8*hours)+0.024*cos(14.7*hours);
		float bounce=exp(-dot(lamp_gap,lamp_gap))*wick*(0.65+0.6*dusk);
		c+=vec3(0.19,0.079,0.022)*bounce*(0.23+0.77*sheen);
		if(k>1.5){
			float tie_shade=1.0-0.43*exp(-0.0021*(p.y-198.0)*(p.y-198.0));
			float facing=dot(n,normalize(vec3(p.x<640.0?0.84:-0.84,0.22,0.42)));
			float rim=pow(max(0.0,facing),3.0);
			float lap=smoothstep(-0.94,0.56,ridge);
			float exposed=1.0-smoothstep(4.0,85.0,edge_distance);
			float roll=0.5+0.5*sin(0.024*p.y-0.009*local.z+1.7*sway.x);
			float back=exposed*thin*(0.36+0.64*roll)*smoothstep(199.0,247.0,p.y);
			c+=transmitted*direct*back*(0.56+0.44*rim);
			c+=vec3(0.035,0.066,0.134)*(1.0-day)*exposed*rim;
			c*=tie_shade*(0.59+0.49*lap);
			c+=vec3(0.097,0.029,0.014)*rim*(0.31+0.69*lap);
			// Worn piping follows the moving selvedge, not the screen.
			float trim=1.0-smoothstep(0.32,1.17,abs(edge_distance-2.6));
			trim+=0.47*(1.0-smoothstep(0.15,0.94,abs(edge_distance-5.7)));
			c+=trim*vec3(0.38,0.211,0.068)*(0.4+0.6*lap)*(0.69+0.31*dust);
			c*=1.0-0.23*smoothstep(508.0,569.0,p.y);
		}else{
			float scallop=smoothstep(41.0,144.0,p.y);
			c+=transmitted*direct*thin*scallop*(0.28+0.46*pile);
			c*=0.86+0.22*sheen;
			c+=vec3(0.073,0.032,0.009)*stitch*pile;
		}
	}else if(k<0.5){
		float knot=sin(0.047*p.y+sin(0.13*p.x)*1.3);
		float grain=sin(2.6*p.x+1.83*knot+0.037*p.y+0.9*dust);
		vec2 wood_uv=vec2((p.x+0.9*knot)/218.0,p.y/520.0);
		vec3 oak=texture(boards,wood_uv).rgb;
		c*=0.89+0.082*grain+0.10*dust;
		c*=vec3(0.47,0.44,0.46)+vec3(1.38,2.12,2.38)*oak;
		c*=1.0-0.44*exp(-0.008*(p.y-207.0)*(p.y-207.0));
		c*=1.0-0.32*smoothstep(0.84,1.0,grain)*smoothstep(0.05,0.65,knot);
	}else if(k>8.5 && k<9.5){
		c*=0.76+0.18*dust+0.08*sin(p.y*2.53+p.x*0.7);
	}else if(k>5.5 && k<6.5){
		// The flame is recessed between the cage ribs. Cool streaks read as glass.
		vec2 q=(p-vec2(141.0,208.0))/vec2(13.5,18.0);
		float flicker=0.94+0.025*sin(6.8*hours)+0.025*cos(14.7*hours);
		float flame=exp(-5.0*dot(q-vec2(0.034*sin(8.0*hours),0.09),q-vec2(0.034*sin(8.0*hours),0.09)));
		c=vec3(0.21,0.108,0.066)+vec3(1.0,0.56,0.16)*(0.89-0.54*length(q))*flicker;
		c+=flame*vec3(0.96,0.89,0.84)+vec3(0.19,0.21,0.24)*pow(abs(sin(p.x*0.39+q.y*0.35)),26.0);
	}else if(k>7.5 && k<8.5){
		c*=0.79+0.24*dust+0.085*sin(1.18*p.y);
	}else{
		c*=0.83+0.14*dust;
	}
	// Bring distant sails and split rails into the atmospheric perspective
	// of the landscape instead of drawing a dark outline across the sky.
	if(k<0.5 || k>7.5 || (k>3.5 && k<5.5)){
		float mist=smoothstep(14.2,20.0,-VERTEX.z);
		c=mix(c,vec3(0.56,0.40,0.33),mist*0.43);
		if(k<4.5 && k>3.5 && p.y>250.0){
			c*=0.95-0.16*smoothstep(285.0,322.0,p.y);
		}
	}
	float lantern=exp(-0.00036*dot(p-vec2(141.0,208.0),p-vec2(141.0,208.0)));
	ALBEDO=c*mix(weather,vec3(1.0),lantern)+lantern*vec3(0.128,0.061,0.015)*(0.55+dusk);
}
"""
	finish.set_shader_parameter("silk",silk)
	finish.set_shader_parameter("boards",preload("res://assets/pixel/table/act2_roadside/oak.webp"))
	_frame()
	_drape()
	_lantern()
	harvest = Node3D.new()
	harvest.name = "Harvest"
	add_child(harvest)
	_windmill()
	_pasture()


func _sample(line: Array, x: float) -> float:
	for i in range(1,line.size()):
		var a: Vector2 = line[i-1]
		var b: Vector2 = line[i]
		if x<=b.x:
			return remap(x,a.x,b.x,a.y,b.y)
	return line.back().y


func _hem(x: float) -> float:
	return _sample(OUTLINE,minf(x,1280.0-x))


func _drape() -> void:
	_j.begin()
	for i in 320:
		var x := i*4.0
		var y := _hem(x)
		var next := _hem(x+4)
		for row in 12:
			var t := row/12.0
			var u := (row+1)/12.0
			_j.quad(_fold(x,y,t),_fold(x+4,next,t),_fold(x+4,next,u),_fold(x,y,u),
				Jig.VELVET,Color.WHITE,t*t,t*t,u*u,u*u)
	_j.finish(self,"ScallopedValance",12.94,finish)
	_j.begin()
	for x: float in ARCH:
		var head := Vector3(x,_hem(x)-6.0,0)
		_j.rod(head,head+Vector3(0,10,0),1.5,1.2,Jig.TASSEL,Color("d48a3e"),6,0,0.33)
		_j.rod(head+Vector3(0,9,0),head+Vector3(0,14,0),3.1,2.6,Jig.TASSEL,Color("bb7332"),8,0.33,0.45)
		for i in 10:
			var spread := (i-4.5)*1.13
			var tone := Color("b97637") if i%3==1 else Color("70311c")
			_j.rod(head+Vector3(spread*0.41,14,0),head+Vector3(spread,29+_rng.randf_range(-2,1),0),
				0.98,0.67,Jig.TASSEL,tone,3,0.45,1.0)
	_j.finish(self,"WeightedTassels",12.62,finish)
	_j.begin()
	for side: int in [0,1]:
		for row in 106:
			var y := -20.0+row*5.9
			var a := _freedom(y)
			var b := _freedom(y+5.9)
			for col in 48:
				var t := col/48.0
				var u := (col+1)/48.0
				# Store the cross-fold coordinate in vertex red for the selvedge.
				var left := _wing(y,t,side)
				var right := _wing(y,u,side)
				var lower := _wing(y+5.9,u,side)
				var corner := _wing(y+5.9,t,side)
				_j.vertex(left,Jig.WING,Color(t,0,0),a)
				_j.vertex(right,Jig.WING,Color(u,0,0),a)
				_j.vertex(lower,Jig.WING,Color(u,0,0),b)
				_j.vertex(left,Jig.WING,Color(t,0,0),a)
				_j.vertex(lower,Jig.WING,Color(u,0,0),b)
				_j.vertex(corner,Jig.WING,Color(t,0,0),b)
	_j.finish(self,"GatheredCurtains",7.74,finish)


func _fold(x: float,y: float,t: float) -> Vector3:
	var z := 10.2*sin(0.071*x+2.8*t)+4.4*sin(x*0.124-3*t)
	return Vector3(x,lerpf(-5.0,y,t),z+13.5*sin(PI*t))


func _freedom(y: float) -> float:
	# Clamp at the tie and let the floor take some of the train's weight.
	return smoothstep(210,478,y)*(1.0-0.38*smoothstep(500,568,y))+0.21*sin(PI*clampf(y/171.0,0,1))


func _wing(y: float,t: float,side: int) -> Vector3:
	var x := lerpf(-22.0,_sample(SKIRT,y),t)
	var drop := smoothstep(204,550,y)
	var phase := 19.1*t+0.64*side+0.92*drop
	var z := (4.2+10.7*drop)*sin(phase)+3.2*cos(phase*2.0+0.61)+2.6*sin(y*0.021)
	return Vector3(x if side==0 else 1280.0-x,y,z)


func _frame() -> void:
	_j.begin()
	for x: float in [71.0,306.0,1202.0]:
		var rear := x==306
		var width := 26.0 if rear else 30.0
		_j.post(Vector3(x,36,0),width,407 if rear else 514,Color("513024"),-2.2)
		for sign_x: float in [-1.0,1.0]:
			_j.rod(Vector3(x,206,-14),Vector3(x+sign_x*93,89,-14),8.0,10.0,Jig.TIMBER,Color("46271d"))
		_strap(x-0.8,178.0,width)
		_strap(x-1.1,219.0,width)
		_wrap(Vector3(x,198,3),width*0.62,3,2.8)
		_j.post(Vector3(x-2,420 if rear else 513,5),width*1.18,27,Color("382320"))
	_j.finish(self,"BracedOak",13.76,finish)
	_j.begin()
	for x: float in [49.0,1230.0]:
		_wrap(Vector3(x,183,0),34,4,3.3)
		var s := 1.0 if x<640 else -1.0
		for i in 30:
			var t := i/30.0
			var u := (i+1)/30.0
			var a := Vector3(x+s*18.0*t,183-204*t,0)
			var b := Vector3(x+s*18.0*u,183-204*u,0)
			_j.rod(a,b,3.2,3.2,Jig.ROPE,Color("bc7837") if i%2 else Color("805029"))
	_j.finish(self,"BraidedTies",7.36,finish)
	_j.begin()
	for x: float in [49.0,1230.0]:
		_clasp(Vector2(x,194.0))
	_j.finish(self,"TieClasps",7.36,finish)


func _clasp(center: Vector2) -> void:
	# Four bevels around a garnet inset on the existing braided belt.
	var contour := [Vector2.UP,Vector2.RIGHT,Vector2.DOWN,Vector2.LEFT]
	var patina := [Color("b5884b"),Color("734122"),Color("5a321d"),Color("e2b375")]
	var cut := [Color("ae3924"),Color("65161a"),Color("360f15"),Color("8a1d18")]
	var radii := [Vector2(14,19),Vector2(11,16),Vector2(8,12),Vector2(6,9)]
	for i in 4:
		var a: Vector2 = contour[i]
		var b: Vector2 = contour[(i+1)%4]
		for band in 3:
			var z := 13.0+float(band)
			var color: Color = Color("291417") if band==0 else patina[i]
			if band==2:
				color = patina[(i+2)%4].darkened(0.24)
			_j.quad(_mounted(center+a*radii[band],z),_mounted(center+b*radii[band],z),
				_mounted(center+b*radii[band+1],z+1),_mounted(center+a*radii[band+1],z+1),Jig.METAL,color)
		_j.vertex(_mounted(center+a*radii[3],16),Jig.METAL,cut[i])
		_j.vertex(_mounted(center+b*radii[3],16),Jig.METAL,cut[i])
		_j.vertex(_mounted(center,19),Jig.METAL,cut[i])


func _mounted(pixel: Vector2, depth: float) -> Vector3:
	var p := pixel.lerp(Jig.CENTER,depth/Jig.FOCAL)
	return Vector3(p.x,p.y,depth)


func _strap(x: float, y: float, width: float) -> void:
	var left := x-0.54*width
	var right := x+0.39*width
	var a := Vector3(left,y,1.2)
	var b := Vector3(right,y-0.9,1.2)
	var rise := Vector3(0,10,0)
	_j.quad(a,b,b+rise,a+rise,Jig.METAL,Color("302328"))
	_j.rod(a,b,0.85,0.78,Jig.METAL,Color("ab8059"),5)
	_j.rod(a+rise,b+rise,1.2,1.2,Jig.METAL,Color("20141a"),5)
	for offset: float in [0.21,0.79]:
		var seat := a.lerp(b,offset)+rise*0.49
		_j.rod(seat,seat+Vector3.BACK*2.4,2.45,0.32,Jig.METAL,Color("b58651"),7)


func _wrap(p: Vector3,r: float,count: int,thickness: float) -> void:
	for i in count:
		for strand in 2:
			var last := Vector3.ZERO
			for j in 45:
				var t := PI*(j/44.0-0.5)
				var twist := t*9.0+strand*PI+i
				var pos := p+Vector3(r*sin(t),i*thickness*2.27+sin(twist)*thickness*0.50+1.2*sin(t),5+cos(twist)*0.94+2*cos(t))
				if j>0:
					_j.rod(last,pos,thickness*0.76,thickness*0.76,Jig.ROPE,Color("975b27") if strand else Color("733e20"),4)
				last = pos

func _lantern() -> void:
	var iron := Color("3e2420")
	var edge := Color("be8548")
	_j.begin(Vector2(141,93))
	for j in 12:
		var y := 95.0+j*6
		var span := 2.5 if j%2 else 1.0
		for side: int in [-1,1]:
			_j.rod(Vector3(141,y,0),Vector3(141+side*span,y+3,0),0.94,0.92,Jig.METAL,iron,4)
			_j.rod(Vector3(141+side*span,y+3,0),Vector3(141,y+6,0),0.92,0.92,Jig.METAL,edge,4)
	_j.rod(Vector3(141,165,0),Vector3(141,172,0),3,5,Jig.METAL,edge)
	_j.rod(Vector3(141,171,0),Vector3(141,186,0),5,24,Jig.METAL,iron,8)
	_j.rod(Vector3(141,194,0),Vector3(141,224,0),3.6,9,Jig.LENS,Color.WHITE,8)
	for i in 6:
		var a := Vector3(cos(TAU*i/6.0),0,sin(TAU*i/6.0))
		_j.rod(Vector3(141,171,0)+a*5,Vector3(141,186,0)+a*24,0.84,1.0,Jig.METAL,edge,4)
		_j.rod(Vector3(141,189,0)+a*17,Vector3(141,227,0)+a*15,1.9,1.9,Jig.METAL,iron,5)
	for y: float in [186.0,223.0]:
		_j.rod(Vector3(141,y,0),Vector3(141,y+5,0),22,20,Jig.METAL,iron,8)
		_j.rod(Vector3(141,y+1,0),Vector3(141,y+2.1,0),22.5,22.5,Jig.METAL,edge,8)
	_j.rod(Vector3(141,228,0),Vector3(141,236,0),20,2,Jig.METAL,iron,8)
	lamp = _j.finish(self,"HangingLantern",13.32,finish)
	# A separate, closed glass shell with a flame behind it. The six faces
	# share the cage transform, including its pivot at the chain.
	var pane := MeshInstance3D.new()
	var glass := CylinderMesh.new()
	glass.radial_segments = 6
	glass.rings = 0
	glass.top_radius = 16.9
	glass.bottom_radius = 14.9
	glass.height = 35
	pane.name = "SeededGlass"
	pane.mesh = glass
	pane.position.y = -115
	pane.rotation.y = PI/6
	pane.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var amber := ShaderMaterial.new()
	amber.shader = Shader.new()
	amber.shader.code = """
shader_type spatial;
render_mode cull_back, unshaded, blend_mix;
void fragment(){
	float edge=pow(1.0-abs(dot(NORMAL,VIEW)),2.0);
	float catchlight=pow(abs(sin(51.0*UV.x+0.17*UV.y)),31.0);
	ALBEDO=vec3(0.90,0.39,0.085)+catchlight*vec3(0.12,0.39,0.38);
	ALPHA=0.29+edge*0.51+0.21*catchlight;
}
"""
	pane.material_override = amber
	lamp.add_child(pane)


func _windmill() -> void:
	var hub := Vector3(1045,209,0)
	var beam := Color("51312a")
	_j.begin(Vector2(hub.x,hub.y))
	_j.rod(hub,hub+Vector3(0,58,0),13,21,Jig.WALL,Color("c29779"),9)
	_j.rod(hub+Vector3(0,47,0),hub+Vector3(0,58,0),20,22,Jig.WALL,Color("725146"),9)
	for i in 54:
		var a := _rng.randf_range(-30,30)
		var base := hub+Vector3(a,58.2-0.078*a,24)
		_j.rod(base,base+Vector3(1,-_rng.randf_range(2,9),0),4,1.5,
			Jig.WALL,Color("533e2e").lerp(Color("957738"),_rng.randf()),5)
	_j.rod(hub-Vector3(0,20,0),hub,1.3,20,Jig.WALL,Color("654138"),9)
	for i in 3:
		var y := 220+i*15
		_j.post(Vector3(1042+4*i,y,20),4.5,8,Color("301e28"))
	for j in 9:
		_j.rod(Vector3(1022+5*j,240,22),Vector3(1022+5*j,247,22),0.53,0.65,Jig.TIMBER,beam,4)
	for y in [240,247]:
		_j.rod(Vector3(1021,y,22),Vector3(1065,y,22),1,1.25,Jig.TIMBER,beam)
	_j.finish(harvest,"MillHouse",21.0,finish)
	_j.begin(Vector2(hub.x,hub.y))
	for i in 4:
		var axis := Vector3(cos(i*PI*0.5),sin(i*PI*0.5),0)
		var cross := Vector3(-axis.y,axis.x,0)
		_j.rod(hub,hub+axis*46,1.65,1.04,Jig.TIMBER,beam,5)
		for s: float in [4.5,9.0]:
			_j.rod(hub+axis*16+cross*s,hub+axis*46+cross*s,0.57,0.72,Jig.TIMBER,beam,4)
		for j in 9:
			var start := hub+axis*(16+3.75*j)
			_j.rod(start,start+cross*9.5,0.61,0.61,Jig.TIMBER,beam,4)
	_j.rod(hub,hub+Vector3(0,0,3),3.4,3.0,Jig.METAL,Color("37202a"))
	rotor = _j.finish(harvest,"Sails",19.85,finish)


func _pasture() -> void:
	_j.begin()
	for side: int in [-1,1]:
		var prev := Vector3.ZERO
		var last_h := 0.0
		for i in 9:
			var t := i/8.0
			var f := t/(2.3-1.3*t)
			var x := lerpf(1011,1288,f) if side>0 else lerpf(486,-8,f)
			var y := lerpf(318,434,f) if side>0 else lerpf(356,446,f)
			var h := lerpf(16,83,f)
			var p := Vector3(x,y-h,0)
			_j.post(p,h*0.22,h,Color("624030"),_rng.randf_range(-2.4,2.4))
			if i>0:
				for ratio: float in [0.23,0.67]:
					_j.rod(prev+Vector3(0,last_h*ratio,-6),p+Vector3(0,h*ratio,-6),
						last_h*0.075,h*0.075,Jig.TIMBER,Color("704b36"),5)
					_j.rod(p+Vector3(0,h*ratio,0),p+Vector3(0,h*ratio,1),1.42,1.2,Jig.METAL,Color("2d1b17"),4)
			last_h = h
			prev = p
		for i in 296:
			var x := _rng.randf_range(96,430) if side<0 else _rng.randf_range(1038,1215)
			var y := _rng.randf_range(348,395) if side<0 else _rng.randf_range(313,346)+0.14*(x-1038)
			var base := Vector3(x,y,-12)
			var tip := base+Vector3(_rng.randf_range(-6,6),-_rng.randf_range(11,31),0)
			var straw := Color("875329").lerp(Color("ffc672"),_rng.randf()*0.88)
			_j.quad(base,base+Vector3(1.25,0,0),tip+Vector3(0.6,0,0),tip,Jig.REED,straw.darkened(0.24),0,0,1,1)
			var ear := tip+Vector3(1.9,-4.0,0)
			_j.quad(tip,ear+Vector3(1.23,0,0),ear+Vector3(1.8,-5,0),ear-Vector3(1.23,0,0),Jig.REED,straw,1,1,1,1)
	_j.finish(harvest,"SplitRailsAndEars",15.20,finish)


func advance(delta: float, hours: float, gust: float) -> void:
	# Pinned valance drives the heavier side curtains and the free tassels.
	# Limit catch-up on resume. Use a fixed step for stable damping at 30 Hz.
	_debt += minf(delta,0.10)
	while _debt >= 1.0/90.0:
		var force := Vector4(gust,0.73*gust+0.27*_motion.x,0.58*gust+0.42*_motion.y,_motion.x)
		var spring := (force-_motion)*Vector4(31,16,13,49)
		_speed += (spring-_speed*Vector4(6,4,3.8,3.7))/90.0
		_motion += _speed/90.0
		# The train follows the upper fabric through a second damped joint.
		var pull := Vector2(_motion.y,_motion.z)
		_train_speed += ((pull-_train)*Vector2(17.0,14.0)-_train_speed*5.4)/90.0
		_train += _train_speed/90.0
		_debt -= 1.0/90.0
	finish.set_shader_parameter("train",_train)
	finish.set_shader_parameter("sway",_motion)
	finish.set_shader_parameter("hours",hours)
	lamp.rotation.z = 0.026*_motion.y+0.008*sin(2.8*hours)
	rotor.rotation.z = -0.78-0.39*hours-0.065*sin(hours*1.56)
