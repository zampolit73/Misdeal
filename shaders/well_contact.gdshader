shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
uniform vec3 base;
uniform float presence;
uniform float summon;
uniform float contact_wave;
uniform vec3 tips[10];

float line_at(float x, float width) {
	return 1.0-smoothstep(width,width+max(0.004,fwidth(x)),abs(x));
}

void fragment() {
	vec2 p = (UV-0.5)*vec2(8.0,4.8);
	vec2 local = (p-base.xz)/vec2(1.56,1.15);
	float d = length(local);
	float soft = 0.14+base.y*0.88;
	float shade = presence*(0.86-0.85*base.y)*(1.0-smoothstep(0.88,1.0+soft,d));
	// Project finger pads towards the felt. Wide penumbras attenuate with height.
	for(int i=0; i<10; i++) {
		vec3 t = tips[i];
		float h = clamp(t.y,0.0,1.4);
		vec2 v = p-t.xz+vec2(sign(t.x)*0.15,0.08)*h;
		float dist = length(v*vec2(1.0,0.63));
		float density = (1.0-smoothstep(0.0,1.25,h))*0.66;
		float finger = density*(1.0-smoothstep(0.024,0.18+0.43*h,dist));
		shade = 1.0-(1.0-shade)*(1.0-finger);
	}
	shade *= 1.0-smoothstep(0.41,0.5,max(abs(UV.x-0.5),abs(UV.y-0.5)));
	vec2 seal = p/vec2(1.78,1.32);
	float r = length(seal);
	float phase = atan(seal.y,seal.x+0.00001)*2.069014;
	float sector = abs(fract(phase+0.5)-0.5);
	float inset = abs(r-1.045);
	float mark = line_at(sector*0.44+inset-0.055,0.006);
	float border = line_at(r-1.0,0.005)+0.6*line_at(r-1.087,0.004);
	float dash = line_at(fract(phase*4.0+0.5)-0.5,0.034)*(1.0-smoothstep(0.012,0.032,inset));
	float etch = summon*(0.34*exp(-13.0*inset)+max(mark,max(dash,border)));
	float wave = contact_wave>0.0 ? line_at(r-0.91-contact_wave*0.37,0.011)*(1.0-contact_wave) : 0.0;
	float fire = clamp(etch+wave,0.0,1.0);
	ALBEDO = mix(vec3(0.011,0.006,0.004),vec3(1.0,0.48,0.125),fire);
	ALPHA = max(fire,shade);
}
