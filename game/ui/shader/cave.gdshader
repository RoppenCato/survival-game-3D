shader_type canvas_item;
/* Under the mountain: the ways he has walked, pale in dark rock, drawn from the cave's own floor. Where he has not been it is only dark rock, in which something is scratched. */
#include "chart.gdshaderinc"
uniform sampler2D way : filter_linear, repeat_disable;      /* metres in from the floor's edge, under nought in the rock */
uniform sampler2D walked : filter_linear, repeat_disable;
uniform sampler2D paper : filter_linear_mipmap, repeat_enable;
uniform vec3 way_at;       /* its corner, and the metres between two of its places */
uniform vec2 way_n = vec2(1.);

float floor_(vec2 w) { return texture(way, ((w - way_at.xy) / way_at.z + .5) / way_n).r; }

void fragment() {
	vec2 p = (UV - .5) * size;
	float px = max(1e-4, fwidth(p.x) + fwidth(p.y)) * .72;
	vec2 right = vec2(-up.y, up.x), w = mid + (p.x * right - p.y * up) / zoom;
	vec2 at = (w - way_at.xy) / way_at.z, uv = (at + .5) / way_n;
	bool on = all(greaterThan(uv, vec2(0.))) && all(lessThan(uv, vec2(1.)));
	float d = on ? texture(way, uv).r + (noise(w * 1.3) - .5) * .30 : -4.;
	float v = on ? texture(walked, uv).r + (fbm(w * .55) - .5) * .34 : 0.;
	float vis = smoothstep(.34, .62, v), l = log2(zoom), k = exp2(floor(l)) * .5;
	/* the rock: broad washes, and layers that run askew through it */
	float broad = fbm(w * .055 + 3.), bed = fbm(vec2(dot(w, vec2(.94, .34)) * .035, dot(w, vec2(-.34, .94)) * .30) + 8.);
	vec3 P = texture(paper, w * .035).rgb, rock = mix(vec3(.150, .118, .108), vec3(.275, .222, .182), clamp(broad * .9 + (bed - .5) * .9, 0., 1.)) * (.86 + .28 * P.g * fbm(w * .5));
	rock = mix(rock, vec3(.105, .080, .072), smoothstep(.030, .0, abs(bed - .5)) * .40 * smoothstep(.35, .6, noise(w * .12)));
	/* the floor: pale where he walked, darker in towards the wall, with the light from the north-west */
	vec2 e = vec2(.9, 0.);
	vec2 G = vec2(floor_(w + e.xy) - floor_(w - e.xy), floor_(w + e.yx) - floor_(w - e.yx));
	float away = dot(G / max(.2, length(G)), vec2(.7071));      /* the wall on the side the light comes from throws its shade over the floor */
	vec3 ground = P * mix(vec3(.80, .765, .72), vec3(.95, .90, .82), smoothstep(.3, .7, fbm(w * .22 + 5.))) * (.93 + .14 * fbm(w * 1.4));
	ground *= mix(vec3(1.), vec3(.54, .52, .56), smoothstep(2.6 + 1.2 * away, 0., d) * clamp(.42 + away * .55, .10, .95));
	float grit = noise(w * k * 4.6);
	ground *= 1. - .16 * smoothstep(.86, .92, grit) * smoothstep(.4, 1.2, d);
	/* the pen: strokes into the rock along the wall, and the wall's own line, heavier where it is in shade */
	float hatch = smoothstep(.30, .80, sin((w.x * .8 + w.y) * 5.2 + noise(w * .9) * 2.) * .5 + .5) * smoothstep(-1.9, -.10, d) * .34;
	vec3 col = mix(rock, mix(rock * (1. + hatch * 2.1), ground, clamp(d * zoom / px + .5, 0., 1.)), vis);
	col = mix(col, vec3(.085, .058, .042), clamp((1.0 + .8 * max(away, 0.) - abs(d) * zoom) / px + .5, 0., 1.) * vis * .94);
	if (ring > 0.) COLOR = vec4(col, COLOR.a * clamp((ring - length(p)) / px + .5, 0., 1.));
	else {
		vec2 r = size * .5 - abs(p);
		COLOR = vec4(col * (1. - .40 * smoothstep(130., 20., min(r.x, r.y))), 1.);
	}
}
