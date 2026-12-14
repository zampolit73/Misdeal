shader_type canvas_item;
render_mode unshaded;

// Low, slow forest mist. Kept below the original hero and foreground layers.
uniform float elapsed = 0.0;

void fragment() {
	vec2 p = UV * vec2(1280.0, 720.0);
	float drift = elapsed * 7.0;
	float first_y = 508.0
		+ sin(p.x * 0.004 + drift * 0.035) * 11.0
		+ sin(p.x * 0.011 - drift * 0.021) * 4.0;
	float second_y = 574.0 + sin(p.x * 0.003 - drift * 0.026) * 13.0;
	float first = 1.0 - smoothstep(18.0, 72.0, abs(p.y - first_y));
	float second = 1.0 - smoothstep(22.0, 82.0, abs(p.y - second_y));
	float lower_bound = smoothstep(410.0, 475.0, p.y);
	float upper_bound = 1.0 - smoothstep(630.0, 680.0, p.y);
	float slow_variation = 0.84 + 0.16 * sin(p.x * 0.018 + p.y * 0.009 + drift * 0.04);
	float density = max(first * 0.58, second * 0.30) * lower_bound * upper_bound * slow_variation;
	float alpha = 0.052 * density;
	COLOR = vec4(vec3(0.29, 0.39, 0.44), alpha);
}
