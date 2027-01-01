shader_type canvas_item;
render_mode unshaded;

// Pixel red values in regions.png are the original narrative IDs (1..24).
// The mask is data, so neither colour correction nor interpolation is valid.
uniform sampler2D regions : filter_nearest, repeat_disable;
uniform sampler2D aperture : hint_default_white, filter_linear, repeat_disable;
uniform int unlocked_mask = 0;
uniform int selected_id = 0;
uniform int hover_id = 0;
uniform int reveal_id = 0;
uniform float reveal : hint_range(0.0, 1.0) = 1.0;
uniform float clock = 0.0;
uniform bool miniature = false;

const vec2 PLATE = vec2(1122.0, 1402.0);
const vec3 BRASS = vec3(1.0, 0.65, 0.29);
varying vec4 tint;
varying float daylight;

void vertex() {
	tint = COLOR;
	float count = 0.0;
	for (int i = 0; i < 24; i++) {
		count += float((unlocked_mask >> i) & 1);
	}
	// Four stages of candlelight, with the full window lit only on completion.
	daylight = 0.13 * count / 24.0 + 0.19 * step(6.0,count) + 0.24 * step(13.0,count)
		+ 0.20 * step(19.0,count) + 0.24 * step(24.0,count);
}

int region_at(vec2 uv) {
	return int(texture(regions, uv).r * 255.0 + 0.5);
}

float seam(vec2 uv, int id, float width) {
	vec2 d = vec2(width, 0.0) / PLATE.x;
	vec2 e = vec2(0.0, width) / PLATE.y;
	float neighbours = float(region_at(uv + d) != id) + float(region_at(uv - d) != id)
		+ float(region_at(uv + e) != id) + float(region_at(uv - e) != id);
	// Include diagonals to soften the four-pixel steps in the authored map.
	vec2 a = (d + e) * 0.73;
	vec2 b = (d - e) * 0.73;
	float diagonals = float(region_at(uv + a) != id) + float(region_at(uv - a) != id)
		+ float(region_at(uv + b) != id) + float(region_at(uv - b) != id);
	return smoothstep(0.45, 2.9, neighbours + 0.62 * diagonals);
}

float pool(vec2 p, vec2 centre, vec2 radius) {
	vec2 d = (p - centre) / radius;
	return max(0.0, 1.0 - dot(d, d));
}

float flicker(float t, float seed) {
	return 0.49 + 0.24 * sin(t * 6.9 + seed) + 0.16 * sin(t * 11.2 + seed * 3.0)
		+ 0.11 * cos(t * 17.5 + seed * 2.0);
}

// Flicker stays close to the painted flame and its reflection. Never warp faces.
vec3 firelight(vec3 ink, vec2 p, float t) {
	float ridge = pool(p, vec2(865.0, 239.0), vec2(121.0, 78.0));
	float siege = pool(p, vec2(720.0, 487.0), vec2(119.0, 202.0));
	float field = max(ridge, siege);
	if (field > 0.0) {
		float heat = smoothstep(0.15, 0.49, ink.r - ink.b) * smoothstep(0.41, 0.88, ink.r);
		float glow = flicker(t, p.x * 0.061 + p.y * 0.018);
		float curl = sin(0.083 * p.x + sin(0.058 * p.y + 1.9 * t) * 1.5 + 0.6 * t);
		float drift = 0.5 + 0.5 * sin(0.087 * p.y + 3.2 * t + 1.5 * curl);
		ink += field * BRASS * (0.13 * (glow - 0.25) + heat * (0.52 * glow - 0.12));
		ink += field * (1.0 - heat) * vec3(0.087, 0.075, 0.068) * drift * (0.5 + 0.5 * curl);
	}
	return ink;
}

