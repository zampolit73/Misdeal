shader_type canvas_item;
render_mode unshaded;
// Exact approved two_captains_yard.webp. Animate interior folds only.
uniform float elapsed = 0.0;
uniform bool visible_motion_v2 = false;
const vec2 PLATE = vec2(1280.0,720.0);
float edge_dist(vec2 p, vec2 a, vec2 b) {
	vec2 d = b-a;
	return (d.x*(p.y-a.y)-d.y*(p.x-a.x))/length(d);
}
float cloth_mask(vec2 p, vec2 a, vec2 b, vec2 c, vec2 d) {
	float edge = min(min(edge_dist(p,a,b),edge_dist(p,b,c)),min(edge_dist(p,c,d),edge_dist(p,d,a)));
	return smoothstep(4.0,15.0,edge);
}
void fragment() {
	vec4 original = texture(TEXTURE,UV);
	vec2 p = UV*PLATE;
	vec3 col = original.rgb;
	if (visible_motion_v2 && p.y >= 150.0 && p.y < 254.0) {
		float left = cloth_mask(p,vec2(5.0,160.0),vec2(100.0,184.0),vec2(151.0,210.0),vec2(7.0,229.0));
		float middle = cloth_mask(p,vec2(244.0,172.0),vec2(326.0,188.0),vec2(414.0,221.0),vec2(320.0,221.0));
		float right = cloth_mask(p,vec2(896.0,240.0),vec2(1024.0,229.0),vec2(1016.0,246.0),vec2(899.0,250.0));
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
