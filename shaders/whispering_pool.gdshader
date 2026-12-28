shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
uniform sampler2D painting : source_color, filter_linear;
uniform sampler2D portrait : source_color, filter_linear;
uniform float presence = 1.0;
uniform bool rescue = false;
uniform vec2 strike;
uniform float age = 0.0;
uniform float after = -1.0;
uniform int payment = 0;
uniform float settle = -1.0;
uniform float bucket = -1.0;

vec2 basin(vec2 uv) { return (uv-0.5)*vec2(3.12/1.23,2.12/0.82); }
float wave(float r, float t) {
	float x = r-1.68*t;
	return cos(36.0*x)*exp(-8.0*abs(x)-1.65*t)*smoothstep(0.0,0.046,t);
}
void vertex(){
	vec2 p = basin(UV);
	float t = payment==3 ? 0.0 : max(after,0.0);
	float r = length((p-strike)*vec2(1.23,0.82));
	float mask = 1.0-smoothstep(0.74,1.01,length(p));
	float crest = exp(-44.0*abs(r-0.076-0.49*t))*sin(3.14159*clamp(t/0.25,0.0,1.0));
	// The rear swell lifts the ghost's face into the shallow viewing angle.
	float swell = (1.0-smoothstep(-0.64,0.44,p.y))*0.13*smoothstep(0.3,1.15,age);
	float landing = wave(length(p*vec2(1.23,0.82)),max(0.0,settle));
	VERTEX.y += 0.043*mask*landing;
	VERTEX.y += mask*(swell*(1.0-smoothstep(0.0,0.54,t)) + (payment==2 ? 0.154 : 0.035)*crest + 0.052*wave(r,t) + 0.009*sin(11.0*p.x+age*2.4+p.y*6.0));
}
void fragment(){
	vec2 p = basin(UV);
	float rise = smoothstep(0.0,0.66,age);
	float d = length(p);
	float t = max(0.0,after);
	float r = length((p-strike)*vec2(1.23,0.82));
	float rings = wave(r,t)+0.36*wave(r,max(0.0,t-0.16));
	if(payment==3) rings = 0.0;
	rings += 0.48*wave(length(p*vec2(1.23,0.82)),max(0.0,settle));
	float b = length((p+vec2(0.53,0.42))*vec2(1.23,0.82));
	rings += 0.44*wave(b,max(0.0,bucket))+0.28*wave(b,max(0.0,bucket-0.62));
	float flow = sin(p.x*11.0+age*1.8+p.y*3.3)+0.65*sin(23.0*p.y-age*2.1+2.8*p.x);
	float fine = sin(p.y*63.0+flow*2.1+age*1.6);
	vec2 shift = vec2(flow*0.009+fine*0.004,0.018*flow)+rings*0.087*(p-strike)/max(r,0.08);
	vec3 bed = texture(painting,vec2(0.5)+p*0.37+shift).rgb;
	vec3 water = vec3(0.014,0.057,0.072)+bed*0.2+vec3(0.016,0.061,0.082)*(1.0-d);
	if(rescue){
		vec2 q = p-vec2(0.045,-0.12);
		vec2 uv = q*vec2(0.56,0.39)+vec2(0.51,0.5)+shift;
		vec3 face = texture(portrait,clamp(uv,vec2(0.0),vec2(1.0))).rgb;
		float mask = 1.0-smoothstep(0.35,0.84,length(q*vec2(1.35,0.99)));
		float reveal = smoothstep(0.38,1.32,age)*(1.0-smoothstep(0.0,0.61,t));
		water = mix(water,face*vec3(1.03,1.39,1.48)+vec3(0.018,0.067,0.083),mask*reveal);
	}
	float flicker = abs(abs(p.x+shift.x*2.8)-0.74+0.12*p.y);
	water += vec3(0.85,0.51,0.21)*exp(-29.0*flicker)*smoothstep(-0.52,1.0,fine+0.32*flow);
	water += vec3(0.06,0.17,0.21)*(0.15*fine+0.12*flow+0.76*rings);
	water += vec3(0.54,0.8,0.86)*pow(max(0.0,rings),2.0);
	if(payment==1){
		float stain = smoothstep(r-0.06,r+0.09,t*1.42+0.063*flow)*smoothstep(0.0,0.1,t);
		float vein = pow(max(0.0,cos(atan(p.y,p.x+0.00001)*11.0+flow+3.0*r-2.0*t)),6.0);
		float heart = exp(-12.0*abs(t-0.08))+0.7*exp(-12.0*abs(t-0.32));
		water = mix(water,vec3(0.41,0.012,0.022)*(0.65+0.16*flow+vein*(0.59+heart)),stain);
	}
	if(payment==2) {
		float halo = exp(-31.0*abs(r-1.48*t))*(1.0-smoothstep(0.45,0.82,t));
		water += vec3(1.0,0.59,0.17)*(exp(-7.0*r-3.7*t)+halo)*smoothstep(0.0,0.08,t);
	}
	if(payment==3){
		float iris = 1.08-1.31*smoothstep(0.15,1.08,t)+0.044*flow;
		water *= 1.0-smoothstep(iris-0.1,iris+0.02,d);
		water += vec3(0.22,0.51,0.73)*exp(-34.0*abs(iris-d))*smoothstep(0.0,0.24,t);
	}
	water *= 1.0-0.71*smoothstep(0.74,1.04,d);
	water *= 1.0-(payment==3 ? 0.9 : 0.26)*smoothstep(0.0,0.92,t);
	ALBEDO = max(water,vec3(0.0));
	ALPHA = presence*rise*(1.0-smoothstep(1.0,1.06,d));
}
