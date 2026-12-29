shader_type canvas_item;
/* The map: a watercolour in the pen's ink on golden vellum (the 2D game's, Colin, AD's; made finer 2026-12-29, Murray, AD): a sea that goes from the shallows' green to deep blue with pen-drawn waves, coasts with
   the engraver's lines along them, meadows in thin washes, dark ground under the woods, the light from the north-west over every rise, the fells hatched with the slope; bare folded paper where he
   has not been. All of it from the land's own heights, so it is right at any size. */
#include "chart.gdshaderinc"
uniform sampler2D sheet : filter_linear, repeat_disable;    /* metres to the shore, height, metres into a lake */
uniform sampler2D offing : filter_linear, repeat_disable;   /* metres to the shore, out where the first stops */
uniform sampler2D ground : filter_linear, repeat_disable;   /* wood, trodden earth, fields */
uniform sampler2D relief : filter_linear, repeat_disable;   /* light and shade, backs and hollows */
uniform sampler2D paper : filter_linear_mipmap, repeat_enable;
uniform bool bare = false;                                  /* only the paper: the map of all waters lies on it */
uniform float white = 58.;                                  /* so high up the fells are white */
uniform vec4 sheet_at;                                      /* its corner and its width in metres */
const vec3 INK = vec3(.165, .125, .090);

vec3 look(vec2 w) {   /* bicubic, or the coast shows its corners close to */
	vec2 n = vec2(textureSize(sheet, 0)), t = (w - sheet_at.xy) / sheet_at.zw * n - .5, i = floor(t), f = t - i;
	vec2 a = f * (-.5 + f * (1. - .5 * f)), b = 1. + f * f * (-2.5 + 1.5 * f), c = f * (.5 + f * (2. - 1.5 * f)), d = f * f * (-.5 + .5 * f), s = b + c, m = c / s;
	vec2 p0 = (i - .5) / n, p1 = (i + .5 + m) / n, p3 = (i + 2.5) / n;
	vec4 q = vec4(texture(sheet, p1).rgb, 1.) * s.x * s.y + vec4(texture(sheet, vec2(p1.x, p0.y)).rgb, 1.) * s.x * a.y + vec4(texture(sheet, vec2(p1.x, p3.y)).rgb, 1.) * s.x * d.y
		+ vec4(texture(sheet, vec2(p0.x, p1.y)).rgb, 1.) * a.x * s.y + vec4(texture(sheet, vec2(p3.x, p1.y)).rgb, 1.) * d.x * s.y;
	return q.rgb / q.a;
}
float across(vec2 w, float k) {   /* the paint's grain, about as coarse on the paper at every size */
	float l = log2(zoom), a = exp2(floor(l)), f = fract(l);
	return mix(fbm(w * a * k), fbm(w * a * 2. * k), smoothstep(.15, .85, f));
}
float line(float d, float wide, float px) { return clamp((wide * .5 - abs(d)) / px + .5, 0., 1.); }
/* small waves drawn with the pen, two humps each, strewn: q in units of the paper */
float waves(vec2 q, float px) {
	vec2 cell = vec2(58., 34.);
	float row = floor(q.y / cell.y);
	q.x += mod(row, 2.) * 29.;
	vec2 id = vec2(floor(q.x / cell.x), row), f = q - (id + .5) * cell;
	float r = hash(id + 71.);
	if (r > .52) return 0.;
	f -= (vec2(hash(id + 13.), hash(id + 37.)) - .5) * vec2(24., 14.);
	float wide = 8. + 6. * r, x = f.x / wide;
	if (abs(x) > 1.) return 0.;
	return clamp((.95 * (1. - x * x) + .15 - abs(f.y + 3.2 * abs(sin(x * 3.1416)))) / px + .5, 0., 1.) * (.55 + r);
}
/* tufts of grass, three blades each */
float tufts(vec2 q, float px) {
	vec2 cell = vec2(34., 26.);
	float row = floor(q.y / cell.y);
	q.x += mod(row, 2.) * 17.;
	vec2 id = vec2(floor(q.x / cell.x), row), f = q - (id + .5) * cell;
	if (hash(id + 5.) > .40) return 0.;
	f -= (vec2(hash(id + 13.), hash(id + 37.)) - .5) * vec2(18., 12.);
	float a = 0., u = clamp(-f.y / 6.5, 0., 1.);
	if (f.y > .6 || f.y < -7.) return 0.;
	for (int i = -1; i < 2; i++) a = max(a, clamp((.75 * (1. - u) + .12 - abs(f.x - float(i) * (1.3 + 2.6 * u * u))) / px + .5, 0., 1.) * step(u, i == 0 ? 1. : .72));
	return a;
}
/* the pen's strokes down a slope: the noise drawn out along it */
float strokes(vec2 w, vec2 way, float k) {
	float s = 0.;
	for (int i = -5; i < 6; i++) s += noise((w + way * float(i) * .85 / k) * k + 31.);
	return s / 11.;
}

