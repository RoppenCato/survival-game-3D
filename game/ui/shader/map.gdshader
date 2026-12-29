shader_type canvas_item;
/* The map: a watercolour on golden vellum, as the 2D game's (Colin, AD's; Robin, 2026-10-25). A blue sea with shallows and ripple lines, inked coasts, sponged land, darker woods,
   the fells a pooled ochre wash with contour lines, tracks, fields and lakes; bare paper where he has not been. All of it from the land's own heights, so it is right at any size. */
#include "chart.gdshaderinc"
uniform sampler2D sheet : filter_linear, repeat_disable;    /* metres to the shore, height, metres into a lake */
uniform sampler2D offing : filter_linear, repeat_disable;   /* metres to the shore, out where the first stops */
uniform sampler2D ground : filter_linear, repeat_disable;   /* wood, trodden earth, fields */
uniform sampler2D paper : filter_linear_mipmap, repeat_enable;
uniform vec4 sheet_at;                                      /* its corner and its width in metres */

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

void fragment() {
	vec2 p = (UV - .5) * size;
	float px = max(1e-4, fwidth(p.x) + fwidth(p.y)) * .72;
	vec2 right = vec2(-up.y, up.x), w = mid + (p.x * right - p.y * up) / zoom;
	float l = exp2(fract(log2(zoom)));
	vec3 P = mix(texture(paper, w * exp2(floor(log2(zoom))) / 256.).rgb, texture(paper, w * exp2(floor(log2(zoom)) + 1.) / 256.).rgb, l - 1.);
	P *= vec3(1.03, 1.02, .94) * (1. - vec3(.045, .06, .10) * smoothstep(.42, .72, across(w, .008)));
	vec3 col = P;

	vec2 s = texture(seen, (w - SEEN0) / SEENS).rg;
	float v = max(known, mix(s.g, s.r, fade) + (fbm(w * .055) - .5) * .42);
	float vis = smoothstep(.36, .60, v), wet = smoothstep(.10, .34, v) * (1. - smoothstep(.34, .62, v));
	if (vis > .001) {
		vec3 q = look(w);
		float c = q.r, h = q.g, fr = q.b;
		c += (noise(w * .8) - .5) * .7;
		fr += max(0., 1.1 / zoom - 1.2);
		/* the sea */
		float o = mix(-texture(offing, (w - sheet_at.xy) / sheet_at.zw).r, c, smoothstep(-11., -7., c));
		float streak = fbm(vec2(w.x * .018, w.y * .10) + 3.);
		vec3 sea = P * mix(vec3(1.), vec3(.285, .625, .795), clamp(.66 + .34 * (streak - .5), 0., 1.));
		sea = mix(sea, P * mix(vec3(1.), vec3(.77, .894, .855), .75), smoothstep(-46., -1., o) * .66);
		if (snow > .5) {   /* ice: paler, whiter by the shore, with a crack here and there */
			vec3 ice = mix(vec3(.70, .815, .845), vec3(.875, .925, .925), clamp(smoothstep(-60., -2., o) * .8 + (streak - .5) * .7, 0., 1.));
			float crack = abs(fbm(w * .017 + 60.) - .5) / max(1e-4, .017 * 1.4) * zoom;
			sea = mix(ice, vec3(.47, .62, .68), clamp(.9 - crack / px, 0., 1.) * .38 * smoothstep(.45, .62, noise(w * .02 + 5.)));
		}
		float d1 = max(7., 7. / zoom), d2 = max(19., 17. / zoom);
		sea = mix(sea, vec3(.204, .384, .439), (line((o + d1) * zoom, 1.3, px) * smoothstep(.34, .5, noise(w * .05)) + line((o + d2) * zoom, 1.1, px) * smoothstep(.42, .6, noise(w * .04 + 9.)) * .8) * .42);
		/* the land */
		float land = clamp(c * zoom / px + .5, 0., 1.);
		vec4 g = texture(ground, (w - sheet_at.xy) / sheet_at.zw);
		vec3 L = sea;
		if (land > .001) {
			float sp = clamp(.5 + (across(w, .055) - .5) * 1.25, 0., 1.), wood = clamp(g.r, 0., 1.);
			L = sp < .5 ? mix(vec3(.275, .439, .227), vec3(.471, .620, .275), smoothstep(.2, .5, sp)) : mix(vec3(.471, .620, .275), vec3(.753, .769, .376), smoothstep(.5, .85, sp));
			L = mix(L, mix(vec3(.69, .588, .29), vec3(.808, .714, .384), sp), smoothstep(.5, .72, fbm(w * .021 + 40.)) * .62 * (1. - wood * .8));
			L *= 1. - vec3(.42, .27, .36) * smoothstep(.08, .75, wood) * (.75 + .5 * (across(w, .12) - .3));
			L = mix(L, L * vec3(1.30, 1.0, .74), gold * (.45 + .55 * wood));
			if (snow > .5) L = mix(mix(vec3(.80, .855, .885), vec3(.955, .962, .955), sp), mix(vec3(.50, .60, .61), vec3(.66, .73, .72), sp), smoothstep(.10, .8, wood) * .82);
			/* how the land rises */
			vec2 e = vec2(1.6, 0.), G = vec2(look(w + e.xy).g - look(w - e.xy).g, look(w + e.yx).g - look(w - e.yx).g) / (2. * e.x);
			float steep = max(1e-3, length(G)), lit = dot(G, vec2(.7071));
			float beach = smoothstep(7.5, 4.6, c + (noise(w * .22) - .5) * 3.4) * smoothstep(3.4, 2., h);
			float fell = max(smoothstep(15., 23., h + (fbm(w * .06) - .5) * 9.), smoothstep(.62, 1.05, steep) * .85) * (1. - beach);
			vec3 F = vec3(.785, .706, .553) * (.93 + .16 * across(w, .2));
			float lv[4] = float[4](19., 30., 43., 58.);
			for (int i = 0; i < 4; i++) {
				float d = (h - lv[i]) / steep * zoom * .8, pool = d > -.4 ? exp(-max(0., d) / 5.) * .5 : 0., cool = d < 0. ? exp(d / 11.) * .4 * clamp(.5 - lit / steep * .7, 0., 1.) : 0.;
				F *= 1. - pool * vec3(.38, .44, .52) - cool * vec3(.30, .31, .28);
			}
			F = mix(F, vec3(.935, .92, .885), smoothstep(58., 64., h + (noise(w * .3) - .5) * 5.));
			if (snow > .5) F = mix(F, vec3(.93, .945, .95) * (.55 + .5 * dot(F, vec3(.35, .5, .15)) / .7), .72);
			L = mix(L, F, smoothstep(.3, .62, fell));
			L = mix(L, vec3(.463, .361, .243), (1. - smoothstep(0., .22, abs(fell - .5))) * .30);
			L = mix(L, mix(vec3(.878, .792, .580), vec3(.905, .885, .83), snow), beach * .92);
			L *= 1. + clamp(lit * .9, -.30, .17);
			/* the lines of its height */
			float I = zoom > 1.5 ? 4. : 8., k = h / I, near = abs(fract(k - .5) - .5) * I / steep * zoom, fat = mod(floor(k + .5), 3.) < .5 ? 1.25 : .8;
			L = mix(L, vec3(.28, .20, .13), clamp((fat * .5 - near) / px + .5, 0., 1.) * smoothstep(.03, .09, steep) * step(.5, k) * (fat > 1. ? .46 : .30) * smoothstep(.35, .8, zoom));
			/* fields, tracks */
			float field = g.b, rows = sin((field > .75 ? w.y : w.x + w.y * .3) * 3.8);
			L = mix(L, mix(field > .75 ? vec3(.62, .47, .29) : vec3(.83, .74, .39), vec3(.89, .895, .88), snow * .82), smoothstep(.2, .45, field) * .85 * (1. - .22 * step(0., rows) * smoothstep(1.6, 3., zoom)));
			g.g *= 1. - .62 * wood;
			L = mix(L, vec3(.25, .17, .10), smoothstep(.16, .28, g.g) * (1. - smoothstep(.34, .50, g.g)) * .34 * (1. - beach));
			L = mix(L, mix(vec3(.88, .80, .62), vec3(.80, .755, .68), snow), smoothstep(.30, .50, g.g) * .80 * (1. - beach * .8));
			/* streets and squares of stone, with a pen line at either side */
			float street = g.b > .17 ? 0. : smoothstep(.02, .11, g.b) * (1. - .7 * beach);
			L = mix(L, vec3(.25, .17, .10), smoothstep(.10, .40, street) * (1. - smoothstep(.50, .80, street)) * .50);
			L = mix(L, mix(vec3(.735, .690, .600), vec3(.70, .69, .68), snow) * (.95 + .10 * across(w, .3)), smoothstep(.45, .85, street) * .92);
			/* lakes and the river */
			vec3 W = mix(P * vec3(.42, .69, .78), P * vec3(.66, .83, .84), .5 + .5 * streak);
			W = mix(W, vec3(.80, .875, .885) * (.95 + .1 * streak), snow);
			L = mix(L, W, clamp(fr * zoom / px + .5, 0., 1.));
			L = mix(L, vec3(.19, .24, .26), line(fr * zoom, 1.3, px) * .75 * smoothstep(.3, 1.6, zoom));
			L *= mix(vec3(1.), .87 + .13 * P / vec3(.90, .82, .62), 1. - .6 * snow);
		}
		vec3 all = mix(sea, L, land);
		/* paint gathers along the shore, and over it goes the pen, heavier to the south and east */
		all *= 1. - .16 * land * smoothstep(9., 0., c * zoom);
		float press = clamp(.9 + (noise(w * .3) - .5) * .9, .4, 1.4) * clamp(.8 + zoom * .22, .8, 1.5);
		all = mix(all, vec3(.165, .125, .090), line(c * zoom, 1.75 * press, px) * .90);
		col = mix(P, all, vis);
	}
	col *= 1. - vec3(.13, .18, .26) * wet * (1. - known);
	if (ring > 0.) {
		float lum = dot(col, vec3(.3, .59, .11));
		col = clamp((mix(vec3(lum), col, 1.10) - .70) * 1.18 + .73, 0., 1.);
		COLOR = vec4(col, clamp((ring - length(p)) / px + .5, 0., 1.));
	} else {
		vec2 r = size * .5 - abs(p);
		float edge = min(r.x, r.y) + (noise(p * .02) - .5) * 26.;
		col = mix(col, vec3(.50, .33, .17), smoothstep(84., -6., edge) * .42);
		COLOR = vec4(col, 1.);
	}
}
