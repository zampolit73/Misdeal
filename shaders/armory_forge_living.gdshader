shader_type canvas_item;
render_mode unshaded;

// QA-only living profile, traced on the approved 1280x720 forge B plate.
// All motion lives above y=298 and left of x=326: never in tactical ground.
uniform float elapsed = 0.0;
uniform float reaction_strength = 0.0; // common backdrop lifecycle; no combat pulse
const vec2 PLATE = vec2(1280.0, 720.0);

float warm_weight(vec3 value) {
	return smoothstep(0.22, 0.48, value.r) * smoothstep(0.095, 0.29, value.r - value.b);
}

void fragment() {
	vec4 original = texture(TEXTURE, UV);
	vec2 p = UV * PLATE;
	vec3 color = original.rgb;
	// Explicit early bounds protect all props, the window, and the playing field.
	if (p.x > 178.0 && p.x < 326.0 && p.y > 187.0 && p.y < 298.0) {
		float clock = elapsed * TAU / 8.0;
		// Flame tips are above the iron grate (the first upright starts at y=236).
		// The source's dark iron frame never participates in displacement.
		float tip = smoothstep(220.0, 230.0, p.x) * (1.0 - smoothstep(262.0, 274.0, p.x))
			* smoothstep(208.0, 217.0, p.y) * (1.0 - smoothstep(230.0, 236.0, p.y));
		if (tip > 0.0) {
			vec2 sway = vec2(sin(clock * 7.0 + p.y * 0.24) * 2.0 + sin(clock * 13.0 + p.x * 0.17) * 0.8,
				sin(clock * 9.0 + p.x * 0.22) * 2.1);
			vec3 shifted = texture(TEXTURE, UV + sway * tip / PLATE).rgb;
			color = mix(color, shifted, tip * warm_weight(original.rgb) * 0.88);
		}
		// The grate, stone and floor are not displaced. Existing hot pixels and
		// warm reflected stone breathe gently, rather than drawing a glow disc.
		vec2 fire = (p - vec2(249.0, 244.0)) / vec2(66.0, 43.0);
		float locality = (1.0 - smoothstep(0.15, 1.0, length(fire)));
		float flicker = 0.085 * sin(clock * 7.0 + p.x * 0.035)
			+ 0.042 * sin(clock * 13.0 + p.y * 0.083);
		color *= 1.0 + locality * warm_weight(original.rgb) * flicker;
		// A few small, fading embers rise only inside the open firebox,
		// not through the furnace arch, grate, heroes, or warning sector.
		if (p.x > 224.0 && p.x < 277.0 && p.y > 207.0 && p.y < 237.0) {
			float sparks = 0.0;
			for (int i = 0; i < 3; i++) {
				float n = float(i);
				float life = fract(elapsed * (4.0 + n) / 8.0 + n * 0.37);
				vec2 center = vec2(237.0 + n * 9.0 + sin(life * 3.14159 + n) * 3.0,
					233.0 - life * (17.0 + n * 2.0));
				vec2 q = (p - center) / vec2(0.85, 1.35);
				float fade = smoothstep(0.04, 0.20, life) * (1.0 - smoothstep(0.52, 0.88, life));
				sparks += (1.0 - smoothstep(0.12, 1.0, length(q))) * fade;
			}
			color += vec3(0.26, 0.11, 0.035) * sparks;
		}
	}
	COLOR = vec4(clamp(color, 0.0, 1.0), original.a);
}
