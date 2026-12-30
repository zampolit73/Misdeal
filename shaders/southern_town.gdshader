shader_type canvas_item;
render_mode unshaded;
#include "res://shaders/southern_motion.gdshaderinc"

void fragment() {
	vec2 p = UV*FRAME;
	float power = .71+.29*attention;
	float t = elapsed + float(subject)*.217;
	float wind = sin(2.31*t+.5*sin(1.7*t));
	vec2 q = p;
	vec3 light = vec3(0.);
	vec3 ink = texture(TEXTURE,UV).rgb;
	if (subject == 35) {
		// The shield comes up as a gust lifts the fire.
		float u = cue(.36*t);
		q += hinge(p,vec2(225.,189.),vec2(222.,112.),vec2(54.,86.),.105*u);
		q += drape(p-vec2(164.,182.),vec2(43.,53.),t);
		q.x += 5.*wind*soft(p,38.,97.,38.,51.);
		light += coal(p-vec2(31.,103.),1.42,t)+coal(p-vec2(79.,209.),.81,t+1.8);
		light += plume(p,vec2(45.,110.),vec2(-68.,114.),t,ASH,63.)*.71;
		light += ink*vec3(.79,.31,.06)*soft(p,115.,114.,155.,166.)*flick(t);
	} else if (subject == 39) {
		// Breath raises the mouth of the horn. Bell and hand pivot around the lips.
		float u = cue(.33*t);
		q += hinge(p,vec2(269.,73.),vec2(292.,44.),vec2(41.,56.),-.176*u);
		q += reach(p,vec2(317.,112.),vec2(294.,76.),22.,vec2(3.,-6.)*u);
		q.x -= 2.5*u*soft(p,258.,70.,13.,11.);
		q += reach(p,vec2(96.,209.),vec2(123.,185.),22.,vec2(3.,-11.)*cue(.33*t-.1));
		vec3 metal = sample_print(TEXTURE,q);
		light += .76*glimmer(metal,p,vec2(291.,36.),vec2(22.,36.),t*.33+.14,SUN)*smoothstep(.01,.12,metal.r-metal.b);
		light += light_at(p-vec2(171.,85.),24.,t);
		light += leaves(p,vec2(381.,12.),t,-1.,81.)*.65;
	} else if (subject == 46) {
		// Gart turns his wrist, cloak follows. Torchlight comes through the gate.
		float u = cue(.294*t);
		q += hinge(p,vec2(141.,178.),vec2(156.,203.),vec2(31.,42.),-.242*u);
		q += reach(p,vec2(140.,147.),vec2(138.,180.),17.,vec2(4.,-3.)*u);
		q += hinge(p,vec2(157.,121.),vec2(160.,100.),vec2(19.,25.),.138*u);
		q += .49*drape(p-vec2(117.,185.),vec2(27.,61.),t-.14);
		q += hinge(p,vec2(201.,211.),vec2(210.,169.),vec2(23.,57.),.061*wind);
		float gate = soft(p,311.,93.,17.,22.);
		q.y += gate*5.*cue(t*.294-.16);
		light += .72*light_at(p-vec2(50.,113.),44.,t)+.68*light_at(p-vec2(310.,99.),41.,t*.74);
		light += glimmer(ink,p,vec2(163.,210.),vec2(25.,22.),.294*t+.1,SKY)*1.23;
		light += leaves(p,vec2(54.,16.),t,1.,104.)*.68;
	}
	COLOR = vec4(grade_road(sample_print(TEXTURE,mix(p,q,power)), light, p,t,power),1.);
}
