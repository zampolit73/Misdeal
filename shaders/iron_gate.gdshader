shader_type canvas_item;
render_mode unshaded;
uniform sampler2D source_plate : filter_linear, repeat_disable;
uniform float elapsed = 0.0;
uniform float age = -1.0;
const vec2 SIZE = vec2(1280.0,720.0);

vec3 sample_at(vec2 p) {
	return texture(source_plate,p/SIZE).rgb;
}

float spot(vec2 q) {
	return max(0.0,1.0-dot(q,q));
}

float edge(float d) {
	return 1.0-smoothstep(-0.55,0.55,d);
}

vec2 rotate_point(vec2 q,float a) {
	float c=cos(a), s=sin(a);
	return vec2(c*q.x-s*q.y,s*q.x+c*q.y);
}

// The grate starts moving under the wave title. Its teeth clear the arch
// after the title has faded. The release accelerates into two short rebounds.
float travel(float t) {
	float up=smoothstep(0.49,2.15,t);
	float fall=clamp((t-3.56)/0.76,0.0,1.0);
	float hit=max(t-4.32,0.0);
	return 144.0*up*(1.0-fall*fall)+10.0*abs(sin(hit*15.0))*exp(-7.3*hit);
}

// Behind the portcullis, reuse the skyline, smoke, stone and fires of the V1 plate.
vec3 ward(vec2 p,float t) {
	vec2 n=p-vec2(785.0,190.0);
	float smoke=sample_at(vec2(387.0+27.0*sin(n.x*0.031+0.007*p.y+t*0.36),
			115.0+32.0*sin(p.y*0.027+t*0.75+0.012*p.x))).r;
	float sunset=smoothstep(95.0,254.0,p.y);
	vec3 sky=mix(vec3(0.18,0.16,0.22),vec3(1.19,0.56,0.22),sunset);
	sky*=0.51+smoke*2.2;
	float fire=spot((n-vec2(31.0,27.0))/vec2(64.0,51.0));
	sky+=vec3(0.55,0.35,0.13)*fire*(0.57+3.5*smoke);
	vec2 source=vec2(336.0-0.82*n.x,clamp((p.y-153.0)*0.80,0.5,54.0));
	vec3 skyline=sample_at(source);
	float wall=max(smoothstep(200.0,219.0,p.y),1.0-smoothstep(0.19,0.37,skyline.b));
	float rise=smoothstep(151.0,155.0,p.y);
	vec3 town=mix(sky,skyline*vec3(0.92,0.60,0.44)+vec3(0.24,0.095,0.036)*smoke,wall*rise);
	float mist=smoothstep(202.0,278.0,p.y);
	town+=vec3(0.68,0.27,0.08)*mist*(0.36+2.2*smoke);
	// Closer crenellations and arrow slits on the inner walls.
	float flank=step(0.0,n.x);
	float x=abs(n.x-2.0);
	float crown=192.0+flank*20.0;
	float battlement=mix(236.0,crown,step(44.0,x));
	float merlon=step(6.5,mod(x+1.5+flank*3.0,15.0));
	float roof=battlement+merlon*10.0;
	float near_wall=edge(roof-p.y);
	vec3 rock=sample_at(vec2(594.0+mod(x,45.0),115.0+mod(p.y,91.0)));
	vec3 surface=rock*vec3(1.12,0.81,0.77);
	surface+=vec3(0.79,0.30,0.085)*(0.09+max(0.0,1.0-abs(p.y-roof)*0.8)*0.44);
	surface*=0.8+0.24*step(x,44.0);
	vec2 slit=vec2(mod(x-1.0+flank*3.0,21.0)-10.5,p.y-battlement-27.0);
	float opening=edge(max(abs(slit.x)-1.6,abs(slit.y)-4.6));
	surface*=0.68+0.32*smoothstep(0.0,1.5,mod(p.y-battlement,8.5));
	surface+=vec3(0.22,0.068,0.02)*edge(abs(p.y-battlement-15.0)-0.5);
	surface+=vec3(0.22,0.065,0.015)*spot(slit/vec2(7.0,10.0));
	surface+=vec3(0.84,0.31,0.07)*opening*(0.53+0.37*sin(floor((x+flank*3.0-1.0)/21.0)*8.74+t*1.42));
	town=mix(town,surface,near_wall);
	float heat=smoothstep(221.0,302.0,p.y)*(0.44+2.8*smoke);
	town+=vec3(0.59,0.24,0.072)*heat;
	town*=1.0-0.5*smoothstep(74.0,119.0,x);
	return mix(town,sample_at(p),smoothstep(294.0,311.0,p.y));
}

