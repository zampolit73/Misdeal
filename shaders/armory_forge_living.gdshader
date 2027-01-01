shader_type canvas_item;
render_mode unshaded;

// B uses the original coordinates. The V3 grate sits 25 px lower.
uniform float fire_offset_y = 0.0;
uniform float elapsed = 0.0;
uniform float reaction_strength = 0.0;
const vec2 PLATE = vec2(1280.0, 720.0);

// Only the campaign scene supplies the V3 wall and the live suit's sweep.
// x = preparation fraction, y = seconds after resolution (-1 outside recovery).
uniform bool cursed_wall = false;
uniform vec2 sweep = vec2(0.0, -1.0);

float band(float v, float r) {
	return 1.0 - smoothstep(0.0, r, abs(v));
}

// Two blades hung by the guards. Local y runs down the blade from its pivot.
// Quantize in screen space so the bevel, fuller and brass stay on the pixel grid.
vec3 sword(vec3 wall, vec2 at, float angle, float heat, float gleam) {
	vec2 q = vec2(dot(at, vec2(cos(angle), -sin(angle))),
					dot(at, vec2(sin(angle), cos(angle))));
	float x = abs(q.x);
	float h = q.y;
	float width = min(4.4 - 0.027 * h, (60.0 - h) * 0.26);
	float guard = abs(h - 0.017 * x * x);
	float pommel = abs(h + 18.0) + x * 0.94;
	vec3 ink = vec3(0.045, 0.029, 0.026);
	vec3 bronze = vec3(0.54, 0.35, 0.18) + vec3(0.35, 0.19, 0.065) * heat;
	if ((h > 0.0 && h < 62.0 && x < width + 1.2) ||
			(h < 0.0 && h > -18.0 && x < 3.1) || pommel < 5.0 || (guard < 3.0 && x < 14.0)) {
		wall = ink;
		if (h > 0.0 && x <= width) {
			float lit = q.x < 0.0 ? 0.50 : 0.29;
			if (x < 0.95 && h < 45.0) { lit = 0.17; }
			if (x > width - 1.0) { lit += 0.22; }
			wall = vec3(0.83, 0.88, 0.94) * lit;
			wall += vec3(0.47, 0.26, 0.085) * heat * (x < 1.0 ? 1.3 : 0.45);
			wall += vec3(0.78, 0.69, 0.43) * band(h + q.x * 1.3 - gleam, 8.0);
		}
		if (h < 0.0 && h > -17.0 && x < 2.0) {
			wall = bronze * (0.42 + 0.23 * sin(h * 2.1 - q.x));
		}
		if (pommel < 3.7 || (guard < 1.9 && x < 13.0) || x + abs(h) < 4.5) {
			wall = bronze * ((h < 0.017 * x * x && h > -10.0) || h < -18.0 ? 1.24 : 0.67);
		}
		if (abs(h) + x < 2.2) { wall = vec3(0.34, 0.13, 0.04) + heat * vec3(0.74, 0.53, 0.23); }
	}
	return wall;
}

vec3 rack(vec3 wall, vec2 p, float lift, float age, float heat) {
	vec2 pos = floor(p) + 0.5 - vec2(1110.0, 143.0);
	float edge = abs(pos.x) + max(0.0, abs(pos.y) - 2.0);
	if (edge < 51.0 && abs(pos.y) < 6.0) {
		float grain = 0.75 + 0.11 * sin(pos.y * 2.5 + sin(pos.x * 0.14));
		wall = vec3(0.22, 0.14, 0.085) * grain;
		if (pos.y < -4.0) { wall *= 1.75; }
		if (pos.y > 3.0 || edge > 49.0) { wall *= 0.36; }
		if (abs(abs(pos.x) - 44.0) < 1.4 && abs(pos.y) < 1.8) { wall = vec3(0.46, 0.33, 0.21); }
	}
	for (int i = 0; i < 2; i++) {
		float side = i == 0 ? 1.0 : -1.0;
		vec2 anchor = pos + vec2(23.0 * side, 0.0);
		float t = max(0.0, age - 0.035 * float(i));
		float free_swing = 0.025 * sin(elapsed * (2.1 + side * 0.18) + side);
		float angle = side * (0.11 + 0.67 * lift + 0.26 * sin(15.0 * t) * exp(-4.5 * t)) + free_swing;
		float shadow = dot(anchor - vec2(3.0, 4.0), vec2(cos(angle), -sin(angle)));
		wall *= 1.0 - 0.52 * band(shadow, 7.0) * smoothstep(-9.0, 4.0, anchor.y) *
			(1.0 - smoothstep(54.0, 64.0, length(anchor)));
		wall = sword(wall, anchor, angle, heat, -16.0 + 96.0 * lift + side * 5.0);
	}
	return wall;
}

