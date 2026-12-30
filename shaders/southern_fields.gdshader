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
	if (subject == 1) {
		// The runaway peeks from behind the broken axle. Cloth trails the gust.
		float u = cue(t*.344);
		q += reach(p,vec2(32.,193.),vec2(57.,155.),20.,vec2(4.,-6.)*u);
		q += drape(p-vec2(161.,132.),vec2(46.,37.),t)*.68;
		light += plume(p,vec2(157.,51.),vec2(-82.,69.),t*.65,ASH,33.);
		light += leaves(p,vec2(71.,6.),t,1.,129.);
		light += .54*current(p,t,SKY)*soft(p,334.,179.,32.,54.);
	} else if (subject == 2) {
		// The shield braces, then the arbalester shoots and absorbs the recoil.
		float u = fract(t*.339);
		float kick = pulse(u,.38,.42,.49,.66);
		q += hinge(p,vec2(182.,191.),vec2(211.,121.),vec2(40.,83.),.095*pulse(u,.02,.27,.61,.94));
		q += reach(p,vec2(272.,134.),vec2(323.,108.),38.,vec2(-6.,-3.)*kick);
		q += hinge(p,vec2(90.,150.),vec2(128.,202.),vec2(64.,64.),-.126*wind);
		light += glimmer(ink,p,vec2(122.,199.),vec2(47.,48.),t*.34,SKY);
		vec2 bolt = p-vec2(372.+820.*(u-.38),109.-23.*(u-.38));
		light += vec3(.83,.69,.51)*limb(bolt,vec2(-31.,0.),vec2(0.,0.),1.5)*pulse(u,.374,.39,.5,.54);
	} else if (subject == 3) {
		// Blades glint low behind the thorns. The two men move out of time.
		q += hinge(p,vec2(87.,157.),vec2(93.,111.),vec2(59.,58.),.127*cue(t*.313));
		q += hinge(p,vec2(186.,192.),vec2(183.,144.),vec2(58.,54.),.143*cue(t*.313-.09));
		q += drape(p-vec2(353.,111.),vec2(46.,28.),t)*.52;
		light += glimmer(ink,p,vec2(263.,229.),vec2(14.,36.),t*.47,SKY);
		light += .17*breath(vec3(0.),p,vec2(302.,88.),vec2(177.,39.),SKY,t,.94);
	} else if (subject == 4) {
		// Loose plank turns around the nail at the fork.
		q += hinge(p,vec2(247.,103.),vec2(234.,99.),vec2(43.,21.),.19*wind);
		q += hinge(p,vec2(131.,223.),vec2(146.,158.),vec2(49.,51.),.13*cue(t*.33));
		q += hinge(p,vec2(167.,211.),vec2(178.,139.),vec2(15.,62.),.063*sin(t*2.4));
		light += leaves(p,vec2(36.,35.),t,1.,156.);
		light += current(p,t,SKY)*.36*soft(p,314.,212.,39.,44.);
	} else if (subject == 5) {
		// Wheel rocks about the hub. Keep the curb and signpost anchored.
		vec2 d = p-vec2(308.,147.);
		vec2 ratio = vec2(1.74,1.);
		float pull = cue(.342*t);
		q += (turn(d*ratio,-.33*pull)/ratio-d)*(1.-smoothstep(36.,60.,length(d*ratio)));
		q += hinge(p,vec2(277.,157.),vec2(293.,79.),vec2(38.,61.),.107*pull);
		light += glimmer(ink,p,vec2(106.,212.),vec2(65.,25.),t*.39,SUN);
		light += .35*light_at(p-vec2(365.,48.),58.,t*.27);
	} else if (subject == 6) {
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
	} else if (subject == 7) {
		// The sack comes down into waiting hands. Keep the tabletop still.
		float u = cue(.308*t);
		vec2 delta = vec2(-9.,7.)*u;
		float sack = soft(p,204.,127.,48.,54.);
		q -= delta*sack;
		q += (1.-sack)*(reach(p,vec2(247.,104.),vec2(199.,91.),23.,delta)
			+ reach(p,vec2(263.,146.),vec2(211.,151.),28.,delta));
		q += reach(p,vec2(112.,196.),vec2(154.,161.),25.,vec2(9.,-6.)*cue(.308*t-.064));
		light += glimmer(ink,p,vec2(200.,127.),vec2(32.,41.),.308*t+.16,SUN)*.42;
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
	} else if (subject == 9) {
		// The smith turns a buckle to catch the forge light.
		float test = sin(t*3.4);
		q += hinge(p,vec2(182.,151.),vec2(202.,131.),vec2(34.,28.),.19*test);
		q += hinge(p,vec2(164.,90.),vec2(163.,57.),vec2(36.,47.),.1*cue(.31*t));
		q += hinge(p,vec2(349.,54.),vec2(350.,59.),vec2(25.,25.),.09*wind);
		light += glimmer(ink,p,vec2(205.,129.),vec2(21.,21.),t*.54,SKY);
		light += coal(p-vec2(36.,162.),.83,t);
		light += ink*HONEY*.62*flick(t)*soft(p,89.,146.,109.,118.);
	} else if (subject == 10) {
		// The cord tightens, wrist first, across a rolled blanket.
		float tie = pulse(fract(t*.381),.12,.27,.55,.84);
		q += reach(p,vec2(278.,151.),vec2(322.,181.),21.,vec2(-8.,-6.)*tie);
		q += reach(p,vec2(330.,148.),vec2(342.,174.),17.,vec2(5.,-6.)*tie);
		q.y += 2.8*tie*soft(p,330.,205.,16.,36.);
		q += hinge(p,vec2(274.,128.),vec2(290.,82.),vec2(49.,45.),-.098*tie);
		light += light_at(p-vec2(185.,70.),36.,t)+ink*HONEY*flick(t)*soft(p,164.,115.,55.,106.)*.28;
	} else if (subject == 11) {
		// The millstone is silent. Moving dust and a door ring reveal the draft.
		q += hinge(p,vec2(424.,70.),vec2(425.,95.),vec2(22.,37.),.29*sin(t*3.42));
		q += hinge(p,vec2(336.,172.),vec2(331.,139.),vec2(25.,29.),-.11*cue(.3*t));
		vec2 beam = p-vec2(283.,149.);
		beam.x += beam.y*.57;
		float ray = band(beam,vec2(36.,95.));
		light += SUN*ray*(.086+.036*wind+.44*smoothstep(.86,.99,grain(p*.38-vec2(.9,2.4)*t)));
		light += light_at(p-vec2(301.,96.),28.,t*.39)*.34;
	} else if (subject == 12) {
		// Water behind the watchman. Shoulders maintain the stock at cheek height.
		float u = pulse(fract(t*.366),.31,.36,.43,.64);
		q += reach(p,vec2(176.,96.),vec2(228.,82.),29.,vec2(-7.,-3.)*u);
		float water_zone = soft(p,325.,175.,112.,26.)+soft(p,65.,225.,57.,50.);
		q += water(p,t)*water_zone;
		vec2 fall = p-vec2(72.,178.);
		float jet = band(fall,vec2(29.,42.));
		q.y -= jet*5.*sin(.27*p.x+t*12.);
		light += SKY*jet*grain(vec2(p.x*.29,p.y*.053-6.4*t))*.48;
		light += current(p,t,SKY)*water_zone+reflection(p-vec2(293.,174.),t,SUN)*.55;
		light += ripple(p-vec2(82.,221.),t*.83,SKY,46.);
	} else if (subject == 13) {
		// A thin spill of flour lifts from the opened sack across the tracks.
		q += hinge(p,vec2(55.,232.),vec2(56.,171.),vec2(28.,44.),.1*cue(t*.34));
		q += hinge(p,vec2(82.,209.),vec2(95.,163.),vec2(12.,63.),.065*wind);
		float trail = soft(p,280.,181.,90.,23.);
		light += vec3(.91,.85,.72)*trail*fog(p,t*1.7)*(.31+.24*wind);
		light += glimmer(ink,p,vec2(89.,159.),vec2(15.,22.),t*.39,SKY);
		light += current(p,t,SKY)*soft(p,76.,124.,67.,22.);
		light += leaves(p,vec2(21.,15.),t,1.,103.)*.67;
	} else if (subject == 14) {
		// The tied boat nods around its bow. The line stays fast to the bollard.
		float roll = sin(t*2.46);
		vec2 boat = p-vec2(336.,185.);
		float hull = band(turn(boat,.28),vec2(87.,47.));
		q += (turn(p-vec2(277.,184.),-.061*roll)-(p-vec2(277.,184.)))*hull;
		float river = soft(p,355.,153.,164.,65.)+soft(p,277.,217.,46.,51.);
		q += water(p,t)*river*(1.-hull);
		light += current(p,t,SKY)*river*(1.-hull);
		light += plume(p,vec2(189.,111.),vec2(28.,98.),t,vec3(.73,.66,.56),36.);
		light += ripple(p-vec2(330.,217.),t*.52,SUN,57.);
	} else if (subject == 15) {
		// Foam pours out of the sluice. The winch gives a quarter turn.
		vec2 d = p-vec2(67.,166.);
		vec2 ratio = vec2(1.27,1.);
		q += (turn(d*ratio,-.46*cue(t*.317))/ratio-d)*(1.-smoothstep(24.,49.,length(d*ratio)));
		float flow = soft(p,292.,233.,131.,71.);
		q += 1.7*water(p,t*1.5)*flow;
		light += current(p,t*2.,SKY)*flow+shower(p,t,.13)*.62;
		light += light_at(p-vec2(100.,113.),44.,t);
		light += ripple(p-vec2(281.,176.),t*.78,SKY,90.);
	}
	COLOR = vec4(grade_road(sample_print(TEXTURE,mix(p,q,power)), light, p,t,power),1.);
}
