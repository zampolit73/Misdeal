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
	if (subject == 27) {
		// The finger follows a row of the ledger. The customer leans in a beat later.
		float u = cue(t*.302);
		q += reach(p,vec2(251.,164.),vec2(302.,184.),24.,vec2(8.5,-1.)*u);
		q += hinge(p,vec2(282.,145.),vec2(281.,111.),vec2(32.,44.),.14*u);
		q += hinge(p,vec2(166.,155.),vec2(190.,91.),vec2(48.,52.),.113*cue(t*.302-.11));
		q += hinge(p,vec2(370.,184.),vec2(377.,160.),vec2(13.,29.),.15*wind);
		q += water(p,t)*soft(p,34.,116.,53.,17.);
		light += .51*current(p,t,SKY)*soft(p,38.,118.,55.,23.);
		light += .51*glimmer(ink,p,vec2(297.,187.),vec2(49.,18.),t*.302,SUN);
	} else if (subject == 30) {
		// Draw the curtain to the left and expose the crossbow. Pin the canopy.
		float u = pulse(fract(t*.28),.07,.26,.56,.88);
		float cloth = smoothstep(278.,322.,p.x)*(1.-smoothstep(342.,415.,p.x))*
			smoothstep(28.,84.,p.y)*(1.-smoothstep(156.,260.,p.y));
		q.x += 18.*u*cloth;
		q.y += 3.*u*cloth;
		q += drape(p-vec2(358.,209.),vec2(63.,89.),t)*.81;
		q += hinge(p,vec2(432.,159.),vec2(394.,144.),vec2(42.,35.),.091*u);
		light += glimmer(ink,p,vec2(400.,141.),vec2(39.,23.),t*.28+.12,SKY)*u;
		light += .38*current(p,t,SUN)*soft(p,182.,149.,72.,23.);
	}
	COLOR = vec4(grade_road(sample_print(TEXTURE,mix(p,q,power)), light, p,t,power),1.);
}
