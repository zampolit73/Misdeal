shader_type canvas_item;
render_mode unshaded;
// Exact approved water_gate_scale_v2.webp (1280x720).
// Source-local open water only: no displacement on gate, bridge, rail,
// wheel, lantern posts, banks, trees or foreground boardwalk.
uniform float elapsed = 0.0;
uniform bool visible_motion_v2 = false;
const vec2 PLATE = vec2(1280.0, 720.0);

float soft_rect(vec2 p, vec4 bounds, vec2 feather) {
	vec2 low = smoothstep(bounds.xy, bounds.xy + feather, p);
	vec2 high = 1.0 - smoothstep(bounds.zw - feather, bounds.zw, p);
	return low.x * low.y * high.x * high.y;
}

float river_strip(vec2 p, float x0, float x1, float top, float bottom, float slope) {
	float local_y = p.y - (p.x-x0)*slope;
	return soft_rect(vec2(p.x,local_y),vec4(x0,top,x1,bottom),vec2(9.0,4.0));
}

void fragment() {
	vec4 original = texture(TEXTURE, UV);
	vec2 p = UV * PLATE;
	vec3 col = original.rgb;
	if (visible_motion_v2 && p.y >= 247.0 && p.y < 326.0) {
		// The central cross-braced sluice is fixed; sample only clear bays
		// on either side and the narrow river above the diagonal bridge rail.
		float near_water = max(soft_rect(p,vec4(601.0,284.0,653.0,324.0),vec2(6.0,5.0)),
			soft_rect(p,vec4(752.0,284.0,780.0,324.0),vec2(5.0,5.0)));
		float far_water = max(river_strip(p,866.0,984.0,250.0,268.0,0.105),
			river_strip(p,1020.0,1119.0,265.0,282.0,0.12));
		float amount = max(near_water,far_water);
		if (amount > 0.0) {
			// Two differently paced trains of horizontal water crests move
			// toward the viewer. Finer, slower waves behind the bridge.
			float phase = p.y*0.51 - elapsed*10.0 + p.x*0.031;
			float far_phase = p.y*0.72 - elapsed*4.3 + p.x*0.045;
			float wave = sin(phase);
			float wave_far = sin(far_phase);
			vec2 delta = near_water*vec2(1.8*sin(phase*0.67),3.2*wave)
				+ far_water*vec2(2.0*wave_far,0.85*wave_far);
			vec3 shifted = texture(TEXTURE,UV+delta/PLATE).rgb;
			col = mix(col,shifted,amount*0.8);
			// Preserve the painted palette. Move existing bright streaks,
			// not a uniform screen flash or a layer of glowing white lines.
			float light = smoothstep(0.16,0.55,dot(shifted,vec3(0.299,0.587,0.114)));
			float crest = pow(0.5+0.5*wave,5.0);
			float distant_crest = pow(0.5+0.5*wave_far,4.0);
			float glint = light*(near_water*(0.18*crest-0.055)
				+far_water*(0.11*distant_crest-0.035));
			col += vec3(0.87,0.95,1.0)*glint;
		}
	}
	COLOR = vec4(col,original.a);
}
