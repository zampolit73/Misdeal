shader_type canvas_item;
render_mode unshaded;

// Signed offsets in the original 1280x720 painting. This is a backdrop pass
// only: never sample/modify the floor, units, UI or the wave-II screen.
uniform sampler2D source_plate : filter_nearest, repeat_disable;
uniform float elapsed = 0.0;
uniform float wind_strength : hint_range(0.0, 1.0) = 1.0;
const vec2 PLATE = vec2(1280.0, 720.0);

float window_mask(float x, float lo, float hi, float feather) {
	return smoothstep(lo, lo + feather, x) * (1.0 - smoothstep(hi - feather, hi, x));
}

vec2 cloth_motion(vec2 p, float t) {
	// Two independent pieces of cloth. Their knots and visible support poles
	// are held in place; the free lower canvas carries the most displacement.
	float broad = window_mask(p.x, 843.0, 1198.0, 35.0)
		* window_mask(p.y, 77.0, 184.0, 26.0);
	float posts = smoothstep(6.0, 17.0, abs(p.x - 867.0))
		* smoothstep(5.0, 17.0, abs(p.x - 1175.0));
	float sag = 0.62 + 0.38 * sin((p.x - 843.0) / 355.0 * 3.141593);
	float breeze = sin(p.x * 0.028 - t * 3.1) * 0.76 + sin(p.x * 0.052 - t * 5.2) * 0.24;
	float tan = window_mask(p.x, 596.0, 694.0, 17.0) * window_mask(p.y, 101.0, 170.0, 16.0);
	return vec2(1.7 * broad * posts * sin(t * 2.3 + p.x * 0.022),
		7.0 * broad * posts * sag * breeze + 3.1 * tan * sin(p.x * 0.07 + t * 2.7));
}

vec3 shutter(vec3 base, vec2 p, vec2 latch, vec2 half_box, float amount) {
	float x = p.x - latch.x;
	float y = p.y - latch.y;
	float face = window_mask(x, -half_box.x, half_box.x, 5.0)
		* window_mask(y, -half_box.y, half_box.y, 6.0);
	// At rest this is exactly the painting. Before contact, the left and
	// right panels sit slightly apart, showing a pinched dark interior seam.
	float direction = x < 0.0 ? -1.0 : 1.0;
	vec2 sample_px = p - vec2(direction * amount * 1.8 * face, 0.0);
	vec3 door = texture(source_plate, sample_px / PLATE).rgb;
	float seam = (1.0 - smoothstep(amount * 1.45, amount * 1.8 + 0.6, abs(x))) * face;
	door = mix(door, door * vec3(0.39, 0.32, 0.25), seam * amount);
	return mix(base, door, face * smoothstep(0.0, 0.12, amount));
}

void fragment() {
	vec2 p = UV * PLATE;
	vec4 paint = texture(source_plate, UV);
	if (p.y < 249.0) {
		vec2 offset = cloth_motion(p, elapsed) * wind_strength;
		paint = texture(source_plate, (p + offset) / PLATE);
		// Two latches close in sequence on entering the market, never loop.
		float first = 1.0 - smoothstep(0.48, 0.82, elapsed);
		float second = 1.0 - smoothstep(1.02, 1.46, elapsed);
		paint.rgb = shutter(paint.rgb, p, vec2(503.0, 192.0), vec2(24.0, 31.0), first);
		paint.rgb = shutter(paint.rgb, p, vec2(648.0, 198.0), vec2(58.0, 40.0), second);
	}
	COLOR = paint;
}
