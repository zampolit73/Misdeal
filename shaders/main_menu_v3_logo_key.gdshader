shader_type canvas_item;
render_mode unshaded;

// Scoped to the V3 preview. Derived from the existing ClassSelect logo key.
varying vec4 tint;
void vertex() {
	tint = COLOR;
}
void fragment() {
	vec4 tex = texture(TEXTURE, UV);
	float brightness = max(tex.r, max(tex.g, tex.b));
	float ivory = smoothstep(0.31, 0.52, brightness) * smoothstep(0.14, 0.27, tex.g);
	float ruby = smoothstep(0.23, 0.46, tex.r - tex.g * 0.58) * (1.0 - smoothstep(0.19, 0.35, tex.g));
	COLOR = vec4(tex.rgb, tex.a * max(ivory, ruby)) * tint;
}