void fragment() {
	vec2 p = (UV - .5) * size;
	float px = max(1e-4, fwidth(p.x) + fwidth(p.y)) * .72;
	vec2 right = vec2(-up.y, up.x), w = mid + (p.x * right - p.y * up) / zoom;
	float lz = log2(zoom), oct = exp2(floor(lz)), l = exp2(fract(lz));
	vec3 P = mix(texture(paper, w * oct / 256.).rgb, texture(paper, w * oct * 2. / 256.).rgb, l - 1.);
	P *= vec3(1.02, .995, .915) * (1. - vec3(.05, .075, .12) * smoothstep(.40, .74, across(w, .006)));
	vec3 tint = P / vec3(.90, .82, .62), col = P;

	float v = max(known, texture(seen, (w - SEEN0) / SEENS).r + (fbm(w * .055) - .5) * .30 + (fbm(w * .013 + 5.) - .5) * .42 + (across(w * vec2(1., 2.6), .05) - .5) * .20);
	if (bare) v = 0.;
	float vis = smoothstep(.40, .52, v), rim = smoothstep(.40, .50, v) * (1. - smoothstep(.50, .66, v)) * (1. - known);
	if (vis > .001) {
		vec3 q = look(w);
		float c = q.r, h = q.g, fr = q.b;
		c += (noise(w * .8) - .5) * .7;
		fr += max(0., 1.1 / zoom - 1.2);
		/* the sea: green over the shallows, blue where it is deep, the brush going from side to side */
		float o = mix(-texture(offing, (w - sheet_at.xy) / sheet_at.zw).r, c, smoothstep(-11., -7., c));
		float streak = mix(across(w * vec2(.26, 1.7), .030), fbm(w * vec2(.0045, .012) + 3.), .45), off = o + (fbm(w * .024 + 9.) - .5) * 26.;
		vec3 sea = mix(vec3(.275, .470, .538), vec3(.372, .580, .612), clamp(smoothstep(-72., -26., off) + (streak - .38) * 1.05, 0., 1.));
		sea = mix(sea, vec3(.548, .722, .682), smoothstep(-34., -7., off) * .86);
		sea = mix(sea, vec3(.745, .835, .735), smoothstep(-9., -1., o + (noise(w * .1) - .5) * 4.) * .72);
		sea *= mix(vec3(1.), tint, .55) * (.965 + .07 * across(w, .11));
		if (snow > .5) {   /* ice: paler, whiter by the shore, with a crack here and there */
			vec3 ice = mix(vec3(.66, .775, .815), vec3(.875, .925, .925), clamp(smoothstep(-60., -2., o) * .8 + (streak - .5) * .8, 0., 1.));
			float crack = abs(fbm(w * .017 + 60.) - .5) / max(1e-4, .017 * 1.4) * zoom;
			sea = mix(ice, vec3(.47, .62, .68), clamp(.9 - crack / px, 0., 1.) * .38 * smoothstep(.45, .62, noise(w * .02 + 5.)));
		}
		vec3 pen = mix(vec3(.130, .290, .355), vec3(.40, .55, .62), snow);
		/* the engraver's lines along the shore, each fainter than the last */
		for (int i = 0; i < 4; i++) {
			float d = float[4](4., 9.5, 17., 27.)[i], a = float[4](.62, .44, .30, .19)[i];
			d = max(d * .62, d / zoom);
			sea = mix(sea, pen, line((o + d + (noise(w * .16 + float(i) * 7.) - .5) * 1.6) * zoom, 1.25 - .14 * float(i), px) * a * smoothstep(.26 + .05 * float(i), .46 + .05 * float(i), noise(w * .045 + float(i) * 19.)));
		}
		if (ring <= 0. && snow < .5) {
			float far = smoothstep(-18., -26., o * min(zoom, 1.));
			sea = mix(sea, pen, mix(waves(w * oct * 1.15, px / l * 1.15), waves(w * oct * 2.3, px / l * 2.3), smoothstep(.42, .58, fract(lz))) * far * .56);
		}
		/* the land */
		float land = clamp(c * zoom / px + .5, 0., 1.);
		vec2 su = (w - sheet_at.xy) / sheet_at.zw;
		vec4 g = texture(ground, su);
		vec3 L = sea;
		if (land > .001) {
			vec2 re = texture(relief, su).rg * 2. - 1.;
			float sp = clamp(.5 + (across(w, .055) - .5) * 1.25, 0., 1.), wood = clamp(g.r, 0., 1.), wash = fbm(w * .030 + 7.), dry = fbm(w * .0125 + 40.);
			/* meadows: thin washes one over the other, each with a darker rim where it dried */
			L = mix(vec3(.560, .640, .330), vec3(.705, .735, .425), smoothstep(.36, .64, wash + (sp - .5) * .22));
			L = mix(L, vec3(.815, .755, .485), smoothstep(.50, .66, dry + (sp - .5) * .10) * .72);
			L *= 1. - vec3(.10, .08, .10) * (smoothstep(.020, .0, abs(wash - .5)) * .55 + smoothstep(.016, .0, abs(dry - .55)) * .6) * smoothstep(.3, .6, noise(w * .05 + 3.));
			L = mix(L, L * vec3(1.13, .97, .82), gold);
			/* grass, with the pen */
			if (zoom > 1.3 && ring <= 0. && snow < .5) L = mix(L, vec3(.300, .375, .170), mix(tufts(w * oct * .9, px / l * .9), tufts(w * oct * 1.8, px / l * 1.8), smoothstep(.42, .58, fract(lz))) * .50 * smoothstep(1.3, 2.2, zoom) * smoothstep(.12, .04, wood) * step(g.b, .01) * step(g.g, .05) * step(6., c));
			/* under the trees it is dark and cool: two washes, each with the edge a wet brush leaves */
			float shade = wood + (across(w, .10) - .5) * .30, one = smoothstep(.10, .17, shade), two = smoothstep(.42, .50, shade);
			L = mix(L, mix(vec3(.378, .480, .272), vec3(.468, .548, .306), sp) * mix(vec3(1.), vec3(1.40, 1.02, .76), gold), one * .82);
			L = mix(L, mix(vec3(.262, .372, .246), vec3(.340, .440, .270), sp) * mix(vec3(1.), vec3(1.42, 1.02, .76), gold), two * .70);
			L *= 1. - .13 * one * smoothstep(.27, .15, shade);
			if (snow > .5) L = mix(mix(vec3(.835, .885, .915), vec3(.955, .962, .955), sp), mix(vec3(.52, .62, .66), vec3(.68, .755, .775), sp), smoothstep(.10, .85, wood) * .80);
			/* how the land rises */
			vec2 e = vec2(1.6, 0.), G = vec2(look(w + e.xy).g - look(w - e.xy).g, look(w + e.yx).g - look(w - e.yx).g) / (2. * e.x);
			float steep = max(1e-3, length(G)), lit = dot(G, vec2(.7071));
			float beach = smoothstep(7.5, 4.6, c + (noise(w * .22) - .5) * 3.4) * smoothstep(3.4, 2., h);
			float fell = max(smoothstep(15., 23., h + (fbm(w * .06) - .5) * 9.), smoothstep(.62, 1.05, steep) * .85) * (1. - beach);
			vec3 F = mix(vec3(.745, .668, .545), vec3(.860, .795, .650), across(w, .10)) * (.96 + .10 * across(w, .3));
			float lv[4] = float[4](19., 32., 48., 68.);
			for (int i = 0; i < 4; i++) {
				float d = (h - lv[i] + (noise(w * .11 + float(i)) - .5) * 3.) / steep * zoom * .8, pool = d > -.4 ? exp(-max(0., d) / 7.) * .34 : 0.;
				F *= 1. - pool * vec3(.34, .40, .46);
			}
			F = mix(F, vec3(.945, .935, .905), smoothstep(white, white + 12., h + (fbm(w * .12) - .5) * 16. - steep * 3.));
			if (snow > .5) F = mix(F, vec3(.905, .925, .935) * (.62 + .42 * dot(F, vec3(.35, .5, .15)) / .75), .78);
			float rock = smoothstep(.3, .62, fell);
			L = mix(L, F, rock);
			L = mix(L, vec3(.463, .361, .243), (1. - smoothstep(0., .20, abs(fell - .47))) * .22);
			L = mix(L, mix(mix(vec3(.880, .800, .592), vec3(.925, .865, .690), sp), vec3(.905, .885, .83), snow), beach * .94);
			/* warm where the light falls, blue where it does not */
			float light = clamp(re.x * .80 + clamp(lit * .8, -.45, .30) * mix(.35, 1., rock) + re.y * .30, -1., 1.) * (1. - .75 * beach);
			L = mix(L, mix(L * vec3(1.10, 1.06, .96) + vec3(.050, .038, .010), L * vec3(1.020, 1.0, .955), snow), max(light, 0.) * mix(1.15, .9, snow));
			L *= mix(vec3(1.), mix(mix(vec3(.50, .58, .70), vec3(.60, .60, .66), rock), vec3(.66, .73, .84), snow), clamp(-light * 1.05, 0., mix(.92, .74, rock)));
			/* the pen down the fells' sides, heavy on the side away from the light */
			if (steep > .22 && rock > .01) {
				vec2 way = G / steep;
				float s = mix(strokes(w, way, .52 * oct), strokes(w, way, 1.04 * oct), smoothstep(.3, .7, fract(lz))), dark = clamp(.40 - lit / steep * .44, .06, .84);
				L = mix(L, vec3(.27, .205, .165), smoothstep(.560 - .035 * dark, .640 - .035 * dark, s) * smoothstep(.22, .75, steep) * rock * dark * smoothstep(.25, .8, zoom));
				L = mix(L, mix(vec3(.985, .95, .86), vec3(.985, .985, .975), snow), smoothstep(.445, .385, s) * smoothstep(.3, .9, steep) * rock * (1. - dark) * .45);
			}
			/* the lines of its height, on the fells */
			float I = zoom > 1.5 ? 8. : 16., k = h / I, near = abs(fract(k - .5) - .5) * I / steep * zoom;
			L = mix(L, vec3(.28, .20, .13), clamp((.45 - near) / px + .5, 0., 1.) * smoothstep(.05, .14, steep) * step(.5, k) * .30 * rock * smoothstep(.35, .8, zoom));
			/* fields, tracks */
			float field = g.b, rows = sin((field > .75 ? w.y : w.x + w.y * .3) * 3.8);
			L = mix(L, mix(field > .75 ? vec3(.64, .50, .32) : vec3(.855, .765, .43), vec3(.89, .895, .88), snow * .82) * (.95 + .1 * sp), smoothstep(.2, .45, field) * .88 * (1. - .22 * step(0., rows) * smoothstep(1.6, 3., zoom)));
			L = mix(L, INK, smoothstep(.17, .30, field) * (1. - smoothstep(.34, .50, field)) * .34);
			g.g *= 1. - .45 * wood;
			L = mix(L, vec3(.25, .17, .10), smoothstep(.15, .28, g.g) * (1. - smoothstep(.34, .50, g.g)) * .46 * (1. - beach));
			L = mix(L, mix(vec3(.905, .835, .655), vec3(.80, .755, .68), snow), smoothstep(.29, .48, g.g) * .88 * (1. - beach * .8));
			/* streets and squares of stone, with a pen line at either side */
			float street = g.b > .17 ? 0. : smoothstep(.02, .11, g.b) * (1. - .7 * beach);
			L = mix(L, vec3(.25, .17, .10), smoothstep(.10, .40, street) * (1. - smoothstep(.50, .80, street)) * .55);
			L = mix(L, mix(vec3(.775, .735, .650), vec3(.70, .69, .68), snow) * (.95 + .10 * across(w, .3)), smoothstep(.45, .85, street) * .92);
			/* lakes and the river */
			vec3 W = mix(vec3(.352, .560, .610), vec3(.560, .735, .715), clamp(.5 + (streak - .5) * .8 + smoothstep(7., 0., fr) * .5, 0., 1.)) * mix(vec3(1.), tint, .5);
			W = mix(W, vec3(.80, .875, .885) * (.95 + .1 * streak), snow);
			W = mix(W, pen, line((fr - 3.4 / min(zoom, 2.)) * zoom, 1., px) * .34);
			L = mix(L, W, clamp(fr * zoom / px + .5, 0., 1.));
			L = mix(L, vec3(.15, .19, .21), line(fr * zoom, 1.5, px) * .85 * smoothstep(.3, 1.6, zoom));
			L *= mix(vec3(1.), tint, .42 * (1. - .6 * snow));
		}
		vec3 all = mix(sea, L, land);
		/* paint gathers along the shore, and over it goes the pen, heavier to the south and east */
		all *= 1. - .17 * land * smoothstep(9., 0., c * zoom);
		vec2 ee = vec2(2.5, 0.);
		float away = dot(normalize(vec2(texture(sheet, su + ee.xy / sheet_at.zw).r - texture(sheet, su - ee.xy / sheet_at.zw).r, texture(sheet, su + ee.yx / sheet_at.zw).r - texture(sheet, su - ee.yx / sheet_at.zw).r) + 1e-5), vec2(-.7071));
		float press = clamp(.95 + (noise(w * .3) - .5) * .7 + away * .55, .45, 1.8) * clamp(.8 + zoom * .22, .8, 1.5);
		all = mix(all, INK, line(c * zoom + max(0., away) * .7, 1.8 * press, px) * .92);
		all *= 1. - vec3(.13, .15, .16) * rim;
		col = mix(P, all, vis);
	}
	col *= 1. - vec3(.07, .11, .17) * smoothstep(.16, .40, v) * (1. - vis) * (1. - known);
	if (ring > 0.) {
		float lum = dot(col, vec3(.3, .59, .11));
		col = clamp((mix(vec3(lum), col, 1.12) - .60) * 1.14 + .66, 0., 1.);
		COLOR = vec4(col, COLOR.a * clamp((ring - length(p)) / px + .5, 0., 1.));
	} else {
		/* it has been folded in eight and lain in a bag: a crease catches the light on one side */
		vec2 n = vec2(4., 2.), f = (fract(UV * n + .5) - .5) / n * size;
		for (int i = 0; i < 2; i++) {
			float d = f[i] + (noise(vec2(p[1 - i] * .03, float(i) * 9.)) - .5) * 1.6;
			if (i == 0 && abs(p.x) > size.x * .49 || i == 1 && abs(p.y) > size.y * .49) continue;
			col *= 1. + (d < 0. ? .045 : -.060) * exp(-abs(d) / 9.) - .10 * exp(-abs(d) / .9) * noise(vec2(p[1 - i] * .06, 4.));
		}
		vec2 r = size * .5 - abs(p);
		float edge = min(r.x, r.y) + (noise(p * .02) - .5) * 26.;
		col = mix(col, vec3(.50, .33, .17), smoothstep(96., 10., edge) * .20);
		COLOR = vec4(col, 1.);
	}
}
