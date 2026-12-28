shader_type spatial;
uniform float seconds;
uniform float heat;
uniform float fill;
uniform float phase;
uniform vec3 origin;
varying vec3 bark;
varying float elevation;

float grain(vec2 p) {
	vec3 v = fract(vec3(p.xyx)*vec3(0.109,0.141,0.105));
	v += dot(v,v.yxz+19.91);
	return fract((v.x+v.z)*v.y);
}
void vertex(){
	bark = VERTEX;
	elevation = (MODEL_MATRIX*vec4(VERTEX,1.0)).y-origin.y;
}
void fragment(){
	float y = bark.y;
	float a = atan(bark.z,bark.x+0.000001);
	float grit = grain(floor(vec2(a*19.,y*107.)));
	if (1.86*fill-0.25-elevation+(grit-0.5)*0.18<0.0) discard;
	float warp = 0.24*sin(8.*y+phase)+0.09*sin(23.*y);
	vec2 uv = vec2(a*2.86479+warp,y*5.+sin(a*3.+phase)*0.22+phase);
	vec2 cell = floor(uv);
	float knot = grain(cell);
	vec2 dist = abs(fract(uv)-0.5);
	float split = smoothstep(0.32,0.50,max(dist.x,dist.y*knot)+0.07*grit);
	float ember = 0.48+0.33*sin(3.1*seconds+8.*knot)+0.19*cos(7.*y+phase-seconds);
	float burn = (1.0-smoothstep(0.19,0.72,abs(y)))*heat;
	float stripe = 0.72+0.21*sin(a*61.+warp*3.)+0.15*grit;
	ALBEDO = mix(vec3(0.32,0.19,0.105),vec3(0.107,0.081,0.078),burn)*stripe*(0.56+knot);
	ROUGHNESS = 0.96;
	EMISSION = vec3(1.0,0.20+0.22*ember,0.028)*burn*(0.035+split*(0.43+1.28*ember));
}
