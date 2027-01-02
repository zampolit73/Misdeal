shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
#include "res://scripts/qa/keeper_garment.gdshaderinc"
uniform bool inner_hood;
uniform sampler2D brocade : source_color,filter_linear_mipmap_anisotropic,repeat_enable;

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


float edging(vec2 uv,vec2 marks){
	float layer=floor(marks.x+.5);
	float v=uv.y;
	float broad=float(layer<.5 || layer>2.5);
	vec2 q=vec2((uv.x+.038)/.525,(v-.808)*mix(1.16,1.83,broad));
	if(layer>2.5){q.x=(uv.x-.062)/.54;}
	if(layer<.5){q.x=(uv.x-.067)/.526;}
	float aa=clamp(max(fwidth(q.x),fwidth(q.y))*.48,.005,.15);
	float t=fract(q.x)-.5;
	float suit=suits(vec2(t*1.17,q.y*1.14),mod(floor(q.x)+layer,4.));
	float curl=abs(q.y-.022-.068*sin(11.9*abs(t)-1.3))-.013;
	float tendril=min(curl,abs(length(vec2(abs(t)-.309,q.y+.002))-.065)-.012);
	float scroll=mix(.6,1.,broad)*(1.-smoothstep(-aa,aa,tendril))*smoothstep(.135,.21,abs(t));
	float icon=1.-smoothstep(-aa,aa,suit);
	float motif=max(icon,scroll)*mix(.32,1.,broad)*smoothstep(.09,.28,marks.y)*(1.-smoothstep(.77,.97,marks.y));
	float aa_v=clamp(fwidth(v)*.6,.004,.12);
	float wire=1.-smoothstep(.014-aa_v,.014+aa_v,abs(v-.948));
	float second=1.-smoothstep(.006-aa_v,.006+aa_v,abs(v-.986));
	return max(max(wire,.56*second),motif);
}

// Use one nap on the hood, mantle and sleeves. Long tufts run down
// each piece. Attenuate individual fibres before a pixel spans a tuft.
float brushed_velvet(vec2 bolt){
	vec2 weave=bolt*vec2(74.,21.);
	weave.x+=1.35*sin(8.*bolt.y+1.26*sin(bolt.x*5.));
	float visible=1.-smoothstep(.38,1.27,length(fwidth(weave)));
	return (field(weave)-.5)*visible;
}

// The gilt thread is laid across the trim. Fade the twist into a solid
// strand at the table camera, keeping its width and the original symbols.
float thread_turn(vec2 bolt){
	float phase=dot(bolt,vec2(617.,163.));
	return cos(phase)*(1.-smoothstep(.87,3.1,fwidth(phase)));
}

