shader_type canvas_item;
render_mode unshaded;
void fragment() {
	// Fade only the outer strokes of the portrait into the charcoal leaf.
	vec2 p = UV * 2.0 - 1.0;
	float ragged = .017*sin(p.y*37.0+p.x*39.0)+.012*sin(125.0*p.x-58.0*p.y);
	float edge = max(abs(p.x), abs(p.y));
	float fade = 1.0 - smoothstep(0.79,0.993,edge+ragged+0.09*pow(abs(p.x*p.y),3.0));
	COLOR.a *= fade;
}
