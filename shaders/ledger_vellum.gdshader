shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;

uniform bool verso;
uniform bool turning;
uniform float bend;
uniform float appear;
uniform float response;
uniform float writing;
uniform float pulse;
uniform int choice = -1;
uniform bool prize;
uniform bool skill;
uniform sampler2D portrait : source_color, filter_linear_mipmap, repeat_disable;

void vertex(){
	if (turning) {
		// Integrate a curved strip from the sewn edge. The fore edge lags
		// the root as the sheet turns; neither edge scales on the way up.
		float fold = VERTEX.y;
		float sweep = 3.141593 * bend;
		float lag = 0.91*sin(sweep);
		float delta = lag*UV.x;
		float chord = (abs(delta)<0.0001) ? 1.0 : sin(delta*0.5)/(delta*0.5);
		float arc = sweep + lag*(0.47+0.24*(UV.y-0.5));
		float mid = arc-0.5*delta;
		float end_angle = arc-delta;
		vec2 edge = VERTEX.x*chord*vec2(cos(mid),sin(mid));
		VERTEX.xy = edge + VERTEX.y*vec2(-sin(mid),cos(mid));
		VERTEX.y += 2.*fold*bend*bend + 0.047*sin(sweep)*sin(UV.y*5.3)*UV.x;
		NORMAL.xy = mat2(vec2(cos(end_angle),sin(end_angle)),vec2(-sin(end_angle),cos(end_angle)))*NORMAL.xy;
	}
}

float hash2(vec2 q){
	vec3 v = fract(q.xyx * vec3(0.1031,0.1099,0.13787));
	v += dot(v,v.yzx+27.23);
	return fract((v.x+v.y)*v.z);
}
float mottling(vec2 p){
	vec2 k = floor(p);
	vec2 f = fract(p);
	f = f*f*(3.-2.*f);
	return mix(mix(hash2(k),hash2(k+vec2(1,0)),f.x),mix(hash2(k+vec2(0,1)),hash2(k+vec2(1,1)),f.x),f.y);
}
float band(float d,float w,float aa){
	return 1.-smoothstep(w,w+aa,abs(d));
}
float shape(float d,float aa){
	return 1.-smoothstep(-aa,aa,d);
}
float ellipse(vec2 v,vec2 size){
	return (length(v/size)-1.)*min(size.x,size.y);
}
float letters(vec2 p,float aa){
	float y = p.y*17.;
	float row = floor(y);
	float id = hash2(vec2(row,31.));
	float x = (p.x+id)*37.;
	float v = hash2(vec2(floor(x),row));
	float w = fract(y)-0.65+0.034*sin(2.8*x);
	float stem = band(fract(x-0.19*w)-0.47,0.103,aa*17.)*shape(abs(w+0.12)-0.09-0.22*v,aa*5.);
	float trail = band(w+0.09*sin(4.*x),0.033,aa*9.);
	float word = step(0.13,hash2(vec2(floor((x+id)*0.22),row)));
	float end = max(0.124-p.x,p.x-0.773+0.177*id);
	float amount = step(0.806,p.x)*step(p.x,0.883)*step(0.24,id);
	return max(stem,trail)*max(amount,word*shape(end,aa))*step(0.096,p.y)*step(p.y,0.881);
}

