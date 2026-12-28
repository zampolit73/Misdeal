shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;

uniform float seconds;
uniform float strength;
uniform float smoke;
uniform float phase;
uniform float draft;
uniform bool plume;

float hash21(vec2 p) {
	vec3 s = fract(vec3(p.xyx)*vec3(0.1131,0.1099,0.1317));
	s += dot(s,s.yzx+33.33);
	return fract((s.x+s.y)*s.z);
}
float field(vec2 p) {
	vec2 c = floor(p);
	vec2 w = fract(p);
	w = w*w*(3.0-2.0*w);
	return mix(mix(hash21(c),hash21(c+vec2(1.,0.)),w.x),
		mix(hash21(c+vec2(0.,1.)),hash21(c+1.),w.x),w.y);
}
float curl(vec2 p) {
	return 0.57*field(p)+0.29*field(p*2.24+7.1)+0.14*field(p*4.59-1.8);
}
// The back of the hearth sits under the cowl. Let the column lean out
// above the logs, leaving its base, opaque occlusion and the lens intact.
void vertex() {
	float lift = 1.0-UV.y;
	VERTEX.z += smoothstep(0.,0.81,lift)*(plume ? 0.68 : 0.54);
}
void fragment() {
	float h = 1.0-UV.y;
	float x = UV.x-0.5;
	float clock = seconds*(plume ? 0.79 : 2.06)+phase;
	vec2 flow = vec2(4.6*x+phase,3.0*h-clock);
	float eddy = curl(flow*0.74+vec2(sin(clock*0.76),0.));
	float sweep = h*(draft+0.42*(eddy-0.5))+(plume ? 0.104*h*sin(clock*2.5-5.5*h) : 0.0);
	float axis = x-sweep;
	float veil = (1.0-smoothstep(0.38,0.50,abs(x)))*(1.0-smoothstep(0.79,1.0,h));
	float fold = curl(flow*vec2(2.1,1.21)+vec2(4.4*eddy,clock*0.17));
	if (plume) {
		float width = 0.082+0.245*h;
		float wisp = exp(-1.28*axis*axis/(width*width))*smoothstep(0.28,0.73,fold)*(0.54+0.46*curl(flow*3.1+vec2(1.9*fold,0.4*clock)));
		ALBEDO = mix(vec3(0.77,0.54,0.36),vec3(0.54,0.55,0.59),smoothstep(0.09,0.54,h));
		ALPHA = wisp*veil*smoothstep(0.,0.165,h)*smoke;
	} else {
		float tongues = curl(vec2(axis*14.+phase+2.0*fold,h*2.8-clock*1.4));
		float taper = h/max(0.01,strength)+1.40*abs(axis);
		float hot = 0.67-0.96*taper+1.09*(tongues-0.47)+0.69*(fold-0.5);
		float opacity = smoothstep(-0.20,0.14,hot);
		vec3 rim = mix(vec3(0.79,0.095,0.01),vec3(1.0,0.43,0.035),smoothstep(-0.13,0.17,hot));
		vec3 core = mix(vec3(1.0,0.73,0.18),vec3(1.,0.97,0.78),smoothstep(0.42,0.78,hot));
		ALBEDO = mix(rim,core,smoothstep(0.14,0.43,hot));
		ALPHA = veil*opacity*smoothstep(0.,0.11,h)*smoothstep(0.,0.4,strength);
	}
	if (!OUTPUT_IS_SRGB) { ALBEDO = pow(ALBEDO,vec3(2.2)); }
}
