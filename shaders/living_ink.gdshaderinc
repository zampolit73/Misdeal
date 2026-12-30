// All landmarks are in pixels of the authored 448 x 274 print.
// Timing belongs to the visible card. No interaction with global time or RNG.
uniform int subject;
uniform float elapsed;
uniform float attention : hint_range(0.,1.);
uniform vec2 tilt;
const vec2 FRAME = vec2(448.,274.);
const vec3 HONEY = vec3(1.,.49,.12);
const vec3 ICE = vec3(.41,.74,1.);
const vec3 CARMINE = vec3(1.,.103,.042);

float mask_at(vec2 d, vec2 size) {
	d /= size;
	return 1.-smoothstep(.018,1.,dot(d,d));
}

float band(vec2 d, vec2 size) {
	return 1.-smoothstep(.36,1.,length(d/size));
}

float pulse(float u, float a, float b, float c, float end_at) {
	return smoothstep(a,b,u)*(1.-smoothstep(c,end_at,u));
}

vec2 turn(vec2 d, float angle) {
	float c = cos(angle);
	float s = sin(angle);
	return mat2(vec2(c,s),vec2(-s,c))*d;
}

// Rigid core, soft falloff at the background. Rotate around a pin rather
// than the centre of the mask (rope, shoulder, crown of a bell, etc.).
vec2 hinge(vec2 p, vec2 pin, vec2 mid, vec2 size, float angle) {
	vec2 d = p-pin;
	return (turn(d,-angle)-d) * (1.-smoothstep(.58,1.,length((p-mid)/size)));
}

vec2 sway(vec2 d, vec2 size, float t) {
	float wave = t*4.13 - .059*d.y - .014*d.x + .57*sin(1.97*t);
	float loose = smoothstep(-.84,.62,d.y/size.y);
	return vec2(9.*sin(wave)+3.*sin(wave*1.77),3.1*cos(wave)) * loose * band(d,size);
}

float grain(vec2 p) {
	vec2 f = fract(p);
	vec2 k = floor(p);
	f = f*f*(3.-2.*f);
	vec4 a = fract(sin(dot(k,vec2(7.,59.))+vec4(0.,7.,59.,66.))*4375.35);
	return mix(mix(a.x,a.y,f.x),mix(a.z,a.w,f.x),f.y);
}

float fog(vec2 p, float t) {
	vec2 q = p*vec2(.016,.049)+vec2(-.42*t,.11*t);
	float f = .6*grain(q)+.27*grain(q*2.13+vec2(.21*t,6.))+.13*grain(q*4.3);
	return smoothstep(.19,.86,f);
}

vec3 breath(vec3 base, vec2 p, vec2 mid, vec2 size, vec3 hue, float t, float k) {
	float m = mask_at(p-mid,size);
	return mix(base,hue,m*fog(p+tilt*vec2(26.,12.),t)*.35*k);
}

float flick(float t) {
	return .59+.205*sin(t*6.35+.7*sin(t*4.71))+.13*sin(t*10.91)+.075*sin(t*17.2);
}

vec3 glow(vec2 d, vec3 hue, float radius, float strength) {
	d /= radius;
	return hue*strength*(exp(-dot(d,d)*2.3)+.235*exp(-dot(d,d)*.32));
}

vec3 light_at(vec2 d, float r, float t) {
	float f = flick(t);
	return glow(d,HONEY,r,f*.56)+glow(d,vec3(1.,.84,.43),r*.25,f*.94);
}

vec3 wink(vec2 d, float cycle) {
	float u = fract(cycle)-.5;
	float a = exp(-u*u*138.);
	vec2 v = turn(d,.31);
	return .76*a*(vec3(1.,.93,.63)*(band(v,vec2(18.,2.1))+band(v,vec2(1.9,10.)))+
			glow(v,HONEY,12.,.76));
}

// Flame bends at its root. Its reflection and illuminated air are derived
// from the same length and flicker, including at the smallest wick scale.
vec3 flame(vec2 d, float s, float t) {
	d /= s;
	if (max(abs(d.x),abs(d.y))>100.) { return vec3(0.); }
	float f = flick(t);
	float h = max(0.,-d.y);
	float width = 1.+h*.055;
	float x = (d.x + width*(sin(.175*h-7.*t)+.82*sin(3.1*t)))*(.78+h*.017);
	float tongue = mask_at(vec2(x,d.y+10.+7.*f),vec2(5.+f*4.,15.+10.*f));
	float tip = mask_at(vec2(x+5.,d.y+5.+4.*f),vec2(3.9,17.*f+4.));
	return light_at(d+vec2(0.,12.),48.,t) + HONEY*(tongue+tip)*.81 +
			vec3(.82,.8,.59)*mask_at(vec2(d.x,d.y+6.),vec2(4.+2.*f,11.+4.*f));
}

