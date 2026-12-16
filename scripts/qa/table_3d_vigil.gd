extends "res://scripts/qa/table_3d_stonework.gd"
## The courtyard has its own time, independent of the dealer's gesture clock.
## Sky, skyline, viaduct, patrol and particles share one draw surface.
enum { SKY, WALL, SLATE, PANE, BRIDGE, COAT, STRIDE, TORCH, CROW, BLAZE, ASH, DUST, BEACON }

static func phase_for(resolved: int,boss: bool) -> int:
	return 4 if boss else clampi(floori(resolved/3.0),0,3)

func build() -> void:
	name = "CastleWatch"
	extra_cull_margin = 8.0
	begin()
	face(Vector3(-32,-15,-31),Vector3(32,-15,-31),Vector3(32,13,-31),Vector3(-32,13,-31),SKY)
	for side: float in [-1,1]:
		for i: int in range(13):
			var x := side*(9.0+i*0.767)
			var y := -1.15+0.48*sin(34.9*i+side)+0.34*sin(12.4*i)
			var z := -20.4-1.68*cos(i*19.4)
			var post := Vector3(x,y,z)
			block(post-Vector3.UP*1.52,Vector3(1.02,3.06,1.02),WALL,0.65)
			shaft(post,0.81,0.002,0.78+0.37*sin(i*9.0),SLATE,0.85,4)
			for j: int in range(3):
				_window(post+Vector3(0.235*(j-1),-0.31,0.54),0.109,0.156)
		for i: int in range(9):
			var base := Vector3(side*(11.52+0.86*i),0.25+0.78*sin(i*8.63),-26.12+0.87*cos(3.8*i))
			_keep(base,0.43+0.13*cos(6.7*i),i%3!=0)
	# Square west gatehouse, paired turrets on the distant eastern ridge.
	_keep(Vector3(-10.69,1.84,-15.68),0.585,false)
	_keep(Vector3(-12.31,1.21,-21.2),0.384,true)
	_keep(Vector3(13.49,1.45,-21.50),0.557,true)
	_keep(Vector3(12.66,1.16,-21.12),0.336,true)
	_keep(Vector3(14.36,0.68,-21.67),0.409,true)
	# Lower walls break up the negative space between the bridge and the keep.
	for side: float in [-1,1]:
		for i: int in range(7):
			var centre := Vector3(side*(9.02+0.82*i),-1.61+0.19*sin(i*5.41),-18.6)
			block(centre,Vector3(0.84,2.03,0.39),WALL,0.86)
			for x: float in [-0.30,0,0.30]:
				block(centre+Vector3(x,1.02,0),Vector3(0.161,0.22,0.29),WALL,0.91)
				_window(centre+Vector3(x,0.63,0.218),0.071,0.14)
	_viaduct()
	_patrol()
	_birds()
	# Plumes sit at separate depths behind the gate and the bridge.
	for side: float in [-1,1]:
		for i: int in range(5):
			var p := Vector3(side*(10.18+i*0.90),-0.865+0.37*sin(4.33*i),-18.75+0.18*i)
			var w := Vector3.RIGHT*(0.75+0.12*sin(5.69*i))
			var h := Vector3.UP*(2.87+0.56*cos(i*18.1))
			# Extend the plume into the hollow. Fade it into the fog below the skyline.
			var drop := h*0.42
			face(p-w-drop,p+w-drop,p+w+h,p-w+h,BLAZE,float(i))
		for i: int in range(83):
			var p := Vector3(side*(5.26+2.23*_seed(i*3)),0.38+4.11*_seed(i*3+1),-5.10-1.14*_seed(i*3+2))
			var r := 0.006+0.009*_seed(i+810)
			if i<30:
				p.z+=0.87
				p.x*=0.90
			face(p-Vector3.RIGHT*r,p+Vector3.RIGHT*r,p+Vector3.UP*r*2.29,p-Vector3.UP*r*1.53,DUST if i<30 else ASH,float(i))
	seal(NIGHT_SHADER)

func advance(seconds: float,phase: int,march: bool,silenced: bool) -> void:
	finish.set_shader_parameter("hours",seconds)
	finish.set_shader_parameter("night",float(phase))
	finish.set_shader_parameter("south",march)
	finish.set_shader_parameter("silent",silenced)

func _seed(i: int) -> float:
	return fposmod(sin(i*144.72+0.17)*321.41,1.0)

