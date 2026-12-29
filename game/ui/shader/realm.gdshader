shader_type canvas_item;
/* A whole water small, for the map of all of them (src/ui/realm.gd), in the same paint as the large one (map.gdshader): its islands from the coarse map of its land (far.bin), as far as he has seen
   them; the paper beneath shows where he has not. */
#include "chart.gdshaderinc"
uniform sampler2D far : filter_linear, repeat_disable;   /* height, metres to the shore */
uniform vec4 far_at;                                     /* its corner, metres between its points */
uniform vec2 far_n;
uniform vec4 part;                                       /* what of the world this piece of paper shows: a corner and how far each way */
uniform float cold = 0.;                                 /* snow that always lies there */
uniform float white = 62.;                               /* so high up the fells are white */
uniform float here = 1.;                                 /* paler where he is not */

vec2 at(vec2 w) { return texture(far, ((w - far_at.xy) / far_at.z + .5) / far_n).rg; }

void fragment() {
	vec2 w = part.xy + UV * part.zw, q = at(w);
	float m = max(1e-3, (fwidth(w.x) + fwidth(w.y)) * .5), px = clamp(m * 1.4, 1e-3, 7.), c = q.g + (noise(w * .06) - .5) * 5., h = q.r;
	float rim = smoothstep(1.04, .84, length((UV - .5) * 2.) + (fbm(w * .010) - .5) * .30);
	float v = smoothstep(.34, .50, texture(seen, (w - SEEN0) / SEENS).r + (fbm(w * .02) - .5) * .4) * smoothstep(.30, .55, rim);
	float land = smoothstep(-px, px, c), sp = fbm(w * .035), fine = fbm(w * .10);
	/* how far out: rings are looked round, for the land's own numbers stop some metres from the shore */
	float o = 130.;
	for (int r = 5; r > 0; r--) for (int i = 0; i < 12; i++) {
		float a = (float(i) + .5 * float(r % 2)) * .5236, d = float(r) * 24.;
		if (at(w + vec2(cos(a), sin(a)) * d).g > -4.) { o = d; break; }
	}
	vec3 sea = mix(vec3(.560, .735, .690), vec3(.300, .500, .562), clamp(o / 118. + (fbm(w * vec2(.006, .028)) - .5) * .7 + (sp - .5) * .3, 0., 1.));
	sea = mix(sea, vec3(.13, .29, .355), .42 * (clamp(1.2 - abs(c + 7.5 * m) / px, 0., 1.) * .8 + clamp(1.1 - abs(c + 13. * m) / px, 0., 1.) * .5) * step(c, 0.));
	vec3 L = mix(mix(vec3(.560, .640, .330), vec3(.705, .735, .425), smoothstep(.36, .64, sp)), vec3(.355, .455, .275), smoothstep(.46, .60, fine) * .72);
	L = mix(L, vec3(.820, .745, .600), smoothstep(16., 40., h + (sp - .5) * 14.));
	L = mix(L, vec3(.945, .935, .905), max(smoothstep(white, white + 34., h + (sp - .5) * 16.), max(cold, snow) * .88));
	L = mix(L, vec3(.880, .800, .592), smoothstep(11., 3., c) * smoothstep(5., 1., h) * (1. - max(cold, snow) * .6) * .8);
	float lit = 0.;
	for (int i = 1; i < 4; i++) { vec2 e = vec2(far_at.z * float(i), 0.); lit += (at(w + e).r - at(w - e).r + at(w + e.yx).r - at(w - e.yx).r) / float(i); }
	lit = lit / (6. + abs(lit));
	L *= mix(vec3(1.), lit > 0. ? vec3(1.14, 1.10, 1.02) : vec3(.62, .68, .80), min(1., abs(lit)));
	vec3 o_ = mix(sea, L, land);
	o_ = mix(o_, vec3(.165, .125, .090), clamp(1.5 - abs(c) / px, 0., 1.) * .92);
	o_ *= 1. - vec3(.13, .15, .16) * smoothstep(.0, .5, v) * smoothstep(1., .55, v);
	COLOR = vec4(o_, v * mix(.72, 1., here));
}
