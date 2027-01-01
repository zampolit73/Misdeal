extends RefCounted
## Shared UV-space nap for the Blender costume. The material follows skin
## deformation. The key uses its own visual layer so it cannot relight cards.
const GOLDWORK := preload("res://assets/table_3d/keeper_goldwork.svg")
const MantleStudy := preload("res://scripts/qa/keeper_mantle.gd")
const COSTUME_LAYER := 1 << 12
const TONES := {
	"Midnight": Color("0f1117"),
	"Aubergine": Color("191822"),
	"Oxblood": Color("390810"),
	"Madder": Color("2d0910"),
}

static func apply(rig: Skeleton3D, stage: Node3D, morning_sun := Vector3.ZERO) -> int:
	var fabric := Shader.new()
	fabric.code = """
shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
uniform vec4 dye : source_color;
uniform vec2 repeat_scale;
uniform sampler2D damask : source_color, filter_linear_mipmap;
uniform sampler2D brocade : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
// Linear masks: raised copper, pale silk, cut into the velvet.
uniform sampler2D goldwork : filter_linear_mipmap_anisotropic, repeat_disable;
uniform float border;
uniform float sleeve;
uniform float hood;
uniform float shoulder;
uniform int mantle_pattern;
uniform float handed;
uniform vec2 strain;
uniform vec2 sleeve_load = vec2(0.0);
varying float elbow_fold;
// XY is the free panel's offset in rig space. Z enables the tailored
// layer, so a QA camera can compare the same frozen pose without it.
uniform vec3 velvet_motion = vec3(0.0,0.0,1.0);
// Gravity projected off the forearm, plus the lag of the loose lining.
uniform vec3 sleeve_fall = vec3(0.0,-0.117,0.0);
varying float press;
varying float roll_light;
varying float gathering;
// Only the backing panels receive the seat plane. The other pieces
// retain the neutral value, including sleeves, cowl, clasps and cuffs.
uniform vec4 seat_plane = vec4(0.0);
uniform vec3 sunrise;
uniform vec4 canopy_light;
uniform float valance;
uniform vec3 road_west;
uniform vec3 road_east;
uniform vec3 road_air;
uniform vec2 water_light;
varying float pleat_height;
// The exported strip has 64 stations from shoulder to inner cuff. Mask
// both sides of each welt before changing its silhouette. UV.y is already
// flipped by glTF, so use the original row coordinate, not raw UV.y.
float ridge(float d){
	float lip=d+1.12;
	return exp(-d*d)-0.77*exp(-1.62*lip*lip);
}
float drape(vec2 uv){
	float a=uv.x*6.283185;
	float t=uv.y;
	float top=sin(a);
	float side=handed*cos(a);
	float flex=strain.x;
	float shoulder_pull=smoothstep(0.055,0.17,t)*(1.0-smoothstep(0.29,0.47,t));
	float arm=smoothstep(0.18,0.36,t)*(1.0-smoothstep(0.596,0.679,t));
	float facing=smoothstep(-0.69,0.51,top);
	float bias=0.023*handed-0.019*flex+0.013*sin(3.0*a+t*4.1);
	float run=t+0.112*side+bias;
	float crown=ridge((run-0.276-0.014*strain.y)/0.070);
	float crook=ridge((run-0.477+0.041*top)/0.047);
	// A second, shorter fold turns underneath the first, away from
	// the outer seam. The two valleys narrow as the wrist flexes.
	float inner=ridge((t-0.564-0.067*side+0.022*top+0.013*flex)/0.034);
	float fork=side*(0.51+1.25*t)+0.17*sin(7.0*t+handed)-0.058*flex;
	float dart=ridge((fork-0.53)/0.165)+0.73*ridge((-fork-0.69)/0.149);
	float fan=smoothstep(0.41,0.57,t)*(1.0-smoothstep(0.628,0.679,t));
	float shape=0.86*shoulder_pull*crown+arm*(crook+0.78*inner)+fan*dart;
	return facing*shape*inversesqrt(1.0+0.32*shape*shape);
}
// Cloth is taken up at three uneven points along the inside of the cuff.
// Parameterize across the sleeve with the vertical component of the
// ring. This stays continuous across both left and right UV seams.
float fan_folds(float t,float side,float top){
	float spread=max(0.0,0.68-t);
	float arch=spread*(0.86+1.9*spread);
	float slope=top+0.12*handed*spread-0.73*velvet_motion.y*velvet_motion.z;
	float anchor=smoothstep(0.30,0.48,t)*(1.0-smoothstep(0.603,0.681,t));
	float width=0.117+0.19*spread;
	float leading=ridge((slope-0.32+0.57*arch)/width);
	float middle=ridge((slope+0.06+1.18*arch+0.035*strain.x)/(1.12*width));
	float underside=ridge((slope+0.46+0.87*arch)/(1.25*width));
	float pull=smoothstep(-0.1,0.80,-side)*(leading+0.83*middle+0.51*underside);
	float outside=ridge((slope-0.22-0.63*arch+0.04*handed)/0.176);
	return anchor*(pull+0.73*smoothstep(0.06,0.83,side)*outside);
}
// Each panel has 64 rings. Row 24 crosses the elbow and the brocade
// starts at row 43. Pull two folds together on the compressed side,
// spreading the outer velvet over the rising elbow instead.
float inside_fold(float t,float side,float top){
	float flex=sleeve_load.x;
	float spiral=handed*sleeve_load.y;
	float inside=smoothstep(-0.58,0.66,0.76*top-0.64*side+0.31*spiral*top);
	float bias=0.064*side+0.036*top+spiral*(0.051*top-0.038*side);
	float run=t+bias-0.012*handed;
	float width=0.054-0.016*flex;
	float high=ridge((run-0.343-0.034*flex)/width);
	float low=ridge((run-0.511+0.049*flex-0.029*side)/(1.17*width));
	float return_fold=ridge((t-0.543-0.042*side-0.062*spiral+0.03*top)/0.046);
	float tucked=inside*(high+0.87*low)+0.47*return_fold;
	float outside=(1.0-inside)*ridge((t-0.405-0.093*side+0.072*top-0.027*spiral)/0.083);
	float shape=tucked+0.68*outside;
	float panel=smoothstep(0.19,0.31,t)*(1.0-smoothstep(0.55,0.657,t));
	return panel*flex*shape*inversesqrt(1.0+0.45*shape*shape);
}
// Two folds from the turned cuff. Angle the return across the hanging
// underside and let it open with the elbow. Both end inside the seam.
float velvet_gathers(float t,float side,float top){
	float slack=1.0-smoothstep(-0.68,0.40,top);
	float strain_bias=0.048*handed*sleeve_load.y+0.24*sleeve_fall.z;
	float fall=t+0.055*side+0.032*top+strain_bias*side;
	float pinch=sleeve_load.x;
	float long_fold=ridge((fall-0.465-0.022*pinch+0.065*top)/0.050);
	float turn=ridge((fall-0.602+0.024*pinch+0.035*side*top)/0.033);
	float lower=slack*(long_fold+0.78*turn);
	float cap=ridge((t-0.22+0.067*side-0.038*top-0.014*strain.x)/0.057);
	float shoulder_roll=cap*(0.57+0.32*top)*smoothstep(0.10,0.18,t);
	return shoulder_roll+lower*smoothstep(0.25,0.36,t)*(1.0-smoothstep(0.58,0.67,t));
}
void vertex(){
	press=0.0;
	elbow_fold=0.0;
	gathering=0.0;
	pleat_height=0.0;
	roll_light=0.0;
	if(seat_plane.z>0.5){
		vec3 pos=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;
		float contact=smoothstep(0.89,1.18,pos.y)*(1.0-smoothstep(3.08,3.42,pos.y));
		contact*=1.0-smoothstep(1.09,1.42,abs(pos.x));
		float depth=seat_plane.w-dot(pos,seat_plane.xyz);
		if(depth>0.0 && contact>0.0){
			// Gather the supported velvet along the welt. The constraint
			// works on the skinned surface and leaves the rig untouched.
			float ripple=0.011*sin(pos.x*23.0+pos.y*7.0)*smoothstep(0.0,0.12,depth);
			VERTEX+=inverse(mat3(MODEL_MATRIX))*(contact*seat_plane.xyz*(depth+ripple));
		}
	}
	if(sleeve>0.5 && border<0.5){
		vec2 panel=vec2(UV.x,1.0-UV.y)/repeat_scale;
		pleat_height=drape(panel);
		VERTEX+=NORMAL*(0.039*pleat_height);
		// The underside spans the elbow, with zero freedom at both the
		// armhole and the cord (row 43). The top ribbon holds its length.
		float t=panel.y;
		float arc=panel.x*6.283185;
		float side=cos(arc)*handed;
		float top=sin(arc);
		float loose=velvet_motion.z*smoothstep(0.16,0.32,t)*(1.0-smoothstep(0.53,0.677,t));
		float under=1.0-smoothstep(-0.74,0.87,top);
		float free_edge=loose*(0.16+0.84*under);
		// Two asymmetric folds fan out from the elbow. As the hand
		// comes down, the lower one carries on past the arm's stop.
		float pull=velvet_motion.y*0.68-velvet_motion.x*handed*0.25;
		float path=t-0.426+0.083*side-0.061*top+0.018*handed;
		// On the bent elbow the diagonal and return used to add at full
		// height. Broaden both, ease the valley and limit their shared
		// crest continuously as the support changes direction.
		float diagonal=ridge((path-pull-0.017*strain.x)/0.061);
		float tuck=ridge((t-0.542-0.048*side+0.029*top+0.65*pull)/0.049);
		float fullness=diagonal+0.60*tuck;
		float roll=loose*(1.0-0.76*smoothstep(0.72,1.0,top))
			*fullness*inversesqrt(1.0+0.69*fullness*fullness);
		gathering=fan_folds(t,side,top);
		if(sleeve_load.x>0.0){
			elbow_fold=inside_fold(t,side,top);
			// Take up slack in the existing loose panel as it closes.
			float tighten=sleeve_load.x*loose;
			roll*=1.0-0.53*tighten;
			gathering*=1.0-0.32*tighten;
		}
		vec3 shift=NORMAL*(0.029*roll+0.032*gathering+0.051*elbow_fold);
		if(mantle_pattern==2){
			press=velvet_gathers(t,side,top)*velvet_motion.z;
			// Compress the bulge where the cloth rolls around the bent
			// arm. Leave the armhole and embroidered cuff at bind width.
			shift+=NORMAL*(0.052*press-0.043*loose*sleeve_load.x*under);
			shift+=free_edge*(sleeve_fall+vec3(-0.016*handed,0.012*strain.x,0.0));
			pleat_height+=0.68*press;
		}else{
			shift.xy+=free_edge*(velvet_motion.xy*1.14+vec2(-0.016*handed,-0.117+0.021*strain.x));
		}
		if(road_west.r>0.0){
			// Only the hanging velvet catches air. Both the armhole and
			// the stiff cuff stay on the fitted arm, including during a deal.
			float lift=free_edge*abs(road_air.x)*(0.022+0.016*road_air.z);
			float fold=sin(4.6*road_air.y-9.5*t+side+0.63*handed);
			shift.x+=free_edge*road_air.x*0.029;
			shift.y+=lift*(0.69+0.31*fold);
			shift+=NORMAL*(0.45*lift*fold);
			roll+=3.2*lift*fold;
		}
		// Use the actual transformed height, including skinning and the
		// seat scale. Leave existing low vertices alone near the leather.
		vec3 up=vec3(MODEL_MATRIX[0].y,MODEL_MATRIX[1].y,MODEL_MATRIX[2].y);
		float gap=max(0.0,(MODEL_MATRIX*vec4(VERTEX,1.0)).y-1.128);
		float down=max(0.0,-dot(up,shift));
		shift+=up*(down*down/(max(0.0001,down+gap)*max(0.01,dot(up,up))));
		VERTEX+=shift;
		roll_light=roll*0.67;
		pleat_height+=roll*0.44+0.64*gathering+0.88*elbow_fold;
		// Rows 56..63 are the original cuff return. Turn the outer
		// half over a small cord, leaving the skin edge and welt fixed.
		float facing_roll=smoothstep(56.0,58.0,t*63.0)*(1.0-smoothstep(58.0,61.0,t*63.0));
		VERTEX+=NORMAL*(0.008*facing_roll*(0.62+0.38*smoothstep(-0.74,0.34,top)));
	}
}
float grain(vec2 cell) {
	vec3 p = fract(cell.xyx * vec3(0.1031,0.1030,0.0973));
	p += dot(p, p.yzx+33.33);
	return fract((p.x+p.y)*p.z);
}
float field(vec2 p){
	vec2 q=floor(p);
	vec2 f=fract(p);
	f=f*f*(3.0-2.0*f);
	return mix(mix(grain(q),grain(q+vec2(1,0)),f.x),
		mix(grain(q+vec2(0,1)),grain(q+vec2(1)),f.x),f.y);
}
// Integrated coverage of a thread. Keep highlights in the pile when the
// warp becomes subpixel. Distance and width are local to each pattern.
float stitch_line(float d,float w){
	float aa=max(0.0002,0.52*fwidth(d));
	return (1.0-smoothstep(max(w-aa,0.0),w+aa,abs(d)))*min(1.0,w/aa);
}
// Six jacquard repeats encircle each cuff. A club occupies two repeats,
// centred on the outer face of each turned hand. The vines meet the
// next medallion at a shared lozenge. Filter before wrapping the seam.
float fate_cuff(vec2 uv){
	float center=2.17+0.16*handed;
	vec2 q=vec2(abs(fract((uv.x-center)*0.5+0.5)-0.5),uv.y-0.5);
	float aa=clamp(0.49*length(fwidth(uv)*vec2(0.5,1.0)),0.004,0.18);
	float lobes=min(length(q-vec2(0.0,0.121)),length(q-vec2(0.086,-0.005)))-0.091;
	float stem=max(q.x-0.024-1.54*pow(max(0.0,-q.y-0.050),2.0),abs(q.y+0.105)-0.114);
	float club=1.0-smoothstep(-aa,aa,min(lobes,stem));
	float spine=abs(q.y)-0.416;
	float band=stitch_line(spine,0.024)+0.57*stitch_line(spine+0.066,0.010);
	float vine=abs(q.y)-0.204+0.118*sin(10.4*(q.x-0.22));
	float curl=stitch_line(vine,0.014)*smoothstep(0.06,0.17,q.x)*(1.0-smoothstep(0.38,0.45,q.x));
	float leaf=length((vec2(q.x,abs(q.y))-vec2(0.34,0.208))*vec2(0.59,1.0));
	curl+=0.84*(1.0-smoothstep(0.032-aa,0.032+aa,leaf));
	float pip=0.5-q.x+0.66*abs(q.y);
	float diamond=1.0-smoothstep(0.080-aa,0.080+aa,pip);
	return clamp(max(band,club)+curl+diamond,0.0,1.0);
}
// Half of the original split lozenge. Sample the continuous pattern
// piece, not a projected decal. Ignore the binding strip below v=0.9.
vec3 couching(vec2 uv){
	vec2 st=vec2(abs(uv.x),-uv.y);
	vec2 atlas=(st*1000.0+vec2(16.0,-256.0))/vec2(1024.0,768.0);
	vec3 yarn=texture(goldwork,atlas,-0.25).rgb;
	return yarn*(1.0-smoothstep(0.878,0.903,st.y))*(1.0-smoothstep(0.81,0.97,st.x));
}
// Integrate each diagonal of the broken twill separately. At table
// distance the wool keeps its brushed patches but loses the fine ribs.
float twill(vec2 uv,float tuft){
	vec2 bias=uv*vec2(44.0,52.0)+vec2(0.31,-0.49)*tuft;
	float fold=abs(fract(bias.x/6.0)-0.5)*6.0;
	float weft=bias.y+0.73*fold;
	float band=1.0-smoothstep(0.18,0.51,dot(fwidth(bias),vec2(0.73,1.0)));
	return sin(6.283185*weft)*band;
}
// Tone-on-tone cut velvet. Pointed leaves interlock over alternate
// courses. Filter the ribs against the unwrapped UV derivatives so
// that a moving repeat boundary cannot flash or swim across a fold.
float figured_pile(vec2 st){
	vec2 span=fwidth(st);
	float fade=1.0-smoothstep(0.065,0.205,max(span.x,span.y));
	float aa=clamp(0.58*length(span),0.006,0.18);
	vec2 q=abs(fract(st)-0.5);
	float arch=q.x-0.36*(1.0-4.0*q.y*q.y);
	float edge=1.0-smoothstep(0.012,0.032+aa,abs(arch));
	float blade=q.x+0.54*q.y;
	float leaf=1.0-smoothstep(0.122-aa,0.139+aa,blade);
	float vein=1.0-smoothstep(0.008,0.017+aa,q.x);
	return (edge*0.74+leaf*(0.86-0.62*vein)-0.19)*fade;
}
void fragment(){
	// Each trim panel occupies its own full-width strip. Body cloth UVs retain
	// their repeat counts from the GLB. Restore a 0..1 range for sleeve gathers.
	vec2 p=vec2(UV.x,1.0-UV.y)/repeat_scale;
	float nap=mix(field(p*vec2(103.0,38.0)),0.5,
		smoothstep(0.32,1.32,length(fwidth(p)*vec2(103.0,38.0))));
	float mottling=field(p*vec2(18.0,10.0));
	// Comb the pile along each pattern piece. Filter the long clumps
	// separately from the short fibres to retain a soft directional finish.
	vec2 comb=UV*vec2(32.0,10.0)+vec2(1.64*mottling+1.7*UV.y,0.54*nap);
	float resolved_nap=1.0-smoothstep(0.31,1.05,length(fwidth(comb)));
	float brushed=(field(comb)-0.5)*resolved_nap;
	float facing=clamp(abs(dot(NORMAL,VIEW)),0.0,1.0);
	float pile=pow(1.0-facing,2.65);
	float grain_fade=1.0-smoothstep(0.23,1.0,max(fwidth(p.x),fwidth(p.y))*66.0);
	float thread=(field(p*vec2(117,73))-0.5)*grain_fade;
	vec3 weave=texture(brocade,UV,-0.18-0.36*border).rgb;
	float mantle=(hood+shoulder)*(1.0-border);
	// The mantle already carries the two curved shoulder panels. Follow
	// their warp with quiet compression marks instead of regular waves.
	float crossgrain=UV.y*26.0+1.45*sin(UV.x*2.85+0.72*UV.y);
	float bias=0.61*sin(crossgrain)+0.39*cos(crossgrain*1.84+0.65*UV.x);
	float gather=pleat_height+0.12*mantle*bias;
	// A filtered tangent-space fibre field, anchored to the cloth rather
	// than world space. The high-frequency yarn dissolves at game scale.
	vec2 loom=UV*vec2(146.0,93.0);
	float coverage=1.0-smoothstep(0.35,1.12,length(fwidth(loom)));
	float yarn_tip=(field(loom+vec2(0.0,0.42*sin(3.141593*loom.x)))-0.5)*coverage;
	float nap_gain=1.0+0.44*yarn_tip+0.20*brushed;
	float tailoring=clamp(shoulder+sleeve,0.0,1.0);
	// Turn the interpolated rest normal towards the actual displaced
	// surface. Clip the correction on nearly edge-on triangles.
	vec3 face_n=cross(dFdx(VERTEX),dFdy(VERTEX));
	face_n*=inversesqrt(max(1.0e-22,dot(face_n,face_n)));
	face_n*=sign(dot(face_n,NORMAL));
	float follow=smoothstep(0.32,0.82,dot(face_n,NORMAL));
	NORMAL=normalize(mix(NORMAL,face_n,0.24*follow*sleeve*(1.0-border)));
	float fold_light=clamp(0.97+0.28*gather,0.64,1.26);
	float shadow=max(0.0,-gather);
	// Perturb normals in screen space from the projected tension field.
	// The relief fades at grazing angles where threads cover less than a pixel.
	float attenuation=1.0-smoothstep(0.016,0.064,length(fwidth(p)));
	// Emboss the existing woven pattern only on the hood shell.
	float crown=hood*(1.0-border);
	float jacquard=OUTPUT_IS_SRGB ? smoothstep(0.039,0.163,weave.g) : smoothstep(0.003,0.023,weave.g);
	float visible=1.0-smoothstep(0.012,0.048,length(fwidth(UV)));
	float relief=(0.085*crown+0.12*tailoring)*visible*jacquard+gather+0.11*yarn_tip*tailoring+0.076*thread+0.047*nap+0.12*brushed;
	vec2 fall=clamp(vec2(-dFdx(relief),dFdy(relief)),vec2(-0.25),vec2(0.25));
	NORMAL=normalize(NORMAL+vec3(fall,0.0)*attenuation*(1.0-border)*1.30);
	float tuft=0.80+(0.56*(nap-0.5)+0.22*thread)*(1.0-0.66*mantle-0.46*sleeve);
	vec2 fold_uv=vec2(0.5+0.46*cos(6.283185*p.x),0.5+0.48*cos(9.42*p.y));
	vec3 braid=texture(damask,fold_uv).rgb;
	vec3 cloth=(dye.rgb*0.76+weave*0.51+braid*0.08*sleeve)*tuft;
	cloth*=fold_light;
	cloth*=0.83+0.32*mottling+0.51*pile;
	vec3 world_n=normalize(mat3(INV_VIEW_MATRIX)*NORMAL);
	float wax=pow(max(0.0,dot(world_n,normalize(vec3(-0.89,0.44,-0.11)))),3.0);
	float moon=pow(max(0.0,dot(world_n,normalize(vec3(0.83,0.54,-0.33)))),3.0);
	// Separate self-occlusion in the gathers from the moving velvet lobe.
	float hollow=(0.47+0.53*COLOR.r)*(1.0-0.22*shadow);
	wax*=0.46+0.54*COLOR.g;
	moon*=0.44+0.56*COLOR.b;
	float grazing=pow(1.0-facing,1.55);
	vec3 velvet=vec3(0.37,0.172,0.088)*wax+vec3(0.215,0.346,0.55)*moon;
	// Sun behind the right shoulder. Let pile facing the opening catch
	// a narrow warm edge, leaving the inner folds in canopy shade.
	float sun_roll=smoothstep(-0.34,0.70,dot(world_n,sunrise))*(0.36+0.64*COLOR.b);
	if(sunrise.x>0.0){
		velvet=vec3(0.17,0.19,0.23)*wax+vec3(0.62,0.395,0.185)*sun_roll;
	}
	float crest=max(0.0,gather);
	float directional=0.55+0.45*abs(dot(world_n,normalize(vec3(0.55,0.81,0.34))));
	vec3 rim=velvet*tuft*(0.29+0.66*grazing)*(0.94+0.33*crest);
	rim+=crest*directional*(vec3(0.021,0.018,0.018)+vec3(0.063,0.036,0.018)*wax
		+vec3(0.030,0.048,0.069)*moon);
	// In the distance gold stitches share pixels with the red silk ground.
	// Retain a dark silhouette and reserve highlights for the raised thread.
	// Negative V in the pattern is the return of the hood. Keep it
	// a darker, plain wine silk distinct from the embroidered face.
	float lining=border*hood*step(1.5,UV.y);
	float band=border-lining;
	float gilt=smoothstep(0.113,0.32,weave.g)*band;
	float cord=smoothstep(0.205,0.67,weave.r)*band*(1.0-gilt);
	// Conserve a narrow thread's coverage as the panel recedes. The gold
	// rails align with the two edges of the jacquard source repeat.
	float footprint=clamp(fwidth(UV.y),0.008,0.54);
	float rail=abs(abs(UV.y-0.5)-0.428);
	float bound=(1.0-smoothstep(0.012,0.026+footprint*0.62,rail))
		*min(1.0,0.043/footprint)*band;
	float gleam=(0.47+0.46*wax+0.22*moon)*(0.83+0.29*nap);
	float curve=1.0-smoothstep(0.41,0.5,abs(UV.y-0.5));
	// The facing is a separate strip. Lift the gold relief from the sampled
	// thread height, attenuating subpixel slopes on the gameplay camera.
	float height=dot(weave,vec3(0.27,0.63,0.10));
	float yarn=1.0-smoothstep(0.012,0.085,length(fwidth(UV)));
	vec2 slope=vec2(dFdx(height),dFdy(height));
	vec3 raised=normalize(NORMAL+vec3(-slope.x,slope.y,0.0)*2.3*yarn);
	NORMAL=normalize(mix(NORMAL,raised,border));
	float lift=clamp(1.0+dot(slope,vec2(-1.6,1.2))*yarn,0.65,1.37);
	// Fine gold coils are visible only where the projected stitches
	// are broad enough to carry them. Else use the filtered thread colour.
	float twist=sin(UV.x*432.0+UV.y*68.0+2.7*sin(37.0*UV.y));
	float fine=1.0-smoothstep(0.002,0.010,fwidth(UV.x));
	float braid_light=1.0+0.23*twist*fine*gilt;
	vec3 satin=weave*vec3(0.48,0.53,0.58)*(0.82+0.18*curve)*lift*braid_light;
	satin=mix(satin,vec3(0.165,0.027,0.043)*tuft*(0.62+0.48*wax+0.21*moon),lining);
	vec3 ground=cloth*vec3(0.66,0.79,1.02)*(1.0-0.13*hood);
	ALBEDO=(mix(ground,satin*vec3(1.06,0.82,0.82),border)+vec3(0.084,0.026,0.020)*bound)*hollow;
	SPECULAR=0.065+0.065*pile+0.12*gilt;
	METALLIC=0.15*gilt;
	ROUGHNESS=0.94-0.13*nap-0.27*gilt;
	float lamp=max(0.0,dot(world_n,normalize(vec3(-0.76,0.51,0.81))))*COLOR.g;
	vec3 r=normalize(mat3(INV_VIEW_MATRIX)*reflect(-VIEW,NORMAL));
	float gold_flash=pow(max(0.0,dot(r,normalize(vec3(-0.70,0.64,0.29)))),10.0);
	float silk=(0.54*gilt+0.43*bound)*gleam*(0.55+0.63*lamp+0.24*COLOR.a+0.94*gold_flash);
	// Two broad sources over the shoulders. Evaluate in world space so
	// the pool of candlelight stays still as the cloth moves through it.
	vec3 pos=(INV_VIEW_MATRIX*vec4(VERTEX,1.0)).xyz;
	vec3 key_delta=vec3(-1.48,3.46,-1.24)-pos;
	vec3 sky_delta=vec3(1.42,4.08,-3.16)-pos;
	vec3 key_dir=normalize(key_delta);
	vec3 sky_dir=normalize(sky_delta);
	float key_ndl=max(0.0,dot(world_n,key_dir));
	float sky_ndl=max(0.0,dot(world_n,sky_dir));
	float amber=(0.18+0.82*key_ndl)*(0.50+0.50*COLOR.g)/(1.0+0.90*dot(key_delta,key_delta));
	float blue=(0.08+0.92*sky_ndl)*(0.38+0.62*COLOR.b)/(1.0+0.96*dot(sky_delta,sky_delta));
	float folds=tuft*hollow*(0.83+0.24*crest)*(1.0+0.35*grazing);
	vec3 velvet_light=amber*vec3(0.42,0.232,0.134)+blue*vec3(0.53,0.86,1.24);
	// The dark jacquard is woven into the velvet. Follow its existing UVs
	// and fade the nap to its average where a full repeat shrinks away.
	float petal=jacquard;
	float detail=1.0-smoothstep(0.018,0.055,length(fwidth(UV)));
	float damask_lift=mix(0.45,petal,detail);
	// Wrap the window around the turned shoulder. Baked visibility keeps
	// the valleys in shadow and the folded lining stays wine-coloured.
	float window_wrap=smoothstep(-0.85,0.65,dot(world_n,sky_dir))*(0.48+0.52*COLOR.b);
	float edge_light=window_wrap*(0.44+0.56*grazing)+0.30*moon;
	vec3 spill=vec3(0.048,0.068,0.105)*edge_light+vec3(0.085,0.055,0.030)*lamp;
	velvet_light+=mantle*(spill+vec3(0.040,0.035,0.034))*(0.55+0.80*damask_lift);
	// Velvet darkens face-on. The brushed pile catches a broad, cool
	// window reflection and a shorter warm highlight on the opposite fold.
	float brush_dir=abs(dot(world_n,normalize(vec3(0.32,0.92,-0.22))));
	float plush=smoothstep(0.10,0.92,1.0-facing)*(0.46+0.54*brush_dir);
	float hood_yarn=crown*(0.78+0.22*damask_lift);
	velvet_light*=1.0-crown*(0.24-0.16*damask_lift);
	velvet_light+=hood_yarn*plush*(vec3(0.29,0.148,0.078)*lamp+vec3(0.104,0.177,0.31)*window_wrap);
	if(sunrise.x>0.0){
		vec3 skylight=vec3(0.089,0.105,0.141)*(0.29+0.71*lamp);
		vec3 wheat=vec3(0.26,0.147,0.076)*(0.29*window_wrap+sun_roll*(0.47+0.83*plush));
		velvet_light=(skylight+wheat)*(0.66+0.61*damask_lift)*(0.90+0.22*hood_yarn);
	}
	ROUGHNESS-=crown*(0.09*damask_lift+0.045*plush);
	// Thread and silk reflect along the rolled edge, with broader
	// highlights at a distance where several stitches share a pixel.
	float shine=pow(max(0.0,dot(r,key_dir)),9.0-4.0*footprint);
	float sky_shine=pow(max(0.0,dot(r,sky_dir)),8.0-3.0*footprint);
	vec3 embroidery=amber*vec3(0.46,0.17,0.108)*(0.72+1.52*shine)
		+blue*vec3(0.29,0.22,0.32)*(0.56+1.70*sky_shine);
	// Pick up the candle only along the outward roll, never on the cuffs.
	embroidery+=vec3(0.38,0.24,0.135)*(hood+shoulder)*band*lamp
		*(0.32+0.68*shine)*(0.46+0.54*curve);
	vec3 lighting=mix(velvet_light*folds,embroidery*(0.53+0.39*gilt)*lift*hollow,border);
	// Keep the unlit facing dark. Thread catches the candle at an angle.
	lighting+=vec3(0.176,0.034,0.029)*hollow*(0.19+0.85*lamp+0.66*wax)
		*(0.48*cord+0.39*bound+0.18*lining+0.086*band);
	EMISSION=lighting+ALBEDO*(0.085+0.07*border+0.12*COLOR.a)+rim*(1.0-0.52*border)*hollow
		+silk*vec3(0.39,0.223,0.114)*lift*braid_light+vec3(0.034,0.013,0.010)*lamp*tuft;
	// Keep the face framing in oxblood. Below it, use midnight velvet
	// and a restrained antique thread on the existing woven borders.
	float coat=1.0-hood;
	vec3 ink=vec3(0.67,0.76,0.87);
	vec3 cloth_tint=mix(ink,vec3(0.66,0.76,0.86),shoulder);
	vec3 thread_tint=vec3(0.44,0.75,0.87);
	vec3 finish=mix(cloth_tint,thread_tint,border);
	float wire=coat*(0.76*bound+0.54*gilt+0.13*cord);
	vec3 brass=vec3(0.50,0.265,0.088);
	ALBEDO=ALBEDO*mix(vec3(1.0),finish,coat)+wire*brass*0.42;
	EMISSION*=mix(vec3(1.0),finish,coat);
	EMISSION+=wire*brass*(0.39+0.57*lamp+0.22*moon+0.32*shine)*hollow;
	EMISSION+=coat*(1.0-border)*plush*hollow*vec3(0.031,0.040,0.054)*(0.53+window_wrap);
	// Keep the shell and shoulders in the same dye family. Preserve
	// the oxblood facing and let the nap soften the sleeve silhouette.
	vec3 wool=mix(vec3(1.0),vec3(0.64,0.83,1.11),crown);
	wool*=mix(vec3(1.0),vec3(1.0,0.91,0.73),sleeve*(1.0-border));
	// Keep the facing in the shadow of the extended hood lip.
	wool*=mix(vec3(1.0),vec3(0.63,0.72,0.85),hood*border);
	ALBEDO*=wool;
	EMISSION*=wool;
	EMISSION+=hood*bound*vec3(0.29,0.146,0.061)*(0.35+lamp+0.28*moon)*hollow;
	EMISSION+=coat*(1.0-border)*vec3(0.029,0.027,0.032)*hollow*(0.42+0.48*lamp+0.44*window_wrap);
	EMISSION+=sleeve*(1.0-border)*vec3(0.012,0.011,0.013)*hollow*tuft;
	// The nap is flattened where the raised yarn catches and rubs.
	float rubbed=smoothstep(0.23,0.76,mottling+0.18*thread);
	float high_pile=clamp(0.17+0.62*COLOR.r+0.66*crest-0.53*shadow,0.0,1.0);
	float faded=rubbed*high_pile*(1.0-border)*hollow;
	// Lower the old chalky patches on the arms. Velvet returns a broad
	// highlight at grazing angles and goes dark in the fold valleys.
	faded*=1.0-0.51*sleeve-0.34*shoulder;
	vec3 ash=vec3(0.088,0.071,0.063);
	ALBEDO+=ash*faded*0.52;
	EMISSION+=ash*faded*(0.46+0.48*lamp+0.27*window_wrap);
	ROUGHNESS=clamp(ROUGHNESS-0.13*faded+0.084*gilt*rubbed,0.34,1.0);
	if(border<0.5){
		float brush=clamp(0.76+0.69*brushed+0.22*(nap-0.5)+0.29*(damask_lift-0.5),0.29,1.29);
		float satin_lobe=smoothstep(0.055,0.79,1.0-facing+0.19*brushed);
		float loft=hollow*(0.45+0.55*high_pile)*(0.95-0.21*hood);
		vec3 silk_rake=vec3(0.168,0.089,0.061)*(0.64*lamp+0.36*wax)
			+vec3(0.089,0.143,0.224)*(0.78*window_wrap+0.22*moon);
		if(sunrise.x>0.0){
			silk_rake=vec3(0.085,0.103,0.138)*lamp+vec3(0.224,0.152,0.09)*sun_roll;
		}
		float return_light=(0.19+0.98*satin_lobe+0.27*plush)*(0.75+0.25*brush_dir);
		ALBEDO*=vec3(0.91,0.91,1.0)*(0.88+0.18*brush);
		EMISSION*=0.88+0.16*brush;
		EMISSION+=silk_rake*loft*brush*return_light;
		ROUGHNESS=clamp(ROUGHNESS+0.048-0.11*brushed-0.067*satin_lobe,0.48,1.0);
	}
	// Resolve individual stitches near the camera, average their
	// coverage as the embroidered band recedes to a few pixels.
	float along=UV.x*14.0+0.17*sin(UV.x*5.7)+UV.y*1.35;
	float spacing=fwidth(along);
	float dash=mix(0.47,1.0-smoothstep(0.14,0.33,abs(fract(along)-0.50)),1.0-smoothstep(0.18,0.55,spacing));
	float seam_dist=abs(abs(UV.y-0.5)-0.35+0.011*sin(9.0*UV.x));
	float seam_mask=band*(1.0-smoothstep(0.008,0.022+0.56*footprint,seam_dist))*min(1.0,0.035/footprint);
	EMISSION*=1.0-0.36*rubbed*(gilt+0.38*bound);
	EMISSION+=seam_mask*dash*vec3(0.52,0.319,0.162)*(0.47+0.68*lamp+0.25*moon)*(0.82+0.23*nap);
	// Both cape leaves have a continuous warp and the same 0..1 weft.
	// Embroider the last quarter of each leaf above the actual rolled edge.
	// Resolve the split lozenges where possible, retain the braid at distance.
	if(shoulder>0.5 && border<0.5){
		float crosswise=UV.y;
		float fy=clamp(fwidth(crosswise),0.002,0.24);
		float ribbon=1.0-smoothstep(0.074,0.089+0.42*fy,abs(crosswise-0.161));
		float along_warp=UV.x*1.81;
		float across=(crosswise-0.161)/0.079;
		float step_width=max(0.01,fwidth(along_warp));
		float diamonds=abs(fract(along_warp)-0.5)*2.0;
		float motif=diamonds+0.84*abs(across)+0.16*sin(6.283185*diamonds)*abs(across);
		float aa=clamp(step_width+fy*3.4,0.05,0.46);
		float line=1.0-smoothstep(0.042,0.074+aa,abs(motif-0.73));
		float eye=1.0-smoothstep(0.12,0.19+aa*0.5,motif);
		float barbs=1.0-smoothstep(0.05,0.088+aa,abs(motif-1.26));
		float fillet=1.0-smoothstep(0.007,0.015+0.54*fy,abs(abs(crosswise-0.161)-0.080));
		fillet*=min(1.0,0.026/fy);
		float resolved=1.0-smoothstep(0.12,0.43,step_width+fy*1.32);
		float knot=mix(0.135,0.69*line+0.23*barbs+0.72*eye,resolved);
		float metal_yarn=clamp(fillet+1.12*knot*ribbon,0.0,1.0);
		float bounce=(0.20+0.44*lamp+0.21*window_wrap+0.41*shine+0.34*sky_shine);
		float relief_light=clamp(hollow*(0.76+0.51*tuft)*(0.85+0.37*damask_lift),0.32,1.14);
		vec3 madder=vec3(0.362,0.052,0.046)*(0.58+0.60*damask_lift);
		vec3 bullion=vec3(0.77,0.512,0.241)*(0.85+0.29*nap-0.22*rubbed);
		ALBEDO=mix(ALBEDO*vec3(0.88,0.83,0.95),madder*0.46,0.78*ribbon);
		ALBEDO+=0.42*bullion*metal_yarn;
		EMISSION*=vec3(0.84,0.77,0.91)*(1.0-0.57*ribbon);
		EMISSION+=(1.19*madder*ribbon+1.66*bullion*metal_yarn)*bounce*relief_light;
		EMISSION+=vec3(0.068,0.032,0.026)*damask_lift*relief_light*(1.0-ribbon);
		ROUGHNESS=mix(ROUGHNESS,0.47,metal_yarn);
	}
	// Absorb specular light in the wool valleys. The raised metallic
	// threads and narrow turned silk lining keep their own response.
	float plain=(1.0-border)*clamp(hood+coat+sleeve,0.0,1.0);
	float lay=0.5+0.5*sin(18.0*pos.y+3.6*pos.x+1.41*gather+1.9*sin(6.3*pos.x));
	float loft_band=plain*(0.61+0.39*tuft)*(0.42+0.58*lay);
	// Raised wool picks up grazing light while the troughs stay matte.
	float wool_edge=pow(1.0-clamp(abs(dot(NORMAL,VIEW)),0.0,1.0),2.0)*plain*hollow;
	EMISSION+=wool_edge*(0.52+0.48*nap)*(vec3(0.081,0.041,0.025)*lamp+vec3(0.037,0.052,0.095)*window_wrap);
	ALBEDO*=1.0-0.17*plain+0.25*loft_band;
	EMISSION*=1.0-0.19*plain+0.16*loft_band;
	EMISSION+=loft_band*hollow*(vec3(0.036,0.019,0.015)*lamp+vec3(0.019,0.032,0.056)*window_wrap);
	EMISSION+=lining*vec3(0.081,0.017,0.012)*(0.3+0.7*lamp);
	ROUGHNESS=mix(ROUGHNESS,0.91,plain*0.65);
	SPECULAR*=1.0-0.44*plain;
	// Worn bullion stands proud on the bias binding. Use the same seam
	// for relief, occlusion and abrasion and filter stitches independently.
	float piping=abs(abs(UV.y-0.5)-0.393);
	float thread_width=max(0.001,fwidth(UV.y));
	float piping_mask=border*(1.0-smoothstep(0.004,0.014+thread_width,piping))*min(1.0,0.017/thread_width);
	float trough_mask=border*(1.0-smoothstep(0.012,0.037+thread_width,piping))*min(1.0,0.036/thread_width);
	float rubbed_edge=piping_mask*(0.46+0.39*nap+0.15*rubbed);
	float seam_height=piping_mask-0.41*trough_mask;
	vec2 trim_slope=clamp(vec2(-dFdx(seam_height),dFdy(seam_height)),vec2(-0.24),vec2(0.24));
	NORMAL=normalize(NORMAL+vec3(trim_slope*0.76,0.0));
	ALBEDO*=1.0-0.35*trough_mask;
	EMISSION*=1.0-0.29*trough_mask;
	vec3 worn_gold=vec3(0.39,0.187,0.071);
	ALBEDO+=worn_gold*rubbed_edge;
	EMISSION+=worn_gold*rubbed_edge*(0.41+0.65*lamp+0.52*window_wrap)*hollow;
	ROUGHNESS=mix(ROUGHNESS,0.49,rubbed_edge);
	float soft_rake=pow(max(0.0,1.0-facing),2.0)*high_pile;
	vec3 edge_dye=mix(vec3(0.116,0.067,0.045),vec3(0.064,0.087,0.16),window_wrap);
	EMISSION+=edge_dye*plain*soft_rake*(0.56+0.44*nap)*hollow;
	EMISSION*=1.0-0.16*plain*shadow;
	ALBEDO*=1.0+plain*(0.16*(mottling-0.5)+0.07*(nap-0.5));
	// A continuous inset follows the warp from the shoulder to the
	// wrist. Use the same leaf repeat on both arms, mirrored at cutting.
	if(sleeve>0.5){
		float rake=clamp(0.28+0.50*lamp+0.34*window_wrap+0.19*moon+0.37*sun_roll,0.23,1.25);
		float polish=0.48*shine+0.34*sky_shine+0.20*gold_flash;
		vec3 antique=vec3(0.68,0.411,0.177)*(0.88+0.25*nap-0.16*rubbed);
		if(border<0.5){
			float t=p.y;
			float seam=p.x-0.25+handed*(0.033+0.022*sin(6.1*t))+0.009*sin(12.0*t+handed);
			float across=abs(seam);
			float width=0.034+0.017*smoothstep(0.10,0.41,t)-0.012*smoothstep(0.49,0.68,t);
			float fw=clamp(fwidth(seam),0.0003,0.08);
			float run=smoothstep(0.038,0.09,t)*(1.0-smoothstep(0.67,0.683,t));
			float inset=run*(1.0-smoothstep(width-fw,width+fw,across));
			float edge=abs(across-width);
			float corded=run*(1.0-smoothstep(0.001,0.003+0.55*fw,edge))*min(1.0,0.009/fw);
			float valley=run*(1.0-smoothstep(0.004,0.014+fw,edge))*min(1.0,0.024/fw);
			// Keep the weave attached to the cut as the wrist twists.
			float figured=t*7.0+0.1;
			vec3 woven=texture(brocade,UV*vec2(1.35,1.8)).rgb;
			float bloom=smoothstep(0.027,0.155,woven.g);
			float silk_nap=(0.48+0.52*tuft)*(0.66+0.34*high_pile);
			float shade=clamp(0.81+0.24*gather-0.47*shadow,0.29,1.07)*hollow;
			float roll=0.96+0.14*brushed+0.16*thread;
			float join=1.0-smoothstep(0.0,0.028,abs(t-0.685));
			float stitch=abs(fract(figured*13.0)-0.5);
			float beads=mix(0.65,1.0-smoothstep(0.21,0.37,stitch),1.0-smoothstep(0.18,0.45,fwidth(t)*91.0));
			float petal_dist=abs(fract(figured)-0.5)*2.0+0.82*across/width;
			float aa=clamp(7.0*fwidth(t)+fw/width,0.01,0.53);
			float leaf=1.0-smoothstep(0.023,0.072+aa,abs(petal_dist-0.56));
			float bud=1.0-smoothstep(0.07,0.146+aa,petal_dist);
			float sprig=mix(0.10,leaf*0.63+bud,1.0-smoothstep(0.18,0.50,aa))*inset;
			float bullion=corded*(0.39+0.49*beads)+0.47*sprig;
			vec3 claret=vec3(0.202,0.041,0.054)*(0.48+0.52*damask_lift);
			vec3 warp=vec3(0.049,0.042,0.062)*bloom*(0.42+0.58*detail);
			float depth=shade*roll*(1.0-0.37*join);
			ALBEDO=mix(ALBEDO*vec3(0.76,0.69,0.88)+warp,claret,0.82*inset)*depth;
			EMISSION=EMISSION*vec3(0.81,0.78,0.84)*depth*(1.0-0.63*inset);
			EMISSION+=(warp+claret*inset)*rake*silk_nap*depth;
			EMISSION*=1.0-0.54*valley;
			EMISSION+=antique*bullion*(rake+polish)*depth;
			// A broad return from the pile on curved ridges, occlusion
			// in the tuck. Use the same height as the silhouette.
			vec3 nap_key=mix(vec3(0.153,0.098,0.075),vec3(0.106,0.144,0.204),window_wrap);
			if(sunrise.x>0.0){
				nap_key=mix(vec3(0.098,0.116,0.151),vec3(0.21,0.123,0.071),sun_roll);
			}
			EMISSION+=nap_key*max(0.0,roll_light)*rake*silk_nap*(1.0-0.71*inset);
			ROUGHNESS-=0.075*max(0.0,roll_light);
			// Raking light follows the long fold instead of lighting
			// all of the brocade with the same flat emission.
			float tension=smoothstep(-0.57,0.77,gather);
			float hollowing=(0.68+0.36*tension)*(1.0+0.24*gathering);
			EMISSION*=mix(vec3(1.0),vec3(0.83,0.93,1.02)*hollowing*nap_gain,run);
			vec3 nap_sky=mix(vec3(0.136,0.087,0.058),vec3(0.076,0.124,0.201),window_wrap);
			if(sunrise.x>0.0){nap_sky=mix(vec3(0.078,0.092,0.124),vec3(0.175,0.120,0.072),sun_roll);}
			float glow=(0.25+0.75*tension)*(0.22+0.53*plush+0.35*damask_lift+0.28*crest);
			EMISSION+=nap_sky*glow*nap_gain*run*(1.0-0.75*inset)*hollow;
			// The inner turn absorbs the sky. Only the upper lip
			// facing the key returns a soft highlight.
			float ridge_lit=max(0.0,gathering);
			vec3 pile_light=mix(vec3(0.142,0.096,0.062),nap_sky,0.65*window_wrap);
			EMISSION+=ridge_lit*pile_light*(0.50+0.36*lamp+0.28*plush)*nap_gain*hollow;
			EMISSION*=1.0-0.29*max(0.0,-gathering);
			// A short diagonal pile below the raised cords.
			float twill_rib=twill(UV*vec2(0.67,0.95),mottling)*(1.0-inset);
			ALBEDO=ALBEDO*(1.0+0.14*twill_rib)+antique*bullion*0.31;
			EMISSION*=1.0+0.11*twill_rib;
			// Return the same cold edge and warm pile light on the raised
			// lip, fading to self-shadow in the valley without repainting UVs.
			float fold_lip=max(0.0,elbow_fold);
			EMISSION+=pile_light*fold_lip*(0.55+0.48*rake)*hollow*(1.0-0.72*inset);
			EMISSION*=1.0-0.33*max(0.0,-elbow_fold);
			float height_bias=0.27*elbow_fold+corded-0.54*valley+0.30*sprig+0.19*bloom;
			vec2 ridge_slope=vec2(-dFdx(height_bias),dFdy(height_bias));
			NORMAL=normalize(NORMAL+vec3(clamp(ridge_slope,vec2(-0.2),vec2(0.2)),0.0)*detail);
			ROUGHNESS=mix(ROUGHNESS,0.46,clamp(0.19*inset+0.75*bullion,0.0,1.0));

			// Madder silk, dark against the wrist and under the old gold
			// welt. Both folded edges remain on the skinned return.
			float row=t*63.0-56.0;
			float pixel_row=clamp(fwidth(row),0.018,2.0);
			float facing_mask=smoothstep(-0.12,0.35,row);
			float silk_fold=(row-2.03)*0.97;
			float round_lip=exp(-silk_fold*silk_fold);
			float inner_shade=1.0-0.82*smoothstep(2.4,5.25,row);
			float shade_welt=0.43+0.57*smoothstep(0.0,1.16,row);
			float satin_light=(0.44+0.55*rake+0.29*polish)*inner_shade*shade_welt;
			// A backstitch on the outward face shrinks to a continuous,
			// dull line at playing distance. Close the repeat at the UV seam.
			float stitch_phase=p.x*72.0+row*0.18;
			float resolve=1.0-smoothstep(0.21,0.51,fwidth(stitch_phase));
			float dash_coverage=mix(0.54,1.0-smoothstep(0.18,0.35,abs(fract(stitch_phase)-0.5)),resolve);
			float needle=abs(row-1.10-0.035*sin(p.x*75.39822));
			float seam_yarn=(1.0-smoothstep(0.035,0.105+0.50*pixel_row,needle))*min(1.0,0.22/pixel_row);
			vec3 wine_silk=vec3(0.139,0.038,0.046)*(0.87+0.21*tuft+0.09*brushed);
			vec3 fold_glint=mix(vec3(0.104,0.055,0.037),vec3(0.081,0.057,0.086),window_wrap);
			vec3 facing_color=wine_silk+round_lip*fold_glint*(0.50+0.60*plush+0.28*brush_dir);
			facing_color+=vec3(0.23,0.135,0.069)*seam_yarn*dash_coverage;
			ALBEDO=mix(ALBEDO,0.71*facing_color*inner_shade*shade_welt,facing_mask);
			EMISSION=mix(EMISSION,facing_color*satin_light,facing_mask);
			ROUGHNESS=mix(ROUGHNESS,0.74-0.17*round_lip,facing_mask);
			SPECULAR=mix(SPECULAR,0.10+0.12*round_lip,facing_mask);
		}else if(mantle_pattern==2){
			float gold=fate_cuff(UV);
			vec3 ground=vec3(0.118,0.047,0.114)*(0.75+0.35*nap+0.18*brushed);
			vec3 braid_gold=antique*vec3(0.78,0.95,0.83);
			ALBEDO=mix(ground,braid_gold*0.62,gold);
			EMISSION=hollow*(ground*(0.62+0.35*rake)+braid_gold*gold*(0.28+0.43*rake+0.30*polish));
			ROUGHNESS=mix(0.84,0.51,gold);
			METALLIC=0.26*gold;
			SPECULAR=0.12+0.15*gold;
		}else{
			// Retain the original jacquard. Pick out the low-contrast
			// couching threads against an oxblood satin foundation.
			float embroidery_mask=smoothstep(0.065,0.47,weave.r)*curve;
			float gold_mask=clamp(0.64*embroidery_mask+0.33*gilt+0.15*bound,0.0,1.0);
			vec3 satin_base=vec3(0.154,0.025,0.036)*(0.62+0.47*nap);
			vec3 aged=vec3(0.76,0.90,1.0)*(0.83+0.17*tuft);
			ALBEDO=ALBEDO*aged+satin_base*0.52+antique*gold_mask*0.21;
			EMISSION*=aged;
			EMISSION+=hollow*(satin_base*0.59*rake+antique*gold_mask*(0.31*rake+0.52*polish)*lift);
			ROUGHNESS=mix(0.78,0.43,gold_mask);
			// Couched bullion on a garnet ground. Soften the black gaps
			// between old stitches, leaving worn crests to catch the key.
			float fibre_light=nap_gain*(0.69+0.22*tuft+0.19*twist*fine);
			float wire_light=(0.11+0.30*rake+0.66*polish)*fibre_light;
			vec3 thread_color=vec3(0.72,0.502,0.263)*gold_mask;
			vec3 pad=vec3(0.090,0.024,0.036)*curve*(0.69+0.52*damask_lift);
			EMISSION=EMISSION*vec3(0.65,0.76,0.84)+(thread_color*wire_light+pad)*hollow;
			ALBEDO=ALBEDO*vec3(0.65,0.74,0.82)+thread_color*0.27;
			METALLIC=0.36*gold_mask;
		}
	}
	if(shoulder>0.5 && border<0.5){
		// Match the collar silk to the new inset and catch light along
		// the old joint between the embroidery and the outer wool.
		float cut=abs(UV.y-0.27);
		float fw=clamp(fwidth(UV.y),0.002,0.25);
		float reed=(1.0-smoothstep(0.003,0.009+fw*0.5,cut))*min(1.0,0.015/fw);
		EMISSION+=vec3(0.48,0.256,0.119)*reed*(0.36+0.59*lamp+0.29*window_wrap)*tuft;
		ALBEDO*=vec3(0.82,0.87,1.03);
		float cap_light=0.44+0.49*plush+0.32*damask_lift;
		vec3 nap_tone=mix(vec3(0.126,0.069,0.046),vec3(0.069,0.112,0.186),window_wrap);
		if(sunrise.x>0.0){nap_tone=mix(vec3(0.075,0.099,0.137),vec3(0.182,0.111,0.051),sun_roll);}
		EMISSION*=vec3(0.80,0.85,1.03)*nap_gain;
		EMISSION+=nap_tone*hollow*cap_light*smoothstep(0.20,0.36,UV.y)*nap_gain;
	}
	if(hood>0.5 || shoulder>0.5){
		// Two dyes in a single weave. The brushed highlights move with
		// the body rather than the camera. Leave the face lining dark.
		float skimming=pow(1.0-facing,1.44);
		float face_key=0.27+0.61*lamp+0.28*window_wrap+0.20*sun_roll;
		float yarn_flash=0.37*shine+0.21*sky_shine+0.21*gold_flash;
		vec3 copper=mix(vec3(0.57,0.268,0.085),vec3(0.76,0.514,0.264),0.35+0.51*nap);
		vec3 claret=vec3(0.208,0.031,0.043)*(0.67+0.48*tuft);
		float patina=(0.75+0.37*tuft-0.19*rubbed)*nap_gain;
		float reflectance=clamp((face_key+yarn_flash)*patina,0.20,1.13);
		if(border<0.5){
			// Cast shadow underneath the long fold, with a small return
			// along its raised edge. Both use the pattern of the actual cut.
			float bias_line=UV.y+0.43-0.125*UV.x+0.10*sin(3.14*abs(UV.x)+0.18);
			float creasing=ridge(bias_line/0.123)+0.62*ridge((bias_line+0.28-0.06*UV.x)/0.107);
			creasing*=hood*(1.0-smoothstep(1.27,1.93,abs(UV.x)))*smoothstep(-1.0,-0.77,UV.y);
			creasing*=smoothstep(0.36,1.06,abs(UV.x));
			float side_return=0.82+0.28*creasing+0.14*plush;
			vec3 nap_dye=mix(vec3(0.055,0.045,0.091),vec3(0.09,0.105,0.185),window_wrap);
			vec3 velvet_edge=mix(vec3(0.174,0.083,0.050),vec3(0.052,0.102,0.22),window_wrap);
			if(sunrise.x>0.0){
				velvet_edge=mix(vec3(0.056,0.085,0.155),vec3(0.205,0.123,0.072),sun_roll);
			}
			float knot_shadow=0.64+0.36*smoothstep(0.16,0.85,UV.y);
			float lay=side_return*mix(1.0,knot_shadow,shoulder);
			ALBEDO=ALBEDO*vec3(0.64,0.72,0.86)*lay+nap_dye*hollow*(0.31+0.17*petal);
			EMISSION=EMISSION*vec3(0.70,0.76,0.91)*lay;
			EMISSION+=hollow*patina*(velvet_edge*(0.57*skimming+0.48*max(0.0,creasing))
				+nap_dye*(0.18+0.27*petal)*lay);
			// Turn the collar and cowl in opposite directions on the loom.
			vec2 cut_uv=mix(UV.yx*vec2(0.73,0.57),UV,hood);
			float rib=twill(cut_uv,mottling);
			float plush_grain=1.0+0.145*rib+0.26*brushed;
			ALBEDO*=plush_grain;
			EMISSION=EMISSION*plush_grain+hollow*nap_dye*(0.18+0.24*petal)*lay;
			ROUGHNESS=clamp(ROUGHNESS-0.084*rib-0.10*brushed,0.37,1.0);
			if(hood>0.5){
				float crest_u=abs(UV.x);
				float crest_v=-UV.y;
				// Recut the original split seal on the straight grain. Keep
				// only the lozenge, leaving the velvet over the temples plain.
				vec2 seal_cut=vec2(crest_u*1.22,(crest_v-0.751)*1.61+0.676);
				float crest_y=seal_cut.y-0.676-0.15*seal_cut.x;
				float crest_diamond=seal_cut.x/0.208+abs(crest_y)/0.197;
				float crest_bed=1.0-smoothstep(0.97,1.08,crest_diamond);
				float crest_taper=smoothstep(0.025,0.112,crest_u)*(1.0-smoothstep(1.55,1.91,crest_u));
				// Two couched threads enclose a narrow winding vine. The
				// arclength coordinate follows the lip as the hood flexes.
				float ribbon_v=crest_v-0.906;
				float crest_ribbon=(1.0-smoothstep(0.055,0.067,abs(ribbon_v)))*crest_taper;
				float crest_braid=stitch_line(abs(ribbon_v)-0.060,0.0058);
				float vine=26.0*crest_u;
				float stem=stitch_line(ribbon_v-0.026*sin(vine),0.010);
				float leaf=stitch_line(ribbon_v+0.014*sin(vine),0.013)*pow(abs(sin(vine)),3.0);
				crest_braid+=(stem+leaf)*(1.0-smoothstep(0.65,2.8,fwidth(vine)));
				float crest_spine=stitch_line(crest_u-0.008,0.005)*(1.0-smoothstep(0.612,0.638,crest_v));
				float crest_seam=crest_spine*smoothstep(0.023,0.32,crest_v);
				vec3 thread_mask=couching(vec2(seal_cut.x,-seal_cut.y))*(1.0-smoothstep(1.05,1.23,crest_diamond));
				float crest_medal=1.0-smoothstep(0.19,0.255,crest_diamond);
				float crest_silk=max(crest_bed,0.24*crest_ribbon);
				float brass_weight=clamp(thread_mask.r+crest_braid*crest_taper+0.82*crest_seam,0.0,1.0);
				float crest_recess=thread_mask.b*(1.0-0.89*crest_medal);
				// The needle enters at the darker edge. Slope and silk grain
				// modulate both the diffuse response and the glancing glint.
				float crest_raised=brass_weight-0.36*crest_recess;
				vec2 crest_slope=clamp(vec2(-dFdx(crest_raised),dFdy(crest_raised)),vec2(-0.56),vec2(0.56));
				NORMAL=normalize(NORMAL+vec3(0.35*crest_slope,0.0));
				float crest_glint=clamp(0.84+0.39*crest_slope.y-0.25*crest_slope.x+0.18*rib+0.29*brushed,0.36,1.38);
				float metallic=reflectance*crest_glint;
				vec3 yarn_color=brass_weight*copper*vec3(1.15,1.24,1.18)+thread_mask.g*vec3(0.35,0.31,0.22);
				vec3 crest_ruby=vec3(0.37,0.028,0.041)*crest_medal*(0.61+0.42*smoothstep(-0.031,0.024,crest_y));
				crest_ruby+=vec3(0.50,0.24,0.103)*crest_medal*stitch_line(crest_y-0.45*crest_u+0.012,0.005);
				vec3 crest_padded=claret*crest_silk*(0.90+0.57*crest_bed+0.15*rib)+crest_ruby;
				float hollow_cut=(1.0-0.45*crest_silk)*(1.0-0.54*crest_recess);
				vec3 plum=vec3(1.18,0.82,0.81);
				ALBEDO=ALBEDO*plum*hollow_cut+crest_padded*0.61+0.57*yarn_color*crest_glint;
				EMISSION=EMISSION*plum*hollow_cut+crest_padded*0.59*face_key;
				EMISSION+=hollow*yarn_color*(0.095+0.94*metallic)+crest_taper*crest_braid*copper*(0.106+0.13*reflectance);
				ROUGHNESS=mix(ROUGHNESS,0.43,brass_weight);
				if(sunrise.x>0.0){
					// The pavilion throws a warm cast onto the top of the hood.
					// Sky reflected into the nap fills the shadows. The raised
					// metal thread catches more of it than the recessed silk.
					vec3 sky_dye=vec3(0.76,1.02,1.18);
					float skylight_fill=(0.48+0.52*hollow)*(0.74+0.26*damask_lift);
					ALBEDO*=sky_dye;
					EMISSION=EMISSION*sky_dye+vec3(0.003,0.024,0.066)*skylight_fill;
					EMISSION+=vec3(0.011,0.127,0.214)*brass_weight*metallic*skylight_fill;
				}
			}
		}else if(lining<0.5){
			// Old red facing, outlined in twisted brass. Smooth to the
			// average thread coverage on the play camera.
			float weight=0.46+0.43*curve;
			float wrapped=clamp(0.61*gilt+0.54*bound+0.30*cord,0.0,1.0);
			float braid_key=(0.54+0.46*weight)*reflectance;
			float fillet=stitch_line(abs(UV.y-0.5)-0.414,0.022);
			vec3 relief_color=copper*(wrapped+0.4*fillet)*braid_key;
			ALBEDO=0.68*ALBEDO+0.42*claret*weight+0.41*relief_color;
			EMISSION=0.77*EMISSION+hollow*(0.66*claret*face_key*weight+0.84*relief_color);
			ROUGHNESS=mix(ROUGHNESS,0.49,wrapped);
		}
	}
	if(mantle_pattern==1 && hood<.5 && border<.5){
		vec3 ink_blue=vec3(.61,.88,1.05);
		EMISSION*=ink_blue;
		ALBEDO*=ink_blue;
	}
	if(mantle_pattern==2 && hood<.5 && border<.5){
		// Mid-scale silk and cut pile stay on the original pattern.
		// Spare the facing and the two bands of embroidered trim.
		vec2 bolt=UV*vec2(3.0,2.5);
		float plain_panel=1.0;
		if(sleeve>0.5){
			bolt=vec2(p.x*8.0,p.y*6.3+0.22*sin(6.283185*p.x));
			plain_panel=1.0-smoothstep(0.57,0.676,p.y);
			plain_panel*=smoothstep(0.052,0.084,abs(p.x-0.25+0.044*handed));
		}else if(shoulder>0.5){
			bolt=UV*vec2(1.36,2.4);
			plain_panel=smoothstep(0.27,0.34,UV.y);
		}
		float brocatelle=figured_pile(bolt)*plain_panel;
		float grain_lift=0.78+0.16*brushed+0.14*jacquard;
		float lips=max(0.0,press);
		float hollow_fold=clamp(1.0+0.47*min(0.0,press),0.44,1.0);
		float bright=0.28+0.53*lamp+0.42*window_wrap+0.23*sun_roll;
		vec3 sheen=mix(vec3(0.244,0.123,0.084),vec3(0.114,0.160,0.265),window_wrap);
		if(sunrise.x>0.0){
			sheen=mix(vec3(0.079,0.107,0.176),vec3(0.228,0.142,0.089),sun_roll);
		}
		float level=grain_lift*(1.0+0.48*brocatelle)*hollow_fold;
		ALBEDO*=vec3(1.12,0.86,1.08)*level;
		EMISSION*=vec3(1.07,0.92,1.10)*level;
		EMISSION+=sheen*bright*hollow*hollow_fold*(0.68*lips+0.36*max(0.0,brocatelle)
			+0.13*plain_panel*(0.38+0.62*plush));
		vec2 pile_slope=vec2(-dFdx(brocatelle),dFdy(brocatelle));
		NORMAL=normalize(NORMAL+vec3(0.21*pile_slope,0.0));
		ROUGHNESS=clamp(ROUGHNESS-0.13*brocatelle-0.074*lips,0.48,1.0);
		if(sleeve>0.5){
			// Dark plum pile absorbs the broad blue return. Only the
			// pressed leaves of the damask and the ridge catch the rim.
			float floral=figured_pile(vec2(10.0*p.x,8.0*p.y+0.28*sin(p.x*18.84956)));
			vec3 plum=vec3(0.101,0.042,0.094)*(0.80+0.34*jacquard+0.34*floral);
			float roll_lightness=hollow*clamp(0.69+0.32*gather+0.32*plush,0.21,1.34);
			float outer=1.0-smoothstep(0.873,0.902,p.y);
			ALBEDO=mix(ALBEDO,ALBEDO*0.39+plum*roll_lightness,outer);
			EMISSION=mix(EMISSION,EMISSION*vec3(0.41,0.32,0.34)+plum*bright*roll_lightness,outer);
			ROUGHNESS=max(ROUGHNESS,0.77*outer);
			SPECULAR*=1.0-0.56*outer;
		}
	}
	if(mantle_pattern==3 && hood<.5){
		vec3 stain=mix(vec3(.88,.81,.80),vec3(1.10,1.02,.92),smoothstep(.05,.81,damask_lift));
		stain*=vec3(1.11,1.03,.89)*(.98+0.05*nap);
		ALBEDO*=stain;
		EMISSION*=stain;
		ROUGHNESS=max(ROUGHNESS,.82);
	}
	if(canopy_light.a>0.0){
		float boundary=pos.x+0.32*pos.y+0.14*sin(5.1*pos.z+valance)+0.135*valance;
		float shade=smoothstep(1.67,2.14,boundary);
		vec3 tone=mix(vec3(0.943),vec3(1.07,1.033,0.98),shade)*canopy_light.rgb*canopy_light.a;
		if(road_west.r>0.0){
			float side_light=smoothstep(-0.95,0.95,pos.x+0.45*world_n.x);
			vec3 reflection=mix(road_west,road_east,side_light);
			tone*=mix(vec3(1.0),reflection,0.48+0.43*abs(world_n.x));
			// A narrow edge on the raised weave follows the actual folds.
			float rim=pow(1.0-clamp(abs(dot(NORMAL,VIEW)),0.0,1.0),2.0);
			EMISSION+=max(reflection-vec3(0.93),vec3(0.0))*rim*0.23;
			if(water_light.x>0.0){
				// Shallow ripples refract the quay light upwards under the sleeves.
				float phase=water_light.y;
				float a=pos.y*17.0+sin(4.2*pos.x+phase*1.6)+2.6*pos.z;
				float b=sin(3.8*pos.x-1.3*phase)+cos(8.0*pos.z+phase);
				float glint_band=pow(max(0.0,cos(a+phase*2.2+0.89*b)),5.0);
				float low=clamp(0.54-0.52*world_n.y,0.0,1.0);
				EMISSION+=vec3(0.041,0.139,0.235)*water_light.x*low*(0.22+glint_band)*(sleeve+0.33*shoulder);
			}
		}
		EMISSION*=tone;
		ALBEDO*=tone;
	}

}
"""
	var weave := Image.new()
	if stage.approved_art != null:
		weave = stage.approved_art.get_region(Rect2i(496,173,57,46))
	else:
		weave = Image.create(4,4,false,Image.FORMAT_RGB8)
		weave.fill(Color("131118"))
	weave.generate_mipmaps()
	var cloth_map := ImageTexture.create_from_image(weave)
	var cache := {}
	var count := 0
	for child in rig.get_children():
		var part := child as MeshInstance3D
		if part == null:
			continue
		for i: int in range(part.mesh.get_surface_count()):
			var base := part.mesh.surface_get_material(i) as StandardMaterial3D
			if base == null or not TONES.has(base.resource_name):
				continue
			var wide := part.name in [&"Mantle", &"Mantlet"]
			var arm := String(part.name).begins_with("Sleeve")
			var key := base.resource_name + String(part.name)
			if not cache.has(key):
				var mat := ShaderMaterial.new()
				mat.shader = fabric
				mat.set_shader_parameter("sunrise",morning_sun)
				mat.set_shader_parameter("damask",cloth_map)
				mat.set_shader_parameter("goldwork",GOLDWORK)
				mat.set_shader_parameter("brocade",base.albedo_texture if base.albedo_texture != null else cloth_map)
				var border := base.resource_name in ["Madder", "Oxblood"]
				mat.set_shader_parameter("border",1.0 if border else 0.0)
				mat.set_shader_parameter("hood",1.0 if part.name == &"Cowl" else 0.0)
				mat.set_shader_parameter("sleeve",1.0 if arm else 0.0)
				mat.set_shader_parameter("mantle_pattern",MantleStudy.CUTS.find(MantleStudy.selected())+1)
				mat.set_shader_parameter("shoulder",1.0 if part.name == &"Mantlet" else 0.0)
				mat.set_shader_parameter("handed",-1.0 if part.name == &"SleeveL" else 1.0)
				mat.set_shader_parameter("dye", TONES[base.resource_name])
				var repeats := Vector2(2,2) if arm else Vector2(3,2)
				if wide:
					repeats = Vector2(4,1) if part.name == &"Mantlet" else Vector2(4,2)
				mat.set_shader_parameter("repeat_scale", Vector2.ONE if border else repeats)
				cache[key] = mat
			part.set_surface_override_material(i, cache[key])
			part.layers |= COSTUME_LAYER
			count += 1
	var edge := OmniLight3D.new()
	edge.name = "CostumeEdge"
	edge.light_cull_mask = COSTUME_LAYER
	edge.light_color = Color("85b4ed") if morning_sun.is_zero_approx() else Color("ffd297")
	edge.light_energy = 3.48 if morning_sun.is_zero_approx() else 2.95
	edge.omni_range = 5.2
	edge.position = Vector3(2.75, 3.52, -3.32)
	stage.add_child(edge)
	return count

# Find the two independent velvet panels once, outside the animation loop.
static func elbow_panels(rig: Skeleton3D) -> Array[ShaderMaterial]:
	var result: Array[ShaderMaterial] = []
	for name: String in ["SleeveL","SleeveR"]:
		var sleeve := rig.find_child(name,true,false) as MeshInstance3D
		if sleeve == null:
			continue
		for i: int in range(sleeve.mesh.get_surface_count()):
			if sleeve.mesh.surface_get_material(i).resource_name == "Aubergine":
				var panel := sleeve.get_surface_override_material(i) as ShaderMaterial
				if panel != null:
					result.append(panel)
				break
	return result
