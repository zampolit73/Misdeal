shader_type spatial;
render_mode unshaded,cull_disabled,depth_prepass_alpha;
uniform sampler2D enamel:source_color, filter_linear_mipmap, repeat_disable;
uniform float t;
uniform float show_piece;
uniform float pulse;
uniform vec3 choice;
uniform float seal;
uniform bool shadow=false;
float hash(vec2 p){return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453);}
float noise(vec2 p){
	vec2 i=floor(p), u=fract(p);
	u=u*u*(3.-2.*u);
	return mix(mix(hash(i),hash(i+vec2(1,0)),u.x),mix(hash(i+vec2(0,1)),hash(i+1.),u.x),u.y);
}
float glow(vec2 p,vec2 at,vec2 radius){
	vec2 q=(p-at)/radius;
	return exp(-dot(q,q));
}
float blaze(vec2 p,float clock){
	float d=noise(p*vec2(3.,3.)-vec2(0.,clock*2.65))+.37*noise(p*vec2(7.,6.)-vec2(0.,clock*4.7));
	return smoothstep(.03,.42,.48+.62*d-length(vec2(p.x+.12*sin(clock*7.+p.y*3.),p.y*.79)))*smoothstep(-.28,.05,p.y);
}
void fragment(){
	vec2 p=UV*vec2(1280.,720.);
	if(shadow){
		float r=length(UV*2.-1.);
		ALPHA=(1.-smoothstep(.67,1.,r))*.86*show_piece;
		ALBEDO=vec3(.009,.003,.002);
	}else{
		if(p.y>200. && p.y<291. && abs(p.x-702.)<18.5 && p.y>201.+.06*(p.x-702.)*(p.x-702.)) discard;
		if(p.y>239. && p.y<293. && abs(p.x-843.)<12. && p.y>241.+.1*pow(abs(p.x-843.),2.)) discard;
		if(p.y>229. && p.y<274. && abs(p.x-463.)<11. && p.y>229.+.12*pow(abs(p.x-463.),2.)) discard;
		vec3 c=texture(enamel,UV).rgb;
		float spawn=length((p-vec2(645.,420.))/vec2(680.,358.))+.072*noise(p*.085)-1.32*show_piece;
		if(spawn>.0) discard;
		float left=1.-smoothstep(414.,503.,p.x);
		float right=smoothstep(815.,916.,p.x);
		float mid=1.-left-right;
		float focus=dot(choice,vec3(left,mid,right));
		float luma=dot(c,vec3(.25,.61,.14));
		float fire=glow(p,vec2(294.,400.),vec2(105.,112.));
		float cup=glow(p,vec2(1038.,304.),vec2(118.,114.));
		float target=glow(p,vec2(742.,312.),vec2(77.,79.));
		float wick=.72+.16*sin(t*7.2)+.07*sin(t*18.4)+.15*cos(t*5.38);
		float lit=.17+.83*focus;
		c*=mix(.72,1.055,focus);
		c+=vec3(1.,.38,.036)*fire*wick*(.12+.25*choice.x);
		c+=vec3(1.,.49,.045)*blaze((p-vec2(294.,403.))/vec2(24.,-61.),t)*(.32+.48*choice.x);
		c+=vec3(1.,.071,.038)*cup*(.25+.11*sin(t*3.))*(.22+choice.z);
		c+=vec3(.91,.057,.036)*blaze((p-vec2(1038.,308.))/vec2(19.,-55.),t*.77)*(.23+.45*choice.z);
		c+=vec3(.46,.35,.13)*target*choice.y*(.34+.12*cos(t*4.));
		float orbit=abs(length((p-vec2(742.,316.))*vec2(1.,.8))-33.);
		c+=vec3(1.,.75,.33)*(1.-smoothstep(.1,2.,orbit))*choice.y*(.38+.21*sin(6.*t));
		float x=dot(choice,vec3(259.,668.,1054.));
		float gleam=1.-smoothstep(1.,56.,abs(p.x-x-.18*(p.y-345.)+210.-430.*pulse));
		c+=vec3(1.,.67,.25)*smoothstep(.16,.6,luma)*gleam*focus*sin(3.14159*pulse)*.64;
		c+=vec3(.95,.48,.085)*smoothstep(-.058,.0,spawn)*.78;
		c+=vec3(.78,.39,.12)*seal*lit*(.11+.52*luma);
		ALBEDO=c;
		ALPHA=1.;
	}
}
