shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
uniform sampler2D painting : source_color, filter_linear;

uniform sampler2D portrait : source_color, filter_linear;
uniform bool rescue = false;
uniform vec3 touch;
uniform vec2 strike;
uniform float age = 0.0;
uniform float after = -1.0;
uniform int payment = 0;

float hash(vec2 p) {
	return fract(sin(dot(p,vec2(12.9898,78.233)))*43758.546);
}

// The front lies on the felt. Roll the far part of the apparition up
// behind the prop, in front of the robe, retaining ordinary depth tests.
void vertex() {
	float back = max(0.0,0.60-UV.y);
	VERTEX.y += 1.40*back;
	VERTEX.z += 2.64*back;
}

void fragment() {
	vec2 p = (UV-0.5)*vec2(2.72,2.77);
	float rise = smoothstep(0.0,0.6,age);
	p /= mix(vec2(0.55,0.14),vec2(1.0),rise);
	float d = length(p);
	float a = atan(p.y,p.x+0.00001);
	float sector = (a+3.141593)*4.4563384;
	float edge = min(fract(sector),1.0-fract(sector));
	float seed = hash(vec2(floor(sector),8.0));
	float grit = hash(floor(p*vec2(177.0,56.0)));
	float wet = smoothstep(0.1,0.96,d);
	float delay = 0.0;
	float impact = max(0.0,after-delay);
	float vanish = smoothstep(0.0,0.86,impact);
	float ripples = sin(39.0*d-4.1*age+0.77*sin(a*4.0+age));
	float pulse = distance(p,strike)-impact*1.95;
	float rings = sin(48.0*pulse)*exp(-9.0*abs(pulse))*step(0.0001,impact);
	float radius = distance(p,touch.xy);
	rings += touch.z * sin(43.0*radius-9.0*age)*exp(-4.2*radius);
	float shift = 0.007*ripples + 0.004*sin(age*3.1+p.y*26.0)+0.05*rings;
	vec2 face_uv = vec2(p.x*0.53+0.534+shift,p.y*0.60+0.516+shift*0.85);
	vec3 face = texture(portrait,clamp(face_uv,vec2(0.0),vec2(1.0))).rgb;
	vec3 fleck = texture(painting,vec2(0.5)+p*0.38+shift).rgb;
	vec3 water = vec3(0.013,0.068,0.094)+fleck*0.3+vec3(0.03,0.095,0.12)*(1.0-wet);
	float reveal = smoothstep(0.28,1.05,age)*(1.0-vanish)*(1.0-smoothstep(0.43,0.81,d));
	if(rescue) {
		water = mix(water,face*vec3(0.71,1.03,1.06)+vec3(0.014,0.085,0.105),reveal*0.94);
	}
	water += vec3(0.10,0.25,0.30)*(0.09*ripples+0.37*rings+0.28*wet);
	water += vec3(0.21,0.50,0.55)*pow(max(0.0,sin(d*26.0+age*2.7+sin(a*5.0+age))),12.0)*wet*0.29;
	if(payment == 1) {
		water = mix(water,vec3(0.32,0.009,0.018)*(1.0-0.36*wet),smoothstep(d-0.17,d+0.12,impact*1.7+0.08*sin(a*7.0+age))*step(0.01,impact));
	}
	if(payment == 2) {
		water += vec3(0.95,0.66,0.33)*exp(-6.0*d-3.5*impact)*step(0.01,impact);
	}
	water *= 1.0-(payment == 3 ? 0.87 : 0.34)*vanish;
	float rim = d + (grit-0.5)*0.012+0.014*(seed-0.5);
	vec3 stone = vec3(0.32,0.265,0.209)*(0.60+seed*0.5+grit*0.3-p.y*0.30)+fleck*0.33;
	stone *= 0.24+0.76*smoothstep(0.017,0.055,edge);
	stone *= 1.0-0.66*smoothstep(0.946,0.978,rim);
	stone += vec3(0.73,0.49,0.24)*(1.0-smoothstep(0.001,0.018,abs(rim-0.938)))*0.77;
	stone += vec3(0.16,0.36,0.37)*(1.0-smoothstep(0.001,0.024,abs(rim-0.842)));
	vec3 col = mix(water,stone,smoothstep(0.81,0.84,rim));
	float wall = 1.0-smoothstep(0.98,1.01,rim);
	vec3 outside = mix(vec3(0.008,0.011,0.015),vec3(0.14,0.33,0.38),max(0.0,-p.y)*0.6);
	vec4 result = vec4(mix(outside,col,wall),rise*mix(0.59*(1.0-smoothstep(0.97,1.35,d)),1.0,wall));
	ALBEDO = result.rgb;
	ALPHA = result.a;
}
