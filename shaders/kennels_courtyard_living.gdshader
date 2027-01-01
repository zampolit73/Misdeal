shader_type canvas_item;
render_mode unshaded;

// Exact 1280x720 courtyard B. No motion or color change below y=300.
uniform float elapsed = 0.0;
uniform float reaction_strength = 0.0; // shared clock lifecycle; no battle pulse
// One launch timestamp per hound. Historical previews leave both inactive.
uniform vec2 dust_at = vec2(-10.0);
const vec2 PLATE = vec2(1280.0, 720.0);

float cloth_weight(vec3 s) {
	return smoothstep(0.025, 0.115, s.r - max(s.g, s.b))
		* (1.0 - smoothstep(0.52, 0.75, s.r));
}

void fragment() {
	vec4 source = texture(TEXTURE, UV);
	vec2 p = UV * PLATE;
	vec3 color = source.rgb;
	float clock = elapsed * TAU / 12.0;
	// Existing torn burgundy fabric: anchor the top, leave the outline,
	// holes, pole, masonry and frayed edges in their original positions.
	if (p.x > 66.0 && p.x < 126.0 && p.y > 37.0 && p.y < 277.0) {
		float interior = smoothstep(66.0, 80.0, p.x) * (1.0 - smoothstep(108.0, 126.0, p.x))
			* smoothstep(50.0, 105.0, p.y) * (1.0 - smoothstep(237.0, 277.0, p.y));
		float sway = (sin(clock * 3.0 - p.y * 0.055) * 2.1
			+ sin(clock * 5.0 - p.y * 0.085) * 0.55) * interior;
		vec3 shifted = texture(TEXTURE, UV + vec2(sway, 0.0) / PLATE).rgb;
		float cloth = min(cloth_weight(source.rgb), cloth_weight(shifted)) * interior;
		color = mix(color, shifted, cloth * 0.90);
		color *= 1.0 + cloth * 0.025 * sin(clock * 3.0 - p.y * 0.055);
	}
	// Wall lantern above the right door. Only the existing painted warm
	// highlights vary, with independent core and reflected-light envelopes.
	// No additional glow disc, particles, moving iron, or animated ground.
	if (p.x > 1030.0 && p.x < 1260.0 && p.y > 57.0 && p.y < 300.0) {
		vec2 wall = (p - vec2(1150.0, 151.0)) / vec2(120.0, 144.0);
		float light_area = 1.0 - smoothstep(0.08, 1.0, length(wall));
		float warm = smoothstep(0.06, 0.32, source.r - source.b)
			* smoothstep(0.10, 0.34, source.r);
		float shimmer = 0.061 * sin(clock * 11.0) + 0.032 * sin(clock * 19.0 + 0.7)
			+ 0.018 * sin(clock * 29.0 + 1.3);
		vec2 flame = (p - vec2(1151.0, 145.0)) / vec2(12.0, 18.0);
		float glass = 1.0 - smoothstep(0.1, 1.0, length(flame));
		color *= 1.0 + warm * light_area * shimmer + warm * glass * 0.045 * sin(clock * 23.0);
	}
	// Only loose dust falling from the original eaves. No texture displacement.
	bool right = p.x > 600.0;
	float age = elapsed - (right ? dust_at.y : dust_at.x);
	float distance_x = abs(p.x - (right ? 701.0 : 320.0));
	if (age >= 0.0 && age < 0.92 && p.y > 156.0 && p.y < 296.0
			&& distance_x < 0.88 * (right ? 78.0 : 110.0)) {
		float cell = floor(p.x / 12.0);
		float grain = fract(sin(cell * 31.47) * 163.7);
		float t = age - 0.24 * grain;
		float start_y = right ? 183.0 : 168.0;
		vec2 chip = vec2(12.0 * cell + 2.0 + grain * 8.0, start_y + t * t * (158.0 + grain * 200.0));
		float dust = 1.0 - smoothstep(0.52, 1.8, length((p - chip) * vec2(1.0, 0.63)));
		color += vec3(0.69, 0.47, 0.29) * dust * smoothstep(0.0, 0.06, t) * (1.0 - smoothstep(0.28, 0.65, t));
	}
	COLOR = vec4(clamp(color, 0.0, 1.0), source.a);
}
