shader_type canvas_item;
render_mode unshaded;

// Coordinates in the approved 1280 x 720 painting. The source never changes.
uniform sampler2D source_plate : filter_linear, repeat_disable;
uniform float elapsed = 0.0;
uniform float toss_age = -1.0;

vec3 plate(vec2 p) {
	return texture(source_plate, p / vec2(1280.0, 720.0)).rgb;
}

float oval(vec2 q) {
	return 1.0 - smoothstep(0.0, 1.0, dot(q,q));
}

vec2 turn(vec2 v, float a) {
	float c = cos(a);
	float s = sin(a);
	return vec2(c*v.x - s*v.y, s*v.x + c*v.y);
}

// Lift the two dishes, chains and balance arms from the dark niche.
// The central pin and foot stay fixed. Each dish hangs from its own hook.
float dish(vec2 q, float drop) {
	float w = 23.0 * clamp(q.y/drop, 0.0, 1.0);
	float chain = min(abs(q.x), abs(abs(q.x)-w));
	float string_mask = (1.0-smoothstep(1.0,2.4,chain))*step(0.0,q.y)*step(q.y,drop);
	float rim = oval(vec2(q.x/25.0,(q.y-drop)/13.5));
	float load = oval(vec2((q.x-2.0)/18.0,(q.y-drop+8.0)/18.0));
	return max(string_mask, smoothstep(0.0,0.12,max(load,rim)));
}

vec3 balance(vec2 p, float t, float age) {
	vec2 pin = vec2(924.0,93.0);
	bool gold = p.x>pin.x;
	vec2 hook = gold ? vec2(968.0,104.0) : vec2(880.0,91.0);
	float drop = gold ? 53.0 : 59.0;
	float impulse = max(age-1.10,0.0);
	float tilt = 0.039*sin(t*1.83) + 0.217*sin(5.65*impulse)*exp(-0.94*impulse);
	float swing = 0.037*sin(t*2.7 + (gold ? 0.4 : 2.8));
	swing += (gold ? 0.115 : -0.10)*sin(7.1*impulse)*exp(-1.18*impulse);
	vec2 hinge = pin + turn(hook-pin, tilt);
	vec2 q = p-hinge;
	vec2 source = hook + turn(q,-swing);
	// The weights stay upright as the suspension moves.
	source = mix(source, p-hinge+hook+vec2(sin(swing)*drop,0.0),smoothstep(drop-26.0,drop-11.0,q.y));
	vec2 arm = pin + turn(p-pin,-tilt);
	float dx = abs(p.x-pin.x);
	float bare = smoothstep(4.0,8.0,dx);
	float arm_old = step(dx,49.0)*step(abs(p.y-(gold ? 99.0 : 91.0)),10.5);
	float erase = max(arm_old,dish(p-hook,drop))*bare;
	// Borrow only the empty stone strip between the chains and the pillar.
	vec2 masonry = vec2((gold ? 934.0 : 904.0)+mod(floor(p.x),10.0)+0.5, p.y);
	if (p.y<113.0) {
		masonry.y = 115.0+mod(p.y,17.0);
	}
	vec3 wall = plate(masonry);
	vec3 rgb = mix(plate(p),wall,erase);
	float pan = dish(source-hook,drop);
	vec3 metal = plate(source);
	float sparkle = oval((source-vec2(966.0,151.0))/vec2(16.0,9.0));
	metal += vec3(0.56,0.32,0.10)*sparkle*(0.24+0.21*sin(4.0*t)+max(tilt,0.0)*3.0);
	rgb = mix(rgb,metal,pan);
	float arm_area = step(abs(arm.x-pin.x),49.0)*step(abs(arm.y-(gold ? 99.0 : 91.0)),10.5);
	vec3 brass = plate(arm);
	return mix(rgb,brass,arm_area*bare*smoothstep(0.14,0.27,brass.r));
}

