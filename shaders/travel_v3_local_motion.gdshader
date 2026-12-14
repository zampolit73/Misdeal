shader_type canvas_item;
render_mode unshaded;

// Original pilot masks plus location-specific rollout masks. The authored pixels are sampled
// in-place; no TIME, no changes to heroes, terrain silhouettes or heraldry.
uniform int scene_kind = 0;
uniform float chain_load = 0.0;
uniform float elapsed = 0.0;
uniform vec4 local_lights[3];
uniform vec4 local_cloth = vec4(0.0);
varying vec4 canvas_tint;

void vertex() {
	canvas_tint = COLOR;
}

float oval(vec2 p, vec2 center, vec2 radii) {
	float d = length((p-center)/radii);
	return 1.0-smoothstep(0.18, 1.0, d);
}

float pulse(float t, float seed) {
	return sin(t*9.1+seed)*0.46 + sin(t*15.7+seed*2.3)*0.30
		+ sin(t*5.4+seed*3.7)*0.24;
}

vec2 flame(vec2 p, vec2 center, vec2 radii, float seed) {
	float mask = oval(p, center, radii);
	return vec2(sin(elapsed*11.0+seed+p.y*0.075)*1.65, cos(elapsed*9.0+seed)*0.8)*mask;
}

// Sag follows the hanging links between fixed posts. Leave the railing and deck untouched.
float span(vec2 p, vec2 a, vec2 b, float sag) {
	float u = clamp((p.x-a.x)/(b.x-a.x),0.0,1.0);
	float arc = 4.0*u*(1.0-u);
	float y = mix(a.y,b.y,u) + sag*arc;
	return arc*(1.0-smoothstep(9.0,33.0,abs(p.y-y)));
}

// Bridge plate coordinates. Taper each displacement to zero before the trunk,
// adjacent cliff and rail. The same gust reaches successive crowns later.
float crown(vec2 p, vec2 tip, float height, float radius) {
	float down = (p.y - tip.y) / height;
	float lateral = abs(p.x-tip.x);
	float w = radius*(0.5+0.65*clamp(down,0.0,1.0));
	float weight = smoothstep(-0.16,0.0,down)*(1.0-smoothstep(0.08,1.0,down));
	return weight*(1.0-smoothstep(w*0.42,w,lateral));
}

float pine_wind(vec2 p) {
	float tips = 0.0;
	if (p.x>394.0 && p.x<532.0 && p.y>212.0 && p.y<371.0) {
		tips = crown(p,vec2(418.,318.),48.,13.) + crown(p,vec2(434.,295.),52.,13.)
			+ crown(p,vec2(456.,275.),53.,13.) + crown(p,vec2(487.,238.),73.,19.)
			+ crown(p,vec2(513.,221.),52.,14.);
	} else if (p.x>1219.0 && p.y>231.0 && p.y<632.0) {
		tips = crown(p,vec2(1251.,254.),72.,19.)+crown(p,vec2(1266.,494.),98.,21.)
			+crown(p,vec2(1230.,560.),58.,14.);
	}
	if (tips<=0.0) { return 0.0; }
	float t = elapsed-p.x*0.004;
	return tips*(2.7*sin(2.45*t)+1.25*sin(4.6*t+0.6)+0.38*sin(8.2*t));
}

float mist_hash(vec2 p) {
	vec3 k = fract(p.xyx * vec3(0.1031,0.1030,0.0973));
	k += dot(k,k.yzx+33.33);
	return fract((k.x+k.y)*k.z);
}

float mist_noise(vec2 q) {
	vec2 i = floor(q);
	vec2 f = fract(q);
	f = f*f*(3.0-2.0*f);
	return mix(mix(mist_hash(i),mist_hash(i+vec2(1.,0.)),f.x),
		mix(mist_hash(i+vec2(0.,1.)),mist_hash(i+vec2(1.)),f.x),f.y);
}

// Two depths of wind-driven vapour below the parapet. The blue-channel
// difference excludes warm chains, posts, cloth and fire in front of the gap.
float ravine(vec2 p, vec3 paint) {
	float cold = smoothstep(0.025,0.094,paint.b-paint.r);
	// The far crag and fir line are uninterrupted above these foreground props.
	// Keep their neutral rock specks inside the vapour rather than punching holes.
	float crag = smoothstep(367.0,396.0,p.x)*(1.0-smoothstep(747.0,776.0,p.x))
		*(1.0-smoothstep(258.0,278.0,p.y));
	cold = max(cold,crag);
	if (cold==0.0) { return 0.0; }
	float cap = length((p-vec2(580.,280.))/vec2(21.,22.));
	float post = smoothstep(289.,296.,p.y)*(1.0-smoothstep(23.,31.,abs(p.x-580.)));
	float open_air = smoothstep(1.,1.28,cap)*(1.0-post);
	if (open_air==0.0) { return 0.0; }
	float left = oval(p,vec2(478.,303.),vec2(119.,102.));
	float middle = oval(p,vec2(652.,263.),vec2(166.,82.));
	float right = oval(p,vec2(1280.,432.),vec2(72.,215.));
	float near_gap = oval(p,vec2(220.,335.),vec2(88.,81.));
	float above_rail = 1.0-smoothstep(472.,490.,p.y+p.x*0.214);
	float mask = max(max(left,middle)*above_rail,max(right,near_gap));
	if (mask<=0.0) { return 0.0; }
	vec2 flow = vec2(p.x,p.y+0.23*p.x);
	vec2 far_uv = (flow-vec2(29.,1.)*elapsed)/vec2(105.,30.);
	vec2 near_uv = (flow-vec2(68.,-4.)*elapsed)/vec2(73.,15.);
	float roll = mist_noise(far_uv);
	float wisp = mist_noise(near_uv + vec2(0.,roll*1.9));
	float density = smoothstep(0.31,0.81,roll*0.54+wisp*0.46);
	return mask*open_air*cold*(0.04+0.48*density);
}