void fragment(){
	vec2 bolt=UV;
	float relief=pleat_height;
	float shade=.52+.48*COLOR.r;
	float gilt=0.;
	if(pelerine>.5){
		float layer=floor(UV2.x+.5);
		bool broad=layer<.5 || layer>2.5;
		float v=UV.y;
		float bias=sin(6.283*UV2.y+.6*layer);
		relief=.48*sin(v*3.141593*(broad?4.25:2.1)+bias*.64+UV2.y*.68);
		relief+=.12*sin(26.*v+3.*bias);
		shade=mix(.45,1.,smoothstep(.00,.53,v))*(1.-.10*step(1.,layer));
		shade*=1.-.28*exp(-pow(abs(v-.909)*29.,2.));
		bolt=vec2(UV.x*1.45,v*(broad?.76:.43));
		gilt=edging(UV,UV2);
	}else if(hood>.5){
		if(inner_hood){
			shade*=.18;
			bolt=UV*vec2(1.35,1.95);
		}else if(border<.5){
			// Follow the two long folds down from each temple. The centre
			// seam is plain velvet all the way to the narrow turned edge.
			float a=abs(UV.x);
			float k=-UV.y;
			float grain=k-.93+.197*a+.047*UV.x+.027*sin(5.*a);
			relief=ridge(grain/.083)+.58*ridge((grain+.33)/.111);
			relief*=smoothstep(.21,1.02,a)*smoothstep(-.13,.19,k);
			relief*=(1.-smoothstep(.82,1.,k))*(1.-smoothstep(1.62,2.,a));
			bolt=UV*vec2(1.35,1.95);
		}else{
			shade*=UV.y>1.5?.54:.87;
			bolt=UV*vec2(.41,.21);
		}
	}else if(sleeve>.5){
		if(border>.5){
			bolt=UV*vec2(.53,.52);
			gilt=fate_cuff(UV);
		}else{
			bolt=UV*vec2(1.43,1.65);
			shade*=1.-.58*smoothstep(.895,.955,(1.-UV.y)/repeat_scale.y);
		}
	}else{
		// The central placket and turned lapels are cut from the same cloth.
		bolt=UV*(border>.5?vec2(.37,.27):vec2(1.12,1.63));
		if(border>.5){
			shade*=.84;
			gilt=.56*stitch_line(abs(UV.y-.5)-.406,.022);
		}else{
			relief=.26*sin(21.*UV.x+2.4*UV.y+.63*sin(6.4*UV.x));
		}
	}
	float print_value=texture(brocade,bolt*.655,-.36).g;
	float leaf=OUTPUT_IS_SRGB?smoothstep(.046,.178,print_value):smoothstep(.003,.026,print_value);
	float tuft=brushed_velvet(bolt);
	float thread=thread_turn(bolt);
	// The pattern is cut into the pile, not painted on top. Keep fibre
	// noise out of the normal so the fold highlights survive camera motion.
	float grain=relief*.60+.052*leaf+.25*gilt;
	vec2 slope=clamp(vec2(-dFdx(grain),dFdy(grain)),vec2(-.17),vec2(.17));
	NORMAL=normalize(NORMAL+vec3(slope,0.));
	vec3 n=normalize(mat3(INV_VIEW_MATRIX)*NORMAL);
	vec3 pos=(INV_VIEW_MATRIX*vec4(VERTEX,1.)).xyz;
	float grazing=1.-clamp(abs(dot(VIEW,NORMAL)),0.,1.);
	float key=max(0.,dot(n,normalize(vec3(-.68,.76,.37))));
	float fill=max(0.,dot(n,normalize(vec3(.72,.65,.19))));
	float sun=max(0.,dot(n,sunrise));
	float day=step(.01,sunrise.x);
	float crest=smoothstep(-.24,.74,relief);
	float fold=clamp(.95+.46*relief,.41,1.36);

	// A turned velvet surface catches a broad band of raking light,
	// while the pile facing us absorbs it. Change the colour with the
	// two sides of the hall and the existing daylight on the road.
	float rake=smoothstep(.06,.94,grazing);
	float nap=.62*rake+.38*crest;
	float brushed=.913+.30*tuft+.18*leaf;
	vec3 dye=vec3(.122,.051,.141)*(.84+.33*key+.22*fill);
	dye+=vec3(.056,.016,.020)*key*key+vec3(.012,.010,.035)*fill*fill;
	vec3 cool=mix(vec3(.081,.103,.212),vec3(.190,.112,.072),day);
	vec3 warm=vec3(.199,.084,.082);
	vec3 reflected=warm*smoothstep(-.15,.88,dot(n,vec3(-.89,.45,-.08)))
		+cool*smoothstep(-.15,.88,dot(n,vec3(.85,.53,-.10)));
	vec3 sheen=reflected*(.09+.78*rake+.31*crest);
	sheen+=vec3(.114,.057,.133)*nap+vec3(.065,.031,.014)*sun;
	vec3 velvet=(dye*fold*brushed+sheen*(.70+.53*tuft+.39*leaf))*shade;
	// Preserve dark occlusion inside the hood and below each overlap.
	velvet*=mix(.66,1.0,smoothstep(-.64,.03,relief));
	float gleam=.61+.33*key+.25*fill+.18*sun+.25*nap+.072*thread;
	vec3 gold=mix(vec3(.51,.263,.104),vec3(.83,.554,.253),smoothstep(.52,1.23,gleam));
	gold*=gleam*(.70+.30*shade)*(.94-.20*sleeve);
	vec3 albedo=mix(velvet*.57,gold*.52,gilt);
	vec3 glow=mix(velvet*.85,gold*.80,gilt);
	canopy(pos,n,NORMAL,VIEW,albedo,glow);
	ALBEDO=albedo;
	EMISSION=glow;
	ROUGHNESS=mix(.92-.16*nap-.05*leaf,.49-.07*thread,gilt);
	METALLIC=.40*gilt;
	SPECULAR=mix(.105+.09*nap,.29,gilt);
}
