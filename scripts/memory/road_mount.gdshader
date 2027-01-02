shader_type canvas_item;
render_mode unshaded;

// The binding and original map share the same moving loom and UVs.
uniform sampler2D panel : source_color, filter_linear_mipmap, repeat_disable;
uniform vec4 seat;
uniform float focus = 0.0;
varying vec4 loom_light;

void vertex() {
	loom_light = COLOR;
}

void fragment() {
	vec4 binding = texture(TEXTURE,UV);
	vec2 at = (UV-seat.xy) / seat.zw;
	vec2 edge = min(at,1.0-at);
	float rim = min(edge.x,edge.y);
	// Slight negative bias keeps the sails and the mill legible in the small view.
	vec3 art = texture(panel,clamp(at,vec2(0.0),vec2(1.0)),-0.32).rgb;
	art = max((art-0.24)*1.27+0.265,vec3(0.0));
	art *= mix(0.72,1.0,smoothstep(0.0,0.062,rim));
	float inside = smoothstep(-0.004,0.004,rim);
	vec3 cloth = mix(binding.rgb,art,inside);
	float brass = smoothstep(0.12,0.43,cloth.r-cloth.b)*smoothstep(0.25,0.7,cloth.g);
	// Light follows the pleats. Dark velvet and the text band stay matte.
	float glint = brass*(0.18+focus*0.35)*smoothstep(0.93,1.17,loom_light.r);
	// A separate light value is needed here since TEXTURE multiplies fragment COLOR.
	COLOR = vec4(cloth*loom_light.rgb+(1.0-cloth)*glint*vec3(1.0,0.8,0.48), binding.a*loom_light.a);
}
