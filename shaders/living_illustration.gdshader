shader_type canvas_item;
render_mode unshaded;

// Landmarks are given in the 448 x 274 prints D333 / D343 / D340.
// No screen coordinates or global time: focus changes strength, never phase.
uniform int subject = 0;
uniform float elapsed = 0.0;
uniform float attention : hint_range(0., 1.) = 0.0;
uniform vec2 tilt = vec2(0.);
const vec2 SIZE = vec2(448., 274.);

float patch(vec2 p, vec2 center, vec2 radii) {
	vec2 d = (p - center) / radii;
	return 1. - smoothstep(0.04, 1., dot(d,d));
}

float field(vec2 q) {
	vec2 i = floor(q);
	vec2 f = fract(q);
	f = f*f*(3.-2.*f);
	vec4 v = dot(i,vec2(1.,57.)) + vec4(0.,1.,57.,58.);
	v = fract(sin(v) * 43758.5453);
	return mix(mix(v.x,v.y,f.x),mix(v.z,v.w,f.x),f.y);
}

float smoke(vec2 p) {
	return field(p) * .62 + field(p*2.21 + 13.1) * .26 + field(p*4.43 - 8.3) * .12;
}

float fire(float t) {
	return .54+.19*sin(7.9*t+sin(4.1*t))+.15*sin(11.3*t)+.11*sin(17.8*t);
}

vec3 lantern(vec2 d, float strength) {
	float r2 = dot(d,d);
	return strength * (vec3(1.,.45,.115) * exp(-r2*.0021) + vec3(1.,.87,.47)*exp(-r2*.036));
}

vec3 patrol(sampler2D source, vec2 p, float t, float power) {
	// A wave travels away from the stitched edge. Free pennant tips lag
	// behind the broad panel. The pole, watchman and timber stay still.
	float edge = p.x - (248. - .21*p.y);
	float flag = smoothstep(-1.,12.,edge) * (1.-smoothstep(44.,62.,edge-.08*p.y));
	flag *= 1.-smoothstep(105.,153.,p.y);
	flag *= smoothstep(0.,13.,p.y-.41*edge+3.);
	float loose = smoothstep(2.,66.,p.y);
	float wind = .79+.21*sin(t*1.65+.8);
	float a = t*4.6-.069*p.y-.063*edge+sin(t*1.12);
	float wave = sin(a)+.31*sin(1.8*a+.14*edge);
	vec2 cloth = vec2((1.8+6.4*loose)*wave, (1.2+1.7*loose)*cos(a+.3));
	float ridge = smoothstep(239.,304.,p.x)*(1.-smoothstep(166.,215.,p.y));
	vec2 sample_at = p + cloth * flag * power * wind + tilt*vec2(13.,6.)*ridge;
	vec3 ink = texture(source, sample_at/SIZE).rgb;
	ink *= 1. + flag*power*(.32*cos(a)+.14*sin(a*2.+.4));
	float haze = smoothstep(206.,262.,p.x) * patch(p,vec2(351.,166.),vec2(155.,67.));
	float cloud = smoke(vec2(p.x*.019-t*.30,p.y*.081+sin(t*.71)*.26));
	ink = mix(ink,vec3(.55,.72,.83),haze * smoothstep(.32,.81,cloud)*(.13+.34*power));
	float moon = patch(p,vec2(347.,51.),vec2(74.,51.));
	ink += vec3(.16,.25,.32)*moon*(smoke(vec2(.022*p.x+.31*t,.105*p.y))-.53)*power;
	float flare = fire(t);
	ink += lantern(p-vec2(177.,221.-flare*2.),(flare*1.27-.14)*power);
	ink += lantern(p-vec2(345.,241.),.49*power*fire(t+3.));
	ink += lantern(p-vec2(375.,111.),.31*power*fire(.74*t));
	// Short arcs of sparks between the roof and the light.
	for (int i=0; i<4; i++) {
		float n = float(i);
		float u = fract(t*(.68+n*.047)+.29*n);
		vec2 v = vec2(177.+5.*sin(4.*u+3.4*n)+u*12.,213.-u*(23.+4.*n));
		ink += vec3(1.,.58,.17) * patch(p,v,vec2(1.65,2.45)) * sin(3.14159*u)*power;
	}
	return ink;
}

