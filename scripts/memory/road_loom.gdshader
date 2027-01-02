shader_type canvas_item;
render_mode unshaded;
uniform sampler2D tapestry : source_color, filter_linear_mipmap, repeat_disable;
uniform vec2 target = vec2(0.275,0.74);
uniform float phase : hint_range(0.0,1.0);
uniform float breath = 0.0;

// The map is a flat physical plane. The lens moves to the event while a second
// woven panel takes its place row by row. Do not distort either image.
void fragment() {
	float focus = smoothstep(0.0,0.72,phase);
	float frame = mix(1.0,0.365,focus);
	vec2 ctr = mix(vec2(0.5),clamp(target,vec2(0.183),vec2(0.817)),focus);
	vec2 at = clamp(ctr+(UV-0.5)*frame,vec2(0.0),vec2(1.0));
	vec3 map = texture(TEXTURE,at).rgb;
	vec3 scene = texture(tapestry,UV).rgb;
	float row = floor(UV.y*240.0);
	float fiber = fract(sin(mod(row,153.0)*17.27)*1451.87);
	float needle = length((UV-vec2(0.5))*vec2(0.94,1.02))
			+ 0.026*fiber + 0.009*sin(UV.x*31.0+floor(row*0.12));
	float delta = mix(-0.15,0.92,smoothstep(0.22,1.0,phase))-needle;
	float weave = smoothstep(-0.10,0.08,delta);
	vec3 col = mix(map,scene,weave);
	float stitch = (1.0-smoothstep(0.0,0.022,abs(delta)))*(0.2+0.8*fiber);
	col += vec3(0.34,0.22,0.095)*stitch;
	// A narrow sheen only on lit, warm floss. Keep deep yarn matte and faces stable.
	float gold = smoothstep(0.21,0.49,col.r-col.b) * smoothstep(0.52,0.85,col.g);
	float slant = UV.x+0.28*UV.y - (0.64+0.49*breath);
	float sheen = 1.0-smoothstep(0.0,0.145,abs(slant));
	col *= 0.955 + 0.034*(1.0-length(UV-0.5));
	col += (vec3(1.0)-col)*gold*sheen*vec3(0.12,0.14,0.10);
	COLOR = vec4(col,1.0);
}
