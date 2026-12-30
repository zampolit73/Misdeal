shader_type canvas_item;

// Patrol V3 paint coordinates. No global TIME, the backdrop owns pause and result.
uniform sampler2D source_plate : filter_linear, repeat_disable;
uniform float elapsed = 0.0;
uniform float signal_start = -1.0;

vec3 paint(vec2 p) {
	return texture(source_plate, p / vec2(1280.0, 720.0)).rgb;
}

float grain(vec2 p) {
	vec3 a = fract(p.xyx * vec3(0.1031, 0.1030, 0.0973));
	a += dot(a, a.yzx + 33.33);
	return fract((a.x + a.y) * a.z);
}

float haze(vec2 p) {
	vec2 cell = floor(p);
	vec2 f = smoothstep(vec2(0.0), vec2(1.0), fract(p));
	return mix(mix(grain(cell), grain(cell + vec2(1,0)), f.x),
		mix(grain(cell + vec2(0,1)), grain(cell + vec2(1,1)), f.x), f.y);
}

// Broken courses, split merlons and arrow slits on the two distant keeps.
vec3 keep(vec3 base, vec2 p, float distance_fog, float heat) {
	float y = p.y;
	float x = p.x;
	float r = abs(x);
	float row = floor(y / 4.0);
	float seam = mod(x + row * 4.0, 9.0);
	float width = y < 15.0 ? 18.0 : (y < 18.0 ? 16.0 : 13.0 + floor(y / 24.0));
	if (y >= 5.0 && y < 70.0 && r <= width) {
		bool crown = y < 10.0;
		if (!crown || mod(x + 2.0, 8.0) < 5.0) {
			float facet = x < -6.0 ? 0.92 : (x < 7.0 ? 0.55 : 0.17);
			float cut = grain(vec2(floor((x + 4.0 * row) / 9.0), row));
			float light = (seam < 1.0 || mod(y, 4.0) == 0.0) ? 0.3 : 0.9 + 0.3 * cut;
			if (y == 10.0 || y == 14.0 || y == 42.0 || x == -width) {
				light = 2.1;
			}
			if (y == 15.0 || y == 18.0 || y == 43.0 || (y < 21.0 && y > 15.0 && mod(x+1.0,7.0)>3.0)) {
				light = 0.05;
			}
			vec3 stone = vec3(0.022,0.044,0.075) + vec3(0.09,0.145,0.195)*facet*light;
			stone += heat * vec3(0.73,0.22,0.032) * max(0.0, 1.0 - y/19.0) * light;
			if (y >= 25.0 && y < 36.0 && (x == -6.0 || x == -5.0 || x == 9.0)) {
				stone = vec3(0.012,0.024,0.04) + heat*vec3(0.75,0.265,0.04);
			}
			float veil = smoothstep(36.0,65.0,y+grain(floor(p*0.5))*9.0);
			base = mix(mix(stone, vec3(0.18,0.32,0.48), distance_fog), base, veil);
		}
	}
	return base;
}