// Reverse two small joint rotations. The proximal segment carries the tip,
// then the outer knuckle bends, so that no light leaks across the palm.
vec2 flex(vec2 p, vec2 joint, vec2 tip, float amount, float width) {
	vec2 bone = tip - joint;
	float s = clamp(dot(p-joint,bone)/dot(bone,bone),0.,1.);
	float d = distance(p,joint+bone*s);
	float w = 1. - smoothstep(width*.34,width,d);
	vec2 r = p-joint;
	float angle = amount*w*smoothstep(0.,.48,s);
	return vec2(-r.y,r.x)*sin(angle)+r*(cos(angle)-1.);
}

vec3 glint(vec2 d, float phase) {
	float f = 1. - smoothstep(.01,.094,abs(fract(phase)-.5));
	vec2 q = mat2(vec2(.949,.316),vec2(-.316,.949))*d;
	float shine = exp(-.16*dot(d,d));
	shine += .79*exp(-dot(q*q,vec2(.019,.68)))+.39*exp(-dot(q*q,vec2(1.1,.053)));
	return vec3(1.,.87,.52)*f*(shine+.23*exp(-.011*dot(d,d)));
}

// Shorten the distal phalanx into the palm. Separate delays carry the
// gesture from the middle finger across the last two knuckles.
vec2 curl(vec2 p, vec2 joint, vec2 tip, float bend, float width) {
	vec2 shaft = tip - joint;
	float u = clamp(dot(p - joint, shaft) / dot(shaft, shaft), 0., 1.);
	float influence = 1. - smoothstep(width * .51, width, distance(p, joint + shaft * u));
	return shaft * (.172 * bend * u * u * influence) + flex(p, joint, tip, -.091 * bend, width);
}

// A struck coin rolls across the sloping cache, bounces once on its rim,
// then drops out of frame. Its face, knurled edge and shadow share one arc.
vec3 sovereign(vec3 ink, vec2 p, float time, float force) {
	float u = clamp((time - .88) / 1.32, 0., 1.);
	if (u > 0. && u < 1. && p.y > 166.) {
		float x = 183. + 136. * (1.32 * u - .32 * u * u);
		float ground = 213. + 57. * u + 33. * u * u;
		float flight = min(1., u / .48);
		float bounce = clamp((u - .48) / .34, 0., 1.);
		float h = 4. * (22. * flight * (1.-flight) + 8. * bounce * (1.-bounce));
		float alpha = smoothstep(0., .085, u) * (.75 + .25 * force);
		ink *= 1. - alpha * (.79 - .019*h) * patch(p, vec2(x+3.,ground), vec2(21.+h*.2,6.));
		vec2 d = p - vec2(x, ground - h - 11.);
		float angle = u * 12. + 1.5;
		float face = .21 + .6 * abs(cos(1.5*angle));
		vec2 local = vec2(d.x - .24 * d.y * cos(angle), d.y);
		vec2 unit = local / vec2(12. * face, 12.);
		float r = length(unit);
		float rim = length(vec2(max(0., abs(local.x) - 2.6), d.y*face)) / (12.*face);
		float theta = atan(unit.y, unit.x+.0001) - angle;
		float design = abs(r - (.49+.11*cos(theta*6.)));
		float metal = .17 + .27 * smoothstep(.08,.95,unit.y+.45*unit.x+.36);
		metal += .47 * (1.-smoothstep(.02,.105,design)) + .56 * smoothstep(.69,.87,r);
		metal += .7 * exp(-25.*abs(dot(unit,vec2(.6,.8))-.84*cos(angle*1.7)));
		metal *= 1. - .61*smoothstep(.88,1.,r);
		metal += .18 * cos(21.*theta)*smoothstep(.85,1.,r);
		vec3 gold = vec3(1.,.57,.17)*max(.09,metal) + vec3(.3,.49,.59)*max(0.,metal-.83);
		ink = mix(ink,gold,alpha*(1.-smoothstep(.95,1.045,rim)));
		ink += alpha*glint(d-vec2(-3.,-8.),u*2.+.06);
	}
	return ink;
}