// A slant of cold window light. Project the settling dust in two depths.
vec3 window_light(vec2 p, float wake) {
	float drop = (p.y - 102.0) / 214.0;
	float x = p.x - 852.0 + (p.y - 102.0) * 0.61;
	float shaft = band(x, 29.0 + drop * 43.0);
	float fade = smoothstep(0.0, 0.45, drop) * (1.0 - smoothstep(0.51, 1.0, drop));
	float haze = (0.13 - 0.04 * band(x, 5.0)) * shaft * fade;
	for (int i = 0; i < 2; i++) {
		float z = float(i);
		vec2 uv = p + vec2(7.0 * sin(elapsed * 0.84 + z * 3.0), -elapsed * (7.0 + z * 6.0));
		vec2 cell = floor(uv / 29.0);
		vec2 rnd = fract(sin(vec2(dot(cell, vec2(29.0, 7.0)), dot(cell, vec2(87.0, 39.0)))) * 312.37);
		vec2 local = mod(uv, 29.0) - 6.0 - rnd * 17.0;
		local.x += sin(elapsed * 1.25 + rnd.y * TAU) * 3.0;
		local.y += wake * 3.0;
		haze += (0.65 + z * 0.22) * band(length(local), 1.45 + z * 0.55) * fade * shaft;
	}
	return vec3(0.51, 0.65, 0.79) * haze;
}

float warm_weight(vec3 value) {
	return smoothstep(0.22, 0.48, value.r) * smoothstep(0.095, 0.29, value.r - value.b);
}

