shader_type canvas_item;

// Local coordinates of the existing 1280x720 Laboratory plate. All motion
// uses the pausable arena clock. x = cast progress, y = cast pool age or -1.
uniform sampler2D source_plate : filter_linear, repeat_disable;
uniform float elapsed = 0.0;
uniform vec2 reaction = vec2(0.0, -1.0);

const vec2 SIZE = vec2(1280.0, 720.0);
const vec3 VENOM = vec3(0.66, 0.86, 0.125);
const vec3 FIRE = vec3(1.0, 0.46, 0.085);

float hash_cell(vec2 cell) {
	vec3 a = fract(cell.xyx * vec3(0.1031, 0.1030, 0.0973));
	a += dot(a, a.yzx + 33.33);
	return fract((a.x + a.y) * a.z);
}

float noise_field(vec2 pos) {
	vec2 i = floor(pos);
	vec2 f = smoothstep(vec2(0.0), vec2(1.0), fract(pos));
	return mix(mix(hash_cell(i), hash_cell(i+vec2(1,0)), f.x),
		mix(hash_cell(i+vec2(0,1)), hash_cell(i+vec2(1,1)), f.x), f.y);
}

float wash(vec2 d) {
	float falloff = max(0.0, 1.0 - dot(d,d));
	return falloff * falloff;
}

// Advect fine curls through a wider, slower plume. The valve jet loses
// horizontal speed and lifts as it leaves the brass elbow.
float steam(vec2 pos, float t, float spread) {
	float h = pos.y;
	if (h < 0.0 || h > 1.0) { return 0.0; }
	float width = 0.035 + spread * h;
	float wind = sin(h*9.0-t*3.6)*0.105 + cos(h*15.0-t*2.1)*0.072;
	vec2 uv = vec2(pos.x - wind*h, h - t);
	float cloud = noise_field(uv*4.1);
	float edge = pos.x - h * (wind + 0.52 * (cloud-0.5));
	float body = 1.0 - smoothstep(width*0.12, width, abs(edge));
	float curl = noise_field(uv*vec2(13.0, 8.0) + cloud*2.3);
	float veil = smoothstep(0.14, 0.85, cloud*0.6 + curl*0.4 + 0.13);
	return body * veil * (1.0-smoothstep(0.38,1.0,h));
}

// Unequal strings of rising bubbles with dark lower lips and a bright rim.
float bubbles(vec2 p, float t, float spacing) {
	vec2 grid = p/spacing;
	float lane = floor(grid.x);
	float speed = 1.7 + hash_cell(vec2(lane,0.4))*2.0;
	grid.y += t*speed + lane*3.47;
	vec2 cell = floor(grid);
	float seed = hash_cell(cell);
	vec2 center = vec2(0.5 + 0.17*sin(5.0*t+31.0*seed), 0.30+0.4*seed);
	vec2 q = (fract(grid)-center) * spacing;
	float r = spacing*(0.08 + 0.19*seed);
	float rim = 1.0 - smoothstep(0.2, 1.0, abs(length(q)-r));
	return smoothstep(0.25, 0.65, seed) * (rim*(0.18-0.31*q.y/r) + 0.48*wash((q+0.52*r)/1.2));
}

vec3 vessel(vec3 paint, vec2 p, float t, float pressure, float drop) {
	// Preserve the brass stays, glass highlight and foot of the tank.
	float glass = smoothstep(1010.0,1017.0,p.x) * (1.0-smoothstep(1103.0,1111.0,p.x));
	glass *= smoothstep(143.0,158.0,p.y) * (1.0-smoothstep(235.0,246.0,p.y));
	glass *= smoothstep(2.0,4.0,abs(p.x-1092.0)) * smoothstep(0.9,2.7,abs(p.x-1039.4));
	glass *= smoothstep(0.7,2.0,abs(p.x-1021.4));
	float roll = sin(p.x*0.114-t*4.7) + 0.62*sin(p.x*0.19+t*6.8);
	float churn = noise_field(vec2(p.x*0.148, t*6.4));
	float level = 199.7 - pressure*21.0 + drop*9.0 + roll*(1.5+pressure*1.5)
		+ (churn-0.5)*(2.0+pressure*6.0);
	float depth = p.y - level;
	float dy = 199.7 - level;
	// Anchor both ends of the painted liquid column as pressure rises.
	float blend = clamp(min((p.y-141.0)/(level-141.0), (246.0-p.y)/(246.0-level)),0.0,1.0);
	vec3 ink = texture(source_plate, (p+vec2(0.0, dy*blend))/SIZE).rgb;
	float heat = 0.84 + 0.13*sin(3.0*t+roll) + 0.87*pressure - 0.56*drop;
	float body = smoothstep(-1.0,2.0,depth);
	float eddy = noise_field(vec2(p.x*0.054, p.y*0.038+t*1.5));
	ink += VENOM * heat * (body*(0.045+0.22*eddy) + 0.13*exp(-abs(depth)*0.081));
	float beads = bubbles(p,t,12.0) + (0.28 + pressure)*bubbles(p+27.0,t*1.6,7.0);
	float foam = (1.0-smoothstep(0.4,2.6,abs(depth))) * (0.38 + 0.53*churn);
	ink += vec3(0.81,0.96,0.39) * (foam + beads*body) * (0.74 + pressure*0.34);
	return mix(paint,ink,glass);
}