vec3 portcullis(vec2 p,float t) {
	vec3 base=sample_at(p);
	float lift=travel(t);
	float x=abs(p.x-785.0);
	float lintel=48.0+0.00376*x*x;
	float mask=smoothstep(lintel,lintel+3.0,p.y)*(1.0-smoothstep(111.0,116.0,x));
	float blend=smoothstep(0.31,0.93,t)*(1.0-smoothstep(4.30,4.94,t));
	vec2 q=p+vec2(0.0,lift);
	float bar=1.0-smoothstep(264.0,265.0,q.y);
	float tooth_x=min(min(abs(p.x-679.0),abs(p.x-707.0)),min(abs(p.x-733.5),abs(p.x-760.5)));
	tooth_x=min(tooth_x,min(min(abs(p.x-785.0),abs(p.x-805.0)),min(abs(p.x-831.0),min(abs(p.x-859.0),abs(p.x-888.0)))));
	float tooth=edge(tooth_x-8.65+max(q.y-269.0,0.0)*0.34)*edge(q.y-295.0);
	vec3 gate=sample_at(q);
	// Transmit the hot sky through the square openings, keeping the riveted iron dark.
	float slots=smoothstep(0.15,0.27,gate.r)*smoothstep(0.08,0.146,gate.g);
	gate+=vec3(0.28,0.097,0.024)*slots*blend;
	vec3 behind=ward(p,t);
	gate=mix(behind,gate,max(bar,tooth));
	float shade=0.44*spot(vec2(0.0,(q.y-264.0)/22.0))*step(264.0,q.y);
	gate*=1.0-shade;
	return mix(base,gate,mask*max(blend,smoothstep(0.0,5.0,lift)));
}


// Crane pivot and chain are sampled as a single pendulum, including the shadowed cage.
float cage_mask(vec2 p) {
	vec2 q=p-vec2(341.0,70.0);
	float r=2.7+14.7*smoothstep(27.0,66.0,q.y);
	return edge(abs(q.x)-r-1.2)*edge(q.y-100.2+0.009*q.x*q.x)*smoothstep(-1.0,2.0,q.y);
}

vec3 crane(vec2 p,float t) {
	float hit=max(0.0,t-4.32);
	float a=0.115*sin(2.52*elapsed)+0.028*sin(1.11*elapsed+0.5)
		+0.142*sin(3.7*max(t-0.61,0.0))*exp(-0.97*max(t-0.61,0.0))
		-0.18*sin(hit*4.72)*exp(-1.82*hit);
	vec2 pivot=vec2(341.0,70.0);
	vec2 q=pivot+rotate_point(p-pivot,-a);
	vec3 scene=sample_at(p);
	vec3 clean=sample_at(vec2(366.0+0.53*(p.x-321.0),p.y));
	scene=mix(scene,clean,cage_mask(p));
	return mix(scene,sample_at(q),cage_mask(q));
}

vec3 cloth(vec2 p,float t) {
	float centre=p.x<700.0?515.0:1125.0;
	float bottom=p.x<700.0?243.0:213.0;
	float drop=smoothstep(37.0, bottom,p.y);
	float kick=sin(7.5*t)*exp(-1.34*t)+1.27*sin(8.0*max(0.0,t-4.32))*exp(-1.7*max(0.0,t-4.32));
	float ripple=2.12*elapsed-0.034*p.y+0.031*p.x;
	float wave=sin(ripple)+0.43*sin(1.53*ripple+0.52);
	float area=(1.0-smoothstep(31.0,49.0,abs(p.x-centre)))*(1.0-smoothstep(bottom-8.0,bottom+15.0,p.y));
	vec2 q=p+vec2(5.3*wave+15.0*kick,2.9*cos(ripple))*drop*area;
	vec3 fabric=sample_at(q);
	float silk=smoothstep(0.017,0.091,fabric.r-fabric.g);
	return fabric*(1.0+silk*area*drop*(0.26*wave+0.23*kick));
}


