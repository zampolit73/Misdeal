shader_type spatial;
render_mode unshaded, cull_disabled;

uniform float ignition = -1.0;
uniform int branch = -1;
uniform float opacity = 1.0;

float stroke(vec2 p,vec2 a,vec2 b){
	vec2 edge=b-a;
	return length(p-a-edge*clamp(dot(p-a,edge)/dot(edge,edge),0.0,1.0));
}
float glyph(vec2 p,int k){
	if(k==6) return min(abs(abs(p.x)-0.255)+max(0.0,abs(p.y)-0.34),
		min(abs(p.x)+max(0.0,abs(p.y)-0.34),abs(abs(p.y)-0.34)+max(abs(p.x)-0.35,0.0)));
	if(k>=7) p.x=-p.x;
	float s=abs(p.x)+max(0.0,abs(p.y)-0.37);
	int f = min(k,12-k);
	if(f==0) return min(s,stroke(vec2(abs(p.x),p.y),vec2(0.27,0.16),vec2(0,-0.28)));
	if(f==1) return min(s,stroke(vec2(abs(p.x),p.y),vec2(0,-0.08),vec2(0.29,-0.345)));
	if(f==2) return min(s,abs(abs(p.x)+abs(p.y)*0.76-0.245)*0.82);
	if(f==3) return min(stroke(p,vec2(-0.25,-0.3),vec2(0.25,0.29)),abs(abs(p.x)-0.25)+max(abs(p.y)-0.35,0.0));
	if(f==4) return min(s,min(stroke(p,vec2(0,0.18),vec2(0.27,-0.01)),stroke(p,vec2(0,-0.06),vec2(0.27,-0.29))));
	return min(stroke(abs(p),vec2(0.24,0.318),vec2(0,0)),s);
}

void fragment(){
	float slot=UV.x*13.0;
	int k=int(floor(slot));
	vec2 p=vec2(fract(slot)-0.5,UV.y-0.5);
	float g=glyph(p,k);
	float cut=1.0-smoothstep(0.029,0.077,g);
	float v=fract(sin(dot(floor(UV*vec2(367.0,37.0)),vec2(67.12,45.7)))*1324.2);
	float order=(branch==2 ? abs(float(k)-6.0) : 6.0-abs(float(k)-6.0));
	float lit=smoothstep(0.0,0.15,ignition-order*0.074)*(1.0-smoothstep(0.83,1.42,ignition));
	vec3 flame=branch==0 ? vec3(1.0,0.085,0.026) : (branch==1 ? vec3(1.0,0.57,0.11) : vec3(0.31,0.7,0.95));
	vec3 stone=vec3(0.068,0.048,0.053)*(0.65+0.48*v);
	vec3 metal=vec3(0.49,0.305,0.135)*(0.73+0.27*v);
	vec3 base=mix(stone,metal,cut*0.9);
	base+=flame*lit*(0.68*exp(-8.0*g)+0.79*cut);
	ALBEDO=base*opacity;
}
