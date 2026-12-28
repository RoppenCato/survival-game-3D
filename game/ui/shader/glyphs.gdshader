shader_type canvas_item;
/* The trees, stones and houses of the map, each where it stands in the world, upright whatever way is up. Seen from far off only a few stand for all of them. */
#include "chart.gdshaderinc"
varying float shown;
varying flat float leaf;     /* it is a tree that turns yellow */
void vertex() {
	vec4 I = INSTANCE_CUSTOM;   /* x, z, picture + 32 * how few of them there are, size (under nought: turned about) */
	float n = mod(I.z, 32.), few = floor(I.z / 32.);
	leaf = step(3.5, n) * step(n, 9.5);
	if (snow > .5) n = n < 2.5 ? n + 19. : n < 3.5 ? 22. : n < 5.5 ? 24. : n < 9.5 ? 18. : abs(n - 16.) < .5 ? 23. : n;   /* bare, or with snow on its boughs */
	vec2 d = I.xy - mid, q = vec2(dot(d, vec2(-up.y, up.x)), -dot(d, up)) * zoom;
	float s = clamp(.40 + .15 * zoom, .42, 1.05) * abs(I.w);
	vec2 v = textureLod(seen, (I.xy - SEEN0) / SEENS, 0.).rg;
	shown = max(known, smoothstep(.42, .62, mix(v.g, v.r, fade)));
	shown *= few > 5. ? smoothstep(.9, 1.3, zoom) : smoothstep(18., 25., 56. / exp2(few) * zoom);
	if (ring > 0.) shown *= 1. - smoothstep(ring - 9., ring - 3., length(q));
	vec2 at = VERTEX;            /* 0..1 over the cell */
	UV = (vec2(mod(n, 8.), floor(n / 8.)) + vec2(I.w < 0. ? 1. - at.x : at.x, at.y)) / vec2(8., 4.);
	VERTEX = shown < .01 || any(greaterThan(abs(q), size * .5 + 40.)) ? vec2(-9999.) : q + size * .5 + (at * 40. - vec2(20., 34.)) * s;
}
void fragment() { COLOR = texture(TEXTURE, UV); COLOR.a *= shown;
	COLOR.rgb = mix(COLOR.rgb, COLOR.rgb * vec3(1.62, .98, .62), gold * leaf * smoothstep(.02, .16, COLOR.g - COLOR.b)); }
