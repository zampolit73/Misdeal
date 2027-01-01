shader_type canvas_item;
render_mode unshaded;

// Exact 1280x720 courtyard B. No motion or color change below y=300.
uniform float elapsed = 0.0;
uniform float reaction_strength = 0.0; // shared clock lifecycle; no battle pulse
// Registered scene only. Keep the historical B comparison untouched.
uniform bool gate_chains = false;
uniform vec2 tension = vec2(0.0);
uniform vec2 released_at = vec2(-10.0);
const vec2 PLATE = vec2(1280.0, 720.0);

float cloth_weight(vec3 s) {
	return smoothstep(0.025, 0.115, s.r - max(s.g, s.b))
		* (1.0 - smoothstep(0.52, 0.75, s.r));
}

// Worn iron with an amber rim on the lit side, a cool return and an ink edge.
vec3 iron_link(vec3 under, vec2 q, vec2 radius, float width, float light) {
	vec2 uv = q / radius;
	float bevel = (length(uv) - 1.0) * radius.y;
	float cut = abs(bevel) - width;
	float rim = clamp(-dot(uv, vec2(0.48, 0.87)) * bevel / width, 0.0, 1.0);
	vec3 iron = vec3(0.16, 0.135, 0.126) + vec3(0.19, 0.17, 0.15) * rim
		+ vec3(0.77, 0.49, 0.22) * light * (0.23 + 0.85 * rim);
	vec3 ink = mix(vec3(0.038, 0.024, 0.028), iron, 1.0 - smoothstep(-0.85, 0.25, cut));
	return mix(under, ink, 1.0 - smoothstep(0.58, 1.52, cut));
}

// A falling chain accelerates from the taut position. The lighter links
// oscillate on either side while the heavy ring swings on its own pivot.
vec3 gate(vec3 base, vec2 p, bool right) {
	vec2 center = right ? vec2(701.0, 199.0) : vec2(320.0, 184.0);
	float half_span = right ? 78.0 : 110.0;
	float age = elapsed - (right ? released_at.y : released_at.x);
	float pull = right ? tension.y : tension.x;
	float decay = age < 2.0 ? exp(-4.4 * age) : 0.0;
	float swing = decay * sin(age * 17.0);
	float load = pull + decay * (cos(age * 17.0) + 0.26 * sin(age * 17.0));
	float heat = pull + decay;
	float sag = (right ? 36.0 : 45.0) * (1.0 - 0.84 * load);
	float lean = sin(elapsed * 2.3 + center.x) * 0.9 + swing * 9.0;
	vec2 q = p - center;
	float u = q.x / half_span;
	float weight = max(0.0, 1.0 - u * u);
	float lift = 3.0 * u - 2.0;
	float radius = abs(u);
	// Restrict reflected light and a short lateral rattle to the iron bars.
	float bars = (1.0 - smoothstep(0.68, 0.84, radius)) * smoothstep(6.0, 22.0, p.y - 200.0)
		* (1.0 - smoothstep(275.0, 298.0, p.y));
	float sweep = 1.0 - smoothstep(0.0, 0.65, abs(u + 0.66 - heat * 1.32));
	base += vec3(0.40, 0.20, 0.064) * bars * heat * (0.2 + sweep) * smoothstep(0.03, 0.26, base.r);

	float light = 0.37 + heat * 0.65 + 0.15 * sin(9.0 * u + elapsed * 1.3);
	float ripple = 6.0 * swing * sin(7.0 * u);
	float drop = lift + weight * (sag + ripple);
	float pitch = half_span / (right ? 7.0 : 10.0);
	float d = (q.y - drop) / length(vec2(1.0, 2.0 * u * sag / half_span));
	if (radius < 1.0 && abs(d) < 10.0) {
		float index = round(q.x / pitch);
		float dx = q.x - pitch * index;
		vec2 link = vec2(dx, d);
		base *= 0.98 - 0.48 * (1.0 - smoothstep(1.0, 4.0, abs(d - 5.0)));
		// Alternate broad links and narrow, edge-on links.
		bool edge = mod(index, 2.0) > 0.5;
		base = iron_link(base, link, vec2(pitch * 0.58, edge ? 1.5 : 3.45), 1.24, light * (edge ? 0.62 : 1.0));
	}
	if (abs(abs(q.x) - half_span) < 10.0) {
		base = iron_link(base, vec2(abs(q.x) - half_span, q.y - lift), vec2(5.2, 6.4), 1.8, light);
	}
	if (abs(q.x) < 29.0) {
		vec2 ring = q - vec2(0.0, sag - 2.0);
		ring.x -= lean * clamp(ring.y / 16.0, 0.0, 1.0);
		base = iron_link(base, ring - vec2(0.0, 16.0), vec2(9.5, 10.3), 2.2, light);
		base = iron_link(base, ring - vec2(0.0, 3.5), vec2(2.1, 5.0), 1.7, light + 0.13);
	}
	// Loose grit from the eaves drops behind the latch. No particles on the floor.
	if (age < 0.92 && radius < 0.88 && p.y < 296.0) {
		float cell = floor(p.x / 12.0);
		float grain = fract(sin(cell * 31.47) * 163.7);
		float t = age - 0.24 * grain;
		vec2 chip = vec2(12.0 * cell + 2.0 + grain * 8.0, center.y - 16.0 + t * t * (158.0 + grain * 200.0));
		float dust = 1.0 - smoothstep(0.52, 1.8, length((p - chip) * vec2(1.0, 0.63)));
		base += vec3(0.69, 0.47, 0.29) * dust * smoothstep(0.0, 0.06, t) * (1.0 - smoothstep(0.28, 0.65, t));
	}
	return base;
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
	if (gate_chains && p.y > 156.0 && p.y < 300.0 && ((p.x > 199.0 && p.x < 441.0) || (p.x > 612.0 && p.x < 790.0))) {
		bool right = p.x > 600.0;
		float age = elapsed - (right ? released_at.y : released_at.x);
		if (age < 0.55 && p.y > 205.0) {
			vec2 local = p - (right ? vec2(695.0, 252.0) : vec2(307.0, 252.0));
			float mask = 1.0 - smoothstep(0.65, 1.0, length(local / vec2(57.0, 46.0)));
			float kick = 4.5 * mask * sin(49.0 * age) * exp(-8.0 * age);
			color = texture(TEXTURE, UV + vec2(kick, 0.0) / PLATE).rgb;
		}
		color = gate(color, p, right);
	}
	COLOR = vec4(clamp(color, 0.0, 1.0), source.a);
}
