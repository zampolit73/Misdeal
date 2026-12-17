shader_type canvas_item;
render_mode unshaded;
// Original approved 1280x720 plate. No global distortion, no generated layers.
// Two painted flame tips and the left smoke plume, with fixed fire bases.
uniform float elapsed = 0.0;
uniform bool visible_motion_v2 = false;
const vec2 PLATE = vec2(1280.0, 720.0);
float heat(vec3 c) {
	return smoothstep(0.38, 0.78, c.r) * smoothstep(0.08, 0.35, c.r-c.b)
		* smoothstep(0.15, 0.39, c.g);
}
float region(vec2 p, vec2 center, vec2 extent) {
	return 1.0-smoothstep(0.38, 1.0, length((p-center)/extent));
}
// xy is the sample offset in plate pixels, z is the flame mask.
// Keep the built-in canvas sampler in fragment for headless compilation.
vec3 fire_tip_offset(vec2 p, vec2 anchor, vec2 extent, float phase) {
	vec2 q = (p-anchor)/extent;
	if (q.y >= 0.0 || q.y <= -1.0 || abs(q.x)>=1.0) { return vec3(0.0); }
	float shape = (1.0-smoothstep(0.45,1.0,abs(q.x))) * smoothstep(0.03,0.36,-q.y) * (1.0-smoothstep(0.72,1.0,-q.y));
	if (visible_motion_v2) {
		vec2 stronger = vec2(sin(elapsed*4.4+q.y*3.6+phase)*13.0, sin(elapsed*5.7+q.x*2.7+phase)*9.0-3.0)*shape;
		return vec3(stronger, shape);
	}
	vec2 offset = vec2(sin(elapsed*5.1+q.y*4.0+phase)*4.5, sin(elapsed*6.3+q.x*2.0+phase)*3.0) * shape;
	return vec3(offset, shape);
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
		if (visible_motion_v2) {
			// A slow rising plume: two differently phased density bands confined
			// to the painted smoke, with soft edges and no global screen haze.
			float rise = sin(p.y*0.052+elapsed*2.1+p.x*0.023);
			float roll = sin(p.y*0.031+elapsed*1.2-p.x*0.046);
			vec2 drift_v2 = vec2(10.0*roll,5.0*rise)*drift;
			vec3 shifted = texture(TEXTURE,UV+drift_v2/PLATE).rgb;
			col = mix(col,shifted,drift*0.8);
			col = mix(col,vec3(0.43,0.42,0.41),drift*(0.05+0.15*pow(0.5+0.5*rise,2.0)));
			// A few small actual travelling embers, behind the actors, not a glow.
			float ember = 0.0;
			for (int i=0;i<7;i++) {
				float n = float(i);
				float life = fract(elapsed*(0.43+0.037*n)+n*0.618);
				vec2 pos = vec2(119.0,193.0)+vec2((n-3.0)*4.6+18.0*life+sin(life*5.0+n)*9.0,-life*(58.0+mod(n*17.0,47.0)));
				vec2 dist = (p-pos)/vec2(1.55,2.5);
				float fade = smoothstep(0.0,0.1,life)*(1.0-smoothstep(0.42,0.95,life));
				ember += (1.0-smoothstep(0.2,1.0,length(dist)))*fade;
			}
			col += vec3(0.64,0.29,0.07)*ember;
		}
		for (int tip = 0; tip < 2; tip++) {
			float phase = tip == 0 ? 0.3 : 2.7;
			vec2 anchor = tip == 0 ? vec2(120.0,205.0) : vec2(209.0,278.0);
			vec2 extent = tip == 0 ? vec2(55.0,77.0) : vec2(30.0,40.0);
			vec3 shift = fire_tip_offset(p, anchor, extent, phase);
			if (shift.z > 0.0) {
				vec3 moved = texture(TEXTURE,(p+shift.xy)/PLATE).rgb;
				float blend = shift.z * max(heat(col),heat(moved));
				if (visible_motion_v2) {
					col = mix(col,moved,blend) * (1.0+blend*(0.20*sin(elapsed*6.5+phase)+0.06));
				} else {
					col = mix(col,moved,blend*0.85) * (1.0+blend*(0.065*sin(elapsed*7.3+phase)));
				}
			}
		}
	}
	COLOR = vec4(col, original.a);
}
