shader_type canvas_item;
render_mode unshaded;
// Exact approved watchtower_whistle.webp, 1280x720.
// Rain is a sparse, deterministic painted-weather overlay behind actors.
// No displacement of the plate, no full-screen flash, no floor changes.
uniform float elapsed = 0.0;
uniform bool visible_motion_v2 = false;
const vec2 PLATE = vec2(1280.0,720.0);
float hash_cell(vec2 cell) {
	return fract(sin(dot(cell,vec2(127.1,311.7)))*43758.5453);
}
float rain_layer(vec2 p, vec2 spacing, float speed, float lean, float density) {
	// In the moving cell coordinates, streaks descend and drift together.
	vec2 q = vec2(p.x-lean*p.y,p.y-elapsed*speed);
	vec2 cell = floor(q/spacing);
	vec2 local = mod(q,spacing);
	float h = hash_cell(cell);
	if (h > density) { return 0.0; }
	float x0 = (0.18+0.64*hash_cell(cell+vec2(17.0,9.0)))*spacing.x;
	float len = mix(5.5,12.0,hash_cell(cell+vec2(3.0,21.0)));
	float y0 = (0.10+0.35*hash_cell(cell+vec2(9.0,7.0)))*spacing.y;
	float width = mix(0.55,0.95,h);
	float stroke = (1.0-smoothstep(0.18,width,abs(local.x-x0)));
	float trail = smoothstep(y0,y0+2.0,local.y)*(1.0-smoothstep(y0+len-3.0,y0+len,local.y));
	return stroke*trail*(0.62+0.38*hash_cell(cell+vec2(4.0,19.0)));
}
void fragment() {
	vec4 original = texture(TEXTURE,UV);
	vec2 p = UV*PLATE;
	vec3 col = original.rgb;
	if (visible_motion_v2 && p.y < 315.0) {
		// Avoid uniform brightness across sky and retain readable horizon,
		// tree silhouettes and tactical foreground.
		float fade = 1.0-smoothstep(230.0,315.0,p.y);
		float luma = dot(original.rgb,vec3(0.299,0.587,0.114));
		float contrast = mix(1.0,0.55,smoothstep(0.18,0.65,luma));
		float distant = rain_layer(p,vec2(13.0,35.0),67.0,-0.045,0.73);
		float near_rain = rain_layer(p+vec2(107.0,53.0),vec2(25.0,57.0),112.0,-0.08,0.68);
		float opacity = fade*contrast*(0.105*distant+0.18*near_rain);
		col = mix(col,vec3(0.59,0.64,0.68),clamp(opacity,0.0,0.24));
	}
	COLOR = vec4(col,original.a);
}
