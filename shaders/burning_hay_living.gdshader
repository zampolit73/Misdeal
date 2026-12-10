shader_type canvas_item;
render_mode unshaded;
// Original approved 1280x720 plate. No global distortion, no generated layers.
// Two painted flame tips and the left smoke plume, with fixed fire bases.
uniform float elapsed = 0.0;
const vec2 PLATE = vec2(1280.0, 720.0);
float heat(vec3 c) {
	return smoothstep(0.38, 0.78, c.r) * smoothstep(0.08, 0.35, c.r-c.b)
		* smoothstep(0.15, 0.39, c.g);
}
float region(vec2 p, vec2 center, vec2 extent) {
	return 1.0-smoothstep(0.38, 1.0, length((p-center)/extent));
}
vec3 fire_tip(vec3 base, vec2 p, vec2 anchor, vec2 extent, float phase, sampler2D tex) {
	vec2 q = (p-anchor)/extent;
	if (q.y >= 0.0 || q.y <= -1.0 || abs(q.x)>=1.0) { return base; }
	float shape = (1.0-smoothstep(0.45,1.0,abs(q.x))) * smoothstep(0.03,0.36,-q.y) * (1.0-smoothstep(0.72,1.0,-q.y));
	vec2 offset = vec2(sin(elapsed*5.1+q.y*4.0+phase)*4.5, sin(elapsed*6.3+q.x*2.0+phase)*3.0) * shape;
	vec3 moved = texture(tex,(p+offset)/PLATE).rgb;
	float warm = max(heat(base),heat(moved));
	return mix(base,moved,shape*warm*0.85) * (1.0+shape*warm*(0.065*sin(elapsed*7.3+phase)));
}
void fragment() {
	vec4 original = texture(TEXTURE, UV);
	vec2 p = UV * PLATE;
	vec3 col = original.rgb;
	// Hard guarantee: all foreground/arena pixels at y >= 290 stay exact.
	if (p.x < 330.0 && p.y < 290.0) {
		float smoke = max(region(p,vec2(76.0,108.0),vec2(76.0,103.0)),region(p,vec2(221.0,204.0),vec2(76.0,76.0)));
		float grey = 1.0-smoothstep(0.08,0.22,max(original.r,max(original.g,original.b))-min(original.r,min(original.g,original.b)));
		float drift = smoke*grey;
		vec2 offset = vec2(sin(elapsed*0.68+p.y*0.035)*3.2,cos(elapsed*0.54+p.x*0.025)*2.0)*drift;
		col = mix(col, texture(TEXTURE, UV+offset/PLATE).rgb, drift*0.72);
		col = fire_tip(col,p,vec2(120.0,205.0),vec2(55.0,77.0),0.3,TEXTURE);
		col = fire_tip(col,p,vec2(209.0,278.0),vec2(30.0,40.0),2.7,TEXTURE);
	}
	COLOR = vec4(col, original.a);
}
