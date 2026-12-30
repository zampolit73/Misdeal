shader_type canvas_item;
render_mode unshaded;

// Three isolated regions on the original Dead Pasture plate. No TIME or combat RNG.
uniform sampler2D source_plate : filter_linear, repeat_disable;
uniform float elapsed = 0.0;
uniform float warning = 0.0;
uniform float rush_age = -1.0;
const vec2 PLATE = vec2(1280.0,720.0);

float ease(vec2 q) {
	return 1.0 - smoothstep(0.0,1.0,dot(q,q));
}

float grain(vec2 p) {
	vec3 q = fract(p.xyx*vec3(0.1031,0.11369,0.13787));
	q += dot(q,q.yzx+19.19);
	return fract((q.x+q.y)*q.z);
}

float vapor(vec2 p) {
	vec2 cell = floor(p);
	vec2 f = smoothstep(vec2(0.0),vec2(1.0),fract(p));
	return mix(mix(grain(cell),grain(cell+vec2(1.0,0.0)),f.x),
		mix(grain(cell+vec2(0.0,1.0)),grain(cell+vec2(1.0)),f.x),f.y);
}

// Pivot in the metal link. The crop returns to the plate in the open sky around it.
vec3 swing(vec2 p, vec2 pivot, float radians_local, vec2 extent) {
	vec2 q = p-pivot;
	float rim = max(abs(q.x)/extent.x, q.y/extent.y);
	float a = radians_local*smoothstep(0.0,6.0,q.y)*(1.0-smoothstep(0.74,1.0,rim));
	float c = cos(a);
	float s = sin(a);
	vec2 uv = pivot+vec2(c*q.x+s*q.y,-s*q.x+c*q.y);
	return texture(source_plate,uv/PLATE).rgb;
}

vec3 hearth(vec2 p, vec3 rgb, float t, float wind) {
	vec2 q = p-vec2(144.0,284.0);
	float light = ease(q/vec2(77.0,65.0));
	float flame = ease(q/vec2(21.0,49.0))*smoothstep(1.0,21.0,-q.y);
	float gust = sin(t*7.4+q.y*0.18)+0.46*sin(15.2*t-q.y*0.2);
	vec2 bend = vec2(4.7*gust-wind*6.0,6.4*sin(t*8.3+q.x*0.27));
	rgb = texture(source_plate,(p+flame*bend)/PLATE).rgb;
	float heat = 0.17*sin(6.7*t)+0.09*sin(11.5*t+0.5)+0.07*cos(17.6*t);
	rgb += (rgb+vec3(0.36,0.12,0.01))*light*(heat+0.19*wind)*vec3(1.0,0.72,0.40);
	for(int i=0;i<6;i++) {
		float n = float(i);
		float f = fract(0.57*t+0.161*n);
		vec2 path = vec2(3.2*n-9.0+sin(6.8*f+3.5*n)*8.0+f*(12.0+wind*12.0),-9.0-f*(42.0+7.0*n));
		rgb += vec3(0.92,0.48,0.13)*ease((q-path)/vec2(1.1,2.0))*sin(3.14159*f);
	}
	return rgb;
}

vec3 moonlight(vec2 p,vec3 rgb,float t,float wind) {
	// Thin, faster wisps cross the lunar disc over a slower bank of cloud.
	vec2 moon = p-vec2(820.0,95.0);
	vec2 uv = (p-vec2(24.0*t,3.0*t))/vec2(91.0,21.0);
	uv.y += 0.42*vapor(uv*vec2(3.4,1.3)+0.18*t);
	float n = 0.54*vapor(uv)+0.27*vapor(uv*2.33+vec2(-0.4*t,0.0))+0.13*vapor(uv*5.1)+0.06*vapor(uv*10.7);
	float bank = sin(p.y*0.082+p.x*0.013-0.86*t)*0.11;
	float mass = smoothstep(0.29,0.79,n+bank);
	float moon_mask = ease(moon/vec2(194.0,104.0))*smoothstep(0.13,0.47,rgb.b);
	float veil = moon_mask*mass*(0.73-0.49*wind);
	rgb = mix(rgb, vec3(0.095,0.157,0.25)+0.06*n,veil);
	// Use the native silver lining and spare the black branches silhouetted in front.
	rgb += vec3(0.14,0.18,0.21)*moon_mask*(1.0-mass)*(0.45+0.61*wind);
	return rgb;
}