// A fire basket on the pine ledge. Light travels from here into the distance.
vec3 beacon(vec3 base, vec2 offset, float scale, float delay, float fog) {
	vec2 q = floor(offset) / scale;
	vec2 p = floor(q);
	float x = abs(p.x);
	float y = p.y;
	float age = signal_start < 0.0 ? -1.0 : elapsed - signal_start - delay;
	float t = elapsed + delay * 4.8;
	float catch_fire = smoothstep(0.0,0.38,age);
	float pulse = 1.0 + 0.33 * (1.0 - smoothstep(0.4,1.1,age));
	float heat = catch_fire * pulse * (0.92 + 0.08*sin(t*9.0) + 0.045*sin(t*17.0));
	if (fog > 0.0) {
		base = keep(base,p,fog,heat);
	} else if (y >= 6.0 && y < 21.0) {
		float width = y < 9.0 ? 7.0 : (y < 17.0 ? 4.0 : 8.0);
		if (x <= width) {
			base = (p.x == -width || y == 17.0) ? vec3(0.21,0.32,0.41) : vec3(0.033,0.061,0.088);
			base += vec3(0.29,0.092,0.015)*heat*step(y,10.0);
		}
	}
	vec3 background = base;
	if (y >= -4.0 && y <= 6.0 && x <= 9.0-floor(max(0.0,y*0.52))) {
		if (y == -1.0 || y >= 4.0 || mod(p.x+1.0,4.0) < 2.0) {
			base = vec3(0.021,0.035,0.052)+vec3(0.062,0.099,0.15)*step(8.0,x);
			base += heat * vec3(0.42,0.105,0.01)*float(y == -1.0 || y == 4.0);
		} else if (y >= 0.0) {
			base = vec3(0.066,0.046,0.036) + vec3(1.0,0.46,0.034)*heat;
		}
	}
	base = mix(base, background, 0.75*fog);
	if (age > 0.0) {
		float h = max(0.0, -y);
		vec2 wind = vec2(p.x - 0.32*h, y + t*24.0);
		float billow = haze(wind*0.093) - 0.5;
		float smoke = (1.0 - smoothstep(0.0, 0.26*h+7.0, abs(wind.x+billow*16.0)));
		smoke *= smoothstep(5.0,22.0,h)*(1.0-smoothstep(31.0,64.0,h));
		base = mix(base, vec3(0.055,0.084,0.125), smoke*(0.6+billow)*smoothstep(0.0,1.3,age));
		vec2 d = (q - vec2(2.0,-6.0)) / vec2(43.0,46.0);
		float glow = max(0.0, 1.0-length(d));
		base += vec3(0.69,0.218,0.033)*glow*glow*heat*(1.0-0.6*fog);
		if (fog == 0.0 && y >= 12.0) {
			// Catch the original ridged stone on the upward-facing lip.
			float ledge = max(0.0, 1.0-length((p-vec2(6.0,19.0))/vec2(32.0,7.0)));
			base += vec3(1.0,0.36,0.048)*ledge*heat*min(0.65,base.b*1.35);
		}
		if (y < 0.0) {
			float crest = 25.0*heat;
			float u = abs(wind.x + billow*(3.0+0.38*h) + 1.3*sin(10.0*t+h*0.4));
			float fuel = 1.0 - u/8.0 - h/max(crest,0.01) + billow*0.59;
			if (fuel > 0.0) {
				vec3 flame = fuel < 0.22 ? vec3(1.0,0.31,0.046) : (fuel < 0.57 ? vec3(1.0,0.64,0.15) : vec3(1.0,0.94,0.64));
				base = mix(base,flame,catch_fire*(1.0-0.37*fog));
			}
			for (int i = 0; i < 5; i++) {
				float seed = float(i)*1.37;
				float f = fract(t*(0.66+float(i)*0.09)+seed);
				vec2 spark = vec2(14.0*f+7.0*sin(f*4.2+seed),-5.0-37.0*f);
				if (length(q-spark) < 1.1 && age > f) {
					base += vec3(1.0,0.48,0.046)*(1.0-f);
				}
			}
		}
	}
	return base;
}

vec3 sconce(vec3 base, vec2 p, vec2 anchor) {
	vec2 q = p - anchor;
	float t = elapsed + anchor.x;
	float plume = smoothstep(0.0,34.0,-q.y)*(1.0-smoothstep(34.0,65.0,-q.y));
	plume *= 1.0-smoothstep(9.0,23.0,abs(q.x));
	if (plume > 0.0) {
		vec2 bend = vec2(3.1*sin(8.0*t+q.y*0.17)+2.3*sin(5.0*t), 4.5*sin(10.0*t)+1.9*sin(17.0*t));
		base = paint(p+plume*bend);
	}
	float spill = max(0.0,1.0-length((q+vec2(0.0,17.0))/vec2(112.0,144.0)));
	return base * (1.0 + spill*(0.13*sin(t*5.0)+0.078*sin(t*8.5)+0.05*sin(t*16.0)));
}

void fragment() {
	vec2 p = UV*vec2(1280.0,720.0);
	vec3 c = COLOR.rgb;
	if (p.y < 358.0) {
		if (p.x < 156.0) {
			c = sconce(c,p,vec2(44.0,181.0));
		} else if (p.x > 758.0 && p.x < 982.0) {
			c = sconce(c,p,vec2(870.0,197.0));
		}
		if (p.x > 684.0 && p.x < 779.0 && p.y < 268.0) {
			float loose = smoothstep(25.0,242.0,p.y)*(1.0-smoothstep(248.0,268.0,p.y));
			loose *= 1.0-smoothstep(33.0,46.0,abs(p.x-732.0));
			float wave = elapsed*3.4-p.y*0.037+p.x*0.042;
			vec2 fold = vec2(5.2*sin(wave)+2.2*sin(wave*1.7),1.9*cos(wave+p.x*0.13));
			c += paint(p+loose*fold)*(1.0+0.125*loose*sin(wave+p.x*0.25)) - paint(p);
		}
		if (p.x > 103.0 && p.x < 242.0 && p.y < 154.0) {
			float veil = haze(vec2(p.x*0.037-elapsed*0.32,(p.y+p.x*0.16)*0.092));
			float moon = 1.0-smoothstep(18.0,48.0,length(p-vec2(151.0,94.0)));
			c = mix(c,vec3(0.07,0.155,0.28),moon*smoothstep(0.33,0.95,veil)*0.6);
		}
		if (p.y > 100.0 && p.y < 259.0) {
			if (p.x > 506.0 && p.x < 606.0) {
				c = beacon(c,p-vec2(552.0,174.0),1.0,0.0,0.0);
			} else if (p.x > 366.0 && p.x < 459.0) {
				c = beacon(c,p-vec2(419.0,169.0),0.79,0.88,0.37);
			} else if (p.x > 160.0 && p.x < 243.0) {
				c = beacon(c,p-vec2(193.0,161.0),0.54,1.89,0.62);
			}
		}
	}
	COLOR.rgb = c;
}
