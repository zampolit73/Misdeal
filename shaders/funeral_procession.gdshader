shader_type canvas_item;
render_mode unshaded;

// Elapsed, warning progress, revival age, fury age. No wall-clock motion on pause.
uniform sampler2D source_plate : filter_nearest, repeat_disable;
uniform vec4 clock = vec4(0.0, 0.0, -1.0, -1.0);

float hash(vec2 p) {
	vec3 q = fract(p.xyx * vec3(0.1031, 0.1030, 0.0973));
	q += dot(q, q.yzx + 33.33);
	return fract((q.x + q.y) * q.z);
}

float veil(vec2 p) {
	vec2 i = floor(p);
	vec2 f = smoothstep(vec2(0.0), vec2(1.0), fract(p));
	return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x),
		mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y);
}

float pulse(float age, float peak, float end_at) {
	return smoothstep(0.0, peak, age) * (1.0 - smoothstep(peak, end_at, age));
}

// Fog at the far road drifts through the open leaves. The front strand fans
// out along the sill, below the ironwork. Cold backlight climbs on revival.
vec3 mist(vec2 p, vec3 base) {
	vec2 d = p - vec2(761.0, 276.0);
	float t = clock.x;
	float rise = pulse(clock.z, 0.28, 2.2);
	float aperture = 1.0 - smoothstep(31.0, 37.0, abs(d.x));
	float near = 1.0 - smoothstep(12.0, 20.0, abs(d.y - 10.0));
	float fringe = 1.0 - smoothstep(32.0, 78.0, abs(d.x));
	float depth = smoothstep(-26.0, 16.0, d.y);
	vec2 wind = vec2(d.x / (25.0 + depth * 12.0) - t * 0.45, d.y / 8.0 - t * 0.31);
	float n = veil(wind) * 0.64 + veil(wind * 2.35 + vec2(t * 0.52, 0.0)) * 0.36;
	float layer = 1.0 - smoothstep(3.0, 24.0, abs(d.y + 9.0 - 11.0 * n));
	float smoke = layer * aperture * (0.06 + 0.28 * n);
	smoke += near * fringe * smoothstep(0.27, 0.83, n) * 0.34;
	float column = (1.0 - smoothstep(6.0, 38.0, abs(d.x))) * aperture;
	float wisp = veil(vec2(d.x / 6.0, d.y / 20.0 + t * 1.8));
	float lift = smoothstep(-78.0, -4.0, d.y + 29.0 * max(0.0, clock.z));
	lift *= 1.0 - smoothstep(1.0, 26.0, d.y);
	lift *= smoothstep(-86.0, -54.0, d.y);
	base = mix(base, vec3(0.53, 0.63, 0.73), smoke);
	return base + rise * vec3(0.34, 0.57, 0.69) * (column * lift * (0.43 + 0.66 * wisp) + 0.52 * smoke);
}

vec3 candles(vec2 p, vec2 wick, vec3 base) {
	vec2 d = p - wick;
	float side = abs(wick.x - 761.0) / 710.0;
	float t = clock.x + wick.x;
	float flicker = sin(t * 9.3) * 0.46 + sin(t * 17.6) * 0.32 + sin(t * 5.2) * 0.22;
	float warning = smoothstep(0.0, 1.0, clock.y);
	float flare = pulse(clock.w - side * 0.43, 0.13, 1.15);
	float glow = pulse(clock.w, 0.12, 2.5);
	float heat = 0.44 * warning + flare + 0.28 * glow;
	float pool = 1.0 - smoothstep(0.0, 1.0, length(d / vec2(36.0, 28.0)));
	float flame = 1.0 - smoothstep(0.0, 1.0, length(d / vec2(15.0, 12.0)));
	float gold = smoothstep(0.28, 0.85, base.r) * flame;
	base += vec3(1.0, 0.56, 0.19) * (pool * (0.073 * flicker + 0.39 * heat) + gold * (0.22 * flicker + 0.55 * heat));
	return base + vec3(0.27, 0.054, 0.009) * glow * pool;
}

// The top seam is pinned. Each torn tongue lags the same gust by its length.
vec3 cloth(vec2 p, vec4 bounds, vec3 base) {
	vec2 q = (p - bounds.xy) / bounds.zw;
	float h = smoothstep(0.02, 0.98, q.y);
	float edge = smoothstep(0.0, 0.14, min(q.x, 1.0 - q.x)) * (1.0 - smoothstep(0.9, 1.0, q.y));
	float wave = clock.x * 2.35 - p.x * 0.009 - q.y * 3.6;
	float gust = 0.71 * sin(wave) + 0.29 * sin(1.67 * wave + q.x * 3.8);
	float hem = sin(clock.x * 4.2 - q.y * 6.1 + q.x * 5.4);
	vec2 shift = h * edge * vec2((4.6 * gust + hem) * bounds.z / 62.0, 1.3 * hem);
	vec3 sample_rgb = texture(source_plate, (p - round(shift)) / vec2(1280.0, 720.0)).rgb;
	float pigment = max(base.r - base.g, sample_rgb.r - sample_rgb.g);
	float silk = smoothstep(0.017, 0.084, pigment) * edge;
	float fold = sin(q.x * 11.0 + wave) * 0.17 + 0.13 * gust;
	return mix(base, sample_rgb * (1.0 + h * fold), silk);
}

void fragment() {
	vec2 p = UV * vec2(1280.0, 720.0);
	vec3 c = COLOR.rgb;
	if (p.x < 110.0) {
		c = cloth(p, vec4(25, 82, 68, 219), c);
		c = candles(p, vec2(53, 335), c);
	} else if (p.x < 320.0) {
		c = candles(p, vec2(263, 258), c);
	} else if (p.x < 450.0) {
		c = cloth(p, vec4(346, 161, 47, 109), c);
		c = candles(p, vec2(365, 279), c);
	} else if (p.x < 662.0) {
		c = cloth(p, vec4(598, 169, 62, 116), c);
		c = candles(p, vec2(582, 278), c);
	} else if (p.x < 841.0) {
		c = mist(p, c);
	} else if (p.x < 935.0) {
		c = cloth(p, vec4(860, 169, 57, 113), c);
		c = candles(p, vec2(864, 278), c);
	} else if (p.x < 1069.0) {
		c = candles(p, vec2(1030, 276), c);
	} else if (p.x < 1179.0) {
		c = candles(p, vec2(1121, 260), c);
	} else {
		c = cloth(p, vec4(1193, 127, 64, 184), c);
		c = candles(p, vec2(1229, 335), c);
	}
	COLOR = vec4(c, 1.0);
}