// A coin pitched from the hanging hand. Project the circular face and milled edge
// separately so that the edge takes the light when the face turns away.
vec3 coin(vec3 rgb, vec2 p, float age) {
	float u = clamp((age-0.17)/0.93,0.0,1.0);
	float leap = 4.0*u*(1.0-u);
	vec2 center = vec2(375.0+18.0*leap,249.0-90.0*leap);
	vec2 q = turn(p-center,-0.28*sin(6.283*u));
	float phase = 12.56637*u;
	float face = abs(cos(phase));
	float radius = 5.2+1.5*leap;
	float half_height = max(radius*face,0.33);
	float side = sqrt(max(0.0,1.0-q.x*q.x/(radius*radius)))*half_height;
	float edge = 1.9*abs(sin(phase));
	float cut = max(abs(q.x)-radius,abs(q.y)-side-edge*0.5);
	float spec = pow(max(0.0,cos(phase*2.0-1.2)),8.0);
	vec3 gleam = vec3(1.0,0.67,0.24);
	vec3 bronze = mix(vec3(0.45,0.16,0.03),gleam,face*0.60+0.28*spec);
	vec2 stamp = vec2(q.x/radius,(q.y+edge*0.5)/half_height);
	float d = length(stamp);
	bronze *= 1.0-0.53*step(0.60,d)*step(d,0.79);
	bronze += gleam*step(abs(stamp.x)+abs(stamp.y),0.42)*0.46;
	if (q.y>side-edge*0.5) {
		bronze = mix(vec3(0.38,0.14,0.045),gleam,0.4+0.25*cos(q.x*3.0));
	}
	bronze += gleam*0.58*step(0.80,d)*step(q.y,0.0);
	rgb = mix(rgb,bronze,1.0-smoothstep(-0.4,0.5,cut));
	return rgb+gleam*oval(q/20.0)*(0.09+0.40*spec);
}

vec3 bettor(vec2 p,float age,vec3 rgb) {
	float hand = smoothstep(0.0,0.14,age)*(1.0-smoothstep(0.17,0.44,age));
	hand -= 0.42*smoothstep(1.0,1.12,age)*(1.0-smoothstep(1.12,1.43,age));
	float catch_mask = smoothstep(0.15,0.17,age)*(1.0-smoothstep(1.10,1.18,age));
	vec2 wrist = vec2(353.0,224.0);
	vec2 grip = p-wrist;
	float bend = smoothstep(0.0,18.0,grip.x)*oval((p-vec2(372.0,237.0))/vec2(27.0,36.0));
	vec2 uv = p+vec2(-1.0,4.5)*hand*bend*smoothstep(216.0,238.0,p.y)*(1.0-smoothstep(374.0,380.0,p.x));
	if (bend>0.0) {
		rgb = plate(uv);
	}
	vec2 old = (uv-vec2(375.0,253.0))/vec2(6.4,8.0);
	rgb = mix(rgb,plate(uv+vec2(14.0,0.0)),catch_mask*(1.0-smoothstep(0.72,1.0,length(old))));
	if (catch_mask>0.0) {
		rgb = mix(rgb,coin(rgb,p,age),catch_mask);
	} else {
		rgb += vec3(0.46,0.25,0.08)*oval(old)*(0.42+0.45*sin(elapsed*3.2));
	}
	return rgb;
}

// Delayed turns in the gallery. Keep the stone rail and fingers in place.
vec2 hood(vec2 p, vec2 center, float size, float lead, float lean) {
	vec2 d = (p-center)/size;
	float mask = oval(d/vec2(1.0,1.35));
	float t = elapsed*1.73+lead;
	float react = smoothstep(0.0,0.46,toss_age-0.08*lead)
			*(1.0-smoothstep(1.08,2.24,toss_age-0.08*lead));
	float glance = sin(t)+0.55*sin(t*0.61)+3.9*react;
	return vec2(lean*glance,0.9*cos(t*1.13)-2.9*react)*mask*(size/28.0);
}