vec3 low_mist(vec2 p, vec3 rgb, float t, float wind, float age) {
	float bank = 233.0-0.00022*(p.x-704.0)*(p.x-704.0);
	float depth = p.y-bank;
	float area = ease(vec2((p.x-710.0)/355.0,depth/52.0));
	if (area>0.0) {
		vec2 flow = vec2(p.x-18.0*t,depth+sin(0.026*p.x-0.95*t)*3.0);
		float mist = vapor(flow/vec2(64.0,8.0))+0.43*vapor((flow-vec2(t*25.0,0.0))/vec2(28.0,5.0));
		float trail = smoothstep(0.47,1.15,mist+0.14*cos(0.24*depth+0.014*p.x-1.5*t));
		float lane = abs(p.x-720.0);
		float sweep = ease(vec2((lane-285.0*age)/92.0,(depth-11.0)/31.0))*smoothstep(0.0,0.18,age);
		float mask = area*smoothstep(0.075,0.29,rgb.b);
		rgb = mix(rgb,vec3(0.56,0.68,0.81),mask*trail*(0.32+0.21*wind+0.38*sweep));
		rgb += vec3(0.085,0.124,0.15)*mask*wind*ease(vec2(lane/204.0,depth/43.0));
	}
	return rgb;
}

void fragment() {
	vec2 p = UV*PLATE;
	vec3 rgb = texture(source_plate,UV).rgb;
	float t = elapsed;
	float a = max(0.0,rush_age);
	float pulse = smoothstep(0.0,0.14,a)*(1.0-smoothstep(0.14,1.4,a));
	float wind = min(1.0,warning+0.92*pulse);
	if (p.x<255.0) {
		rgb = hearth(p,rgb,t,wind);
	} else if (p.x>=1086.0) {
		float arc = sin(2.52*t+1.7)*0.09+0.022*sin(4.7*t)+0.096*sin(4.2*a)*exp(-1.4*a);
		rgb = swing(p,vec2(1148.0,119.0),arc,vec2(40.0,103.0));
		vec2 lamp = p-vec2(1148.0-50.0*sin(arc),170.0);
		float flicker = 0.09*cos(6.6*t)+0.08*sin(11.0*t);
		rgb += vec3(1.0,0.57,0.21)*ease(lamp/vec2(57.0,60.0))*(0.03+flicker+0.16*wind);
	} else {
		if (p.x<430.0 && p.y>104.0 && p.y<240.0) {
			float phase = (p.y-130.0)/100.0;
			float cloth = ease((p-vec2(364.0,191.0))/vec2(50.0,49.0))*smoothstep(0.11,0.69,phase);
			float fold = sin(4.8*t-phase*6.4)+0.42*sin(8.2*t-phase*13.0);
			vec2 warp = vec2(4.8*fold-6.0*wind,3.8*fold+6.0*wind);
			rgb = texture(source_plate,(p+cloth*warp)/PLATE).rgb;
			if (abs(p.x-371.0)<31.0 && p.y<171.0) {
				float arc = 0.068*sin(3.46*t)+0.018*sin(6.1*t)+0.125*warning;
				arc += 0.305*sin(7.7*a)*exp(-1.32*a);
				vec3 bell = swing(p,vec2(371.0,111.0),arc,vec2(31.0,60.0));
				rgb = mix(rgb,bell,1.0-smoothstep(0.84,1.0,max(abs(p.x-371.0)/31.0,abs(p.y-139.0)/32.0)));
				float bronze = smoothstep(0.026,0.16,rgb.r-rgb.b);
				rgb += bronze*vec3(0.46,0.25,0.06)*wind*ease((p-vec2(371.0,139.0))/vec2(25.0,22.0));
			}
		}
		if (p.x>626.0 && p.x<1015.0 && p.y<200.0) {
			rgb = moonlight(p,rgb,t,wind);
		}
		if (p.y>150.0 && p.y<290.0) {
			rgb = low_mist(p,rgb,t,wind,a);
		}
		// Catch the revealed moon only in the existing brook, above the fence opening.
		vec2 water = (p-vec2(773.0,291.0))/vec2(36.0,25.0);
		float ripple = sin(p.y*0.94+t*5.7+sin(0.3*p.x+t));
		rgb += ease(water)*smoothstep(0.22,0.50,rgb.b)*vec3(0.12,0.16,0.19)*(ripple+wind);
	}
	COLOR = vec4(rgb,1.0);
}