// Oak cheeks meet at a fixed nozzle. As the upper arm descends the leather
// pleats contract about the same hinge. All coordinates are in painted pixels.
vec3 bellows(vec2 p,float close_amount) {
	vec3 scene=sample_at(p);
	if(p.y<180.0) { scene=crane(p,age<0.0?0.0:age); }
	vec2 q=p-vec2(261.0,245.0);
	float x=q.x;
	float angle=0.451-0.292*close_amount;
	vec2 end=vec2(261.0,245.0)+rotate_point(vec2(116.0,-4.0),-angle);
	float post=edge(abs(x-15.0)-6.5)*edge(8.0-q.y)*edge(q.y-44.0);
	scene=mix(scene,sample_at(vec2(437.0+x-15.0,208.0+q.y))*1.4,post);
	float hoop=end.y-p.y;
	float cord=abs(p.x-end.x-0.032*hoop);
	float chain=edge(cord-1.42-0.65*sin(hoop*0.93))*edge(-hoop)*smoothstep(32.0,51.0,p.y);
	vec3 link=vec3(0.064,0.048,0.05)+vec3(0.43,0.23,0.08)*smoothstep(0.54,1.0,cos(hoop*0.93))*edge(cord-1.02);
	scene=mix(scene,link,chain);
	float u=clamp(x/92.0,0.0,1.0);
	float bottom=3.8+0.062*x;
	float top=-4.0-(0.486-0.326*close_amount)*x;
	float v=(q.y-top)/max(0.5,bottom-top);
	float inset=1.7+2.1*sin(v*25.13);
	float body=edge(max(max(q.y-bottom,top-q.y),max(4.0-x,x-89.0+inset)));
	vec3 grain=sample_at(vec2(320.0+mod(p.x,51.0),184.0+mod(p.y,13.0)));
	float fold=fract(v*4.0+0.045*sin(x*0.13));
	float ridge=0.22+0.57*smoothstep(0.1,0.71,fold)-0.50*smoothstep(0.73,0.99,fold);
	float fire=0.41+1.25*(1.0-u)+0.55*close_amount;
	vec3 leather=(vec3(0.32,0.126,0.061)+grain*0.56)*ridge*fire;
	leather+=vec3(0.43,0.185,0.055)*smoothstep(0.65,0.72,fold)*(1.0-smoothstep(0.72,0.8,fold))*fire;
	float seam=edge(abs(x-73.0+1.2*ridge)-3.1);
	leather=mix(leather,vec3(0.125,0.077,0.067)*ridge,seam*0.72);
	scene=mix(scene,leather,body);
	float nozzle=edge(max(abs(q.y)-4.0-(x+24.0)*0.205,max(-24.0-x,x-6.0)));
	vec3 brass=vec3(0.41,0.196,0.061)*(0.43+0.56*exp(-0.33*abs(q.y+3.0))+0.82*exp(-0.37*abs(q.y-4.0)));
	brass+=vec3(0.46,0.16,0.045)*edge(abs(x+13.0)-1.6);
	scene=mix(scene,brass,nozzle);
	for(int i=0;i<2;i++) {
		vec2 local=rotate_point(q,i==0?0.451-0.292*close_amount:-0.062);
		float y=local.y+(i==0?4.0:-4.0);
		float span=i==0?124.0:96.0;
		float rail=edge(max(abs(y)-4.3,max(-3.0-local.x,local.x-span)));
		vec3 wood=vec3(0.182,0.084,0.045)+grain*0.87;
		wood*=0.77+0.31*sin(y*1.4+0.015*x);
		wood+=vec3(0.58,0.26,0.081)*edge(abs(y+3.4)-0.6);
		wood*=1.0-0.63*smoothstep(1.6,4.3,y);
		float band=edge(min(abs(local.x-12.0),abs(local.x-88.0))-4.4);
		wood=mix(wood,vec3(0.086,0.074,0.071)+grain*0.73,band);
		wood+=vec3(0.76,0.46,0.19)*edge(length(vec2(min(abs(local.x-12.0),abs(local.x-88.0)),y+1.0))-1.3);
		scene=mix(scene,wood,rail);
	}
	float axle=length(q);
	scene=mix(scene,vec3(0.09,0.059,0.047),edge(axle-8.4));
	scene+=vec3(0.66,0.33,0.12)*(edge(abs(axle-6.5)-0.74)*0.73+edge(length(q+vec2(0.8,1.1))-2.6));
	return scene;
}


void fragment() {
	vec2 p=UV*SIZE;
	float t=max(age,0.0);
	float push=0.5+0.5*sin(elapsed*2.75+smoothstep(0.4,2.95,t)*6.283185);
	float closed=smoothstep(0.02,0.94,push);
	vec3 rgb=sample_at(p);
	float opacity=1.0;
	if(p.x>660.0 && p.x<920.0) {
		if(age>0.0 && age<5.0) {
			rgb=portcullis(p,t);
		} else {
			opacity=0.0;
		}
	} else if(p.x>440.0) {
		rgb=cloth(p,t);
	} else if(p.x>230.0) {
		rgb=bellows(p,closed);
	} else {
		// Transparent additive-looking glow over the existing forge animation.
		float pulse=0.13+0.82*pow(closed,2.0)+0.14*sin(14.7*elapsed);
		float glow=spot((p-vec2(131.0,285.0))/vec2(90.0,72.0));
		glow+=0.95*spot((p-vec2(204.0,279.0))/vec2(42.0,48.0));
		opacity=clamp(pulse*glow*0.43,0.0,0.66)*smoothstep(42.0,62.0,p.x)*(1.0-smoothstep(208.0,230.0,p.x))*(1.0-smoothstep(302.0,317.0,p.y));
		rgb=mix(vec3(1.0,0.30,0.031),vec3(1.0,0.87,0.44),smoothstep(0.18,0.51,rgb.r));
	}
	COLOR=vec4(rgb,opacity);
}
