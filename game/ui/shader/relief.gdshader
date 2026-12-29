shader_type canvas_item;
render_mode blend_disabled;
/* How the light falls on the whole land, painted once: from the north-west over small slopes and wide ones together, so that low ground is not flat on the map. Red: lit over a half, in shade under
   it. Green: a back over a half, a hollow under it. */
uniform sampler2D sheet : filter_linear, repeat_disable;
uniform float wide;
float high(vec2 u) { return max(texture(sheet, u).g, -1.5); }
void fragment() {
	float lit = 0., back = 0., h = high(UV);
	float step_[4] = float[4](3., 8., 20., 46.), much[4] = float[4](2.2, 3.4, 5., 5.);
	for (int s = 0; s < 4; s++) {
		vec2 e = vec2(step_[s] / wide, 0.);
		float a = high(UV + e.xy), b = high(UV - e.xy), c = high(UV + e.yx), d = high(UV - e.yx);
		float g = (a - b + c - d) * .7071 / (2. * step_[s]) * much[s];
		lit += g / sqrt(1. + g * g) * .34;
		if (s > 0) { g = (h - (a + b + c + d) * .25) / step_[s] * 9.; back += g / sqrt(1. + g * g) * .30; }
	}
	COLOR = vec4(clamp(.5 + lit * .5, 0., 1.), clamp(.5 + back * .5, 0., 1.), 0., 1.);
}