void fragment() {
	vec2 p = UV * PLATE;
	int id = region_at(UV);
	bool open_pane = id > 0 && ((unlocked_mask >> max(0, id - 1)) & 1) != 0;
	bool focused = id > 0 && id == selected_id;
	bool hovering = id > 0 && id == hover_id;
	bool inserting = open_pane && id == reveal_id && reveal < 1.0 && !miniature;

	// Keep carved stone and candles even with an empty profile. The region
	// map extends all the way to the edge of the rectangular source image.
	vec2 dome = vec2(p.x - 561.0, min(p.y - 530.0, 0.0)) / vec2(525.0, 546.0);
	float inset = min((1.0 - length(dome)) * 525.0, 1368.0 - p.y);
	float glass = smoothstep(-2.0, 5.0, inset);
	float candles = pool(p, vec2(17.0, 1253.0), vec2(48.0, 96.0))
		+ pool(p, vec2(203.0, 1311.0), vec2(68.0, 88.0))
		+ pool(p, vec2(1083.0, 1314.0), vec2(72.0, 93.0));
	glass *= 1.0 - smoothstep(0.0, 0.39, candles);

	vec4 original = texture(TEXTURE, UV);
	vec3 lit = original.rgb;
	vec3 result = lit * (0.82 + 0.17 * daylight);
	float edge = 0.0;
	float seed = float(id);
	vec3 smoke = vec3(0.058, 0.066, 0.078);
	if (!miniature && glass > 0.0) {
		if (!open_pane || focused || hovering || inserting) {
			edge = max(1.0 - smoothstep(3.0, 6.0, inset), seam(UV, id, 4.1));
		}
		if (!open_pane || inserting) {
			// Opaque rather than dimmed story art, including in the zoom view.
			float mist = sin(0.036 * p.x + 0.024 * p.y + 0.7 * sin(p.y * 0.037));
			float cloud = sin(0.023 * p.x - 0.019 * p.y + mist + seed);
			smoke += vec3(0.023, 0.026, 0.031) * (0.98 + 0.46 * mist + 0.41 * cloud + 0.27 * sin(seed * 1.65));
			vec2 cut = vec2(0.0076 * p.x + 0.0051 * p.y, 0.0079 * p.x - 0.0057 * p.y);
			cut += 0.056 * vec2(mist, cloud);
			vec2 facet = abs(fract(cut) - 0.5);
			float cutline = smoothstep(0.471, 0.499, max(facet.x, facet.y));
			float glint = fract(dot(floor(cut), vec2(0.293, 0.733)));
			smoke += vec3(0.013, 0.017, 0.025) * glint;
			float grain = fract(52.982 * fract(dot(floor(p), vec2(0.06711, 0.00584))));
			smoke *= 0.87 + grain * 0.26 - cutline * 0.53;
			smoke += vec3(0.035, 0.039, 0.048) * smoothstep(0.43, 0.47, facet.x) * glint;
			smoke += vec3(0.022, 0.032, 0.048) * pool(p, vec2(554.0, 279.0), vec2(487.0, 646.0));
			smoke += BRASS * (0.12 + 0.035 * daylight) * edge;
		}
	}
	if (inserting) {
		// Slide the new fragment into its own socket. Mask displaced pixels
		// again so a neighbouring, still locked story can never flash through.
		float fall = 1.0 - smoothstep(0.0, 0.5, reveal);
		vec2 uv = UV + vec2(-7.0, 54.0) * fall / PLATE;
		float coverage = float(region_at(uv) == id) * smoothstep(0.0, 0.37, reveal);
		lit = mix(smoke, texture(TEXTURE, uv).rgb, coverage);
	}
	if (open_pane && !miniature) {
		lit = firelight(lit, p, clock);
	}
	vec3 pane = open_pane ? lit * (0.84 + 0.08 * daylight) : smoke;
	if (!miniature) {
		if (focused || hovering || inserting) {
			float pulse = 0.5 + 0.5 * sin(clock * 2.1 + seed);
			float halo = max(1.0 - smoothstep(3.0, 12.0, inset), seam(UV, id, 10.0));
			float power = hovering ? 1.0 : 0.82;
			if (inserting) {
				power *= smoothstep(0.09, 0.40, reveal);
			}
			if (!open_pane) {
				power *= 0.46;
			}
			pane *= 1.0 + 0.19 * power;
			pane += BRASS * power * (0.018 + edge * (0.56 + 0.10 * pulse) + halo * 0.20);
		}
		if (inserting) {
			float trace = p.y * 0.017 + p.x * 0.007 - reveal * 12.0;
			float flare = smoothstep(0.18, 0.48, reveal) * (1.0 - smoothstep(0.60, 0.99, reveal));
			float glint = smoothstep(0.36, 1.0, sin(trace));
			pane += BRASS * flare * (0.065 + 0.19 * glint + edge * (0.34 + glint * 0.51));
		}
		if (unlocked_mask == 16777215 && reveal_id > 0 && reveal < 1.0) {
			float sweep = UV.x + UV.y * 0.31 - mix(-0.39, 1.70, smoothstep(0.34, 1.0, reveal));
			float beam = 1.0 - smoothstep(0.0, 0.36, abs(sweep));
			pane += vec3(1.0, 0.77, 0.46) * beam * (0.038 + lit * 0.32);
		}
	}
	result = mix(result, pane, glass);
	if (candles > 0.0 && !miniature) {
		float flick = flicker(clock, floor(p.x / 150.0));
		result += candles * BRASS * (0.055 + 0.075 * daylight + 0.23 * flick);
	}
	if (!miniature && p.y > 1334.0) {
		float sill = smoothstep(1334.0,1392.0,p.y);
		vec3 reflection = mix(vec3(0.13,0.035,0.006), vec3(0.015,0.063,0.087),UV.x);
		result += sill * reflection * daylight * (0.89 + 0.11 * sin(p.x * 0.02 + clock));
	}
	if (miniature) {
		// Placement of the small pane inside the original 322 x 260 table icon.
		vec2 window_uv = (UV * vec2(195.0, 182.0) + vec2(72.0, 8.0)) / vec2(322.0, 260.0);
		vec4 shrine = texture(aperture, window_uv);
		// Retain the original veiled figure beneath missing panes. Sampling
		// the landscape across the table pixel avoids sparks of aliased gold.
		if (open_pane) {
			vec2 dx = vec2(2.35, 0.0) / PLATE;
			vec2 dy = vec2(0.0, 2.85) / PLATE;
			vec3 sample_rgb = lit * 2.0;
			sample_rgb += texture(TEXTURE,UV+dx).rgb + texture(TEXTURE,UV-dx).rgb;
			sample_rgb += texture(TEXTURE,UV+dy).rgb + texture(TEXTURE,UV-dy).rgb;
			sample_rgb += texture(TEXTURE,UV+dx+dy).rgb + texture(TEXTURE,UV+dx-dy).rgb;
			sample_rgb += texture(TEXTURE,UV-dx+dy).rgb + texture(TEXTURE,UV-dx-dy).rgb;
			result = sample_rgb * 0.114;
		}
		original.a *= shrine.a * (open_pane ? 0.96 : 0.0);
	}
	COLOR = vec4(result, original.a) * tint;
}
