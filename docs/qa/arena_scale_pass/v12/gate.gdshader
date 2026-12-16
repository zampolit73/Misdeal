shader_type canvas_item;
render_mode unshaded;
// QA gatehouse. The same torch drives light on stone and its own reflection.
uniform float elapsed = 0.0;
uniform bool visible_motion_v2 = false;
float fire(float t) {
	return 0.105*sin(t*4.7) + 0.065*sin(t*7.7+0.76) + 0.055*sin(t*11.8+1.63);
}
float falloff(vec2 p, vec2 center, vec2 radius) {
	return 1.0-smoothstep(0.14,1.0,length((p-center)/radius));
}
void fragment() {
	vec4 src = texture(TEXTURE,UV);
	vec2 p = UV*vec2(1280.0,720.0);
	vec3 col = src.rgb;
	if (visible_motion_v2 && p.y > 150.0 && p.y < 314.0 && p.x > 782.0 && p.x < 1038.0) {
		float warm = smoothstep(0.10,0.32,src.r-src.b) * smoothstep(0.22,0.6,src.r);
		float a = fire(elapsed);
		float b = fire(elapsed+1.7);
		float l = falloff(p,vec2(840.0,209.0),vec2(48.0,51.0));
		float r = falloff(p,vec2(982.0,207.0),vec2(47.0,50.0));
		float road = falloff(p,vec2(891.0,272.0),vec2(56.0,37.0));
		col *= 1.0 + warm * (l*a + r*b + road*0.35*(a+b));
	}
	COLOR = vec4(col,src.a);
}
