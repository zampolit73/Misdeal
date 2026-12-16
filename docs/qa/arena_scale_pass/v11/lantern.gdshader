shader_type canvas_item;
render_mode unshaded;
// V11 QA only. Bind to the shorter reflections and the new lantern inside the barn.
// No texture displacement, no new lights on the tactical floor.
// Only existing warm painted light and its wet-ground reflections respond.
uniform float elapsed = 0.0;
uniform bool visible_motion_v2 = false;
const vec2 PLATE = vec2(1280.0,720.0);

float region(vec2 p, vec2 center, vec2 extent) {
	return 1.0-smoothstep(0.28,1.0,length((p-center)/extent));
}

float warm_pixel(vec3 c) {
	return smoothstep(0.08,0.24,c.r-c.b)*smoothstep(0.18,0.56,c.r);
}

float flicker(float t, float phase) {
	return 0.085*sin(t*3.1+phase)+0.05*sin(t*7.3+phase*1.7)
		+0.065*sin(t*1.43+phase*0.7);
}

void fragment() {
	vec4 original = texture(TEXTURE,UV);
	vec2 p = UV*PLATE;
	vec3 col = original.rgb;
	if (visible_motion_v2 && p.y < 345.0) {
		float left_light = region(p,vec2(232.0,187.0),vec2(31.0,34.0));
		float small_window = region(p,vec2(347.0,179.0),vec2(20.0,24.0));
		float lantern = region(p,vec2(1052.0,180.0),vec2(27.0,21.0));
		float barn_light = region(p,vec2(1041.0,219.0),vec2(57.0,36.0));
		float left_reflect = region(p,vec2(233.0,296.0),vec2(44.0,48.0));
		float barn_reflect = region(p,vec2(1046.0,288.0),vec2(52.0,48.0));
		float a = flicker(elapsed,0.7);
		float b = flicker(elapsed,2.8);
		float c = flicker(elapsed,5.2);
		float shimmer = sin(p.y*0.29-elapsed*5.5+p.x*0.095);
		float shimmer_b = sin(p.y*0.23-elapsed*4.1+p.x*0.11);
		float gain = left_light*a + small_window*b + (lantern + barn_light)*c
			+ left_reflect*(a*0.8+0.095*shimmer)
			+ barn_reflect*(c*0.8+0.092*shimmer_b);
		col *= 1.0+warm_pixel(original.rgb)*gain;
	}
	COLOR = vec4(col,original.a);
}
