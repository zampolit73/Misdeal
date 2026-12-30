shader_type canvas_item;

// Firing Square V1 painting. The battle owns time, even for brief gusts.
uniform sampler2D source_plate : filter_linear, repeat_disable;
uniform sampler2D region_mask : filter_linear, repeat_disable;
uniform float elapsed = 0.0;
uniform float left_shot = -10.0;
uniform float right_shot = -10.0;
uniform float crossfire_start = -10.0;
const vec2 SIZE_PX = vec2(1280.0,720.0);

float seed_at(vec2 p) {
	vec3 v = fract(vec3(p.xyx) * vec3(0.1031,0.11369,0.13787));
	v += dot(v,v.yzx+19.19);
	return fract((v.x+v.y)*v.z);
}

float cloud(vec2 p) {
	vec2 cell = floor(p);
	vec2 u = fract(p);
	u = u*u*(3.0-2.0*u);
	return mix(mix(seed_at(cell),seed_at(cell+vec2(1,0)),u.x),
		mix(seed_at(cell+vec2(0,1)),seed_at(cell+vec2(1,1)),u.x),u.y);
}

float pool(vec2 p, vec2 span) {
	vec2 q = p/span;
	return exp(-dot(q,q));
}

float impulse(float age) {
	return smoothstep(0.0,0.12,age)*(1.0-smoothstep(0.12,0.94,age));
}

// Pinned top seam, travelling fold, and a heavier lag in the torn tails.
vec3 standard(vec3 c,vec2 p,vec4 cut,float phase,float gust) {
	float u = (p.x-cut.x)/cut.z;
	float h = (p.y-cut.y)/cut.w;
	if (abs(u)<1.0 && h>0.0 && h<1.0) {
		float grip = smoothstep(0.015,0.42,h)*(1.0-smoothstep(0.77,1.0,h));
		float edge = (1.0-smoothstep(0.53,1.0,abs(u)))*grip;
		float bend = elapsed*1.86+phase-h*5.8+0.55*sin(elapsed*0.94);
		float fold = u*5.0+h*3.0-2.6*elapsed+phase;
		vec2 shift = vec2(cut.z*(0.155*sin(bend)+0.044*sin(fold)-0.115*gust),
			1.4*sin(fold+0.5)+1.9*sin(bend*1.7));
		vec3 cloth = texture(source_plate,(p+shift*edge)/SIZE_PX).rgb;
		float red = smoothstep(0.028,0.145,cloth.r-cloth.b);
		cloth *= 1.0 + (0.23*cos(fold) + 0.12*sin(bend))*edge;
		cloth.r += edge*red*(0.070+0.049*cos(fold));
		c = mix(c,cloth,smoothstep(0.0,0.08,edge));
	}
	return c;
}

// Only the hanging cage and the chain below the ironwork move.
vec3 cage(vec3 c,vec2 p,vec4 bounds,float phase,float gust) {
	vec2 q = p-bounds.xy;
	if (abs(q.x)<bounds.z && q.y>0.0 && q.y<bounds.w) {
		float weight = (1.0-smoothstep(0.68,1.0,abs(q.x)/bounds.z))*
			smoothstep(0.0,9.0,q.y)*(1.0-smoothstep(bounds.w-16.0,bounds.w,q.y));
		float a = 0.043*sin(elapsed*3.13+phase)+0.018*sin(elapsed*2.56+phase)+0.024*gust;
		vec2 uv = (bounds.xy+mat2(vec2(cos(a),sin(a)),vec2(-sin(a),cos(a)))*q)/SIZE_PX;
		c = mix(c,texture(source_plate,uv).rgb,weight);
	}
	return c;
}

