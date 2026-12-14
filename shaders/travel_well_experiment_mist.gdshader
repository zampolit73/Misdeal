shader_type canvas_item;
render_mode unshaded;

// Two broad, slow ribbons of cool forest haze; actor and foreground layers
// remain in front, so silhouettes and the authored ground contact stay clear.
uniform float elapsed = 0.0;

void fragment() {
	vec2 p = UV * vec2(1280.0, 720.0);
	float drift = elapsed * 7.0;
	float first_y = 462.0
		+ sin(p.x * 0.004 + drift * 0.035) * 10.0
		+ sin(p.x * 0.011 - drift * 0.021) * 5.0;
	float second_y = 570.0 + sin(p.x * 0.003 - drift * 0.026) * 13.0;
	float first = 1.0 - smoothstep(24.0, 84.0, abs(p.y - first_y));
	float second = 1.0 - smoothstep(20.0, 76.0, abs(p.y - second_y));
	float lower_bound = smoothstep(385.0, 440.0, p.y);
	float upper_bound = 1.0 - smoothstep(630.0, 680.0, p.y);
	float slow_variation = 0.86 + 0.14 * sin(p.x * 0.018 + p.y * 0.009 + drift * 0.04);
	float density = max(first * 0.54, second * 0.38) * lower_bound * upper_bound * slow_variation;
	float alpha = 0.11 * density;
	COLOR = vec4(vec3(0.47, 0.56, 0.60), alpha);
}
