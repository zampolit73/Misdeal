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
const ARCH := [212.0,351.0,480.0,798.0,906.0,1082.0]
var finish := ShaderMaterial.new()
var rays := ShaderMaterial.new()
var rotor: MeshInstance3D
var lamp: MeshInstance3D
var harvest: Node3D
var _j := Jig.new()
var _motion := Vector4.ZERO
var _speed := Vector4.ZERO
var _train := Vector2.ZERO
var _train_speed := Vector2.ZERO
var _swing := 0.0
var _swing_speed := 0.0
var wetness := 0.0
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
uniform float wetness;
uniform float lamp_angle;
uniform float fair_light;
uniform float firelight;
uniform float moonlight;
uniform float mill_angle;
uniform vec3 crossing;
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
		float pressure=mix(sway.y,sway.z,smoothstep(110.0,1170.0,x));
		float swell=(0.7*wave+0.63*breath)*abs(pressure)+sway.x;
		VERTEX.y+=pin*(2.35*wave+2.72*swell+0.7*breath-3.85*wetness);
		VERTEX.x+=pin*(3.6*pressure+1.1*breath);
		VERTEX.z+=pin*(4.5*wave+8.5*swell);
		if(kind==7.0){
			float swing=7.6*sway.w+1.9*pressure+1.8*sin(0.14*x+hours*2.7);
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
		// The stitched edge takes the gust first. Roll the folds into the
		// return, with progressively less travel towards the outer seam.
		float loose=flex*(0.36+0.64*COLOR.r);
		float lift=loose*(18.7*wind+3.1*billow);
		float twist=sin(phase+wind*0.88+billow*0.34)-sin(phase);
		VERTEX.x+=lift+loose*(3.8*curl+2.6*twist);
		VERTEX.y+=loose*(0.013*lift*lift+2.1*billow-4.6*wetness);
		VERTEX.z+=loose*(9.0*wind+4.1*billow+4.5*curl+8.6*twist);
		ridge=sin(phase)+loose*(0.72*twist+0.17*curl);
		edge_distance=(1.0-COLOR.r)*(97.0+39.0*drop);
	}else if(kind==6.0 && UV.y*720.0>188.0){
		float tip=1.0-smoothstep(191.0,215.0,UV.y*720.0);
		VERTEX.x+=tip*(1.7*sin(8.0*hours)+1.1*cos(15.0*hours)-2.7*sway.y);
		VERTEX.y+=tip*(1.55*sin(10.7*hours)+cos(17.1*hours));
	}else if(kind==9.0 && flex>0.0){
		// The heavy braid follows the air under the curtain. Its origin
		// stays fixed at the clasp even when the loose end swings.
		float wrack=UV.x<0.5?sway.y:sway.z;
		float swing=6.8*wrack+1.54*sin(hours*2.14+UV.x*3.0);
		VERTEX.x+=swing*flex;
		VERTEX.y+=0.005*flex*swing*swing;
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
		vec2 lamp_gap=(p-vec2(141.0+115.0*sin(lamp_angle),208.0))/vec2(109.0,132.0);
		float wick=0.94+0.036*sin(6.8*hours)+0.024*cos(14.7*hours);
		float bounce=exp(-dot(lamp_gap,lamp_gap))*wick*(0.65+0.6*dusk);
		c+=vec3(0.24,0.093,0.024)*bounce*(0.23+0.77*sheen);
		if(k>1.5){
			float tie_shade=1.0-0.43*exp(-0.0021*(p.y-198.0)*(p.y-198.0));
			float facing=dot(n,normalize(vec3(p.x<640.0?0.84:-0.84,0.22,0.42)));
			float rim=pow(max(0.0,facing),3.0);
			float lap=smoothstep(-0.94,0.56,ridge);
			float exposed=1.0-smoothstep(4.0,85.0,edge_distance);
			float roll=0.5+0.5*sin(0.024*p.y-0.009*local.z+1.7*sway.x);
			float back=exposed*thin*(0.36+0.64*roll)*smoothstep(199.0,247.0,p.y);
			c+=transmitted*direct*back*(0.56+0.44*rim);
			c+=vec3(0.072,0.144,0.31)*(1.0-day)*exposed*(0.13+0.87*rim);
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
		// Light through the actual openings. The viewer-facing pile stays
		// dark between the folds. Wet silk reflects the cool sky at grazing angles.
		float gap=min(p.x,1280.0-p.x);
		float exposure=k<1.5?smoothstep(24.0,156.0,p.y):smoothstep(0.0,96.0,gap);
		float rim_light=exposure*(0.31+0.69*pile);
		float side=smoothstep(505.0,775.0,p.x);
		if(dusk<0.1){
			float blade=abs(sin(2.0*mill_angle+0.009*p.y+0.0038*(p.x-1160.0)));
			float sunbreak=smoothstep(0.08,0.38,blade);
			c*=1.0-0.43*side*(1.0-sunbreak)*exposure;
			c+=vec3(0.27,0.118,0.028)*rim_light*side*sunbreak*sunlight;
		}
		if(wetness>0.0){
			float rain=wetness*exposure;
			float beads=pow(dust,21.0)*0.74;
			c*=mix(vec3(1.0),vec3(0.48,0.55,0.73),rain);
			c+=vec3(0.18,0.33,0.50)*rain*(0.07+pile*pile*0.82+beads+stitch*0.34);
		}
		vec2 delta=(p-vec2(184.0,276.0))/vec2(183,192);
		float patch=exp(-dot(delta,delta));
		c+=vec3(0.60,0.25,0.041)*fair_light*patch*(0.28+0.72*pile);
		c+=rim_light*(vec3(0.13,0.29,0.61)*moonlight*(1.0-side)
			+vec3(0.61,0.21,0.045)*firelight*(0.28+0.72*smoothstep(103.0,420.0,p.y)));
	}else if(k<0.5){
		float knot=sin(0.047*p.y+sin(0.13*p.x)*1.3);
		float grain=sin(2.6*p.x+1.83*knot+0.037*p.y+0.9*dust);
		vec2 wood_uv=vec2((p.x+0.9*knot)/218.0,p.y/520.0);
		vec3 oak=texture(boards,wood_uv).rgb;
		c*=0.89+0.082*grain+0.10*dust;
		if(p.x<120.0 || p.x>1160.0){
			c*=0.60+0.40*smoothstep(132.0,262.0,p.y);
		}
		c*=vec3(0.47,0.44,0.46)+vec3(1.38,2.12,2.38)*oak;
		float gloss=pow(max(0.0,cos(0.28*p.x+0.013*p.y+0.22*knot)),8.0);
		c=c*(1.0-0.24*wetness)+vec3(0.11,0.18,0.24)*gloss*wetness;
		c*=1.0-0.44*exp(-0.005*(p.y-276.0)*(p.y-276.0));
		c*=1.0-0.32*smoothstep(0.84,1.0,grain)*smoothstep(0.05,0.65,knot);
	}else if(k>8.5 && k<9.5){
		c*=0.78+0.14*dust+0.12*sin(p.y*1.74+p.x*0.7);
	}else if(k>5.5 && k<6.5){
		// The flame is recessed between the cage ribs. Cool streaks read as glass.
		vec2 q=(p-vec2(141.0,208.0))/vec2(10.0,18.0);
		float flicker=0.94+0.025*sin(6.8*hours)+0.025*cos(14.7*hours);
		float flame=exp(-5.0*dot(q-vec2(0.034*sin(8.0*hours),0.09),q-vec2(0.034*sin(8.0*hours),0.09)));
		c=vec3(0.56,0.21,0.066)+vec3(1.0,0.56,0.16)*(0.89-0.54*length(q))*flicker;
		c+=flame*vec3(0.96,0.89,0.84)+vec3(0.19,0.21,0.24)*pow(abs(sin(p.x*0.39+q.y*0.35)),26.0);
	}else if(k>4.5 && k<5.5){
		// Keep dark oxidised faces between narrow turned highlights.
		float grit=0.9+0.10*dust+0.055*sin(p.y*2.1);
		float heat=exp(-0.00084*dot(p-vec2(141.0,208.0),p-vec2(141.0,208.0)));
		c=c*grit+vec3(0.115,0.043,0.012)*heat;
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
	// The six cage ribs sweep across the jamb as the lantern swings.
	if(k<0.5 || (k>0.5 && k<2.5)){
		float px=min(p.x,1280.0-p.x);
		if(p.x<227.0){
			vec2 from_lamp=p-vec2(141.0+115.0*sin(lamp_angle),208.0);
			float light=exp(-dot(from_lamp,from_lamp)/16630.0);
			float direction=atan(from_lamp.y,from_lamp.x+0.0001)+1.66*lamp_angle;
			float cage=smoothstep(0.08,0.34,abs(sin(6.0*direction)));
			float strength=0.99+0.046*sin(hours*7.1);
			c*=1.0-0.62*light*(1.0-cage);
			c+=vec3(0.38,0.146,0.031)*light*cage*strength*(0.35+c.r);
			if(crossing.y>0.0){
				// A soft head, shoulders and pack projected along the folds.
				vec2 rel=p-vec2(crossing.x+4.0*sin(0.105*p.x),280.0);
				float head=length(rel*vec2(0.91,0.79))-29.0;
				float pack=length((rel-vec2(-32.0,75.0))*vec2(0.86,0.74))-56.0;
				float torso=max(abs(rel.x+0.08*rel.y)-41.0-0.12*rel.y,27.0-rel.y);
				float cast=1.0-smoothstep(-10.0,15.0,min(head,min(torso,pack)));
				c*=1.0-0.77*crossing.y*cast;
			}
		}
		if(p.x>1000.0 && crossing.z>0.0){
			vec2 rel=(vec2(px,p.y)-vec2(crossing.x+53.0,283.0))/vec2(175.0,198.0);
			float halo=exp(-dot(rel,rel));
			c+=vec3(0.86,0.33,0.054)*halo*crossing.z*(0.18+c.r+0.055*dust);
		}
	}
	float lantern=exp(-0.00036*dot(p-vec2(141.0,208.0),p-vec2(141.0,208.0)));
	ALBEDO=c*mix(weather,vec3(1.0),lantern)+lantern*vec3(0.084,0.036,0.009)*(0.55+dusk);
}
"""
	finish.set_shader_parameter("silk",silk)
	finish.set_shader_parameter("boards",preload("res://assets/pixel/table/act2_roadside/oak.webp"))
	_frame()
	_drape()
	_lantern()
	_light_shafts()
	harvest = Node3D.new()
	harvest.name = "Harvest"
	add_child(harvest)
	_windmill()
	_pasture()


# One transparent mesh confined to the two openings, behind the dealer,
# posts and braid. Each ray integrates the path inside a soft-edged
# elliptical light volume. No screen copy or fullscreen fog.
func _light_shafts() -> void:
	rays.shader = Shader.new()
	rays.shader.code = """
shader_type spatial;
render_mode unshaded, cull_disabled, blend_add, depth_draw_never;
uniform vec4 weather;
uniform vec4 power;
float span(float d,float radius){
	float q=clamp(d/radius,-1.0,1.0);
	return sqrt(max(0.0,1.0-q*q))*(1.0-smoothstep(0.46,1.0,abs(q)));
}
float seed(vec2 cell){
	vec3 p=fract(cell.xyx*vec3(0.1031,0.1030,0.0973));
	p+=dot(p,p.yzx+33.33);
	return fract((p.x+p.y)*p.z);
}
void fragment(){
	vec2 p=UV*vec2(1280.0,720.0);
	float left=1.0-step(640.0,p.x);
	float x=mix(1280.0-p.x,p.x,left);
	float y=p.y-125.0;
	float t=weather.y;
	float sway=weather.z;
	float v=clamp(y/320.0,0.0,1.0);
	float axis=x-0.47*y-6.8*sway;
	float broad=span(axis-216.0,58.0+52.0*v);
	float split=span(axis-153.0,14.0+17.0*v);
	float threads=0.70+0.17*sin(0.24*axis+0.52*sway)+0.09*sin(0.56*axis);
	float cut=smoothstep(2.0,10.0,abs(axis-188.0+3.0*sway));
	float visibility=smoothstep(55.0,158.0,p.y)*(1.0-smoothstep(215.0,465.0,p.y));
	visibility*=smoothstep(69.0,123.0,x)*(1.0-smoothstep(402.0,495.0,x));
	float beam=(broad*threads*cut+split*0.52+0.25*span(axis-284.0,9.0+v*13.0));
	vec3 hue=vec3(1.0,0.64,0.235);
	float amount=(0.16+0.29*power.x)*(1.0-0.74*left);
	if(weather.x>2.5){
		hue=mix(vec3(1.0,0.31,0.062),vec3(0.36,0.61,1.0),left);
		amount=mix(0.082+0.23*power.w,0.33*power.z,left);
	}else if(weather.x>1.5){
		hue=vec3(1.0,0.37,0.12);
		amount=mix(0.09,0.08+0.26*power.y,left);
	}else if(weather.x>0.5){
		hue=mix(vec3(0.97,0.69,0.49),vec3(0.40,0.68,1.0),weather.w);
		amount=0.19-0.076*weather.w;
	}
	// Subpixel falloff for motes in the light, no frame-random sparkle.
	vec2 dust_uv=(p+vec2(-8.1*t-13.0*sway,9.3*t))/vec2(37.0,33.0);
	vec2 cell=floor(dust_uv);
	float n=seed(cell);
	vec2 center=vec2(0.21+0.58*n,0.5+0.26*sin(29.0*n+t*1.57));
	float r=length((fract(dust_uv)-center)*vec2(37.0,33.0));
	float grain=1.0-smoothstep(0.3,1.25+0.96*n,r);
	float dust=grain*(0.54+0.46*sin(61.0*n+t*2.98));
	ALBEDO=mix(hue,vec3(1.0,0.93,0.74),dust);
	ALPHA=visibility*clamp(beam*amount+dust*(0.14+1.58*beam),0.0,0.86);
}
"""
	_j.begin()
	for x in [48,776]:
		_j.quad(Vector3(x,52,0),Vector3(x+456,52,0),Vector3(x+456,477,0),Vector3(x,477,0),Jig.WALL,Color.WHITE)
	_j.finish(self,"Shafts",13.98,rays)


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
		_j.rod(head,head+Vector3(0,9,0),1.2,1.2,Jig.TASSEL,Color("a06432"),6,0,0.32)
		_j.rod(head+Vector3(0,8,0),head+Vector3(0,12,0),1.7,4.4,Jig.TASSEL,Color("d8a665"),8,0.3,0.45)
		_j.rod(head+Vector3(0,12,0),head+Vector3(0,17,0),4.4,2.4,Jig.TASSEL,Color("86421d"),8,0.45,0.57)
		_j.rod(head+Vector3(0,17,0),head+Vector3(0,26,0),2.4,5.8,Jig.TASSEL,Color("892d1a"),8,0.57,0.94)
		for i in 7:
			var spread := (i-3)*1.78
			var tone := Color("d09a50") if i%3==1 else Color("812a19")
			_j.rod(head+Vector3(spread*0.41,17,2),head+Vector3(spread,28+_rng.randf_range(-1.4,1),4),
				0.76,0.88,Jig.TASSEL,tone,4,0.57,1.0)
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


func _brace(x: float, inward: float) -> void:
	# The curved knee carries the roof out to the edge posts. Its inlay
	# follows the inner radius, leaving the boat and the beacon unobstructed.
	var bronze := Color("ad7340")
	var dark := Color("351c19")
	var foot := Vector3(x,255,0)
	var last := foot
	for i in range(1,21):
		var t := i*PI/40.0
		var p := foot+Vector3(inward*128.0*(1.0-cos(t)),-137.0*sin(t),0)
		_j.rod(last,p,10.8,10.8,Jig.TIMBER,dark,8)
		for offset: float in [-4.0,4.0]:
			var bead := Vector3(inward*offset,offset,10.7)
			_j.rod(last+bead,p+bead,0.98,0.98,Jig.METAL,bronze,5)
		last = p
	_j.rod(foot+Vector3(0,-63,-7),foot+Vector3(inward*68,-141,-7),5.0,8.0,Jig.TIMBER,dark,6)
	for y: float in [241.0,254.0,296.0,423.0]:
		_j.rod(Vector3(x,y,0),Vector3(x,y+4,0),16.9,17.3,Jig.METAL,bronze,10)
		_j.rod(Vector3(x,y+4,0),Vector3(x,y+7,0),17.3,15.8,Jig.METAL,dark,10)


func _frame() -> void:
	_j.begin()
	for x: float in [93.0,1187.0]:
		_j.post(Vector3(x,47,0),30,408,Color("513024"),-1.3)
		_brace(x,1.0 if x<640.0 else -1.0)
		_strap(x-0.8,257.0,30)
		_strap(x-1.1,286.0,30)
		_wrap(Vector3(x,268,3),17.5,3,2.5)
		_j.post(Vector3(x-1,414,5),34,36,Color("382320"))
	_j.finish(self,"BracedOak",13.76,finish)
	_j.begin()
	for x: float in [49.0,1230.0]:
		_wrap(Vector3(x,183,0),34,4,3.3)
		var s := 1.0 if x<640 else -1.0
		_tie_end(Vector3(x+8*s,201,13),s)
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


func _tie_end(pin: Vector3, side: float) -> void:
	# Two plaited cords carry a single weighted silk brush.
	var tip := pin+Vector3(8*side,65,5)
	for strand in 2:
		var last := pin
		for i in range(1,25):
			var u := i/24.0
			var twist := 8.0*PI*u+PI*strand
			var p := pin.lerp(tip,u)+Vector3(1.65*sin(twist)+side*4.0*sin(PI*u),0,1.7*cos(twist))
			_j.rod(last,p,2.0,2.0,Jig.ROPE,Color("925328") if strand else Color("c08b49"),
				5,(i-1)/36.0,i/36.0)
			last = p
	_j.rod(tip,tip+Vector3(0,7,0),3.0,8.0,Jig.ROPE,Color("cb954f"),10,0.67,0.73)
	_j.rod(tip+Vector3(0,7,0),tip+Vector3(0,16,0),8.0,4.1,Jig.ROPE,Color("762918"),10,0.73,0.79)
	var knot := tip+Vector3(0,16,0)
	_j.rod(knot,knot+Vector3(0,4,0),5.6,5.7,Jig.ROPE,Color("ecc176"),10,0.79,0.82)
	_j.rod(knot+Vector3(0,4,0),knot+Vector3(0,33,0),4.7,11.4,Jig.ROPE,Color("702316"),12,0.82,1.0)
	for i in 13:
		var t := (i-6)/6.0
		var front := sqrt(1.0-t*t)
		var start := knot+Vector3(t*4.6,4,front*5.0)
		var end := knot+Vector3(t*11.4,35.0+1.83*sin(i*4.2),front*12.0)
		_j.rod(start,end,0.76,1.25,Jig.ROPE,Color("d29141") if i%3==0 else Color("952b1a"),4,0.82,1.0)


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
	# A single pivot carries the hanging chain, pierced cap, light and glass.
	var brass := Color("996236")
	var high := Color("ce9d54")
	var iron := Color("27191b")
	var bronze := Color("653b22")
	_j.begin(Vector2(141,93))
	for j in 11:
		var y := 95.0+j*5
		var span := 2.7 if j%2 else 1.1
		for side: int in [-1,1]:
			var mid := Vector3(141+side*span,y+2.5,0)
			_j.rod(Vector3(141,y-0.6,0),mid,1.04,1.0,Jig.METAL,bronze,5)
			_j.rod(mid,Vector3(141,y+5.6,0),1.0,1.04,Jig.METAL,brass,5)
	# Turned finials and an open smoke vent above a flared, ribbed roof.
	_band(149,155,2.1,6.4,brass)
	_band(155,158,7,6,high)
	_band(158,164,5,10,iron)
	_band(164,166,11,11,brass)
	_band(166,172,9,16,bronze)
	_band(172,181,16,26,iron)
	_band(181,183,27,27,brass)
	_band(183,188,26,21,iron)
	_band(187,189,22,22,high)
	_band(227,230,20,24,brass)
	_band(230,235,24,21,iron)
	_band(235,237,23,21,high)
	_band(237,244,20,9,bronze)
	_band(244,247,10,6,brass)
	_band(247,254,4,1,high)
	for i in 8:
		var a := TAU*i/8.0
		var spoke := Vector3(cos(a),0,sin(a))
		var next := Vector3(cos(a+PI/4),0,sin(a+PI/4))
		var half := (spoke+next)*0.5
		_j.rod(Vector3(141,165,0)+spoke*10,Vector3(141,181,0)+spoke*27,0.85,1.1,Jig.METAL,brass,5)
		_j.rod(Vector3(141,174,0)+half*19,Vector3(141,179,0)+half*25,1.6,0.35,Jig.LENS,Color.WHITE,5)
		var top := Vector3(141,188,0)+spoke*21.2
		var foot := Vector3(141,228,0)+spoke*19.0
		_j.rod(top,foot,1.58,1.35,Jig.METAL,iron,6)
		_j.rod(top+spoke*1.2,foot+spoke,0.64,0.61,Jig.METAL,brass,5)
		for rib in [spoke,next]:
			# Leave a clear pane through the middle of the cage.
			_j.rod(Vector3(141,198,0)+rib*21,Vector3(141,189,0)+half*22,1.15,0.75,Jig.METAL,bronze,5)
			_j.rod(Vector3(141,221,0)+rib*20,Vector3(141,228,0)+half*21,0.96,1.02,Jig.METAL,brass,5)
		_j.rod(Vector3(141,237,0)+spoke*21,Vector3(141,244,0)+spoke*9,1.1,0.7,Jig.METAL,brass,5)
	_band(215,224,2.2,7.5,bronze)
	_band(224,228,8,9,iron)
	_band(191,207,0.3,5.3,Color.WHITE,Jig.LENS)
	_band(207,216,5.3,1.4,Color.WHITE,Jig.LENS)
	lamp = _j.finish(self,"HangingLantern",13.32,finish)
	var pane := MeshInstance3D.new()
	var glass := CylinderMesh.new()
	glass.radial_segments = 8
	glass.rings = 0
	glass.top_radius = 20.7
	glass.bottom_radius = 18.6
	glass.height = 40
	pane.name = "SeededGlass"
	pane.mesh = glass
	pane.position.y = -115
	pane.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var amber := ShaderMaterial.new()
	amber.shader = Shader.new()
	amber.shader.code = """
shader_type spatial;
render_mode cull_back, unshaded, blend_mix;
void fragment(){
	float edge=pow(1.0-abs(dot(NORMAL,VIEW)),2.0);
	float lead=fract(UV.x*8.0);
	float glint=1.0-smoothstep(0.01,0.11,abs(lead-0.19-0.08*UV.y));
	float grime=smoothstep(0.22,0.49,abs(UV.y-0.51));
	float glow=(1.0-grime)*(1.0-edge);
	ALBEDO=mix(vec3(0.52,0.17,0.048),vec3(1.0,0.52,0.11),glow)
		+vec3(0.32,0.35,0.29)*glint;
	ALPHA=0.24+0.30*edge+0.17*glint+0.23*grime;
}
"""
	pane.material_override = amber
	lamp.add_child(pane)


func _band(y: float, end: float, r: float, radius: float, tone: Color, kind := Jig.METAL) -> void:
	_j.rod(Vector3(141,y,0),Vector3(141,end,0),r,radius,kind,tone,8)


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
			if j<8:
				var selvage := 8.4+0.48*sin(j*2.3+i)
				var cloth := start+cross*0.75+Vector3(0,0,-0.82)
				var linen := Color("c89a69") if j%3 else Color("dbb07c")
				_j.quad(cloth,cloth+axis*3.75,cloth+axis*3.75+cross*selvage,
					cloth+cross*selvage,Jig.WALL,linen)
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


func advance(delta: float, hours: float, gust: float, rain: float) -> void:
	# Pinned valance drives the heavier side curtains and the free tassels.
	# Limit catch-up on resume. Use a fixed step for stable damping at 30 Hz.
	_debt += minf(delta,0.10)
	while _debt >= 1.0/90.0:
		# A passing squall loads the fabric gradually. The opening drains
		# more slowly than it gets wet, even after the last drop falls.
		wetness += (rain-wetness)*(1.65 if rain>wetness else 0.23)/90.0
		var pull_left := 0.82*gust+0.18*_motion.x
		var pull_right := 0.36*gust+0.64*_motion.y
		var force := Vector4(gust,pull_left,pull_right,_motion.x)*(1.0-0.28*wetness)
		var spring := (force-_motion)*Vector4(37,21,14,44)
		_speed += (spring-_speed*Vector4(5.7,4.1,3.9,5.2)*(1.0+0.43*wetness))/90.0
		_motion += _speed/90.0
		# Pendulum suspended from the rigid beam, with drag on the cage.
		_swing_speed += (0.96*gust-12.8*sin(_swing)-1.62*_swing_speed)/90.0
		_swing += _swing_speed/90.0
		# The train follows the upper fabric through a second damped joint.
		var pull := Vector2(_motion.y,_motion.z)
		_train_speed += ((pull-_train)*Vector2(17.0,14.0)-_train_speed*5.4)/90.0
		_train += _train_speed/90.0
		_debt -= 1.0/90.0
	finish.set_shader_parameter("train",_train)
	finish.set_shader_parameter("sway",_motion)
	finish.set_shader_parameter("hours",hours)
	lamp.rotation.z = _swing
	finish.set_shader_parameter("lamp_angle",_swing)
	finish.set_shader_parameter("wetness",wetness)
	rotor.rotation.z = -0.78-0.39*hours-0.065*sin(hours*1.56)
	finish.set_shader_parameter("mill_angle",rotor.rotation.z)
