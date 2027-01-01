shader_type canvas_item;
render_mode unshaded;
uniform int scene = 0;
uniform sampler2D velvet : source_color, filter_linear, repeat_disable;
uniform float elapsed = 0.0;
uniform vec3 choice = vec3(1.,0.,0.);
uniform float cue = 0.;
uniform float confirm = 0.;
uniform float night = 0.;

float hash(vec2 x) {return fract(sin(dot(x,vec2(33.91,93.37)))*3911.2);}
float value_noise(vec2 x){
	vec2 i=floor(x), f=fract(x);
	f=f*f*(3.-2.*f);
	return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1,1)),f.x),f.y);
}
float spot(vec2 p,vec2 center,vec2 extent){
	vec2 d=(p-center)/extent;
	return max(0.,1.-dot(d,d));
}
float flicker(float t){return 0.72+0.11*sin(t*6.7)+0.10*sin(t*11.3)+0.12*cos(t*17.2);}
float flame(vec2 p, float t){
	if(abs(p.x)>1.25 || p.y<-.2 || p.y>1.4) return 0.;
	vec2 a=vec2(p.x*4.,p.y*2.-t*2.7);
	float tur=value_noise(a)+0.46*value_noise(a*2.2)+0.23*value_noise(a*3.4);
	float radius=1.-length(vec2(p.x+sin(t*4.+p.y*5.)*p.y*.1,p.y*.85));
	return smoothstep(.41,.84,radius+tur*.62-.27)*smoothstep(-.2,.15,p.y);
}
void fragment(){
	float t=elapsed;
	vec2 uv=UV;
	vec2 p=uv;
	float angle=0.;
	float edge=1.;
	float open_wing=1.;
	vec3 c_gold=vec3(1.,.65,.25);
	if(scene==0) {
		p.y+=.054;
	} else if(scene==1){
		p.y*=1.05;
	} else {
		p.y+=.037;
		// Inverse perspective of two rigid panels pivoting on vertical brass hinges.
		float side=uv.x<.5?-1.:1.;
		float hinge=side<0.?.325:.675;
		float dist=side*(uv.x-hinge);
		if(dist>0.){
			angle=(1.-smoothstep(0.,.89,t-(side>0.?.055:0.)))*1.39;
			float object_x=dist/(cos(angle)+dist*.95*sin(angle));
			float depth=1.-.95*object_x*sin(angle);
			p.x=hinge+side*object_x;
			p.y=.49+(p.y-.49)*depth;
			edge=1.-smoothstep(.324,.326,object_x);
			open_wing=1.-angle*.43;
		}
	}
	vec3 col=texture(TEXTURE,clamp(p,vec2(0.),vec2(1.))).rgb;
	vec2 fire=scene==0?vec2(.268,.685):(scene==1?vec2(.23,.557):vec2(.26,.718));
	vec2 cup=scene==0?vec2(.908,.395):(scene==1?vec2(.812,.428):vec2(.88,.383));
	vec2 fsize=scene==1?vec2(.014,.058):vec2(.04,.096);
	float lit=flicker(t);
	float altar=flicker(t*.68+4.);
	vec2 scaled_fire=(p-fire)/vec2(fsize.x,-fsize.y);
	float sparks=flame(scaled_fire,t);
	float fire_light=spot(p,fire,vec2(.19,.32));
	float cup_light=spot(p,cup,vec2(.15,.21));
	if(scene==0) {
		// Steam over the iron cauldron and light in the hanging lamp.
		if(p.x<.36 && p.y<.571 && p.x>.17 && p.y>.32){
			float v=(.57-p.y)*5.;
			float trail=p.x-.27+.014*sin(t*2.1+v*4.)*v;
			float steam=value_noise(vec2(p.x*68.+sin(t+v*3.),p.y*26.+t*1.7));
			col+=vec3(.61,.61,.63)*steam*(1.-smoothstep(.0,.026+v*.05,abs(trail)))*smoothstep(.0,.15,v)*(1.-smoothstep(.35,1.15,v))*.56;
		}
		col+=c_gold*.18*lit*spot(p,vec2(.198,.38),vec2(.05,.105));
		col+=vec3(.9,.34,.1)*spot(p,vec2(.699,.21),vec2(.15,.18))*(.09+.025*sin(t*1.6));
	}
	if(scene==1){
		col+=vec3(.64,.36,1.)*spot(p,vec2(.895,.389),vec2(.028,.048))*(.37+.3*altar);
		col+=c_gold*lit*.17*(spot(p,vec2(.052,.057),vec2(.09,.2))+spot(p,vec2(.973,.05),vec2(.09,.2)));
	}
	if(scene==2){
		col*=open_wing;
		vec2 center=vec2(p.x<.325?.195:(p.x>.675?.781:.458),.327);
		float rr=length((p-center)*vec2(1.75,1.));
		col+=c_gold*.14*(.5+.5*sin(3.*t+rr*14.))*smoothstep(.11,.14,rr)*(1.-smoothstep(.148,.153,rr));
	}
	float left=1.-smoothstep(.28,.39,p.x);
	float right=smoothstep(.61,.72,p.x);
	float middle=1.-left-right;
	float local=dot(vec3(left,middle,right),choice);
	float relative=p.x-(choice.x*.188+choice.y*.5+choice.z*.812);
	float sweep=(1.-smoothstep(0.,.048,abs(relative+.075*(p.y-.4)-mix(-.24,.24,cue))))*sin(cue*3.14159);
	float focused=local*smoothstep(.01,.24,p.y);
	float luma=dot(col,vec3(.28,.62,.1));
	col=mix(col,vec3(luma)*vec3(.63,.77,.98),night*.53);
	col*=mix(.80,1.06,focused)-.15*night;
	col+=vec3(.93,.45,.13)*fire_light*(.04+.20*lit)*(.45+choice.x);
	col+=vec3(1.,.49,.085)*sparks*(.52+.41*choice.x);
	col+=vec3(1.,.135,.072)*cup_light*(.20+.25*choice.z)*altar;
	col+=vec3(.93,.13,.05)*flame((p-cup)/vec2(.022,-.08),t*.76)*(.21+.32*choice.z);
	col+=c_gold*sweep*local*smoothstep(.16,.79,luma)*.64;
	col+=vec3(1.,.65,.19)*confirm*focused*(.065+.28*luma);
	if(scene==1 && t<1.48){
		// A summoning wave crosses the plate from its engraved centre. The dealer stays put.
		vec3 bare=texture(velvet,clamp(p,vec2(0.),vec2(1.))).rgb;
		float d=length((p-vec2(.5,.593))*vec2(1.,1.34));
		float q=d-(-.055+smoothstep(.08,1.40,t)*1.12);
		if(abs(q)<.18) q+=.046*(value_noise(p*vec2(59.,26.))-.5);
		float wave=1.-smoothstep(.001,.045,abs(q));
		col=mix(col,bare,smoothstep(-.035,.035,q));
		col+=c_gold*wave*.44*smoothstep(.12,.37,p.y);
	}
	col*=edge;
	col*=1.-.33*smoothstep(.41,.75,length((uv-.5)*vec2(1.,1.16)));
	float grain=hash(floor(uv*vec2(1280,720)));
	float h=smoothstep(.555,.713,uv.y);
	float foot=scene==0?.67:(scene==1?.58:.53);
	vec3 base=scene==0?vec3(.048,.040,.036):(scene==1?vec3(.069,.028,.035):vec3(.043,.031,.026));
	col=mix(col,base+vec3(.018,.014,.009)*grain,h*.93);
	col=mix(col,vec3(.032,.022,.021),.61*(1.-smoothstep(0.,.14,uv.y)));
	COLOR=vec4(col,1.);
}
