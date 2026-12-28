shader_type canvas_item;
render_mode blend_disabled;
/* How far it is to the nearest shore out on the open sea, up to 70 metres: the land's own numbers stop at some fourteen. Looked for round about, once, on a coarse sheet. */
uniform sampler2D far : filter_linear, repeat_disable;
uniform vec4 far_at;
uniform vec2 far_n;
uniform vec4 sheet_at;
float shore(vec2 w) { return texture(far, ((w - far_at.xy) / far_at.z + .5) / far_n).g; }
void fragment() {
	vec2 w = sheet_at.xy + UV * sheet_at.zw;
	float c = shore(w), d = 70.;
	if (c < -12.) {
		for (int i = 0; i < 32; i++) {
			vec2 e = vec2(cos(float(i) * .19635), sin(float(i) * .19635));
			for (float r = 5.; r < 64.; r += 5.) {
				float q = shore(w + e * r);
				if (q > -12.) { d = min(d, r - min(q, 0.)); break; }
			}
		}
	} else d = -c;
	COLOR = vec4(d, 0., 0., 1.);
}
