shader_type canvas_item;
render_mode unshaded;
// Two Captains Yard V12 proposal. Animate interior folds only.
uniform float elapsed = 0.0;
uniform bool visible_motion_v2 = false;
const vec2 PLATE = vec2(1280.0,720.0);
float edge_dist(vec2 p, vec2 a, vec2 b) {
	vec2 d = b-a;
	return (d.x*(p.y-a.y)-d.y*(p.x-a.x))/length(d);
}
float cloth_mask(vec2 p, vec2 a, vec2 b, vec2 c, vec2 d) {
	float edge = min(min(edge_dist(p,a,b),edge_dist(p,b,c)),min(edge_dist(p,c,d),edge_dist(p,d,a)));
	return smoothstep(4.0,12.0,edge);
}
void fragment() {
	vec4 original = texture(TEXTURE,UV);
	vec2 p = UV*PLATE;
	vec3 col = original.rgb;
	if (visible_motion_v2 && p.y >= 143.0 && p.y < 269.0) {
		float linen = cloth_mask(p,vec2(0.0,145.0),vec2(112.0,155.0),vec2(168.0,206.0),vec2(1.0,193.0));
		float hem = cloth_mask(p,vec2(78.0,208.0),vec2(167.0,211.0),vec2(150.0,238.0),vec2(86.0,244.0));
		float left = max(linen,hem);
		float middle = cloth_mask(p,vec2(244.0,168.0),vec2(351.0,185.0),vec2(417.0,227.0),vec2(316.0,213.0));
		float right = cloth_mask(p,vec2(888.0,247.0),vec2(1018.0,232.0),vec2(1009.0,262.0),vec2(895.0,264.0));
		float mask = max(left,max(middle,right));
		if (mask > 0.0) {
			float phase = p.x*0.058+p.y*0.065-elapsed*2.9+middle*0.6+right*1.5;
			float gust = 0.68+0.32*sin(elapsed*0.87);
			vec2 shift = mask*gust*vec2(1.4*sin(phase+0.7),3.6*sin(phase));
			col = mix(col,texture(TEXTURE,UV+shift/PLATE).rgb,mask*0.94);
			col *= 1.0+mask*gust*0.065*cos(phase);
		}
	}
	COLOR = vec4(col,original.a);
}
