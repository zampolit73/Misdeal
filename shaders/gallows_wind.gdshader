shader_type canvas_item;
render_mode unshaded;

// Gallows Volley only. All anchors are in the approved 1280×720 painting.
uniform sampler2D source_plate : filter_linear, repeat_disable;
uniform sampler2D region_mask : filter_linear, repeat_disable;
uniform float elapsed = 0.0;
uniform float volley_at = -10.0;
uniform vec4 haze_style;
uniform vec4 local_motion;
uniform float cycle_seconds = 22.0;
const vec2 PLATE = vec2(1280.0, 720.0);

float pulse(float age) {
	return smoothstep(0.0, 0.19, age) * (1.0 - smoothstep(0.24, 0.83, age));
}

// Inverse rotation about the beam keeps the length and the knot intact.
// The rope lags the cloth and swings back through rest after the gust.
vec2 hanging_rope(vec2 p, vec2 pivot, float reach, float width, float phase, float age) {
	vec2 r = p - pivot;
	if (abs(r.x) > width + 15.0 || r.y < 0.0 || r.y > reach + 10.0) {
		return p;
	}
	float t = max(0.0, age);
	float impulse = sin(t * 5.93) * exp(-1.54*t) * (1.0 - smoothstep(0.82, 1.07, t));
	float angle = 0.043*sin(elapsed*1.93 + phase) + 0.013*sin(elapsed*3.2 + phase) + 0.128*impulse;
	angle *= min(126.0, width * 6.0) / reach;
	vec2 src = mat2(vec2(cos(angle), -sin(angle)), vec2(sin(angle), cos(angle))) * r;
	// Cover both the old and the displaced silhouette at maximum deflection.
	float feather = 1.0 - smoothstep(width, width + 15.0, min(abs(r.x), abs(src.x)));
	feather *= smoothstep(0.0, 9.0, r.y) * (1.0 - smoothstep(reach, reach + 10.0, r.y));
	return mix(p, pivot + src, feather);
}

// The cloth is nailed at the top. Travel down the split tails with a
// different phase in each strip, leaving the neighbouring posts fixed.
vec2 banner(vec2 p, vec2 hook, float phase, float age) {
	float x = p.x - hook.x;
	float h = clamp((p.y - hook.y) / (333.0 - hook.y), 0.0, 1.0);
	float w = smoothstep(0.0, 0.95, h) * (1.0 - smoothstep(32.0, 46.0, abs(x)));
	w *= 1.0 - smoothstep(330.0, 338.0, p.y);
	float wave = sin(elapsed*3.4 - h*6.2 + phase + 0.023*x);
	float fringe = sin(elapsed*7.2 - h*9.1 + 0.21*x + phase);
	float gust = pulse(age - 0.18*h);
	return p + w * vec2(2.7*wave + h*fringe + 7.4*gust, 0.85*fringe + h*gust*2.4);
}

vec3 fire(vec2 p, vec2 base, vec3 rgb, float age) {
	vec2 r = p - base;
	if (r.y >= 0.0 || r.y < -80.0 || abs(r.x) > 48.0) {
		return rgb;
	}
	float gust = pulse(age);
	float t = elapsed + base.x*0.19;
	float w = smoothstep(0.0, 22.0, -r.y) * (1.0 - smoothstep(30.0, 43.0, -r.y))
		* (1.0 - smoothstep(9.0, 22.0, abs(r.x)));
	if (w > 0.0) {
		vec2 bend = vec2(sin(9.0*t+r.y*0.18)*1.9 + gust*6.8, sin(13.0*t)*1.4 + gust*2.0);
		rgb = texture(source_plate, (p + bend*w)/PLATE).rgb;
	}
	// A few pin-sized coals lift from each basket, never crossing the floor.
	for (int i = 0; i < 5; i++) {
		float n = float(i);
		float life = fract(t*(0.49+0.047*n) + 0.38*n);
		vec2 coal = vec2(6.0*sin(n*5.1+t*2.4) - life*(10.0 + gust*26.0), -8.0-life*(44.0+4.7*n));
		vec2 d = (r-coal) / vec2(0.80+0.36*gust, 1.23);
		float flash = smoothstep(0.03, 0.36, life) * (1.0 - smoothstep(0.55, 1.0, life));
		rgb += vec3(1.0, 0.52, 0.16)*exp(-dot(d,d))*flash*(0.64+gust*0.35);
	}
	return rgb;
}

void fragment() {
	vec2 p = UV * PLATE;
	vec2 src = p;
	// Crosswind travels from the archers towards the left-hand scaffold.
	float age = elapsed - volley_at - (1.0 - UV.x)*0.22;
	if (p.y < 338.0 && (p.x < 280.0 || p.x > 1050.0)) {
		if (p.x < 280.0) {
			src = hanging_rope(p, vec2(242.0, 57.0), 125.0, 18.0, 0.7, age);
			src = hanging_rope(src, vec2(191.0, 56.0), 234.0, 10.0, 1.2, age);
			src = banner(src, vec2(129.0, 71.0), 1.1, age);
		} else {
			src = hanging_rope(p, vec2(1094.0, 74.0), 125.0, 18.0, 1.6, age);
			src = banner(src, vec2(1166.0, 88.0), 2.3, age);
		}
	}
	vec4 color = texture(source_plate, src/PLATE);
	if (p.y < 360.0 && p.y > 232.0) {
		vec2 base = p.x < 640.0
			? (p.x < 190.0 ? vec2(83.0, 361.0) : vec2(304.0, 318.0))
			: (p.x < 1090.0 ? vec2(972.0, 318.0) : vec2(1204.0, 361.0));
		color.rgb = fire(p, base, color.rgb, age);
	}

	// Retain the V1 valley haze and firelight, including the original mask.
	vec4 mask = texture(region_mask, UV);
	float cycle = elapsed * TAU / cycle_seconds;
	if (mask.g > 0.001) {
		float veil = 0.5 + 0.5*sin(p.x*0.015 + p.y*(0.041+0.026*local_motion.y) - cycle*sign(local_motion.x)*2.0);
		float eddy = 0.5 + 0.5*cos(p.x*0.008 - p.y*0.037 + sin(cycle)*local_motion.x);
		color.rgb = mix(color.rgb, haze_style.rgb, mask.g*(0.10 + 0.9*veil*eddy)*haze_style.a);
	}
	if (mask.b > 0.001) {
		float breath = 0.056*sin(cycle*5.0 + p.x*0.025) + 0.022*sin(cycle*13.0 + p.y*0.047);
		color.rgb *= 1.0 + mask.b*local_motion.z*breath;
	}
	COLOR = color;
}
