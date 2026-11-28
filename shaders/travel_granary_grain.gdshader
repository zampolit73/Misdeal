shader_type canvas_item;
// The authored full-frame floor texture is progressively uncovered along its
// existing grain trail. The terminal state is pixel-identical to the source.
uniform float progress : hint_range(0.0, 1.0) = 0.0;
void fragment() {
	vec2 p = UV * vec2(1280.0, 720.0);
	vec2 start = vec2(572.0, 490.0);
	vec2 path = vec2(152.0, 96.0);
	float along = clamp(dot(p - start, path) / dot(path, path), 0.0, 1.0);
	// Irregular tiny clusters rather than a rectangular wipe.
	float jitter = fract(sin(dot(floor(p * 0.65), vec2(12.9898, 78.233))) * 43758.5453) * 0.09;
	float reveal = smoothstep(along + jitter - 0.07, along + jitter + 0.04, progress);
	if (progress <= 0.0) reveal = 0.0;
	if (progress >= 1.0) reveal = 1.0;
	COLOR.a *= reveal;
}