vec3 brazier(vec3 c, vec2 p, vec2 base, float t) {
	vec2 q = p-base;
	float flame = smoothstep(0.0,40.0,-q.y) * (1.0-smoothstep(51.0,83.0,-q.y));
	flame *= 1.0-smoothstep(12.0,31.0,abs(q.x));
	float pulse = sin(t*7.8) + 0.64*sin(t*13.42) + 0.36*cos(t*21.7);
	vec2 bend = vec2(4.1*sin(q.y*0.12+t*9.0) + 2.9*sin(t*4.12), pulse*5.7);
	c = mix(c, texture(source_plate,(p+bend*flame)/SIZE).rgb,flame);
	c += FIRE * wash(q/vec2(104,119)) * (0.054*pulse+0.042);
	if (q.y > 67.0) {
		float stone = wash((q-vec2(0,127))/vec2(104,164)) * smoothstep(0.07,0.56,c.r-c.b);
		c += FIRE * stone * (pulse*0.092 + 0.024);
	}
	return c;
}

void fragment() {
	vec3 c = COLOR.rgb;
	vec2 p = floor(UV*SIZE)+0.5;
	float t = elapsed;
	float age = reaction.y;
	float release = step(0.0,age);
	float surge = smoothstep(0.0,1.0,reaction.x) + release*(1.0-smoothstep(0.0,0.21,age));
	float drop = smoothstep(0.04,0.25,age)*(1.0-smoothstep(0.26,0.94,age));
	if (p.x > 780.0 && p.x < 1190.0 && p.y < 460.0) {
		if (p.x > 1010.0 && p.x < 1111.0 && p.y > 143.0 && p.y < 246.0) {
			c = vessel(c,p,t,surge,drop);
		}
		float light = 0.12 + 0.036*sin(t*3.1) + 0.33*surge - 0.10*drop;
		c += VENOM * wash((p-vec2(1059,214))/vec2(133,96)) * light * (0.34 + 1.2*c.g);
		if (p.y > 324.0) {
			float wet = wash((p-vec2(1045,375))/vec2(107,85)) * smoothstep(0.07,0.27,c.g);
			c += VENOM * wet * light * (0.85+0.35*sin(p.y*0.31+t*3.8));
		}
		// Exhaust exits leftward from the elbow at (962,257).
		vec2 jet = vec2(962.0,257.0)-p;
		if (jet.x > 0.0 && jet.x < 173.0) {
			float h = jet.x/173.0;
			float offset = (jet.y-105.0*h*h)/126.0;
			float front = 1.0-smoothstep(age*2.8, age*2.8+0.15, h);
			float tail = smoothstep(age*1.35-0.95,age*1.35-0.37,h);
			float puff = steam(vec2(offset,h),t*1.52,0.56) * front * tail * release;
			float idle = pow(0.5+0.5*sin(1.79*t-3.8*h),5.0);
			c = mix(c,vec3(0.68,0.76,0.49),puff*0.81 + idle*0.25*steam(vec2(offset,h*1.7),t*0.74,0.4));
		}
	}
	if (p.x > 598.0 && p.x < 748.0 && p.y > 158.0 && p.y < 301.0) {
		float boil = 0.5+0.5*sin(4.5*t);
		c += VENOM * (0.17+0.15*boil+0.27*surge) * wash((p-vec2(657.5,281.0))/vec2(8,6));
		c += VENOM * (0.22-0.13*boil+0.19*surge) * wash((p-vec2(676.5,282.0))/vec2(6,5));
		float fumes = steam((vec2(657.5,262.0)-p)/vec2(76,99), t*0.47, 0.35);
		fumes += 0.73*steam((vec2(676.5,266.0)-p)/vec2(50,68),t*0.59+2.1,0.37);
		c = mix(c,vec3(0.49,0.63,0.35),fumes*(0.33+0.16*surge));
	}
	if (p.y > 154.0 && p.y < 613.0) {
		if (p.x < 202.0) {
			c = brazier(c,p,vec2(93,292),t);
		} else if (p.x > 1100.0) {
			c = brazier(c,p,vec2(1213,295),t+3.7);
		}
	}
	COLOR.rgb = c;
}