// Tapered knuckles separate the moving digits from the static coins. Sample
// a dark section of the lower pile only where the old silhouette is exposed.
float segment(vec2 p, vec2 a, vec2 b, float r0, float r1) {
	vec2 ab = b-a;
	float h = clamp(dot(p-a,ab)/dot(ab,ab),0.,1.);
	return length(p-mix(a,b,h))-mix(r0,r1,h);
}

float digits(vec2 p) {
	float a = min(segment(p,vec2(155.,110.),vec2(146.,135.),11.,10.),
		segment(p,vec2(146.,135.),vec2(136.,168.),10.,5.));
	float b = min(segment(p,vec2(189.,113.),vec2(188.,151.),12.,11.),
		min(segment(p,vec2(188.,151.),vec2(181.,174.),11.,10.),
		segment(p,vec2(181.,174.),vec2(170.,193.),10.,5.)));
	float c = min(segment(p,vec2(213.,120.),vec2(231.,149.),11.,10.),
		min(segment(p,vec2(231.,149.),vec2(226.,177.),10.,9.),
		segment(p,vec2(226.,177.),vec2(211.,203.),9.,5.)));
	float d = segment(p,vec2(234.,139.),vec2(253.,166.),8.,7.);
	return 1. - smoothstep(-1.2,2.7,min(min(a,b),min(c,d)));
}

vec3 purse(sampler2D source, vec2 p, float t, float power) {
	float clock = mod(t,3.97);
	float windup = smoothstep(.08,.45,clock)*(1.-smoothstep(.45,.76,clock));
	float grip = smoothstep(.42,.86,clock)*(1.-smoothstep(1.22,1.94,clock));
	float echo = smoothstep(.61,1.03,clock)*(1.-smoothstep(1.31,2.12,clock));
	float curl_a = (grip - .28*windup) * power;
	float curl_b = (echo - .19*windup) * power;
	vec2 q = p;
	// Pull through the wrist first. The bracelet and central pile stay put.
	q += vec2(4.6,3.2)*patch(p,vec2(187.,127.),vec2(99.,78.))*curl_a;
	q += curl(q,vec2(154.,102.),vec2(136.,167.),curl_a,21.);
	q += curl(q,vec2(193.,122.),vec2(170.,193.),curl_a,27.);
	q += flex(q,vec2(184.,161.),vec2(168.,193.),-.115*curl_b,22.);
	q += curl(q,vec2(233.,148.),vec2(211.,208.),curl_b,24.);
	q += flex(q,vec2(242.,143.),vec2(267.,180.),.091*curl_b,15.);

	float pool = smoothstep(259.,351.,p.x)*smoothstep(160.,195.,p.y)*(1.-smoothstep(222.,257.,p.y));
	q.x += pool*power*(sin(p.y*.79+3.9*t)+.42*sin(p.y*1.9+t))*2.8;
	q += tilt*vec2(12.,6.)*(1.-smoothstep(60.,135.,p.y))*smoothstep(190.,325.,p.x);
	vec3 ink = texture(source,q/SIZE).rgb;
	if (p.x > 96. && p.x < 290. && p.y > 103. && p.y < 240.) {
		float split = smoothstep(104.,136.,p.y);
		vec3 ground = texture(source,p/SIZE).rgb;
		vec3 under = .37*texture(source,(vec2(107.,202.)+mod(p-vec2(124.,99.),vec2(129.,42.)))/SIZE).rgb;
		float reveal = smoothstep(.5,5.,distance(p,q));
		ground = mix(ground,under,digits(p)*reveal);
		ink = mix(ink,mix(ground,ink,digits(q)),split);
	}
	ink += vec3(.32,.126,.03)*pool*(.46+.53*sin(p.y*1.6+t*3.7+sin(p.x*.069)))*power;
	float coins = patch(p,vec2(165.,216.),vec2(171.,84.));
	float ray = 1.-smoothstep(0.,38.,abs(p.x-.45*(p.y-210.)-mix(25.,310.,fract(t*.255))));
	ink *= 1.+power*coins*(.67*ray*smoothstep(.25,.79,ink.r)-.43*grip*patch(p,vec2(179.,188.),vec2(74.,31.)));
	ink += vec3(1.,.54,.19)*curl_a*patch(q,vec2(190.,149.),vec2(94.,53.))*smoothstep(.24,.83,ink.r)*.39;
	float cycle = t*.255;
	ink += power*(glint(p-vec2(111.,158.),cycle+.116)+glint(p-vec2(130.,211.),cycle+.144)
		+glint(p-vec2(186.,235.),cycle-.034)+glint(p-vec2(247.,215.),cycle-.269)
		+glint(p-vec2(271.,252.),cycle-.34)+glint(p-vec2(310.,231.),cycle-.472));
	return sovereign(ink,p,clock,power);
}