func _window(p: Vector3,w: float,h: float) -> void:
	var x := Vector3.RIGHT*w*0.651
	var y := Vector3.UP*h*1.28
	face(p-x,p+x,p+x+y,p-x+y,PANE,0.3+0.7*_seed(roundi(130*p.x+9*p.z+19*p.y)))

func _keep(p: Vector3,r: float,spire: bool) -> void:
	shaft(p-Vector3.UP*5.0,r,r,5.01,WALL,1.0,12)
	shaft(p-Vector3.UP*0.171,r*1.025,r*1.17,0.126,WALL,1.44)
	shaft(p-Vector3.UP*0.045,r*1.17,r*1.17,0.069,WALL,1.26)
	for j: int in range(3):
		var x := (j-1)*r*0.48
		_window(p+Vector3(x,-0.72,sqrt(r*r-x*x)+0.015),r*0.134,r*0.35)
		if j!=1: _window(p+Vector3(x,-1.55,r*0.90),r*0.10,r*0.29)
	# Cornice, corbels and an inset string course below the window line.
	shaft(p-Vector3.UP*0.902,r*1.04,r*1.026,0.048,WALL,1.6)
	for k: int in range(9):
		var brace := Vector3.BACK.rotated(Vector3.UP,TAU*k/9)
		shaft(p+brace*r*1.035-Vector3.UP*0.36,r*0.08,r*0.158,0.24,WALL,1.3,5)
	if spire:
		shaft(p,r*1.27,0.006,r*2.93,SLATE,1.0,12)
		shaft(p+Vector3.UP*0.037,r*1.29,r*1.104,r*0.21,SLATE,1.8,12)
		shaft(p+Vector3.UP*r*1.58,r*0.641,r*0.53,r*0.094,SLATE,1.741,12)
		shaft(p+Vector3.UP*r*2.46,0.029,0.01,0.53,WALL)
	else:
		for j: int in range(11):
			var b := p+Vector3.BACK.rotated(Vector3.UP,TAU*j/11.0)*r
			block(b+Vector3.UP*r*0.146,Vector3(r*0.345,r*0.31,r*0.32),WALL)

func _viaduct() -> void:
	# The far gate is uphill. Leave the arches open to fog and fires.
	for i: int in range(6):
		var x := 7.77+1.16*i
		var y := -0.67+0.16*(x-9.0)
		for j: int in range(14):
			var a := PI*j/14
			var b := PI*(j+1)/14
			var left := Vector3(x-0.58*cos(a),y-0.943+0.75*sin(a),-17.16)
			var right := Vector3(x-0.58*cos(b),y-0.943+0.75*sin(b),-17.16)
			face(left,right,Vector3(right.x,y-0.16*0.58*cos(b),right.z),Vector3(left.x,y-0.16*0.58*cos(a),left.z),BRIDGE)
		block(Vector3(x-0.58,y-2.02,-17.22),Vector3(0.19,2.63,0.35),BRIDGE)
		var middle := Vector3(x,y,-17.11)
		var half_span := Vector3(0.581,0.093,0)
		rod(middle-half_span,middle+half_span,0.044,BRIDGE,2.12)
		rod(middle-half_span-Vector3.UP*0.099,middle+half_span-Vector3.UP*0.099,0.027,BRIDGE,1.65)
		for u: float in [-0.8,-0.4,0.0,0.4,0.8]:
			block(middle+half_span*u+Vector3(0,0.059,-0.136),Vector3(0.12,0.19,0.12),BRIDGE,0.84)
		if i%2==0:
			shaft(middle,0.049,0.028,0.18,BRIDGE)
			shaft(middle+Vector3.UP*0.18,0.038,0.018,0.093,BEACON)

func _patrol() -> void:
	# Root motion in the vertex shader keeps feet on the inclined parapet.
	shaft(Vector3(0,0.17,0),0.103,0.071,0.276,COAT,1.0,8)
	shaft(Vector3(0,0.432,0),0.066,0.051,0.11,COAT,1.2,8)
	shaft(Vector3(0,0.53,0),0.053,0.0,0.035,COAT)
	for s: float in [-1,1]:
		rod(Vector3(s*0.032,0.207,0),Vector3(s*0.037,0.036,0),0.029,STRIDE,s)
	rod(Vector3(0,0.388,0.044),Vector3(0.141,0.336,0.071),0.036,COAT)
	rod(Vector3(0.12,0.26,0.07),Vector3(0.189,0.586,0.07),0.022,COAT)
	shaft(Vector3(0.192,0.56,0.07),0.049,0.004,0.153,TORCH)
	var v := Vector3(0.186,0.615,0.025)
	var w := Vector3.RIGHT*0.31
	var h := Vector3.UP*0.31
	face(v-w-h,v+w-h,v+w+h,v-w+h,TORCH,2.0)

