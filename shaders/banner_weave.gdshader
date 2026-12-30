shader_type spatial;
render_mode cull_disabled;

// A worn sun and a long lower arm, following the same warp as the hem.
uniform sampler2D thread_map : source_color, filter_linear_mipmap, repeat_enable;
uniform float fill = 1.0;
uniform float unstitched = 0.0;
varying float height;
void vertex() {
	height = VERTEX.y;
}
float stroke(float d, float r) {
	float aa = max(0.003, 0.59*fwidth(d));
	return 1.0-smoothstep(r-aa,r+aa,abs(d));
}
void fragment() {
	vec2 p = UV2;
	float grime = texture(thread_map, UV*vec2(3.8,1.63)).r;
	float nap = texture(thread_map, UV*vec2(1.37,3.64)).g;
	float radius = length(p);
	float ring = stroke(radius-0.272,0.014);
	vec2 a = abs(p);
	float crossbar = stroke(p.y,0.014)*step(a.x,0.427);
	float spine = stroke(p.x,0.016)*step(-0.357,p.y)*step(p.y,0.521);
	float stops = stroke(a.x-0.376,0.017)*step(a.y,0.049);
	stops = max(stops,stroke(a.y-0.346,0.016)*step(a.x,0.05));
	float teeth = stroke(a.x-0.067,0.01)*step(a.y,0.036);
	teeth = max(teeth,stroke(a.y-0.069,0.011)*step(a.x,0.036));
	float gold = max(max(max(stops,teeth),max(spine,crossbar)),ring);
	float border = max(stroke(a.x-1.051,0.012),stroke(UV.y-0.077,0.009));
	gold = max(gold,border*(0.54+0.38*step(0.0,sin(184.0*UV.y))));
	gold *= smoothstep(0.24,0.64,grime+0.081*nap);
	float weft = sin(UV.y*403.0+3.4*nap)*sin(UV.x*611.0);
	float worn = clamp(grime*0.64+nap*0.33+weft*0.065,0.0,1.0);
	vec3 dye = mix(vec3(0.065,0.004,0.007),vec3(0.55,0.034,0.021),worn);
	dye *= 0.64+0.36*smoothstep(0.0,0.095,1.0-UV.y);
	vec3 yarn = mix(dye,vec3(0.98,0.58,0.176)*(0.48+0.5*worn),gold);
	// Expose the paler warp inside the detached roll. Keep the two
	// narrow red selvedges and the antique gold side stitching.
	float linen = step(0.835,UV.x)*smoothstep(0.0,0.14,unstitched+UV.y-1.0);
	linen *= smoothstep(0.84,0.854,UV.x)*(1.0-smoothstep(0.978,0.996,UV.x));
	linen *= 1.0-0.51*stroke(UV.x-0.952,0.005);
	yarn = mix(yarn,vec3(0.89,0.676,0.411)*(0.39+worn*0.57),linen);
	float edge = fill*1.94-0.22-height+0.09*(grime-0.8);
	if (edge<0.0) discard;
	if (!FRONT_FACING) NORMAL=-NORMAL;
	ALBEDO = yarn;
	METALLIC = 0.38*gold;
	ROUGHNESS = 0.9-0.31*gold;
	EMISSION = yarn*(0.14+0.206*gold+0.206*linen)+vec3(1.0,0.38,0.063)*exp(-17.0*edge)*0.7;
}
