shader_type canvas_item;
render_mode unshaded;
#include "res://shaders/living_ink.gdshaderinc"

vec3 scene(sampler2D source, vec2 p, float t, float k) {
	vec2 q = p;
	vec3 light = vec3(0.);
	float u = fract(t*.277);
	float slow = sin(t*2.15);
	float wind = sin(t*3.6+.68*sin(t*1.51));
	vec3 ink;
	if (subject == 0) { // Ash Rest. Firelight reaches the sword and the pots.
		vec2 fire = vec2(212.,189.);
		q += water(p,t)*k*mask_at(p-vec2(371.,127.),vec2(58.,14.));
		q.x += 4.3*wind*k*mask_at(p-fire+vec2(0.,17.),vec2(19.,25.));
		ink = sample_print(source,q);
		ink *= 1.+k*(flick(t)-.45)*mask_at(p-vec2(139.,171.),vec2(151.,119.))*.94;
		light = flame(p-fire,1.,t)+cinders(p-fire,t,1.15,HONEY);
		light += reflection(p-vec2(369.,128.),t,HONEY)*.6;
		ink = breath(ink,p,vec2(208.,124.),vec2(55.,71.),vec3(.64,.55,.48),t*1.45,k);
	} else if (subject == 1) { // Black Crossing. Lamp swings from the end of the pole.
		q += hinge(p,vec2(396.,7.),vec2(387.,48.),vec2(30.,61.),.19*sin(2.93*t)*k);
		q += sway(p-vec2(246.,92.),vec2(60.,76.),t)*k;
		// Leave the exposed piles and the planks of the landing still.
		q += water(p,t)*k*(mask_at(p-vec2(101.,112.),vec2(71.,19.))+
			mask_at(p-vec2(65.,236.),vec2(164.,41.)));
		ink = sample_print(source,q);
		light = light_at(q-vec2(387.,61.),24.,t)+shower(p,t,.34);
		light += ripple(p-vec2(128.,229.),t*.67,ICE,104.)*.77;
		light += ripple(p-vec2(46.,194.),t*.67+.4,ICE,55.)*.53;
		ink = breath(ink,p,vec2(119.,90.),vec2(130.,48.),vec3(.7,.77,.82),t,k);
	} else if (subject == 2) { // Black Lantern Road. The lights answer one another.
		q += hinge(p,vec2(286.,105.),vec2(285.,139.),vec2(33.,53.),.22*sin(t*3.4)*k);
		q += hinge(p,vec2(89.,47.),vec2(89.,84.),vec2(27.,47.),-.17*wind*k);
		q += water(p,t)*k*smoothstep(200.,252.,p.y);
		ink = sample_print(source,q);
		light = light_at(q-vec2(285.,145.),36.,t)+light_at(q-vec2(89.,82.),39.,t+2.);
		light += light_at(p-vec2(265.,94.),30.,t+.4)+light_at(p-vec2(387.,87.),27.,t-1.);
		light += reflection(p-vec2(287.,239.),t,HONEY)+reflection(p-vec2(154.,221.),t+1.,HONEY);
		ink = breath(ink,p,vec2(331.,135.),vec2(121.,38.),ICE,t*1.3,k);
	} else if (subject == 3) { // Bone Shepherd. Each skull bows on its own beat.
		q += hinge(p,vec2(152.,24.),vec2(155.,71.),vec2(36.,61.),.22*sin(3.5*t)*k);
		q += hinge(p,vec2(108.,146.),vec2(128.,135.),vec2(53.,45.),.24*slow*k);
		q += hinge(p,vec2(341.,153.),vec2(361.,140.),vec2(51.,46.),.21*sin(2.15*t+1.25)*k);
		q += sway(p-vec2(189.,165.),vec2(49.,61.),t)*k;
		q += water(p,t)*k*smoothstep(211.,245.,p.y);
		ink = sample_print(source,q);
		light = light_at(q-vec2(156.,72.),45.,t)+reflection(p-vec2(136.,248.),t,HONEY);
		light += glow(q-vec2(230.,48.),HONEY,5.,.39+.29*slow);
		ink = breath(ink,p,vec2(335.,109.),vec2(162.,43.),ICE,t*.74,k);
	} else if (subject == 4) { // Bone Tax. The waiting hand curls above an empty dish.
		float ask = pulse(u,.07,.23,.29,.59)+.43*pulse(u,.39,.51,.55,.7);
		q += hinge(p,vec2(153.,137.),vec2(131.,151.),vec2(43.,38.),ask*.27*k);
		q.y += 4.7*ask*k*mask_at(p-vec2(125.,159.),vec2(30.,22.));
		q += hinge(p,vec2(256.,163.),vec2(274.,78.),vec2(73.,129.),.046*slow*k);
		ink = sample_print(source,q);
		light = flame(p-vec2(73.,105.),.9,t)+flame(p-vec2(427.,84.),.84,t+1.1);
		light += glimmer(ink,p,vec2(91.,198.),vec2(69.,17.),t*.37,HONEY);
		light += glimmer(ink,q,vec2(281.,76.),vec2(48.,55.),t*.32+.31,ICE);
	} else if (subject == 5) { // Borrowed Boots. Pull the leather taut at the cuff.
		float tug = pulse(u,.12,.22,.34,.65)+.54*pulse(u,.55,.63,.68,.84);
		q += hinge(p,vec2(149.,108.),vec2(182.,151.),vec2(55.,66.),-.16*tug*k);
		q += vec2(3.,8.)*tug*k*mask_at(p-vec2(258.,153.),vec2(39.,60.));
		q += sway(p-vec2(397.,64.),vec2(44.,78.),t)*k;
		ink = sample_print(source,q);
		light = flame(p-vec2(371.,161.),.86,t)+cinders(p-vec2(368.,162.),t,.87,HONEY);
		light += light_at(p-vec2(100.,39.),35.,t+.4)+wink(p-vec2(238.,196.),t*.28+.14);
	} else if (subject == 6) { // Prisoner. A wary glance between the bars.
		float nod = pulse(u,.06,.36,.62,.94)*k;
		// Anchor the iron bars in front of the prisoner's face.
		float clear = smoothstep(123.,134.,p.x)*(1.-smoothstep(169.,176.,p.x));
		q += clear*vec2(-3.6,7.)*nod*band(p-vec2(151.,87.),vec2(43.,58.));
		q += hinge(p,vec2(321.,99.),vec2(327.,135.),vec2(27.,45.),.18*slow*k);
		ink = sample_print(source,q);
		light = flame(p-vec2(241.,49.),.54,t)+glow(q-vec2(161.,89.),HONEY,17.,.24*nod);
		light += glimmer(ink,q,vec2(327.,134.),vec2(24.,25.),t*.44,ICE);
		ink *= 1.+.86*k*(flick(t)-.46)*mask_at(p-vec2(200.,115.),vec2(141.,113.));
	} else if (subject == 7) { // Funeral Procession. The pall lags behind the bearers.
		q += vec2(-2.1*wind,4.9*slow)*k*band(p-vec2(314.,107.),vec2(114.,56.));
		q += sway(p-vec2(310.,128.),vec2(41.,62.),t)*k;
		q += hinge(p,vec2(128.,52.),vec2(121.,78.),vec2(28.,47.),.22*wind*k);
		q += water(p,t)*k*smoothstep(206.,239.,p.y);
		ink = sample_print(source,q);
		light = glow(q-vec2(121.,78.),CARMINE,43.,.57+.28*slow)+light_at(p-vec2(36.,127.),27.,t);
		light += reflection(p-vec2(299.,235.),t,ICE)*.57;
		ink = breath(ink,p,vec2(286.,192.),vec2(167.,37.),vec3(.5,.54,.61),t,k);
	} else if (subject == 8) { // Gravedigger. A chain slips from his outstretched hand.
		q += hinge(p,vec2(230.,119.),vec2(232.,142.),vec2(24.,31.),-.38*sin(4.*t)*k);
		q += hinge(p,vec2(275.,33.),vec2(275.,79.),vec2(37.,69.),.16*sin(3.*t)*k);
		q += sway(p-vec2(270.,222.),vec2(46.,55.),t+.4)*k;
		ink = sample_print(source,q);
		light = light_at(q-vec2(275.,84.),42.,t)+flame(p-vec2(87.,142.),.49,t+2.);
		light += wink(q-vec2(231.,145.),t*.43)+reflection(p-vec2(379.,234.),t,HONEY);
	} else if (subject == 9) { // Jack. Ear first, then nose, then the collar catches up.
		float heed = pulse(u,.07,.24,.44,.78);
		float twitch = pulse(u,0.,.085,.09,.19)-.45*pulse(u,.17,.25,.26,.37);
		q += hinge(p,vec2(146.,105.),vec2(148.,68.),vec2(64.,60.),k*(-.154*heed+.024*wind));
		q += hinge(q,vec2(134.,57.),vec2(124.,71.),vec2(25.,28.),.41*twitch*k);
		q.y += 2.85*sin(t*3.25)*k*mask_at(p-vec2(134.,143.),vec2(55.,44.));
		q += hinge(q,vec2(152.,119.),vec2(158.,128.),vec2(25.,19.),.28*k*sin(3.81*t));
		float blink = pulse(u,.6,.636,.65,.68);
		q.y += (q.y-54.)*blink*2.4*mask_at(q-vec2(155.,54.),vec2(8.,5.));
		ink = sample_print(source,q);
		light = light_at(p-vec2(57.,145.),45.,t)+wink(q-vec2(157.,128.),t*.277+.12)*.61;
		ink = breath(ink,p,vec2(327.,106.),vec2(141.,52.),vec3(.62,.72,.79),t*.88,k);
	} else if (subject == 10) { // Last Camp. The witness lifts his eyes into the light.
		q += hinge(p,vec2(183.,145.),vec2(185.,128.),vec2(34.,37.),-.19*k*pulse(u,.12,.29,.61,.94));
		q += sway(p-vec2(110.,101.),vec2(34.,57.),t)*k;
		ink = sample_print(source,q);
		ink *= 1.+k*(flick(t)-.38)*mask_at(p-vec2(212.,157.),vec2(158.,105.))*.97;
		light = flame(p-vec2(238.,195.),1.62,t)+cinders(p-vec2(237.,192.),t,1.42,HONEY);
		light += light_at(p-vec2(85.,152.),22.,t+1.2);
	} else if (subject == 11) { // Last Signal. An ember survives, then goes out.
		float blow = pulse(u,.14,.35,.41,.71);
		q += sway(p-vec2(77.,163.),vec2(94.,106.),t*1.34)*1.7*k;
		q += hinge(p,vec2(229.,134.),vec2(242.,71.),vec2(54.,93.),.057*wind*k);
		ink = sample_print(source,q);
		light = blow*(flame(q-vec2(246.,53.),.72,t)+cinders(q-vec2(246.,47.),t,.64,HONEY));
		ink = breath(ink,p,vec2(366.,40.),vec2(97.,47.),ICE,t,k);
		ink = breath(ink,p,vec2(358.,178.),vec2(144.,61.),vec3(.5,.63,.72),-t,k);
	} else if (subject == 12) { // Rattling Bridge. The sag propagates along the span.
		float along = (p.x-217.)*.036;
		float span = mask_at(p-vec2(234.,168.+.21*(247.-p.x)),vec2(182.,73.));
		q.y += 5.8*sin(3.83*t+along)*k*span;
		q += sway(p-vec2(113.,89.),vec2(41.,79.),t*1.16)*1.43*k;
		ink = sample_print(source,q);
		light = flame(p-vec2(429.,60.),.65,t)+flame(p-vec2(8.,162.),.69,t+.53);
		light += light_at(q-vec2(267.,91.),23.,t+1.);
		ink = breath(ink,p,vec2(192.,245.),vec2(124.,65.),ICE,t,k);
	} else if (subject == 13) { // Threadbare Theatre. Hands, taut threads, then puppets.
		float yank = pulse(u,.08,.21,.23,.52);
		float drop = pulse(u,.46,.55,.59,.89);
		q.y += 9.*k*yank*band(p-vec2(119.,31.),vec2(40.,37.));
		q.y += 7.*k*drop*band(p-vec2(247.,43.),vec2(43.,46.));
		q += vec2(3.*wind,15.*yank)*k*band(p-vec2(134.,132.),vec2(93.,99.));
		q += hinge(p,vec2(122.,49.),vec2(130.,157.),vec2(91.,98.),.104*wind*k);
		q += vec2(-6.*slow,14.*drop)*k*band(p-vec2(309.,150.),vec2(78.,85.));
		q += sway(p-vec2(298.,66.),vec2(52.,97.),t)*k;
		ink = sample_print(source,q);
		light = glow(p-vec2(244.,218.),vec3(.11,.86,.59),57.,.57*flick(t));
		light += cinders(p-vec2(245.,224.),t,.92,vec3(.2,.96,.72))*.78;
		light += glimmer(ink,q,vec2(180.,87.),vec2(173.,68.),t*.43,vec3(.92,.8,.54));
	} else { // Kennels. QA only. The chain swings as the hound launches.
		float lunge = pulse(u,.12,.29,.37,.79);
		q += hinge(p,vec2(253.,72.),vec2(251.,97.),vec2(25.,47.),.42*wind*k);
		q += vec2(-10.,5.)*lunge*k*band(p-vec2(302.,156.),vec2(97.,64.));
		q += hinge(p,vec2(104.,126.),vec2(124.,129.),vec2(38.,37.),.18*slow*k);
		ink = sample_print(source,q);
		light = light_at(p-vec2(402.,59.),45.,t)+glow(q-vec2(354.,146.),HONEY,8.,lunge);
		ink = breath(ink,p,vec2(270.,202.),vec2(104.,34.),vec3(.67,.48,.3),t*2.,k*.74);
	}
	return ink+k*light;
}

void fragment() {
	vec2 p = UV*FRAME;
	COLOR = vec4(scene(TEXTURE,p,elapsed,mix(.57,1.,attention)),1.);
}
