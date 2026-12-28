shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
uniform bool debt;
uniform float progress;
uniform float tick;

float dust(vec2 q) {
	vec3 w=fract(vec3(q.xyx)*vec3(0.1031,0.11369,0.13787));
	w+=dot(w,w.yzx+27.23);
	return fract((w.x+w.y)*w.z);
}
float noise_at(vec2 q) {
	vec2 k=floor(q), f=fract(q);
	f=f*f*(3.-2.*f);
	return mix(mix(dust(k),dust(k+vec2(1.,0.)),f.x),mix(dust(k+vec2(0.,1.)),dust(k+vec2(1.)),f.x),f.y);
}
void fragment() {
	// Match the charring front of the vellum, then shear the tongues upward.
	vec2 p=vec2(UV.x-0.5,0.5-UV.y)*vec2(1.54,2.83);
	p.y+=0.388;
	float h=p.y-1.176+2.45*progress;
	vec2 q=p*vec2(7.,3.2)-vec2(0.,tick*6.);
	float twist=noise_at(q*0.49)-0.5;
	q.x += twist*3.1+0.51*sin(q.y+p.x*3.4);
	float tongue=noise_at(q)*0.61+noise_at(q*2.26)*0.25+noise_at(q*4.48)*0.14;
	float edge=tongue-0.54*h-0.206-1.94*max(abs(p.x)-0.51,0.);
	float alpha=smoothstep(-0.025,0.108,edge)*smoothstep(-0.061,0.097,h);
	alpha*=smoothstep(0.,0.109,progress)*(1.-smoothstep(0.845,1.,progress));
	alpha*=1.-smoothstep(0.611,0.732,abs(p.x));
	vec3 ash=mix(vec3(1.,0.091,0.018),vec3(1.,0.883,0.42),smoothstep(0.04,0.53,edge));
	vec3 eclipse=mix(vec3(0.61,0.239,1.),vec3(0.009,0.004,0.017),smoothstep(0.,0.169,edge));
	ALBEDO=debt ? eclipse : ash;
	ALPHA=alpha;
}