vec3 well(sampler2D source, vec2 p, float t, float power) {
	// The ellipse follows the inner stone lip. Surface waves start at
	// one drip, reflect the lamp and then break the existing portrait.
	float pool = 1.-smoothstep(.86,1.,length((p-vec2(234.,151.))/vec2(115.,45.)));
	vec2 from_drop = (p-vec2(212.,161.))*vec2(1.,2.52);
	float r = length(from_drop);
	float phase = fract(t*.266+.28);
	float age = max(phase-.14,0.);
	float radius = 163.*age + 7.*(1.-exp(-18.*age));
	float capillary = field(p*vec2(.065,.21)+vec2(.4*t,.25*t))-.5;
	float front = r-radius + 2.9*capillary + 1.2*sin(p.x*.12+p.y*.23+t);
	float ring = smoothstep(.0,.028,age)*(1.-smoothstep(.31,.79,phase))*exp(-.0038*front*front);
	float w = sin(front*.48);
	vec2 uv = p;
	uv += pool*power*(vec2(2.3*w,1.65*cos(front*.48))*ring+vec2(.97*sin(p.y*.57+t*2.8),.48*cos(.18*p.x+2.*t)));
	uv += pool*tilt*vec2(18.,7.);
	vec3 ink = texture(source,uv/SIZE).rgb;
	float ghost = patch(p,vec2(237.,153.),vec2(44.,40.));
	float reveal = smoothstep(.06,.91,.5+.5*cos(6.2831853*(phase-.84)));
	ink += pool*ghost*power*reveal*(ink*vec3(1.9,2.45,2.55)+vec3(.018,.055,.066));
	float crest = pow(max(0.,cos(front*.48)),3.);
	float shards = smoothstep(-.24,.3,capillary+.24*field(p*vec2(.22,.4)));
	ink += pool*ring*power*vec3(.52,.68,.68)*crest*(.17+.83*shards);
	ink += pool*vec3(.04,.14,.155)*power*pow(.5+.5*sin(.96*p.y+3.2*t+sin(.15*p.x)),9.)*field(p*.21);
	float fall = clamp(phase/.14,0.,1.);
	ink += vec3(.57,.85,.89)*power*patch(p,vec2(212.,112.+fall*fall*49.),vec2(1.8,3.3)) * sin(3.14159*fall);
	float mist = patch(p,vec2(236.,87.),vec2(186.,43.));
	ink += vec3(.13,.21,.23)*mist*power*smoothstep(.32,.8,smoke(vec2(p.x*.022-.32*t,p.y*.11+.21*sin(t))));
	ink += lantern(p-vec2(104.,68.),(.98*fire(t+.9)-.2)*power);
	ink += vec3(.3,.145,.031)*patch(p,vec2(104.,99.),vec2(8.,20.))*power*fire(t+.9);
	return ink;
}

void fragment() {
	vec2 p = UV*SIZE;
	float power = mix(.42,1.,attention);
	vec3 ink;
	if (subject == 0) {
		ink = patrol(TEXTURE,p,elapsed,power);
	} else if (subject == 1) {
		ink = purse(TEXTURE,p,elapsed,power);
	} else {
		ink = well(TEXTURE,p,elapsed,power);
	}
	COLOR = vec4(ink,1.);
}
