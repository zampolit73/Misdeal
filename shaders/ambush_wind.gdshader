shader_type canvas_item;
render_mode unshaded;

uniform sampler2D source_plate : filter_linear, repeat_disable;
uniform float elapsed = 0.0;
uniform float flight = -1.0;
const vec2 SIZE = vec2(1280.0, 720.0);

vec3 sample_at(vec2 p) {
	return texture(source_plate, p / SIZE).rgb;
}

// Reconstruct only the two painted bird silhouettes. Stop at the branch
// under each bird. The live ravens share these two positions at rest.
vec3 sky_at(vec2 p, vec3 ink) {
	if (p.x > 793.0 && p.x < 836.0 && p.y > 62.0 && p.y < 88.0) {
		float edge = (1.0-smoothstep(7.0,12.0,abs(p.x-815.5-0.57*(p.y-77.0)))) * smoothstep(62.0,68.0,p.y);
		vec3 cloud = sample_at(vec2(800.0 + (p.x-803.0)*0.12, p.y));
		vec3 moon = sample_at(vec2(829.0 + (p.x-803.0)*0.26, min(p.y,81.0)));
		return mix(ink, mix(cloud,moon,0.5), edge);
	}
	if (p.x > 940.0 && p.x < 966.0 && p.y > 78.0 && p.y < 108.0) {
		vec3 back = sample_at(vec2(968.0+(p.x-954.0)*0.37, p.y-3.0));
		return mix(ink,back,(1.0-smoothstep(7.0,12.0,abs(p.x-953.5)))*smoothstep(78.0,85.0,p.y));
	}
	return ink;
}

vec3 night(vec2 p, vec3 sky) {
	// Two layers of wind shear, using the clouds west of the chapel moon.
	vec2 cloud_uv = vec2(497.0 + 96.0*sin(elapsed*0.182 - (p.x-801.0)*0.008),
			69.0 + (p.y-80.0)*0.67 + 5.0*sin(elapsed*0.56+p.x*0.038));
	float billow = sample_at(cloud_uv).b;
	float strip = sin((p.y-64.0)*0.095 + p.x*0.011 - elapsed*0.61 + 3.0*billow);
	float pass = 0.5+0.5*cos(elapsed*0.85+p.x*0.011);
	float cover = smoothstep(0.30,0.96,1.45*billow+0.27*strip+0.39*pass);
	float clear = smoothstep(0.095,0.46,sky.b);
	float edge = 1.0-smoothstep(0.53,1.0,length((p-vec2(805.0,81.0))/vec2(152.0,80.0)));
	return mix(sky,vec3(0.101,0.149,0.227)+0.28*billow,0.39*cover*clear*edge);
}

float iron(vec2 d, float span) {
	// Three uprights, two transverse braces and the hinge pin.
	float u = d.x / span;
	float a = abs(d.x-0.97*span);
	float b = abs(d.x-0.48*span);
	float c = abs(d.x-0.18*span);
	float rail = min(min(a,b),c);
	float start = u>0.73 ? 6.5 : (u>0.30 ? 4.0 : 1.5);
	float metal = (1.0-smoothstep(0.56,1.52,rail))*smoothstep(start,start+2.1,d.y);
	float upper = abs(d.y-13.0-4.4*u);
	float lower = abs(d.y-57.0-3.9*u);
	metal = max(metal,1.0-smoothstep(0.9,1.75,min(upper,lower)));
	return metal * (1.0-smoothstep(span+0.5,span+2.0,d.x)) * (1.0-smoothstep(67.0,70.0,d.y));
}

// Project each leaf about its own post. A gust moves the leaves inward,
// then they overshoot slightly and come to rest at different times.
vec3 wicket(vec2 p, vec3 base) {
	bool left = p.x<777.0;
	float side = left ? 1.0 : -1.0;
	float hinge = left ? 730.0 : 827.0;
	float span = left ? 17.2 : 20.8;
	float age = max(0.0, flight - (left ? 0.0 : 0.14));
	float tug = smoothstep(0.0,0.5,age)*(1.0-smoothstep(0.5,2.15,age));
	float angle = 0.20*tug + 0.046*(1.0-cos(elapsed*1.86+side));
	angle += 0.065*sin(age*8.7)*exp(-1.55*age);
	float ratio = cos(1.22-angle)/cos(1.22);
	vec2 d = vec2((p.x-hinge)*side, p.y-239.0);
	vec2 src = vec2(d.x/ratio,d.y + (1.0-ratio)*0.036*d.x/ratio);
	float gate = iron(src,span);
	vec3 mist = sample_at(vec2(hinge+side*(span+3.0+0.57*d.x),p.y));
	vec3 behind = mix(base,mist,(1.0-smoothstep(0.055,0.144,base.b))*(1.0-smoothstep(span+1.0,span+3.0,d.x)));
	vec3 ink = sample_at(vec2(hinge+side*src.x,src.y+239.0));
	vec3 warped = mix(behind,min(ink,vec3(0.046,0.052,0.080)),gate);
	return mix(base,warped,smoothstep(0.0,0.07,angle)*smoothstep(0.0,3.5,d.x));
}

void fragment() {
	vec2 p = UV*SIZE;
	vec3 base = sample_at(p);
	vec3 rgb = base;
	float opacity = 1.0;
	if (p.y < 180.0) {
		rgb = night(p,sky_at(p,base));
	} else {
		rgb = wicket(p,base);
		opacity = smoothstep(238.0,243.0,p.y)*(1.0-smoothstep(303.0,311.0,p.y));
	}
	COLOR = vec4(rgb,opacity);
}
