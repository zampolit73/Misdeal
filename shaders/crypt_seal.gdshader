shader_type canvas_item;

// Coordinates on the unmodified, lossless 1280 x 720 Crypt Guard V4 painting.
// Time is advanced only by the encounter. All four chain ends stay pinned.
uniform sampler2D source_plate : filter_linear, repeat_disable;
uniform float elapsed = 0.0;
uniform float strike_at = -10.0;

const vec2 CENTER = vec2(972.5, 191.5);
const vec3 FROST = vec3(0.21, 0.64, 1.0);

vec3 paint(vec2 p) {
	return texture(source_plate,p/vec2(1280.0,720.0)).rgb;
}

float seed(vec2 p) {
	vec3 a = fract(p.xyx * vec3(0.1031,0.1030,0.0973));
	a += dot(a, a.yzx + 33.33);
	return fract((a.x + a.y) * a.z);
}

float mist(vec2 p) {
	vec2 i = floor(p);
	vec2 f = smoothstep(vec2(0.0),vec2(1.0),fract(p));
	return mix(mix(seed(i),seed(i+vec2(1,0)),f.x),
		mix(seed(i+vec2(0,1)),seed(i+vec2(1,1)),f.x),f.y);
}

float falloff(float radius, float dist) {
	return 1.0 - smoothstep(0.0,radius,dist);
}

// The upper links run a little steeper than the lower pair.
// Each tether carries the recoil from the central boss to the jamb.
vec3 seal(vec3 original, vec2 p, float t) {
	vec2 d = p-CENTER;
	float radius = length(d);
	float disk = 1.0-smoothstep(51.0,59.0,radius);
	float span = clamp((abs(d.x)-44.0)/81.0,0.0,1.0);
	float pitch = d.y < 0.0 ? 0.65 : 0.54;
	float line = abs(abs(d.y)-(19.0+pitch*(abs(d.x)-44.0)));
	float links = (1.0-smoothstep(9.0,17.0,line))*smoothstep(39.0,49.0,abs(d.x));
	float lag = max(0.0,t-0.125*span);
	float swing = sin(23.0*t)*exp(-5.7*t);
	float wave = sin(33.0*lag)*exp(-5.4*lag)*sin(span*3.14159);
	vec2 shift = vec2(-d.y,d.x)*0.045*swing + vec2(0.0,-5.6*swing);
	vec2 bend = vec2(-pitch*sign(d.x*d.y),1.0)*6.8*wave;
	vec2 delta = mix(links*(shift*(1.0-span)+bend),shift,disk);
	vec2 q = p-delta;
	vec3 c = (disk+links > 0.0) ? paint(q) : original;
	vec2 local = q-CENTER;
	float r = length(local);
	float wake = smoothstep(0.0,0.095,t)*(1.0-smoothstep(0.24,1.04,t));

	// A narrow leak through the existing seam, interrupted by the solid seal.
	float seam = abs(d.x-1.1);
	float reach = smoothstep(0.0,0.26,t)*145.0;
	float leak = smoothstep(50.0,56.0,r)*falloff(26.0,max(0.0,abs(d.y)-reach-50.0));
	leak *= smoothstep(4.0,62.0,p.y)*(1.0-smoothstep(306.0,315.0,p.y));
	float crack = falloff(3.6,seam) + 0.30*falloff(22.0,seam) + 0.087*falloff(68.0,seam);
	c += 0.85*FROST*leak*crack*wake*(0.7+0.42*mist(vec2(3.0,p.y*0.081-t*5.0)));

	// Highlight existing metal edges, without drawing replacement links.
	float ridge = smoothstep(0.065,0.4,c.r);
	float run = falloff(0.132,abs(t-0.085-0.25*span));
	float rim = falloff(7.0,abs(r-48.0));
	c += FROST*ridge*(0.82*links*run + (rim*0.62+0.12*disk)*wake);
	if (r < 40.0) {
		vec2 eye = local - vec2(local.x < 0.0 ? -8.4 : 8.4, 7.0);
		eye.y += 0.16*eye.x*sign(local.x);
		float socket = length(eye/vec2(6.9,3.7));
		float shine = falloff(1.24,socket);
		float halo = falloff(21.0,length(eye));
		float light = wake*(0.92+0.08*sin(31.0*t));
		c += FROST*light*(0.32*halo+1.21*shine);
		c += vec3(0.81,0.94,1.0)*light*falloff(2.9,length(eye));
	}
	// Grit drops from the fastenings, under gravity, and fades before the steps.
	if (abs(d.x) < 116.0 && p.y > 125.0) {
		for (int i=0;i<12;i++) {
			float n = float(i);
			float k = seed(vec2(n,9.0));
			float a = max(0.0,t-k*0.13);
			float side = mod(n,2.0)*2.0-1.0;
			float y = mod(floor(n*0.5),2.0)*2.0-1.0;
			vec2 chip = vec2(side*44.0,y*20.0) + vec2(side*(32.0+k*83.0)*a, (82.0+k*59.0)*a*a*2.4-116.0*k*a);
			float speck = falloff(1.0+1.32*k,length(d-chip));
			c += mix(vec3(1.0,0.61,0.23),FROST,k)*speck*falloff(0.68,a)*smoothstep(0.0,0.03,a);
		}
	}
	return c;
}