void fragment() {
	vec4 original = texture(TEXTURE, UV);
	vec2 p = UV * PLATE - vec2(0.0, fire_offset_y);
	vec3 color = original.rgb;
	// Explicit early bounds protect all props, the window, and the playing field.
	if (p.x > 178.0 && p.x < 326.0 && p.y > 187.0 && p.y < 298.0) {
		float clock = elapsed * TAU / 8.0;
		// Flame tips are above the iron grate (the first upright starts at y=236).
		// The source's dark iron frame never participates in displacement.
		float tip = smoothstep(220.0, 230.0, p.x) * (1.0 - smoothstep(262.0, 274.0, p.x))
			* smoothstep(208.0, 217.0, p.y) * (1.0 - smoothstep(230.0, 236.0, p.y));
		if (tip > 0.0) {
			vec2 sway = vec2(sin(clock * 7.0 + p.y * 0.24) * 2.0 + sin(clock * 13.0 + p.x * 0.17) * 0.8,
				sin(clock * 9.0 + p.x * 0.22) * 2.1);
			vec3 shifted = texture(TEXTURE, UV + sway * tip / PLATE).rgb;
			color = mix(color, shifted, tip * warm_weight(original.rgb) * 0.88);
		}
		// The grate, stone and floor are not displaced. Existing hot pixels and
		// warm reflected stone breathe gently, rather than drawing a glow disc.
		vec2 fire = (p - vec2(249.0, 244.0)) / vec2(66.0, 43.0);
		float locality = (1.0 - smoothstep(0.15, 1.0, length(fire)));
		float flicker = 0.085 * sin(clock * 7.0 + p.x * 0.035)
			+ 0.042 * sin(clock * 13.0 + p.y * 0.083);
		color *= 1.0 + locality * warm_weight(original.rgb) * flicker;
		// A few small, fading embers rise only inside the open firebox,
		// not through the furnace arch, grate, heroes, or warning sector.
		if (p.x > 224.0 && p.x < 277.0 && p.y > 207.0 && p.y < 237.0) {
			float sparks = 0.0;
			for (int i = 0; i < 3; i++) {
				float n = float(i);
				float life = fract(elapsed * (4.0 + n) / 8.0 + n * 0.37);
				vec2 center = vec2(237.0 + n * 9.0 + sin(life * 3.14159 + n) * 3.0,
					233.0 - life * (17.0 + n * 2.0));
				vec2 q = (p - center) / vec2(0.85, 1.35);
				float fade = smoothstep(0.04, 0.20, life) * (1.0 - smoothstep(0.52, 0.88, life));
				sparks += (1.0 - smoothstep(0.12, 1.0, length(q))) * fade;
			}
			color += vec3(0.26, 0.11, 0.035) * sparks;
		}
	}
	vec2 wall = UV * PLATE;
	if (cursed_wall && wall.y < 320.0) {
		float age = max(0.0, sweep.y);
		float charge = smoothstep(0.03, 0.98, sweep.x);
		float lift = sweep.y < 0.0 ? charge : 1.0 - smoothstep(0.01, 0.28, age);
		float wake = sin(age * 11.5) * exp(-2.8 * age);
		float strike = sweep.y < 0.0 ? 0.0 : 1.0 - smoothstep(0.035, 0.52, age);
		float heat = max(lift, strike);
		if (wall.x > 1028.0 && wall.x < 1193.0 && wall.y > 113.0 && wall.y < 209.0) {
			color = rack(color, wall, lift, age, heat);
		}
		// The helms borrow the light from the two enchanted blades.
		if (wall.x > 1034.0 && wall.x < 1124.0 && wall.y >= 209.0 && wall.y < 278.0) {
			float polish = smoothstep(0.12, 0.42, color.r);
			float sheen = band(wall.x + (wall.y - 208.0) * 0.32 - (1020.0 + lift * 133.0), 17.0);
			color += vec3(0.83, 0.58, 0.27) * (sheen * 0.75 + heat * 0.19) * polish;
			float slit = min(abs(wall.x - 1048.0), abs(wall.x - 1110.0));
			slit = min(slit, abs(wall.x - 1078.0));
			float visor = wall.y - 222.0 - (abs(wall.x - 1078.0) < 12.0 ? 3.0 : 0.0);
			color += vec3(1.0, 0.46, 0.11) * band(visor, 2.6) * band(slit, 8.0) * heat;
		}
		if (wall.x > 632.0 && wall.x < 904.0 && wall.y > 102.0) {
			color += window_light(wall, wake);
		}
		// Rivets hold the head of the pennant. The free hem trails the fold.
		if (wall.x > 365.0 && wall.x < 468.0 && wall.y > 104.0 && wall.y < 282.0) {
			float lengthwise = clamp((wall.y - 104.0) / 168.0, 0.0, 1.0);
			float mask = smoothstep(366.0, 380.0, wall.x) * (1.0 - smoothstep(453.0, 467.0, wall.x));
			mask *= 1.0 - smoothstep(273.0, 281.0, wall.y);
			float t = max(0.0, age - 0.135 * lengthwise);
			float snap = sin(t * 10.0) * exp(-3.0 * t);
			float fold = elapsed * 2.55 - 5.3 * lengthwise + wall.x * 0.046;
			float dx = 5.0 * sin(fold) + 2.5 * sin(elapsed * 1.32 - 2.0 * lengthwise) + 19.0 * snap;
			dx *= mask * lengthwise * lengthwise;
			vec2 cloth = wall - vec2(dx, -dx * dx / 225.0);
			vec3 dyed = texture(TEXTURE, cloth / PLATE).rgb;
			float red = smoothstep(0.055, 0.16, dyed.r - dyed.b);
			float gold = smoothstep(0.155, 0.32, dyed.r - dyed.b) * band(cloth.y - 171.0, 38.0);
			color = dyed * (1.0 + red * lengthwise * 0.30 * cos(fold));
			color += vec3(0.64, 0.32, 0.085) * gold * heat;
		}
		if (wall.x > 120.0 && wall.x < 462.0 && wall.y > 114.0) {
			vec2 fire = (wall - vec2(249.0, 266.0)) / vec2(203.0, 151.0);
			float bounce = band(length(fire), 1.0) * (1.0 - smoothstep(294.0, 318.0, wall.y));
			color += vec3(0.39, 0.128, 0.035) * bounce * (0.14 + 0.24 * lift + 0.82 * strike + 0.065 * sin(elapsed * 6.2));
		}
	}
	COLOR = vec4(clamp(color, 0.0, 1.0), original.a);
}
