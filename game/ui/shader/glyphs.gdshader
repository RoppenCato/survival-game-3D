shader_type canvas_item;
/* The trees, stones and houses of the map, each where it stands in the world, upright whatever way is up. The farther off one looks the fewer of the trees stand for all of them. And the beasts of the
   open sea, which are larger and in a sheet of their own. */
#include "chart.gdshaderinc"
uniform bool sea = false;
varying float shown;
varying flat float leaf;     /* it is a tree that turns yellow */
varying flat float own;      /* no two quite of one colour */
void vertex() {
	vec4 I = INSTANCE_CUSTOM;   /* x, z, picture + 64 * its step, size (under nought: turned about) */
	float n = mod(I.z, 64.), few = floor(I.z / 64.);
	leaf = step(3.5, n) * step(n, 9.5) + step(15.5, n) * step(n, 16.5);
	own = fract(sin(dot(floor(I.xy * 4.), vec2(12.9898, 78.233))) * 43758.5453);
	if (snow > .5 && !sea) n = n < 2.5 ? n + 19. : n < 3.5 ? 22. : n < 5.5 ? 24. : n < 9.5 ? 18. : n < 12.5 ? n + 15. : n < 15.5 ? n + 15. : n < 16.5 ? 23. : n > 31.5 && n < 35.5 ? n + 4. : n;   /* bare, or with snow on it */
	vec2 d = I.xy - mid, q = vec2(dot(d, vec2(-up.y, up.x)), -dot(d, up)) * zoom, cells = sea ? vec2(2.) : vec2(8., 6.), wide = sea ? vec2(160., 100.) : vec2(40.);
	float s = sea ? clamp(.50 + .24 * zoom, .55, 1.15) : clamp(.26 + .22 * zoom, .34, 1.12), v = textureLod(seen, (I.xy - SEEN0) / SEENS, 0.).r;
	shown = max(known, smoothstep(.42, .62, v));
	float apart = few < .5 ? 22. : few < 1.5 ? 12. : few < 2.5 ? 6.4 : few < 3.5 ? 3.6 : 2.6;
	if (sea) shown = max(known, smoothstep(.80, .98, v)) * .90 * (1. - snow) * (few > .5 ? 1. : smoothstep(.55, .75, zoom));
	else shown *= few > 5. ? smoothstep(.8, 1.15, zoom) : ring > 0. ? smoothstep(9., 12., apart * zoom) : smoothstep(7.4, 9., apart * zoom / s);
	if (ring > 0.) shown *= 1. - smoothstep(ring - 9., ring - 3., length(q));
	if (!sea && n > 12.5 && n < 15.5 || n > 27.5 && !sea) s = n > 33.5 && !(n > 35.5 && n < 37.5) ? clamp(.24 + .40 * zoom, .34, 2.1) : clamp(.22 + .28 * zoom, .34, 1.7);      /* houses are looked at from nearer than trees are */
	if (!sea) s *= abs(I.w);
	vec2 at = VERTEX;            /* 0..1 over the cell */
	UV = (vec2(mod(n, cells.x), floor(n / cells.x)) + vec2(I.w < 0. ? 1. - at.x : at.x, at.y)) / cells;
	VERTEX = shown < .01 || any(greaterThan(abs(q), size * .5 + wide)) ? vec2(-9999.) : q + size * .5 + (at * wide - wide * vec2(.5, sea ? .72 : .85)) * s;
}
void fragment() {
	COLOR = texture(TEXTURE, UV);
	COLOR.a *= shown;
	if (sea) COLOR.rgb = mix(COLOR.rgb, vec3(.36, .55, .58), .30);
	else {
		COLOR.rgb *= mix(vec3(1.), vec3(.90 + .20 * own, .94 + .12 * own, .92 + .1 * own), step(COLOR.b, COLOR.g));
		COLOR.rgb = mix(COLOR.rgb, COLOR.rgb * mix(vec3(1.55, 1.02, .60), vec3(1.75, .80, .50), own), gold * leaf * smoothstep(.02, .16, COLOR.g - COLOR.b));
	}
}
