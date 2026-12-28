shader_type canvas_item;
/* The trees, stones and houses of the map, each where it stands in the world, upright whatever way is up. Seen from far off only a few stand for all of them. */
#include "chart.gdshaderinc"
varying float shown;
void vertex() {
	vec4 I = INSTANCE_CUSTOM;   /* x, z, picture + 32 * how few of them there are, size (under nought: turned about) */
	float n = mod(I.z, 32.), few = floor(I.z / 32.);
	vec2 d = I.xy - mid, q = vec2(dot(d, vec2(-up.y, up.x)), -dot(d, up)) * zoom;
	float s = clamp(.40 + .15 * zoom, .42, 1.05) * abs(I.w);
	vec2 v = textureLod(seen, (I.xy - SEEN0) / SEENS, 0.).rg;
	shown = max(known, smoothstep(.42, .62, mix(v.g, v.r, fade)));
	shown *= few > 5. ? smoothstep(.9, 1.3, zoom) : smoothstep(10.5, 14., 56. / exp2(few) * zoom);
	if (ring > 0.) shown *= 1. - smoothstep(ring - 9., ring - 3., length(q));
	vec2 at = VERTEX;            /* 0..1 over the cell */
	UV = (vec2(mod(n, 8.), floor(n / 8.)) + vec2(I.w < 0. ? 1. - at.x : at.x, at.y)) / vec2(8., 3.);
	VERTEX = shown < .01 || any(greaterThan(abs(q), size * .5 + 40.)) ? vec2(-9999.) : q + size * .5 + (at * 40. - vec2(20., 34.)) * s;
}
void fragment() { COLOR = texture(TEXTURE, UV); COLOR.a *= shown; }
