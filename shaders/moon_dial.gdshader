shader_type spatial;
render_mode cull_disabled;

// Local XZ keeps all incisions fixed to the die, including during extraction.
uniform int band;
uniform float radius;
uniform vec3 origin;
uniform float reveal;
uniform float awake;
uniform float scorch;
uniform float warmth;
varying vec3 pos;
varying float above;
varying float top_face;

void vertex() {
	pos = VERTEX;
	top_face = abs(NORMAL.y);
	above = (MODEL_MATRIX * vec4(VERTEX,1.0)).y-origin.y;
}
float dust(vec2 p) {
	vec3 a = fract(vec3(p.xyx)*vec3(0.123,0.115,0.133));
	a += dot(a,a.yzx+34.7);
	return fract((a.x+a.y)*a.z);
}
float line(float x, float half_width, float aa) {
	return 1.0-smoothstep(half_width,half_width+aa,abs(x));
}
float star(vec2 p, float aa) {
	p = abs(p);
	return 1.0-smoothstep(0.0,aa,sqrt(p.x)+sqrt(p.y)-0.37);
}
void fragment() {
	vec2 p = pos.xz / radius;
	float r = length(p);
	float a = atan(p.y,p.x+0.00001);
	float grit = dust(floor(p*127.0));
	float grain = dust(floor(p*43.0));
	float edge = reveal*1.86-0.25-above+0.115*(grain-0.5)+0.51*smoothstep(0.84,1.0,reveal);
	float burn = 1.20-2.48*scorch-p.y+0.125*(grain-0.5)+0.09*(grit-0.5);
	if (edge<0.0 || burn<0.0) discard;
	float aa = clamp(fwidth(r)*0.9,0.004,0.032);
	float silver = 0.0;
	float gold = 0.0;
	float glow = 0.0;
	vec3 alloy = vec3(0.078,0.107,0.13);
	if (band==0) {
		// Eight lunar phases. Project a lit hemisphere into each circular cell.
		float octant = a*1.27323954;
		float sector = floor(octant+0.5);
		vec2 q = vec2(fract(octant+0.5)-0.5,(r-0.884)*1.45);
		float ring = length(q);
		float phase = sector*0.78539816;
		vec2 face = q/0.102;
		float z = sqrt(max(0.0,1.0-dot(face,face)));
		float terminator = face.x*sin(phase)+z*cos(phase);
		silver = smoothstep(-0.1,0.12,terminator)*(1.0-smoothstep(0.089,0.103,ring));
		gold = line(ring-0.115,0.004,aa)+line(r-0.975,0.004,aa)+line(r-0.791,0.004,aa);
		float ticks = abs(fract(12.0*octant+0.5)-0.5)*0.084;
		gold += line(ticks,0.003,aa)*line(r-0.882,0.021+0.043*step(0.89,cos(a*32.0)),aa)*smoothstep(0.13,0.16,abs(q.x));
		glow = silver*(0.43+0.57*awake);
		alloy = vec3(0.156,0.109,0.068);
	} else if (band==1) {
		// Thirteen lozenges alternating with recessed points.
		float house = a*2.06901426;
		float x = abs(fract(house+0.5)-0.5)*0.419;
		float y = abs(r-0.863);
		gold = line(x*0.64+y-0.088,0.007,aa)+line(y-0.113,0.004,aa);
		silver = line(x+0.62*y,0.011,aa)+line(x-0.206,0.004,aa)*line(y,0.042,aa);
		glow = silver*awake;
	} else {
		// Silver sickle, eight-point guide star and a fine interrupted halo.
		float cut = max(length(p+vec2(0.048,0.0))-0.673,0.589-length(p-vec2(0.24,-0.167)));
		silver = 1.0-smoothstep(-0.004,aa,cut);
		vec2 s = p-vec2(0.326,-0.127);
		float spark = max(star(s,aa*3.0),star(vec2(s.x+s.y,s.x-s.y),aa*2.0));
		gold = spark+line(r-0.862,0.009,aa)+line(r-0.782,0.004,aa)*smoothstep(-0.72,-0.63,cos(12.0*a));
		gold += line(r-0.921,0.021,aa)*smoothstep(0.60,0.78,cos(48.0*a));
		float speck = step(0.993,grain)*step(r,0.72);
		glow = silver+spark+speck+0.25*exp(-9.0*abs(cut));
		alloy = vec3(0.036,0.084,0.148)+vec3(0.02,0.07,0.11)*exp(-6.0*abs(cut));
	}
	float plane = smoothstep(0.52,0.88,top_face);
	gold = clamp(gold*plane,0.,1.);
	silver *= plane;
	vec3 metal = mix(alloy,vec3(0.80,0.56,0.253),gold);
	metal = mix(metal,vec3(0.75,0.88,0.94),silver);
	float wear = 0.63+0.29*grit+0.17*grain+0.048*sin(301.0*r+sin(7.0*a));
	ALBEDO = metal*wear;
	METALLIC = 0.68;
	ROUGHNESS = 0.39+0.23*grain;
	vec3 ice = mix(vec3(0.19,0.66,1.0),vec3(1.0,0.244,0.035),warmth);
	EMISSION = 0.22*ALBEDO+ice*plane*glow*(0.37+0.74*awake);
	EMISSION += vec3(1.,0.33,0.049)*(exp(-19.0*edge)+step(0.01,scorch)*exp(-10.0*burn))*(0.72+grit);
}
