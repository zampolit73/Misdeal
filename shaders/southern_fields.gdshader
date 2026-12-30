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
	if (subject == 6) {
		// Loaf changes hands. Keep both wrists in contact until the baker lets go.
		float u = cue(t*.313);
		vec2 give = vec2(10.,-6.)*u;
		float loaf = soft(p,236.,151.,54.,32.);
		q -= give*loaf;
		q += (1.-loaf)*(reach(p,vec2(154.,163.),vec2(212.,155.),31.,give)
			+reach(p,vec2(302.,174.),vec2(259.,162.),26.,give));
		q += hinge(p,vec2(315.,128.),vec2(314.,103.),vec2(40.,44.),-.11*cue(.313*t-.082));
		q.x += 4.1*wind*soft(p,32.,223.,38.,91.);
		light += .65*glimmer(ink,p,vec2(236.,143.),vec2(43.,15.),t*.313,SUN);
	} else if (subject == 8) {
		// Lantern swings from the knuckles. Light runs through the puddle.
		float angle = .245*sin(t*3.43);
		vec2 lamp = vec2(122.,122.)+turn(vec2(7.,38.),angle);
		q += hinge(p,vec2(122.,122.),vec2(129.,156.),vec2(30.,46.),angle);
		q += hinge(p,vec2(278.,145.),vec2(286.,94.),vec2(40.,56.),.069*sin(t*4.2));
		q.y += 4.*sin(t*7.9)*soft(p,278.,85.,26.,22.);
		q += water(p,t)*soft(p,250.,174.,92.,32.);
		light += light_at(p-lamp,48.,t)+reflection(p-vec2(247.+12.*sin(t*2.42),161.),t,HONEY);
		light += .28*light_at(p-vec2(64.,48.),25.,t*.72);
	}
	COLOR = vec4(grade_road(sample_print(TEXTURE,mix(p,q,power)), light, p,t,power),1.);
}
