shader_type canvas_item;
render_mode unshaded;
#include "res://shaders/living_ink.gdshaderinc"

// A single rigid shaft along an authored line of fire. Vary direction and
// release time, never the length of the arrow as it crosses a painted body.
vec3 shaft(vec2 p, vec2 from, vec2 to, float phase, vec3 color) {
	float u = fract(phase);
	if (u>.28) { return vec3(0.); }
	vec2 dir = normalize(to-from);
	vec2 d = p-mix(from,to,u/.28);
	float x = dot(d,dir);
	float y = abs(dot(d,vec2(-dir.y,dir.x)));
	float head = pulse(x,-12.,-9.,-.8,1.)*(1.-smoothstep(.5-x*.31,1.3-x*.31,y));
	float trail = pulse(x,-91.,-33.,-2.,0.)*(1.-smoothstep(.3,1.58,y));
	float tail = pulse(x,-70.,-68.,-57.,-53.)*(1.-smoothstep(1.,3.1,y));
	return color*(trail*.88+.45*tail+head) + glow(d,color,6.,.51);
}

// A rigid cutout is needed here: broken windows must stay vertical as the
// rim moves. The two small strips exposed at the edge borrow adjacent stone.
float bronze(vec2 p) {
	float half_width = 19. + 9.*smoothstep(23.,74.,p.y) + 13.*smoothstep(63.,88.,p.y);
	float side = abs(p.x-242.);
	float rim = 89.+14.*sqrt(max(0.,1.-side*side/1681.));
	return (1.-smoothstep(half_width-.9,half_width+.9,side)) * pulse(p.y,11.,18.,rim-1.2,rim+1.);
}

