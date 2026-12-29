shader_type spatial;
render_mode cull_disabled;
uniform float fill = 0.;
uniform float forge = 0.;
uniform float oath = 0.;
uniform float pulse = 0.;
varying vec3 p;

void vertex(){
	p = VERTEX;
}

float pit(vec3 a){
	vec3 b = fract(a*.1031);
	b += dot(b,b.yxz+33.33);
	return fract((b.x+b.y)*b.z);
}

void fragment(){
	float marks = pit(floor(p*95.));
	float salt = sin(27.*p.x+4.*sin(11.*p.z))*sin(37.*p.y-9.*p.z);
	float cut = 1.42-1.7*forge+.049*salt+.037*marks;
	float edge = cut-p.y;
	float ash = 1.54*fill-.15+.10*marks-p.y;
	if (min(ash,edge)<0.) discard;
	float seam = 1.-smoothstep(.03,.125,abs(p.x));
	float heat = (1.-smoothstep(.0,.22,edge))*smoothstep(.0,.15,forge);
	float rim = 1.-smoothstep(.0,.051,ash);
	bool stone = abs(UV.x-2.)<.4;
	vec3 gold = mix(vec3(.36,.117,.027),vec3(.97,.68,.27),UV.y);
	vec3 base = UV.x < .5 ? vec3(.104,.122,.158) : (UV.x < 1.5 ? gold : (stone ? vec3(.40,.012,.017) : vec3(.027,.012,.017)));
	ALBEDO = base*(.77+.22*marks+.16*salt);
	METALLIC = stone ? .12 : .66;
	ROUGHNESS = (stone ? .16 : .54-.21*UV.y)+.098*(marks-.5);
	float bevel = pow(1.-abs(dot(NORMAL,VIEW)),3.);
	EMISSION = base*(.186+.19*UV.y+.25*bevel)+vec3(.87,.021,.006)*((stone ? .24+pulse*.23 : .0)+oath*(seam*1.7+(stone ? .64 : .0)));
	EMISSION += vec3(2.6,.48,.048)*(heat+rim)+vec3(1.5,.97,.32)*heat*heat;
}
