shader_type canvas_item;
render_mode unshaded;
// Registered against the exact approved 1280x720 Mill Channel plate.
uniform float elapsed = 0.0;
const vec2 PLATE = vec2(1280.0,720.0);
float patch(vec2 p, vec2 center, vec2 extent) {
	return 1.0-smoothstep(0.48,1.0,length((p-center)/extent));
}
void fragment() {
	vec4 original = texture(TEXTURE,UV);
	vec2 p = UV*PLATE;
	vec3 col = original.rgb;
	// Fixed wooden gate, banks and wheel: only the interior of the waterfall
	// and two open-water strips beneath the bridge receive sampled motion.
	float cascade = patch(p,vec2(231.0,317.0),vec2(52.0,24.0));
	float pool = max(patch(p,vec2(642.0,322.0),vec2(74.0,16.0)),
		patch(p,vec2(803.0,318.0),vec2(60.0,12.0)));
	if (cascade > 0.0) {
		float fall = sin(p.y*0.39-elapsed*9.0+p.x*0.15);
		float thread = sin(p.y*0.64-elapsed*13.0+p.x*0.37);
		vec2 shift = vec2(0.35*sin(p.y*0.23-elapsed*3.0),1.9*fall)*cascade;
		vec3 flow = texture(TEXTURE,UV+shift/PLATE).rgb;
		float foam = smoothstep(0.30,0.70,max(original.r,max(original.g,original.b)));
		col = mix(col,flow,cascade*0.82);
		col *= 1.0+cascade*foam*(0.045*fall+0.024*thread);
	}
	if (pool > 0.0) {
		float ripple = sin(p.y*0.58+p.x*0.045-elapsed*2.8);
		vec2 shift = vec2(2.2*ripple,0.6*sin(p.x*0.08+elapsed*1.7))*pool;
		col = mix(col,texture(TEXTURE,UV+shift/PLATE).rgb,pool*0.78);
		col *= 1.0+pool*ripple*0.035;
	}
	COLOR = vec4(col,original.a);
}