// Moving shafts stay inside the existing breach in the roof. Dust descends
// independently of the slower, horizontal currents in the aisle.
vec3 nave(vec3 c, vec2 p, float t) {
	float axis = p.x-0.57*p.y-201.0;
	float cone = falloff(58.0+0.19*p.y,abs(axis))*smoothstep(12.0,60.0,p.y)*falloff(264.0,max(0.0,p.y-42.0));
	if (cone > 0.0) {
		float streak = mist(vec2(axis*0.072-0.43*t,0.19*t));
		float beam = cone*(streak-0.34);
		c *= 1.0+0.52*beam;
		c += FROST*0.22*beam;
		vec2 air = p-vec2(6.0*t+3.0*sin(p.y*0.051+t),11.0*t);
		vec2 cell = floor(air/19.0);
		vec2 center = vec2(seed(cell),seed(cell+3.0))*14.0+2.5;
		float mote = falloff(1.62,length(mod(air,19.0)-center));
		c += vec3(0.62,0.81,1.0)*cone*mote*(0.62+0.36*sin(t*2.0+center.x));
	}
	if (p.y > 243.0 && p.y < 324.0) {
		float bank = falloff(31.0,abs(p.y-294.0-5.0*sin(p.x*0.026+t)));
		float depth = smoothstep(150.0,208.0,p.x)*(1.0-smoothstep(562.0,610.0,p.x));
		float rock = smoothstep(0.065,0.24,c.b);
		float vapor = mist(p*vec2(0.017,0.089)-vec2(0.44*t,0.09*t));
		float curl = mist(p*vec2(0.047,0.13)+vec2(0.31*t,0.16*t));
		c += vec3(0.18,0.32,0.48)*bank*depth*rock*(vapor+0.6*curl-0.48);
	}
	return c;
}

vec3 candles(vec3 c, vec2 p, vec2 center, float spread, float t, float gust) {
	vec2 q = p-center;
	float mask = falloff(spread,length(q))*(1.0-smoothstep(333.0,350.0,p.y));
	if (mask > 0.0) {
		float f = t+center.x;
		float flutter = 0.13*sin(f*6.3)+0.087*sin(f*12.2)+0.046*sin(f*19.3);
		float flame = smoothstep(0.56,0.96,c.r)*smoothstep(0.22,0.65,c.g);
		flame *= 1.0-smoothstep(2.0,14.0,abs(q.y));
		vec2 lean = vec2(1.7*sin(8.0*f+0.13*p.x)+2.45*gust,6.0*flutter);
		c = mix(c,paint(p+lean),flame*mask);
		c *= 1.0 + (flutter-0.21*abs(gust))*mask;
	}
	return c;
}

void fragment() {
	vec2 p = UV*vec2(1280.0,720.0);
	vec3 c = COLOR.rgb;
	float age = elapsed-strike_at;
	if (p.y < 350.0) {
		if (p.x > 116.0 && p.x < 620.0) {
			c = nave(c,p,elapsed);
		}
		if (p.x > 832.0 && p.x < 1112.0 && p.y < 316.0 && age >= 0.0 && age < 1.1) {
			c = seal(c,p,age);
		}
		float gust = smoothstep(0.045,0.16,age)*(1.0-smoothstep(0.16,0.53,age));
		if (p.x > 682.0 && p.x < 775.0 && p.y < 272.0) {
			float hem = smoothstep(24.0,234.0,p.y)*(1.0-smoothstep(242.0,270.0,p.y));
			hem *= 1.0-smoothstep(26.0,38.0,abs(p.x-732.0));
			float wind = elapsed*2.85-0.041*p.y+0.04*p.x;
			vec2 fold = vec2(4.9*sin(wind)+1.6*cos(wind*2.3)+5.2*gust,2.0*cos(wind+0.088*p.x));
			c = paint(p+hem*fold)*(1.0+0.14*hem*sin(0.216*p.x+wind));
		}
		if (p.x < 187.0) {
			c = candles(c,p,vec2(53.0,240.0),92.0,elapsed,0.0);
			c = candles(c,p,vec2(127.0,311.0),54.0,elapsed,0.0);
		} else if (p.x > 605.0 && p.x < 863.0) {
			c = candles(c,p,vec2(693.0,254.0),70.0,elapsed,gust);
			c = candles(c,p,vec2(786.0,230.0),73.0,elapsed,gust);
		} else if (p.x > 1075.0) {
			c = candles(c,p,vec2(1182.0,158.0),78.0,elapsed,-gust);
			c = candles(c,p,vec2(1147.0,232.0),70.0,elapsed,-gust);
			c = candles(c,p,vec2(1196.0,297.0),50.0,elapsed,-gust);
		}
	}
	COLOR.rgb = c;
}
