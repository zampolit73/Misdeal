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
	if (subject == 31) {
		// The guard reaches after the runner. The sack bobs against the shoulder.
		float u = cue(t*.39);
		q += reach(p,vec2(200.,123.),vec2(269.,106.),22.,vec2(9.,-5.)*u);
		q += hinge(p,vec2(161.,221.),vec2(156.,161.),vec2(40.,56.),.126*u);
		q += hinge(p,vec2(325.,194.),vec2(325.,113.),vec2(78.,63.),.058*sin(4.91*t));
		q.y += 4.*sin(9.82*t)*soft(p,327.,105.,52.,36.);
		light += glimmer(ink,p,vec2(146.,164.),vec2(29.,47.),.36*t,SKY);
		light += leaves(p,vec2(295.,1.),t,1.,123.)*.84;
	} else if (subject == 32) {
		// He points down at the split axle. The seated driver lowers his head.
		float u = cue(t*.342);
		q += reach(p,vec2(282.,94.),vec2(251.,145.),21.,vec2(7.,11.)*u);
		q += hinge(p,vec2(307.,103.),vec2(313.,61.),vec2(36.,38.),-.121*u);
		q += hinge(p,vec2(116.,129.),vec2(132.,102.),vec2(30.,34.),.176*cue(t*.342-.12));
		light += leaves(p,vec2(47.,9.),t,1.,129.);
		light += glimmer(ink,p,vec2(240.,166.),vec2(29.,24.),t*.3,SUN)*.49;
	} else if (subject == 33) {
		// The sentry sights along a pike. A thin draft tugs on the strip under the seal.
		float u = cue(.34*t);
		vec2 grip = vec2(109.,139.);
		q += (turn(p-grip,-.1*u)-(p-grip))*limb(p,vec2(97.,148.),vec2(173.,112.),19.);
		q += hinge(p,vec2(88.,124.),vec2(84.,96.),vec2(26.,27.),.138*u);
		q += drape(p-vec2(38.,136.),vec2(12.,34.),t);
		light += plume(p,vec2(325.,102.),vec2(-72.,90.),t*.54,ASH,27.)*.62;
		light += leaves(p,vec2(376.,8.),t,-1.,90.)*.86;
		light += glimmer(ink,p,vec2(152.,122.),vec2(26.,22.),.42*t,SKY);
	} else if (subject == 34) {
		// The loose edge of the white flag responds before the horse.
		vec2 d = p-vec2(146.,76.);
		float free_end = smoothstep(1.,26.,-d.x);
		q += vec2(2.6*wind,5.2*sin(4.6*t-.13*d.x))*free_end*soft(p,128.,84.,26.,30.);
		q += hinge(p,vec2(404.,106.),vec2(417.,139.),vec2(29.,50.),.18*cue(t*.316));
		q += reach(p,vec2(281.,134.),vec2(305.,117.),17.,vec2(6.,-8.)*cue(t*.37));
		light += light_at(p-vec2(98.,76.),24.,t)*.62;
		light += leaves(p,vec2(171.,8.),t,1.,82.);
	} else if (subject == 35) {
		// The shield comes up as a gust lifts the fire.
		float u = cue(.36*t);
		q += hinge(p,vec2(225.,189.),vec2(222.,112.),vec2(54.,86.),.105*u);
		q += drape(p-vec2(164.,182.),vec2(43.,53.),t);
		q.x += 5.*wind*soft(p,38.,97.,38.,51.);
		light += coal(p-vec2(31.,103.),1.42,t)+coal(p-vec2(79.,209.),.81,t+1.8);
		light += plume(p,vec2(45.,110.),vec2(-68.,114.),t,ASH,63.)*.71;
		light += ink*vec3(.79,.31,.06)*soft(p,115.,114.,155.,166.)*flick(t);
	} else if (subject == 36) {
		// The prisoner at the door peers out. The watchman turns towards the rail.
		float u = cue(.32*t);
		q += hinge(p,vec2(268.,183.),vec2(270.,141.),vec2(28.,37.),-.114*u);
		q += hinge(p,vec2(137.,159.),vec2(142.,122.),vec2(21.,31.),.165*cue(t*.32-.13));
		q += drape(p-vec2(101.,88.),vec2(72.,30.),t);
		float pool = soft(p,166.,214.,84.,23.);
		q += pool*water(p,t);
		light += current(p,t,SKY)*pool;
		light += plume(p,vec2(228.,65.),vec2(-52.,70.),t*.72,ASH,22.);
		light += leaves(p,vec2(354.,4.),t,-1.,74.)*.6;
	} else if (subject == 37) {
		// A collector beckons once and the other hand draws back.
		float u = cue(t*.353);
		q += reach(p,vec2(299.,159.),vec2(245.,202.),32.,vec2(-13.,5.)*u);
		q += reach(p,vec2(146.,220.),vec2(181.,194.),27.,vec2(-10.,7.)*cue(t*.353-.081));
		q += hinge(p,vec2(339.,150.),vec2(332.,95.),vec2(54.,53.),-.097*u);
		light += glimmer(ink,p,vec2(247.,240.),vec2(28.,10.),t*.39,SUN);
		light += wink(p-vec2(242.,237.),t*.353-.027)*.65;
	} else if (subject == 38) {
		// The sentry raises his head. A light from the gate moves across the road.
		float u = cue(t*.355);
		q += hinge(p,vec2(341.,71.),vec2(343.,46.),vec2(21.,22.),.14*u);
		q += drape(p-vec2(202.,101.),vec2(17.,47.),t);
		q += hinge(p,vec2(108.,159.),vec2(111.,132.),vec2(18.,33.),.079*sin(t*4.1));
		light += light_at(p-vec2(150.,112.),23.,t);
		light += leaves(p,vec2(29.,11.),t,1.,156.);
		light += ink*SUN*soft(p,140.+29.*wind,172.,58.,23.)*.34;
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
	} else if (subject == 40) {
		// A nod, slack in the leather and a small sideways toss of the head.
		float u = cue(.359*t);
		q += hinge(p,vec2(164.,171.),vec2(148.,226.),vec2(48.,60.),.153*u);
		q += reach(p,vec2(202.,111.),vec2(196.,122.),19.,vec2(-5.,6.)*u);
		q += hinge(p,vec2(219.,127.),vec2(218.,96.),vec2(27.,32.),-.1*cue(t*.359-.07));
		q += drape(p-vec2(186.,39.),vec2(66.,33.),t)*.53;
		light += light_at(p-vec2(55.,51.),25.,t)*.53;
		light += leaves(p,vec2(355.,12.),t,-1.,100.)*.74;
	} else if (subject == 41) {
		// Innkeeper calls the next family forward. Firelight crosses the threshold.
		float u = cue(.318*t);
		q += reach(p,vec2(115.,105.),vec2(135.,119.),16.,vec2(7.,-7.)*u);
		q += hinge(p,vec2(240.,150.),vec2(236.,99.),vec2(25.,33.),-.112*cue(.318*t-.09));
		q += drape(p-vec2(271.,152.),vec2(34.,46.),t)*.5;
		light += light_at(p-vec2(85.,73.),33.,t)+.59*light_at(p-vec2(194.,107.),41.,t*.71);
		light += ink*HONEY*soft(p,124.,185.,97.,66.)*(.37+.6*flick(t));
		light += leaves(p,vec2(292.,7.),t,1.,105.)*.62;
	} else if (subject == 42) {
		// The rope straightens progressively from the craftsman's hands.
		float pull = pulse(fract(t*.33),.12,.28,.55,.86);
		float u = clamp((p.x-218.)/101.,0.,1.);
		float y = mix(131.,163.,u)+4.*sin(PI*u);
		float mask = (1.-smoothstep(2.,13.,abs(p.y-y)))*sin(PI*u);
		q.y += 5.*pull*mask;
		q += reach(p,vec2(320.,188.),vec2(312.,164.),13.,vec2(5.,4.)*pull);
		q += hinge(p,vec2(322.,187.),vec2(328.,165.),vec2(22.,33.),.124*pull);
		q += water(p,t)*soft(p,151.,217.,71.,25.);
		light += current(p,t,SUN)*soft(p,154.,219.,94.,22.)*.72;
		light += leaves(p,vec2(51.,6.),t,1.,112.);
	} else if (subject == 43) {
		// A false pass held up to the lantern. The second guard raises his chin.
		float u = cue(t*.34);
		q += hinge(p,vec2(106.,129.),vec2(128.,72.),vec2(38.,45.),-.132*u);
		q += hinge(p,vec2(163.,133.),vec2(163.,84.),vec2(31.,41.),-.119*cue(t*.34-.08));
		q += hinge(p,vec2(253.,128.),vec2(251.,100.),vec2(22.,24.),.106*wind);
		light += light_at(p-vec2(338.,41.),42.,t);
		light += glimmer(ink,p,vec2(132.,69.),vec2(18.,23.),t*.34+.08,SUN)*.51;
	} else if (subject == 44) {
		// Signal, closing ranks, then recoil from the near crossbow.
		float u = fract(.334*t);
		float up = pulse(u,.04,.23,.58,.83);
		q += reach(p,vec2(301.,112.),vec2(302.,74.),18.,vec2(7.,-8.)*up);
		q += hinge(p,vec2(127.,197.),vec2(130.,152.),vec2(35.,48.),.137*up);
		q += reach(p,vec2(369.,168.),vec2(416.,143.),26.,vec2(-8.,-3.)*pulse(u,.47,.50,.6,.78));
		q += drape(p-vec2(323.,187.),vec2(35.,51.),t)*.58;
		light += glimmer(ink,p,vec2(171.,147.),vec2(86.,45.),t*.334+.21,SKY);
		light += current(p,t,SKY)*soft(p,245.,218.,56.,19.)*.67;
	} else if (subject == 45) {
		// Last offer: Gart extends an open palm and waits. The traveller looks away.
		float u = pulse(fract(.298*t),.06,.28,.61,.86);
		q += reach(p,vec2(278.,137.),vec2(307.,114.),18.,vec2(6.,-10.)*u);
		q += hinge(p,vec2(262.,171.),vec2(268.,109.),vec2(24.,28.),.131*u);
		q += drape(p-vec2(240.,182.),vec2(27.,62.),t)*.7;
		q += hinge(p,vec2(365.,143.),vec2(361.,111.),vec2(20.,28.),-.123*cue(t*.298-.16));
		light += light_at(p-vec2(377.,91.),21.,t)+light_at(p-vec2(432.,87.),22.,t+1.);
		light += leaves(p,vec2(87.,4.),t,1.,128.)*.54;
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