vec3 scene(sampler2D source, vec2 p, float t, float k) {
	vec2 q = p;
	vec3 light = vec3(0.);
	float u = fract(t*.277);
	float slow = sin(t*2.15);
	float wind = sin(t*3.6+.68*sin(t*1.51));
	vec3 ink;
	if (subject == 0) { // Bone Crush. Wind-up, axe bite, small recoil.
		float hit = pulse(u,.09,.36,.4,.49)-.53*pulse(u,.436,.49,.54,.76);
		q += hinge(p,vec2(191.,198.),vec2(110.,144.),vec2(98.,118.),.15*hit*k);
		q += vec2(3.,7.)*hit*k*mask_at(p-vec2(228.,109.),vec2(88.,99.));
		ink = sample_print(source,q);
		light = strike(p-vec2(65.,174.),u-.485,HONEY);
		light += glow(p-vec2(70.,173.),HONEY,80.,.43*pulse(u,.47,.49,.52,.7));
		light += eyes(q-vec2(234.,99.),8.,CARMINE,.25+.3*abs(wind));
	} else if (subject == 1) { // Bone Ritual. Power runs from the outer ring inward.
		float summon = pulse(u,.06,.34,.53,.86);
		q += hinge(p,vec2(207.,111.),vec2(239.,88.),vec2(48.,53.),-.24*summon*k);
		q += vec2(0.,5.*summon*k)*(mask_at(p-vec2(108.,168.),vec2(60.,39.))
			+mask_at(p-vec2(327.,175.),vec2(87.,52.)));
		ink = sample_print(source,q);
		vec2 d = p-vec2(199.,209.);
		float ward = length(d*vec2(1.,3.8));
		float ring = exp(-.0036*pow(abs(ward-(1.-u)*205.),2.))*sin(PI*u);
		light = CARMINE*ring*(.18+1.24*smoothstep(.12,.62,ink.r))*smoothstep(155.,186.,p.y);
		light += glow(q-vec2(246.,71.),CARMINE,21.,summon);
		light += flame(p-vec2(74.,123.),1.18,t)+cinders(p-vec2(74.,121.),t,.87,HONEY);
		light += reflection(p-vec2(119.,226.),t,HONEY);
	} else if (subject == 2) { // Bone Swarm. Four different footfalls in shallow water.
		q += vec2(-3.*wind,5.2*wind)*k*band(p-vec2(150.,60.),vec2(87.,61.));
		q.y += 5.5*k*sin(4.11*t+1.8)*band(p-vec2(268.,56.),vec2(70.,61.));
		q += vec2(3.1*wind,5.3*sin(4.9*t))*k*band(p-vec2(185.,131.),vec2(91.,88.));
		q += vec2(-2.8*wind,3.6*cos(4.9*t))*k*band(p-vec2(323.,126.),vec2(76.,81.));
		q += water(p,t)*k*smoothstep(198.,247.,p.y);
		ink = sample_print(source,q);
		light = ripple(p-vec2(158.,245.),.78*t,ICE,105.)+ripple(p-vec2(299.,221.),.78*t+.37,ICE,81.);
		light += strike(p-vec2(181.,227.),.78*t+.09,ICE)*.62+strike(p-vec2(307.,217.),.78*t+.46,ICE)*.49;
		light += shower(p,t,-.16)*.55;
	} else if (subject == 3) { // Crypt Guard. The axe and its wrist have a common pivot.
		q += hinge(p,vec2(189.,117.),vec2(226.,164.),vec2(83.,86.),-.13*k*slow);
		q += sway(p-vec2(163.,146.),vec2(39.,87.),t)*k;
		q.y += 3.6*wind*k*mask_at(p-vec2(235.,56.),vec2(80.,69.));
		ink = sample_print(source,q);
		light = glimmer(ink,q,vec2(232.,181.),vec2(58.,55.),t*.51,ICE);
		light += eyes(q-vec2(256.5,28.7),3.1,CARMINE,.33+.26*slow);
		light += flame(p-vec2(110.,72.),.63,t)+flame(p-vec2(417.,105.),.62,t+.43);
		ink = breath(ink,p,vec2(221.,238.),vec2(218.,30.),vec3(.58,.48,.46),t*1.37,k);
	} else if (subject == 4) { // Cursed Armory. Steel rises and takes the furnace light.
		float heft = pulse(u,.05,.31,.49,.81);
		q += hinge(p,vec2(172.,123.),vec2(283.,169.),vec2(159.,101.),-.116*heft*k);
		q += hinge(p,vec2(240.,77.),vec2(265.,34.),vec2(50.,63.),.081*slow*k);
		ink = sample_print(source,q);
		light = glimmer(ink,q,vec2(352.,181.),vec2(61.,60.),t*.35+.03,HONEY);
		light += glow(q-vec2(274.,39.),CARMINE,18.,heft*.41);
		light += flame(p-vec2(27.,154.),1.3,t)+cinders(p-vec2(25.,158.),t,1.14,HONEY);
		ink *= 1.+.62*k*(flick(t)-.5)*mask_at(p-vec2(131.,151.),vec2(137.,174.));
	} else if (subject == 5) { // Death Wager. The guard lowers his axe. Two drawn bows.
		float demand = pulse(u,.18,.54,.75,.96);
		q += hinge(p,vec2(164.,124.),vec2(223.,161.),vec2(126.,78.),.132*demand*k);
		q += vec2(0.,4.1*slow)*k*mask_at(p-vec2(229.,64.),vec2(67.,78.));
		q.x += k*demand*5.*(mask_at(p-vec2(121.,75.),vec2(47.,31.))-mask_at(p-vec2(333.,83.),vec2(54.,31.)));
		ink = sample_print(source,q);
		light = flame(p-vec2(25.,89.),.65,t)+flame(p-vec2(435.,90.),.62,t+.39);
		light += eyes(q-vec2(230.,57.4),3.7,CARMINE,.15+.69*demand);
		light += glimmer(ink,q,vec2(270.,185.),vec2(44.,52.),u+.11,ICE);
		ink = breath(ink,p,vec2(222.,217.),vec2(184.,47.),vec3(.44,.53,.61),t,k*.7);
	} else if (subject == 6) { // Firing Square. Staggered release, four straight shafts.
		float draw = pulse(u,.05,.27,.31,.37);
		q.x += k*draw*5.*(mask_at(p-vec2(109.,125.),vec2(88.,40.))-mask_at(p-vec2(351.,122.),vec2(93.,46.)));
		ink = sample_print(source,q);
		light = shaft(p,vec2(135.,119.),vec2(44.,309.),u-.31,HONEY);
		light += shaft(p,vec2(353.,111.),vec2(427.,307.),u-.39,HONEY);
		light += shaft(p,vec2(80.,118.),vec2(-53.,238.),u-.55,HONEY);
		light += shaft(p,vec2(422.,129.),vec2(302.,312.),u-.62,HONEY);
		light += flame(p-vec2(18.,80.),.91,t)+flame(p-vec2(436.,84.),.91,t+2.);
		light += strike(p-vec2(310.,244.),u-.83,HONEY)*.62;
	} else if (subject == 7) { // Gallows Volley. The empty noose swings between the archers.
		// Only carry the dark rope across the open sky, never the upright.
		vec2 pin = vec2(274.,48.);
		vec2 loop = pin+turn(p-pin,-.224*k*sin(t*3.61));
		q += hinge(p,vec2(109.,111.),vec2(113.,105.),vec2(47.,87.),.063*k*wind);
		ink = sample_print(source,q);
		if (p.x>244. && p.x<299. && p.y>46. && p.y<121.) {
			float width = 5.+5.6*smoothstep(67.,88.,p.y);
			float matte = pulse(p.y,47.,56.,113.,117.)*(1.-smoothstep(width-1.,width+2.,abs(p.x-274.)));
			vec3 sky = sample_print(source,vec2(250.+(p.x-262.)*.35,p.y));
			ink = mix(ink,sky,matte);
			vec3 rope = sample_print(source,loop);
			float cord = 1.-smoothstep(.08,.218,rope.b);
			cord *= pulse(loop.y,47.,53.,112.,116.)*(1.-smoothstep(9.5,12.,abs(loop.x-274.)));
			ink = mix(ink,rope,cord);
		}
		light = shaft(p,vec2(137.,92.),vec2(503.,38.),t*.44+.05,vec3(.97,.82,.57));
		light += shaft(p,vec2(421.,160.),vec2(490.,198.),t*.44+.32,HONEY)*.6;
		light += eyes(p-vec2(235.5,133.),4.9,HONEY,.28+.24*slow);
		ink = breath(ink,p,vec2(211.,72.),vec2(201.,60.),vec3(.4,.47,.52),t,k*.62);
	} else if (subject == 8) { // Grave Bell. Bell swings, tongue lags, clapper meets the rim.
		float a = 3.36*t+.16*sin(1.68*t);
		q += hinge(p,vec2(245.,-8.),vec2(263.,57.),vec2(117.,126.),.153*k*sin(a));
		q += hinge(q,vec2(251.,52.),vec2(265.,90.),vec2(32.,43.),-.28*k*sin(a-.64));
		q += vec2(2.,7.)*wind*k*mask_at(p-vec2(183.,89.),vec2(43.,66.));
		q += sway(p-vec2(114.,132.),vec2(69.,56.),t)*k;
		ink = sample_print(source,q);
		float bell = pow(abs(sin(a-.36)),12.);
		light = glimmer(ink,q,vec2(262.,58.),vec2(87.,71.),t*.54,vec3(.88,.6,.35));
		light += glow(q-vec2(266.,92.),vec3(.73,.55,.29),43.,bell*.21);
		ink = breath(ink,p,vec2(321.,204.),vec2(178.,62.),vec3(.72,.76,.81),t,k);
	} else if (subject == 9) { // Grave Crossfire. Release from opposite banks of the path.
		q += hinge(p,vec2(222.,155.),vec2(191.,163.),vec2(85.,57.),.12*k*wind);
		q += water(p,t)*k*mask_at(p-vec2(298.,222.),vec2(69.,56.));
		ink = sample_print(source,q);
		light = shaft(p,vec2(106.,71.),vec2(357.,325.),u-.12,vec3(.79,.75,.62));
		light += shaft(p,vec2(340.,99.),vec2(95.,318.),u-.48,vec3(.79,.75,.62));
		light += light_at(p-vec2(288.,135.),23.,t)+light_at(p-vec2(129.,143.),24.,t+.5);
		light += reflection(p-vec2(291.,209.),t,HONEY)*.63;
		ink = breath(ink,p,vec2(256.,107.),vec2(244.,45.),vec3(.56,.62,.69),t,k);
	} else if (subject == 10) { // Graveyard Ambush. Step and counterstep under the moon.
		float step_in = pulse(u,.11,.31,.35,.7);
		q += vec2(-7.,-7.)*step_in*k*band(p-vec2(127.,129.),vec2(103.,99.));
		q += hinge(q,vec2(67.,148.),vec2(42.,164.),vec2(53.,69.),.21*k*step_in);
		q += vec2(4.,5.)*slow*k*mask_at(p-vec2(317.,159.),vec2(69.,88.));
		ink = sample_print(source,q);
		light = eyes(q-vec2(137.5,88.4),6.7,CARMINE,.2+step_in*.66);
		light += eyes(q-vec2(318.8,134.9),4.4,HONEY,.33+.31*slow);
		light += glimmer(ink,q,vec2(39.,162.),vec2(53.,46.),t*.48,ICE);
		ink = breath(ink,p,vec2(235.,203.),vec2(194.,52.),vec3(.53,.66,.78),t,k);
	} else if (subject == 11) { // Iron Wall. Shields close with two slightly offset beats.
		float left = pulse(u,.13,.33,.62,.88);
		float right = pulse(u,.21,.4,.66,.91);
		float high = pulse(p.y,42.,81.,184.,221.);
		q.x += 8.*k*high*(right*pulse(p.x,282.,320.,380.,399.)-left*pulse(p.x,85.,117.,190.,214.));
		ink = sample_print(source,q);
		light = glimmer(ink,q,vec2(164.,139.),vec2(47.,87.),u+.14,HONEY);
		light += glimmer(ink,q,vec2(362.,140.),vec2(46.,83.),u+.01,HONEY);
		light += flame(p-vec2(15.,103.),.98,t)+flame(p-vec2(432.,103.),.97,t+1.);
		light += shaft(p,vec2(255.,75.),vec2(194.,324.),u-.38,vec3(1.,.81,.62));
	} else if (subject == 12) { // Last Bell. Small bells answer the large one in sequence.
		q += hinge(p,vec2(133.,52.),vec2(116.,28.),vec2(25.,28.),.166*k*sin(4.3*t-.4));
		q += hinge(p,vec2(317.,56.),vec2(337.,31.),vec2(25.,27.),-.173*k*sin(4.3*t-1.54));
		ink = sample_print(source,q);
		if (p.x>186. && p.x<298. && p.y<116.) {
			vec2 pin = vec2(242.,11.);
			q = pin+turn(p-pin,-.094*k*slow);
			vec2 edge = vec2(p.x+sign(p.x-242.)*14.,p.y);
			if (p.y>92.) { edge = vec2(p.x,108.+(p.y-96.)*.46); }
			vec3 behind = mix(ink,sample_print(source,edge),bronze(p));
			ink = mix(behind,sample_print(source,q),bronze(q));
		}
		light = glow(q-vec2(114.,27.),HONEY,19.,.72*pow(abs(sin(t*4.3-.5)),6.));
		light += glow(q-vec2(337.,28.),HONEY,19.,.72*pow(abs(sin(t*4.3-1.64)),6.));
		light += glimmer(ink,q,vec2(240.,59.),vec2(61.,64.),t*.45,HONEY);
		light += flame(p-vec2(62.,72.),.64,t);
		ink = breath(ink,p,vec2(219.,194.),vec2(169.,39.),vec3(.68,.76,.83),t,k);
	} else if (subject == 13) { // Ossuary Gate. A descending chain, bell, then guard.
		q += hinge(p,vec2(57.,5.),vec2(48.,72.),vec2(53.,79.),.148*k*wind);
		q.y += 8.*wind*k*mask_at(p-vec2(50.,131.),vec2(27.,47.));
		q += hinge(p,vec2(148.,150.),vec2(125.,188.),vec2(77.,66.),.144*slow*k);
		ink = sample_print(source,q);
		light = flame(p-vec2(144.,77.),.57,t)+flame(p-vec2(313.,95.),.6,t+.45);
		light += glimmer(ink,q,vec2(51.,75.),vec2(55.,53.),t*.37,HONEY);
		light += glow(p-vec2(235.,175.),HONEY,69.,.28+.17*slow);
		ink = breath(ink,p,vec2(218.,211.),vec2(167.,39.),vec3(.51,.44,.42),t,k);
	} else { // XIII. The sceptre ignites first. Fire answers down both sides of the throne.
		float call = pulse(u,.07,.23,.27,.56);
		float echo = pulse(u,.23,.42,.52,.8);
		q += hinge(p,vec2(319.,129.),vec2(326.,80.),vec2(52.,107.),.078*k*(call-.42*echo));
		q += hinge(p,vec2(169.,137.),vec2(126.,107.),vec2(81.,74.),-.134*k*echo);
		q += 1.34*k*sway(p-vec2(151.,192.),vec2(74.,64.),t);
		q += hinge(p,vec2(246.,102.),vec2(248.,69.),vec2(47.,48.),.085*slow*k);
		ink = sample_print(source,q);
		light = glow(q-vec2(328.,55.),CARMINE,56.,1.11*call)+glow(q-vec2(328.,55.),HONEY,17.,call);
		light += cinders(q-vec2(329.,62.),t,.81,CARMINE);
		light += eyes(q-vec2(259.6,63.),4.55,CARMINE,.38+.69*echo);
		light += glimmer(ink,q,vec2(124.,107.),vec2(66.,56.),u+.08,HONEY);
		light += (flame(p-vec2(33.,137.),.98,t)+flame(p-vec2(419.,139.),.92,t+.74))*(.54+.84*echo);
		ink *= 1.+k*.42*echo*mask_at(p-vec2(233.,145.),vec2(186.,128.));
	}
	return ink+k*light;
}

void fragment() {
	vec2 p = UV*FRAME;
	COLOR = vec4(scene(TEXTURE,p,elapsed,mix(.57,1.,attention)),1.);
}
