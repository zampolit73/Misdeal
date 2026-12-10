shader_type canvas_item;
render_mode unshaded;
// Registered against the exact approved 1280x720 Mill Channel plate.
uniform float elapsed = 0.0;
uniform bool visible_motion_v2 = false;
uniform bool wheel_motion_pilot = false;
uniform bool wheel_paddles_pilot = false;
const vec2 PLATE = vec2(1280.0,720.0);
float patch(vec2 p, vec2 center, vec2 extent) {
	return 1.0-smoothstep(0.48,1.0,length((p-center)/extent));
}
// Experimental projected wheel-face geometry, not a rotating rectangle of
// the plate. Keep the baked axle, outer rim, paddles, wall and masonry fixed.
// The small clean background patch is reconstructed from adjacent dark wood;
// this pilot must be judged in native motion before any production decision.
vec3 wheel_face(vec3 base, vec2 p, sampler2D source) {
	float dy = p.y-244.0;
	vec2 q = vec2((p.x-993.0-0.16*dy)/59.0,dy/71.0);
	float r = length(q);
	if (r >= 0.94 || r <= 0.18 || p.x >= 1024.0) { return base; }
	float stone_left = 977.0-max(0.0,p.y-255.0)*0.18;
	if (p.y >= 254.0 && p.x >= stone_left) { return base; }
	float m = smoothstep(0.18,0.30,r)*(1.0-smoothstep(0.80,0.94,r));
	m *= 1.0-smoothstep(1018.0,1024.0,p.x);
	m *= 1.0-smoothstep(251.0,254.0,p.y)*smoothstep(stone_left-3.0,stone_left,p.x);
	// Stationary backing: reuse a small dark gap from this same wheel face.
	vec2 backing_uv = (vec2(1009.0,202.0)+vec2(mod(p.x,5.0),mod(p.y,12.0)))/PLATE;
	vec3 backing = texture(source,backing_uv).rgb*0.62;
	backing = clamp(backing,vec3(0.055,0.045,0.038),vec3(0.21,0.17,0.14));
	float angle = atan(q.y,q.x)-elapsed*0.84;
	// Eight independent radial beams, advancing in the projected wheel plane.
	float sector = mod(angle+0.39269908,0.78539816)-0.39269908;
	float distance = abs(sin(sector))*r;
	float half_width = mix(0.052,0.033,smoothstep(0.28,0.9,r));
	float timber = 1.0-smoothstep(half_width,half_width+0.011,distance);
	// Reuse the actual vertical spoke grain; only the geometry rotates.
	vec2 wood_uv = vec2(992.0+clamp(sin(sector)*r/half_width,-1.0,1.0)*2.0,224.0-r*36.0)/PLATE;
	vec3 wood = texture(source,wood_uv).rgb;
	float edge = smoothstep(0.0,half_width,distance);
	wood = mix(wood,vec3(0.31,0.22,0.14),0.24);
	wood *= 1.0-0.24*edge;
	vec3 face = mix(backing,wood,timber);
	return mix(base,face,m);
}

// C pilot: the exposed cylinder flank and the near rim move on the same
// projected angular clock as the spokes. Reuse a registered original
// paddle/wood cell; do not rotate masonry, water or the entire backdrop.
// The fixed ellipse is a silhouette, not a static painted crossbar.
// Limited visible arc only: this is not a separated full-wheel asset.
float wheel_band_inner(float y) {
	float dy = y-244.0;
	float v = dy/71.0;
	return 993.0+0.16*dy-59.0*sqrt(max(0.0,1.0-v*v));
}
float wheel_band_width(float y) {
	return 36.0-5.0*abs(y-244.0)/71.0;
}
vec3 wheel_paddle_band(vec3 base, vec2 p, sampler2D source) {
	if (p.y <= 189.0 || p.y >= 300.0 || p.x <= 891.0 || p.x >= 970.0) { return base; }
	float inner = wheel_band_inner(p.y);
	float width = wheel_band_width(p.y);
	float across = (p.x-(inner-width))/width;
	if (across <= 0.0 || across >= 1.0) { return base; }
	// Preserve exact original silhouette, dark edge and occluders.
	float mask = smoothstep(0.0,0.09,across)*(1.0-smoothstep(0.91,1.0,across));
	mask *= smoothstep(189.0,199.0,p.y)*(1.0-smoothstep(289.0,300.0,p.y));
	float v = clamp((p.y-244.0)/71.0,-0.99,0.99);
	// Left arc of clockwise wheel travels upward. Inverse mapping therefore
	// samples increasing source angle as elapsed increases. Fourteen
	// estimated repeating paddles; same .84 rad/s as the face.
	float phase = fract((asin(v)+elapsed*0.84+0.16)/0.44879895);
	float sample_y = mix(217.0,246.0,phase);
	float sample_x = wheel_band_inner(sample_y)-wheel_band_width(sample_y)*(1.0-across);
	vec3 moving = texture(source,vec2(sample_x,sample_y)/PLATE).rgb;
	// Feather the repeated timber cell seam instead of a discontinuous
	// flash. Both samples remain inside the original exposed paddle band.
	float seam = smoothstep(0.91,1.0,phase);
	float seam_y = 217.0;
	float seam_x = wheel_band_inner(seam_y)-wheel_band_width(seam_y)*(1.0-across);
	moving = mix(moving,texture(source,vec2(seam_x,seam_y)/PLATE).rgb,seam);
	// Retain stationary lighting on the cylinder, avoiding bright new VFX.
	moving *= mix(0.84,1.0,smoothstep(0.0,0.48,across));
	return mix(base,moving,mask);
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
	if (wheel_motion_pilot) {
		col = wheel_face(col,p,TEXTURE);
	}
	if (wheel_paddles_pilot) {
		col = wheel_paddle_band(col,p,TEXTURE);
	}
	COLOR = vec4(col,original.a);
}
