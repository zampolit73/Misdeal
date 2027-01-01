shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
uniform sampler2D brocade : source_color,filter_linear_mipmap_anisotropic,repeat_enable;
uniform vec3 sunrise;
uniform vec3 sling_motion;
uniform vec3 gather;

void vertex(){
	float span=sin(UV2.y*3.141593);
	float bias=sin(UV.y*3.141593)*span;
	VERTEX+=bias*(0.27*sling_motion+0.17*gather);
}

// Four tiny couched suit emblems. Distances are in units of the edging
// repeat so the diamonds and scrolls keep their shape along the hem.
float suits(vec2 p,float suit){
	vec2 q=vec2(abs(p.x),p.y);
	if(suit<0.5) return q.x+abs(q.y)*.70-.104;
	if(suit<1.5 || suit>2.5){
		if(suit>2.5) q.y=-q.y;
		float heart=min(length(q-vec2(.054,-.046))-.075,max(-q.y,q.x+.86*q.y-.12));
		if(suit>2.5) heart=min(heart,max(-q.y+.034,max(q.y-.145,q.x-.016-.25*q.y)));
		return heart;
	}
	float bud=min(length(q-vec2(.067,.012))-.075,length(q-vec2(0.,-.082))-.071);
	return min(bud,max(-q.y+.042,max(q.y-.15,q.x-.013-.26*q.y)));
}

void fragment(){
	vec3 n=normalize(mat3(INV_VIEW_MATRIX)*NORMAL);
	float rim=pow(max(0.,1.-abs(dot(VIEW,NORMAL))),2.);
	float key=max(0.,dot(n,normalize(vec3(-.68,.76,.37))));
	float blue=max(0.,dot(n,normalize(vec3(.72,.65,.19))));
	float layer=floor(UV2.x+.5);
	float bias=sin(6.283*UV2.y+.6*layer);
	float v=UV.y;
	float broad=float(layer<.5||layer>2.5);
	float stripe=sin(v*3.141593*mix(2.1,4.25,broad)+bias*.64+UV2.y*.68);
	float edge=smoothstep(.47,.94,v);
	float pile=.79+.155*stripe+.049*sin(26.*v+3.*bias);
	vec2 thread=UV*vec2(504.,193.);
	float weave=sin(thread.y+sin(23.*UV.x))*sin(thread.x);
	pile+=weave*.12*(1.-smoothstep(1.3,3.,length(fwidth(thread))));
	vec2 bolt=vec2(UV.x*1.55,v*.66+.06*sin(UV.x*4.));
	float nap=texture(brocade,bolt).r;
	vec2 twill=vec2(UV.x*142.,v*77.);
	float yarn=sin(twill.x+twill.y*.72)*sin(twill.x*.43-twill.y);
	float relief=yarn*(1.-smoothstep(1.3,4.6,length(fwidth(twill))));
	// Tangled aubergine-on-aubergine damask. Filter the small loops
	// independently as the deal camera pulls back.
	vec2 leaf=vec2(31.*bolt.x,18.*bolt.y);
	float grain=sin(leaf.x+1.84*sin(leaf.y)) * sin(leaf.y-.84*cos(leaf.x));
	float cord=cos(leaf.x*.43+2.*sin(leaf.y)+sin(leaf.x+.43*leaf.y));
	float pattern=(grain+.67*cord)*(1.-smoothstep(1.1,3.2,length(fwidth(leaf))));
	pile*=1.+.065*pattern+.13*relief+.062*weave*(1.-smoothstep(2.,6.,length(fwidth(thread))));
	float light=(.75+.56*key+.37*blue+.23*rim)*pile*(.88+.63*nap);
	float occlusion=mix(.39,1.,smoothstep(.00,.62,v))*(1.-.12*step(1.,layer));
	vec3 velvet=mix(vec3(.16,.072,.146),vec3(.223,.09,.173),edge);
	velvet*=light*occlusion;
	velvet+=vec3(.112,.042,.076)*key*pile+vec3(.049,.032,.091)*blue*pile;
	velvet+=vec3(.101,.064,.095)*rim*occlusion;
	velvet+=vec3(.040,.013,.027)*smoothstep(.845,.934,v);
	vec2 q=vec2((UV.x+.038)/.525,(v-.808)*mix(1.16,1.83,broad));
	if(layer>2.5){q.x=(UV.x-.062)/.54;}
	if(layer<.5){q.x=(UV.x-.067)/.526;}
	float aa=clamp(max(fwidth(q.x),fwidth(q.y))*.48,.005,.15);
	float t=fract(q.x)-.5;
	float suit=suits(vec2(t*1.17,q.y*1.14),mod(floor(q.x)+layer,4.));
	float curl=abs(q.y-.022-.068*sin(11.9*abs(t)-1.3))-.013;
	float tendril=min(curl,abs(length(vec2(abs(t)-.309,q.y+.002))-.065)-.012);
	float scroll=mix(.6,1.,broad)*(1.-smoothstep(-aa,aa,tendril))*smoothstep(.135,.21,abs(t));
	float icon=1.-smoothstep(-aa,aa,suit);
	float motif=max(icon,scroll)*mix(.32,1.,broad)*smoothstep(.09,.28,UV2.y)*(1.-smoothstep(.77,.97,UV2.y));
	float glint=.82+.17*key+.12*cos(26.*UV.x+8.*v);
	glint+=.08*sin(151.*UV.x)*(1.-smoothstep(1.6,3.9,fwidth(UV.x)*151.));
	float aa_v=clamp(fwidth(v)*.6,.004,.12);
	float wire=1.-smoothstep(.014-aa_v,.014+aa_v,abs(v-.948));
	float second=1.-smoothstep(.006-aa_v,.006+aa_v,abs(v-.986));
	float gilt=max(max(wire,.56*second),motif);
	velvet*=1.-.33*smoothstep(.973,1.,v);
	velvet*=1.-.29*exp(-pow(abs(v-.909)*29.,2.));
	velvet+=vec3(.012,.004,.017)*(1.+.5*pattern+relief);
	vec3 gold=vec3(.68,.426,.192)*glint*(.83+.45*key);
	vec3 silk=velvet+sunrise*vec3(.046,.026,.012);
	ALBEDO=mix(silk*.54,gold*.45,gilt);
	EMISSION=mix(silk*.87,gold*.90,gilt);
	METALLIC=.48*gilt;
	SPECULAR=.21;
	ROUGHNESS=.88-.50*gilt;
}
