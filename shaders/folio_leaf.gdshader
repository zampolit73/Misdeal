shader_type canvas_item;
render_mode unshaded;
uniform sampler2D next_page : hint_screen_texture, repeat_disable, filter_linear;
varying vec4 surface;
void vertex() {
	surface = COLOR;
}
void fragment() {
	if (surface.b > 0.5) {
		COLOR = vec4(0.095,0.034,0.012,surface.a);
	} else {
		vec3 ink = surface.g > 0.5 ? texture(next_page,UV).rgb : texture(TEXTURE,UV).rgb;
		COLOR = vec4(ink*surface.r,1.0);
	}
}