vec3 cinders(vec2 d, float t, float spread, vec3 hue) {
	vec3 sum = vec3(0.);
	if (d.y>3. || d.y < -102.*spread || abs(d.x)>67.*spread) { return sum; }
	for (int i=0;i<8;i++) {
		float n = float(i);
		float u = fract(t*(.53+.039*n)+n*.376);
		vec2 at = vec2(14.*sin(3.*n)+u*(36.*cos(7.*n)+9.*sin(8.*u+n)),-u*(56.+6.*n));
		sum += hue*band(d-at*spread,vec2(2.15,3.7))*sin(PI*u);
	}
	return sum;
}

vec2 water(vec2 p, float t) {
	float w = sin(.58*p.y+3.57*t+sin(p.x*.07))+.46*cos(.87*p.y-4.2*t);
	return vec2(1.55*w,.64*cos(1.17*p.y+2.4*t+.036*p.x));
}

vec3 reflection(vec2 d, float t, vec3 hue) {
	float m = mask_at(d,vec2(29.,66.));
	float streak = .5+.5*sin(1.83*d.y+2.6*t+sin(d.x*.203+d.y*.14));
	return hue*m*(.10+.71*pow(streak,6.))*grain(d*vec2(.16,.77));
}

vec3 ripple(vec2 d, float cycle, vec3 hue, float radius) {
	float u = fract(cycle);
	float r = length(d*vec2(1.,3.2));
	// Stones, reflections and broken water interrupt the front.
	float fragments = grain(d*vec2(.12,.4)+vec2(0.,u*1.8));
	float shell = r-(.16+u)*radius + 6.*(fragments-.5)+1.4*sin(.13*d.x+d.y);
	return hue*max(0.,cos(.55*shell)) * exp(-.004*shell*shell) *
		sin(u*PI)*smoothstep(.27,.88,fragments)*(.22+.6*grain(d*vec2(.17,.41)));
}

vec3 shower(vec2 p, float t, float slant) {
	vec2 q = vec2(p.x+slant*p.y,p.y);
	float v = fract(sin(floor(q.x/19.)*31.2)*431.1);
	vec2 b = vec2(mod(q.x,19.)-3.-12.*v,mod(q.y-(167.+95.*v)*t+231.*v,71.)-34.);
	return ICE*band(b,vec2(.96,9.+17.*v))*(.045+.23*v);
}

vec3 glimmer(vec3 ink, vec2 p, vec2 mid, vec2 size, float cycle, vec3 hue) {
	vec2 d = p-mid;
	float u = fract(cycle);
	float x = (d.x+.39*d.y)/size.x - mix(-1.35,1.35,u);
	float sweep = exp(-19.*x*x)*band(d,size)*sin(PI*u);
	return hue*sweep*(.032+smoothstep(.09,.73,ink.r)*.94);
}

vec3 eyes(vec2 d, float separation, vec3 hue, float strength) {
	vec2 q = vec2(abs(d.x)-separation,d.y);
	return strength*(glow(q,hue,5.2,.56)+glow(q,vec3(1.,.74,.33),2.2,.78));
}

// Small physical changes in viewing angle affect distant fog, never the frame.
vec3 sample_print(sampler2D source, vec2 q) {
	return texture(source,clamp(q,vec2(.5),FRAME-.5)/FRAME).rgb;
}

vec3 strike(vec2 d, float clock, vec3 hue) {
	float u = fract(clock)*3.6;
	if (u > 1. || abs(d.x)>98. || abs(d.y)>84.) {return vec3(0.);}
	vec3 color = glow(d,hue,37.,1.-smoothstep(.02,.4,u));
	for (int i=0;i<10;i++) {
		float n = float(i);
		vec2 v = vec2(sin(4.47*n)*93.,-32.-7.3*n);
		vec2 offset = d - v*u - vec2(0.,90.*u*u);
		vec2 a = normalize(v+vec2(0.,180.*u));
		vec2 local = vec2(dot(offset,a),dot(offset,vec2(-a.y,a.x)));
		color += hue*band(local,vec2(6.-3.*u,1.93));
	}
	return color * (1.-smoothstep(.37,.99,u));
}