void fragment() {
	vec2 pixels = vec2(1280.0, 720.0);
	vec2 p = UV*pixels;
	vec2 shift = vec2(0.0);
	float heat = 0.0;
	if (scene_kind == 0) { // Blood Ledger: both candle flames and their pools.
		shift += flame(p, vec2(93.0, 327.0), vec2(10.0, 25.0), 0.8);
		shift += flame(p, vec2(638.0, 303.0), vec2(8.0, 20.0), 2.9);
		heat = oval(p,vec2(100.0,360.0),vec2(125.0,115.0))*pulse(elapsed,0.8)*0.085;
		heat += oval(p,vec2(641.0,345.0),vec2(130.0,100.0))*pulse(elapsed,2.9)*0.085;
	} else if (scene_kind == 1) { // Well: lamp and a faint reflected water shimmer.
		shift += flame(p,vec2(320.0,318.0),vec2(10.0,21.0),1.6);
		float water = oval(p,vec2(489.0,342.0),vec2(122.0,26.0));
		shift.x += sin(p.y*0.33+elapsed*2.8)*0.9*water;
		heat = oval(p,vec2(320.0,343.0),vec2(110.0,100.0))*pulse(elapsed,1.6)*0.07;
	} else if (scene_kind == 2) { // Bridge: pinned cloth interior and braziers, not the planks/poles.
		shift.x -= pine_wind(p);
		shift.y -= chain_load * (span(p,vec2(139.,372.),vec2(327.,385.),41.) +
			span(p,vec2(466.,377.),vec2(563.,325.),10.) * 0.55 +
			span(p,vec2(602.,309.),vec2(709.,300.),19.) * 0.48);
		float cloth = oval(p,vec2(234.0,205.0),vec2(58.0,138.0));
		float hang = smoothstep(76.0,175.0,p.y);
		shift.x += sin(p.y*0.035-elapsed*2.1)*4.2*cloth*hang;
		shift.y += cos(p.x*0.06-elapsed*2.1)*1.7*cloth*hang;
		shift += flame(p,vec2(349.0,322.0),vec2(22.0,48.0),0.2);
		shift += flame(p,vec2(799.0,245.0),vec2(12.0,26.0),2.2);
		heat = oval(p,vec2(349.0,353.0),vec2(105.0,105.0))*pulse(elapsed,0.2)*0.095;
		heat += oval(p,vec2(799.0,270.0),vec2(75.0,70.0))*pulse(elapsed,2.2)*0.075;
		heat += oval(p,vec2(963.0,228.0),vec2(46.0,48.0))*pulse(elapsed,4.9)*0.065;
	} else {
		for (int i = 0; i < 3; i++) {
			vec4 light = local_lights[i];
			if (light.z > 0.0 && light.w > 0.0) {
				float seed = float(i) * 2.7 + 0.6;
				shift += flame(p, light.xy, light.zw, seed) * 0.65;
				heat += oval(p, light.xy+vec2(0.0, 18.0), light.zw*vec2(4.2, 2.7))*pulse(elapsed,seed)*0.065;
			}
		}
		if (local_cloth.z > 0.0 && local_cloth.w > 0.0) {
			float mask = oval(p, local_cloth.xy, local_cloth.zw);
			float hang = smoothstep(local_cloth.y-local_cloth.w, local_cloth.y, p.y);
			shift.x += sin(p.y*0.040-elapsed*1.9)*1.8*mask*hang;
			shift.y += cos(p.x*0.04-elapsed*1.9)*0.6*mask*hang;
		}
	}
	vec4 ink = texture(TEXTURE, clamp(UV+shift/pixels,vec2(0.0),vec2(1.0)));
	ink.rgb *= vec3(1.0+heat,1.0+heat*0.64,1.0+heat*0.30);
	if (scene_kind==2 && p.y>180.0 && p.y<650.0 && (p.x<820.0 || p.x>1200.0)) {
		ink.rgb = mix(ink.rgb,vec3(0.39,0.51,0.635),ravine(p,ink.rgb));
	}
	COLOR = ink*canvas_tint;
}
