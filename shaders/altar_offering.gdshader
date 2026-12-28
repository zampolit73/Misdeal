shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
uniform float moment = -1.0;
uniform float age = 0.0;
uniform int branch = -1;
void fragment(){
	vec2 p=UV*2.0-1.0;
	float r=length(p);
	float t=max(moment,0.0);
	float a=atan(p.y,p.x+0.0001);
	float f=sin(p.x*17.0+age*2.2+sin(p.y*7.0-age));
	float ripple=sin(24.0*r-t*18.0+0.64*f);
	float swell=smoothstep(0.0,0.26,t);
	vec3 wine=vec3(0.076,0.007,0.016)*(1.0+0.2*f);
	if(branch==0){
		float marbling=0.5+0.5*sin(a*4.0+8.0*r+f+t*4.6);
		wine+=vec3(0.78,0.013,0.02)*(0.41+0.21*ripple+0.23*marbling)*swell;
	}
	if(branch==1) wine=mix(wine,vec3(0.008,0.009,0.014),swell);
	if(branch==2) wine=mix(wine,vec3(0.015,0.056,0.073),swell);
	float flash=exp(-9.0*abs(r-2.5*t))*smoothstep(0.0,0.05,t);
	wine+=vec3(1.0,0.64,0.32)*(flash*0.65+pow(max(0.0,sin(7.0*a+f*0.3+0.24*ripple)),12.0)*smoothstep(0.6,0.92,r)*0.46);
	ALBEDO=wine*(1.0-0.42*smoothstep(1.0,1.63,t));
	ALPHA=1.0-smoothstep(0.92,1.0,r);
}
