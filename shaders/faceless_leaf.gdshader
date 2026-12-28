shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;

// The substrate and the repoussé share one cut in the same card space.
// No time uniform. Pausing the deal also freezes the ash and the gaze.
uniform bool portrait;
uniform float fill;
uniform float tick;
uniform float awake;
uniform float relief;
uniform float gaze;
uniform float blink;
uniform float spent;
uniform float change;
uniform float charred;
uniform bool debt;
uniform bool empty;
uniform bool missing;
uniform bool signatures;
uniform bool scars;
uniform bool prize;
uniform bool upgrade;
uniform sampler2D prize_art : source_color, filter_linear_mipmap, repeat_disable;
varying vec3 local;
varying vec3 n;

void vertex() {
	local = VERTEX;
	n = NORMAL;
	if (portrait) {
		VERTEX.z = 0.032 + VERTEX.z*relief;
		NORMAL = normalize(vec3(NORMAL.xy*relief,NORMAL.z));
		// A breath, then the jaw loses its definition in the wax.
		VERTEX.y -= 0.013*blink*smoothstep(0.15,0.43,-VERTEX.y);
	}
}

float hash(vec2 q) {
	vec3 w = fract(vec3(q.xyx)*vec3(0.1031,0.11369,0.13787));
	w += dot(w,w.yzx+27.23);
	return fract((w.x+w.y)*w.z);
}
float cloud(vec2 q) {
	vec2 k = floor(q);
	vec2 f = fract(q);
	f = f*f*(3.-2.*f);
	return mix(mix(hash(k),hash(k+vec2(1,0)),f.x),mix(hash(k+vec2(0,1)),hash(k+vec2(1,1)),f.x),f.y);
}
float stroke(float d, float width, float aa) {
	return 1.-smoothstep(width,width+aa,abs(d));
}
float cut(float d, float aa) {
	return 1.-smoothstep(-aa,aa,d);
}
float cross_star(vec2 p, float size, float aa) {
	vec2 q = sqrt(abs(p));
	return cut(q.x+q.y-sqrt(size),aa*2.);
}