void fragment(){
	vec2 st = UV;
	bool reverse_leaf = turning && !FRONT_FACING;
	if(reverse_leaf) st.x = 1.-st.x;
	float aa = clamp(length(fwidth(st))*0.49,0.0012,0.013);
	float grain = hash2(floor(st*vec2(317.,461.)));
	float skin = 0.60*mottling(st*6.)+0.28*mottling(st*22.)+0.12*mottling(st*vec2(72.,125.));
	float fibers = mottling(st*vec2(32.,237.));
	float cut = appear*1.28-1.115+st.y+0.12*(skin-0.5)+0.056*(grain-0.5);
	if(cut<0.) discard;
	float gutter = (verso || reverse_leaf) ? (1.-st.x) : st.x;
	vec2 p = (st-0.5)*vec2(1.,1.30);
	vec2 a = abs(p);
	float edge = min(0.5-a.x,0.65-a.y);
	float wear = smoothstep(0.,0.097,edge+0.026*(skin-0.63));
	float shade = 0.46+0.54*smoothstep(0.,0.15,gutter);
	vec3 ground = mix(vec3(0.323,0.132,0.054),vec3(0.783,0.604,0.352),wear);
	ground *= (0.59+0.56*skin+0.13*grain+0.056*fibers)*shade;
	vec3 black = vec3(0.059,0.024,0.015);
	vec3 red = vec3(0.393,0.012,0.013);
	vec3 gold = vec3(0.91,0.508,0.122)*(0.70+grain*0.3);
	vec3 paint = ground;
	vec3 light = vec3(0.);
	float gilt = 0.;
	float ornament = abs(a.x-0.412)+abs(a.y-0.554);
	float frame = band(edge-0.055,0.003,aa)+band(edge-0.079,0.002,aa);
	float rules = band(st.x-0.783,0.002,aa)+band(st.x-0.111,0.002,aa);
	float baseline = band(fract(st.y*17.)-0.786,0.03,aa*16.);
	float field = shape(0.107-edge,aa);
	paint = mix(paint,red,clamp(frame*0.88+field*(0.51*rules+0.21*baseline),0.,1.));
	paint = mix(paint,black,0.91*letters(st,aa));
	paint = mix(paint,red,shape(ornament-0.061,aa));
	gilt = band(ornament-0.051,0.006,aa)+shape(ornament-0.019,aa);
	// Mended split and uneven awl holes, individually registered on each page.
	float crack = gutter-0.036+0.005*sin(st.y*62.);
	float needle = fract(st.y*13.+0.17)-0.5;
	paint = mix(paint,black,band(crack,0.011,aa)*band(needle,0.085,aa*9.));
	gilt += band(crack,0.032,aa)*band(needle-crack*4.,0.029,aa*9.);

	vec2 q = p+vec2(0.,0.127);
	float r = length(q);
	float theta = atan(q.y,q.x+0.00001);
	float rays = cos(26.*theta);
	if(verso || reverse_leaf) {
		// The unnamed scribe: bone, toothed nimbus and a narrow black cowl.
		float arch = min(r-0.339,max(abs(q.x)-0.339,max(-q.y,q.y-0.361)));
		float line = min(r-0.292,max(abs(q.x)-0.292,max(-q.y,q.y-0.327)));
		paint = mix(paint,red*0.58,shape(arch,aa));
		paint = mix(paint,mix(black,vec3(0.126,0.055,0.026),skin),shape(line,aa));
		gilt += band(arch+0.019,0.006,aa)+band(r-0.312+0.012*rays,0.006,aa);
		gilt += band(r-0.257,0.006,aa)+band(r-0.247,0.034,aa)*step(0.28,rays);
		vec2 b = vec2(abs(q.x),q.y);
		float cranium = ellipse(q+vec2(0.,0.048),vec2(0.188,0.169));
		float cheek = ellipse(b-vec2(0.105,0.057),vec2(0.068,0.057));
		float jaw = max(abs(b.y-0.119)-0.081,b.x-0.162+0.323*b.y);
		float skull = min(cranium,min(cheek,jaw));
		float eye = ellipse(b-vec2(0.084,0.016+0.26*(0.07-b.x)),vec2(0.063,0.046));
		float nose = max(abs(b.y-0.084)-0.045,b.x-0.38*b.y);
		float mouth = band(b.y-0.151+b.x*0.087,0.006,aa);
		mouth += band(fract(b.x*31.)-0.52,0.084,aa*16.)*band(b.y-0.14,0.029,aa);
		float scratches = band(fract((q.x+q.y)*62.)-0.5,0.08,aa*12.);
		vec3 bone = vec3(1.,0.796,0.491)*(0.67+0.27*grain+0.13*skin);
		bone *= 0.61+0.39*smoothstep(0.,0.073,-skull)-0.28*scratches*smoothstep(0.057,0.16,b.x);
		bone *= 1.-0.963*clamp(shape(min(eye,nose),aa)+mouth,0.,1.);
		paint = mix(paint,bone,shape(skull,aa));
		if(choice==1) light += vec3(2.3,0.057,0.018)*shape(eye+0.026,aa)*pulse;
		float thorn = abs(q.x)+0.067*abs(sin(13.*q.y));
		paint = mix(paint,red,band(thorn-0.28,0.016,aa)*smoothstep(0.105,0.24,q.y));
	} else if(!turning) {
		// The account is sealed until the controller receives the actual item.
		float hidden = choice==2 ? 1.-response : response;
		paint = mix(paint,red,shape(r-0.301,aa));
		paint = mix(paint,black,shape(r-0.276,aa));
		gilt += band(r-0.318,0.006,aa)+band(r-0.268,0.008,aa);
		gilt += band(r-0.29,0.017,aa)*step(0.0,rays);
		float wax = r-0.197+0.011*sin(theta*9.)+0.017*sin(theta*4.);
		paint = mix(paint,red*(0.62+0.53*skin+0.23*grain),shape(wax,aa));
		paint = mix(paint,red*0.4,band(wax+0.021,0.012,aa));
		float letters_x = band(abs(q.x+0.081)-0.59*abs(q.y),0.009,aa);
		float numeral = max(letters_x,band(abs(q.x-0.081)-0.05,0.009,aa)+band(q.x-0.081,0.009,aa));
		gilt += (numeral*band(q.y,0.073,aa)+band(r-0.228,0.007,aa))*(1.-hidden);
		if (prize && hidden>0.0) {
			vec2 tex = q/(skill ? vec2(0.681,0.505) : vec2(0.522))+0.5;
			vec4 source = texture(portrait,clamp(tex,vec2(0.),vec2(1.)));
			float wipe = hidden*0.79-0.39-q.y+0.12*(skin-0.5);
			float show = shape(r-0.255,aa)*shape(-wipe,aa);
			paint = mix(paint,mix(black,source.rgb,source.a),show);
			light += (source.rgb*source.a*0.73+gold*exp(-27.*abs(wipe)))*show;
		}
		if(choice==1 && writing>0.0){
			// Capillary branches climb from the signature back to the wax.
			float y = 0.343-p.y;
			float x = abs(q.x)+0.091*(skin-0.5)-0.095-0.246*y;
			float vein = band(x+0.027*sin(52.*y),0.01,aa);
			vein += band(x-0.116*y+0.035*sin(36.*y),0.004,aa);
			vein *= smoothstep(0.,0.07,y)*shape(y-writing*0.66,0.042)*shape(0.274-r,aa);
			paint = mix(paint,red,clamp(vein,0.,1.));
			light += vec3(0.51,0.009,0.006)*vein*pulse;
		}
		light += (choice==1 ? vec3(0.86,0.039,0.006) : vec3(0.71,0.298,0.026))*pulse*band(r-0.301,0.035,aa);
	}
	gilt = clamp(gilt,0.,1.);
	paint = mix(paint,gold,gilt);
	ALBEDO = paint;
	METALLIC = 0.56*gilt;
	ROUGHNESS = 0.89-0.53*gilt;
	EMISSION = paint*0.38 + light + vec3(0.96,0.37,0.06)*exp(-42.*cut);
}
