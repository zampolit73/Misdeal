shader_type canvas_item;
render_mode unshaded;

// Preview coordinates belong ONLY to the existing D281 1280x720 clean plate.
uniform float motion_seconds = 0.0;
varying vec4 tint;

void vertex() {
	tint = COLOR;
}

float zone(vec2 p, vec2 center, vec2 radius) {
	return 1.0 - smoothstep(0.25, 1.0, length((p - center) / radius));
}

float candle(vec2 p, vec2 center, float phase, float t) {
	float flicker = 0.5 + 0.32 * sin(t * 7.1 + phase) + 0.18 * sin(t * 13.7 + phase * 2.0);
	return zone(p, center, vec2(34.0, 42.0)) * (flicker - 0.45);
}

float smoke(vec2 p, vec2 origin, float phase, float t) {
	float rise = origin.y - p.y;
	float envelope = smoothstep(3.0, 18.0, rise) * (1.0 - smoothstep(53.0, 90.0, rise));
	float center = origin.x + sin(rise * 0.075 + t * 0.9 + phase) * (2.0 + rise * 0.07);
	float distance = (p.x - center) / (2.2 + max(rise, 0.0) * 0.045);
	float plume = exp(-distance * distance);
	return envelope * plume * (0.45 + 0.35 * sin(rise * 0.11 - t * 1.3 + phase));
}

void fragment() {
	vec2 size = vec2(1280.0, 720.0);
	vec2 p = UV * size;
	float t = motion_seconds;
	// Breathe through the cloth only. Face, beard, hands and table stay fixed.
	float robe = zone(p, vec2(500.0, 205.0), vec2(65.0, 49.0))
		+ zone(p, vec2(775.0, 206.0), vec2(69.0, 50.0));
	vec2 offset = vec2(0.55 * sin(t * 1.4), 1.35 * sin(t * 1.4)) * robe;
	vec4 base = texture(TEXTURE, (p + offset) / size);
	float light = candle(p, vec2(60.0, 185.0), 0.0, t)
		+ candle(p, vec2(108.0, 199.0), 1.7, t)
		+ candle(p, vec2(136.0, 221.0), 3.1, t)
		+ candle(p, vec2(393.0, 109.0), 2.2, t)
		+ candle(p, vec2(850.0, 113.0), 4.3, t)
		+ candle(p, vec2(1238.0, 203.0), 5.2, t);
	base.rgb *= 1.0 + light * vec3(0.16, 0.11, 0.055);
	float haze = smoke(p, vec2(60.0, 180.0), 1.0, t)
		+ smoke(p, vec2(1238.0, 198.0), 3.0, t);
	base.rgb = mix(base.rgb, vec3(0.53, 0.47, 0.40), clamp(haze * 0.075, 0.0, 0.09));
	COLOR = base * tint;
}
