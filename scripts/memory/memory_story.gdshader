shader_type canvas_item;
render_mode unshaded;
uniform vec2 cell = vec2(0.0);
uniform float clock = 0.0;

void fragment() {
	// Only the interior of the current panorama can be sampled.
	vec2 local = mix(vec2(0.012,0.041),vec2(0.988,0.96),UV);
	vec4 art = texture(TEXTURE, (cell + local) / vec2(2.0,4.0));
	vec2 margins = min(UV,1.0-UV);
	float rim = smoothstep(0.0,0.113,margins.x) * smoothstep(0.0,0.20,margins.y);
	float warmth = smoothstep(0.38,0.86,art.r-art.b*0.6);
	art.rgb *= 0.91 + warmth*(0.14+0.12*sin(clock*5.3+UV.x*35.0));
	COLOR = vec4(art.rgb,art.a * rim * COLOR.a);
}
