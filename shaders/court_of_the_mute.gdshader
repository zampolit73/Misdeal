shader_type canvas_item;

// D271 painted hall, authored coordinates. All movement uses the pausable battle clock.
uniform sampler2D source_plate : filter_linear, repeat_disable;
uniform sampler2D region_mask : filter_linear, repeat_disable;
uniform float elapsed = 0.0;
uniform float reaction_strength = 0.0;
// Warning progress, seconds since judgement, release fraction. Zero without a live mark.
uniform vec3 scales = vec3(0.0);
const vec2 PLATE = vec2(1280.0, 720.0);

float falloff(vec2 q) {
	return 1.0 - smoothstep(0.0, 1.0, dot(q,q));
}

// Wind travels down each pennant from the fixed suspension points.
vec2 fold(vec2 q, float t, float breath) {
	float edge = 1.0 - smoothstep(0.79, 1.0, abs(q.x));
	float weight = smoothstep(0.03, 0.9, q.y) * (1.0 - smoothstep(0.92, 1.06, q.y));
	float wave = sin(t - 5.3*q.y + 0.55*q.x) + 0.31*sin(2.0*t - 9.0*q.y - q.x);
	float lift = sin(2.0*t - 6.0*q.y + 4.2*q.x);
	return vec2(6.3*wave + 3.8*breath, 1.8*lift + 2.1*abs(wave)) * edge * weight;
}

float stroke(vec2 q, vec2 a, vec2 b) {
	vec2 v = b-a;
	return length(q-a-v*clamp(dot(q-a,v)/dot(v,v),0.0,1.0));
}

// Gilt thread sewn into the throne velvet. A pivoted beam, two free-hanging
// chains and shallow dishes echo the heraldry above the statues.
vec3 inlay(vec2 q, float reveal, float drop_time) {
	float drop = 1.0-exp(-7.8*drop_time)*(cos(15.0*drop_time)+0.52*sin(15.0*drop_time));
	float lean = 0.292*drop + 0.062*sin(8.0*reveal)*(1.0-smoothstep(0.65,1.0,reveal));
	float swing = 1.6*sin(19.0*drop_time)*exp(-4.0*drop_time);
	vec2 tip = vec2(cos(lean),sin(lean))*21.0;
	float side = q.x < 0.0 ? -1.0 : 1.0;
	vec2 hook = tip * side;
	vec2 f = vec2(abs(q.x),q.y);
	float spine = stroke(f,vec2(0.0,-31.0),vec2(0.0,46.0));
	float finial = min(stroke(f,vec2(0.0,-29.0),vec2(3.1,-23.0)),stroke(f,vec2(3.1,-23.0),vec2(0.0,-17.0)));
	float wire = min(stroke(q,vec2(0.0,-20.0),hook),stroke(q,hook,vec2(0.0,33.0)));
	float rim = min(stroke(q,-tip,tip),abs(length(q)-3.8));
	rim = min(rim,abs(length(q-hook)-1.6));
	float d = min(min(spine-0.55,finial-0.42),min(wire-0.15,rim-0.76));
	vec2 pan = q-hook-vec2(swing,23.0);
	float chains = min(stroke(pan,vec2(-swing,-23.0),vec2(-8.8,0.0)),stroke(pan,vec2(-swing,-23.0),vec2(8.8,0.0)));
	d = min(d,min(chains-0.25,stroke(pan,vec2(-9.0,0.0),vec2(9.0,0.0))-0.87));
	float dish = max(length(pan*vec2(0.51,1.0))-4.5,-pan.y);
	d = min(d,dish);
	float front = -37.0+93.0*smoothstep(0.04,0.87,reveal);
	float light = (1.0-smoothstep(front-7.0,front+3.0,q.y))*(1.0-scales.z);
	float glint = 0.28*falloff(vec2(0.0,(q.y-front+5.0)/10.0)) + 0.32*exp(-3.8*drop_time)*drop;
	vec3 metal = mix(vec3(0.80,0.50,0.18),vec3(0.60,0.26,0.06),smoothstep(0.9,4.7,pan.y)*step(dish,0.5));
	return 0.85*light*((metal+glint)*(1.0-smoothstep(-0.44,0.74,d)) + vec3(0.27,0.095,0.017)*exp(-0.48*abs(d)));
}

vec3 fire(vec2 p, vec2 hearth, float t, float rush, vec3 rgb) {
	vec2 q = p - hearth;
	float glow = falloff(q/vec2(83.0,85.0));
	if (glow > 0.0) {
		float h = -q.y;
		float wave = sin(5.0*t + 0.15*h) + 0.45*sin(9.0*t - 0.24*h);
		float flicker = 0.11*sin(6.0*t) + 0.072*sin(11.0*t+1.0);
		float tip = smoothstep(1.0,39.0,h) * falloff(q/vec2(31.0,77.0));
		vec2 drift = vec2(3.9*wave, 7.2*sin(6.0*t+q.x*0.16) + rush*9.0);
		vec3 sample_rgb = texture(source_plate,(p+tip*drift)/PLATE).rgb;
		float flame = smoothstep(0.07,0.43,max(rgb.r-rgb.b,sample_rgb.r-sample_rgb.b));
		rgb = mix(rgb,sample_rgb,flame*smoothstep(0.0,0.09,tip));
		rgb += glow*(rgb+vec3(0.39,0.12,0.035))*(flicker+0.19*rush)*vec3(1.0,0.67,0.33);
		for (int i=0;i<4;i++) {
			float n = float(i);
			float life = fract(0.43*t+0.284*n);
			vec2 ember = vec2(11.0*sin(3.2*n+life*5.6)+14.0*(n-1.5)*life, -9.0-life*67.0);
			rgb += vec3(0.96,0.55,0.17)*falloff((q-ember)/vec2(1.12,2.25))*sin(life*3.14159);
		}
	}
	return rgb;
}

