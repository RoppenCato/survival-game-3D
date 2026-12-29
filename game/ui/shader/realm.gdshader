shader_type canvas_item;
/* A whole water small, for the map of all of them (src/ui/realm.gd): its islands from the coarse map of its land (far.bin), as far as he has seen them; the paper beneath shows where he has not. */
#include "chart.gdshaderinc"
uniform sampler2D far : filter_linear, repeat_disable;   /* height, metres to the shore */
uniform vec4 far_at;                                     /* its corner, metres between its points */
uniform vec2 far_n;
uniform vec4 part;                                       /* what of the world this piece of paper shows: a corner and how far each way */
uniform float cold = 0.;                                 /* snow that always lies there */
uniform float here = 1.;                                 /* paler where he is not */

float shore(vec2 w) { return texture(far, ((w - far_at.xy) / far_at.z + .5) / far_n).g; }

void fragment() {
	vec2 w = part.xy + UV * part.zw;
	vec2 q = texture(far, ((w - far_at.xy) / far_at.z + .5) / far_n).rg;
	float px = clamp((fwidth(w.x) + fwidth(w.y)) * .7, 1e-3, 7.), c = q.g + (noise(w * .06) - .5) * 5., h = q.r;
	float rim = smoothstep(1.04, .86, length((UV - .5) * 2.) + (fbm(w * .012) - .5) * .16);
	float v = smoothstep(.30, .56, texture(seen, (w - SEEN0) / SEENS).r + (fbm(w * .02) - .5) * .4) * rim;
	float land = smoothstep(-px, px, c), sp = fbm(w * .035);
	float by = 0.;                                       /* how much land there is about: the land's own numbers stop some metres out */
	for (int i = 0; i < 12; i++) {
		vec2 e = vec2(cos(float(i) * .5236), sin(float(i) * .5236));
		by += step(-3., shore(w + e * 26.)) + step(-3., shore(w + e.yx * vec2(-62., 62.))) * .8 + step(-3., shore(w + e * 105.)) * .6;
	}
	vec4 sea = vec4(mix(vec3(.45, .68, .74), vec3(.33, .57, .66), fbm(w * vec2(.004, .02))), .30 + .42 * smoothstep(0., 12., by));
	vec3 L = mix(mix(vec3(.36, .51, .25), vec3(.60, .67, .32), sp), vec3(.775, .69, .52), smoothstep(16., 40., h + (sp - .5) * 14.));
	L = mix(L, vec3(.93, .925, .90), max(smoothstep(62., 96., h + (sp - .5) * 16.), max(cold, snow) * .86));
	vec2 e = vec2(far_at.z, 0.);
	float lit = texture(far, ((w + e - far_at.xy) / far_at.z + .5) / far_n).r - texture(far, ((w - e - far_at.xy) / far_at.z + .5) / far_n).r + texture(far, ((w + e.yx - far_at.xy) / far_at.z + .5) / far_n).r - texture(far, ((w - e.yx - far_at.xy) / far_at.z + .5) / far_n).r;
	L *= 1. + clamp(lit * .035, -.32, .16);
	vec4 o = mix(sea, vec4(L, .96), land);
	o = mix(o, vec4(.165, .125, .090, 1.), clamp(1.3 - abs(c) / px, 0., 1.) * .92);
	COLOR = vec4(o.rgb, o.a * v * mix(.80, 1., here));
}
