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

// R, G, B are the couched thread, garnet bed and recessed thread respectively.
vec3 cowl_stitch(vec2 uv){
	float u=abs(uv.x);
	float v=-uv.y;
	// The smaller lozenge is sewn into the panel. The only gold line
	// around the aperture is on the actual facing, below this surface.
	vec2 cut=vec2(u*1.88,(v-.843+.52*u)*1.82+.676);
	float y=cut.y-.676-.15*cut.x;
	float diamond=cut.x/.208+abs(y)/.197;
	vec3 thread=couching(vec2(cut.x,-cut.y))*(1.-smoothstep(1.05,1.23,diamond));
	float bed=1.-smoothstep(.97,1.08,diamond);
	float stone=1.-smoothstep(.19,.255,diamond);
	float spec=stitch_line(y-.45*cut.x+.012,.005)*stone;
	return vec3(clamp(thread.r+.74*spec,0.,1.),bed*(.68+.32*stone),thread.b*(1.-stone));
}

// One bolt of velvet. Anchor the brushed patches and the fine pile in
// pattern space. The two frequencies fade out independently at distance.
float brushed_velvet(vec2 uv,float petal){
	vec2 long_fibre=uv*vec2(29.,16.);
	float patch=field(long_fibre+vec2(sin(uv.y*12.)*.85,0.))-.5;
	patch*=1.-smoothstep(.4,1.3,length(fwidth(long_fibre)));
	vec2 fine=uv*vec2(48.,41.);
	float fibre=field(fine)-.5;
	fibre*=1.-smoothstep(.45,1.48,length(fwidth(fine)));
	vec2 leaf=uv*vec2(25.,19.);
	float damask=sin(leaf.x+1.8*sin(leaf.y))*sin(leaf.y-.86*cos(leaf.x));
	damask*=1.-smoothstep(1.,3.2,length(fwidth(leaf)));
	return .87+.26*patch+.37*fibre+.045*damask+.38*petal;
}

void fragment(){
	vec2 bolt=UV;
	float relief=pleat_height;
	float shade=.52+.48*COLOR.r;
	float gilt=0.;
	float ruby=0.;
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
			vec3 seal=cowl_stitch(UV);
			gilt=seal.x;
			ruby=seal.y;
			shade*=1.-.54*seal.z;
			// Let the nap darken in the two folds along the actual grain.
			float a=abs(UV.x);
			float bias=-UV.y-.54+(.26*UV.x-.094*a)*smoothstep(.05,.36,a);
			float top=ridge(bias/.088)+.67*ridge((bias+.25)/.10);
			float flank=ridge((-UV.y-.72+.054*sin(a*3.))/.11);
			relief=1.06*mix(top,flank,smoothstep(.46,1.02,a));
			relief*=smoothstep(-1.,-.82,UV.y)*(1.-smoothstep(1.62,2.,a));
			bolt=UV*vec2(1.35,1.95);
		}else{
			shade*=UV.y>1.5?.58:.86;
			// The facing widens where it tucks into the collar.
			float turn=smoothstep(4.78,5.60,abs(UV.x));
			gilt=stitch_line(UV.y-.48,mix(.225,.036,turn))*(1.-smoothstep(5.12,5.78,abs(UV.x)));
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
	float pile=brushed_velvet(bolt,leaf);
	float grain=relief*.55+(pile-1.)*.59+.24*gilt;
	vec2 slope=clamp(vec2(-dFdx(grain),dFdy(grain)),vec2(-.18),vec2(.18));
	NORMAL=normalize(NORMAL+vec3(slope,0.));
	vec3 n=normalize(mat3(INV_VIEW_MATRIX)*NORMAL);
	vec3 pos=(INV_VIEW_MATRIX*vec4(VERTEX,1.)).xyz;
	float rim=pow(1.-clamp(abs(dot(VIEW,NORMAL)),0.,1.),2.);
	float key=max(0.,dot(n,normalize(vec3(-.68,.76,.37))));
	float fill=max(0.,dot(n,normalize(vec3(.72,.65,.19))));
	float sun=max(0.,dot(n,sunrise));
	float folds=clamp(1.+.39*relief,.40,1.33);
	vec3 dye_color=vec3(.131,.069,.132);
	vec3 velvet=dye_color*(.82+.33*key+.23*fill)*pile;
	velvet+=vec3(.070,.026,.022)*key*key+vec3(.019,.017,.044)*fill*fill;
	float cold=pow(max(0.,dot(n,normalize(vec3(.83,.54,-.33)))),3.);
	float warm=pow(max(0.,dot(n,normalize(vec3(-.89,.44,-.11)))),3.);
	vec3 bounce=mix(vec3(.064,.077,.138),vec3(.154,.081,.043),step(.01,sunrise.x));
	velvet+=cold*bounce*(.48+.92*rim)+warm*vec3(.125,.058,.028)*(.50+.65*rim);
	velvet+=rim*(vec3(.068,.045,.066)+vec3(.037,.023,.045)*fill);
	velvet+=vec3(.059,.029,.014)*sun;
	velvet*=shade*folds*(.83+.21*pile);
	float gleam=(.72+.29*key+.20*fill+.13*rim+.13*sun)*(.9+.1*pile);
	vec3 gold=vec3(.71,.438,.212)*gleam*(.70+.30*shade)*(.94+.33*hood-.20*sleeve);
	velvet=mix(velvet,vec3(.43,.048,.064)*gleam,ruby);
	vec3 albedo=mix(velvet*.57,gold*.52,gilt);
	vec3 glow=mix(velvet*.85,gold*.80,gilt);
	canopy(pos,n,NORMAL,VIEW,albedo,glow);
	ALBEDO=albedo;
	EMISSION=glow;
	ROUGHNESS=mix(.865,.46,gilt);
	METALLIC=.40*gilt;
	SPECULAR=.16+.10*gilt;
}