func _birds() -> void:
	for i: int in range(3):
		var a := Vector3(-0.167,0,0)
		var b := Vector3(0.156,0.05,0)
		face(a,b,Vector3(0,-0.058,0),a,CROW,float(i))
		for s: float in [-1,1]:
			var wrist := Vector3(s*0.176,0.143,0.01)
			var tip := Vector3(s*0.379,0.19,0.015)
			face(Vector3(-0.069,0,0),wrist,tip,Vector3(0.067,0.004,0),CROW,float(i))
			face(wrist,tip,tip+Vector3(0.084*s,-0.053,0),wrist,CROW,float(i))

const NIGHT_SHADER := """
shader_type spatial;
render_mode unshaded,cull_disabled;
uniform float hours;
uniform float night;
uniform bool south;
uniform bool silent;
varying vec3 p;
varying vec3 n;
varying float visible_part;
float hash(vec2 v){
	vec3 q=fract(v.xyx*vec3(0.1031,0.103,0.0973));
	q+=dot(q,q.yzx+33.33);
	return fract((q.x+q.y)*q.z);
}
float noise_at(vec2 v){
	vec2 q=floor(v);
	vec2 f=fract(v); f=f*f*(3.0-2.0*f);
	return mix(mix(hash(q),hash(q+vec2(1,0)),f.x),mix(hash(q+vec2(0,1)),hash(q+vec2(1)),f.x),f.y);
}
float cloud(vec2 v){return noise_at(v)*0.58+noise_at(v*2.54)*0.28+noise_at(v*5.38)*0.14;}
void vertex(){
	float mat=UV2.x;
	float seed=UV2.y;
	float t=hours;
	visible_part=1.0;
	if(mat>4.5&&mat<7.5){
		float walk=mod(t+3.85,30.0)/14.6;
		float dir=south?1.0:-1.0;
		float x=10.69+dir*(walk-0.50)*5.46;
		float pace=t*8.11;
		if(mat>5.5&&mat<6.5){
			float step_length=1.0-smoothstep(0.034,0.204,VERTEX.y);
			VERTEX.x+=step_length*0.072*seed*sin(pace);
			VERTEX.y+=step_length*0.044*max(0.0,seed*cos(pace));
		}else{
			VERTEX.y+=0.014*sin(2.0*pace);
		}
		VERTEX.x=x+dir*VERTEX.x;
		VERTEX.y+=-0.67+0.16*(VERTEX.x-9.0);
		VERTEX.z-=16.90;
		if(walk>1.0||night>3.5) visible_part=0.0;
	}else if(mat>7.5&&mat<8.5){
		float age=mod(t+0.06,31.0)-seed*0.39;
		float wing=sin(age*11.8+seed*0.85);
		float lift=smoothstep(0.08,0.38,abs(VERTEX.x));
		VERTEX.y+=lift*(0.23*wing-0.129);
		VERTEX+=vec3(-13.51+age*1.65,3.23-0.23*seed+0.18*sin(age*1.93+seed),-15.40+seed*0.44);
		if(age<0.0||age>4.5) visible_part=0.0;
	}else if(mat>9.5&&mat<11.5){
		bool ash=mat<10.5;
		float cycle=fract(seed*0.713+t*(ash?0.27:0.091));
		float draft=sin(t*0.72+seed);
		VERTEX.x+=draft*0.117+(ash?1.32:0.19)*(cycle-0.5);
		VERTEX.y+=(ash?-1.76:-0.52)*(cycle-0.5);
		visible_part=smoothstep(0.0,0.13,cycle)*(1.0-smoothstep(0.84,1.0,cycle));
		if(ash&&(night<2.5||seed>33.0+19.0*(night-3.0)*3.0)) visible_part=0.0;
	}
	// A small correction for the steep seated camera keeps tall masonry
	// upright, while the bridge and the patrol stay on the same plane.
	if(mat>0.5&&mat<3.5) VERTEX.x-=sign(VERTEX.x)*0.103*VERTEX.y;
	p=VERTEX;
	n=NORMAL;
}
void fragment(){
	float mat=UV2.x;
	float seed=UV2.y;
	float t=hours;
	if(visible_part<0.08) discard;
	float red=smoothstep(1.7,4.4,night);
	float fog_amount=smoothstep(0.0,1.52,night);
	float distant=smoothstep(11.8,26.3,-p.z);
	float drift=t*(0.066+0.021*night);
	float fog=cloud(p.xy*vec2(0.58,1.9)+vec2(-drift*1.6,0.018*t));
	float low=1.0-smoothstep(-1.97,1.76+fog_amount*1.82,p.y-0.179*(p.z+22.0)-fog*0.72);
	vec3 haze=mix(vec3(0.118,0.232,0.382),vec3(0.52,0.128,0.064),red);
	float cinder=smoothstep(1.72,3.36,night);
	float ground=1.0-smoothstep(-1.3,3.90,p.y);
	float mist=cloud(vec2(p.x*0.43-t*0.071,p.y*2.91-p.z*0.19))*0.71+0.26;
	float glow=0.9+0.10*sin(t*4.5+p.x*3.7)+0.062*cos(t*7.0+p.y*4.4);
	vec3 col=vec3(0.0);
	if(mat<0.5){
		// A waning disc, veiled by the same cloud bank that crosses the west keep.
		vec2 lunar=p.xy-vec2(-17.24,2.93);
		float d=length(lunar);
		float corona=exp(-d*d*0.36);
		float vapor=cloud(p.xy*vec2(0.347,0.785)-vec2(drift*0.87,0));
		float sky=1.0-smoothstep(-4.51,6.73,p.y);
		float spread=0.64+0.48*vapor+0.21*fog;
		col=vec3(0.014,0.028,0.062)+vec3(0.141,0.266,0.438)*spread*sky;
		col+=vec3(0.032,0.061,0.136)*vapor;
		float disk=1.0-smoothstep(0.478,0.529,d);
		float umbra=smoothstep(0.46,0.523,length(lunar-vec2(0.211,0.148)));
		float cover=cloud(p.xy*vec2(0.94,2.67)-vec2(0.132*t,0.007*t));
		float veil=1.0-smoothstep(0.37,0.75,cover)*0.88;
		col+=vec3(0.249,0.361,0.471)*corona*(0.31+0.35*vapor+0.12*veil);
		col+=vec3(0.59,0.618,0.651)*disk*(0.06+0.85*umbra)*veil;
		col+=vec3(0.031,0.055,0.085)*smoothstep(0.34,0.73,cover)*corona;
		vec3 inferno=vec3(0.075,0.026,0.063)+vec3(0.68,0.169,0.043)*spread*sky*(0.56+0.44*glow);
		inferno+=vec3(0.24,0.072,0.04)*fog*ground;
		inferno+=vec3(0.52,0.129,0.052)*disk*umbra*veil*(1.0-red);
		col=mix(col,inferno,red);
	}else if(mat<4.5){
		float light_side=abs(dot(normalize(n),vec3(-0.87,0.13,0.47)));
		float stone=0.72+0.21*noise_at(p.xy*6.0)+0.14*hash(floor(p.xy*14.0));
		float rim=pow(1.0-abs(dot(normalize(n),normalize(vec3(0,3.99,7.85)-p))),2.4);
		col=vec3(0.029,0.063,0.111)*(0.48+0.79*light_side)*stone*seed;
		col+=mix(vec3(0.056,0.093,0.136),vec3(0.24,0.052,0.013),red)*rim*light_side;
		float lamp=mod(t+3.85,30.0)/14.6;
		float direction=south?1.0:-1.0;
		float watch_x=10.69+direction*((lamp-0.50)*5.46+0.158);
		if(mat>3.5&&lamp<=1.0&&night<3.5){
			vec2 torch_delta=vec2((p.x-watch_x)*2.93,(p.y+0.67-0.16*(p.x-9.0))*4.21);
			col+=vec3(0.47,0.159,0.019)*glow*exp(-dot(torch_delta,torch_delta));
		}
		if(mat>1.5&&mat<2.5) {
			float seam=smoothstep(0.83,0.97,fract(p.y*6.17));
			col*=0.69+0.19*seam+0.09*light_side;
		}
		col+=vec3(0.16,0.048,0.021)*red*light_side;
		col=mix(col,haze,distant*(0.33+0.39*mist));
		if(mat<1.5){
			float trim=step(0.96,fract(p.y*1.94));
			col+=vec3(0.017,0.021,0.029)*trim*light_side;
		}
		if(mat>2.5&&mat<3.5){
			float phase=t*(0.073+0.043*seed)+seed*119.4;
			float burn=smoothstep(0.06,0.12,fract(phase))*(1.0-smoothstep(0.68,0.74,fract(phase)));
			if(seed>0.86) burn=1.0;
			if(silent && p.x<0.0 && p.z > -16.0) burn=0.0;
			vec2 pane=abs(UV-0.5)*2.0;
			float arch=1.0-smoothstep(0.68,1.05,length(vec2(pane.x,max(0.0,0.63-UV.y*2.0))));
			float slit=(1.0-smoothstep(0.63,1.0,pane.y))*arch;
			col+=vec3(1.05,0.459,0.089)*burn*glow*seed*slit;
			col+=vec3(0.086,0.034,0.005)*burn*exp(-dot(pane,pane));
		}
		float density=low*(0.32+fog_amount*0.77)*(0.15+fog*0.69);
		density+=0.19*mist*ground;
		if(mat>2.5&&mat<3.5)density*=0.33;
		// The smoke catches the first small fires, well before the whole sky turns red.
		float onset=step(1.5,night)*(1.0-smoothstep(2.0,3.0,night));
		vec2 ember=vec2((abs(p.x)-0.49*(7.85-p.z))*0.79,(p.y+0.86)*1.14);
		col+=onset*vec3(0.41,0.088,0.008)*exp(-dot(ember,ember))*glow;
		if(mat>3.5) density*=0.19;
		col=mix(col,haze*1.15,clamp(density,0.0,0.86));
		col+=vec3(0.21,0.07,0.009)*cinder*ground*mist;
	}else if(mat<6.5){
		col=vec3(0.014,0.012,0.021)*(1.0+0.59*abs(n.z))+vec3(0.23,0.068,0.021)*smoothstep(0.16,0.40,p.y-0.16*(p.x-9.0)+0.67)*abs(n.x);
	}else if(mat<7.5){
		col=vec3(1.0,0.79,0.22);
		if(seed>1.5){
			vec2 d=(UV-0.5)*2.0;
			float fire=exp(-4.63*dot(d,d))*glow;
			if(fire<0.20) discard;
			col=vec3(1.16,0.498,0.093)*fire+vec3(0.41,0.54,0.153)*smoothstep(0.76,0.94,fire);
		}
	}else if(mat<8.5){
		col=vec3(0.014,0.019,0.032);
	}else if(mat<9.5){
		if(night<1.5 || (night<2.5 && abs(seed-1.0)>0.1 && abs(seed-3.0)>0.1)) discard;
		float altitude=1.0-UV.y*1.42;
		float h=altitude/(0.365+0.19*(night-2.0));
		float dist=abs((UV.x-0.5)*2.0+0.145*sin(7.1*h-t*2.64+seed));
		float smoke=cloud(vec2(p.x*4.91,h*3.2-1.07*t));
		float soft=cloud(vec2(p.x*2.51,h*1.84-0.53*t));
		float flame=smoke*0.84+soft*0.39-0.99*max(0.0,h)-0.73*dist;
		if(dist>0.94||flame<0.104) discard;
		vec3 smoke_light=mix(vec3(0.19,0.166,0.196),vec3(0.55,0.146,0.057),cinder);
		col=mix(smoke_light,vec3(0.981,0.251,0.039),smoothstep(0.09,0.45,flame));
		col+=vec3(0.15,0.55,0.17)*smoothstep(0.41,0.80,flame);
		col=mix(smoke_light*0.71,col,smoothstep(-0.176,0.055,altitude));
	}else if(mat<11.5){
		if(mat>10.5){
			float beam=1.0-smoothstep(0.18,0.73,abs(abs(p.x)-4.58-p.y*0.49));
			if(beam*visible_part<0.27) discard;
			col=vec3(0.25,0.32,0.43)*beam*visible_part;
		}else{
			col=mix(vec3(0.35,0.23,0.17),vec3(1.0,0.41,0.089),step(0.67,fract(seed*0.86)))*visible_part;
		}
	}else{
		col=vec3(0.93,0.34,0.04)*glow;
	}
	ALBEDO=col;
}
"""
