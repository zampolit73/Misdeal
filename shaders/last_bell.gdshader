shader_type canvas_item;
render_mode unshaded;

// Rigid bell and independent clapper, sampled from the approved terrace.
uniform sampler2D source_plate : filter_linear, repeat_disable;
uniform float elapsed = 0.0;
uniform float age = -1.0;

vec3 sample_plate(vec2 point) {
	return texture(source_plate,point/vec2(1280.0,720.0)).rgb;
}

vec2 spin(vec2 v, float a) {
	float c = cos(a);
	float s = sin(a);
	return vec2(c*v.x-s*v.y,s*v.x+c*v.y);
}

float oval(vec2 q) {
	return 1.0-smoothstep(0.0,1.0,dot(q,q));
}

// Half-width of the casting, including the flared skirt and the hollow mouth.
float casting(vec2 p) {
	float h = p.y-99.6;
	float top = sqrt(max(0.0,1.0-pow(clamp((26.0-h)/26.0,0.0,1.0),2.0)));
	float width = 43.0*top + 0.128*max(h-26.0,0.0);
	width += 0.33*max(h-70.0,0.0)+0.41*max(h-101.0,0.0);
	float dome = width-abs(p.x-418.6);
	vec2 aperture = (p-vec2(418.6,221.4))/vec2(70.7,16.2);
	float lip = (1.0-length(aperture))*23.0;
	float shell = min(dome,min(h,122.0-h));
	return smoothstep(-0.9,0.65,max(lip,shell));
}

float striker(vec2 p) {
	vec2 q = p-vec2(422.0,234.7);
	float ball = 12.4-length(q);
	float neck = min(2.2-abs(q.x),min(q.y+27.0,-q.y));
	float tip = (1.0-length((q-vec2(0.0,14.9))/vec2(6.5,8.4)))*6.0;
	return smoothstep(-1.05,0.45,max(max(ball,neck),tip));
}

vec3 iron(vec2 p, float t, float impulse) {
	vec2 pivot = vec2(418.0,80.0);
	float damping = exp(-0.88*t)*(1.0-smoothstep(3.1,4.1,t));
	float a = -0.171*sin(t*5.12)*damping;
	vec2 local = pivot + spin(p-pivot,-a);
	// Behind the original casting are the opening, its dark upright and one chain.
	vec3 stone = sample_plate(vec2(485.0+mod(p.x,7.0),123.0+mod(p.y,34.0)));
	vec3 sky = mix(vec3(0.405,0.39,0.41), vec3(0.235,0.27,0.34),smoothstep(105.0,220.0,p.y));
	sky = mix(sky,sample_plate(vec2(442.0+mod(p.x,14.0),242.0+mod(p.y,12.0))),0.34);
	float chain = (1.0-smoothstep(0.0,1.7,abs(p.x-472.5+0.8*sin(p.y*0.7))));
	vec3 opening = mix(sky*(1.0-0.77*chain),stone,smoothstep(475.0,482.0,p.x));
	vec3 rgb = mix(sample_plate(p),opening,max(casting(p),striker(p)));
	vec2 uv = vec2(370.0+abs(local.x-370.0),local.y);
	uv.y -= max(370.0-local.x,0.0)*smoothstep(170.0,206.0,local.y)*(1.0-smoothstep(212.0,224.0,local.y))*0.24;
	vec3 bronze = sample_plate(uv);
	bronze *= mix(0.46,1.0,smoothstep(351.0,371.0,local.x));
	// Hide the painted bob inside the aperture before drawing its pendulum.
	bronze = mix(bronze,sample_plate(vec2(403.0+mod(uv.x,4.0),uv.y)),striker(uv));
	float glint = oval((uv-vec2(464.0+55.0*a,194.0))/vec2(28.0,55.0));
	bronze += vec3(0.46,0.26,0.09)*glint*impulse*(0.23+bronze.r);
	rgb = mix(rgb,bronze,casting(local));
	vec2 pin = vec2(422.0,208.0);
	float lag = (0.61*sin(5.12*t)-0.24*sin(8.6*t))*damping;
	vec2 drop = pin+spin(local-pin,-lag);
	return mix(rgb,sample_plate(drop),striker(drop));
}

vec3 drape(vec2 p, vec2 origin, float t, float gust) {
	vec2 q = p-origin;
	float fall = smoothstep(2.0,160.0,q.y);
	float rim = (1.0-smoothstep(24.0,41.0,abs(q.x)))*(1.0-smoothstep(170.0,203.0,q.y));
	float phase = 2.54*t-q.y*0.037+q.x*0.029;
	float bend = sin(phase)+0.48*sin(phase*1.57-t*0.77);
	vec2 cloth = p+fall*rim*vec2(4.2*bend-7.7*gust,2.2*cos(phase)-3.5*gust);
	vec3 rgb = sample_plate(cloth);
	float red = smoothstep(0.014,0.09,rgb.r-rgb.g);
	return rgb*(1.0+red*fall*rim*(0.16*bend+0.48*gust));
}

void fragment() {
	vec2 p = UV*vec2(1280.0,720.0);
	float t = max(0.0,age);
	float impulse = smoothstep(0.0,0.13,t)*(1.0-smoothstep(0.17,1.34,t));
	vec3 rgb = sample_plate(p);
	if (p.x<320.0) {
		rgb = drape(p,vec2(268.0,15.0),elapsed,impulse);
	} else if (p.x>551.0 && p.x<664.0) {
		rgb = drape(p,vec2(611.0,55.0),elapsed+0.58,impulse);
	} else if (p.x<548.0 && p.x>=366.0 && p.y>89.0 && p.y<270.0 && age>=0.0 && age<4.1) {
		float fade = smoothstep(0.0,0.078,t)*(1.0-smoothstep(2.7,4.1,t));
		rgb = mix(rgb,iron(p,t,impulse),fade);
	} else if (p.x>845.0) {
		// Slow moving cloud edges pass over existing highlights in the west.
		float veil = oval((p-vec2(1032.0,130.0))/vec2(172.0,86.0));
		float cloud = sin(p.y*0.132+p.x*0.018-elapsed*0.71+sin(p.x*0.035-elapsed*0.53));
		rgb *= 1.0+veil*(cloud*0.119+0.16*impulse);
	}
	COLOR = vec4(rgb,1.0);
}
