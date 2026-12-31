// The original paintings keep their aspect ratio. Landmarks are in the
// shared 448 by 274 UV grid of the card atelier, not projection coordinates.
#include "res://shaders/living_ink.gdshaderinc"
const vec3 SUN = vec3(.98,.74,.36);
const vec3 SKY = vec3(.52,.66,.75);
const vec3 ASH = vec3(.63,.57,.52);

float soft(vec2 p, float x, float y, float w, float h) {
	return band(p-vec2(x,y),vec2(w,h));
}

float limb(vec2 p, vec2 a, vec2 b, float width) {
	vec2 ab = b-a;
	vec2 mid = a + ab*clamp(dot(p-a,ab)/dot(ab,ab),0.,1.);
	return 1.-smoothstep(.38,1.,length(p-mid)/width);
}

// Move the hand with its object. The elbow follows only a fraction of the arc.
vec2 reach(vec2 p, vec2 elbow, vec2 hand, float radius, vec2 delta) {
	vec2 a = hand-elbow;
	float u = clamp(dot(p-elbow,a)/dot(a,a),0.,1.);
	return -delta*limb(p,elbow,hand,radius)*smoothstep(-.16,.96,u);
}

float cue(float cycle) {
	return pulse(fract(cycle),.09,.33,.49,.82);
}

vec2 drape(vec2 d, vec2 span, float t) {
	float hem = smoothstep(-.98,.58,d.y/span.y);
	float air = sin(3.8*t+.06*d.x-.053*d.y)+.47*sin(5.7*t-.1*d.y);
	return vec2(8.1*air,2.35*cos(.065*d.x+t*4.1))*hem*band(d,span);
}

// Water is broken into narrow strips with different glints for each bank.
vec3 current(vec2 p, float t, vec3 hue) {
	float v = sin(p.y*1.93+sin(.15*p.x+2.*t)+2.6*t);
	float sine = max(v,0.);
	float foam = smoothstep(.38,.91,grain(p*vec2(.095,.68)+vec2(-.68*t,.26*t)));
	return hue*sine*sine*foam*.66;
}

vec3 plume(vec2 p, vec2 vent, vec2 drift, float t, vec3 hue, float width) {
	float rise = (vent.y-p.y)/drift.y;
	float s = clamp(rise,0.,1.);
	float path = vent.x - drift.x*s + sin(2.6*t-8.*s)*width*.23;
	float v = 1.-smoothstep(.02,1.,abs(p.x-path)/(width*(.28+.86*s)));
	float n = grain(vec2((p.x-path)*.082, .044*p.y+1.17*t));
	return hue*(n*.76+.24)*pulse(s,0.,.2,.39,1.)*v;
}

// Small wind-borne leaves tumble around their stems. Depth is set per clump.
vec3 leaves(vec2 p, vec2 branch, float t, float side, float reach_x) {
	vec3 result = vec3(0.);
	if (p.y<branch.y-5. || p.y>branch.y+187.) {return result;}
	for (int i=0;i<6;i++) {
		float f = float(i);
		float u = fract(t*(.254+.023*f)+.381*f);
		float phase = 13.*u+4.1*f;
		vec2 at = branch + vec2(side*(reach_x*u+36.*sin(f*9.)+18.*sin(phase)),168.*u+9.*sin(phase*.68));
		vec2 d = turn(p-at,phase);
		float v = band(d,vec2(1.05+1.8*abs(sin(phase)),3.2+1.5*cos(f)));
		result += mix(vec3(.39,.12,.04),SUN,.52+.49*cos(phase))*v*sin(PI*u);
	}
	return result;
}

vec3 coal(vec2 d, float size, float t) {
	return flame(d,size,t) + .68*cinders(d,t,size,HONEY);
}

vec3 grade_road(vec3 ink, vec3 light, vec2 p, float t, float power) {
	// Neutral outdoor light. A sunlit patch drifts across the ground only.
	float patch = .5+.5*sin(p.x*.018+p.y*.011-t*1.48);
	return ink*(1.+(.052*patch-.024)*smoothstep(91.,241.,p.y)) + light*power;
}
