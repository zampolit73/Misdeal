shader_type canvas_item;
render_mode unshaded;

// QA candidate only: source props stay at their original coordinates.
// The old cloth is discarded; the baked card is hidden by a feathered
// sample of the same V5 table surface, never a new painted asset.
uniform sampler2D table_plate : filter_linear, repeat_disable;

float edge(vec2 p, vec2 a, vec2 b) {
	vec2 d = b - a;
	return (d.x * (p.y - a.y) - d.y * (p.x - a.x)) / length(d);
}

float quad(vec2 p, vec2 a, vec2 b, vec2 c, vec2 d) {
	return min(min(edge(p,a,b),edge(p,b,c)),min(edge(p,c,d),edge(p,d,a)));
}

void fragment() {
	vec2 p = UV * vec2(1280.0,720.0);
	vec2 q = vec2(456.0,112.0) + p * vec2(0.55,0.63);
	vec4 prop = texture(TEXTURE, UV);
	// Preserve authored card, its lower-edge coins and burned embers.
	float card = quad(p,vec2(778.0,348.0),vec2(883.0,354.0),vec2(844.0,405.0),vec2(716.0,397.0));
	float reward = smoothstep(906.0,911.0,p.x) * smoothstep(345.0,351.0,p.y);
	float prop_a = prop.a * max(smoothstep(-2.0,0.0,card),reward);
	// Protect the entire original painted blank-card footprint and shadow.
	float baked = quad(q,vec2(881.0,320.0),vec2(963.0,320.0),vec2(923.0,363.0),vec2(826.0,361.0));
	float cloth_a = smoothstep(-12.0,-3.0,baked);
	vec3 cloth = texture(table_plate,(q-vec2(105.0,6.0))/vec2(1280.0,720.0)).rgb;
	float a = prop_a + cloth_a * (1.0-prop_a);
	vec3 rgb = (prop.rgb*prop_a + cloth*cloth_a*(1.0-prop_a))/max(a,0.00001);
	COLOR = vec4(rgb,a);
}
