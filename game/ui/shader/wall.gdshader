shader_type canvas_item;
/* A town's walls on the map: a band of pale stone in its ink, as broad as they are and never so thin that they are lost. */
#include "chart.gdshaderinc"
varying float shown;
varying float along;
varying flat float stone;
void vertex() {
	vec2 w = VERTEX, d = w - mid, out_ = (COLOR.rg - .5) * 4., right = vec2(-up.y, up.x);
	stone = UV.y;
	along = UV.x;
	shown = max(known, smoothstep(.42, .62, textureLod(seen, (w - SEEN0) / SEENS, 0.).r)) * smoothstep(.55, .9, zoom);
	float half_ = max(1.5 * zoom, 1.7) + (stone < .5 ? 1.05 : 0.);
	VERTEX = vec2(dot(d, right), -dot(d, up)) * zoom + vec2(dot(out_, right), -dot(out_, up)) * half_ + size * .5 + (stone < .5 ? vec2(.35, .5) : vec2(0.));
	if (ring > 0.) shown *= step(length(VERTEX - size * .5), ring - 4.);
}
void fragment() {
	vec3 c = mix(vec3(.745, .705, .625), vec3(.88, .89, .89), snow * .8) * (.94 + .10 * step(.5, fract(along * .32)));
	COLOR = vec4(stone < .5 ? vec3(.165, .125, .09) : c, shown);
}
