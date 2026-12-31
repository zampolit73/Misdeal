shader_type canvas_item;
render_mode unshaded;
uniform vec3 roles = vec3(0.,1.,2.);
uniform vec3 focus = vec3(0.);
uniform vec3 sweep = vec3(0.);
uniform float elapsed = 0.;
uniform float pledge = 0.;
const vec3 CENTERS = vec3(295.,640.,986.);
const vec3 WIDTHS = vec3(140.,160.,140.);
const vec3 GOLDS = vec3(1.,.66,.24);

float pool(vec2 p, vec2 center, vec2 radius) {
	vec2 q = (p-center)/radius;
	return max(0., 1.-dot(q,q));
}

void fragment() {
	vec2 p = UV * vec2(1280.,720.);
	vec3 c = texture(TEXTURE,UV).rgb;
	float t = elapsed;
	// Candles throw light onto the stone but never over the copy.
	if (p.x < 146. || p.x > 1134.) {
		vec2 h = p.x < 146. ? vec2(82.,534.) : vec2(1188.,559.);
		float w = t*6.9 + h.x;
		float flicker = .5 + .19*sin(w) + .13*sin(2.6*w) + .13*cos(4.3*w) + .05*sin(7.4*w);
		c *= .82 + .55*flicker*pool(p,h,vec2(82.,125.));
		c += vec3(.28,.107,.024)*flicker*pool(p,h+vec2(5.,0.),vec2(48.,79.));
	}
	if (p.x > 146. && p.x < 1134. && p.y > 78. && p.y < 605.) {
		int i = p.x < 453. ? 0 : (p.x > 825. ? 2 : 1);
		int role = int(max(0.,roles[i]));
		float a = focus[i];
		float phase = sweep[i];
		float dx = (p.x-CENTERS[i])/WIDTHS[i];
		float top = i == 1 ? 94. : 97.;
		float base = i == 1 ? 375. : 398.;
		float arch = length(vec2(dx,min(0.,(p.y-top-147.)/147.)));
		float low = base + 29.*smoothstep(.06,.8,abs(dx));
		float pane = (1.-smoothstep(.98,1.01,arch))*(1.-smoothstep(low-1.,low+6.,p.y));
		vec2 src = p;
		if (role != i && roles[i] >= 0. && pane > 0.) {
			float edge = role == 1 ? 375. : 398.;
			src = vec2(CENTERS[role]+dx*(WIDTHS[role]-3.),97.+(p.y-top)*(edge-97.)/(base-top));
			c = mix(c,texture(TEXTURE,src/vec2(1280.,720.)).rgb,pane);
		}
		float intensity = dot(c,vec3(.27,.62,.11));
		float shine = smoothstep(.10,.52,intensity);
		float breathe = sin(2.4*t+float(i)*1.65+dx*1.4)*.064 + .028*sin(4.45*t+dx*5.);
		float band = p.y + dx*63. - mix(-18.,540.,phase);
		float beam = max(0.,1.-abs(band)*.012);
		float ripple = smoothstep(.08,.48,intensity) * (beam*beam*.58 + breathe);
		vec3 tint = role==0 ? vec3(.98,.36,.18) : (role==1 ? vec3(.96,.85,.35) : vec3(.78,.46,1.));
		float accent = 0.;
		if (role == 0) {
			accent = pool(src,vec2(304.,327.),vec2(7.,80.)) + pool(src,vec2(304.,330.),vec2(60.,6.));
			accent += pool(src,vec2(302.,156.),vec2(28.,4.));
		} else if (role == 1) {
			accent = pool(src,vec2(572.+222.*fract(phase*.87+t*.26),214.),vec2(57.,3.));
			accent += pool(src,vec2(775.,214.),vec2(14.,9.))*(.65+.3*sin(t*5.));
		} else {
			accent = pool(src,vec2(1050.,241.),vec2(39.,55.))*(.66+.34*sin(t*4.35));
		}
		float fleck = .5+.5*sin(t*1.7+floor(dx*5.)+floor(src.y*.036)*3.);
		float enclosure = (1.-smoothstep(1.01,1.09,arch))*(1.-smoothstep(591.,604.,p.y));
		float fade = 1.-pledge*(1.-a)*.68*enclosure;
		c = mix(vec3(intensity),c,.62+.38*a);
		c *= mix(.9,mix(.74,.95,a),enclosure) * fade;
		c *= 1.+pane*(breathe+a*(.10+.18*fleck+ripple)+.19*pledge*a);
		c += tint*pane*a*(accent*(.155+shine*.36)+shine*beam*.28);
		// Chase the leaded arch, then settle on a narrow brass rim.
		float rim = max(0.,1.-abs(arch-1.024)*39.);
		float chase = max(0.,1.-abs(p.y-87.-phase*420.)*.018);
		c += GOLDS*rim*a*(.14+chase*.57+.16*pledge)*(1.-smoothstep(low-5.,low,p.y));
		if (roles[i] < 0.) {
			vec3 smoke = vec3(.035,.029,.03)+.014*cos(37.*dx+cos(p.y*.05));
			c = mix(c,smoke,pane);
		}
	}
	COLOR = vec4(c,1.);
}
