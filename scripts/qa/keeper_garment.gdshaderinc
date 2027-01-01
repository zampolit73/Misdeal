// The cloak and all fitted pieces receive the same light and wind.
// Only the free drape has a second UV set for its suspended gathering.
uniform float pelerine;
uniform vec3 sling_motion;
uniform vec3 gather;
uniform vec2 repeat_scale = vec2(1.0);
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
	if(pelerine>0.5){
		float bias=sin(UV.y*3.141593)*sin(UV2.y*3.141593);
		VERTEX+=bias*(0.27*sling_motion+0.17*gather);
	}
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
			shift+=NORMAL*(0.043*press-0.043*loose*sleeve_load.x*under);
			shift+=0.90*free_edge*(sleeve_fall+vec3(-0.016*handed,0.012*strain.x,0.0));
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

void canopy(vec3 pos,vec3 world_n,vec3 view_normal,vec3 eye,inout vec3 albedo,inout vec3 glow){
	if(canopy_light.a>0.0){
		float boundary=pos.x+0.32*pos.y+0.14*sin(5.1*pos.z+valance)+0.135*valance;
		float shade=smoothstep(1.67,2.14,boundary);
		vec3 tone=mix(vec3(0.943),vec3(1.07,1.033,0.98),shade)*canopy_light.rgb*canopy_light.a;
		if(road_west.r>0.0){
			float side_light=smoothstep(-0.95,0.95,pos.x+0.45*world_n.x);
			vec3 reflection=mix(road_west,road_east,side_light);
			tone*=mix(vec3(1.0),reflection,0.48+0.43*abs(world_n.x));
			// A narrow edge on the raised weave follows the actual folds.
			float rim=pow(1.0-clamp(abs(dot(view_normal,eye)),0.0,1.0),2.0);
			glow+=max(reflection-vec3(0.93),vec3(0.0))*rim*0.23;
			if(water_light.x>0.0){
				// Shallow ripples refract the quay light upwards under the sleeves.
				float phase=water_light.y;
				float a=pos.y*17.0+sin(4.2*pos.x+phase*1.6)+2.6*pos.z;
				float b=sin(3.8*pos.x-1.3*phase)+cos(8.0*pos.z+phase);
				float glint_band=pow(max(0.0,cos(a+phase*2.2+0.89*b)),5.0);
				float low=clamp(0.54-0.52*world_n.y,0.0,1.0);
				glow+=vec3(0.041,0.139,0.235)*water_light.x*low*(0.22+glint_band)*(sleeve+0.33*shoulder);
			}
		}
		glow*=tone;
		albedo*=tone;
	}
}