void fragment() {
	vec2 p = UV*PLATE;
	vec3 rgb = texture(source_plate,UV).rgb;
	// Keep the entire combat strip and the lowest steps untouched.
	if (p.y < 520.0) {
		vec4 mask = texture(region_mask,UV);
		float t = elapsed;
		float ready = scales.x * (1.0-scales.z);
		float strike = smoothstep(0.0,0.11,scales.y)*(1.0-smoothstep(0.11,0.68,scales.y));
		float breath = 0.16 + 0.84*sin(1.5*t)*sin(1.5*t) + strike;
		if (p.y < 365.0) {
			float side = p.x<610.0 ? 1.0 : -1.0;
			vec2 q = vec2(p.x-(side>0.0 ? 413.0 : 827.0),p.y);
			if (abs(q.x)<60.0) {
				vec2 wave = fold(q/vec2(60.0,348.0),2.19*t+side,side*breath);
				vec3 cloth = texture(source_plate,(p+wave)/PLATE).rgb;
				float textile = smoothstep(0.017,0.115,max(cloth.r-cloth.b,rgb.r-rgb.b));
				rgb = mix(rgb,cloth,textile);
				float sheen = smoothstep(0.011,0.136,rgb.g-rgb.b);
				rgb *= 1.0+textile*(0.095*wave.y+ready*(0.18+1.1*sheen));
			}
			// The iron pans move from the judges' hands, not across the plinths.
			vec2 chain = p-vec2(side>0.0 ? 346.0 : 876.0,158.0);
			if (chain.y>0.0 && chain.y<147.0 && abs(chain.x)<26.0) {
				float phi = 0.034*sin(3.12*t+side)+0.021*side*strike;
				float edge = (1.0-smoothstep(20.0,26.0,abs(chain.x)))*(1.0-smoothstep(128.0,146.0,chain.y));
				rgb = texture(source_plate,(p+vec2(chain.y,-chain.x)*phi*edge)/PLATE).rgb;
			}
			if (mask.g>0.0 || mask.a>0.0) {
				float pane = p.x + 0.68*p.y + 8.0*sin(0.58*t);
				float ray = 0.42+0.31*sin(0.079*pane)+0.19*sin(0.15*pane+0.44*t);
				float cloud = 0.5+0.5*sin(p.x*0.021+p.y*0.017-0.94*t);
				rgb += mask.g * vec3(0.09,0.13,0.18)*(ray*(0.6+cloud)-0.33+0.34*ready);
				rgb *= 1.0-mask.g*0.23*reaction_strength*falloff((p-vec2(635.0,100.0))/vec2(115.0,130.0));
				vec2 dust = p+vec2(t*4.9+sin(p.y*0.049-1.15*t)*3.0,-t*10.0);
				vec2 cell = floor(dust/38.0);
				float grain = fract(52.982*fract(dot(cell,vec2(0.06711,0.0058388))));
				vec2 mote = mod(dust,38.0)-vec2(6.0+26.0*grain,6.0+26.0*fract(17.6*grain));
				rgb += mask.a*vec3(0.51,0.46,0.32)*falloff(mote/1.45)*pow(abs(sin(1.28*t+18.0*grain)),4.0);
			}
		}
		if (p.y>222.0) {
			bool left_half = p.x<608.0;
			float local_time = t+(left_half ? 0.0 : 1.23);
			float front = smoothstep(0.0,0.29,ready)*(1.0-smoothstep(0.29,0.79,ready));
			rgb = fire(p,vec2(left_half ? 393.0 : 812.0,437.0),local_time,front+0.36*strike,rgb);
			rgb = fire(p,vec2(left_half ? 460.0 : 754.0,319.0),local_time+0.7,0.64*ready+0.81*strike,rgb);
			// Candlelight travels up both arms of the dais towards the empty seat.
			float span = abs(p.x-608.0);
			float aisle = falloff(vec2((span-147.0)/106.0,(p.y-460.0)/28.0));
			aisle += falloff(vec2((span-89.0)/45.0,(p.y-343.0)/32.0));
			float procession = falloff(vec2((span-240.0+ready*176.0)/47.0,0.0));
			rgb += vec3(0.36,0.18,0.045)*aisle*(0.10*sin(t*6.9+0.137*p.x)+ready*procession);
			vec2 velvet = p-vec2(608.0,303.0);
			if (abs(velvet.x)<79.0 && abs(velvet.y)<80.0 && ready>0.0) {
				rgb += vec3(0.25,0.056,0.007)*falloff(velvet/vec2(78.0,80.0))*(0.42*ready+strike);
				if (abs(velvet.x)<36.0 && abs(velvet.y)<53.0) {
					rgb += inlay(velvet,scales.x,scales.y);
				}
			}
		}
	}
	COLOR = vec4(rgb,1.0);
}