vec3 fire(vec3 c,vec2 uv,vec2 q,float t,float gust) {
	float flick = 0.54*sin(t*5.3)+0.30*sin(t*8.7)+0.16*sin(t*13.7);
	if (abs(q.x)<36.0 && q.y<0.0 && q.y> -61.0) {
		float w = smoothstep(0.0,24.0,-q.y)*(1.0-smoothstep(14.0,33.0,abs(q.x)))*
			(1.0-smoothstep(43.0,61.0,-q.y));
		vec2 offset = vec2(5.0*sin(6.7*t+q.y*0.14)-7.0*gust,5.0+6.0*flick+10.0*gust+4.0*sin(q.x*0.53+t*7.3));
		vec3 flame = texture(source_plate,uv + offset*w/SIZE_PX).rgb;
		c = mix(c,flame,smoothstep(0.58,0.86,max(c.r,flame.r))*w);
	}
	c += vec3(0.25,0.095,0.021)*(0.52+0.35*flick+gust)*pool(q+vec2(0,23),vec2(61,67))*smoothstep(0.065,0.41,c.r);
	if (q.y<0.0 && q.y> -122.0 && abs(q.x)<60.0) {
		for(int i=0;i<7;i++){
			float n=float(i);
			float life=fract(t*(0.56+n*0.048)+n*0.321);
			vec2 ember=vec2(sin(n*34.0)*11.0+life*(17.0+10.0*sin(t*3.1+n)), -12.0-life*(61.0+n*7.0));
			c+=vec3(0.94,0.48,0.13)*pool(q-ember,vec2(1.15,2.3))*(1.0-life)*(0.7+gust);
		}
	}
	return c;
}

// Each reflection follows its own brazier. The paving joints never shift.
vec3 wet_stone(vec3 c,vec2 p,float flash) {
	float depth = smoothstep(428.0,604.0,p.y);
	float face = smoothstep(0.038,0.146,c.r+c.b);
	float lane = smoothstep(80.0,170.0,p.x-0.44*(p.y-450.0))*(1.0-smoothstep(1080.0,1210.0,p.x+0.60*(p.y-450.0)));
	float damp = cloud(p*vec2(0.016,0.074));
	float grain = cloud(p*vec2(0.049,0.36));
	float wet = smoothstep(0.26,0.77,damp*0.58+grain*0.42);
	float glint = 0.51+0.41*sin(2.7*elapsed+p.y*0.54+5.0*damp);
	float dx = (damp-0.5)*37.0+(grain-0.5)*18.0;
	float blue = pool(vec2(p.x-301.0+dx*1.6,p.y-463.0),vec2(102.0+depth*100.0,222.0));
	float orange = 0.0;
	for(int i=0;i<3;i++){
		float x = i==0 ? 652.0 : (i==1 ? 828.0 : 1084.0);
		float offset = p.x-x+dx+(p.y-437.0)*(0.04+0.00017*(x-645.0));
		float flame = 0.9+0.22*sin(5.3*(elapsed+float(i)*1.41))+0.18*glint+flash*0.52;
		orange += flame*pool(vec2(offset,p.y-447.0),vec2(19.0+depth*47.0,154.0));
	}
	vec3 sheen = vec3(0.20,0.32,0.46)*blue*(0.78+0.30*glint)+vec3(0.56,0.237,0.061)*orange;
	vec3 stone = c*vec3(0.84,0.91,1.0)*(0.93+0.18*wet);
	stone += (sheen*(0.12+wet*0.57)+vec3(0.034,0.056,0.082)*wet)*face;
	// Shallow elliptical ripples, restricted to the reflected light on stone.
	vec2 grid = p/vec2(61.0,21.0);
	float key = seed_at(floor(grid));
	float age = fract(elapsed*(0.55+key*0.69)+key*21.0);
	vec2 ring = (fract(grid)-vec2(0.32+0.34*key,0.5))*vec2(61.0,81.0);
	float ripple = 1.0-smoothstep(0.2,1.95,abs(length(ring)-sqrt(age)*16.0));
	stone += (sheen+vec3(0.09))*ripple*(1.0-age)*(1.0-age)*face*0.56;
	return mix(c,stone,lane*smoothstep(433.0,464.0,p.y));
}