vec3 flame(vec3 rgb, vec2 p, vec2 wick, float spread) {
	vec2 d = p-wick;
	float t = elapsed*7.3+wick.x;
	float gust = smoothstep(0.0,0.32,toss_age)*(1.0-smoothstep(0.32,1.19,toss_age));
	float beat = 0.27*sin(t)+0.19*cos(t*1.7)+0.14*sin(t*0.41+d.x*0.44);
	float surround = oval(d/vec2(spread+37.0,46.0));
	float tip = oval(d/vec2(spread,19.0))*smoothstep(0.0,11.0,6.0-d.y);
	vec2 uv = p+tip*vec2(2.5*sin(t*0.7+d.y*0.23)-5.0*gust,5.7*beat+1.8*gust);
	vec3 base = plate(uv);
	rgb = mix(rgb,base,tip>0.0 ? smoothstep(0.28,0.63,max(base.r,rgb.r)) : 0.0);
	float warmth = surround*(0.17+beat*0.59+0.36*gust);
	return rgb + vec3(1.0,0.51,0.16)*warmth*(0.19+rgb.r);
}

void fragment() {
	vec2 p = UV * vec2(1280.0,720.0);
	float t = elapsed;
	float age = toss_age;
	vec3 rgb = plate(p);
	if (p.x<225.0 && p.y<202.0) {
		float mist = 0.5+0.5*sin(0.046*p.x+0.020*p.y-0.72*t+sin(p.y*0.12-0.8*t));
		rgb += vec3(0.09,0.13,0.17)*mist*oval((p-vec2(115.0,131.0))/vec2(110.0,69.0))*smoothstep(0.14,0.4,rgb.b);
	}
	if (p.x>845.0 && p.x<1005.0 && p.y>64.0 && p.y<181.0) {
		rgb = balance(p,t,age);
	} else if (p.x>220.0 && p.x<480.0) {
		vec2 movement = hood(p,vec2(269.0,207.0),21.0,2.0,1.0);
		movement += hood(p,vec2(306.0,202.0),19.0,3.1,1.0);
		movement += hood(p,vec2(359.0,196.0),27.0,0.0,1.0);
		movement += hood(p,vec2(439.0,198.0),20.0,1.5,-1.0);
		movement += hood(p,vec2(418.0,110.0),16.0,4.2,-1.0);
		rgb = plate(p-movement);
		if (p.x>343.0 && p.x<418.0 && p.y>134.0) {
			rgb = bettor(p,age,rgb);
		}
	} else if (p.x>516.0 && p.x<705.0) {
		vec2 movement = hood(p,vec2(594.0,166.0),21.0,2.6,-1.0);
		movement += hood(p,vec2(643.0,171.0),18.0,5.8,-1.0);
		movement += hood(p,vec2(554.0,83.0),17.0,3.1,-1.0);
		movement += hood(p,vec2(592.0,81.0),16.0,1.4,-1.0);
		rgb = plate(p-movement);
	} else if (p.x>1100.0) {
		vec2 movement = hood(p,vec2(1183.0,178.0),20.0,1.7,-1.0);
		movement += hood(p,vec2(1226.0,174.0),23.0,0.3,-1.0);
		movement += hood(p,vec2(1142.0,72.0),19.0,4.2,-1.0);
		rgb = plate(p-movement);
	}
	if (p.x<320.0) {
		rgb = flame(rgb,p,vec2(221.0,218.0),12.0);
		rgb = flame(rgb,p,vec2(164.0,76.0),10.0);
	} else if (p.x<606.0) {
		rgb = flame(rgb,p,vec2(380.0,119.0),21.0);
		rgb = flame(rgb,p,vec2(516.0,106.0),20.0);
		rgb = flame(rgb,p,vec2(497.0,184.0),20.0);
		rgb = flame(rgb,p,vec2(524.0,195.0),21.0);
	} else if (p.x<840.0) {
		rgb = flame(rgb,p,vec2(660.0,86.0),29.0);
		rgb = flame(rgb,p,vec2(728.0,166.0),20.0);
		rgb = flame(rgb,p,vec2(762.0,170.0),25.0);
		rgb = flame(rgb,p,vec2(699.0,246.0),22.0);
	} else if (p.x>985.0) {
		rgb = flame(rgb,p,vec2(1058.0,195.0),20.0);
		rgb = flame(rgb,p,vec2(1084.0,174.0),18.0);
		rgb = flame(rgb,p,vec2(1230.0,86.0),22.0);
		rgb = flame(rgb,p,vec2(1249.0,264.0),14.0);
	}
	COLOR = vec4(rgb,1.0);
}
