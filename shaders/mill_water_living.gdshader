shader_type canvas_item;
render_mode unshaded;
// Registered against the exact approved 1280x720 Mill Channel plate.
uniform float elapsed = 0.0;
uniform bool visible_motion_v2 = false;
// QA-only frame atlas; false in all ordinary gameplay.
uniform bool wheel_atlas_enabled = false;
uniform sampler2D wheel_atlas : source_color, filter_nearest, repeat_disable;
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
	if (visible_motion_v2 && cascade > 0.0) {
		// The existing waterfall has distinct light vertical strands. Move
		// their highlights down the slope, rather than oscillating the plate.
		float strand = 0.35+0.65*pow(0.5+0.5*sin(p.x*0.45+p.y*0.055),2.0);
		float downward = pow(0.5+0.5*sin(p.y*0.29-elapsed*13.0+p.x*0.07),4.0);
		float fine = pow(0.5+0.5*sin(p.y*0.58-elapsed*20.0+p.x*0.19),3.0);
		vec2 shift = vec2(0.6*sin(p.y*0.16-elapsed*4.0),4.5*sin(p.y*0.21-elapsed*10.0))*cascade;
		vec3 flow = texture(TEXTURE,UV+shift/PLATE).rgb;
		float white = smoothstep(0.25,0.62,max(original.r,max(original.g,original.b)));
		col = mix(col,flow,cascade*0.85);
		col += vec3(0.30,0.32,0.34)*cascade*strand*(0.62*downward+0.38*fine)*white;
		col *= 1.0-0.10*cascade*(1.0-downward);
	} else if (cascade > 0.0) {
		float fall = sin(p.y*0.39-elapsed*9.0+p.x*0.15);
		float thread = sin(p.y*0.64-elapsed*13.0+p.x*0.37);
		vec2 shift = vec2(0.35*sin(p.y*0.23-elapsed*3.0),1.9*fall)*cascade;
		vec3 flow = texture(TEXTURE,UV+shift/PLATE).rgb;
		float foam = smoothstep(0.30,0.70,max(original.r,max(original.g,original.b)));
		col = mix(col,flow,cascade*0.82);
		col *= 1.0+cascade*foam*(0.045*fall+0.024*thread);
	}
	if (visible_motion_v2 && pool > 0.0) {
		// Ripple packets visibly travel downstream across existing reflections.
		float wave = sin(p.y*0.46+p.x*0.055-elapsed*3.9);
		float crest = pow(0.5+0.5*wave,5.0);
		vec2 shift = vec2(5.2*wave,0.9*sin(p.x*0.07+elapsed*2.1))*pool;
		col = mix(col,texture(TEXTURE,UV+shift/PLATE).rgb,pool*0.82);
		col *= 1.0+pool*(0.13*crest-0.045);
	} else if (pool > 0.0) {
		float ripple = sin(p.y*0.58+p.x*0.045-elapsed*2.8);
		vec2 shift = vec2(2.2*ripple,0.6*sin(p.x*0.08+elapsed*1.7))*pool;
		col = mix(col,texture(TEXTURE,UV+shift/PLATE).rgb,pool*0.78);
		col *= 1.0+pool*ripple*0.035;
	}
	if (wheel_atlas_enabled && p.x >= 880.0 && p.x < 1040.0 && p.y >= 160.0 && p.y < 325.0) {
		int frame = clamp(int(floor(mod(elapsed,7.5)*125.0/7.5)),0,124);
		vec2 cell = vec2(float(frame % 10),float(frame / 10));
		vec2 sample_px = cell * vec2(160.0,165.0) + floor(p-vec2(880.0,160.0)) + vec2(0.5);
		vec4 wheel = texture(wheel_atlas,sample_px/vec2(1600.0,2145.0));
		col = mix(col,wheel.rgb,wheel.a);
	}
	COLOR = vec4(col,original.a);
}