// The second formation startles the birds from the distant crenellations.
// Wing strokes lag at the tips, briefly folding on the upstroke.
float rooks(vec2 p,float t) {
	if (t<0.0 || t>4.6 || p.x<171.0 || p.x>476.0 || p.y>266.0) {
		return 0.0;
	}
	float flock = 0.0;
	for (int i=0;i<7;i++) {
		float n = float(i);
		float a = max(0.0,t-0.131*n);
		float v = fract(n*0.618+0.13);
		float lift = a*a/(a+0.28);
		vec2 start = vec2(245.0+v*126.0,249.0+v*20.0);
		vec2 flight = vec2(a*(35.0-23.0*v)-16.0*a*a+sin(a*3.0+n)*5.0, -lift*(87.0+v*26.0));
		vec2 d = (p-start-flight)/(0.59+0.43*v+0.11*a);
		if (abs(d.x)<13.0 && abs(d.y)<14.0) {
			float phase = a*(23.0-5.7*v)+n*3.2;
			float span = abs(d.x)/(9.7+1.7*cos(phase));
			float elbow = -sin(3.14*min(1.0,span))*2.9;
			float tip = 7.6*span*sin(phase-span*0.83);
			float bank = d.x*(0.24*sin(2.8*a+n)-0.13);
			float wing = 1.0-smoothstep(0.1,1.0,abs(d.y-elbow-tip-bank)-1.45*(1.0-span));
			float body = 1.0-smoothstep(0.56,1.0,length(d/vec2(1.8,3.0)));
			float bird = max(body,wing*(1.0-smoothstep(0.86,1.0,span)));
			flock = max(flock,bird*smoothstep(0.0,0.34,a)*(1.0-smoothstep(2.85,3.38,a)));
		}
	}
	return flock;
}

void fragment(){
	vec2 p = UV*SIZE_PX;
	vec3 c = texture(source_plate,UV).rgb;
	float l = impulse(elapsed-left_shot);
	float r = impulse(elapsed-right_shot);
	float wave = impulse((elapsed-crossfire_start)*0.56);
	float gust = max(wave,0.7*r);
	if (p.y>433.0) {
		c = wet_stone(c,p,gust);
	} else {
		vec4 mask=texture(region_mask,UV);
		if (p.x<530.0 && p.y<237.0) {
			float veil = cloud(p*vec2(0.009,0.032)-vec2(elapsed*0.21,0.0));
			float gap = pool(p-vec2(302.0,80.0),vec2(108.0,96.0));
			c += vec3(0.09,0.17,0.25)*gap*(0.87-veil);
			c *= 1.0-gap*0.34*smoothstep(0.53,0.85,veil);
		}
		if (p.y>240.0 && p.x<560.0){
			float fog = cloud(vec2(p.x*0.012-elapsed*0.35,p.y*0.054));
			float wisp = cloud(vec2(p.x*0.028-elapsed*0.63,p.y*0.091));
			float drift = pool(p-vec2(300.0,393.0),vec2(157.0,39.0));
			float air = mask.g*0.28+drift*(0.34+0.18*wave);
			c=mix(c,vec3(0.38,0.47,0.56),air*(0.28+0.56*fog+0.26*wisp)*smoothstep(0.0,25.0,433.0-p.y));
		}
		if(p.x>570.0 && p.y<335.0) {
			c=standard(c,p,vec4(638,128,23,190),1.6,gust);
			c=standard(c,p,vec4(882,30,40,303),0.1,gust);
			c=standard(c,p,vec4(1197,1,44,304),-1.5,gust);
			c=cage(c,p,vec4(752,196,29,118),0.35,gust);
			c=cage(c,p,vec4(993,154,26,141),1.22,gust);
			c=cage(c,p,vec4(1075,126,25,169),2.74,gust);
		}
		c=standard(c,p,vec4(86,223,23,151),2.4,l);
		c=standard(c,p,vec4(219,242,16,135),1.7,l);
		c+=vec3(0.21,0.084,0.016)*pool(p-vec2(135,353),vec2(67,97))*(0.33+0.13*sin(elapsed*3.71)+0.98*l+0.68*wave);
		c*=1.0+mask.b*0.058*sin(elapsed*5.7+p.x*0.032);
		if (p.x>520.0 && p.y>195.0) {
			c=fire(c,UV,p-vec2(652,346),elapsed,gust);
			c=fire(c,UV,p-vec2(826,340),elapsed+1.41,gust);
			c=fire(c,UV,p-vec2(1084,332),elapsed+2.82,gust);
		}
	}
	c=mix(c,vec3(0.032,0.040,0.055),rooks(p,elapsed-crossfire_start));
	COLOR=vec4(c,1.0);
}
