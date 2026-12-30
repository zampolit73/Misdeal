shader_type canvas_item;
render_mode unshaded;
#include "res://shaders/living_ink.gdshaderinc"

// The centre pin stays fixed. Each pan translates vertically with its
// suspension, with a brief angular lag on the downstroke.
vec2 scales(vec2 p, vec2 pin, vec2 pan, vec2 radius, float travel, float t) {
	vec2 move = vec2(1.6*sin(t*3.9),travel);
	float side = band(p-pan,radius);
	float lift = smoothstep(pin.y-2.,pan.y-7.,p.y);
	return -move * side * lift + hinge(p,pin,pan,radius,.037*sin(t*4.55));
}

vec3 scene(sampler2D source, vec2 p, float t, float k) {
	vec2 q = p;
	vec3 light = vec3(0.);
	float u = fract(t*.277);
	float slow = sin(t*2.15);
	float wind = sin(t*3.6+.68*sin(t*1.51));
	vec3 ink;
	if (subject == 0) { // Banner Seamstress. Two short cuts and a pull on the linen.
		float snip = pulse(u,.04,.16,.19,.32)+.92*pulse(u,.37,.5,.55,.66);
		float tug = pulse(u,.56,.72,.77,.98);
		q += hinge(p,vec2(168.,167.),vec2(202.,181.),vec2(56.,25.),-.112*snip*k);
		q += vec2(-5.*snip,2.*snip)*k*mask_at(p-vec2(139.,156.),vec2(57.,44.));
		q += vec2(-6.,5.)*k*tug*mask_at(p-vec2(251.,180.),vec2(62.,52.));
		q += vec2(-5.,3.)*k*tug*mask_at(p-vec2(185.,224.),vec2(71.,54.));
		ink = sample_print(source,q);
		light = flame(p-vec2(44.,167.),.61,t)+glimmer(ink,q,vec2(196.,179.),vec2(55.,17.),t*.56,vec3(.97,.9,.69));
		light += wink(q-vec2(173.,175.),t*.55+.13)*.64;
		ink *= 1.+k*.36*(flick(t)-.51)*mask_at(p-vec2(87.,139.),vec2(125.,87.));
	} else if (subject == 1) { // Black Altar. The chalice feeds a broken column of blood.
		float pour = .52+.35*slow+.13*wind;
		float r = p.x-243.+2.3*sin(p.y*.08-5.7*t);
		float beam = exp(-.011*r*r)*(1.-smoothstep(108.,122.,p.y));
		q.x += k*beam*3.2*sin(7.*t+.1*p.y);
		ink = sample_print(source,q);
		light = CARMINE*beam*pour*(.52+grain(vec2(p.x*.25,p.y*.072+3.*t)));
		light += glow(p-vec2(241.,112.),CARMINE,63.,.68*pour);
		light += cinders(p-vec2(243.,119.),t,1.28,vec3(1.,.38,.32));
		light += ripple(p-vec2(241.,211.),t*.56,CARMINE,159.);
		light += flame(p-vec2(107.,166.),.49,t)+flame(p-vec2(356.,159.),.51,t+.53);
	} else if (subject == 2) { // Blood Ledger. Quill scratches, lifts, and leaves a fresh red line.
		float write = smoothstep(.06,.63,u);
		float reset = smoothstep(.71,.98,u);
		float nib = sin(t*18.)*pulse(u,.06,.13,.57,.66);
		float along = (write-reset)*19.-5.;
		q += vec2(-along,2.*nib+6.*pulse(u,.64,.74,.84,.97))*k*band(p-vec2(190.,135.),vec2(49.,54.));
		q += hinge(p,vec2(181.,137.),vec2(152.,109.),vec2(46.,38.),(.12*wind+.05*nib)*k);
		ink = sample_print(source,q);
		float sy = p.y-166.+.17*(p.x-205.)+1.58*sin(.95*p.x);
		float red = pulse(p.x,196.,199.,201.+write*19.,203.+write*19.)*pulse(u,.08,.16,.69,.93);
		ink = mix(ink,vec3(.43,.018,.013),k*red*exp(-.43*sy*sy));
		light = flame(p-vec2(49.,133.),.74,t)+flame(p-vec2(426.,125.),.42,t+.31);
		light += glow(q-vec2(205.,162.),CARMINE,23.,.35+.32*wind);
		ink *= 1.+k*(flick(t)-.55)*mask_at(p-vec2(195.,139.),vec2(143.,79.))*.67;
	} else if (subject == 3) { // Broken Crown. A moving reflection hits the broken tooth and dies.
		q += sway(p-vec2(300.,45.),vec2(58.,82.),t)*k;
		ink = sample_print(source,q);
		light = glimmer(ink,p,vec2(232.,146.),vec2(90.,63.),u,HONEY);
		light += wink(p-vec2(195.,111.),u+.17)+wink(p-vec2(249.,129.),u-.04)*.84;
		light += glow(p-vec2(208.,165.),CARMINE,14.,.66*pulse(u,.27,.39,.46,.65));
		light += flame(p-vec2(22.,88.),.52,t)+flame(p-vec2(44.,112.),.39,t-.2);
		ink = breath(ink,p,vec2(148.,112.),vec2(75.,48.),ICE,t,k*.68);
	} else if (subject == 4) { // Candle Seller. Three flames bend and rise under the palm.
		float hand = pulse(u,.09,.47,.61,.94);
		q += hinge(p,vec2(124.,91.),vec2(166.,97.),vec2(75.,41.),-.142*hand*k);
		ink = sample_print(source,q);
		for (int i=0;i<3;i++) {
			float n = float(i);
			vec2 d = p-vec2(161.+78.*n,153.);
			float surge = pulse(u-.188*n,.01,.15,.19,.48);
			d.x += (3.*wind+5.*surge)*smoothstep(0.,26.,-d.y);
			vec3 tint = i == 1 ? vec3(1.,.32,.35) : (i == 0 ? vec3(1.) : vec3(.8,.9,1.6));
			light += flame(d,.57+.48*surge,t-.52*n)*tint;
			light += glow(d-vec2(0.,30.),tint*HONEY,28.,.27*surge);
		}
		ink *= 1.+.55*k*hand*mask_at(p-vec2(183.,111.),vec2(86.,58.));
	} else if (subject == 5) { // Court of the Mute. The pans settle on a verdict.
		float weigh = (.76*sin(3.4*t)+.24*sin(6.8*t+.37))*k;
		q += scales(p,vec2(138.,-10.),vec2(134.,72.),vec2(64.,97.),12.*weigh,t);
		q += scales(p,vec2(310.,-10.),vec2(318.,72.),vec2(64.,97.),-12.*weigh,t+.61);
		q += vec2(0.,3.9*slow)*k*mask_at(p-vec2(224.,114.),vec2(29.,37.));
		ink = sample_print(source,q);
		light = glimmer(ink,q,vec2(223.,68.),vec2(183.,26.),t*.32,vec3(1.,.8,.47));
		light += eyes(q-vec2(224.6,109.4),4.5,HONEY,.31+.33*slow);
		light += flame(p-vec2(13.,75.),.57,t)+flame(p-vec2(432.,77.),.65,t+.43);
		ink = breath(ink,p,vec2(225.,165.),vec2(216.,45.),vec3(.7,.61,.52),t,.5*k);
	} else if (subject == 6) { // Curse Forge. Follow the contact from the smith's elbow to the blade.
		float stroke = pulse(u,.09,.27,.31,.45)-.32*pulse(u,.4,.48,.55,.74);
		float heat = pulse(u,.28,.45,.53,.91);
		q += hinge(p,vec2(139.,147.),vec2(190.,181.),vec2(78.,41.),-.159*k*stroke);
		q += vec2(3.,-4.)*heat*k*mask_at(p-vec2(253.,87.),vec2(49.,47.));
		ink = sample_print(source,q);
		vec2 d = p-vec2(290.,216.);
		d.y -= d.x*.098;
		light = vec3(1.,.37,.065)*heat*mask_at(d,vec2(129.,11.));
		light += strike(p-vec2(233.,206.),u-.428,HONEY);
		light += glow(p-vec2(233.,206.),HONEY,62.,heat*.49);
		light += flame(p-vec2(65.,143.),1.46,t)+cinders(p-vec2(59.,140.),t,1.42,HONEY);
	} else if (subject == 7) { // Debtor's Bones. A tap rocks one die on the near corner.
		float point = pulse(u,.02,.13,.19,.43);
		float hit = max(0.,u-.23);
		float rock = sin(hit*24.)*exp(-6.4*hit);
		q += hinge(p,vec2(138.,103.),vec2(161.,152.),vec2(53.,63.),-.12*point*k);
		q += hinge(p,vec2(189.,224.),vec2(201.,206.),vec2(34.,36.),.31*rock*k);
		q.y += 8.*max(0.,rock)*k*band(p-vec2(201.,206.),vec2(34.,36.));
		ink = sample_print(source,q);
		light = flame(p-vec2(423.,132.),.94,t)+wink(q-vec2(210.,197.),u+.18);
		light += glimmer(ink,p,vec2(215.,213.),vec2(152.,47.),u+.05,HONEY);
		ink *= 1.+.67*k*(flick(t)-.48)*mask_at(p-vec2(320.,215.),vec2(148.,71.));
	} else if (subject == 8) { // Defiled Laboratory. Escaping bubbles, then a shudder.
		float convulse = pulse(u,.36,.44,.48,.55)+.67*pulse(u,.51,.58,.64,.81);
		q += hinge(p,vec2(292.,172.),vec2(314.,160.),vec2(67.,61.),-.182*k*convulse);
		q += hinge(p,vec2(226.,109.),vec2(225.,140.),vec2(25.,39.),.21*k*slow);
		ink = sample_print(source,q);
		vec3 venom = vec3(.43,1.,.048);
		light = glow(q-vec2(228.,136.),venom,29.,.4+.31*slow)+glow(q-vec2(328.,172.),venom,13.,convulse);
		light += glow(p-vec2(391.,108.),venom,47.,.41*flick(t*.76));
		for (int i=0;i<7;i++) {
			float n = float(i);
			float age = fract(t*(.41+.039*n)+.26*n);
			vec2 d = p-vec2(386.+14.*sin(8.*n+age*4.),126.-49.*age);
			light += venom*exp(-2.*pow(abs(length(d)-2.-mod(n,3.)),2.))*sin(PI*age)*.78;
		}
		ink = breath(ink,p,vec2(158.,168.),vec2(174.,45.),vec3(.38,.62,.14),t,k);
	} else if (subject == 9) { // Echo Crypt. A blue stone calls and the cup answers.
		float call = pulse(u,.05,.18,.23,.54);
		float echo = pulse(u,.32,.47,.51,.81);
		q += vec2(-2.3,5.)*call*k*mask_at(p-vec2(220.,134.),vec2(163.,56.));
		ink = sample_print(source,q);
		light = glow(p-vec2(231.,243.),ICE,31.,1.15*call);
		light += ripple(p-vec2(231.,244.),u-.13,ICE,115.)*.51;
		light += glow(p-vec2(270.,198.),ICE,39.,echo*.65);
		light += glimmer(ink,p,vec2(267.,214.),vec2(43.,52.),u,ICE);
		light += flame(p-vec2(92.,165.),.58,t)+flame(p-vec2(366.,188.),.55,t+.75);
	} else if (subject == 10) { // Faceless Card. Keep the blank face unmarked.
		q += hinge(p,vec2(164.,158.),vec2(215.,93.),vec2(86.,104.),.082*slow*k);
		ink = sample_print(source,q);
		vec2 d = turn(q-vec2(218.,90.),-.13);
		float edge = 1.-smoothstep(.9,1.,max(abs(d.x)/37.,abs(d.y)/57.));
		light = vec3(.29,.17,.081)*edge*exp(-.0021*pow(abs(d.x+.36*d.y-mix(-70.,70.,u)),2.));
		light += ripple(p-vec2(234.,180.),u,CARMINE,161.)*.57;
		light += flame(p-vec2(399.,77.),.67,t)+flame(p-vec2(421.,66.),.53,t+1.);
		light += wink(q-vec2(258.,39.),u-.14)*.83;
	} else if (subject == 11) { // False Weights. A pinned beam, free-hanging cords and pans.
		float tilt_beam = (.84*sin(2.41*t)+.16*wind)*k;
		vec2 pin = vec2(254.,100.);
		q += hinge(p,pin,pin,vec2(84.,27.),.178*tilt_beam);
		q += scales(p,vec2(201.,91.),vec2(201.,167.),vec2(44.,95.),-9.6*tilt_beam,t);
		q += scales(p,vec2(303.,83.),vec2(306.,151.),vec2(45.,93.),9.6*tilt_beam,t-.41);
		// Carry both cords with the ends of the beam, clear of the centre post.
		q.y += 9.6*tilt_beam*pulse(p.y,105.,115.,130.,162.)*band(p-vec2(201.,128.),vec2(32.,67.));
		q.y -= 9.6*tilt_beam*pulse(p.y,95.,104.,119.,151.)*band(p-vec2(305.,120.),vec2(32.,62.));
		ink = sample_print(source,q);
		light = light_at(p-vec2(42.,178.),39.,t)+glimmer(ink,q,vec2(257.,151.),vec2(101.,48.),t*.41,HONEY);
		light += wink(q-vec2(300.,148.),t*.38)*.71;
	} else if (subject == 12) { // Moon Seal. Sweep only the engraved crescent.
		vec2 d = p-vec2(201.,175.);
		float crescent = mask_at(d,vec2(68.,62.))*(1.-band(d-vec2(16.,-13.),vec2(43.,46.)));
		q += sway(p-vec2(303.,185.),vec2(29.,53.),t)*k;
		ink = sample_print(source,q);
		float arc = .5+.5*cos(atan(d.y,d.x+.001)-t*2.24);
		light = vec3(.63,.85,1.)*crescent*smoothstep(.25,.71,ink.r)*pow(arc,4.)*1.35;
		light += glow(p-vec2(186.,191.),HONEY,62.,.25+.21*slow);
		light += flame(p-vec2(73.,161.),.67,t)+flame(p-vec2(387.,164.),.69,t+.41);
		light += cinders(p-vec2(195.,204.),t,.94,ICE)*.78;
	} else if (subject == 13) { // Unsent Letters. Lift the stamp before it touches the wax.
		float stamp = pulse(u,.05,.21,.27,.334);
		float seal = pulse(u,.293,.366,.43,.71);
		q += vec2(-2.,12.)*stamp*k*band(p-vec2(194.,190.),vec2(46.,51.));
		q += hinge(p,vec2(247.,130.),vec2(300.,145.),vec2(63.,52.),-.09*k*seal);
		q += hinge(p,vec2(365.,89.),vec2(350.,64.),vec2(32.,27.),-.25*k*slow);
		ink = sample_print(source,q);
		light = glow(p-vec2(201.,219.),CARMINE,22.,.65*seal);
		light += glimmer(ink,q,vec2(205.,207.),vec2(31.,31.),u+.13,HONEY);
		light += flame(p-vec2(53.,189.),.61,t)+flame(p-vec2(73.,195.),.41,t+1.);
	} else { // Wizard's Tithe. The coin rises from the stacks and drops into the chalice.
		float offer = pulse(u,.07,.32,.45,.74);
		q += hinge(p,vec2(70.,110.),vec2(88.,89.),vec2(55.,52.),-.164*k*offer);
		q += hinge(p,vec2(320.,115.),vec2(342.,87.),vec2(52.,58.),.158*k*offer);
		ink = sample_print(source,q);
		float rise = smoothstep(.07,.52,u);
		float sink = smoothstep(.52,.705,u);
		vec2 coin = vec2(137.+123.*rise,187.-132.*rise+64.*sink);
		float appear = pulse(u,.05,.14,.656,.701);
		vec2 d = p-coin;
		d.x /= .24+.76*abs(cos(t*6.4));
		float r = length(d);
		if (r<10. && p.y<113.+max(0.,213.-p.x)) {
			vec3 gold = vec3(.72,.39,.104)*(.83+.47*sin(d.y*.87)+.19*cos(d.x*1.6));
			gold += vec3(1.,.7,.29)*(.73*exp(-abs(r-7.6))+.49*exp(-abs(r-4.7)));
			ink = mix(ink,gold,appear*(1.-smoothstep(8.,10.,r)));
		}
		light = glow(coin-p,HONEY,23.,.43*appear)+glow(p-vec2(256.,114.),CARMINE,52.,.92*pulse(u,.64,.703,.74,.93));
		light += flame(p-vec2(20.,91.),.61,t)+flame(p-vec2(413.,124.),.71,t+.41);
	}
	return ink + k*light;
}

void fragment() {
	vec2 p = UV*FRAME;
	COLOR = vec4(scene(TEXTURE,p,elapsed,mix(.57,1.,attention)),1.);
}
