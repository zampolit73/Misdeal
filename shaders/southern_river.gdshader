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
	if (subject == 16) {
		// A demand for coin, palm first. The farmer bows a moment later.
		float u = cue(.335*t);
		q += reach(p,vec2(175.,168.),vec2(207.,173.),23.,vec2(9.,-10.)*u);
		q += hinge(p,vec2(252.,140.),vec2(246.,112.),vec2(33.,37.),-.16*cue(t*.335-.095));
		q += drape(p-vec2(317.,51.),vec2(87.,40.),t)*.5;
		light += light_at(p-vec2(49.,59.),43.,t)+glimmer(ink,p,vec2(130.,190.),vec2(40.,20.),t*.37,SUN)*.49;
	} else if (subject == 17) {
		// The sentry brings two fingers to his lips, lantern behind him.
		float u = cue(.347*t);
		q += reach(p,vec2(164.,159.),vec2(153.,84.),22.,vec2(4.,8.)*(1.-u));
		q += hinge(p,vec2(111.,93.),vec2(112.,48.),vec2(53.,58.),.065*u);
		q += drape(p-vec2(82.,146.),vec2(49.,65.),t)*.69;
		light += shower(p,t,.115)*.82 + light_at(p-vec2(52.,57.),49.,t);
		light += current(p,t,SKY)*soft(p,315.,168.,44.,33.)*.51;
	} else if (subject == 18) {
		// Tension travels down the trip line before the jaw lifts.
		float u = pulse(fract(t*.315),.17,.23,.32,.63);
		float k = clamp((p.x-54.)/335.,0.,1.);
		float line_y = mix(136.,121.,k)+96.*k*(1.-k);
		q.y += 8.4*sin(PI*k)*u*(1.-smoothstep(3.,17.,abs(p.y-line_y)));
		q += hinge(p,vec2(308.,241.),vec2(320.,218.),vec2(46.,26.),-.19*pulse(fract(t*.315),.205,.24,.34,.62));
		q += hinge(p,vec2(130.,131.),vec2(128.,83.),vec2(40.,51.),.088*u);
		light += glimmer(ink,p,vec2(329.,211.),vec2(39.,22.),t*.315+.23,SKY);
		light += shower(p,t,.11)*.5;
	} else if (subject == 19) {
		// Follow the suspect from cover. Keep the notches in the pine anchored.
		float u = cue(.32*t);
		q += hinge(p,vec2(44.,172.),vec2(55.,84.),vec2(48.,53.),.087*u);
		q += reach(p,vec2(56.,183.),vec2(103.,183.),28.,vec2(7.,-9.)*u);
		light += glimmer(ink,p,vec2(111.,186.),vec2(13.,32.),t*.49,SKY);
		light += breath(vec3(0.),p,vec2(308.,112.),vec2(112.,54.),SKY,t,.48);
		light += leaves(p,vec2(250.,8.),t,1.,120.)*.65;
	} else if (subject == 20) {
		// Poker touches the fire; the trailing sparks are delayed.
		float u = cue(.342*t);
		q += reach(p,vec2(123.,150.),vec2(151.,174.),17.,vec2(8.,6.)*u);
		q += hinge(p,vec2(113.,168.),vec2(136.,117.),vec2(31.,49.),.088*u);
		q += drape(p-vec2(239.,83.),vec2(67.,48.),t*.82)*.65;
		light += coal(p-vec2(163.,219.),.78,t);
		light += cinders(p-vec2(163.,215.),t,1.07,HONEY)*cue(t*.342-.12);
		light += plume(p,vec2(164.,216.),vec2(-22.,122.),t,ASH,32.)*.67;
	} else if (subject == 21) {
		// A last look over the shoulder. Preserve the silhouettes against the pass.
		float u = cue(t*.36);
		q += hinge(p,vec2(255.,151.),vec2(267.,92.),vec2(32.,47.),.116*u);
		q += reach(p,vec2(270.,108.),vec2(282.,136.),17.,vec2(-4.,-8.)*u);
		q += drape(p-vec2(107.,144.),vec2(43.,46.),t)*.58;
		light += coal(p-vec2(182.,173.),.75,t);
		light += ink*HONEY*soft(p,179.,144.,122.,78.)*flick(t);
		light += plume(p,vec2(183.,166.),vec2(-35.,121.),t,ASH,22.)*.74;
	} else if (subject == 22) {
		// The cliff marksman's bolt raises pale grit near the road.
		float u = fract(.351*t);
		float kick = pulse(u,.29,.32,.4,.63);
		q += reach(p,vec2(67.,43.),vec2(103.,24.),22.,vec2(-5.,-2.)*kick);
		q += hinge(p,vec2(389.,199.),vec2(384.,141.),vec2(38.,56.),-.073*cue(.35*t));
		vec2 bolt = p-mix(vec2(112.,25.),vec2(215.,216.),clamp((u-.31)*5.,0.,1.));
		light += SUN*.76*limb(bolt,vec2(-11.,-22.),vec2(0.),1.56)*pulse(u,.31,.33,.49,.51);
		light += plume(p,vec2(216.,224.),vec2(-64.,62.),t*1.5,vec3(.91,.88,.78),55.)*pulse(u,.49,.59,.67,.96);
		light += leaves(p,vec2(281.,1.),t,-1.,144.)*.42;
	} else if (subject == 23) {
		// Scribe counts strokes before the debtor steps closer.
		float s = cue(.336*t);
		vec2 nib = vec2(319.,174.);
		q += reach(p,vec2(341.,182.),nib,17.,vec2(7.*s,2.*sin(14.*t)));
		q += hinge(p,vec2(335.,178.),vec2(333.,130.),vec2(38.,46.),-.115*s);
		q += hinge(p,vec2(179.,163.),vec2(188.,83.),vec2(27.,49.),.069*cue(t*.336-.07));
		light += glimmer(ink,p,vec2(311.,178.),vec2(44.,17.),t*.33,SUN)*.42;
		light += leaves(p,vec2(69.,36.),t,-1.,70.)*.66;
	} else if (subject == 24) {
		// Three distinct knocks. The sentry above turns at the third.
		float u = fract(.302*t);
		float knock = pulse(u,.05,.14,.15,.23)+pulse(u,.27,.36,.37,.45)+pulse(u,.49,.58,.59,.68);
		q += reach(p,vec2(377.,158.),vec2(352.,164.),18.,vec2(-8.,2.)*knock);
		q += hinge(p,vec2(119.,101.),vec2(126.,59.),vec2(30.,42.),.14*pulse(u,.56,.75,.79,.98));
		light += plume(p,vec2(342.,183.),vec2(12.,33.),t,vec3(.94,.77,.57),22.)*knock;
		light += leaves(p,vec2(211.,40.),t,1.,96.)*.56;
	} else if (subject == 25) {
		// The contractor indicates a tool. The older man's head follows the gesture.
		float u = cue(t*.337);
		q += reach(p,vec2(278.,97.),vec2(299.,79.),17.,vec2(8.,-6.)*u);
		q += hinge(p,vec2(341.,91.),vec2(342.,58.),vec2(28.,34.),.148*cue(.337*t-.092));
		light += glimmer(ink,p,vec2(387.,82.),vec2(46.,27.),.37*t,SKY);
		light += leaves(p,vec2(79.,4.),t,1.,77.)*.53;
	} else if (subject == 26) {
		// The pin remains at x=225 while the two pans oppose each other.
		float a = .085*sin(3.57*t)*(.68+.32*cos(1.7*t));
		vec2 d = p-vec2(224.,84.);
		q += (turn(d,-a)-d)*soft(p,224.,84.,57.,12.);
		float pans = soft(p,193.,133.,31.,58.)+soft(p,257.,132.,31.,56.);
		q.y -= sign(d.x)*32.*a*pans;
		q += reach(p,vec2(126.,130.),vec2(179.,117.),21.,vec2(6.,2.)*wind);
		light += glimmer(ink,p,vec2(217.,217.),vec2(46.,29.),t*.41,SUN)*.57;
		light += current(p,t,SKY)*soft(p,278.,69.,48.,19.)*.53;
	} else if (subject == 27) {
		// The finger follows a row of the ledger. The customer leans in a beat later.
		float u = cue(t*.302);
		q += reach(p,vec2(251.,164.),vec2(302.,184.),24.,vec2(8.5,-1.)*u);
		q += hinge(p,vec2(282.,145.),vec2(281.,111.),vec2(32.,44.),.14*u);
		q += hinge(p,vec2(166.,155.),vec2(190.,91.),vec2(48.,52.),.113*cue(t*.302-.11));
		q += hinge(p,vec2(370.,184.),vec2(377.,160.),vec2(13.,29.),.15*wind);
		q += water(p,t)*soft(p,34.,116.,53.,17.);
		light += .51*current(p,t,SKY)*soft(p,38.,118.,55.,23.);
		light += .51*glimmer(ink,p,vec2(297.,187.),vec2(49.,18.),t*.302,SUN);
	} else if (subject == 28) {
		// The healer pulls the sheet to the shoulders. The quay is still.
		float u = cue(t*.293);
		q += hinge(p,vec2(241.,172.),vec2(252.,125.),vec2(27.,38.),.141*u);
		q += reach(p,vec2(243.,139.),vec2(266.,154.),15.,vec2(6.,-6.)*u);
		q.y += 4.*u*soft(p,286.,164.,31.,14.);
		float quay = soft(p,295.,242.,146.,53.);
		q += water(p,t)*quay;
		light += current(p,t,SKY)*quay+reflection(p-vec2(184.,207.),t,HONEY)*.6;
		light += light_at(p-vec2(176.,95.),35.,t)+light_at(p-vec2(112.,91.),35.,t+1.1);
	} else if (subject == 29) {
		// The red sail fills before the courier crosses the swaying plank.
		float u = sin(t*5.4);
		q += drape(p-vec2(112.,44.),vec2(106.,83.),t*.81);
		q.y += 4.6*u*soft(p,277.,160.,51.,47.);
		q += hinge(p,vec2(274.,173.),vec2(275.,132.),vec2(25.,39.),.12*wind);
		q += drape(p-vec2(251.,150.),vec2(27.,18.),t);
		float flow = soft(p,280.,244.,68.,48.);
		q += water(p,t)*flow;
		light += current(p,t,SUN)*flow+reflection(p-vec2(274.,200.),t,HONEY)*.68;
		light += light_at(p-vec2(268.,109.),36.,t*.21)*.26;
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
