shader_type canvas_item;
render_mode unshaded;
uniform sampler2D source_plate : filter_linear, repeat_disable;
uniform float elapsed = 0.0;
uniform float age = -1.0;
const vec2 SIZE = vec2(1280.0,720.0);
const vec3 BONE = vec3(0.28,0.75,0.78);

vec3 sample_at(vec2 p) {
	return texture(source_plate,p/SIZE).rgb;
}

float pool(vec2 q) {
	float a = max(1.0-dot(q,q),0.0);
	return a*a;
}

float stroke(vec2 p, vec2 a, vec2 b, float width) {
	vec2 d = b-a;
	float t = clamp(dot(p-a,d)/dot(d,d),0.0,1.0);
	return 1.0-smoothstep(width*0.4,width,length(p-a-d*t));
}

float bell(float t) {
	return smoothstep(0.0,0.23,t)*(1.0-smoothstep(0.4,1.87,t));
}

// The chain pivots at the ceiling. The bowl stays rigid while the
// lighter tongues of flame lean behind its motion.
vec4 lamp(vec2 p, vec2 pivot, vec2 bowl, float radius, float phase) {
	float t = elapsed;
	float a = max(0.0,age);
	float force = sin(5.6*a)*exp(-1.22*a)*(1.0-smoothstep(2.0,3.2,a));
	float swing = 0.019*sin(t*(2.65+phase*0.13)+phase)+0.006*sin(0.91*t+phase);
	swing += (phase>3.0 ? -0.036 : 0.036)*force;
	vec2 v = p-pivot;
	vec2 q = pivot + vec2(cos(swing)*v.x-sin(swing)*v.y,sin(swing)*v.x+cos(swing)*v.y);
	vec2 d = q-bowl;
	float width = radius * clamp(0.10+1.45*(1.0+d.y/bowl.y),0.0,1.0);
	width *= 1.0-0.70*smoothstep(0.52*radius,1.0*radius,d.y);
	float clip_x = 1.0-smoothstep(width+2.0,width+10.0,abs(d.x));
	float cover = clip_x*(1.0-smoothstep(1.46*radius,1.85*radius,d.y));
	float ember = pool((d+vec2(0.0,0.36*radius))/vec2(0.54*radius,0.72*radius));
	ember *= 1.0-smoothstep(-0.53*radius,-0.32*radius,d.y);
	float flicker = sin(t*11.0+d.y*0.19)+0.55*sin(t*17.7+d.y*0.27+d.x*0.15);
	vec2 fire = q+vec2(ember*(2.1*flicker+3.0*cos(t*2.65+phase)),ember*(2.8*flicker+3.0*sin(7.2*t)));
	vec3 color = sample_at(fire);
	float spark = clamp((color.r-color.b)*1.8,0.0,1.0)*ember;
	color += spark*vec3(0.20,0.128,0.04)*(0.32+flicker*0.31+0.8*bell(a));
	return vec4(color,cover);
}

float eyes(vec2 p,vec2 center,float spacing) {
	vec2 d = p-center;
	d.x = abs(d.x)-spacing;
	return pool(d/vec2(1.95,1.55))+0.42*pool(d/vec2(4.5,3.6));
}

// Eye positions follow individual sockets in the approved wall relief.
float choir(vec2 p, bool right) {
	vec2 a = right ? vec2(893,78) : vec2(545,78);
	vec2 b = right ? vec2(917,110) : vec2(528,111);
	vec2 c = right ? vec2(893,155) : vec2(519,155);
	vec2 d = right ? vec2(919,184) : vec2(532,182);
	float t = age - (right ? 0.10 : 0.0);
	float glow = eyes(p,a,3.6)*bell(t-0.37)+eyes(p,b,4.0)*bell(t-0.65);
	glow += eyes(p,c,3.5)*bell(t-0.82)+eyes(p,d,3.6)*bell(t-1.06);
	return glow;
}

void fragment() {
	vec2 p = UV*SIZE;
	vec3 rgb = sample_at(p);
	float opacity = 0.0;
	if (p.x<420.0 || p.x>985.0) {
		vec4 pan;
		if (p.x<200.0) {
			pan = lamp(p,vec2(65.0,0.0),vec2(68.0,177.0),50.0,0.2);
		} else if (p.x<420.0) {
			pan = lamp(p,vec2(350.0,0.0),vec2(353.0,165.0),32.0,2.1);
		} else {
			pan = lamp(p,vec2(1060.0,0.0),vec2(1068.0,134.0),38.0,4.6);
		}
		rgb = pan.rgb;
		opacity = pan.a;
	} else if (age>=0.0) {
		vec3 base = rgb;
		vec3 lit = vec3(0.0);
		if (p.x<570.0 || p.x>860.0) {
			float light = choir(p,p.x>800.0);
			lit = BONE*light*0.88;
		} else {
			vec2 v = p-vec2(718.0,124.0);
			float beat = bell(age);
			float ember = eyes(p,vec2(718.0,124.0),6.2);
			float face = pool(v/vec2(43.0,50.0))*beat;
			float mouth = pool((v-vec2(0.0,16.0))/vec2(7.0,1.7+2.0*beat));
			float glow = pool((abs(v)-vec2(6.0,0.0))/vec2(8.0,5.5));
			lit = BONE*(beat*(ember*1.16+glow*0.44+mouth*0.68)+face*(0.082+base.r*1.57));
			vec2 m = vec2(abs(v.x),v.y);
			float fall = bell(age-0.19-0.0024*max(m.y,0.0));
			float cross = stroke(m,vec2(25.0,25.0),vec2(0.0,44.0),2.3);
			cross += stroke(m,vec2(0.0,44.0),vec2(24.0,62.0),2.3);
			float ribs = pool((v-vec2(0.0,55.0))/vec2(50.0,96.0));
			float seam = stroke(m,vec2(0.0,67.0),vec2(0.0,140.0),1.7);
			lit += BONE*fall*(cross*0.44+ribs*(0.04+1.38*base.r)+seam*0.39);
			float frame = bell(age-0.32-0.0027*max(m.y+65.0,0.0));
			// The two stone mouldings meet in a pointed vault.
			float arc = length(vec2(m.x+18.0,m.y-6.0))-119.0;
			float rim = m.y<6.0 ? arc : m.x-101.0;
			float edge = 1.0-smoothstep(0.2,2.4,abs(rim));
			float wash = 1.0-smoothstep(0.0,20.0,abs(rim));
			float top = smoothstep(10.0,24.0,p.y);
			float lintel = top*(1.0-smoothstep(109.0,115.0,m.x))*(1.0-smoothstep(115.0,141.0,m.y))*frame;
			lit += BONE*lintel*(edge*0.22+wash*(0.055+1.0*base.r));
			float sill = pool((v-vec2(0.0,146.0))/vec2(65.0,14.0));
			lit += BONE*bell(age-0.85)*sill*(0.42+0.21*cos(v.x*0.27+elapsed*1.4));
		}
		opacity = min(1.0,6.0*max(lit.r,max(lit.g,lit.b)));
		rgb = base + lit/max(0.001,opacity);
	}
	COLOR = vec4(rgb,opacity);
}
