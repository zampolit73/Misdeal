shader_type canvas_item;
render_mode unshaded;

uniform vec2 cell = vec2(0.0);
uniform float clock = 0.0;
uniform float elapsed = 0.0;
uniform float focus = 0.5;

void fragment() {
	// The focal point and the thumbnail use the same position inside one cell.
	float width = 0.576 + 0.052 * exp(-elapsed * 0.63);
	float left = clamp(focus - 0.5 * width, 0.0, 1.0 - width);
	vec2 q = vec2(left + width * UV.x, UV.y);
	vec2 local = mix(vec2(0.012,0.044),vec2(0.988,0.96),q);
	vec3 art = texture(TEXTURE, (cell + local) / vec2(2.0,4.0)).rgb;
	float edge = min(UV.x,1.0-UV.x);
	float warmth = smoothstep(0.4,0.85,art.r-art.b*0.6);
	art *= 0.96 + warmth*(0.075 + 0.10*sin(clock*5.3+UV.x*35.0));
	art *= 0.73 + 0.29*smoothstep(0.0,0.28,edge);
	art += vec3(0.014,0.024,0.04);
	// Keep the four counters and chapter name legible even against the sunrise.
	float sky = 0.18*smoothstep(0.01,0.17,UV.y)+0.82*smoothstep(0.29,0.445,UV.y);
	float horizon = 1.0-smoothstep(0.55,0.84,UV.y);
	COLOR = vec4(art, sky * horizon * COLOR.a);
}
