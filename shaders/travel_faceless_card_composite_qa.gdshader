shader_type canvas_item;
render_mode unshaded;

// Candidate D: preserve the approved sprite transform and source colours.
// Use the actual blank-layer alpha to separate detached rewards from cloth.
uniform sampler2D table_plate : filter_linear, repeat_disable;
uniform sampler2D legacy_blank : filter_linear, repeat_disable;
uniform bool blank_card = false;
uniform bool fragmented_card = false;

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
	vec4 old = texture(legacy_blank, UV);
	// Detached payments/rewards use the actual source alpha. This includes
	// the bribe_scar pile at x~880, not only rewards beyond x=906.
	float detached_a = max(0.0, prop.a-old.a);
	// Keep the painted dark face of intact cards, but not a wide rectangle
	// of the underlying old cloth. Ash and fragments have no solid core.
	float core = blank_card
		? quad(p,vec2(786.0,357.0),vec2(857.0,357.0),vec2(825.0,389.0),vec2(742.0,388.0))
		: quad(p,vec2(790.0,359.0),vec2(865.0,366.0),vec2(823.0,395.0),vec2(736.0,389.0));
	float card_core = fragmented_card ? 0.0 : smoothstep(0.5,2.0,core);
	// Cloth is dark purple; preserve neutral and warm edge/fragment pixels,
	// including small gold coins and red embers within the source region.
	float neutral = smoothstep(-0.035,-0.005,prop.g-prop.b)*smoothstep(0.075,0.14,prop.g);
	float ember = smoothstep(0.13,0.23,prop.r-prop.b)*smoothstep(0.22,0.36,prop.r);
	float edge_material = max(neutral,ember);
	float card_region = smoothstep(715.0,725.0,p.x)*(1.0-smoothstep(872.0,880.0,p.x))
		*smoothstep(346.0,351.0,p.y)*(1.0-smoothstep(402.0,409.0,p.y));
	float difference = max(max(abs(prop.r-old.r),abs(prop.g-old.g)),abs(prop.b-old.b));
	float reward_edge = smoothstep(868.0,875.0,p.x)*smoothstep(344.0,350.0,p.y)
		* smoothstep(0.015,0.06,difference)*edge_material;
	float prop_a = max(detached_a,prop.a*max(card_core,max(card_region*edge_material,reward_edge)));
	// The current master contains a larger baked white card. Hide its whole
	// footprint with same-table cloth at BOTH times to preserve the original
	// smaller overlay scale before/after impact. Do not sample the rim.
	// Exact current-plate silhouette with extra clearance on the sloping
	// left edge. Fade above the table rim; no second card or rim sample.
	float baked = quad(q,vec2(876.0,318.0),vec2(965.0,318.0),vec2(926.0,365.0),vec2(820.0,361.0));
	float cloth_a = smoothstep(-7.0,-2.0,baked)*(1.0-smoothstep(365.0,369.0,q.y));
	// Retain actual local cloth folds. Avoid the bright candle-side donor
	// which made C look like a warm patch. Add only a restrained local grade.
	vec2 donor_uv = vec2(785.0+(q.x-875.0)*0.62,320.0+(q.y-320.0)*0.84)/vec2(1280.0,720.0);
	vec3 cloth = clamp(texture(table_plate,donor_uv).rgb+vec3(0.028,0.006,0.012)*smoothstep(845.0,970.0,q.x),vec3(0.0),vec3(1.0));
	float a = prop_a + cloth_a * (1.0-prop_a);
	vec3 rgb = (prop.rgb*prop_a + cloth*cloth_a*(1.0-prop_a))/max(a,0.00001);
	COLOR = vec4(rgb,a);
}