void fragment() {
	vec2 p = local.xy;
	vec2 a = abs(p);
	float aa = clamp(length(fwidth(p))*0.52,0.002,0.021);
	float grit = hash(floor(p*278.));
	float old = cloud(p*12.)*0.6+cloud(p*46.)*0.4;
	float edge = fill*2.4-1.21-p.x*0.41-p.y+0.12*(old-0.5);
	float fire = 1.176-2.45*charred-p.y+0.257*(cloud(p*6.3)-0.5)+0.124*(old-0.5)+0.046*(grit-0.5);
	if (edge<0.0 || fire<0.0) discard;
	vec3 hot = debt ? vec3(0.59,0.23,1.) : vec3(1.,0.266,0.037);
	vec3 flare = vec3(0.0);
	vec3 surface = vec3(0.0);
	float metal = 0.22;
	float rough = 0.73;
	float gild = 0.;
	if (portrait) {
		// The cheek and brow are actual raised geometry. Apertures and the
		// disappearing gold leaf stay registered to the curved surface.
		vec2 q = p/vec2(0.393,0.572);
		float x = abs(q.x);
		float y = q.y;
		float wipe = relief*2.58-1.29-y+0.37*(old-0.5);
		if (wipe<0.) discard;
		float bay = abs(x-0.392)/0.244;
		float line_y = 0.141+0.133*(x-0.39);
		float eye = abs(y-line_y)-(1.0-bay*bay)*(0.021+0.049*blink);
		float aperture = cut(eye,aa*1.25)*cut(bay-1.,aa);
		float orb = length((q-vec2(sign(q.x)*0.387+gaze,line_y))*vec2(1.,1.45));
		float sight = cut(orb-0.056,aa*2.)*aperture*blink;
		float pit = length(vec2((x-0.129)*1.06,(y+0.207)*2.2));
		float philtrum = y+0.443+0.081*x-0.017*cos(14.*x);
		float mouth = stroke(philtrum,0.009+0.009*blink,aa)*cut(x-0.276,aa*2.);
		float dark = max(max(aperture,mouth),cut(pit-0.042,aa*2.));
		vec2 f = abs(q);
		float vein = abs(f.x-0.524+0.213*y+0.097*(cloud(q*10.)-0.5));
		float fissure = stroke(vein,0.007,aa*1.18);
		fissure *= scars ? 1.0 : 0.52;
		float brow = stroke(abs(q.x)*0.52+abs(y-0.56)-0.134,0.012,aa);
		float sun = cross_star(vec2(q.x,y-0.562),0.143,aa);
		float rim = smoothstep(0.56,0.82,length(n.xy));
		vec3 gold = mix(vec3(0.451,0.217,0.062),vec3(1.,0.771,0.396),0.46+0.35*n.y+0.17*old);
		gold *= 0.67+0.19*old+0.18*grit;
		if (debt) gold = mix(vec3(0.08,0.046,0.098),vec3(0.49,0.397,0.55),0.27+0.5*rim+0.1*n.y);
		surface = gold*(1.-0.945*dark)*(1.-0.73*fissure);
		metal = 0.64;
		rough = 0.29+0.23*old;
		flare += (debt ? vec3(0.71,0.31,1.) : vec3(1.,0.613,0.182))*(0.16*rim+2.71*sight+0.31*(brow+sun)+0.81*exp(-24.*wipe));
		flare += vec3(1.,0.043,0.014)*fissure*(scars ? 0.92 : 0.31)*awake;
	} else {
		// Hammered brass edge and narrow blind tooling on the otherwise black back.
		float plane = smoothstep(0.65,0.92,abs(n.z));
		float border = min(0.623-a.x,0.876-a.y);
		float dogear = abs(0.529-a.x)+abs(0.776-a.y);
		float rule = stroke(border-0.026,0.007,aa)+stroke(border-0.064,0.003,aa);
		float pin = stroke(dogear-0.063,0.009,aa)+cross_star(a-vec2(0.529,0.776),0.046,aa);
		gild = (0.57*rule+pin)*plane + (1.-plane)*0.75;
		surface = vec3(0.016,0.011,0.017)*(0.43+0.76*old+0.28*grit);
		if (n.z>0.5) {
			vec2 ellipse = vec2(p.x,p.y*0.735);
			float r = length(ellipse);
			float theta = atan(ellipse.y,ellipse.x+0.000001);
			float tooth = abs(fract(theta*6.207+0.5)-0.5);
			float outer = stroke(r-0.507,0.006,aa)+stroke(r-0.46,0.004,aa);
			float rays = stroke(tooth*0.12,0.002,aa)*stroke(r-0.446,0.047,aa);
			float knot = stroke(abs(r-0.484)+0.061*tooth-0.018,0.003,aa);
			float star = cross_star(vec2(a.x,a.y)-vec2(0.434,0.638),0.105,aa);
			gild += awake*(0.67*outer+0.66*rays+knot+star);
			vec3 halo = debt ? vec3(0.331,0.12,0.69) : vec3(0.48,0.112,0.021);
			flare += halo*(0.32*exp(-9.*abs(r-0.401))+0.12*rays)*awake;
			if (prize && change>0.) {
				vec2 tex = vec2(p.x,-p.y)/(upgrade ? vec2(0.957,0.688) : vec2(0.831))+0.5;
				vec4 mark = texture(prize_art,clamp(tex,vec2(0.),vec2(1.)));
				float within = cut(max(abs(tex.x-0.5),abs(tex.y-0.5))-0.479,aa)*cut(r-0.433,aa);
				float amount = within*mark.a*change;
				surface = mix(surface,mark.rgb,amount);
				flare += 0.73*mark.rgb*amount;
			}
			if (missing && change>0.) {
				// Empty cowls where the two lost companions should be.
				vec2 c = vec2(a.x-0.182,p.y);
				c.y += p.x>0. ? 0.071 : -0.068;
				float hood = length((c-vec2(0.,0.156))*vec2(1.02,0.75))-0.143;
				float cloak = max(c.y-0.112+0.94*abs(c.x),abs(c.x)-0.171);
				float coat = max(min(hood,cloak),r-0.438);
				float hollow = length((c-vec2(0.,0.13))*vec2(1.,0.67))-0.094;
				float shroud = cut(coat,aa)*(1.-cut(hollow,aa));
				flare += vec3(0.245,0.546,0.762)*change*(0.37*shroud+0.86*stroke(coat,0.01,aa)+0.39*stroke(hollow,0.008,aa));
			}
			if (empty) flare += change*vec3(0.056,0.022,0.007)*exp(-6.*r);
			if (signatures || debt) {
				float script = sin(34.*p.x+2.4*sin(27.*p.x)+tick)*0.05+0.09*p.x;
				float ink = stroke(p.y+0.513-script,0.008,aa)*cut(a.x-0.37,aa);
				flare += vec3(1.,0.071,0.013)*awake*ink;
			}
		}
		gild = clamp(gild,0.,1.);
		surface = mix(surface,vec3(0.8,0.461,0.147)*(0.62+0.29*grit+0.17*old),gild);
		metal += 0.48*gild;
		rough -= 0.31*gild;
	}
	float coal = spent*smoothstep(0.04,0.14,charred)*(1.-smoothstep(0.023,0.176,fire));
	ALBEDO = surface*(1.-coal);
	ROUGHNESS = rough;
	METALLIC = metal;
	EMISSION = (surface*(portrait ? 0.368 : 0.285)+flare)*(1.-coal);
	EMISSION += vec3(1.,0.318,0.055)*exp(-31.*edge);
	EMISSION += hot*spent*(2.91*exp(-63.*fire)+0.48*exp(-13.*fire))*(0.69+grit);
}
