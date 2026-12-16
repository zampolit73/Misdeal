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
			var r := 0.007+0.011*_seed(i+810)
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
	var x := Vector3.RIGHT*w*0.5
	var y := Vector3.UP*h
	face(p-x,p+x,p+x+y,p-x+y,PANE,0.3+0.7*_seed(roundi(130*p.x+9*p.z+19*p.y)))

func _keep(p: Vector3,r: float,spire: bool) -> void:
	shaft(p-Vector3.UP*5.0,r,r,5.01,WALL,1.0,12)
	shaft(p-Vector3.UP*0.171,r*1.025,r*1.17,0.126,WALL,1.44)
	shaft(p-Vector3.UP*0.045,r*1.17,r*1.17,0.069,WALL,1.26)
	for j: int in range(3):
		var x := (j-1)*r*0.48
		_window(p+Vector3(x,-0.72,sqrt(r*r-x*x)+0.015),r*0.134,r*0.35)
		if j!=1: _window(p+Vector3(x,-1.55,r*0.90),r*0.10,r*0.29)
	if spire:
		shaft(p,r*1.27,0.006,r*2.93,SLATE,1.0,10)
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
		rod(middle-half_span,middle+half_span,0.046,BRIDGE,1.7)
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
		VERTEX+=vec3(-13.51+age*1.65,3.43-0.26*seed+0.18*sin(age*1.93+seed),-15.40+seed*0.44);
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
	float distant=smoothstep(12.0,29.0,-p.z);
	float drift=t*(0.066+0.021*night);
	float fog=cloud(p.xy*vec2(0.58,1.9)+vec2(-drift*1.6,0.018*t));
	float low=1.0-smoothstep(-1.97,1.76+fog_amount*1.82,p.y-0.179*(p.z+22.0)-fog*0.72);
	vec3 haze=mix(vec3(0.096,0.183,0.305),vec3(0.501,0.117,0.061),red);
	float glow=0.9+0.10*sin(t*4.5+p.x*3.7)+0.062*cos(t*7.0+p.y*4.4);
	vec3 col=vec3(0.0);
	if(mat<0.5){
		float vapor=cloud(p.xy*vec2(0.29,0.74)-vec2(drift,0));
		float sky=1.0-smoothstep(-3.81,6.8,p.y);
		float spread=0.52+0.68*vapor+0.15*fog;
		col=vec3(0.019,0.033,0.067)+vec3(0.14,0.25,0.42)*spread*sky;
		col+=vec3(0.026,0.058,0.108)*vapor;
		col=mix(col,vec3(0.15,0.033,0.058)+vec3(0.85,0.167,0.051)*spread*sky*glow,red);
	}else if(mat<4.5){
		float light_side=abs(dot(normalize(n),vec3(-0.87,0.13,0.47)));
		float stone=0.72+0.21*noise_at(p.xy*6.0)+0.14*hash(floor(p.xy*14.0));
		col=vec3(0.019,0.041,0.078)*(0.59+0.67*light_side)*stone*seed;
		if(mat>1.5&&mat<2.5) col*=0.57;
		col+=vec3(0.16,0.048,0.021)*red*light_side;
		col=mix(col,haze,distant*0.34);
		if(mat<1.5){
			float trim=step(0.96,fract(p.y*1.94));
			col+=vec3(0.017,0.021,0.029)*trim*light_side;
		}
		if(mat>2.5&&mat<3.5){
			float phase=t*(0.073+0.043*seed)+seed*119.4;
			float burn=smoothstep(0.06,0.12,fract(phase))*(1.0-smoothstep(0.68,0.74,fract(phase)));
			if(seed>0.86) burn=1.0;
			if(silent && p.x<0.0 && p.z > -16.0) burn=0.0;
			col+=vec3(0.976,0.365,0.071)*burn*glow*seed;
		}
		float density=low*(0.21+fog_amount*0.84)*(0.18+fog*0.91);
		// The smoke catches the first small fires, well before the whole sky turns red.
		float onset=step(1.5,night)*(1.0-smoothstep(2.0,3.0,night));
		vec2 ember=vec2((abs(p.x)-0.49*(7.85-p.z))*0.79,(p.y+0.86)*1.14);
		col+=onset*vec3(0.41,0.088,0.008)*exp(-dot(ember,ember))*glow;
		if(mat>3.5) density*=0.19;
		col=mix(col,haze*1.23,density);
	}else if(mat<6.5){
		col=vec3(0.014,0.012,0.021)*(1.0+0.59*abs(n.z))+vec3(0.23,0.068,0.021)*smoothstep(0.16,0.40,p.y-0.16*(p.x-9.0)+0.67)*abs(n.x);
	}else if(mat<7.5){
		col=vec3(1.0,0.79,0.22);
		if(seed>1.5){
			vec2 d=(UV-0.5)*2.0;
			float fire=exp(-4.63*dot(d,d))*glow;
			if(fire<0.13) discard;
			col=haze*0.36+vec3(1.1,0.47,0.063)*fire;
		}
	}else if(mat<8.5){
		col=vec3(0.014,0.019,0.032);
	}else if(mat<9.5){
		if(night<1.5 || (night<2.5 && abs(seed-1.0)>0.1 && abs(seed-3.0)>0.1)) discard;
		float altitude=1.0-UV.y*1.42;
		float h=altitude/(0.365+0.19*(night-2.0));
		float dist=abs((UV.x-0.5)*2.0+0.132*sin(8.1*h-t*3.1+seed));
		float smoke=cloud(vec2(p.x*6.3,h*3.7-1.22*t));
		float flame=smoke*1.23-0.92*max(0.0,h)-0.77*dist+0.046*sin(27.0*p.x);
		if(dist>0.96||flame<0.072) discard;
		col=mix(haze*0.42,vec3(0.80,0.151,0.017),smoothstep(0.082,0.42,flame));
		col+=vec3(0.16,0.68,0.26)*smoothstep(0.39,0.93,flame);
		col=mix(haze*0.55,col,smoothstep(-0.17,0.034,altitude));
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
